import os, shutil, tempfile, unittest
from unittest import mock

import attila64_patch as ap
import attila64_effects_patcher as ep


def fake_game_file(path):
    regions = [r for p in ap.PATCHES.values() for r in p.regions]
    data = bytearray(max(r.offset + len(r.original) for r in regions) + 64)
    for r in regions:
        data[r.offset:r.offset + len(r.original)] = r.original
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "wb") as f:
        f.write(data)
    return bytes(data)


class FindGameTest(unittest.TestCase):
    def setUp(self):
        self.dir = tempfile.mkdtemp()
        self.steam = os.path.join(self.dir, "Steam")
        self.lib = os.path.join(self.dir, "Games", "SteamLibrary")
        os.makedirs(os.path.join(self.steam, "steamapps"))
        with open(os.path.join(self.steam, "steamapps", "libraryfolders.vdf"), "w", encoding="utf-8") as f:
            f.write('"libraryfolders"\n{\n\t"0"\n\t{\n\t\t"path"\t\t"%s"\n\t}\n\t"1"\n\t{\n\t\t"path"\t\t"%s"\n\t}\n}\n'
                    % (self.steam.replace("\\", "\\\\"), self.lib.replace("\\", "\\\\")))

    def tearDown(self):
        shutil.rmtree(self.dir)

    def test_reads_every_library(self):
        self.assertEqual([os.path.normcase(p) for p in ep.steam_libraries(self.steam)],
                         [os.path.normcase(self.steam), os.path.normcase(self.lib)])

    def test_finds_the_64_bit_game_in_a_second_library(self):
        game = os.path.join(self.lib, "steamapps", "common", "Total War Attila", "attila64", "Attila")
        fake_game_file(game)
        self.assertEqual(os.path.normcase(ep.find_game([self.steam])), os.path.normcase(game))

    def test_no_game_found(self):
        self.assertIsNone(ep.find_game([self.steam]))


class StartupLineTest(unittest.TestCase):
    def setUp(self):
        self.dir = tempfile.mkdtemp()
        self.script = os.path.join(self.dir, "scripts", "user.script.txt")

    def tearDown(self):
        shutil.rmtree(self.dir)

    def test_adds_once_and_creates_the_file(self):
        ep.add_line(self.script)
        ep.add_line(self.script)
        with open(self.script, encoding="utf-8") as f:
            self.assertEqual([l for l in f.read().splitlines() if l.strip()], [ep.LINE])
        self.assertTrue(ep.has_line(self.script))

    def test_keeps_the_players_own_lines(self):
        os.makedirs(os.path.dirname(self.script))
        with open(self.script, "w", encoding="utf-8", newline="") as f:
            f.write("BERSERK_KILL_RATIO 0.5;\r\nmy_setting true;")
        ep.add_line(self.script)
        ep.remove_line(self.script)
        with open(self.script, encoding="utf-8", newline="") as f:
            self.assertEqual(f.read(), "BERSERK_KILL_RATIO 0.5;\r\nmy_setting true;")

    def test_removing_our_only_line_removes_the_file(self):
        ep.add_line(self.script)
        ep.remove_line(self.script)
        self.assertFalse(os.path.exists(self.script))
        ep.remove_line(self.script)


class InstallUndoTest(unittest.TestCase):
    def setUp(self):
        self.dir = tempfile.mkdtemp()
        self.game = os.path.join(self.dir, "attila64", "Attila")
        self.pristine = fake_game_file(self.game)
        self.script = os.path.join(self.dir, "home", "user.script.txt")
        self.running = False
        ep.game_running = lambda: self.running

    def tearDown(self):
        shutil.rmtree(self.dir)

    def read(self):
        with open(self.game, "rb") as f:
            return f.read()

    def test_install_then_undo_restores_everything(self):
        self.assertEqual(ep.status(self.game, self.script), ("original", False))
        ep.install(self.game, self.script)
        self.assertEqual(ep.status(self.game, self.script), ("patched", True))
        ep.install(self.game, self.script)
        ep.undo(self.game, self.script)
        self.assertEqual(ep.status(self.game, self.script), ("original", False))
        self.assertEqual(self.read(), self.pristine)
        self.assertFalse(os.path.exists(self.script))

    def test_installs_only_the_shipped_patches(self):
        end = max(r.address + len(r.original) for r in ap.PATCHES["burst_rigid_lock"].regions[:1])
        unproven = ap.Patch("unproven", [ap.Region(end, b"\x00" * 4, None, "cccccccc")], "a patch that is not shipped")
        with mock.patch.dict(ap.PATCHES, {"unproven": unproven}):
            ep.install(self.game, self.script)
            states = ap.status(self.game)
            for name in ap.PATCHES:
                self.assertEqual(states[name], "patched" if name in ap.SHIPPED else "original", name)
            self.assertEqual(states["unproven"], "original")
            self.assertEqual(ep.status(self.game, self.script), ("patched", True))

    def test_refuses_an_unknown_game_version_and_changes_nothing(self):
        p = next(iter(ap.PATCHES.values()))
        with open(self.game, "r+b") as f:
            f.seek(p.regions[0].offset)
            f.write(b"\x00")
        changed = self.read()
        with self.assertRaises(ep.PatchError) as e:
            ep.install(self.game, self.script)
        self.assertIn("version", str(e.exception))
        self.assertEqual(self.read(), changed)
        self.assertFalse(os.path.exists(self.script))

    def test_refuses_while_the_game_runs(self):
        self.running = True
        with self.assertRaises(ep.PatchError):
            ep.install(self.game, self.script)
        with self.assertRaises(ep.PatchError):
            ep.undo(self.game, self.script)
        self.assertEqual(self.read(), self.pristine)


if __name__ == "__main__":
    unittest.main()
