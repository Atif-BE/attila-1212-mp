"""Tests for tools/rmv2_lod.py (run: python -m unittest discover -s tools -p "test_*.py")."""
import collections
import math
import os
import struct
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import attila_rmv2 as rmv2  # noqa: E402
import rmv2_lod  # noqa: E402
from test_attila_rmv2 import vertex  # noqa: E402

L = rmv2_lod.Level
STRICT = [L(200.0, 0.66, 0.01, False), L(400.0, 0.38, 0.03, False), L(500.0, 0.18, 0.06, False), L(1000.0, 0.037, 0.15, False)]
LEVELS = [L(200.0, 0.66, 0.01, False), L(400.0, 0.38, 0.03, False), L(500.0, 0.18, 0.06, True), L(1000.0, 0.037, 0.15, True)]


def make_group(material, verts, tris, blob=b"M" * 40):
    return rmv2.Group(material=material, flags=0, bounds=struct.pack("<6f", -1, -1, -1, 1, 1, 1), params=b"P" * 32,
                      material_blob=blob, vertices=b"".join(verts), stride=len(verts[0]) if verts else 32,
                      indices=[i for t in tris for i in t], extra=b"")


def face_grid(n, corner, du, dv, uv_offset=0.0):
    """n x n quads on one face, with its own vertices (a hard edge at the face border, as buildings have)."""
    verts, tris = [], []
    for j in range(n + 1):
        for i in range(n + 1):
            p = [corner[k] + du[k] * i / n + dv[k] * j / n for k in range(3)]
            verts.append(vertex(*p, u=uv_offset + i / n, v=j / n))
    for j in range(n):
        for i in range(n):
            a = j * (n + 1) + i
            b, c, d = a + 1, a + n + 1, a + n + 2
            tris += [(a, b, d), (a, d, c)]
    return verts, tris


def merge(parts):
    verts, tris = [], []
    for v, t in parts:
        base = len(verts)
        verts += v
        tris += [(a + base, b + base, c + base) for a, b, c in t]
    return verts, tris


def cube(n):
    """A 2 x 2 x 2 cube, outward winding, sides in a material 68 group and top/bottom in a material 63 group."""
    faces = {
        "+x": ((1, -1, -1), (0, 2, 0), (0, 0, 2)), "-x": ((-1, -1, -1), (0, 0, 2), (0, 2, 0)),
        "+y": ((-1, 1, -1), (0, 0, 2), (2, 0, 0)), "-y": ((-1, -1, -1), (2, 0, 0), (0, 0, 2)),
        "+z": ((-1, -1, 1), (2, 0, 0), (0, 2, 0)), "-z": ((-1, -1, -1), (0, 2, 0), (2, 0, 0)),
    }
    sides = merge([face_grid(n, *faces[k]) for k in ("+x", "-x", "+z", "-z")])
    caps = merge([face_grid(n, *faces[k]) for k in ("+y", "-y")])
    groups = [make_group(68, *sides), make_group(63, *caps, blob=b"N" * 12)]
    return rmv2.Model(version=6, uk1=0, skeleton=bytes(128), lods=[rmv2.Lod(distance=100.0, groups=groups)])


def plane_with_seam(n):
    """A flat 2 x 2 square split into two halves that share positions but not uvs along the middle."""
    left = face_grid(n, (-1, -1, 0), (1, 0, 0), (0, 2, 0))
    right = face_grid(n, (0, -1, 0), (1, 0, 0), (0, 2, 0), uv_offset=5.0)
    return rmv2.Model(version=6, uk1=0, skeleton=bytes(128),
                      lods=[rmv2.Lod(distance=100.0, groups=[make_group(68, *merge([left, right]))])])


