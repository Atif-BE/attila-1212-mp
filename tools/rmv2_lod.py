#!/usr/bin/env python3
"""Lower LODs for single-LOD static models (battle-map buildings), by quadric edge collapse.

Positions are nodes; a node can hold several vertex records (uv seams, hard edges, two material groups meeting).
A collapse moves node p onto its neighbour q. Every record of p becomes a copy of itself with q's exact position
bytes and with both uv sets re-derived from that record's own texture mapping at q (the affine map of its
triangles), so the texture stays put and seams cannot open: every moved record gets the same position bytes.
Normals, tangents and the rest of each record are copied unchanged. LOD0 is left exactly as it was.

A collapse is refused when it would flip a triangle in space or in either uv set, when a record's triangles disagree
about its uv at q (a curved unwrap), when it fails the link condition, or when it would join two border points
across an interior edge (a bowtie). In a strict level a record must also
have a partner across the collapsed edge (uv seams only shorten along themselves) and open borders only slide
along the border. A level with free seams drops the first rule: a record without a partner takes its uv from its
own triangles' mapping at q. Seams cannot open either way, since every record of a node moves to the same bytes.
A free level drops both rules, keeping only the error limit, and removes separate pieces smaller than twice its
error limit.

Each Level gives its visibility distance, the smallest share of LOD0's triangles it may keep, an error limit in
model units (metres: the root of the summed squared distances to the surfaces merged into a node, so never
less than the largest of them), whether it is free and whether its seams are free (implied by free). Levels are
made one after the other from the same mesh; when a level loosens a rule, every live edge is tried again.

The game ignores the distances stored in a model: it picks the LOD from warscape_rigid_lod_range by the model's
LOD count (in 1212 with Sol's table, 5 LODs switch at 50 / 100 / 200 / 400 m). So a model that changes gets every
level, even one that saved nothing, and a model whose last level saves less than 10 % is returned unchanged.
The output depends only on the input bytes.
"""
import collections
import heapq
import math
import struct

import attila_rmv2 as rmv2

Level = collections.namedtuple("Level", "distance share max_error free seams", defaults=(False,))


class Layout(collections.namedtuple("Layout", "node_end uv_offset uv_halves skinned")):
    """Where a vertex record keeps what the simplifier needs. Bytes [0, node_end) belong to the node (position,
    plus the bone indices and weight of a skinned vertex), so a moved record takes all of them from its target."""

    def uvs(self, rec):
        return struct.unpack_from(f"<{self.uv_halves}e", rec, self.uv_offset)

    def moved(self, rec, node_raw, uvs):
        end = self.uv_offset + 2 * self.uv_halves
        return node_raw + rec[self.node_end:self.uv_offset] + struct.pack(f"<{self.uv_halves}e", *uvs) + rec[end:]


STATIC = Layout(node_end=8, uv_offset=8, uv_halves=4, skinned=False)  # position, uv, uv2, normal, ...
WEIGHTED = Layout(node_end=12, uv_offset=16, uv_halves=2, skinned=True)  # position, 2 bones, weight, pad, normal, uv, ...
LAYOUTS = {(63, 32): STATIC, (68, 32): STATIC, (65, 28): WEIGHTED}  # tiled dirtmap, default, weighted
STATIC_MATERIALS = {63, 68}
MIN_GAIN = 0.9
MIN_NORMAL_DOT = 0.2
UV_TOLERANCE = 0.1  # share of the uv size of the record's triangles


def _sub(a, b):
    return (a[0] - b[0], a[1] - b[1], a[2] - b[2])


def _dot(a, b):
    return a[0] * b[0] + a[1] * b[1] + a[2] * b[2]


def _cross(u, v):
    return (u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0])


def _normal(a, b, c):
    return _cross(_sub(b, a), _sub(c, a))


def _plane_quadric(a, b, c):
    n = _normal(a, b, c)
    length = math.sqrt(_dot(n, n))
    if length == 0.0:
        return None
    x, y, z = n[0] / length, n[1] / length, n[2] / length
    d = -(x * a[0] + y * a[1] + z * a[2])
    return [x * x, x * y, x * z, x * d, y * y, y * z, y * d, z * z, z * d, d * d]


