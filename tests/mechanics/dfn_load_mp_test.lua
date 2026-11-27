-- DFN-1: the first-tick initializer must not promote factions on a loaded MP game. A PC that loads on its
-- own (a rejoin or a resync) would rename factions and send messages the other PCs do not. The promotion
-- waits for the next human turn start, which runs on every PC. SP and new MP games unchanged.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local SCRIPTS = { "common/mk1212_localisation_lists.lua", "common/mk1212_common.lua", "mechanics/decisions/mechanics_decisions.lua", "mechanics/mechanics_lists.lua",
	"mechanics/mechanics_dynamic_faction_names.lua" }

local function regions(prefix, n)
	local out = {}
	for i = 1, n do table.insert(out, prefix .. i) end
	return out
end

-- mk_fact_ai crossed the kingdom threshold (4 regions) since the last human turn start.
local function machine(opts)
	local m = Mock.new({ multiplayer = opts.multiplayer, new_game = opts.new_game, local_faction = opts.local_faction or "mk_fact_a",
		factions = {
			{ name = "mk_fact_a", human = true, regions = regions("a", 1) },
			{ name = "mk_fact_b", human = opts.multiplayer, regions = regions("b", 1) },
			{ name = "mk_fact_ai", regions = regions("ai", 4) },
		} })
	local env = Scenario.load(m, SCRIPTS)
	env.highlight_component = function() end -- UI
	env.DYNAMIC_FACTION_NAMES_FACTIONS = { "mk_fact_a", "mk_fact_b", "mk_fact_ai" }
	env.FACTIONS_DFN_EMPIRES = {}
	env.FACTIONS_DFN_KINGDOMS = {}
	env.FACTIONS_DFN_KINGDOMS_EVENTS = {}
	env.FACTIONS_DFN_EMPIRES_EVENTS = {}
	env.FACTIONS_DFN_LEVEL = { mk_fact_a = 1, mk_fact_b = 1, mk_fact_ai = 1 }
	for _, key in ipairs(env.DYNAMIC_FACTION_NAMES_FACTIONS) do
		env.DFN_NAMES_LOCALISATION[key .. "_lvl2"] = key .. " kingdom" -- 1212 renames to a rank only if it has a name
	end
	env.FactionIsAlive = function() return true end -- common's check needs more of the model than this test sets up
	env.Add_MK1212_Common_Listeners()
	return m, env
end

local function turn_start(m, key)
	local f = m.cm:model():world():faction_by_key(key)
	table.insert(m.log, { "event", "FactionTurnStart", key })
	m.fire("FactionTurnStart", { faction = function() return f end })
end

local function renames(m)
	local out = {}
	for _, e in ipairs(m.log) do
		if e[1] == "set_faction_name_override" then table.insert(out, { e[2], e[3] }) end
	end
	return out
end

local AI_KINGDOM = { { "mk_fact_ai", "campaign_localised_strings_string_mk_fact_ai_lvl2" } }

test("DFN-1 MP: loading a save promotes no one at the first tick", function()
	local m, env = machine({ multiplayer = true, new_game = false })
	env.Add_Dynamic_Faction_Names_Listeners()
	eq(renames(m), {})
	eq(env.FACTIONS_DFN_LEVEL.mk_fact_ai, 1)
end)

test("DFN-1 MP: loading a save still lists each human's rank-ups in the panel", function()
	local m, env = machine({ multiplayer = true, new_game = false })
	env.Add_Dynamic_Faction_Names_Listeners()
	local listed = {}
	for _, d in ipairs(env.AVAILABLE_DECISIONS) do table.insert(listed, d[1] .. " " .. tostring(d[2])) end
	table.sort(listed)
	eq(listed, { "found_a_kingdom mk_fact_a", "found_a_kingdom mk_fact_b", "found_an_empire mk_fact_a", "found_an_empire mk_fact_b" })
end)

test("DFN-1 MP: a PC that reloaded alone and one that kept playing agree at the next human turn start", function()
	-- rejoined loads the save alone; kept already has its listeners and never runs the load path.
	local rejoined, rejoined_env = machine({ multiplayer = true, new_game = false, local_faction = "mk_fact_b" })
	local kept, kept_env = machine({ multiplayer = true, new_game = false })
	kept.cm:add_listener("FactionTurnStart_DFN_Checks", "FactionTurnStart", true, function(context) kept_env.FactionTurnStart_DFN_Checks(context) end, true)
	rejoined.log, rejoined.draws, kept.log, kept.draws = {}, {}, {}, {}
	rejoined_env.Add_Dynamic_Faction_Names_Listeners()
	turn_start(rejoined, "mk_fact_b")
	turn_start(kept, "mk_fact_b")
	eq_log(rejoined.log, kept.log)
	eq_log(rejoined.draws, kept.draws)
	eq(renames(rejoined), AI_KINGDOM)
	eq(rejoined_env.FACTIONS_DFN_LEVEL.mk_fact_ai, 2)
end)

test("DFN-1 MP: a new game still checks at the first tick", function()
	local m, env = machine({ multiplayer = true, new_game = true })
	env.Add_Dynamic_Faction_Names_Listeners()
	eq(renames(m), AI_KINGDOM)
end)

test("DFN-1 SP: loading a save still promotes at the first tick", function()
	local m, env = machine({ multiplayer = false, new_game = false })
	env.Add_Dynamic_Faction_Names_Listeners()
	eq(renames(m), AI_KINGDOM)
end)