def unwelded_plane(n):
    """A flat 4 x 4 square where every triangle has its own three records and its own uv island."""
    verts, tris = [], []
    grid_v, grid_t = face_grid(n, (0, 0, 0), (4, 0, 0), (0, 4, 0))
    for k, (a, b, c) in enumerate(grid_t):
        for i in (a, b, c):
            x, y, _, _ = struct.unpack_from("<4e", grid_v[i])
            verts.append(vertex(x, y, 0.0, u=x / 4 + 2 * k, v=y / 4))
        tris.append((3 * k, 3 * k + 1, 3 * k + 2))
    return rmv2.Model(version=6, uk1=0, skeleton=bytes(128), lods=[rmv2.Lod(distance=100.0, groups=[make_group(68, verts, tris)])])


def sphere(rings, segs):
    verts, tris = [], []
    for r in range(rings + 1):
        th = math.pi * r / rings
        for s in range(segs + 1):
            ph = 2 * math.pi * s / segs
            verts.append(vertex(math.sin(th) * math.cos(ph), math.cos(th), math.sin(th) * math.sin(ph), u=s / segs, v=r / rings))
    for r in range(rings):
        for s in range(segs):
            a = r * (segs + 1) + s
            b, c, d = a + 1, a + segs + 1, a + segs + 2
            if r > 0:
                tris.append((a, b, c))
            if r < rings - 1:
                tris.append((b, d, c))
    return rmv2.Model(version=6, uk1=0, skeleton=bytes(128), lods=[rmv2.Lod(distance=100.0, groups=[make_group(68, verts, tris)])])


def triangles(group):
    return [tuple(group.position(i) for i in group.indices[k:k + 3]) for k in range(0, len(group.indices), 3)]


def tri_count(lod):
    return sum(len(g.indices) // 3 for g in lod.groups)


def signed_volume(lod):
    vol = 0.0
    for g in lod.groups:
        for a, b, c in triangles(g):
            vol += (a[0] * (b[1] * c[2] - b[2] * c[1]) - a[1] * (b[0] * c[2] - b[2] * c[0]) + a[2] * (b[0] * c[1] - b[1] * c[0])) / 6
    return vol


def edge_use(lod):
    use = collections.Counter()
    for g in lod.groups:
        for t in triangles(g):
            for k in range(3):
                use[frozenset((t[k], t[(k + 1) % 3]))] += 1
    return use


def area(lod):
    total = 0.0
    for g in lod.groups:
        for a, b, c in triangles(g):
            u = [b[k] - a[k] for k in range(3)]
            v = [c[k] - a[k] for k in range(3)]
            cr = (u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0])
            total += math.sqrt(sum(x * x for x in cr)) / 2
    return total


class CubeTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.src = cube(8)
        cls.out = rmv2_lod.make_lods(cls.src, LEVELS)

    def test_lod0_is_unchanged(self):
        self.assertIs(self.out.lods[0].groups, self.src.lods[0].groups)
        self.assertEqual(rmv2.write(rmv2.Model(6, 0, bytes(128), [self.out.lods[0]])), rmv2.write(self.src))

    def test_flat_faces_reduce_to_the_far_level(self):
        self.assertEqual([lod.distance for lod in self.out.lods], [100.0, 200.0, 400.0, 500.0, 1000.0])
        counts = [tri_count(lod) for lod in self.out.lods]
        self.assertEqual(counts[0], 6 * 8 * 8 * 2)
        self.assertEqual(counts, sorted(counts, reverse=True))
        self.assertLessEqual(counts[1], 0.66 * counts[0])
        self.assertLessEqual(counts[-1], int(0.037 * counts[0]))

    def test_every_level_stays_closed_and_keeps_its_volume(self):
        for lod in self.out.lods[1:]:
            self.assertTrue(all(n == 2 for n in edge_use(lod).values()))
            self.assertAlmostEqual(signed_volume(lod), 8.0, places=3)

    def test_records_keep_their_group_normals_and_an_original_position(self):
        for lod in self.out.lods[1:]:
            self.assertEqual([g.material for g in lod.groups], [68, 63])
            for g, orig in zip(lod.groups, self.src.lods[0].groups):
                tails = {orig.vertex(i)[16:] for i in range(orig.vertex_count())}
                positions = {orig.vertex(i)[:8] for i in range(orig.vertex_count())}
                self.assertTrue(all(g.vertex(i)[16:] in tails for i in range(g.vertex_count())))
                self.assertTrue(all(g.vertex(i)[:8] in positions for i in range(g.vertex_count())))
                self.assertTrue(all(i < g.vertex_count() for i in g.indices))
                self.assertEqual(len(set(g.indices)), g.vertex_count())
                self.assertEqual((g.material_blob, g.params, g.bounds), (orig.material_blob, orig.params, orig.bounds))

    def test_planar_texture_mapping_stays_put(self):
        side = self.out.lods[-1].groups[0]
        for i in range(side.vertex_count()):
            x, y, z = side.position(i)
            u, v = side.uv(i)
            if abs(x - 1) < 1e-6 and 0 < y < 1 and 0 < z < 1:
                self.assertAlmostEqual(u, (y + 1) / 2, delta=2e-3)
                self.assertAlmostEqual(v, (z + 1) / 2, delta=2e-3)

    def test_output_is_reproducible(self):
        again = rmv2_lod.make_lods(cube(8), LEVELS)
        self.assertEqual(rmv2.write(again), rmv2.write(self.out))
        self.assertEqual(rmv2.write(rmv2.read(rmv2.write(self.out))), rmv2.write(self.out))


