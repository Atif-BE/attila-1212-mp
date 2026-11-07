#!/usr/bin/env python3
"""Reader and writer for Total War: Attila .rigid_model_v2 files (RMV2 version 6).

Layout (after RPFM's rigidmodel module, MIT):
  header   "RMV2", u32 version, u16 lod count, u16 unknown, 128-byte skeleton id      (140 bytes)
  lod table, per lod: u32 group count, u32 vertex bytes, u32 index bytes, u32 file offset of its first group,
           f32 visibility distance                                                    (20 bytes each)
  groups, lod after lod. Each group: u16 material, u16 flags, u32 group size, u32 vertex offset, u32 vertex count,
           u32 index offset, u32 index count (offsets from the group start), 24 bytes bounding box, 32 bytes shader
           parameters, the material block, the vertices, u16 indices, then any extra u16 indices up to the group size.

The material block and the vertex records are kept as bytes, so anything not edited writes back unchanged.
Static vertices of the building materials (68 default, 63 tiled dirtmap) start with the position as four f16
(x, y, z scaled by w when w is not 0) and the uv as two f16.
"""
import struct

HEADER = 140
LOD_ENTRY = 20
GROUP_HEADER = 24
BOUNDS = 24
PARAMS = 32


class Group:
    def __init__(self, material, flags, bounds, params, material_blob, vertices, stride, indices, extra):
        self.material, self.flags, self.bounds, self.params = material, flags, bounds, params
        self.material_blob, self.vertices, self.stride = material_blob, vertices, stride
        self.indices, self.extra = indices, extra

    def vertex_count(self):
        return len(self.vertices) // self.stride if self.stride else 0

    def vertex(self, i):
        return self.vertices[i * self.stride:(i + 1) * self.stride]

    def position(self, i):
        x, y, z, w = struct.unpack_from("<4e", self.vertices, i * self.stride)
        if w != 0.0:
            x, y, z = x * w, y * w, z * w
        return (x, y, z)

    def position_key(self, i):
        return self.vertices[i * self.stride:i * self.stride + 8]

    def uv(self, i):
        return struct.unpack_from("<2e", self.vertices, i * self.stride + 8)

    def _vertex_offset(self):
        return GROUP_HEADER + BOUNDS + PARAMS + len(self.material_blob)

    def size(self):
        return self._vertex_offset() + len(self.vertices) + 2 * len(self.indices) + len(self.extra)

    def to_bytes(self):
        vo = self._vertex_offset()
        io = vo + len(self.vertices)
        head = struct.pack("<HHIIIII", self.material, self.flags, self.size(), vo, self.vertex_count(), io, len(self.indices))
        return b"".join([head, self.bounds, self.params, self.material_blob, self.vertices,
                         struct.pack(f"<{len(self.indices)}H", *self.indices), self.extra])


class Lod:
    def __init__(self, distance, groups, unset_sizes=False):
        self.distance, self.groups, self.unset_sizes = distance, groups, unset_sizes


class Model:
    def __init__(self, version, uk1, skeleton, lods):
        self.version, self.uk1, self.skeleton, self.lods = version, uk1, skeleton, lods


def _read_group(data, off):
    material, flags, size, vo, vc, io, ic = struct.unpack_from("<HHIIIII", data, off)
    if not (GROUP_HEADER + BOUNDS + PARAMS <= vo <= io <= size) or off + size > len(data):
        raise ValueError(f"bad group at {off}")
    if vc and (io - vo) % vc:
        raise ValueError(f"group at {off}: vertex bytes {io - vo} do not divide into {vc} vertices")
    stride = (io - vo) // vc if vc else 0
    body = off + GROUP_HEADER
    idx_end = off + io + 2 * ic
    if idx_end > off + size:
        raise ValueError(f"group at {off}: indices run past the group")
    group = Group(material=material, flags=flags,
                  bounds=data[body:body + BOUNDS],
                  params=data[body + BOUNDS:body + BOUNDS + PARAMS],
                  material_blob=data[body + BOUNDS + PARAMS:off + vo],
                  vertices=data[off + vo:off + io], stride=stride,
                  indices=list(struct.unpack_from(f"<{ic}H", data, off + io)),
                  extra=data[idx_end:off + size])
    return group, size


def read(data):
    data = bytes(data)
    if data[:4] != b"RMV2":
        raise ValueError("not an RMV2 file")
    version, lod_count, uk1 = struct.unpack_from("<IHH", data, 4)
    if version != 6:
        raise ValueError(f"RMV2 version {version} is not supported")
    skeleton = data[12:HEADER]
    lods = []
    entries = [struct.unpack_from("<IIIIf", data, HEADER + LOD_ENTRY * i) for i in range(lod_count)]
    for groups_n, vsize, isize, start, distance in entries:
        off, groups = start, []
        for _ in range(groups_n):
            g, size = _read_group(data, off)
            groups.append(g)
            off += size
        lods.append(Lod(distance=distance, groups=groups, unset_sizes=(vsize == 0 and isize == 0)))
    model = Model(version=version, uk1=uk1, skeleton=skeleton, lods=lods)
    return model


def write(model):
    table, body = bytearray(), bytearray()
    first = HEADER + LOD_ENTRY * len(model.lods)
    for lod in model.lods:
        start = first + len(body)
        vsize = sum(len(g.vertices) for g in lod.groups)
        isize = sum(2 * len(g.indices) + len(g.extra) for g in lod.groups)
        if lod.unset_sizes:
            vsize = isize = 0
        table += struct.pack("<IIIIf", len(lod.groups), vsize, isize, start, lod.distance)
        for g in lod.groups:
            body += g.to_bytes()
    head = b"RMV2" + struct.pack("<IHH", model.version, len(model.lods), model.uk1) + model.skeleton
    return bytes(head + table + body)
