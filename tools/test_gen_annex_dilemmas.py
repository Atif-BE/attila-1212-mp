"""The generated MP annex dilemmas (tools/gen_annex_dilemmas.py) agree with the Lua faction list the script uses."""
import os
import re
import tempfile
import unittest

import gen_annex_dilemmas as gen

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def rows(rel):
    with open(os.path.join(ROOT, rel), encoding="utf-8") as f:
        lines = f.read().splitlines()
    return [line.split("\t") for line in lines if not line.startswith("#")][1:]


class GeneratedAnnexDilemmas(unittest.TestCase):
    def setUp(self):
        with open(os.path.join(ROOT, "src/campaigns/main_attila/mechanics/mechanics_annex_vassals_mp_list.lua"), encoding="utf-8") as f:
            self.factions = re.findall(r'^\t"(mk_fact_[a-z0-9_]+)",$', f.read(), re.M)
        self.keys = ["mpfix_annex_" + f[len("mk_fact_"):] for f in self.factions]

    def test_every_listed_faction_has_a_dilemma_with_four_choices_payloads_and_text(self):
        self.assertGreater(len(self.factions), 100)
        dilemmas = [r[1] for r in rows("src/db/dilemmas_tables/mpfix_annex_dilemmas.tsv")]
        self.assertEqual(dilemmas, self.keys)
        choices = rows("src/db/cdir_events_dilemma_choice_details_tables/mpfix_annex_dilemma_choice_details.tsv")
        payloads = rows("src/db/cdir_events_dilemma_payloads_tables/mpfix_annex_dilemma_payloads.tsv")
        loc = {r[0] for r in rows("src/text/db/mpfix_annex_dilemmas.loc.tsv")}
        for key in self.keys:
            self.assertEqual([c for c, k in choices if k == key], list(gen.CHOICES))
            self.assertEqual([p[0] for p in payloads if p[1] == key], list(gen.CHOICES))
            for choice in gen.CHOICES:
                self.assertIn("cdir_events_dilemma_choice_details_localised_choice_label_" + key + choice, loc)
                self.assertIn("cdir_events_dilemma_choice_details_localised_choice_title_" + key + choice, loc)
            self.assertIn("dilemmas_localised_title_" + key, loc)

    def test_ids_are_unique_and_clear_of_the_other_mpfix_dilemmas(self):
        ids = [r[1] for r in rows("src/db/cdir_events_dilemma_option_junctions_tables/mpfix_annex_dilemma_option_junctions.tsv")]
        ids += [r[2] for r in rows("src/db/cdir_events_dilemma_payloads_tables/mpfix_annex_dilemma_payloads.tsv")]
        other = [r[1] for r in rows("src/db/cdir_events_dilemma_option_junctions_tables/mpfix_dilemma_option_junctions.tsv")]
        other += [r[2] for r in rows("src/db/cdir_events_dilemma_payloads_tables/mpfix_dilemma_payloads.tsv")]
        self.assertEqual(len(ids), len(set(ids)))
        self.assertFalse(set(ids) & set(other))

    def test_generating_from_the_same_names_gives_the_committed_files(self):
        factions = [(f, "Name of " + f) for f in self.factions]
        with tempfile.TemporaryDirectory() as tmp:
            gen.generate(factions, tmp)
            with open(os.path.join(tmp, "src/campaigns/main_attila/mechanics/mechanics_annex_vassals_mp_list.lua"), encoding="utf-8") as f:
                generated = f.read()
        with open(os.path.join(ROOT, "src/campaigns/main_attila/mechanics/mechanics_annex_vassals_mp_list.lua"), encoding="utf-8") as f:
            self.assertEqual(generated, f.read())


if __name__ == "__main__":
    unittest.main()
