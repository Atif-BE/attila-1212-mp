"""Tests for tools/packtool.py (run: python -m unittest discover -s tools -p "test_*.py")."""
import contextlib
import io
import os
import struct
import sys
import tempfile
import unittest
from unittest import mock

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


class DeployTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.pack = os.path.join(self.tmp.name, "build", "x.pack")
        write(self.tmp.name, "build/x.pack", b"new")
        self.host = os.path.join(self.tmp.name, "Host", "data")
        self.player2 = os.path.join(self.tmp.name, "Player2", "data")
        os.makedirs(self.host)
        os.makedirs(self.player2)

    def tearDown(self):
        self.tmp.cleanup()

    def read(self, folder):
        with open(os.path.join(folder, "x.pack"), "rb") as f:
            return f.read()

    def test_replaces_the_pack_in_every_data_folder(self):
        write(self.tmp.name, "Host/data/x.pack", b"old")
        self.assertEqual(packtool.deploy(self.pack, (self.host, self.player2)), ([self.host, self.player2], []))
        self.assertEqual((self.read(self.host), self.read(self.player2)), (b"new", b"new"))

    def test_does_nothing_on_a_pc_without_the_rig(self):
        missing = os.path.join(self.tmp.name, "nope", "data")
        self.assertEqual(packtool.deploy(self.pack, (missing, missing + "2")), ([], []))

    def test_a_missing_folder_stops_both_copies(self):
        missing = os.path.join(self.tmp.name, "nope", "data")
        updated, failed = packtool.deploy(self.pack, (self.host, missing))
        self.assertEqual((updated, [folder for folder, _ in failed]), ([], [missing]))
        self.assertEqual(os.listdir(self.host), [])

    @unittest.skipUnless(os.name == "nt", "an open file blocks a rename on Windows only")
    def test_a_pack_held_open_stops_both_copies_and_leaves_nothing_behind(self):
        write(self.tmp.name, "Host/data/x.pack", b"old")
        write(self.tmp.name, "Player2/data/x.pack", b"old")
        with open(os.path.join(self.player2, "x.pack"), "rb"):
            updated, failed = packtool.deploy(self.pack, (self.host, self.player2))
        self.assertEqual((updated, [folder for folder, _ in failed]), ([], [self.player2]))
        self.assertEqual((self.read(self.host), self.read(self.player2)), (b"old", b"old"))
        self.assertEqual((os.listdir(self.host), os.listdir(self.player2)), (["x.pack"], ["x.pack"]))

    def test_a_failed_final_step_puts_the_old_packs_back(self):
        write(self.tmp.name, "Host/data/x.pack", b"old")
        write(self.tmp.name, "Player2/data/x.pack", b"old")
        real_replace = os.replace

        def replace(source, dest):
            if source == os.path.join(self.player2, "x.pack.tmp"):
                raise OSError("sharing violation")
            real_replace(source, dest)

        with mock.patch.object(packtool.os, "replace", replace):
            result = packtool.deploy(self.pack, (self.host, self.player2))
        self.assertEqual(result, ([], [(self.player2, "sharing violation")]))
        self.assertEqual((self.read(self.host), self.read(self.player2)), (b"old", b"old"))
        self.assertEqual((os.listdir(self.host), os.listdir(self.player2)), (["x.pack"], ["x.pack"]))

    def test_a_failed_final_step_removes_a_pack_that_is_new_to_a_folder(self):
        write(self.tmp.name, "Player2/data/x.pack", b"old")
        real_replace = os.replace

        def replace(source, dest):
            if source == os.path.join(self.player2, "x.pack.tmp"):
                raise OSError("sharing violation")
            real_replace(source, dest)

        with mock.patch.object(packtool.os, "replace", replace):
            result = packtool.deploy(self.pack, (self.host, self.player2))
        self.assertEqual(result, ([], [(self.player2, "sharing violation")]))
        self.assertEqual(os.listdir(self.host), [])
        self.assertEqual(self.read(self.player2), b"old")

    def test_a_failed_restore_is_named_and_the_other_folder_is_still_restored(self):
        write(self.tmp.name, "Host/data/x.pack", b"old")
        write(self.tmp.name, "Player2/data/x.pack", b"old")
        real_replace = os.replace

        def replace(source, dest):
            if source in (os.path.join(self.player2, "x.pack.tmp"), os.path.join(self.host, "x.pack.old")):
                raise OSError("sharing violation")
            real_replace(source, dest)

        output = io.StringIO()
        with mock.patch.object(packtool.os, "replace", replace), contextlib.redirect_stdout(output):
            result = packtool.deploy(self.pack, (self.host, self.player2))
        self.assertEqual(result, ([], [(self.player2, "sharing violation")]))
        self.assertIn("could not restore " + os.path.join(self.host, "x.pack"), output.getvalue())
        self.assertEqual(self.read(self.player2), b"old")
        self.assertEqual(os.listdir(self.player2), ["x.pack"])

    def test_a_leftover_that_cannot_be_removed_is_reported(self):
        missing = os.path.join(self.tmp.name, "nope", "data")
        output = io.StringIO()
        with mock.patch.object(packtool.os, "remove", side_effect=OSError("held")), contextlib.redirect_stdout(output):
            updated, failed = packtool.deploy(self.pack, (self.host, missing))
        self.assertEqual((updated, [folder for folder, _ in failed]), ([], [missing]))
        self.assertIn("could not remove", output.getvalue())


