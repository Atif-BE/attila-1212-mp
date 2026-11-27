"""Generate the start position with MP victory missions (VICT-1, notes/victory_objectives.md).

1212's start position has no versus or co-op victory missions, so the MP Objectives screen is empty. This adds them to
1212's own file, in both copies of the block (the file itself, and the ESF inside its COMPRESSED_DATA).

Input:  campaigns/main_attila/startpos.esf in source-packs/1212startpos-25.11.26.pack (or the pack named on the command line)
Output: src/campaigns/main_attila/startpos.esf (git-ignored: it is 1212's data and 8 MB)

Usage: python tools/gen_mp_victory.py [pack]
Run it before building the fixes pack, and again when 1212 updates its start position. The output is deterministic.
"""
import os
import sys

import attila_esf as esf
import packtool

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DEFAULT_PACK = os.path.join(ROOT, "source-packs", "1212startpos-25.11.26.pack")
STARTPOS = "campaigns/main_attila/startpos.esf"
OUTPUT = os.path.join(ROOT, "src", *STARTPOS.split("/"))

SP_TYPE = 0
SP_MISSION = "att_victory_mission_2_military_victory"
IMPL = "CAMPAIGN_MISSION_OBJECTIVE_IMPL_"
REGIONS, PROVINCES, TECHS, UNITS = ("CONTROL_N_REGIONS_INCLUDING", "CONTROL_N_PROVINCES_INCLUDING",
                                    "RESEARCH_N_TECHS_OF_TYPE_X", "OWN_N_UNITS")
TECH_CATEGORIES = ("rom_roman_civ_top", "rom_roman_mil_top")
VERSUS, COOP = 2, 4
MP_MODES = {
    VERSUS: {"key": "att_victory_mp_versus", "victory_type": "att_mp_versus",
             "tech_text": "mission_text_text_mis_activity_research_n_techs_of_type_x"},
    COOP: {"key": "att_victory_mp_coop", "victory_type": "att_mp_coop",
           "tech_text": "mission_text_text_mis_activity_research_n_techs_of_type_x_coop"},
}
# Factions whose missions 1212 stored under another faction: (holder, which of its mission sets).
STRANDED_MISSIONS = {"mk_fact_portugal": ("mk_fact_castile", 1)}
# Playable factions with no SP missions at all: (versus, co-op) province counts, the median of the 40 that have them.
GENERIC_PROVINCES = (14, 9)
GENERIC_UNITS = 150


def options_block(e):
    return e.root.child("CAMPAIGN_PREOPEN_MAP_INFO").child("VICTORY_MISSION_OPTIONS")


def playable_factions(e):
    setup = e.root.child("CAMPAIGN_PREOPEN_MAP_INFO").child("CAMPAIGN_PLAYERS_SETUP").child("PLAYERS_ARRAY")
    playable = []
    for entry in setup.entries():
        nodes = entry.nodes[0].nodes()
        at = next(i for i, n in enumerate(nodes) if n.name is None and n.tag == esf.TAG_ASCII)
        if nodes[at + 2].tag == 0x12:
            playable.append(e.string(nodes[at]))
    return playable


def missions_of(typed_entry):
    return [m.nodes[0] for m in typed_entry.nodes[1].entries()]


