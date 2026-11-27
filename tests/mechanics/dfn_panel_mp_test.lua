-- DFN-5 (DEC-UI-4): in MP the rank-ups ("Found a kingdom" at 4 regions, "Found an empire" at 18) stay automatic for
-- humans (their effect is a rename; user, 2026-10-30), but the Decisions panel shows them per human faction with
-- 1212's own conditions (required regions and the current total), view only. SP unchanged.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local SCRIPTS = { "common/mk1212_localisation_lists.lua", "common/mk1212_common.lua", "mechanics/decisions/mechanics_decisions.lua", "mechanics/mechanics_lists.lua",
	"mechanics/mechanics_dynamic_faction_names.lua" }

local function regions(n)
	local out = {}
	for i = 1, n do table.insert(out, "r" .. i) end
	return out
end

local function machine(opts)
	opts = opts or {}
	local m = Mock.new({ multiplayer = opts.multiplayer ~= false, local_faction = opts.local_faction, new_game = opts.new_game,
		factions = {
			{ name = "mk_fact_a", human = true, regions = regions(opts.a_regions or 2) },
			{ name = "mk_fact_b", human = opts.b_human ~= false, regions = regions(1) },
			{ name = "mk_fact_ai", regions = regions(1) },
		} })
	local env = Scenario.load(m, SCRIPTS)
	env.highlight_component = function() end -- UI
	-- A small world of our own instead of 1212's faction lists.
	env.DYNAMIC_FACTION_NAMES_FACTIONS = { "mk_fact_a", "mk_fact_b", "mk_fact_ai" }
	env.FACTIONS_DFN_EMPIRES = {}
	env.FACTIONS_DFN_KINGDOMS = {}
	env.FACTIONS_DFN_KINGDOMS_EVENTS = opts.kingdom_events or {}
	env.FACTIONS_DFN_EMPIRES_EVENTS = {}
	env.FACTIONS_DFN_LEVEL = opts.levels or {}
	for _, key in ipairs(env.DYNAMIC_FACTION_NAMES_FACTIONS) do
		env.DFN_NAMES_LOCALISATION[key .. "_lvl2"] = key .. " kingdom" -- 1212 renames to a rank only if it has a name
		env.DFN_NAMES_LOCALISATION[key .. "_lvl3"] = key .. " empire"
	end
	env.DFN_NAMES_LOCALISATION["mk_fact_a_lvl5"] = opts.lvl5_name and "Empire of A" or nil
	env.FactionIsAlive = function() return true end -- common's check needs more of the model than this test sets up
	env.mkHRE = opts.mkHRE
	env.Add_MK1212_Common_Listeners()
	env.Add_Dynamic_Faction_Names_Listeners()
	return m, env
end

local function faction(m, key) return m.cm:model():world():faction_by_key(key) end

local function turn_start(m, key)
	local f = faction(m, key)
	m.fire("FactionTurnStart", { faction = function() return f end })
end

local function decisions(env)
	local out = {}
	for _, d in ipairs(env.PRIORITY_DECISIONS) do table.insert(out, { "priority", d[1], d[2], d[3] }) end
	for _, d in ipairs(env.AVAILABLE_DECISIONS) do table.insert(out, { d[1], d[2], d[3] }) end
	return out
end

local function renames(m)
	local out = {}
	for _, e in ipairs(m.log) do
		if e[1] == "set_faction_name_override" then table.insert(out, { e[2], e[3] }) end
	end
	return out
end

local BOTH_HUMANS = {
	{ "found_a_kingdom", "mk_fact_a", false }, { "found_an_empire", "mk_fact_a", false },
	{ "found_a_kingdom", "mk_fact_b", false }, { "found_an_empire", "mk_fact_b", false },
}

