"""Tests for tools/gen_tree_thinning.py (run: python -m unittest discover -s tools -p "test_*.py")."""
import os
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import attila_trees as trees  # noqa: E402
import gen_tree_thinning as gen  # noqa: E402
import packtool  # noqa: E402
from test_attila_trees import tiny  # noqa: E402
from test_packtool import write  # noqa: E402


def fake_data_pack(tmp):
    src = os.path.join(tmp, "data-src")
    write(src, trees.MAIN_MAP_LIST, trees.write(tiny()))
    pack = os.path.join(tmp, "data.pack")
    packtool.build(src, pack)
    return pack


class GenerateTest(unittest.TestCase):
    def test_writes_the_thinned_list_at_its_pack_path(self):
        with tempfile.TemporaryDirectory() as tmp:
            out = os.path.join(tmp, "src-forest")
            before, after = gen.generate(fake_data_pack(tmp), out, {"northern_grass": 0.0})
            self.assertEqual((before, after), (500, 100))
            with open(os.path.join(out, *trees.MAIN_MAP_LIST.split("/")), "rb") as f:
                tl = trees.read(f.read())
            self.assertEqual([len(m.instances) for m in tl.models], [0, 100])

    def test_an_unknown_family_is_an_error(self):
        with tempfile.TemporaryDirectory() as tmp:
            with self.assertRaisesRegex(SystemExit, "unknown families.*grasss"):
                gen.generate(fake_data_pack(tmp), os.path.join(tmp, "o"), {"grasss": 0.5})

    def test_arguments(self):
        self.assertEqual(gen.parse(["out", "--default", "0.5", "northern_grass=0", "--data", "D"]),
                         ("out", 0.5, {"northern_grass": 0.0}, "D"))
        with self.assertRaises(SystemExit):
            gen.parse([])


if __name__ == "__main__":
    unittest.main()
