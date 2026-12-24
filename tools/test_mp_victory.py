"""VICT-1: the start position patcher (tools/attila_esf.py, tools/gen_mp_victory.py).

Most tests use a tiny hand-built ESF. RealStartPos runs on 1212's file when source-packs/ is present, or when
MPFIX_1212_PACK names 1212compbuild_v2.pack (git worktrees have no source-packs/).
"""
import lzma
import os
import struct
import subprocess
import sys
import tempfile
import unittest

import attila_esf as esf
import gen_mp_victory as gen

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
NAMES = [
    "CAMPAIGN_STARTPOS", "CAMPAIGN_PREOPEN_MAP_INFO", "CAMPAIGN_PLAYERS_SETUP", "PLAYERS_ARRAY", "CAMPAIGN_PLAYER_SETUP",
    "VICTORY_MISSION_OPTIONS", "VICTORY_MISSIONS_BY_TYPE_BLOCK", "VICTORY_MISSIONS_BLOCK", "CAMPAIGN_MISSION_DEFINITION",
    "CAMPAIGN_LOCALISATION", "CAMPAIGN_MISSION_OBJECTIVES_AND_PAYLOAD", "OBJECTIVES", "CAMPAIGN_MISSION_OBJECTIVE",
    "CAMPAIGN_MISSION_OBJECTIVE_IMPL_REACH_SPECIFIED_DATE", "CAMPAIGN_MISSION_OBJECTIVE_IMPL_CONTROL_N_REGIONS_INCLUDING",
    "CAMPAIGN_MISSION_OBJECTIVE_IMPL_CONTROL_N_PROVINCES_INCLUDING", "CAMPAIGN_MISSION_OBJECTIVE_IMPL_RESEARCH_N_TECHS_OF_TYPE_X",
    "CAMPAIGN_MISSION_OBJECTIVE_IMPL_OWN_N_UNITS", "CAMPAIGN_MISSION_OBJECTIVE_IMPL_ATTAIN_FAME_LEVEL", "COMPRESSED_DATA",
    "COMPRESSED_DATA_INFO", "SECONDARY_OBJECTIVES",
]
ENGLISH_PROVINCES = ["mk_prov_%d" % i for i in range(8)]  # a list naming every province the count asks for, as 1212's do


def source_pack():
    path = os.environ.get("MPFIX_1212_PACK") or os.path.join(ROOT, "source-packs", "1212compbuild_v2.pack")
    return path if os.path.exists(path) else None