class BuildCommandTest(unittest.TestCase):
    def run_build(self, tmp, out, rig):
        src = os.path.join(tmp, "src-tracer")
        write(src, "campaigns/main_attila/a.lua", b"x")
        with mock.patch.object(sys, "argv", ["packtool.py", "build", src, out]), \
             mock.patch.object(packtool, "TEST_RIG_DATA", rig), \
             mock.patch.object(packtool, "BUILD_DIR", os.path.join(tmp, "build")), \
             contextlib.redirect_stdout(io.StringIO()):
            packtool.main()

    @unittest.skipUnless(os.name == "nt", "Windows paths ignore case")
    def test_the_build_folder_match_ignores_case(self):
        with tempfile.TemporaryDirectory() as tmp:
            rig = (os.path.join(tmp, "Host"),)
            os.makedirs(rig[0])
            self.run_build(tmp, os.path.join(tmp, "BUILD", "x.pack"), rig)
            self.assertEqual(os.listdir(rig[0]), ["x.pack"])

    def test_a_pack_built_into_build_goes_to_the_rig(self):
        with tempfile.TemporaryDirectory() as tmp:
            rig = (os.path.join(tmp, "Host"), os.path.join(tmp, "Player2"))
            for folder in rig:
                os.makedirs(folder)
            self.run_build(tmp, os.path.join(tmp, "build", "x.pack"), rig)
            self.assertEqual([os.listdir(folder) for folder in rig], [["x.pack"], ["x.pack"]])

    def test_a_pack_built_elsewhere_stays_put(self):
        with tempfile.TemporaryDirectory() as tmp:
            rig = (os.path.join(tmp, "Host"),)
            os.makedirs(rig[0])
            self.run_build(tmp, os.path.join(tmp, "another", "build", "x.pack"), rig)
            self.assertEqual(os.listdir(rig[0]), [])

    def test_a_failed_copy_fails_the_command_and_names_the_folder(self):
        with tempfile.TemporaryDirectory() as tmp:
            good = os.path.join(tmp, "Host")
            bad = os.path.join(tmp, "Player2")
            os.makedirs(good)  # Player2 does not exist, so the copy into it fails
            with self.assertRaisesRegex(SystemExit, r"Nothing was copied.*Player2"):
                self.run_build(tmp, os.path.join(tmp, "build", "x.pack"), (good, bad))
            self.assertEqual(os.listdir(good), [])


if __name__ == "__main__":
    unittest.main()
