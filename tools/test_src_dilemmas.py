"""Consistency of the fixes pack's own dilemmas (src/db, src/text/db): every mpfix_ dilemma is complete,
so a missing row or text key fails here rather than as a blank or broken pop-up in game."""
import glob, os, sys, unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import attila_db

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(REPO, "src")


def rows(table):
    out = []
    for path in sorted(glob.glob(os.path.join(SRC, "db", table, "*.tsv"))):
        with open(path, encoding="utf-8") as f:
            out += attila_db.tsv_to_table(table, f.read())["rows"]
    return out


def loc_keys():
    keys = {}
    for path in sorted(glob.glob(os.path.join(SRC, "text", "db", "*.loc.tsv"))):
        with open(path, encoding="utf-8") as f:
            for key, text, _ in attila_db.tsv_to_loc(f.read()):
                keys[key] = text
    return keys


class SrcDilemmaTests(unittest.TestCase):
    def setUp(self):
        self.dilemmas = [r[1] for r in rows("dilemmas_tables")]
        self.choices = rows("cdir_events_dilemma_choice_details_tables")
        self.payloads = rows("cdir_events_dilemma_payloads_tables")
        self.junctions = rows("cdir_events_dilemma_option_junctions_tables")
        self.loc = loc_keys()

    def test_all_keys_are_mpfix_keys(self):
        for key in self.dilemmas:
            self.assertTrue(key.startswith("mpfix_"), key)
        for choice, dilemma in self.choices:
            self.assertIn(dilemma, self.dilemmas, f"choice {choice} for unknown dilemma {dilemma}")

    def test_every_dilemma_is_complete(self):
        for key in self.dilemmas:
            choices = [c for c, d in self.choices if d == key]
            self.assertGreaterEqual(len(choices), 2, f"{key}: needs at least two choices")
            for choice in choices:
                self.assertTrue(any(p[0] == choice and p[1] == key for p in self.payloads), f"{key} {choice}: no payload")
                for field in ("label", "title"):
                    loc = f"cdir_events_dilemma_choice_details_localised_choice_{field}_{key}{choice}"
                    self.assertTrue(self.loc.get(loc), f"missing text {loc}")
            options = sorted(o for d, _, o, _ in self.junctions if d == key)
            self.assertEqual(options, ["CND_CAMPAIGN", "GEN_TARGET_NONE", "VAR_CHANCE"], key)
            for field in ("title", "description"):
                self.assertTrue(self.loc.get(f"dilemmas_localised_{field}_{key}"), f"missing text dilemmas_localised_{field}_{key}")

    def test_ids_are_unique_and_outside_1212s_ranges(self):
        ids = [r[2] for r in self.payloads] + [r[1] for r in self.junctions]
        self.assertEqual(len(ids), len(set(ids)), "duplicate payload/junction ids")
        for i in ids:
            self.assertGreaterEqual(i, 7712000, f"id {i} is not in the mpfix range (7712000+)")

    def test_every_crusade_has_a_join_dilemma_with_four_choices(self):
        for crusade in range(5, 10):  # CURRENT_CRUSADE + 1 up to MAX_NUM_OF_CRUSADES (mechanics_pope_crusades.lua)
            key = f"mpfix_crusade_join_{crusade}"
            self.assertIn(key, self.dilemmas)
            self.assertEqual(sorted(c for c, d in self.choices if d == key), ["FIRST", "FOURTH", "SECOND", "THIRD"])

    def test_at_least_one_dilemma_exists(self):
        self.assertTrue(self.dilemmas, "no mpfix_ dilemmas in src/db")


if __name__ == "__main__":
    unittest.main()