class SeamTest(unittest.TestCase):
    def test_a_uv_seam_and_the_border_stay_whole_in_strict_levels(self):
        src = plane_with_seam(6)
        out = rmv2_lod.make_lods(src, STRICT)
        self.assertLess(tri_count(out.lods[-1]), tri_count(src.lods[0]) / 4)
        for lod in out.lods[1:]:
            self.assertAlmostEqual(area(lod), 4.0, places=4)
            border = [e for e, n in edge_use(lod).items() if n == 1]
            perimeter = sum(math.dist(*tuple(e)) for e in border)
            self.assertAlmostEqual(perimeter, 8.0, places=4)
            g = lod.groups[0]
            for k in range(0, len(g.indices), 3):
                us = [g.uv(i)[0] for i in g.indices[k:k + 3]]
                self.assertTrue(all(u <= 1.0 for u in us) or all(u >= 5.0 for u in us))


class FreeSeamTest(unittest.TestCase):
    SEAMS = [L(200.0, 0.66, 0.06, False, True), L(1000.0, 0.0, 0.06, False, True)]

    def test_level_seams_default_to_strict(self):
        self.assertFalse(L(200.0, 0.66, 0.06, False).seams)

    def test_free_seams_reduce_an_unwelded_surface_and_keep_its_border(self):
        src = unwelded_plane(4)
        out = rmv2_lod.make_lods(src, self.SEAMS)
        self.assertLessEqual(tri_count(out.lods[1]), 0.66 * tri_count(src.lods[0]))
        for lod in out.lods[1:]:
            self.assertAlmostEqual(area(lod), 16.0, places=4)
            border = [e for e, n in edge_use(lod).items() if n == 1]
            self.assertAlmostEqual(sum(math.dist(*tuple(e)) for e in border), 16.0, places=4)

    def test_free_seams_keep_each_record_on_its_own_mapping(self):
        out = rmv2_lod.make_lods(unwelded_plane(4), self.SEAMS)
        for lod in out.lods[1:]:
            g = lod.groups[0]
            for i in range(g.vertex_count()):
                x, y, _ = g.position(i)
                u, v = g.uv(i)
                self.assertAlmostEqual(v, y / 4, delta=2e-3)
                offset = u - x / 4
                self.assertAlmostEqual(offset, 2 * round(offset / 2), delta=2e-2)

    def test_free_seams_keep_the_open_border_on_its_line(self):
        out = rmv2_lod.make_lods(plane_with_seam(6), self.SEAMS)
        for lod in out.lods[1:]:
            self.assertAlmostEqual(area(lod), 4.0, places=4)
            border = [e for e, n in edge_use(lod).items() if n == 1]
            self.assertAlmostEqual(sum(math.dist(*tuple(e)) for e in border), 8.0, places=4)

    def test_free_seams_drop_no_small_pieces(self):
        src = with_speck(cube(8), 0.1, 5.0)
        out = rmv2_lod.make_lods(src, [L(200.0, 0.66, 0.2, False, True), L(1000.0, 0.037, 0.15, False, True)])
        self.assertEqual(len(out.lods), 3)
        for lod in out.lods:
            self.assertTrue(any(g.position(i)[0] > 4 for g in lod.groups for i in range(g.vertex_count())))


