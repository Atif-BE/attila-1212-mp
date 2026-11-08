#!/usr/bin/env python3
"""Generates the benchmark battles in src-bench/ (git-ignored), for tools/bench.py.

Usage: python tools/gen_bench.py

Each city gets two battles with the same fixed camera path, so their frame times compare directly:
  <city>_siege  scripted armies, fires, artillery, missiles and a melee at the wall (effects, combat load)
  <city>_empty  one unit a side and no orders (buildings, decorations, terrain)
Both start without deployment and quit the game at the end. The script appends each segment name to
bench_marks.txt in the game folder as the segment starts; bench.py timestamps the lines as they appear,
because os.time() does not advance inside a battle. Map points come from the city's tile files (capture_location_list.xml,
deployment_areas.xml) in tile coordinates; TILE_TO_BATTLE turns them into battle coordinates.
Findings and status: notes/performance/benchmarks.md.
"""
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "src-bench")
TILE_SCALE, TILE_SIZE = 2.0, 1024.0  # tile units are half-metres; battle frame is centred, its y runs against tile z (solved from engine building probes, 24 of 24 exact)


def tile_to_battle(x, z):
    half = TILE_SCALE * TILE_SIZE / 2
    return round(TILE_SCALE * x - half, 1), round(half - TILE_SCALE * z, 1)


CITIES = {
    "prag": {
        "map": "terrain/tiles/battle/assembly_kit/prag large/battlefield",
        "climate": "ROME_Continental",
        "ground": 24.0,  # absolute terrain height in the city (engine: unit and building positions at y 23-24)
        "points": {  # tile coordinates, from Custom Cities' prag large tile files
            "plaza_main": (337.6, 702.1),
            "plaza_a": (522.9, 612.6),
            "plaza_b": (659.1, 614.7),
            "plaza_c": (447.9, 542.6),
            "gate_n": (552.0, 695.7),
            "gate_nw": (322.9, 761.0),
            "gate_s": (500.4, 474.5),
            "outside_gate_n": (620.0, 780.0),
            "attack_camp": (900.0, 700.0),
            "far_corner": (950.0, 960.0),
        },
        "defender": ("mk_fact_bohemia", [
            ("mk_boh_t2_general_bodyguard", "plaza_main", 0, 0),
            ("mk_boh_t2_crossbowmen", "plaza_a", 0, 0), ("mk_boh_t2_crossbowmen", "plaza_a", -20, 20),
            ("mk_boh_t2_crossbowmen", "plaza_a", 20, -20),
            ("mk_boh_t2_archers", "plaza_c", 0, 0), ("mk_boh_t2_archers", "plaza_c", 15, 15),
            ("mk_boh_t2_halberdiers", "plaza_b", 0, 0), ("mk_boh_t2_halberdiers", "plaza_b", -20, 15),
            ("mk_boh_t2_pavise_spearmen", "plaza_b", 0, -20), ("mk_boh_t2_pavise_spearmen", "plaza_b", -35, 0),
            ("mk_boh_t2_sergeants", "gate_n", -15, -20), ("mk_boh_t2_sergeants", "gate_n", -35, -20),
            ("mk_boh_t2_mounted_sergeants", "plaza_main", 60, -30), ("mk_boh_t2_mounted_sergeants", "plaza_main", 80, -40),
        ]),
        "attacker": ("mk_fact_hre", [
            ("mk_hre_t2_reichshauptmann_und_gefolge", "attack_camp", 30, 100),
            ("mk_eur_t1_trebuchet", "attack_camp", 20, -80), ("mk_eur_t1_trebuchet", "attack_camp", 20, -40),
            ("mk_eur_t1_trebuchet", "attack_camp", 20, 0), ("mk_eur_t1_trebuchet", "attack_camp", 20, 40),
            ("mk_hre_t2_armbrustschutzen", "attack_camp", -60, -60), ("mk_hre_t2_armbrustschutzen", "attack_camp", -60, -20),
            ("mk_hre_t2_armbrustschutzen", "attack_camp", -60, 20), ("mk_hre_t2_armbrustschutzen", "attack_camp", -60, 60),
            ("mk_hre_t2_bogenschutzen", "attack_camp", -50, -100), ("mk_hre_t2_bogenschutzen", "attack_camp", -50, 100),
            ("mk_hre_t2_fussknecht_spiesser", "attack_camp", -20, -60), ("mk_hre_t2_fussknecht_spiesser", "attack_camp", -20, -20),
            ("mk_hre_t2_fussknecht_spiesser", "attack_camp", -20, 20), ("mk_hre_t2_fussknecht_spiesser", "attack_camp", -20, 60),
            ("mk_hre_t2_renner", "attack_camp", 40, -120), ("mk_hre_t2_renner", "attack_camp", 40, 140),
        ]),
        "empty_units": (("mk_boh_t2_general_bodyguard", "plaza_main", 0, 0), ("mk_hre_t2_reichshauptmann_und_gefolge", "far_corner", 0, 0)),
        "fires": ("plaza_main", "plaza_a", "plaza_b", "plaza_c"),
        # camera segments: name, seconds, (from point, height above ground, offset), (look-at point, height)
        "camera": [
            ("wide_orbit", 20, ("attack_camp", 110, (-40, 120)), ("plaza_a", 0), ("attack_camp", 110, (-40, -260)), ("plaza_a", 0)),
            ("gate_wall", 15, ("outside_gate_n", 40, (-20, 40)), ("gate_n", 6), ("outside_gate_n", 30, (-70, 10)), ("gate_n", 6)),
            ("low_pass_a", 10, ("plaza_b", 18, (0, 0)), ("plaza_a", 2), ("plaza_a", 18, (0, 0)), ("plaza_main", 2)),
            ("low_pass_b", 10, ("plaza_a", 18, (-60, 30)), ("plaza_main", 2), ("plaza_main", 18, (20, -15)), ("gate_nw", 2)),
            ("melee_gate", 15, ("outside_gate_n", 30, (40, 50)), ("outside_gate_n", 0), ("outside_gate_n", 30, (-60, 60)), ("outside_gate_n", 0)),
            ("overview", 12, ("plaza_a", 120, (0, -250)), ("plaza_a", 0), ("plaza_a", 120, (0, 250)), ("plaza_a", 0)),
        ],
    },
}