test("MP panel: every human duchy holds both rank-up decisions, the same on every machine; AI factions none", function()
	local function run(local_faction)
		local m, env = machine({ local_faction = local_faction })
		m.save()
		return decisions(env), m.saved.AVAILABLE_DECISIONS
	end
	local list1, saved1 = run("mk_fact_a")
	local list2, saved2 = run("mk_fact_b")
	eq(list1, BOTH_HUMANS)
	eq({ list2, saved2 }, { list1, saved1 })
end)

test("MP panel: both rank-ups are registered, so the panel can show their conditions", function()
	local _, env = machine()
	ok(env.REGISTRY_DECISIONS["found_a_kingdom"] and env.REGISTRY_DECISIONS["found_an_empire"], "not registered in MP")
end)

test("MP: a human reaching 4 regions still becomes a kingdom on its own, and its 'Found a kingdom' entry goes", function()
	local m, env = machine({ a_regions = 4 })
	turn_start(m, "mk_fact_a")
	eq(renames(m), { { "mk_fact_a", "campaign_localised_strings_string_mk_fact_a_lvl2" } })
	eq(env.FACTIONS_DFN_LEVEL["mk_fact_a"], 2)
	eq(decisions(env), { { "found_an_empire", "mk_fact_a", false }, BOTH_HUMANS[3], BOTH_HUMANS[4] })
end)

test("HREF-1: with HRE on in MP, the emperor gets no kingdom rank and a member no empire rank, as in SP", function()
	local m, env = machine({ a_regions = 4, mkHRE = { emperor_key = "mk_fact_a", factions = { "mk_fact_a" } } })
	turn_start(m, "mk_fact_a")
	eq(env.FACTIONS_DFN_LEVEL["mk_fact_a"], 1)
	local m2, env2 = machine({ a_regions = 18, levels = { mk_fact_a = 2 }, mkHRE = { emperor_key = "mk_fact_b", factions = { "mk_fact_a", "mk_fact_b" } } })
	turn_start(m2, "mk_fact_a")
	eq(env2.FACTIONS_DFN_LEVEL["mk_fact_a"], 2)
end)

test("MP: a human kingdom reaching 18 regions still becomes an empire on its own, and its last entry goes", function()
	local m, env = machine({ a_regions = 18, levels = { mk_fact_a = 2 } })
	turn_start(m, "mk_fact_a")
	eq(env.FACTIONS_DFN_LEVEL["mk_fact_a"], 3)
	eq(decisions(env), { BOTH_HUMANS[3], BOTH_HUMANS[4] })
end)

test("MP panel: a human that formed a scripted kingdom (rank 4) holds 'Found an empire'", function()
	local _, env = machine({ levels = { mk_fact_a = 4 }, lvl5_name = true })
	eq(decisions(env), { { "found_an_empire", "mk_fact_a", false }, BOTH_HUMANS[3], BOTH_HUMANS[4] })
end)

-- 1212 has no rank-5 name for the Persian factions, so the entry's tooltip would fail on hover: no entry then.
test("MP panel: a rank-4 human without a rank-5 name in 1212 (e.g. a Persia former) gets no 'Found an empire'", function()
	local _, env = machine({ levels = { mk_fact_a = 4 } })
	eq(decisions(env), { BOTH_HUMANS[3], BOTH_HUMANS[4] })
end)

test("MP panel: the real lists give the four Persian factions no rank-5 name, and Spain's formers one", function()
	local _, env = machine()
	for _, key in ipairs({ "mk_fact_ghurids", "mk_fact_hazaraspids", "mk_fact_ildegizids", "mk_fact_salghurids" }) do
		eq(env.DFN_NAMES_LOCALISATION[key .. "_lvl5"], nil)
	end
	ok(env.DFN_NAMES_LOCALISATION["mk_fact_aragon_lvl5"], "Aragon has a rank-5 name")
end)

test("MP panel: a faction whose kingdom comes from a scripted event holds no 'Found a kingdom'", function()
	local _, env = machine({ kingdom_events = { "mk_fact_a" } })
	eq(decisions(env), { { "found_an_empire", "mk_fact_a", false }, BOTH_HUMANS[3], BOTH_HUMANS[4] })
end)