class CurvedTest(unittest.TestCase):
    def test_a_tight_error_limit_holds_back_a_round_surface(self):
        src = sphere(16, 24)
        out = rmv2_lod.make_lods(src, [L(200.0, 0.1, 0.04, False)])
        counts = [tri_count(lod) for lod in out.lods]
        self.assertEqual(len(counts), 2)
        self.assertGreater(counts[1], 0.3 * counts[0])

    def test_levels_keep_the_shape(self):
        src = sphere(16, 24)
        out = rmv2_lod.make_lods(src, LEVELS)
        v0 = signed_volume(src.lods[0])
        counts = [tri_count(lod) for lod in out.lods]
        self.assertEqual(counts, sorted(counts, reverse=True))
        self.assertGreaterEqual(len(out.lods), 4)
        self.assertLess(counts[-1], 0.5 * counts[0])
        for lod in out.lods[1:]:
            keep = 0.95
            self.assertGreater(signed_volume(lod) / v0, keep)
            for g in lod.groups:
                for t in triangles(g):
                    self.assertGreater(math.dist(t[0], t[1]) * math.dist(t[1], t[2]) * math.dist(t[2], t[0]), 0)


def with_speck(model, size, offset):
    """model plus a separate small cube in its first group."""
    speck = cube(1)
    g, s = model.lods[0].groups[0], speck.lods[0].groups[0]
    verts = [g.vertex(i) for i in range(g.vertex_count())]
    tris = [tuple(g.indices[k:k + 3]) for k in range(0, len(g.indices), 3)]
    base = len(verts)
    for i in range(s.vertex_count()):
        x, y, z = s.position(i)
        verts.append(vertex(offset + x * size / 2, y * size / 2, z * size / 2))
    tris += [tuple(base + i for i in s.indices[k:k + 3]) for k in range(0, len(s.indices), 3)]
    model.lods[0].groups[0] = make_group(g.material, verts, tris)
    return model


class FreeLevelTest(unittest.TestCase):
    def test_only_free_levels_drop_small_pieces(self):
        src = with_speck(cube(8), 0.1, 5.0)
        levels = [L(200.0, 0.66, 0.2, False), L(500.0, 0.18, 0.06, True), L(1000.0, 0.037, 0.15, True)]
        out = rmv2_lod.make_lods(src, levels)

        def has_speck(lod):
            return any(g.position(i)[0] > 4 for g in lod.groups for i in range(g.vertex_count()))

        self.assertTrue(has_speck(src.lods[0]))
        self.assertEqual([lod.distance for lod in out.lods], [100.0, 200.0, 500.0, 1000.0])
        self.assertEqual([has_speck(lod) for lod in out.lods], [True, True, True, False])

    def test_a_free_level_retries_edges_a_strict_level_refused(self):
        src = unwelded_plane(4)
        out = rmv2_lod.make_lods(src, [L(200.0, 0.66, 0.06, False), L(1000.0, 0.0, 0.06, True)])
        self.assertEqual(len(out.lods), 3)
        self.assertEqual(tri_count(out.lods[1]), tri_count(src.lods[0]))
        self.assertLessEqual(tri_count(out.lods[2]), 4)
        self.assertAlmostEqual(area(out.lods[2]), 16.0, places=4)

    def test_free_levels_make_no_bowtie_across_a_strip(self):
        """Two quads in a row; collapsing the bottom middle point onto the top middle one along the interior edge
        passes the link condition and flips nothing, but would leave two triangles touching at one point."""
        pts = [(0, 0), (1, 0), (2, 0), (0, 1), (1, 1), (2, 1)]
        verts = [vertex(x, y, 0.0, u=x, v=y) for x, y in pts]
        s = rmv2_lod._Simplifier([make_group(68, verts, [(0, 1, 4), (0, 4, 3), (1, 2, 5), (1, 5, 4)])])
        s.strict = False
        bottom, top, corner = s.rec_node[1], s.rec_node[4], s.rec_node[2]
        self.assertIsNone(s._plan(bottom, top))
        self.assertIsNotNone(s._plan(corner, bottom))