FIELD_ROLES = ("gen", "cav", "cav", "cav", "cav", "inf", "inf", "inf", "inf", "inf", "inf", "inf", "inf", "inf",
               "mis", "mis", "mis", "mis", "mis", "mis")
FIELD_ARMIES = {  # faction, then unit keys by role, cycled
    "boh": ("mk_fact_bohemia", {"gen": ["mk_boh_t2_general_bodyguard"], "cav": ["mk_boh_t2_knights", "mk_boh_t2_mounted_sergeants"],
            "inf": ["mk_boh_t2_halberdiers", "mk_boh_t2_pavise_spearmen", "mk_boh_t2_sergeants"],
            "mis": ["mk_boh_t2_crossbowmen", "mk_boh_t2_archers"]}),
    "hun": ("mk_fact_hungary", {"gen": ["mk_hun_t2_general_bodyguard"], "cav": ["mk_hun_t2_knight", "mk_hun_t2_light_lancer"],
            "inf": ["mk_hun_t2_pavise_spearmen", "mk_hun_t2_sword", "mk_hun_t2_militia_spear"],
            "mis": ["mk_hun_t2_crossbowmen", "mk_hun_t2_archers"]}),
    "pol": ("mk_fact_lesserpoland", {"gen": ["mk_pol_t2_general_bodyguard"], "cav": ["mk_pol_t2_knight", "mk_pol_t2_mounted_sergeants"],
            "inf": ["mk_pol_t2_halberdier", "mk_pol_t2_pavise_spearmen", "mk_pol_t2_sergeant_swordsmen"],
            "mis": ["mk_pol_t2_heavy_crossbowmen", "mk_pol_t2_lithuanian_archers"]}),
    "gpl": ("mk_fact_greaterpoland", {"gen": ["mk_pol_t2_general_bodyguard"], "cav": ["mk_pol_t2_lithuanian_cavalry", "mk_pol_t2_mounted_sergeants"],
            "inf": ["mk_pol_t2_heavy_axemen", "mk_pol_t2_levy_spearmen", "mk_pol_t2_german_maa"],
            "mis": ["mk_pol_t2_levy_crossbowmen", "mk_pol_t2_lithuanian_archers"]}),
    "hre": ("mk_fact_hre", {"gen": ["mk_hre_t2_reichshauptmann_und_gefolge"], "cav": ["mk_hre_t2_glevener", "mk_hre_t2_renner"],
            "inf": ["mk_hre_t2_fussknecht_spiesser", "mk_hre_t2_fussknecht", "mk_hre_t2_burgerwehr_spiesser"],
            "mis": ["mk_hre_t2_armbrustschutzen", "mk_hre_t2_bogenschutzen"]}),
    "eng": ("mk_fact_england", {"gen": ["mk_eng_t2_general_bodyguard"], "cav": ["mk_eng_t2_knights", "mk_eng_t2_mounted_serjeants"],
            "inf": ["mk_eng_t2_billmen", "mk_eng_t2_serjeants", "mk_eng_t2_spearmen"],
            "mis": ["mk_eng_t2_longbowmen", "mk_eng_t2_welsh_longbowmen"]}),
    "sil": ("mk_fact_silesia", {"gen": ["mk_pol_t2_general_bodyguard"], "cav": ["mk_pol_t2_knight", "mk_hre_t2_renner"],
            "inf": ["mk_hre_t2_fussknecht_spiesser", "mk_pol_t2_halberdier", "mk_pol_t2_sergeant_swordsmen"],
            "mis": ["mk_pol_t2_heavy_crossbowmen", "mk_hre_t2_bogenschutzen"]}),
}
FIELDS = {
    "field": {
        "map": "terrain/battles/catalaunian_plains/",  # vanilla, open plain (its historical battle has 4 armies)
        "climate": None,
        "playable": 1924,
        "line_y": 160,  # each alliance's front line, metres from the centre
        "alliances": (("boh", "hun", "pol", "gpl"), ("hre", "eng", "sil", "hre")),
        # camera segments: name, seconds, from (x, height above ground, y), look at (x, height, y), to (x, h, y), look at (x, h, y)
        "camera": [
            ("overview", 15, (0, 260, -700), (0, 0, 0), (450, 260, -600), (0, 0, 0)),
            ("advance", 15, (-450, 35, -320), (-200, 0, -60), (450, 35, -320), (200, 0, -60)),
            ("clash_wide", 20, (-350, 70, -200), (0, 0, 0), (350, 70, -200), (0, 0, 0)),
            ("melee_close", 20, (-120, 14, -45), (-40, 2, 0), (120, 14, -45), (40, 2, 0)),
            ("overview_end", 15, (-450, 220, 600), (0, 0, 0), (0, 220, 700), (0, 0, 0)),
        ],
    },
}


