"""Tests for tools/packtool.py (run: python -m unittest discover -s tools -p "test_*.py")."""
import os
import struct
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import packtool  # noqa: E402


def write(root, rel, data):
    path = os.path.join(root, *rel.split("/"))
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "wb") as f:
        f.write(data)


class BuildTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.src = os.path.join(self.tmp.name, "src")
        self.out = os.path.join(self.tmp.name, "out.pack")
        write(self.src, "campaigns/main_attila/scripting.lua", b"-- boot\r\nprint(1)\n")
        write(self.src, "campaigns/main_attila/Mongols/mongol_invasion.lua", b"x = 1\n")
        write(self.src, "campaigns/main_attila/a_first.lua", b"")
        write(self.src, ".gitkeep", b"")

    def tearDown(self):
        self.tmp.cleanup()

    def test_round_trip_contents(self):
        packtool.build(self.src, self.out)
        entries = packtool.read_index(self.out)
        with open(self.out, "rb") as f:
            got = {}
            for name, offset, size in entries:
                f.seek(offset)
                got[name] = f.read(size)
        self.assertEqual(got, {
            "campaigns/main_attila/scripting.lua": b"-- boot\r\nprint(1)\n",
            "campaigns/main_attila/Mongols/mongol_invasion.lua": b"x = 1\n",
            "campaigns/main_attila/a_first.lua": b"",
        })

    def test_header_is_a_pfh4_mod_pack_without_dependencies(self):
        packtool.build(self.src, self.out)
        with open(self.out, "rb") as f:
            self.assertEqual(f.read(4), b"PFH4")
            ptype, pf_count, pf_size, file_count, index_size, ts = struct.unpack("<6I", f.read(24))
        self.assertEqual(ptype, 3)
        self.assertEqual((pf_count, pf_size), (0, 0))
        self.assertEqual(file_count, 3)
        self.assertEqual(ts, 0)

    def test_index_uses_backslashes_and_is_sorted_case_insensitively(self):
        packtool.build(self.src, self.out)
        with open(self.out, "rb") as f:
            f.seek(4)
            _, _, pf_size, file_count, index_size, _ = struct.unpack("<6I", f.read(24))
            raw = f.read(index_size)
        names, pos = [], 0
        for _ in range(file_count):
            pos += 4
            end = raw.index(b"\0", pos)
            names.append(raw[pos:end].decode("latin-1"))
            pos = end + 1
        self.assertTrue(all("/" not in n and "\\" in n for n in names), names)
        self.assertEqual(names, sorted(names, key=str.lower))

    def test_build_is_reproducible(self):
        packtool.build(self.src, self.out)
        first = open(self.out, "rb").read()
        packtool.build(self.src, self.out)
        self.assertEqual(open(self.out, "rb").read(), first)

    def test_skips_hidden_files(self):
        packtool.build(self.src, self.out)
        names = [n for n, _, _ in packtool.read_index(self.out)]
        self.assertNotIn(".gitkeep", names)


class BuildEdgeTest(unittest.TestCase):
    def test_creates_missing_output_folder(self):
        with tempfile.TemporaryDirectory() as tmp:
            src = os.path.join(tmp, "src")
            write(src, "campaigns/main_attila/a.lua", b"x")
            out = os.path.join(tmp, "build", "nested", "out.pack")
            packtool.build(src, out)
            self.assertTrue(os.path.exists(out))

    def test_packs_only_lua_files(self):
        with tempfile.TemporaryDirectory() as tmp:
            src = os.path.join(tmp, "src")
            write(src, "campaigns/main_attila/a.lua", b"x")
            write(src, "campaigns/main_attila/a.lua.bak", b"old")
            write(src, "campaigns/main_attila/notes.txt", b"n")
            out = os.path.join(tmp, "out.pack")
            packtool.build(src, out)
            self.assertEqual([n for n, _, _ in packtool.read_index(out)], ["campaigns/main_attila/a.lua"])


if __name__ == "__main__":
    unittest.main()