class UvTest(unittest.TestCase):
    @staticmethod
    def fan(q_uv2):
        """A centre point and four around it; uv set 1 follows the positions, uv set 2 is given for the first ring point."""
        ring = [(1, 0), (0, 1), (-1, 0), (0, -1)]
        uv2 = [(0, 0), q_uv2, (0, 1), (-1, 0), (0, -1)]
        pts = [(0, 0)] + ring
        verts = [struct.pack("<4e2e2e", x, y, 0, 1, x, y, *uv2[i]) + bytes([128, 255, 128, 0] * 3) + bytes(4)
                 for i, (x, y) in enumerate(pts)]
        group = make_group(68, verts, [(0, 1, 2), (0, 2, 3), (0, 3, 4), (0, 4, 1)])
        s = rmv2_lod._Simplifier([group])
        centre = s.rec_node[0]
        target = s.rec_node[1]
        return s, centre, target

    def test_a_collapse_that_flips_only_uv_set_2_is_refused(self):
        s, p, q = self.fan((1, 0))
        self.assertIsNotNone(s._plan(p, q))
        s, p, q = self.fan((-2, 2))
        self.assertIsNone(s._plan(p, q))


class SameLevelTest(unittest.TestCase):
    def test_a_level_that_gains_nothing_repeats_the_one_before(self):
        src = sphere(16, 24)
        out = rmv2_lod.make_lods(src, [L(200.0, 0.99, 0.0001, False), L(400.0, 0.5, 0.05, False)])
        self.assertEqual([lod.distance for lod in out.lods], [100.0, 200.0, 400.0])
        counts = [tri_count(lod) for lod in out.lods]
        self.assertEqual(counts[0], counts[1])
        self.assertLess(counts[2], counts[1])
        self.assertIs(out.lods[0].groups, src.lods[0].groups)


class SmallModelTest(unittest.TestCase):
    def test_a_plain_box_gets_no_new_levels(self):
        src = cube(1)
        self.assertIs(rmv2_lod.make_lods(src, LEVELS), src)

    def test_a_last_level_saving_under_a_tenth_leaves_the_model_alone(self):
        src = sphere(16, 24)
        self.assertIs(rmv2_lod.make_lods(src, [L(200.0, 0.95, 1.0, False)]), src)
        self.assertIs(rmv2_lod.make_lods(src, [L(200.0, 0.99, 1.0, False), L(400.0, 0.92, 1.0, False)]), src)
        self.assertEqual(len(rmv2_lod.make_lods(src, [L(200.0, 0.85, 1.0, False)]).lods), 2)


def to_weighted(model, skin):
    """model's static records as weighted ones (material 65, 28 bytes): position, the 4 skin bytes skin(position)
    gives (2 bone indices, weight, pad), normal, uv set 1, tangent, bitangent."""
    groups = []
    for g in model.lods[0].groups:
        verts = []
        for i in range(g.vertex_count()):
            v = g.vertex(i)
            verts.append(v[:8] + skin(g.position(i)) + v[16:20] + v[8:12] + v[20:28])
        tris = [tuple(g.indices[k:k + 3]) for k in range(0, len(g.indices), 3)]
        groups.append(make_group(65, verts, tris, blob=g.material_blob))
    return rmv2.Model(version=6, uk1=0, skeleton=b"rome_man_game" + bytes(115),
                      lods=[rmv2.Lod(distance=100.0, groups=groups)])