def field_units(army_i, side, key_set, cx, line_y, facing):
    sign = -1 if side == 0 else 1
    rows = {"inf": (0, 7), "mis": (1, 6), "cav": (2, 5), "gen": (2, 5)}
    slot = {"inf": 0, "mis": 0, "cav": 0, "gen": 0}
    out = []
    for i, role in enumerate(FIELD_ROLES):
        keys = key_set[role]
        key = keys[slot[role] % len(keys)]
        row = rows[role][0]
        col = slot[role] if role != "cav" else slot[role] + (1 if slot[role] >= 2 else 0)
        if role == "gen":
            col = 2
        n = rows[role][1]
        x = cx + (col - (n - 1) / 2) * 30
        y = sign * (line_y + row * 40)
        slot[role] += 1
        out.append(f"\t\t\t<unit script_name=\"a{side}{army_i}_{i + 1:02d}\">\n\t\t\t\t<unit_type type=\"{key}\"/>\n"
                   f"\t\t\t\t<position x=\"{x:.1f}\" y=\"{y:.1f}\"/>\n\t\t\t\t<orientation radians=\"{facing}\"/>\n"
                   f"\t\t\t\t<width metres=\"28\"/>\n\t\t\t</unit>")
    return "\n".join(out)


def field_xml(name, field, script):
    alliances = []
    for side, armies in enumerate(field["alliances"]):
        facing = 0.0 if side == 0 else 3.1416
        body = []
        for ai, army in enumerate(armies):
            faction, keys = FIELD_ARMIES[army]
            cx = (ai - 1.5) * 210
            dep_y = -field["line_y"] - 40 if side == 0 else field["line_y"] + 40
            body.append(f"\t\t<army>\n\t\t\t<faction>{faction}</faction>\n\t\t\t<deployment_area>\n\t\t\t\t<centre x=\"0\" y=\"{dep_y}\"/>\n"
                        f"\t\t\t\t<width metres=\"900\"/>\n\t\t\t\t<height metres=\"200\"/>\n\t\t\t\t<orientation radians=\"0\"/>\n"
                        f"\t\t\t</deployment_area>\n{field_units(ai, side, keys, cx, field['line_y'], facing)}\n\t\t</army>")
        alliances.append(f"\t<alliance id=\"{side}\">\n" + "\n".join(body) +
                         "\n\t\t<victory_condition>\n\t\t\t<kill_or_rout_enemy/>\n\t\t</victory_condition>\n"
                         "\t\t<rout_position x=\"0\" y=\"0\"/>\n\t</alliance>")
    return ("<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<battle>\n" + "\n".join(alliances) +
            f"\n\t<battle_description>\n\t\t<battle_script prepare_for_fade_in=\"true\">{script}</battle_script>\n"
            "\t\t<time_of_day>day</time_of_day>\n\t\t<season>Summer</season>\n\t\t<precipitation_type>dry</precipitation_type>\n"
            "\t\t<type>land_normal</type>\n\t\t<duration>1800</duration>\n\t\t<timeout_winning_alliance_index>0</timeout_winning_alliance_index>\n"
            "\t</battle_description>\n\t<weather>\n\t\t<prevailing_wind x=\"1\" y=\"0\"/>\n\t</weather>\n\t<skip_deployment></skip_deployment>\n"
            f"\t<battle_map_definition>\n\t\t<name>{field['map']}</name>\n\t</battle_map_definition>\n"
            f"\t<playable_area dimension=\"{field['playable']}\"></playable_area>\n</battle>\n")