test("MP panel: an MP save from before the panel gets the entries on load", function()
	local m, env = machine()
	m.saved = { AVAILABLE_DECISIONS = "", PRIORITY_DECISIONS = "" }
	m.load()
	env.Add_Dynamic_Faction_Names_Listeners()
	eq(decisions(env), BOTH_HUMANS)
end)

test("MP: the game state the panel entries add is the same on every machine (log and draws)", function()
	local function run(local_faction)
		local m = machine({ local_faction = local_faction, a_regions = 4 })
		turn_start(m, "mk_fact_a")
		turn_start(m, "mk_fact_b")
		return m
	end
	local m1, m2 = run("mk_fact_a"), run("mk_fact_b")
	eq_log(m1.log, m2.log)
	eq_log(m1.draws, m2.draws)
end)

test("SP: unchanged, a new game gives the human both decisions and enables 'Found a kingdom' at 4 regions", function()
	local m, env = machine({ multiplayer = false, new_game = true, local_faction = "mk_fact_a", a_regions = 4, b_human = false })
	eq(env.FACTIONS_DFN_LEVEL["mk_fact_a"], 1)
	eq(renames(m), {})
	eq(decisions(env), { { "found_a_kingdom", "mk_fact_a", true }, { "found_an_empire", "mk_fact_a", false } })
end)

-- S-006: 1212 25.11.26 gives the Persian factions no rank 5 (the Persian Empire is already an empire at rank 4).

local function persia(opts)
	opts.levels = { mk_fact_a = 4 }
	local m, env = machine(opts)
	env.FACTIONS_NAMES_LOCALISATION["mk_fact_a"] = "A"
	return m, env
end

test("S-006: a Persian human at rank 4 with 18 regions is not promoted in MP, the same on two machines, and its name is never nil", function()
	local function run(local_faction)
		local m, env = persia({ local_faction = local_faction, a_regions = 18 })
		turn_start(m, "mk_fact_a")
		return m, env
	end
	local m1, env1 = run("mk_fact_a")
	local m2 = run("mk_fact_b")
	eq(env1.FACTIONS_DFN_LEVEL["mk_fact_a"], 4)
	eq(renames(m1), {})
	eq(env1.Get_DFN_Localisation("mk_fact_a"), "A")
	eq(decisions(env1), { BOTH_HUMANS[3], BOTH_HUMANS[4] })
	eq_log(m1.log, m2.log)
	eq_log(m1.draws, m2.draws)
end)

test("S-006: a rank-up to a rank with no name does nothing", function()
	local m, env = persia({})
	env.DFN_Set_Faction_Rank("mk_fact_a", 5)
	env.DFN_Set_Faction_Rank("mk_fact_a")
	eq(env.FACTIONS_DFN_LEVEL["mk_fact_a"], 4)
	eq(renames(m), {})
end)

test("S-006: a faction saved at a rank with no name keeps its base name", function()
	local _, env = persia({})
	env.FACTIONS_DFN_LEVEL["mk_fact_a"] = 5
	eq(env.Get_DFN_Localisation("mk_fact_a"), "A")
end)

test("SP: a Persian human at rank 4 with 18 regions is not promoted, its 'Found an empire' goes, and the tooltip names it", function()
	local m, env = persia({ multiplayer = false, local_faction = "mk_fact_a", a_regions = 18, b_human = false })
	env.Add_Decision("found_an_empire", "mk_fact_a", false, false)
	ok(env.REGISTRY_DECISIONS["found_an_empire"].tooltip():find("Become the [[rgba:255:215:0:215]]A[[\rgba]]", 1, true), "tooltip names the base name")
	turn_start(m, "mk_fact_a")
	eq(env.FACTIONS_DFN_LEVEL["mk_fact_a"], 4)
	eq(renames(m), {})
	eq(decisions(env), {})
end)