LOWER, UPPER, JOINT = bytes([0, 0, 255, 0]), bytes([1, 1, 255, 0]), bytes([0, 1, 127, 0])
UNIT = [L(100.0, 0.55, 0.03, False), L(200.0, 0.28, 0.06, False), L(400.0, 0.12, 0.12, True)]


def two_bones(pos):
    return JOINT if abs(pos[1]) < 1e-3 else UPPER if pos[1] > 0 else LOWER


def node_edge_use(lod):
    """Edge use keyed by a record's position and skin bytes, the parts that move it when the model animates."""
    use = collections.Counter()
    for g in lod.groups:
        for k in range(0, len(g.indices), 3):
            t = [(g.position(i), g.vertex(i)[8:12]) for i in g.indices[k:k + 3]]
            for j in range(3):
                use[frozenset((t[j], t[(j + 1) % 3]))] += 1
    return use


class WeightedTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.src = to_weighted(sphere(16, 24), two_bones)
        cls.out = rmv2_lod.make_lods(cls.src, UNIT)

    def test_levels_reduce_and_keep_the_shape(self):
        counts = [tri_count(lod) for lod in self.out.lods]
        self.assertEqual(len(counts), 4)
        self.assertEqual(counts, sorted(counts, reverse=True))
        self.assertLess(counts[-1], 0.5 * counts[0])
        v0 = signed_volume(self.src.lods[0])
        for lod in self.out.lods[1:]:
            self.assertGreater(signed_volume(lod) / v0, 0.9)

    def test_every_level_stays_closed_in_any_pose(self):
        for lod in self.out.lods:
            self.assertTrue(all(n == 2 for n in node_edge_use(lod).values()))

    def test_records_keep_an_original_position_with_its_own_skin_and_their_own_normals(self):
        orig = self.src.lods[0].groups[0]
        nodes = {orig.vertex(i)[:12] for i in range(orig.vertex_count())}
        normals = {orig.vertex(i)[12:16] for i in range(orig.vertex_count())}
        tails = {orig.vertex(i)[20:] for i in range(orig.vertex_count())}
        for lod in self.out.lods[1:]:
            g = lod.groups[0]
            self.assertEqual((g.material, g.stride), (65, 28))
            for i in range(g.vertex_count()):
                v = g.vertex(i)
                self.assertIn(v[:12], nodes)
                self.assertIn(v[12:16], normals)
                self.assertIn(v[20:], tails)

    def test_strict_levels_keep_the_joint_between_the_bones(self):
        for lod in self.out.lods[1:3]:
            g = lod.groups[0]
            for k in range(0, len(g.indices), 3):
                skins = {g.vertex(i)[8:12] for i in g.indices[k:k + 3]}
                self.assertFalse({LOWER, UPPER} <= skins)

    def test_planar_texture_mapping_stays_put(self):
        out = rmv2_lod.make_lods(to_weighted(cube(8), lambda p: LOWER), UNIT)
        side = out.lods[-1].groups[0]
        for i in range(side.vertex_count()):
            x, y, z = side.position(i)
            u, v = struct.unpack_from("<2e", side.vertex(i), 16)
            if abs(x - 1) < 1e-6 and 0 < y < 1 and 0 < z < 1:
                self.assertAlmostEqual(u, (y + 1) / 2, delta=2e-3)
                self.assertAlmostEqual(v, (z + 1) / 2, delta=2e-3)
        self.assertAlmostEqual(signed_volume(out.lods[-1]), 8.0, places=3)

    def test_output_is_reproducible(self):
        again = rmv2_lod.make_lods(to_weighted(sphere(16, 24), two_bones), UNIT)
        self.assertEqual(rmv2.write(again), rmv2.write(self.out))

    def test_weighted_and_static_groups_together_are_refused(self):
        m = cube(2)
        m.lods[0].groups[0] = to_weighted(m, lambda p: LOWER).lods[0].groups[0]
        with self.assertRaisesRegex(ValueError, "unsupported materials 65 .stride 28., 63"):
            rmv2_lod.make_lods(m, UNIT)