def field_lua(name, field):
    n_armies = [len(a) for a in field["alliances"]]
    n = len(FIELD_ROLES)
    t, cam = 0, []
    for seg, secs, (x0, h0, y0), (lx0, lh0, ly0), (x1, h1, y1), (lx1, lh1, ly1) in field["camera"]:
        cam.append(f"\tCS:action(function() Mark(\"{seg}\") cam:move_to(v({x0}, G + {h0}, {y0}), v({lx0}, G + {lh0}, {ly0}), 0, true, 40) end, {t * 1000});")
        cam.append(f"\tCS:action(function() cam:move_to(v({x1}, G + {h1}, {y1}), v({lx1}, G + {lh1}, {ly1}), {secs}, true, 40) end, {t * 1000});")
        t += secs
    total = t
    return "\n".join([
        "system.ClearRequiredFiles();",
        "require \"lua_scripts.Battle_Script_Header\";",
        "bm = battle_manager:new(empire_battle:new());",
        f"bm:out(\"mk1212 benchmark: {name}\");",
        "",
        "function Mark(label)",
        "\tlocal ok, f = pcall(io.open, \"bench_marks.txt\", \"a\");",
        "\tif ok and f then",
        f"\t\tf:write(\"{name}\\t\", label, \"\\n\");",
        "\t\tf:close();",
        "\tend;",
        "end;",
        "",
        "function Quit()",
        "\tMark(\"end\");",
        "\tif not pcall(CliExecute, \"quit\") then bm:end_benchmark() end;",
        "end;",
        "",
        "Alliances = bm:alliances();",
        "Side, UC = {}, {};",
        "for s = 1, 2 do",
        "\tSide[s] = {};",
        f"\tfor a = 1, {max(n_armies)} do",
        "\t\tlocal army = Alliances:item(s):armies():item(a);",
        "\t\tlocal uc = unitcontroller_from_army(army);",
        "\t\tuc:take_control();",
        "\t\ttable.insert(UC, uc);",
        "\t\tSide[s][a] = {};",
        f"\t\tfor i = 1, {n} do Side[s][a][i] = script_unit:new(army, string.format(\"a%d%d_%02d\", s - 1, a - 1, i)) end;",
        "\tend;",
        "end;",
        "",
        f"CS = cutscene:new(\"Benchmark\", UC[1], {(total + 2) * 1000}, function() Quit() end);",
        "cam = CS:camera();",
        "CS:set_skippable(false, nil);",
        "G = 0;",
        "",
        "function Orders(fn)",
        f"\tfor s = 1, 2 do for a = 1, {max(n_armies)} do for i = 1, {n} do pcall(fn, s, a, i, Side[s][a][i]) end end end;",
        "end;",
        "",
        "function Start()",
        "\tlocal ok, y = pcall(function() return Side[1][1][1].unit:position():get_y() end);",
        "\tif ok and y then G = y end;",
        "\tMark(\"start\");",
        "\tMark(\"#ground \" .. tostring(G));",
        "\tCS:action(function() cam:fade(false, 0.5) end, 0);",
        "\tCS:action(function() Orders(function(s, a, i, su)",
        "\t\tlocal p = su.unit:position();",
        f"\t\tsu.uc:goto_location(v(p:get_x(), (s == 1) and -15 or 15), true);",
        "\tend) end, 0);",
        "\tCS:action(function() Orders(function(s, a, i, su)",
        "\t\tsu.uc:attack_unit(Side[3 - s][a][i].unit, true, true);",
        "\tend) end, 12000);",
        *cam,
        f"\tCS:action(function() cam:fade(true, 0.5) end, {total * 1000});",
        "\tCS:start();",
        "end;",
        "",
        "bm:setup_battle(function() Start() end);",
        "",
    ])