class Builder:
    """Writes a tiny ESF the way CA lays one out, so the tests do not depend on 1212's file."""

    def __init__(self):
        self.strings = {}

    def s(self, text):
        index = self.strings.setdefault(text, len(self.strings))
        return b"\x0f" + struct.pack("<I", index)

    def arr(self, *texts):
        body = b"".join(self.s(t)[1:] for t in texts)
        return b"\x4f" + esf.cauleb(len(body)) + body

    def rec(self, name, *nodes, width=1):
        body = b"".join(nodes)
        return bytes([0x80, NAMES.index(name)]) + esf.cauleb(len(body), width) + body

    def block(self, name, *entries):
        body = b"".join(esf.cauleb(len(e)) + e for e in entries)
        return bytes([0xc0, NAMES.index(name)]) + esf.cauleb(len(body)) + esf.cauleb(len(entries)) + body

    def objective(self, kind, *values):
        impl = self.rec("CAMPAIGN_MISSION_OBJECTIVE_IMPL_" + kind, *values)
        return self.rec("CAMPAIGN_MISSION_OBJECTIVE", b"\x16\x1d", impl, b"\x13")

    def mission(self, key, provinces, units=150):
        loc = lambda text: self.rec("CAMPAIGN_LOCALISATION", self.s(text))
        objectives = [
            self.objective("REACH_SPECIFIED_DATE", b"\x17\xf0\x07"),
            self.objective("ATTAIN_FAME_LEVEL", b"\x16\x05"),
            self.objective("CONTROL_N_REGIONS_INCLUDING", b"\x16\x32", self.arr()),
            self.objective("CONTROL_N_PROVINCES_INCLUDING", b"\x16\x08", self.arr(*provinces)),
            self.objective("RESEARCH_N_TECHS_OF_TYPE_X", b"\x16\x0a", self.arr("rom_roman_mil_top"),
                           loc("mission_text_text_mis_activity_research_n_military_techs")),
            self.objective("OWN_N_UNITS", bytes([0x16, units]), b"\x13\x13\x13", self.arr()),
        ]
        payload = self.rec("CAMPAIGN_MISSION_OBJECTIVES_AND_PAYLOAD", self.block("OBJECTIVES", *objectives))
        return self.rec("CAMPAIGN_MISSION_DEFINITION", self.s(key), self.s("CLAN_ELDERS"), b"\x14", self.s(key),
                        loc("missions_localised_title_" + key), loc("missions_localised_description_" + key), payload,
                        self.block("SECONDARY_OBJECTIVES"), b"\x1a\x01", b"\x14", self.s(""), self.s("att_vc_2_1_military"))

    def faction(self, key, *provinces_per_set):
        missions = []
        for provinces in provinces_per_set:
            for mission in ("att_victory_mission_1_success", gen.SP_MISSION):
                missions.append(self.mission(mission, provinces))
        by_type = self.block("VICTORY_MISSIONS_BLOCK", *missions)
        return self.s(key) + self.block("VICTORY_MISSIONS_BY_TYPE_BLOCK", b"\x14" + by_type)

    def player(self, key, playable):
        setup = self.rec("CAMPAIGN_PLAYER_SETUP", b"\x13", self.s(key), b"\x13", b"\x12" if playable else b"\x13", b"\x13")
        return setup

    def body(self):
        players = self.rec("CAMPAIGN_PLAYERS_SETUP", self.block(
            "PLAYERS_ARRAY", self.player("mk_fact_portugal", True), self.player("mk_fact_castile", True),
            self.player("mk_fact_france", True), self.player("mk_fact_england", True), self.player("mk_fact_milan", True),
            self.player("mk_fact_papacy", False)))
        options = self.block("VICTORY_MISSION_OPTIONS",
                             self.faction("mk_fact_castile", ["mk_prov_toletum"], ["mk_prov_olisipo"]),
                             self.faction("mk_fact_france", ["mk_prov_paris", "mk_prov_lyon"]),
                             self.faction("mk_fact_england", ENGLISH_PROVINCES))
        return self.rec("CAMPAIGN_PREOPEN_MAP_INFO", players, options, width=5)

    def file(self, nodes):
        root_body = b"".join(nodes)
        root = bytes([0xa0]) + struct.pack("<H", 0) + bytes([13]) + esf.cauleb(len(root_body), 5) + root_body
        names = struct.pack("<H", len(NAMES)) + b"".join(struct.pack("<H", len(n)) + n.encode() for n in NAMES)
        ascii_table = struct.pack("<I", len(self.strings)) + b"".join(
            struct.pack("<H", len(t)) + t.encode() + struct.pack("<I", i) for t, i in self.strings.items())
        return b"\xca\xab\x00\x00" + b"\x00" * 8 + struct.pack("<I", 16 + len(root)) + root + names + struct.pack("<I", 0) + ascii_table


def inner_file():
    b = Builder()
    return b.file([b.body()])


def outer_file():
    inner = inner_file()
    b = Builder()
    body = b.body()
    props = bytes.fromhex("5d00000400")
    packed = esf.lzma_compress(inner, props)
    info = b.rec("COMPRESSED_DATA_INFO", b"\x08" + struct.pack("<I", len(inner)), b"\x46" + esf.cauleb(5) + props)
    compressed = b.rec("COMPRESSED_DATA", b"\x46" + esf.cauleb(len(packed), 5) + packed, info, width=5)
    return b.file([body, compressed])


def view(data):
    return gen.describe(esf.Esf(data))


