"""Tests for tools/attila_db.py: Attila DB tables and .loc files, binary <-> TSV text."""
import os, sys, tempfile, unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import attila_db, packtool

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SCRIPTS_PACK = os.path.join(REPO, "source-packs", "1212scripts-24.11.26-0.0.1.pack")


def pack_files(pack, prefix):
    """{name: bytes} for files in a pack under a prefix."""
    out = {}
    with open(pack, "rb") as f:
        for name, offset, size in packtool.read_index(pack):
            if name.lower().startswith(prefix):
                f.seek(offset)
                out[name] = f.read(size)
    return out


class TableTests(unittest.TestCase):
    def test_choice_details_round_trip_through_text(self):
        table = {"guid": "a8aac38e-d64d-4f7d-a78d-3f4243f5d54f", "version": 0, "rows": [
            ["FIRST", "mpfix_test"],
            ["SECOND", "mpfix_test"],
        ]}
        data = attila_db.write_table("cdir_events_dilemma_choice_details_tables", table)
        self.assertEqual(attila_db.read_table("cdir_events_dilemma_choice_details_tables", data), table)
        text = attila_db.table_to_tsv("cdir_events_dilemma_choice_details_tables", table)
        self.assertEqual(attila_db.tsv_to_table("cdir_events_dilemma_choice_details_tables", text), table)

    def test_header_has_guid_and_version_markers_for_versioned_tables(self):
        table = {"guid": "x", "version": 2, "rows": []}
        data = attila_db.write_table("cdir_events_dilemma_payloads_tables", table)
        self.assertEqual(data[:4], b"\xfd\xfe\xfc\xff")
        self.assertIn(b"\xfc\xfd\xfe\xff\x02\x00\x00\x00\x01\x00\x00\x00\x00", data)

    def test_all_field_types_round_trip(self):
        # dilemmas v3: booleans, strings (one with tab/newline/backslash), optional absent, present, empty.
        table = {"guid": "g", "version": 3, "rows": [
            [True, "mpfix_k", "line1\nline2\ttab \\ back", "Title", "icon.png", "img.png", False, None],
            [False, "mpfix_k2", "", "", "", "", True, "cat"],
            [False, "mpfix_k3", "", "", "", "", True, ""],
        ]}
        text = attila_db.table_to_tsv("dilemmas_tables", table)
        self.assertEqual(attila_db.tsv_to_table("dilemmas_tables", text), table)
        data = attila_db.write_table("dilemmas_tables", table)
        self.assertEqual(attila_db.read_table("dilemmas_tables", data), table)

    def test_i64_values_round_trip(self):
        table = {"guid": "g", "version": 2, "rows": [["mpfix_d", 123456789012, "CND_CAMPAIGN", "main_attila"]]}
        data = attila_db.write_table("cdir_events_dilemma_option_junctions_tables", table)
        self.assertEqual(attila_db.read_table("cdir_events_dilemma_option_junctions_tables", data), table)

    def test_unknown_table_or_version_fails_loudly(self):
        with self.assertRaisesRegex(ValueError, "no schema"):
            attila_db.write_table("units_tables", {"guid": "g", "version": 0, "rows": []})
        with self.assertRaisesRegex(ValueError, "version 9"):
            attila_db.write_table("dilemmas_tables", {"guid": "g", "version": 9, "rows": []})

    def test_wrong_column_count_fails_loudly(self):
        text = "#guid\tg\n#version\t0\nchoice_key\tdilemma_key\nFIRST\tmpfix_t\textra\n"
        with self.assertRaisesRegex(ValueError, "line 4"):
            attila_db.tsv_to_table("cdir_events_dilemma_choice_details_tables", text)


