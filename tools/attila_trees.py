#!/usr/bin/env python3
"""Reader, writer and thinner for Total War: Attila .campaign_tree_list files (campaign-map trees).

Layout (version 3, little-endian; notes/performance/campaign_forests.md FOR-2):
  header      u32 version, f32 min x, f32 min z, f32 max x, f32 max z, u32 model count
  per model   u16 path length, ASCII path, u32 instance count, then the instances
  instance    f32 x, f32 y (height), f32 z, u8 a, u8 b, u8 c   (15 bytes; a/b/c not identified, kept as they are)

thin() keeps a share of each family's instances. Whether an instance stays depends only on its own position bytes,
so the result is the same on every PC and every run, and a lower share keeps a subset of a higher one.
"""
import collections
import hashlib
import struct

import packtool

MAIN_MAP_LIST = "campaign_maps/main_attila_map/display/trees/trees.campaign_tree_list"

Instance = collections.namedtuple("Instance", "x y z a b c")


class Model:
    def __init__(self, path, instances):
        self.path, self.instances = path, instances


class TreeList:
    def __init__(self, version, bounds, models):
        self.version, self.bounds, self.models = version, bounds, models


def _need(data, off, size):
    if off + size > len(data):
        raise ValueError(f"tree list truncated at {off}: needs {size} more bytes, file is {len(data)} bytes")


def read(data):
    _need(data, 0, 24)
    version, x0, z0, x1, z1, count = struct.unpack_from("<IffffI", data, 0)
    off, models = 24, []
    for _ in range(count):
        _need(data, off, 2)
        n = struct.unpack_from("<H", data, off)[0]
        _need(data, off + 2, n + 4)
        path = data[off + 2:off + 2 + n].decode("ascii")
        off += 2 + n
        k = struct.unpack_from("<I", data, off)[0]
        off += 4
        _need(data, off, 15 * k)
        insts = [Instance(*struct.unpack_from("<fffBBB", data, off + 15 * j)) for j in range(k)]
        off += 15 * k
        models.append(Model(path, insts))
    if off != len(data):
        raise ValueError(f"tree list ends at {off}, file is {len(data)} bytes")
    return TreeList(version, (x0, z0, x1, z1), models)


def write(tl):
    out = bytearray(struct.pack("<IffffI", tl.version, *tl.bounds, len(tl.models)))
    for m in tl.models:
        path = m.path.encode("ascii")
        out += struct.pack("<H", len(path)) + path + struct.pack("<I", len(m.instances))
        for i in m.instances:
            out += struct.pack("<fffBBB", *i)
    return bytes(out)


def family(path):
    """'RigidModels/campaign/vegetation/<family>\\<model>' -> '<family>'."""
    tail = path.replace("\\", "/").split("/vegetation/", 1)[-1]
    return tail.split("/", 1)[0]


def _score(inst):
    digest = hashlib.sha1(struct.pack("<fff", inst.x, inst.y, inst.z)).digest()
    return int.from_bytes(digest[:7], "little") / 2.0 ** 56  # exact in a double, always below 1


def thin(tl, shares, default=1.0):
    """Keep about shares[family] (default for unlisted families) of each family's instances."""
    for fam, share in list(shares.items()) + [("default", default)]:
        if not 0.0 <= share <= 1.0:
            raise ValueError(f"share for {fam} must be between 0 and 1, not {share}")
    models = []
    for m in tl.models:
        share = shares.get(family(m.path), default)
        models.append(Model(m.path, [i for i in m.instances if _score(i) < share]))
    return TreeList(tl.version, tl.bounds, models)


def vanilla_list(data_pack):
    """The main campaign map's tree list from the game's data.pack."""
    with open(data_pack, "rb") as f:
        for name, offset, size in packtool.read_index(data_pack):
            if name == MAIN_MAP_LIST:
                f.seek(offset)
                return f.read(size)
    raise ValueError(f"{data_pack} has no {MAIN_MAP_LIST}")