def _add(q, r):
    for i in range(10):
        q[i] += r[i]


def _eval(q, p):
    x, y, z = p
    return (q[0] * x * x + 2 * q[1] * x * y + 2 * q[2] * x * z + 2 * q[3] * x
            + q[4] * y * y + 2 * q[5] * y * z + 2 * q[6] * y + q[7] * z * z + 2 * q[8] * z + q[9])


def _uv_area(a, b, c):
    return (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0])


def _affine_uv(ps, uvs, x):
    """uv (both sets) of point x under the affine map of triangle ps -> uvs, or None for a degenerate triangle."""
    e1, e2, d = _sub(ps[1], ps[0]), _sub(ps[2], ps[0]), _sub(x, ps[0])
    a, b, c = _dot(e1, e1), _dot(e1, e2), _dot(e2, e2)
    det = a * c - b * b
    if det <= 1e-12 * max(a * c, 1e-30):
        return None
    r1, r2 = _dot(d, e1), _dot(d, e2)
    s, t = (c * r1 - b * r2) / det, (a * r2 - b * r1) / det
    return tuple(uvs[0][k] + s * (uvs[1][k] - uvs[0][k]) + t * (uvs[2][k] - uvs[0][k]) for k in range(len(uvs[0])))


class _Simplifier:
    def __init__(self, groups, layout=STATIC, double_sided=False):
        self.groups, self.layout = groups, layout
        self.strict = True
        self.strict_seams = True
        self.rec, self.rec_group, self.rec_node = [], [], []
        self.node_pos, self.node_raw, node_of_pos = [], [], {}
        self.rec_ids = [{} for _ in groups]
        base = []
        for gi, g in enumerate(groups):
            base.append(len(self.rec))
            for i in range(g.vertex_count()):
                v = g.vertex(i)
                key = (g.position(i), v[8:layout.node_end])
                n = node_of_pos.get(key)
                if n is None:
                    n = node_of_pos[key] = len(self.node_pos)
                    self.node_pos.append(g.position(i))
                    self.node_raw.append(v[:layout.node_end])
                self.rec_ids[gi].setdefault(v, len(self.rec))
                self.rec.append(v)
                self.rec_group.append(gi)
                self.rec_node.append(n)
        nodes = len(self.node_pos)
        self.tris, self.tri_group, self.alive_tri = [], [], []
        self.node_tris = [set() for _ in range(nodes)]
        for gi, g in enumerate(groups):
            ix = g.indices
            bad = [i for i in ix if i >= g.vertex_count()]
            if bad:
                raise ValueError(f"group {gi}: index {bad[0]} is past its {g.vertex_count()} vertices")
            for k in range(0, len(ix) - 2, 3):
                t = [base[gi] + ix[k], base[gi] + ix[k + 1], base[gi] + ix[k + 2]]
                tid = len(self.tris)
                self.tris.append(t)
                self.tri_group.append(gi)
                ns = {self.rec_node[a] for a in t}
                ok = len(ns) == 3
                self.alive_tri.append(ok)
                if ok:
                    for n in ns:
                        self.node_tris[n].add(tid)
        self.twin = {}
        if double_sided:
            self._pair_twins()
        self.alive_count = sum(self.alive_tri)
        self.quadric = [[0.0] * 10 for _ in range(nodes)]
        edge_use = {}
        for tid, t in enumerate(self.tris):
            if not self.alive_tri[tid]:
                continue
            ns = [self.rec_node[a] for a in t]
            q = _plane_quadric(*[self.node_pos[n] for n in ns])
            if q is not None:
                for n in ns:
                    _add(self.quadric[n], q)
            for k in range(3):
                e = (min(ns[k], ns[(k + 1) % 3]), max(ns[k], ns[(k + 1) % 3]))
                edge_use.setdefault(e, []).append(tid)
        self.border = [False] * nodes
        self.locked = [False] * nodes
        for (a, b), tids in sorted(edge_use.items()):
            if len(tids) > 2:
                self.locked[a] = self.locked[b] = True
            elif len(tids) == 1:
                self.border[a] = self.border[b] = True
                pa, pb = self.node_pos[a], self.node_pos[b]
                tn = _normal(*[self.node_pos[self.rec_node[x]] for x in self.tris[tids[0]]])
                q = _plane_quadric(pa, pb, (pa[0] + tn[0], pa[1] + tn[1], pa[2] + tn[2]))
                if q is not None:
                    for n in (a, b):
                        _add(self.quadric[n], q)
        self.alive_node = [bool(s) for s in self.node_tris]
        self.version = [0] * nodes
        self.heap = []
        self._push_all()

    def _pair_twins(self):
        """Pairs each triangle with a back face on the same nodes in opposite winding. The back face leaves the
        mesh and repeats every change made to its front face, so both sides stay together."""
        first = {}
        for tid, t in enumerate(self.tris):
            if not self.alive_tri[tid]:
                continue
            ns = tuple(self.rec_node[a] for a in t)
            o = first.get(frozenset(ns))
            if o is None:
                first[frozenset(ns)] = tid
                continue
            if o in self.twin:
                continue
            mo = [self.rec_node[a] for a in self.tris[o]]
            back = list(reversed(ns))
            if any(back[k:] + back[:k] == mo for k in range(3)):
                self.twin[o] = tid
                self.alive_tri[tid] = False
                for n in ns:
                    self.node_tris[n].discard(tid)

    def _push_all(self):
        edges = set()
        for n, tids in enumerate(self.node_tris):
            for tid in tids:
                for a in self.tris[tid]:
                    m = self.rec_node[a]
                    if m != n:
                        edges.add((min(n, m), max(n, m)))
        for a, b in sorted(edges):
            self._push(a, b)
            self._push(b, a)

    def _err(self, p, q):
        quad = [self.quadric[p][i] + self.quadric[q][i] for i in range(10)]
        return math.sqrt(max(0.0, _eval(quad, self.node_pos[q])))

    def _push(self, p, q):
        if self.locked[p] or not self.alive_node[p] or not self.alive_node[q]:
            return
        if self.strict and self.layout.skinned and self.node_raw[p][8:] != self.node_raw[q][8:]:
            return
        heapq.heappush(self.heap, (self._err(p, q), p, q, self.version[p], self.version[q]))

    def _moved_record(self, a, p, q, tids):
        """Record a (at node p) moved to node q, with its uvs re-derived there from its triangles among tids;
        None when they disagree."""
        target = self.node_pos[q]
        partners = set()
        for tid in tids:
            t = self.tris[tid]
            if a in t:
                partners.update(self.layout.uvs(self.rec[x]) for x in t if self.rec_node[x] == q)
        if len(partners) > 1:
            return None
        if partners:
            return self.layout.moved(self.rec[a], self.node_raw[q], partners.pop())
        if self.strict_seams:
            return None
        found, size = [], 0.0
        for tid in tids:
            t = self.tris[tid]
            if a not in t:
                continue
            ps = [self.node_pos[self.rec_node[x]] for x in t]
            uvs = [self.layout.uvs(self.rec[x]) for x in t]
            uv = _affine_uv(ps, uvs, target)
            if uv is None:
                continue
            found.append(uv)
            for k in range(len(uvs[0])):
                vals = [u[k] for u in uvs]
                size = max(size, max(vals) - min(vals))
        if not found:
            return None
        tol = UV_TOLERANCE * size + 1e-4
        for uv in found[1:]:
            if max(abs(uv[k] - found[0][k]) for k in range(len(uv))) > tol:
                return None
        avg = [sum(u[k] for u in found) / len(found) for k in range(len(found[0]))]
        try:
            return self.layout.moved(self.rec[a], self.node_raw[q], avg)
        except OverflowError:
            return None

    def _plan(self, p, q):
        """(triangles removed, triangles kept, new record per old record) for collapsing p into q, or None."""
        rec_node, tris = self.rec_node, self.tris
        edge, others = [], []
        for tid in sorted(self.node_tris[p]):
            (edge if any(rec_node[a] == q for a in tris[tid]) else others).append(tid)
        if not edge:
            return None
        if self.border[p] and len(edge) != 1 and (self.strict or self.border[q]):
            return None
        opposite = {rec_node[a] for tid in edge for a in tris[tid]} - {p, q}
        np_ = {rec_node[a] for tid in self.node_tris[p] for a in tris[tid]}
        nq = {rec_node[a] for tid in self.node_tris[q] for a in tris[tid]}
        if (np_ & nq) - {p, q} - opposite:
            return None
        target = self.node_pos[q]
        for tid in others:
            ps = [self.node_pos[rec_node[a]] for a in tris[tid]]
            old = _normal(*ps)
            new = _normal(*[target if rec_node[a] == p else self.node_pos[rec_node[a]] for a in tris[tid]])
            lo, ln = math.sqrt(_dot(old, old)), math.sqrt(_dot(new, new))
            if ln == 0.0 or ln <= 1e-9 * lo:
                return None
            if lo > 0.0 and _dot(old, new) / (lo * ln) < MIN_NORMAL_DOT:
                return None
        mapping = {}
        around = sorted(self.node_tris[p])
        back_others = [self.twin[tid] for tid in others if tid in self.twin]
        for faces, tids in ((others, around), (back_others, [self.twin[t] for t in around if t in self.twin])):
            for tid in faces:
                for a in tris[tid]:
                    if rec_node[a] == p and a not in mapping:
                        moved = self._moved_record(a, p, q, tids)
                        if moved is None:
                            return None
                        mapping[a] = moved
        for tid in others + back_others:
            t = tris[tid]
            old = [self.layout.uvs(self.rec[x]) for x in t]
            new = [self.layout.uvs(mapping[x]) if x in mapping else self.layout.uvs(self.rec[x]) for x in t]
            for k in range(0, self.layout.uv_halves, 2):
                ao = _uv_area(*[u[k:k + 2] for u in old])
                an = _uv_area(*[u[k:k + 2] for u in new])
                if ao != 0.0 and (an == 0.0 or (ao > 0) != (an > 0)):
                    return None
        return edge, others + back_others, mapping

    def _record_id(self, group, data):
        ids = self.rec_ids[group]
        rid = ids.get(data)
        if rid is None:
            rid = ids[data] = len(self.rec)
            self.rec.append(data)
            self.rec_group.append(group)
            self.rec_node.append(None)
        return rid

    def _collapse(self, p, q, plan):
        edge, others, mapping = plan
        for tid in edge:
            self.alive_tri[tid] = False
            self.alive_count -= 1
            for a in self.tris[tid]:
                self.node_tris[self.rec_node[a]].discard(tid)
        ids = {a: self._record_id(self.rec_group[a], data) for a, data in sorted(mapping.items())}
        for rid in ids.values():
            self.rec_node[rid] = q
        for tid in others:
            t = self.tris[tid]
            for k in range(3):
                if t[k] in ids:
                    t[k] = ids[t[k]]
            if self.alive_tri[tid]:
                self.node_tris[q].add(tid)
        self.node_tris[p].clear()
        self.alive_node[p] = False
        _add(self.quadric[q], self.quadric[p])
        self.version[q] += 1
        neighbours = sorted({self.rec_node[a] for tid in self.node_tris[q] for a in self.tris[tid]} - {q})
        for n in neighbours:
            self._push(n, q)
            self._push(q, n)

    def drop_small_pieces(self, size):
        parent = {}

        def find(x):
            while parent.setdefault(x, x) != x:
                parent[x] = parent[parent[x]]
                x = parent[x]
            return x

        live = [tid for tid, ok in enumerate(self.alive_tri) if ok]
        for tid in live:
            a, b, c = (self.rec_node[x] for x in self.tris[tid])
            parent[find(a)] = find(b)
            parent[find(b)] = find(c)
        lo, hi = {}, {}
        for n in parent:
            r, pos = find(n), self.node_pos[n]
            lo[r] = [min(u, v) for u, v in zip(lo.get(r, pos), pos)]
            hi[r] = [max(u, v) for u, v in zip(hi.get(r, pos), pos)]
        small = {r for r in lo if math.dist(lo[r], hi[r]) < size}
        for tid in live:
            if find(self.rec_node[self.tris[tid][0]]) in small:
                self.alive_tri[tid] = False
                self.alive_count -= 1
                for a in self.tris[tid]:
                    self.node_tris[self.rec_node[a]].discard(tid)
        for n in parent:
            if find(n) in small:
                self.alive_node[n] = False

    def run(self, stages):
        """stages: [(target triangle count, error limit, free, free seams)]; returns the live triangles after each,
        as (id, records)."""
        snaps = []
        for target, limit, free, seams in stages:
            loosened = False
            if (free or seams) and self.strict_seams:
                self.strict_seams = False
                loosened = True
            if free and self.strict:
                self.strict = False
                loosened = True
            if free:
                self.drop_small_pieces(2 * limit)
            if loosened:
                self.heap = []
                self._push_all()
            while self.heap and self.alive_count > target:
                err, p, q, vp, vq = self.heap[0]
                if err > limit:
                    break
                heapq.heappop(self.heap)
                if not (self.alive_node[p] and self.alive_node[q]) or self.version[p] != vp or self.version[q] != vq:
                    continue
                plan = self._plan(p, q)
                if plan is not None:
                    self._collapse(p, q, plan)
            live = [tid for tid, ok in enumerate(self.alive_tri) if ok]
            live = sorted(live + [self.twin[tid] for tid in live if tid in self.twin])
            snaps.append([(tid, tuple(self.tris[tid])) for tid in live])
        return snaps

    def lod(self, distance, snap):
        groups, by_group = [], {}
        for tid, corners in snap:
            by_group.setdefault(self.tri_group[tid], []).append(corners)
        for gi, g in enumerate(self.groups):
            if gi not in by_group:
                continue
            corners = [a for tri in by_group[gi] for a in tri]
            used = sorted(set(corners))
            remap = {old: new for new, old in enumerate(used)}
            groups.append(rmv2.Group(material=g.material, flags=g.flags, bounds=g.bounds, params=g.params,
                                     material_blob=g.material_blob,
                                     vertices=b"".join(self.rec[i] for i in used), stride=g.stride,
                                     indices=[remap[i] for i in corners], extra=b""))
        return rmv2.Lod(distance=distance, groups=groups)