def set_objectives(e, mission, mode, generic):
    """Cut a mission's objectives down to the four MP kinds and apply the mode's numbers."""
    objectives = mission.child("CAMPAIGN_MISSION_OBJECTIVES_AND_PAYLOAD").child("OBJECTIVES").entries()
    kept = []
    for entry in objectives:
        impl = entry.nodes[0].nodes()[1]
        kind = impl.name[len(IMPL):]
        if kind not in (REGIONS, PROVINCES, TECHS, UNITS):
            continue
        kept.append(entry)
        values = impl.nodes()
        if kind == REGIONS and mode == COOP:
            values[0] = esf.uint_value(e.uint(values[0]) // 2)
        elif kind == PROVINCES and (generic or mode == COOP):
            count = GENERIC_PROVINCES[mode == COOP] if generic else round(e.uint(values[0]) * 2 / 3)
            values[0] = esf.uint_value(count)
            values[1] = esf.string_array([])  # allies can't both own a named province, and many lists overlap
        elif kind == TECHS:
            values[1] = esf.string_array([e.ascii_index(t) for t in TECH_CATEGORIES])
            values[2].nodes()[0] = esf.string_value(e.ascii_index(MP_MODES[mode]["tech_text"]))
        elif kind == UNITS and generic:
            values[0] = esf.uint_value(GENERIC_UNITS)
    assert len(kept) == 4, [en.nodes[0].nodes()[1].name for en in objectives]
    objectives[:] = kept


def build_mission(e, source, mode, generic):
    """An MP mission from a faction's SP mission: the SP record with its keys and objectives changed."""
    mission = esf.copy_record(e.names, source)
    nodes = mission.nodes()
    keys = MP_MODES[mode]
    strings = [i for i, n in enumerate(nodes) if n.name is None and n.tag == esf.TAG_ASCII]
    assert e.string(nodes[strings[0]]) == SP_MISSION and e.string(nodes[strings[2]]) == SP_MISSION
    key = esf.string_value(e.ascii_index(keys["key"]))
    nodes[strings[0]] = nodes[strings[2]] = key
    nodes[strings[-1]] = esf.string_value(e.ascii_index(keys["victory_type"]))
    title, description = [n for n in nodes if n.name == "CAMPAIGN_LOCALISATION"]
    title.nodes()[0] = esf.string_value(e.ascii_index("missions_localised_title_" + keys["key"]))
    description.nodes()[0] = esf.string_value(e.ascii_index("missions_localised_description_" + keys["key"]))
    set_objectives(e, mission, mode, generic)
    return mission


def mp_type_entries(e, block_template, source, generic):
    """The versus and co-op entries of a VICTORY_MISSIONS_BY_TYPE_BLOCK."""
    entries = []
    for mode in (VERSUS, COOP):
        block = esf.copy_record(e.names, block_template)
        block.entries()[:] = [esf.Entry(1, [build_mission(e, source, mode, generic)])]
        entries.append(esf.Entry(1, [esf.uint_value(mode), block]))
    return entries


def add_mp_missions(e):
    options = options_block(e).entries()
    sets = {}  # faction -> its SP_MISSION records, in order
    for entry in options:
        faction, by_type = e.string(entry.nodes[0]), entry.nodes[1]
        for typed in by_type.entries():
            if e.uint(typed.nodes[0]) != SP_TYPE:
                raise ValueError(f"{faction} already has MP missions: 1212 may have restored them, so VICT-1 needs a new look")
            sets[faction] = [m for m in missions_of(typed) if e.string(m.nodes()[0]) == SP_MISSION]

    first_by_type = options[0].nodes[1]
    block_template = first_by_type.entries()[0].nodes[1]
    generic_source = sets[e.string(options[0].nodes[0])][0]
    by_type_template = esf.copy_record(e.names, first_by_type)

    for entry in options:
        entry.nodes[1].entries().extend(mp_type_entries(e, block_template, sets[e.string(entry.nodes[0])][0], False))

    for faction in playable_factions(e):
        if faction in sets:
            continue
        holder = STRANDED_MISSIONS.get(faction)
        source = sets[holder[0]][holder[1]] if holder else generic_source
        by_type = esf.copy_record(e.names, by_type_template)
        by_type.entries()[:] = mp_type_entries(e, block_template, source, holder is None)
        options.append(esf.Entry(1, [esf.string_value(e.ascii_index(faction)), by_type]))


def patch_startpos(data):
    e = esf.Esf(data)
    inner = esf.Esf(esf.compressed_inner(e))
    add_mp_missions(inner)
    esf.set_compressed_inner(e, inner.to_bytes())
    add_mp_missions(e)
    return e.to_bytes()


def describe_mission(e, mission):
    nodes = mission.nodes()
    strings = [n for n in nodes if n.name is None and n.tag == esf.TAG_ASCII]
    title, description = [n for n in nodes if n.name == "CAMPAIGN_LOCALISATION"]
    objectives = {}
    for entry in mission.child("CAMPAIGN_MISSION_OBJECTIVES_AND_PAYLOAD").child("OBJECTIVES").entries():
        impl = entry.nodes[0].nodes()[1]
        kind, values = impl.name[len(IMPL):], impl.nodes()
        if kind in (REGIONS, PROVINCES):
            objectives[kind] = (e.uint(values[0]), e.strings(values[1]))
        elif kind == TECHS:
            objectives[kind] = (e.uint(values[0]), e.strings(values[1]), e.string(values[2].nodes()[0]))
        elif kind == UNITS:
            objectives[kind] = e.uint(values[0])
        else:
            objectives.setdefault(kind, []).append(e.render(impl))
    return {
        "key": e.string(strings[0]),
        "title": e.string(title.nodes()[0]),
        "description": e.string(description.nodes()[0]),
        "victory_type": e.string(strings[-1]),
        "objectives": objectives,
        "tree": e.render(mission),
    }


def describe(e):
    """faction -> type -> missions, for tests and for reading the result. Comparable across files."""
    result = {}
    for entry in options_block(e).entries():
        typed = entry.nodes[1].entries()
        result[e.string(entry.nodes[0])] = {e.uint(t.nodes[0]): [describe_mission(e, m) for m in missions_of(t)] for t in typed}
    return result


def read_startpos(pack):
    for name, offset, size in packtool.read_index(pack):
        if name == STARTPOS:
            with open(pack, "rb") as f:
                f.seek(offset)
                return f.read(size)
    raise ValueError(f"{STARTPOS} not found in {pack}")


def main():
    pack = sys.argv[1] if len(sys.argv) > 1 else DEFAULT_PACK
    data = patch_startpos(read_startpos(pack))
    os.makedirs(os.path.dirname(OUTPUT), exist_ok=True)
    with open(OUTPUT, "wb") as f:
        f.write(data)
    view = describe(esf.Esf(data))
    print(f"{OUTPUT}: {len(data)} bytes, {sum(VERSUS in t for t in view.values())} factions with MP victory missions")


if __name__ == "__main__":
    main()