class Codec(unittest.TestCase):
    def test_cauleb_keeps_a_padded_width_and_grows_when_it_must(self):
        self.assertEqual(esf.cauleb(5), b"\x05")
        self.assertEqual(esf.cauleb(0x123), b"\x82\x23")
        self.assertEqual(esf.cauleb(5, 3), b"\x80\x80\x05")
        self.assertEqual(esf.cauleb(0x123, 1), b"\x82\x23")
        self.assertEqual(esf.read_cauleb(b"\x80\x82\x23", 0), (0x123, 3))

    def test_untouched_file_writes_back_byte_identical(self):
        data = outer_file()
        self.assertEqual(esf.Esf(data).to_bytes(), data)

    def test_expanding_records_without_changing_them_is_byte_identical(self):
        data = inner_file()
        e = esf.Esf(data)
        for entry in gen.options_block(e).entries():
            for node in entry.nodes:
                if isinstance(node, esf.Record):
                    node.entries()
        self.assertEqual(e.to_bytes(), data)

    def test_new_strings_are_appended_and_existing_ones_reused(self):
        e = esf.Esf(inner_file())
        before = len(e.ascii)
        self.assertEqual(e.ascii_index("CLAN_ELDERS"), e.ascii_index("CLAN_ELDERS"))
        self.assertEqual(len(e.ascii), before)
        new = e.ascii_index("att_mp_versus")
        self.assertEqual(new, before)
        again = esf.Esf(e.to_bytes())
        self.assertEqual(again.ascii[new], "att_mp_versus")

    def test_lzma_round_trip_with_cas_settings(self):
        data = bytes(range(256)) * 400
        props = bytes.fromhex("5d00000400")
        self.assertEqual(esf.lzma_decompress(esf.lzma_compress(data, props), props, len(data)), data)

    def test_lzma_stream_has_no_end_marker_like_cas(self):
        # A decoder told the size rejects a stream that goes on to an end marker, so this one must stop where the data does.
        data = bytes(i * i % 251 for i in range(50000))
        props = bytes.fromhex("5d00000400")
        stream = esf.lzma_compress(data, props)
        marked = lzma.compress(data, format=lzma.FORMAT_RAW, filters=esf.lzma_filters(props))
        self.assertLess(len(stream), len(marked))
        strict = lzma.LZMADecompressor(format=lzma.FORMAT_ALONE)
        self.assertEqual(strict.decompress(props + struct.pack("<Q", len(data)) + stream), data)
        self.assertTrue(strict.eof)

    def test_a_stream_with_an_end_marker_is_read_too(self):
        # 1212's 2026-12-18 release packed its start position with one.
        data = bytes(i * i % 251 for i in range(50000))
        props = bytes.fromhex("5d00000400")
        marked = lzma.compress(data, format=lzma.FORMAT_RAW, filters=esf.lzma_filters(props))
        self.assertEqual(esf.lzma_decompress(marked, props, len(data)), data)

    def test_a_marked_stream_that_is_cut_short_or_of_another_size_is_refused(self):
        data = bytes(i * i % 251 for i in range(50000))
        props = bytes.fromhex("5d00000400")
        marked = lzma.compress(data, format=lzma.FORMAT_RAW, filters=esf.lzma_filters(props))
        for stream, size in ((marked[:len(marked) // 2], len(data)), (marked, len(data) - 1), (marked, len(data) + 1)):
            with self.assertRaises((AssertionError, lzma.LZMAError)):
                esf.lzma_decompress(stream, props, size)


class Patch(unittest.TestCase):
    def setUp(self):
        self.patched = gen.patch_startpos(outer_file())
        self.view = view(self.patched)

    def test_every_playable_faction_gets_versus_and_coop(self):
        for faction in ("mk_fact_portugal", "mk_fact_castile", "mk_fact_france", "mk_fact_milan"):
            self.assertEqual(sorted(self.view[faction])[-2:], [2, 4], faction)
            self.assertEqual([m["key"] for m in self.view[faction][2]], ["att_victory_mp_versus"])
            self.assertEqual([m["key"] for m in self.view[faction][4]], ["att_victory_mp_coop"])
            self.assertEqual(self.view[faction][2][0]["victory_type"], "att_mp_versus")
            self.assertEqual(self.view[faction][4][0]["victory_type"], "att_mp_coop")
        self.assertNotIn("mk_fact_papacy", self.view)

    def test_mission_text_keys_follow_the_mission(self):
        mission = self.view["mk_fact_france"][4][0]
        self.assertEqual(mission["title"], "missions_localised_title_att_victory_mp_coop")
        self.assertEqual(mission["description"], "missions_localised_description_att_victory_mp_coop")

    def test_only_vanilla_mp_objective_kinds_remain_with_sp_numbers(self):
        o = self.view["mk_fact_france"][2][0]["objectives"]
        self.assertEqual(sorted(o), ["CONTROL_N_PROVINCES_INCLUDING", "CONTROL_N_REGIONS_INCLUDING", "OWN_N_UNITS",
                                     "RESEARCH_N_TECHS_OF_TYPE_X"])
        self.assertEqual(o["CONTROL_N_REGIONS_INCLUDING"], (50, []))
        self.assertEqual(o["CONTROL_N_PROVINCES_INCLUDING"], (8, ["mk_prov_paris", "mk_prov_lyon"]))
        self.assertEqual(o["OWN_N_UNITS"], 150)
        self.assertEqual(o["RESEARCH_N_TECHS_OF_TYPE_X"], (10, ["rom_roman_civ_top", "rom_roman_mil_top"],
                                                           "mission_text_text_mis_activity_research_n_techs_of_type_x"))

    def test_coop_eases_regions_and_provinces_and_uses_the_coop_tech_text(self):
        o = self.view["mk_fact_france"][4][0]["objectives"]
        self.assertEqual(o["CONTROL_N_REGIONS_INCLUDING"], (25, []))
        self.assertEqual(o["CONTROL_N_PROVINCES_INCLUDING"], (5, []))
        self.assertEqual(o["RESEARCH_N_TECHS_OF_TYPE_X"][2], "mission_text_text_mis_activity_research_n_techs_of_type_x_coop")

    def test_coop_names_no_provinces_so_allies_cannot_block_each_other(self):
        self.assertEqual(self.view["mk_fact_england"][2][0]["objectives"]["CONTROL_N_PROVINCES_INCLUDING"], (8, ENGLISH_PROVINCES))
        self.assertEqual(self.view["mk_fact_england"][4][0]["objectives"]["CONTROL_N_PROVINCES_INCLUDING"], (5, []))

    def test_portugal_uses_the_portuguese_set_stored_under_castile(self):
        self.assertEqual(self.view["mk_fact_portugal"][2][0]["objectives"]["CONTROL_N_PROVINCES_INCLUDING"], (8, ["mk_prov_olisipo"]))
        self.assertEqual(self.view["mk_fact_castile"][2][0]["objectives"]["CONTROL_N_PROVINCES_INCLUDING"], (8, ["mk_prov_toletum"]))

    def test_factions_without_sp_missions_get_the_generic_mission_and_no_sp_type(self):
        self.assertEqual(sorted(self.view["mk_fact_milan"]), [2, 4])
        o = self.view["mk_fact_milan"]
        self.assertEqual(o[2][0]["objectives"]["CONTROL_N_PROVINCES_INCLUDING"], (gen.GENERIC_PROVINCES[0], []))
        self.assertEqual(o[4][0]["objectives"]["CONTROL_N_PROVINCES_INCLUDING"], (gen.GENERIC_PROVINCES[1], []))
        self.assertEqual(o[2][0]["objectives"]["OWN_N_UNITS"], 150)

    def test_sp_missions_are_unchanged(self):
        before = view(outer_file())
        for faction, types in before.items():
            self.assertEqual(self.view[faction][0], types[0], faction)

    def test_both_copies_of_the_block_are_patched_alike(self):
        e = esf.Esf(self.patched)
        inner = esf.compressed_inner(e)
        self.assertEqual(gen.describe(esf.Esf(inner)), self.view)

    def test_a_start_position_that_already_has_mp_missions_is_refused(self):
        with self.assertRaisesRegex(ValueError, "already has MP missions"):
            gen.patch_startpos(self.patched)


class Build(unittest.TestCase):
    def run_build(self, src):
        out = os.path.join(os.path.dirname(src), "out.pack")
        return subprocess.run([sys.executable, os.path.join(ROOT, "tools", "packtool.py"), "build", src, out],
                              capture_output=True, text=True)

    def test_building_the_fixes_pack_without_the_generated_start_position_fails(self):
        with tempfile.TemporaryDirectory() as tmp:
            src = os.path.join(tmp, "src")
            os.makedirs(src)
            with open(os.path.join(src, "a.txt"), "w") as f:
                f.write("x")
            result = self.run_build(src)
            self.assertNotEqual(result.returncode, 0)
            self.assertIn("gen_mp_victory.py", result.stderr)

    def test_other_source_trees_do_not_need_it(self):
        with tempfile.TemporaryDirectory() as tmp:
            src = os.path.join(tmp, "src-tracer")
            os.makedirs(src)
            with open(os.path.join(src, "a.txt"), "w") as f:
                f.write("x")
            self.assertEqual(self.run_build(src).returncode, 0)


@unittest.skipUnless(source_pack(), "needs 1212compbuild_v2.pack")
class RealStartPos(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.original = gen.read_startpos(source_pack())
        cls.patched = gen.patch_startpos(cls.original)
        cls.before, cls.after = view(cls.original), view(cls.patched)

    def test_reader_writes_1212s_file_back_byte_identical(self):
        self.assertEqual(esf.Esf(self.original).to_bytes(), self.original)

    def test_all_58_playable_factions_have_both_mp_missions(self):
        playable = gen.playable_factions(esf.Esf(self.original))
        self.assertEqual(len(playable), 58)
        for faction in playable:
            self.assertEqual(self.after[faction][2][0]["key"], "att_victory_mp_versus")
            self.assertEqual(self.after[faction][4][0]["key"], "att_victory_mp_coop")

    def test_sp_missions_are_unchanged(self):
        self.assertEqual({f: t[0] for f, t in self.after.items() if 0 in t}, {f: t[0] for f, t in self.before.items()})

    def test_both_copies_agree(self):
        inner = esf.compressed_inner(esf.Esf(self.patched))
        self.assertEqual(gen.describe(esf.Esf(inner)), self.after)

    def test_the_inner_esf_differs_only_in_the_options_block_and_the_string_table(self):
        before = esf.compressed_inner(esf.Esf(self.original))
        after = esf.compressed_inner(esf.Esf(self.patched))
        b, a = esf.Esf(before), esf.Esf(after)
        for key, value in b.ascii.items():
            self.assertEqual(a.ascii[key], value)
        for old, new in zip(b.root.nodes(), a.root.nodes()):
            if old.name == "CAMPAIGN_PREOPEN_MAP_INFO":
                for o, n in zip(old.nodes(), new.nodes()):
                    if o.name != "VICTORY_MISSION_OPTIONS":
                        self.assertEqual(o.to_bytes(), n.to_bytes())
            else:
                self.assertEqual(old.to_bytes(), new.to_bytes())

    def test_province_counts_are_never_below_the_required_list(self):
        for faction, types in self.after.items():
            for mode in (2, 4):
                count, listed = types[mode][0]["objectives"]["CONTROL_N_PROVINCES_INCLUDING"]
                self.assertGreaterEqual(count, len(listed), faction)

    def test_no_coop_mission_names_a_province(self):
        for faction, types in self.after.items():
            self.assertEqual(types[4][0]["objectives"]["CONTROL_N_PROVINCES_INCLUDING"][1], [], faction)

    def test_1212s_stream_without_its_marker_ends_the_way_ours_does(self):
        # The replay on 1212's own stream: with no marker every byte is read and nothing is left over. Since the
        # 2026-12-18 release the stream has one, so the replay stops before it, and ours must still come out without.
        array, info = esf.Esf(self.original).root.child("COMPRESSED_DATA").nodes()
        raw = array.payload()
        inner = esf.compressed_inner(esf.Esf(self.original))
        props = info.nodes()[1].payload()
        if not esf.ends_cleanly(raw, inner, props):
            raw = esf.drop_end_marker(raw, inner, props)
        self.assertEqual(esf.range_coder_end(raw, inner, props), (len(raw), 0))

    def test_the_outer_file_differs_only_in_the_options_block_and_compressed_data(self):
        old, new = esf.Esf(self.original), esf.Esf(self.patched)
        for o, n in zip(old.root.nodes(), new.root.nodes()):
            if o.name == "CAMPAIGN_PREOPEN_MAP_INFO":
                for oc, nc in zip(o.nodes(), n.nodes()):
                    if oc.name != "VICTORY_MISSION_OPTIONS":
                        self.assertEqual(oc.to_bytes(), nc.to_bytes())
            elif o.name != "COMPRESSED_DATA":
                self.assertEqual(o.to_bytes(), n.to_bytes())

    def test_portugals_list_is_portuguese(self):
        self.assertIn("mk_prov_olisipo", self.after["mk_fact_portugal"][2][0]["objectives"]["CONTROL_N_PROVINCES_INCLUDING"][1])

    def test_compressed_size_stays_near_the_original(self):
        self.assertLess(abs(len(self.patched) - len(self.original)), 1024 * 1024)

    def test_output_is_deterministic(self):
        self.assertEqual(gen.patch_startpos(self.original), self.patched)


if __name__ == "__main__":
    unittest.main()
