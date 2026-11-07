"""Tests for tools/attila_trees.py (run: python -m unittest discover -s tools -p "test_*.py").

VanillaList round-trips the main map's list from the game's data.pack when it is found (MPFIX_ATTILA_DATA names the
game's data folder; the default is the Steam library path on the dev PC).
"""
import os
import struct
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import attila_trees as trees  # noqa: E402
import hashlib  # noqa: E402
import packtool  # noqa: E402


PINNED_HALF = "e53a422b1487030884e3121c69cf291c4bfb9d6e"  # sha1 of write(thin(tiny(), {"northern_grass": 0.5}))


def tiny():
    insts = [trees.Instance(x=i * 0.6, y=0.5, z=1.0 + i * 0.3, a=1, b=i % 6, c=15) for i in range(400)]
    return trees.TreeList(version=3, bounds=(0.0, 0.0, 678.5, 556.144), models=[
        trees.Model(path="RigidModels/campaign/vegetation/northern_grass\\northern_grass_01.rigid_model_v2", instances=insts),
        trees.Model(path="RigidModels/campaign/vegetation/dense\\tree_clump_1.rigid_model_v2", instances=insts[:100]),
    ])


class FormatTest(unittest.TestCase):
    def test_layout(self):
        data = trees.write(tiny())
        self.assertEqual(struct.unpack_from("<IffffI", data, 0)[0], 3)
        self.assertEqual(struct.unpack_from("<I", data, 20)[0], 2)
        path_len = struct.unpack_from("<H", data, 24)[0]
        self.assertEqual(struct.unpack_from("<I", data, 26 + path_len)[0], 400)
        self.assertEqual(len(data), 24 + 2 * 6 + sum(len(m.path) for m in tiny().models) + 15 * 500)

    def test_round_trip(self):
        data = trees.write(tiny())
        self.assertEqual(trees.write(trees.read(data)), data)

    def test_rejects_a_short_or_long_file(self):
        data = trees.write(tiny())
        with self.assertRaisesRegex(ValueError, "ends at"):
            trees.read(data + b"x")
        for cut in (3, len(data) - 30, len(data) - 10):
            with self.assertRaisesRegex(ValueError, "truncated"):
                trees.read(data[:-cut] if cut < len(data) else data[:10])
        with self.assertRaisesRegex(ValueError, "truncated"):
            trees.read(data[:10])

    def test_family_is_the_folder_after_vegetation(self):
        self.assertEqual(trees.family(tiny().models[0].path), "northern_grass")
        self.assertEqual(trees.family("RigidModels/campaign/vegetation/light_spruce_deciduous_mix\\x.rigid_model_v2"),
                         "light_spruce_deciduous_mix")


class ThinTest(unittest.TestCase):
    def test_keeps_the_given_share_per_family(self):
        out = trees.thin(tiny(), {"northern_grass": 0.5, "dense": 0.0})
        self.assertEqual([m.path for m in out.models], [m.path for m in tiny().models])
        self.assertAlmostEqual(len(out.models[0].instances) / 400, 0.5, delta=0.08)
        self.assertEqual(out.models[1].instances, [])

    def test_unlisted_families_and_the_default(self):
        self.assertEqual(len(trees.thin(tiny(), {"northern_grass": 0.0}).models[1].instances), 100)
        out = trees.thin(tiny(), {}, default=0.0)
        self.assertEqual(sum(len(m.instances) for m in out.models), 0)

    def test_kept_instances_are_unchanged_and_in_order(self):
        src = tiny()
        out = trees.thin(src, {"northern_grass": 0.3})
        kept = out.models[0].instances
        self.assertTrue(all(i in src.models[0].instances for i in kept))
        order = [src.models[0].instances.index(i) for i in kept]
        self.assertEqual(order, sorted(order))

    def test_lower_shares_keep_a_subset(self):
        half = set(trees.thin(tiny(), {"northern_grass": 0.5}).models[0].instances)
        quarter = set(trees.thin(tiny(), {"northern_grass": 0.25}).models[0].instances)
        self.assertTrue(quarter <= half)

    def test_reproducible(self):
        """Pinned, so a change to the selection (and so to what every PC loads) shows up here."""
        out = trees.write(trees.thin(tiny(), {"northern_grass": 0.5}))
        self.assertEqual(out, trees.write(trees.thin(tiny(), {"northern_grass": 0.5})))
        self.assertEqual(hashlib.sha1(out).hexdigest(), PINNED_HALF)

    def test_a_share_of_1_keeps_everything(self):
        self.assertEqual(trees.write(trees.thin(tiny(), {}, default=1.0)), trees.write(tiny()))

    def test_rejects_a_share_outside_0_to_1(self):
        with self.assertRaisesRegex(ValueError, "share"):
            trees.thin(tiny(), {"dense": 1.5})


def vanilla_data():
    folder = os.environ.get("MPFIX_ATTILA_DATA") or r"D:\SteamLibrary\steamapps\common\Total War Attila\data"
    path = os.path.join(folder, "data.pack")
    return path if os.path.exists(path) else None


@unittest.skipUnless(vanilla_data(), "the game's data.pack is not available")
class VanillaList(unittest.TestCase):
    def test_the_main_map_list_round_trips_byte_for_byte(self):
        data = trees.vanilla_list(vanilla_data())
        tl = trees.read(data)
        self.assertEqual(trees.write(tl), data)
        self.assertEqual(len(tl.models), 39)
        self.assertEqual(sum(len(m.instances) for m in tl.models), 123029)


if __name__ == "__main__":
    unittest.main()
