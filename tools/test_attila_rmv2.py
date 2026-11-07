"""Tests for tools/attila_rmv2.py (run: python -m unittest discover -s tools -p "test_*.py").

The hand-built model checks the layout. RealModels round-trips 1212's battle-building models when source-packs/ is
present, or when MPFIX_CC_PACK names "Custom cities beta.pack" (git worktrees have no source-packs/).
"""
import os
import struct
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import attila_rmv2 as rmv2  # noqa: E402
import packtool  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def vertex(x, y, z, u=0.0, v=0.0, w=1.0):
    return struct.pack("<4e2e2e", x, y, z, w, u, v, 0.0, 0.0) + bytes([128, 255, 128, 0] * 3) + bytes(4)


def group(material=68, verts=(), indices=(), blob=b"M" * 40):
    return rmv2.Group(material=material, flags=0, bounds=struct.pack("<6f", 0, 0, 0, 1, 1, 1), params=b"P" * 32,
                      material_blob=blob, vertices=b"".join(verts), stride=32, indices=list(indices), extra=b"")


def tiny_model():
    g1 = group(verts=[vertex(0, 0, 0), vertex(1, 0, 0), vertex(0, 1, 0)], indices=[0, 1, 2])
    g2 = group(material=63, verts=[vertex(0, 0, 1), vertex(1, 0, 1), vertex(0, 1, 1), vertex(1, 1, 1)],
               indices=[0, 1, 2, 2, 1, 3], blob=b"N" * 12)
    return rmv2.Model(version=6, uk1=0, skeleton=bytes(128), lods=[rmv2.Lod(distance=100.0, groups=[g1, g2])])


class LayoutTest(unittest.TestCase):
    def test_header_and_lod_table(self):
        data = rmv2.write(tiny_model())
        self.assertEqual(data[:4], b"RMV2")
        self.assertEqual(struct.unpack_from("<IHH", data, 4), (6, 1, 0))
        groups, vsize, isize, start, dist = struct.unpack_from("<IIIIf", data, 140)
        self.assertEqual((groups, vsize, isize, start, dist), (2, 7 * 32, 9 * 2, 160, 100.0))

    def test_group_header_offsets_are_from_the_group_start(self):
        data = rmv2.write(tiny_model())
        mat, flags, size, vo, vc, io, ic = struct.unpack_from("<HHIIIII", data, 160)
        self.assertEqual((mat, flags, vc, ic), (68, 0, 3, 3))
        self.assertEqual(vo, 24 + 24 + 32 + 40)
        self.assertEqual(io, vo + 3 * 32)
        self.assertEqual(size, io + 3 * 2)
        self.assertEqual(struct.unpack_from("<H", data, 160 + size)[0], 63)

    def test_round_trip(self):
        data = rmv2.write(tiny_model())
        self.assertEqual(rmv2.write(rmv2.read(data)), data)
        m = rmv2.read(data)
        self.assertEqual(m.lods[0].groups[1].indices, [0, 1, 2, 2, 1, 3])
        self.assertEqual(m.lods[0].groups[1].material_blob, b"N" * 12)

    def test_second_lod_starts_after_the_first(self):
        m = tiny_model()
        m.lods.append(rmv2.Lod(distance=400.0, groups=[m.lods[0].groups[0]]))
        data = rmv2.write(m)
        first = struct.unpack_from("<IIIIf", data, 140)
        second = struct.unpack_from("<IIIIf", data, 160)
        self.assertEqual(first[3], 180)
        group_sizes = sum(g.size() for g in m.lods[0].groups)
        self.assertEqual(second[3], 180 + group_sizes)
        self.assertEqual(second[4], 400.0)
        self.assertEqual(rmv2.write(rmv2.read(data)), data)

    def test_positions_are_scaled_by_w(self):
        g = group(verts=[vertex(1.5, -2.0, 0.25, w=2.0), vertex(3, 4, 5, w=0.0)], indices=[])
        self.assertEqual(g.position(0), (3.0, -4.0, 0.5))
        self.assertEqual(g.position(1), (3.0, 4.0, 5.0))

    def test_rejects_other_files(self):
        with self.assertRaisesRegex(ValueError, "not an RMV2"):
            rmv2.read(b"XXXX" + bytes(200))
        with self.assertRaisesRegex(ValueError, "version 7"):
            rmv2.read(b"RMV2" + struct.pack("<I", 7) + bytes(200))


def custom_cities_pack():
    path = os.environ.get("MPFIX_CC_PACK") or os.path.join(ROOT, "source-packs", "Custom cities beta.pack")
    return path if os.path.exists(path) else None


@unittest.skipUnless(custom_cities_pack(), "1212's Custom cities pack is not available")
class RealModels(unittest.TestCase):
    def test_every_building_model_round_trips_byte_for_byte(self):
        path = custom_cities_pack()
        count = 0
        with open(path, "rb") as f:
            for name, offset, size in packtool.read_index(path):
                n = name.lower()
                if not (n.startswith("rigidmodels/buildings/") and n.endswith(".rigid_model_v2")):
                    continue
                f.seek(offset)
                data = f.read(size)
                with self.subTest(name=name):
                    self.assertEqual(rmv2.write(rmv2.read(data)), data)
                count += 1
        self.assertGreaterEqual(count, 133)


if __name__ == "__main__":
    unittest.main()