PROBE_PATHS = ("bench_marks.txt", "C:/Users/Public/bench_marks_abs.txt", "C:\\Users\\Public\\bench_marks_win.txt")


def probe_xml():
    units = []
    for side, (faction, key, y, facing) in enumerate((("att_fact_western_roman_empire", "att_rom_magister_militum", -100, 0.0),
                                                      ("att_fact_hunni", "att_nom_scirii_warriors", 100, 3.1416))):
        units.append(f"\t<alliance id=\"{side}\">\n\t\t<army>\n\t\t\t<faction>{faction}</faction>\n\t\t\t<deployment_area>\n"
                     f"\t\t\t\t<centre x=\"0\" y=\"{y}\"/>\n\t\t\t\t<width metres=\"400\"/>\n\t\t\t\t<height metres=\"100\"/>\n"
                     f"\t\t\t\t<orientation radians=\"0\"/>\n\t\t\t</deployment_area>\n\t\t\t<unit script_name=\"p{side}\">\n"
                     f"\t\t\t\t<unit_type type=\"{key}\"/>\n\t\t\t\t<position x=\"0\" y=\"{y}\"/>\n\t\t\t\t<orientation radians=\"{facing}\"/>\n"
                     f"\t\t\t\t<width metres=\"28\"/>\n\t\t\t</unit>\n\t\t</army>\n\t\t<victory_condition>\n\t\t\t<kill_or_rout_enemy/>\n"
                     f"\t\t</victory_condition>\n\t\t<rout_position x=\"0\" y=\"0\"/>\n\t</alliance>")
    return ("<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<battle>\n" + "\n".join(units) +
            "\n\t<battle_description>\n\t\t<battle_script prepare_for_fade_in=\"true\">probe.lua</battle_script>\n"
            "\t\t<time_of_day>day</time_of_day>\n\t\t<season>Summer</season>\n\t\t<precipitation_type>dry</precipitation_type>\n"
            "\t\t<type>land_normal</type>\n\t\t<duration>600</duration>\n\t\t<timeout_winning_alliance_index>0</timeout_winning_alliance_index>\n"
            "\t</battle_description>\n\t<weather>\n\t\t<prevailing_wind x=\"1\" y=\"0\"/>\n\t</weather>\n\t<skip_deployment></skip_deployment>\n"
            f"\t<battle_map_definition>\n\t\t<name>{FIELDS['field']['map']}</name>\n\t</battle_map_definition>\n"
            f"\t<playable_area dimension=\"{FIELDS['field']['playable']}\"></playable_area>\n</battle>\n")


def probe_lua():
    paths = ", ".join('"' + p.replace("\\", "\\\\") + '"' for p in PROBE_PATHS)
    return "\n".join([
        "system.ClearRequiredFiles();",
        "require \"lua_scripts.Battle_Script_Header\";",
        "bm = battle_manager:new(empire_battle:new());",
        f"Paths = {{{paths}}};",
        "function Mark(label)",
        "\tfor k, p in ipairs(Paths) do",
        "\t\tlocal ok, f = pcall(io.open, p, \"a\");",
        "\t\tif ok and f then f:write(\"probe\\t\", label, \"\\n\"); f:close() end;",
        "\tend;",
        "end;",
        "function Start()",
        "\tMark(\"start\");",
        "\tMark(\"#io \" .. tostring(io ~= nil) .. \" home \" .. tostring(os.getenv and os.getenv(\"HOME\")));",
        "\tbm:callback(function() Mark(\"probe_seg\") end, 1000);",
        "\tbm:callback(function() Mark(\"end\"); if not pcall(CliExecute, \"quit\") then bm:end_benchmark() end end, 6000);",
        "end;",
        "bm:setup_battle(function() Start() end);",
        "",
    ])