FRONT, BACK = bytes([128, 255, 128, 0]), bytes([128, 1, 128, 0])  # normals


def double_sided_sheet(n):
    """A weighted 2 x 2 sheet bent into a roof along x = 0, with a back face for every triangle: the same nodes in
    opposite winding, records of their own with the normal flipped and the uv shifted by 3."""
    verts, tris = face_grid(n, (-1, -1, 0), (2, 0, 0), (0, 2, 0))
    verts = [struct.pack("<4e", x, y, 0.5 - 0.5 * abs(x), w) + v[8:]
             for v in verts for x, y, _, w in [struct.unpack_from("<4e", v)]]
    back = [v[:8] + struct.pack("<e", struct.unpack_from("<e", v, 8)[0] + 3.0) + v[10:16]
            + BACK + v[20:] for v in verts]
    base = len(verts)
    model = rmv2.Model(version=6, uk1=0, skeleton=bytes(128), lods=[rmv2.Lod(distance=100.0, groups=[
        make_group(68, verts + back, tris + [(base + a, base + c, base + b) for a, b, c in tris])])])
    return to_weighted(model, lambda p: LOWER)


def faces(group):
    """Each triangle as (its position+skin nodes in a canonical rotation, its records)."""
    out = []
    for k in range(0, len(group.indices), 3):
        recs = [group.vertex(i) for i in group.indices[k:k + 3]]
        nodes = [(group.position(i), group.vertex(i)[8:12]) for i in group.indices[k:k + 3]]
        r = nodes.index(min(nodes))
        out.append((tuple(nodes[r:] + nodes[:r]), recs))
    return out


class DoubleSidedTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.src = double_sided_sheet(8)
        cls.out = rmv2_lod.make_lods(cls.src, UNIT, double_sided=True)

    def test_without_pairing_the_sheet_is_left_alone(self):
        self.assertIs(rmv2_lod.make_lods(self.src, UNIT), self.src)

    def test_with_pairing_it_reduces(self):
        counts = [tri_count(lod) for lod in self.out.lods]
        self.assertEqual(len(counts), 4)
        self.assertLessEqual(counts[1], 0.55 * counts[0])
        self.assertLessEqual(counts[-1], 0.12 * counts[0] + 2)

    def test_every_front_face_keeps_its_back_face(self):
        for lod in self.out.lods[1:]:
            front, back = collections.Counter(), collections.Counter()
            for (a, b, c), recs in faces(lod.groups[0]):
                sides = {r[12:16] for r in recs}
                self.assertIn(sides, ({FRONT}, {BACK}))
                if sides == {FRONT}:
                    front[(a, b, c)] += 1
                else:
                    back[(a, c, b)] += 1  # reversed winding, still starting at the smallest node
            self.assertEqual(front, back)

    def test_both_sides_keep_their_area_and_uv_mapping(self):
        for lod in self.out.lods[1:]:
            g = lod.groups[0]
            self.assertAlmostEqual(area(lod), area(self.src.lods[0]), places=4)
            for i in range(g.vertex_count()):
                x, y, _ = g.position(i)
                u, v = struct.unpack_from("<2e", g.vertex(i), 16)
                shift = 3.0 if g.vertex(i)[12:16] == BACK else 0.0
                self.assertAlmostEqual(u, (x + 1) / 2 + shift, delta=2e-3)
                self.assertAlmostEqual(v, (y + 1) / 2, delta=2e-3)