class LineEndingTests(unittest.TestCase):
    """Git on Windows may check .tsv files out with CRLF, and Notepad may add a BOM."""

    def test_crlf_and_bom_tables_parse_like_lf(self):
        table = {"guid": "g", "version": 3, "rows": [[False, "mpfix_k", "a", "b", "", "", True, "cat"]]}
        text = attila_db.table_to_tsv("dilemmas_tables", table)
        self.assertEqual(attila_db.tsv_to_table("dilemmas_tables", "﻿" + text.replace("\n", "\r\n")), table)

    def test_crlf_and_bom_locs_parse_like_lf(self):
        entries = [("k", "v", True)]
        text = attila_db.loc_to_tsv(entries)
        self.assertEqual(attila_db.tsv_to_loc("﻿" + text.replace("\n", "\r\n")), entries)

    def test_a_stray_carriage_return_inside_a_line_fails_loudly(self):
        text = "#version\t0\nchoice_key\tdilemma_key\nFIRST\rX\tmpfix_t\n"
        with self.assertRaisesRegex(ValueError, "carriage return"):
            attila_db.tsv_to_table("cdir_events_dilemma_choice_details_tables", text)


class LocTests(unittest.TestCase):
    def test_loc_round_trip(self):
        entries = [("dilemmas_localised_title_mpfix_k", "Found a kingdom?", False),
                   ("dilemmas_localised_description_mpfix_k", "Two\nlines, ünïcode", True)]
        data = attila_db.write_loc(entries)
        self.assertEqual(data[:6], b"\xff\xfeLOC\x00")
        self.assertEqual(attila_db.read_loc(data), entries)
        self.assertEqual(attila_db.tsv_to_loc(attila_db.loc_to_tsv(entries)), entries)


@unittest.skipUnless(os.path.exists(SCRIPTS_PACK), "needs source-packs/1212scripts-24.11.26-0.0.1.pack (git-ignored)")
class RealDataTests(unittest.TestCase):
    """1212's own dilemma tables and loc must survive binary -> TSV -> binary byte for byte."""

    def test_1212_dilemma_tables_round_trip_byte_for_byte(self):
        files = pack_files(SCRIPTS_PACK, "db/")
        checked = 0
        for name, data in files.items():
            table_name = name.split("/")[1]
            if table_name not in attila_db.SCHEMA:
                continue
            table = attila_db.read_table(table_name, data)
            again = attila_db.tsv_to_table(table_name, attila_db.table_to_tsv(table_name, table))
            self.assertEqual(attila_db.write_table(table_name, again), data, name)
            checked += 1
        self.assertEqual(checked, 4)

    def test_1212_loc_files_round_trip_byte_for_byte(self):
        files = pack_files(SCRIPTS_PACK, "text/db/")
        self.assertTrue(files)
        for name, data in files.items():
            entries = attila_db.read_loc(data)
            self.assertEqual(attila_db.write_loc(attila_db.tsv_to_loc(attila_db.loc_to_tsv(entries))), data, name)


class BuildTests(unittest.TestCase):
    def test_build_converts_tsv_tables_and_locs(self):
        with tempfile.TemporaryDirectory() as tmp:
            src = os.path.join(tmp, "src")
            os.makedirs(os.path.join(src, "db", "cdir_events_dilemma_choice_details_tables"))
            os.makedirs(os.path.join(src, "text", "db"))
            table = {"guid": "g", "version": 0, "rows": [["FIRST", "mpfix_t"]]}
            with open(os.path.join(src, "db", "cdir_events_dilemma_choice_details_tables", "mpfix_choices.tsv"), "w", encoding="utf-8", newline="\n") as f:
                f.write(attila_db.table_to_tsv("cdir_events_dilemma_choice_details_tables", table))
            entries = [("k", "v", False)]
            with open(os.path.join(src, "text", "db", "mpfix_dilemmas.loc.tsv"), "w", encoding="utf-8", newline="\n") as f:
                f.write(attila_db.loc_to_tsv(entries))
            out = os.path.join(tmp, "x.pack")
            self.assertEqual(packtool.build(src, out), 2)
            files = pack_files(out, "")
            self.assertEqual(sorted(files), ["db/cdir_events_dilemma_choice_details_tables/mpfix_choices", "text/db/mpfix_dilemmas.loc"])
            self.assertEqual(attila_db.read_table("cdir_events_dilemma_choice_details_tables",
                files["db/cdir_events_dilemma_choice_details_tables/mpfix_choices"]), table)
            self.assertEqual(attila_db.read_loc(files["text/db/mpfix_dilemmas.loc"]), entries)


if __name__ == "__main__":
    unittest.main()