def deployment_area():
    corners = [(-976, 972), (972, 972), (972, -976), (-976, -976)]
    pts = "\n".join(f"\t\t\t\t<position x=\"{x}\" y=\"{y}\"/>" for x, y in corners)
    return f"\t\t\t<deployment_area>\n\t\t\t\t<orientation radians=\"0\"/>\n{pts}\n\t\t\t</deployment_area>"


def unit_xml(city, i, side, key, point, dx, dz, facing):
    x, y = tile_to_battle(city["points"][point][0] + dx, city["points"][point][1] + dz)
    return (f"\t\t\t<unit script_name=\"{side}_{i:02d}\">\n\t\t\t\t<unit_type type=\"{key}\"/>\n"
            f"\t\t\t\t<position x=\"{x}\" y=\"{y}\"/>\n\t\t\t\t<orientation radians=\"{facing}\"/>\n"
            f"\t\t\t\t<width metres=\"30\"/>\n\t\t\t</unit>")


def battle_xml(name, city, units_def, units_att, script):
    alliances = []
    for aid, (faction, units), side, facing in ((0, units_def, "def", 1.5708), (1, units_att, "att", -1.5708)):
        body = "\n".join(unit_xml(city, i + 1, side, *u, facing) for i, u in enumerate(units))
        alliances.append(f"\t<alliance id=\"{aid}\">\n\t\t<army>\n\t\t\t<faction>{faction}</faction>\n{deployment_area()}\n{body}\n"
                         f"\t\t</army>\n\t\t<victory_condition>\n\t\t\t<kill_or_rout_enemy/>\n\t\t</victory_condition>\n"
                         f"\t\t<rout_position x=\"0\" y=\"0\"/>\n\t</alliance>")
    return ("<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<battle>\n" + "\n".join(alliances) +
            f"\n\t<battle_description>\n\t\t<battle_script prepare_for_fade_in=\"true\">{script}</battle_script>\n"
            "\t\t<time_of_day>day</time_of_day>\n\t\t<season>Summer</season>\n\t\t<duration>1800</duration>\n"
            "\t\t<timeout_winning_alliance_index>0</timeout_winning_alliance_index>\n"
            "\t\t<battlefield_owner_alliance_index>0</battlefield_owner_alliance_index>\n\t</battle_description>\n"
            "\t<weather>\n\t\t<prevailing_wind x=\"1\" y=\"0\"/>\n\t</weather>\n"
            f"\t<Climate>\n\t\t<name>{city['climate']}</name>\n\t</Climate>\n\t<skip_deployment></skip_deployment>\n\t<playable_area dimension=\"1952\"></playable_area>\n"
            f"\t<battle_map_definition>\n\t\t<name>{city['map']}</name>\n\t</battle_map_definition>\n</battle>\n")


def v2(city, point, dx=0, dz=0):
    x, y = tile_to_battle(city["points"][point][0] + dx, city["points"][point][1] + dz)
    return f"v({x}, {y})"


def v3(city, point, height, offset=(0, 0)):
    x, y = tile_to_battle(city["points"][point][0] + offset[0], city["points"][point][1] + offset[1])
    return f"v({x}, {round(city['ground'] + height, 1)}, {y})"