def skin_seam(n):
    """A weighted 2 x 2 plane, the left half on bone 0 and the right half on bone 1, split along x = 0 into two
    pieces whose records share positions there (right half uv shifted by 5)."""
    left = face_grid(n, (-1, -1, 0), (1, 0, 0), (0, 2, 0))
    right = face_grid(n, (0, -1, 0), (1, 0, 0), (0, 2, 0), uv_offset=5.0)
    model = rmv2.Model(version=6, uk1=0, skeleton=bytes(128), lods=[rmv2.Lod(distance=100.0, groups=[
        make_group(68, *merge([left, right]))])])
    flat = model.lods[0].groups[0]
    split = len(left[0])
    verts = [flat.vertex(i) for i in range(flat.vertex_count())]
    model = to_weighted(model, lambda p: LOWER)
    g = model.lods[0].groups[0]
    g.vertices = b"".join(g.vertex(i)[:8] + (UPPER if i >= split else LOWER) + g.vertex(i)[12:]
                          for i in range(len(verts)))
    return model


class SkinTest(unittest.TestCase):
    def test_coincident_records_with_different_skins_are_separate_nodes(self):
        src = skin_seam(4)
        s = rmv2_lod._Simplifier(src.lods[0].groups, rmv2_lod.WEIGHTED)
        self.assertEqual(len(s.node_pos), 2 * 5 * 5)
        out = rmv2_lod.make_lods(src, UNIT)
        self.assertGreater(len(out.lods), 1)
        for lod in out.lods[1:]:
            g = lod.groups[0]
            for i in range(g.vertex_count()):
                u = struct.unpack_from("<e", g.vertex(i), 16)[0]
                self.assertEqual(g.vertex(i)[8:12], UPPER if u >= 5.0 else LOWER)

    def test_strict_levels_never_queue_a_collapse_between_different_skins(self):
        s = rmv2_lod._Simplifier(to_weighted(sphere(8, 12), two_bones).lods[0].groups, rmv2_lod.WEIGHTED)
        skin = [raw[8:] for raw in s.node_raw]
        self.assertTrue(s.heap)
        self.assertTrue(all(skin[p] == skin[q] for _, p, q, _, _ in s.heap))
        s.strict = False
        s.heap = []
        s._push_all()
        self.assertTrue(any(skin[p] != skin[q] for _, p, q, _, _ in s.heap))


class TwinPairingTest(unittest.TestCase):
    def test_only_opposite_winding_pairs(self):
        verts = [vertex(0, 0, 0), vertex(1, 0, 0), vertex(0, 1, 0), vertex(0, 0, 0, u=1), vertex(1, 0, 0, u=1),
                 vertex(0, 1, 0, u=1)]
        same = rmv2_lod._Simplifier([make_group(68, verts, [(0, 1, 2), (4, 5, 3)])], double_sided=True)
        self.assertEqual(same.twin, {})
        back = rmv2_lod._Simplifier([make_group(68, verts, [(0, 1, 2), (3, 5, 4)])], double_sided=True)
        self.assertEqual(back.twin, {0: 1})


class RefusalTest(unittest.TestCase):
    def test_an_index_past_its_group_is_refused(self):
        m = cube(1)
        m.lods[0].groups[0].indices[0] = 999
        with self.assertRaisesRegex(ValueError, "index 999"):
            rmv2_lod.make_lods(m, LEVELS)

    def test_only_single_lod_static_building_models(self):
        m = cube(2)
        m.lods.append(m.lods[0])
        with self.assertRaisesRegex(ValueError, "already has 2 LODs"):
            rmv2_lod.make_lods(m, LEVELS)
        m = cube(2)
        m.lods[0].groups[0].material = 65
        with self.assertRaisesRegex(ValueError, "unsupported materials 65 .stride 32"):
            rmv2_lod.make_lods(m, LEVELS)


if __name__ == "__main__":
    unittest.main()