def bounds_diagonal(groups):
    lo, hi = [math.inf] * 3, [-math.inf] * 3
    for g in groups:
        for i in range(g.vertex_count()):
            p = g.position(i)
            for k in range(3):
                lo[k], hi[k] = min(lo[k], p[k]), max(hi[k], p[k])
    return math.dist(lo, hi) if lo[0] != math.inf else 0.0


def make_lods(model, levels, double_sided=False):
    """levels: Level tuples, nearest first. double_sided: simplify back faces together with their front faces."""
    if len(model.lods) != 1:
        raise ValueError(f"model already has {len(model.lods)} LODs")
    lod0 = model.lods[0]
    layouts = {LAYOUTS.get((g.material, g.stride)) for g in lod0.groups}
    if None in layouts or len(layouts) != 1 or any(g.extra for g in lod0.groups):
        raise ValueError("unsupported materials " + ", ".join(f"{g.material} (stride {g.stride})" for g in lod0.groups))
    s = _Simplifier(lod0.groups, layouts.pop(), double_sided)
    total = s.alive_count + len(s.twin)
    snaps = s.run([(int(lv.share * s.alive_count), lv.max_error, lv.free, lv.seams) for lv in levels])
    if not snaps[-1] or len(snaps[-1]) > MIN_GAIN * total:
        return model
    lods = [lod0]
    for lv, snap in zip(levels, snaps):
        if len(snap) == total:
            lods.append(rmv2.Lod(distance=lv.distance, groups=lod0.groups))
        else:
            lods.append(s.lod(lv.distance, snap))
    return rmv2.Model(version=model.version, uk1=model.uk1, skeleton=model.skeleton, lods=lods)