def lua(name, city, siege, n_def, n_att):
    t, cam = 0, []
    for seg, secs, (p0, h0, o0), (l0, lh0), (p1, h1, o1), (l1, lh1) in city["camera"]:
        cam.append(f"\tCS:action(function() Mark(\"{seg}\") cam:move_to({v3(city, p0, h0, o0)}, {v3(city, l0, lh0)}, 0, true, 40) end, {t * 1000});")
        cam.append(f"\tCS:action(function() cam:move_to({v3(city, p1, h1, o1)}, {v3(city, l1, lh1)}, {secs}, true, 40) end, {t * 1000});")
        t += secs
    total = t
    orders = []
    if siege:
        fires = "\n".join("\t\tSetFire(%s, %s);" % tile_to_battle(*city["points"][p]) for p in city["fires"])
        orders = [
            f"\tCS:action(function()\n{fires}\n\t\tfor i = 2, 5 do Att[i].uc:attack_location({v2(city, 'plaza_a')}, false) end;\n"
            f"\t\tfor i = 6, 11 do Att[i].uc:goto_location({v2(city, 'outside_gate_n', 30, 40)}, false) end;\n\tend, 0);",
            f"\tCS:action(function()\n\t\tfor i = 12, 15 do Att[i].uc:goto_location({v2(city, 'outside_gate_n')}, false) end;\n\tend, 10000);",
            "\tCS:action(function()\n\t\tfor i = 7, 12 do Def[i].uc:attack_unit(Att[i + 5].unit, true, true) end;\n"
            "\t\tfor i = 12, 15 do Att[i].uc:attack_unit(Def[i - 5].unit, true, true) end;\n"
            "\t\tAtt[16].uc:attack_unit(Def[13].unit, true, true); Att[17].uc:attack_unit(Def[14].unit, true, true);\n\tend, 25000);",
        ]
    lines = [
        "system.ClearRequiredFiles();",
        "require \"lua_scripts.Battle_Script_Header\";",
        "bm = battle_manager:new(empire_battle:new());",
        f"bm:out(\"mk1212 benchmark: {name}\");",
        "",
        "function Mark(label)",
        "\tlocal ok, f = pcall(io.open, \"bench_marks.txt\", \"a\");",
        "\tif ok and f then",
        f"\t\tf:write(\"{name}\\t\", label, \"\\n\");",
        "\t\tf:close();",
        "\tend;",
        "end;",
        "",
        "function SetFire(x, y)",
        "\tpcall(function() get_building_near(x, y):change_on_fire(true) end);",
        "end;",
        "",
        "function Quit()",
        "\tMark(\"end\");",
        "\tif not pcall(CliExecute, \"quit\") then bm:end_benchmark() end;",
        "end;",
        "",
        "Alliances = bm:alliances();",
        "Army_Def = Alliances:item(1):armies():item(1);",
        "Army_Att = Alliances:item(2):armies():item(1);",
        "UC_Def = unitcontroller_from_army(Army_Def);",
        "UC_Att = unitcontroller_from_army(Army_Att);",
        "UC_Att:take_control();",
        "Def, Att = {}, {};",
        f"for i = 1, {n_def} do Def[i] = script_unit:new(Army_Def, string.format(\"def_%02d\", i)) end;",
        f"for i = 1, {n_att} do Att[i] = script_unit:new(Army_Att, string.format(\"att_%02d\", i)) end;",
        "",
        f"CS = cutscene:new(\"Benchmark\", UC_Def, {(total + 2) * 1000}, function() Quit() end);",
        "cam = CS:camera();",
        "CS:set_skippable(false, nil);",
        "",
        "function Start()",
        "\tMark(\"start\");",
        "\tCS:action(function() cam:fade(false, 0.5) end, 0);",
        *orders,
        *cam,
        f"\tCS:action(function() cam:fade(true, 0.5) end, {total * 1000});",
        "\tCS:start();",
        "end;",
        "",
        "bm:setup_battle(function() Start() end);",
        "",
    ]
    return "\n".join(lines)


def write(rel, text):
    path = os.path.join(OUT, *rel.split("/"))
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write(text)


def main():
    for cname, city in CITIES.items():
        folder = f"script/benchmarks/mk1212_{cname}"
        for variant, siege in (("siege", True), ("empty", False)):
            name = f"{cname}_{variant}"
            d = city["defender"][1] if siege else [city["empty_units"][0]]
            a = city["attacker"][1] if siege else [city["empty_units"][1]]
            write(f"{folder}/{name}.xml", battle_xml(name, city, (city["defender"][0], d), (city["attacker"][0], a), f"{name}.lua"))
            write(f"{folder}/{name}.lua", lua(name, city, siege, len(d), len(a)))
            print(f"{folder}/{name}.xml + .lua")
    write("script/benchmarks/mk1212_probe/probe.xml", probe_xml())
    write("script/benchmarks/mk1212_probe/probe.lua", probe_lua())
    print("script/benchmarks/mk1212_probe/probe.xml + .lua")
    for fname, field in FIELDS.items():
        folder = f"script/benchmarks/mk1212_{fname}"
        name = f"{fname}_4v4"
        write(f"{folder}/{name}.xml", field_xml(name, field, f"{name}.lua"))
        write(f"{folder}/{name}.lua", field_lua(name, field))
        print(f"{folder}/{name}.xml + .lua")


if __name__ == "__main__":
    main()
