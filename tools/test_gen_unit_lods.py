"""Tests for tools/gen_unit_lods.py (run: python -m unittest discover -s tools -p "test_*.py")."""
import os
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import attila_rmv2 as rmv2  # noqa: E402
import gen_unit_lods as gen  # noqa: E402
import packtool  # noqa: E402
import rmv2_lod  # noqa: E402
from test_packtool import write  # noqa: E402
from test_rmv2_lod import LOWER, cube, double_sided_sheet, sphere, to_weighted, two_bones  # noqa: E402

HELM = "VariantMeshes/_VariantModels/man/helmets/test_helm.rigid_model_v2"
CLOAK = "variantmeshes/_variantmodels/man/cloaks/test_cloak.rigid_model_v2"
FAKE = "variantmeshes/_variantmodels/man/shields/test_shield.rigid_model_v2"
REAL = "variantmeshes/_variantmodels/man/armour/test_real.rigid_model_v2"
SOLS = "variantmeshes/_variantmodels/man/armour/test_sol.rigid_model_v2"
TWICE = "variantmeshes/_variantmodels/man/armour/test_twice.rigid_model_v2"
SAME = "variantmeshes/_variantmodels/man/armour/test_same.rigid_model_v2"
ODD = "variantmeshes/_variantmodels/man/armour/test_odd.rigid_model_v2"
BUILDING = "rigidmodels/buildings/test_house/test_house_piece01_destruct01.rigid_model_v2"


def helm():
    return to_weighted(sphere(16, 24), two_bones)


def with_lods(model, lods):
    return rmv2.Model(model.version, model.uk1, model.skeleton, lods)


def pack(tmp, name, files):
    src = os.path.join(tmp, name + "-src")
    for rel, model in files.items():
        write(src, rel, rmv2.write(model))
    out = os.path.join(tmp, name + ".pack")
    packtool.build(src, out)
    return out


def make_packs(tmp):
    shield = cube(8)
    real = helm()
    real = with_lods(real, real.lods + [rmv2_lod.make_lods(helm(), gen.UNIT_LEVELS).lods[1]])
    odd = cube(8)
    odd.lods[0].groups[0].material = 70
    a = pack(tmp, "models1", {HELM: helm(), FAKE: with_lods(shield, shield.lods * 3), REAL: real,
                              SOLS: helm(), TWICE: helm(), SAME: helm(), BUILDING: cube(8), ODD: odd})
    b = pack(tmp, "models2", {CLOAK: double_sided_sheet(8), TWICE: to_weighted(sphere(16, 24), lambda p: LOWER),
                              SAME: helm()})
    sol = pack(tmp, "sol", {SOLS.lower(): helm()})
    return [a, b], [sol]


def written(out):
    return sorted(os.path.relpath(os.path.join(d, f), out).replace(os.sep, "/") for d, _, fs in os.walk(out) for f in fs)


class GenerateTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.tmp = tempfile.TemporaryDirectory()
        cls.packs, cls.sols = make_packs(cls.tmp.name)
        cls.out = os.path.join(cls.tmp.name, "src-unit-lods")
        cls.rows = gen.generate(cls.packs, cls.sols, cls.out)

    @classmethod
    def tearDownClass(cls):
        cls.tmp.cleanup()

    def test_targets_are_written_and_the_rest_are_left_alone(self):
        self.assertEqual(written(self.out), sorted(n.lower() for n in [CLOAK, FAKE, HELM, SAME]))

    def test_the_report_gives_a_reason_for_each_model_left_alone(self):
        reasons = {name.lower(): tris for name, tris, _ in self.rows}  # Windows merges folders by case
        self.assertEqual(len(reasons), 7)
        self.assertNotIn(SOLS.lower(), reasons)
        self.assertNotIn(BUILDING.lower(), reasons)
        self.assertEqual(reasons[TWICE.lower()], "skipped: different copies in two 1212 packs")
        self.assertEqual(reasons[REAL.lower()], "skipped: already has 2 LODs")
        self.assertRegex(reasons[ODD.lower()], r"^skipped: unsupported materials 70")
        for name in (CLOAK, FAKE, HELM, SAME):
            self.assertEqual(len(reasons[name.lower()].split()), 4)

    def test_every_written_model_has_4_lods_and_lod0_unchanged(self):
        originals = {HELM: helm(), CLOAK: double_sided_sheet(8), FAKE: cube(8), SAME: helm()}
        for name, src in originals.items():
            with open(os.path.join(self.out, *name.lower().split("/")), "rb") as f:
                model = rmv2.read(f.read())
            self.assertEqual([lod.distance for lod in model.lods], [100.0, 200.0, 400.0, 500.0])
            self.assertEqual([g.to_bytes() for g in model.lods[0].groups], [g.to_bytes() for g in src.lods[0].groups])
            self.assertEqual(model.skeleton, src.skeleton)

    def test_output_is_reproducible(self):
        again = os.path.join(self.tmp.name, "again")
        self.assertEqual(gen.generate(self.packs, self.sols, again), self.rows)
        for name in written(self.out):
            with open(os.path.join(self.out, *name.split("/")), "rb") as f1, \
                    open(os.path.join(again, *name.split("/")), "rb") as f2:
                self.assertEqual(f1.read(), f2.read())

    def test_packs_without_unit_models_are_an_error(self):
        empty = pack(self.tmp.name, "empty", {BUILDING: cube(8)})
        with self.assertRaisesRegex(SystemExit, "no variantmeshes/"):
            gen.generate([empty], [], os.path.join(self.tmp.name, "none"))


def source_packs():
    folder = os.path.join(gen.ROOT, "source-packs")
    return folder if os.path.exists(os.path.join(folder, gen.PACKS_1212[1])) else None


@unittest.skipUnless(source_packs(), "1212's model packs are not available")
class RealModels(unittest.TestCase):
    def test_a_sample_of_unit_models_gets_valid_levels(self):
        src = os.path.join(source_packs(), gen.PACKS_1212[1])
        found = sorted(gen._models(src), key=lambda x: x[0].lower())
        sample = [(n, m) for n, d in found[::150] for m in [gen.base_model(d)] if not isinstance(m, str)]
        self.assertGreaterEqual(len(sample), 5)
        for name, model in sample:
            with self.subTest(name=name):
                try:
                    out = rmv2_lod.make_lods(model, gen.UNIT_LEVELS, double_sided=True)
                except ValueError as e:
                    self.assertRegex(str(e), "unsupported materials")
                    continue
                out = rmv2.read(rmv2.write(out))
                self.assertEqual([g.to_bytes() for g in out.lods[0].groups], [g.to_bytes() for g in model.lods[0].groups])
                counts = [sum(len(g.indices) // 3 for g in lod.groups) for lod in out.lods]
                self.assertIn(len(counts), (1, 4))
                self.assertEqual(counts, sorted(counts, reverse=True))
                for lod in out.lods[1:]:
                    for g in lod.groups:
                        self.assertEqual(len(g.indices) % 3, 0)
                        self.assertLess(max(g.indices), g.vertex_count())
                        for i in range(g.vertex_count()):
                            v = g.vertex(i)
                            layout = rmv2_lod.LAYOUTS[(g.material, g.stride)]
                            self.assertTrue(all(abs(x) < 65504 for x in layout.uvs(v)))
                            if layout.skinned:
                                self.assertEqual(v[11], 0)


if __name__ == "__main__":
    unittest.main()
