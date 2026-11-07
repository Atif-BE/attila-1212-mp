"""Tests for tools/gen_building_lods.py (run: python -m unittest discover -s tools -p "test_*.py")."""
import os
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import attila_rmv2 as rmv2  # noqa: E402
import rmv2_lod  # noqa: E402
import gen_building_lods as gen  # noqa: E402
import packtool  # noqa: E402
from test_packtool import write  # noqa: E402
from test_rmv2_lod import cube  # noqa: E402
from test_attila_rmv2 import custom_cities_pack  # noqa: E402

MK = "rigidmodels/buildings/mk_test_house/mk_test_house_piece01_destruct01.rigid_model_v2"
BOX = "rigidmodels/buildings/mk_test_box/mk_test_box_piece01_destruct01.rigid_model_v2"
VANILLA = "rigidmodels/buildings/western_house/western_house_piece01_destruct01.rigid_model_v2"


def make_pack(tmp):
    src = os.path.join(tmp, "pack-src")
    write(src, MK, rmv2.write(cube(8)))
    write(src, BOX, rmv2.write(cube(1)))
    write(src, VANILLA, rmv2.write(cube(8)))
    pack = os.path.join(tmp, "cc.pack")
    packtool.build(src, pack)
    return pack


class GenerateTest(unittest.TestCase):
    def test_only_mk_models_that_gain_a_level_are_written(self):
        with tempfile.TemporaryDirectory() as tmp:
            out = os.path.join(tmp, "src-building-lods")
            rows = gen.generate(make_pack(tmp), out)
            written = [os.path.relpath(os.path.join(d, f), out).replace(os.sep, "/")
                       for d, _, fs in os.walk(out) for f in fs]
            self.assertEqual(written, [MK])
            self.assertEqual([r[0] for r in rows], [BOX, MK])
            self.assertEqual(rows[0][1:], ("12", "100"))
            self.assertTrue(rows[1][2].startswith("100 200"))

    def test_lod0_is_1212s_own_and_the_output_is_reproducible(self):
        with tempfile.TemporaryDirectory() as tmp:
            pack = make_pack(tmp)
            outs = []
            for run in ("a", "b"):
                gen.generate(pack, os.path.join(tmp, run))
                with open(os.path.join(tmp, run, *MK.split("/")), "rb") as f:
                    outs.append(f.read())
            self.assertEqual(outs[0], outs[1])
            model = rmv2.read(outs[0])
            self.assertGreater(len(model.lods), 1)
            original = rmv2.write(cube(8))
            self.assertEqual(rmv2.write(rmv2.Model(6, 0, bytes(128), model.lods[:1])), original)

    def test_a_pack_without_mk_models_is_an_error(self):
        with tempfile.TemporaryDirectory() as tmp:
            src = os.path.join(tmp, "pack-src")
            write(src, VANILLA, rmv2.write(cube(8)))
            pack = os.path.join(tmp, "cc.pack")
            packtool.build(src, pack)
            with self.assertRaisesRegex(SystemExit, "no rigidmodels/buildings/mk_"):
                gen.generate(pack, os.path.join(tmp, "out"))


@unittest.skipUnless(custom_cities_pack(), "1212's Custom cities pack is not available")
class RealModels(unittest.TestCase):
    def test_a_sample_of_mk_models_gets_valid_levels(self):
        found = sorted(gen.targets(custom_cities_pack()), key=lambda x: len(x[1]))
        sample = found[::12]
        self.assertGreaterEqual(len(sample), 10)
        for name, data in sample:
            with self.subTest(name=name):
                model = rmv2.read(data)
                out = rmv2.read(rmv2.write(rmv2_lod.make_lods(model, gen.BUILDING_LEVELS)))
                self.assertEqual([g.to_bytes() for g in out.lods[0].groups], [g.to_bytes() for g in model.lods[0].groups])
                distances = [lod.distance for lod in out.lods]
                self.assertEqual(distances, sorted(set(distances)))
                counts = [sum(len(g.indices) // 3 for g in lod.groups) for lod in out.lods]
                self.assertIn(len(counts), (1, len(gen.BUILDING_LEVELS) + 1))
                self.assertEqual(counts, sorted(counts, reverse=True))
                if len(counts) > 1:
                    self.assertLessEqual(counts[-1], rmv2_lod.MIN_GAIN * counts[0])
                for lod in out.lods[1:]:
                    for g in lod.groups:
                        self.assertEqual(len(g.indices) % 3, 0)
                        self.assertLess(max(g.indices), g.vertex_count())
                        self.assertLess(g.vertex_count(), 65536)
                        for k in range(0, len(g.indices), 3):
                            tri = g.indices[k:k + 3]
                            self.assertEqual(len({g.position(i) for i in tri}), 3)
                        for i in range(g.vertex_count()):
                            self.assertTrue(all(abs(x) < 65504 for x in g.uv(i)))


if __name__ == "__main__":
    unittest.main()
