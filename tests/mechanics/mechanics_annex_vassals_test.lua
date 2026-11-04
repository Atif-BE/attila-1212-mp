-- ANNEX-1..4 (blocker 1, phase 3): in MP a human master is asked through a synced dilemma (MP_Choice, with the
-- MPC-1 snooze choices) when a vassal can be annexed, instead of clicking the diplomacy-panel button. AI masters
-- and SP are unchanged.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local SCRIPTS = { "common/mk1212_common.lua", "common/mk1212_mp_choice.lua", "common/mk1212_vassal_tracking.lua",
	"mechanics/mechanics_lists.lua", "mechanics/mechanics_annex_vassals.lua" }
local CROATIA = "mpfix_annex_croatia"
local SERBIA = "mpfix_annex_serbia"

local function machine(opts)
	opts = opts or {}
	local m = Mock.new({ multiplayer = opts.multiplayer ~= false, local_faction = opts.local_faction or "mk_fact_hungary", new_game = false,
		missing_factions = opts.missing_factions,
		factions = {
			{ name = "mk_fact_hungary", human = true, regions = { "r_h1" } },
			{ name = "mk_fact_france", human = true, regions = { "r_f1" } },
			{ name = "mk_fact_croatia", regions = { "r_c1", "r_c2" } },
			{ name = "mk_fact_serbia", regions = { "r_s1" } },
			{ name = "mk_fact_venice", regions = { "r_v1" } },
			{ name = "mk_fact_bosnia", regions = { "r_b1" } },
		} })
	local scripts = {}
	for _, s in ipairs(SCRIPTS) do
		if not (opts.original and s == "common/mk1212_mp_choice.lua") then table.insert(scripts, s) end
	end
	local env = Scenario.load(m, scripts, { original = opts.original })
	env.FACTIONS_DFN_LEVEL = {}
	env.highlight_component = function() end -- UI
	env.UI_LOCALISATION = setmetatable({}, { __index = function(_, k) return k end })
	env.Get_DFN_Localisation = function(f) return f end
	env.POPULATION_REGIONS_POPULATIONS = {} -- always set at require time in game (mechanics_population.lua:48)
	env.Apply_Region_Economy_Factionwide = function(faction) table.insert(m.log, { "Apply_Region_Economy_Factionwide", faction:name() }) end
	env.FACTIONS_TO_FACTIONS_VASSALIZED = opts.vassals or { mk_fact_hungary = { "mk_fact_croatia", "mk_fact_serbia" }, mk_fact_venice = { "mk_fact_bosnia" } }
	if not opts.old_save then
		env.FACTIONS_VASSALIZED_DELAYS = opts.delays or { mk_fact_croatia = 1, mk_fact_serbia = 1, mk_fact_bosnia = 1, mk_fact_france = 1 }
		env.FACTIONS_VASSALIZED_ANNEXING = { mk_fact_croatia = false, mk_fact_serbia = false, mk_fact_bosnia = false, mk_fact_france = false }
		env.ANNEX_MP_TIMERS_SET = true
	end
	env.Add_MK1212_Common_Listeners()
	if not opts.original then env.Add_MP_Choice_Listeners() end
	env.Add_Annex_Vassals_Listeners()
	return m, env
end

local function faction(m, key) return m.cm:model():world():faction_by_key(key) end

local function turn_start(m, key, turn)
	if turn then m.set_turn(turn) end
	local f = faction(m, key)
	m.fire("FactionTurnStart", { faction = function() return f end })
end

local function choose(m, key, dilemma, choice)
	local f = faction(m, key)
	m.fire("DilemmaChoiceMadeEvent", { faction = function() return f end, dilemma = function() return dilemma end, choice = function() return choice end })
end

local ANNEX_CALLS = { trigger_dilemma = true, apply_effect_bundle = true, grant_faction_handover = true,
	show_message_event = true, apply_effect_bundle_to_region = true, Apply_Region_Economy_Factionwide = true }

-- The calls Annex makes (common's turn-start housekeeping is not under test); bundle removals are counted, not listed.
local function annex_log(m)
	local out = {}
	for _, e in ipairs(m.log) do
		if ANNEX_CALLS[e[1]] then table.insert(out, e) end
	end
	return out
end

local function dilemmas(m)
	local out = {}
	for _, e in ipairs(m.log) do
		if e[1] == "trigger_dilemma" then table.insert(out, { e[2], e[3] }) end
	end
	return out
end

test("MP: a human master is asked about its first ready vassal at its turn start, one vassal at a time", function()
	local m = machine()
	turn_start(m, "mk_fact_hungary")
	eq(dilemmas(m), { { "mk_fact_hungary", CROATIA } })
end)

test("MP: not asked while the 20-turn delay runs", function()
	local m = machine({ delays = { mk_fact_croatia = 5, mk_fact_serbia = 2, mk_fact_bosnia = 5 } })
	turn_start(m, "mk_fact_hungary")
	eq(dilemmas(m), {})
	turn_start(m, "mk_fact_hungary", 2) -- Serbia's delay runs out
	eq(dilemmas(m), { { "mk_fact_hungary", SERBIA } })
end)

test("MP: 'Begin the annexation' starts it identically on every machine, and hands the vassal over on the same turn", function()
	local function run(local_faction)
		local m = machine({ local_faction = local_faction, vassals = { mk_fact_hungary = { "mk_fact_croatia" } } })
		turn_start(m, "mk_fact_hungary", 1)
		choose(m, "mk_fact_hungary", CROATIA, 0)
		for turn = 2, 7 do turn_start(m, "mk_fact_hungary", turn) end
		return m
	end
	local m1, m2 = run("mk_fact_hungary"), run("mk_fact_france")
	eq_log(m1.log, m2.log)
	eq_log(m1.draws, m2.draws)
	eq(annex_log(m1), {
		{ "trigger_dilemma", "mk_fact_hungary", CROATIA },
		{ "apply_effect_bundle", "mk_bundle_annex_vassal_regions_2", "mk_fact_hungary", 0 },
		{ "grant_faction_handover", "mk_fact_hungary", "mk_fact_croatia", 6, 6 }, -- 2 regions x 3 turns
		{ "apply_effect_bundle_to_region", "mk_bundle_population_bundle_region", "r_h1", 0 },
		{ "Apply_Region_Economy_Factionwide", "mk_fact_hungary" },
		{ "show_message_event", "mk_fact_hungary", "message_event_text_text_mk_event_annexed_vassal_title", "factions_screen_name_mk_fact_croatia",
			"message_event_text_text_mk_event_annexed_vassal_secondary", true, 704 },
	})
end)

test("ANNEX-2 MP: annexing runs Population's bundles, as in SP (Population runs in MP since its slice B)", function()
	local m = machine({ vassals = { mk_fact_hungary = { "mk_fact_croatia" } } })
	turn_start(m, "mk_fact_hungary", 1)
	choose(m, "mk_fact_hungary", CROATIA, 0)
	for turn = 2, 7 do turn_start(m, "mk_fact_hungary", turn) end
	local population = {}
	for _, e in ipairs(m.log) do
		if e[1] == "Apply_Region_Economy_Factionwide" or e[1] == "apply_effect_bundle_to_region" then table.insert(population, e) end
	end
	eq(population[#population], { "Apply_Region_Economy_Factionwide", "mk_fact_hungary" })
	ok(#population > 1)
	eq(annex_log(m)[3][1], "grant_faction_handover")
end)

test("MP: 'Not yet' asks again next turn", function()
	local m = machine()
	turn_start(m, "mk_fact_hungary", 1)
	choose(m, "mk_fact_hungary", CROATIA, 1)
	turn_start(m, "mk_fact_hungary", 2)
	eq(dilemmas(m), { { "mk_fact_hungary", CROATIA }, { "mk_fact_hungary", CROATIA } })
end)

test("MP: 'Not for 15 turns' waits 15 turns before asking about that vassal again", function()
	local m = machine({ vassals = { mk_fact_hungary = { "mk_fact_croatia" } } })
	turn_start(m, "mk_fact_hungary", 1)
	choose(m, "mk_fact_hungary", CROATIA, 2)
	for turn = 2, 15 do turn_start(m, "mk_fact_hungary", turn) end
	eq(#dilemmas(m), 1)
	turn_start(m, "mk_fact_hungary", 16)
	eq(dilemmas(m), { { "mk_fact_hungary", CROATIA }, { "mk_fact_hungary", CROATIA } })
end)

test("MP: 'Never' is per vassal: the next ready vassal is asked, and that one never again", function()
	local m = machine()
	turn_start(m, "mk_fact_hungary", 1)
	choose(m, "mk_fact_hungary", CROATIA, 3)
	turn_start(m, "mk_fact_hungary", 2)
	choose(m, "mk_fact_hungary", SERBIA, 3)
	turn_start(m, "mk_fact_hungary", 50)
	eq(dilemmas(m), { { "mk_fact_hungary", CROATIA }, { "mk_fact_hungary", SERBIA } })
end)

test("MP: a snooze is per master: another human master of the same vassal is still asked", function()
	local m = machine({ vassals = { mk_fact_hungary = { "mk_fact_croatia" } } })
	turn_start(m, "mk_fact_hungary", 1)
	choose(m, "mk_fact_hungary", CROATIA, 3)
	m.fire("FactionTurnStart", { faction = function() return faction(m, "mk_fact_hungary") end }) -- same turn: nothing new
	eq(dilemmas(m), { { "mk_fact_hungary", CROATIA } })
	local env_vassals = { mk_fact_france = { "mk_fact_croatia" } } -- France later holds Croatia as a vassal
	local m2, env2 = machine({ vassals = env_vassals })
	env2.MP_CHOICE_SNOOZED = { { faction = "mk_fact_hungary", dilemma = CROATIA, turn = -1 } }
	turn_start(m2, "mk_fact_france", 2)
	eq(dilemmas(m2), { { "mk_fact_france", CROATIA } })
end)

test("MP: a human vassal is never offered (annexing a player would remove them)", function()
	local m = machine({ vassals = { mk_fact_hungary = { "mk_fact_france" } } })
	turn_start(m, "mk_fact_hungary")
	eq(dilemmas(m), {})
end)

test("MP: not asked while already annexing another vassal (one at a time, as in SP)", function()
	local m = machine()
	turn_start(m, "mk_fact_hungary", 1)
	choose(m, "mk_fact_hungary", CROATIA, 0)
	turn_start(m, "mk_fact_hungary", 2)
	eq(dilemmas(m), { { "mk_fact_hungary", CROATIA } })
end)

test("MP: the answer re-checks that the vassal can still be annexed", function()
	local m, env = machine()
	turn_start(m, "mk_fact_hungary", 1)
	env.FACTIONS_TO_FACTIONS_VASSALIZED["mk_fact_hungary"] = { "mk_fact_serbia" } -- Croatia was freed meanwhile
	choose(m, "mk_fact_hungary", CROATIA, 0)
	eq(env.FACTIONS_VASSALIZED_ANNEXING["mk_fact_croatia"], false)
	eq(#annex_log(m), 1)
end)

test("MP: an AI master still annexes on its own, with no dilemma", function()
	local m, env = machine()
	turn_start(m, "mk_fact_venice")
	eq(annex_log(m), { { "apply_effect_bundle", "mk_bundle_annex_vassal_regions_1", "mk_fact_venice", 0 } })
	eq(env.FACTIONS_VASSALIZED_ANNEXING["mk_fact_bosnia"], true)
end)

test("MP: the diplomacy-panel button changes nothing (view only); its tooltip says the player will be asked", function()
	local function run(uses_button)
		local m, env = machine({ delays = { mk_fact_croatia = 0, mk_fact_serbia = 1, mk_fact_bosnia = 1 } })
		local tooltip
		local component = setmetatable({}, { __index = function(self, method)
			return function(_, text) if method == "SetTooltipText" then tooltip = text end return self end
		end })
		env.UIComponent = function() return component end
		env.DIPLOMACY_SELECTED_FACTION = "mk_fact_croatia"
		if uses_button then
			m.fire("ComponentMouseOn", { string = "button_annex_vassal", component = "c" })
			m.fire("ComponentLClickUp", { string = "button_annex_vassal", component = "c" })
		end
		turn_start(m, "mk_fact_hungary", 2)
		return m, env, tooltip
	end
	local m1, env1, tooltip = run(true)
	local m2 = run(false)
	eq_log(m1.log, m2.log)
	eq(env1.FACTIONS_VASSALIZED_ANNEXING["mk_fact_croatia"], false)
	ok(tooltip and tooltip:find("start of your turn", 1, true), tostring(tooltip))
end)

test("ANNEX-4 MP: an MP save from before Annex was on gives its vassals a fresh 20-turn delay, once", function()
	local m, env = machine({ old_save = true, vassals = { mk_fact_hungary = { "mk_fact_croatia" }, mk_fact_venice = { "mk_fact_bosnia" } } })
	eq(env.FACTIONS_VASSALIZED_DELAYS, { mk_fact_croatia = 20, mk_fact_bosnia = 20 })
	eq(env.FACTIONS_VASSALIZED_ANNEXING["mk_fact_croatia"], false)
	env.FACTIONS_VASSALIZED_DELAYS["mk_fact_croatia"] = 7
	m.save()
	local m2, env2 = machine({ old_save = true, vassals = { mk_fact_hungary = { "mk_fact_croatia" } } })
	m2.saved = m.saved
	m2.load()
	env2.Add_Annex_Vassals_Listeners() -- as the game does after loading
	eq(env2.FACTIONS_VASSALIZED_DELAYS["mk_fact_croatia"], 7)
end)

test("ANNEX-4 SP: unchanged, an old SP save's vassals get no new delay", function()
	local _, env = machine({ multiplayer = false, old_save = true, vassals = { mk_fact_hungary = { "mk_fact_croatia" } } })
	eq(env.FACTIONS_VASSALIZED_DELAYS, {})
end)

-- SP regression: the same SP scenario on 1212's original scripts and on ours gives the same annexation calls.
test("SP: unchanged against original/ (button start, turns, handover with Population, AI master)", function()
	local function run(original)
		local m, env = machine({ multiplayer = false, original = original,
			vassals = { mk_fact_hungary = { "mk_fact_croatia" }, mk_fact_venice = { "mk_fact_bosnia" } } }) -- one each: original/ errors after a handover with more (ANNEX-5)
		env.DIPLOMACY_SELECTED_FACTION = "mk_fact_croatia"
		turn_start(m, "mk_fact_hungary", 1)
		m.fire("ComponentLClickUp", { string = "button_annex_vassal", component = "c" })
		for turn = 2, 7 do
			turn_start(m, "mk_fact_venice", turn)
			turn_start(m, "mk_fact_hungary", turn)
		end
		return annex_log(m), env
	end
	local ours, env = run(false)
	local theirs = run(true)
	eq(ours, theirs)
	ok(#ours > 3, "the scenario did nothing")
	eq(env.FACTIONS_VASSALIZED_ANNEXING["mk_fact_croatia"], false) -- annexed and finished
end)

test("MP: the button's tooltip says a human vassal cannot be annexed (it is never offered)", function()
	local m, env = machine({ vassals = { mk_fact_hungary = { "mk_fact_france" } } })
	local tooltip
	local component = setmetatable({}, { __index = function(self, method)
		return function(_, text) if method == "SetTooltipText" then tooltip = text end return self end
	end })
	env.UIComponent = function() return component end
	env.DIPLOMACY_SELECTED_FACTION = "mk_fact_france"
	m.fire("ComponentMouseOn", { string = "button_annex_vassal", component = "c" })
	ok(tooltip and tooltip:find("cannot be annexed", 1, true), tostring(tooltip))
	eq(annex_log(m), {})
end)

-- ANNEX-5: a handover removes the vassal from the list being looped over; the vassals after it still run.

test("ANNEX-5: after a handover the master's next vassal is still processed, with no error", function()
	for _, multiplayer in ipairs({ false, true }) do
		local m, env = machine({ multiplayer = multiplayer, vassals = { mk_fact_venice = { "mk_fact_croatia", "mk_fact_bosnia" } },
			delays = { mk_fact_croatia = 0, mk_fact_bosnia = 0 } })
		env.FACTIONS_VASSALIZED_ANNEXING["mk_fact_croatia"] = true
		env.FACTIONS_VASSALIZED_ANNEXATION_TIME = { mk_fact_croatia = 1 }
		turn_start(m, "mk_fact_venice", 2)
		local handovers = {}
		for _, e in ipairs(m.log) do
			if e[1] == "grant_faction_handover" then table.insert(handovers, { e[2], e[3] }) end
		end
		eq(handovers, { { "mk_fact_venice", "mk_fact_croatia" } })
		eq(env.FACTIONS_TO_FACTIONS_VASSALIZED["mk_fact_venice"], { "mk_fact_bosnia" })
		eq(env.FACTIONS_VASSALIZED_ANNEXING["mk_fact_bosnia"], true) -- AI master: the next vassal starts annexing
	end
end)

test("ANNEX-5: an aborted annexation (vassal lost its home region) does not skip the next vassal either", function()
	local m, env = machine({ multiplayer = false, vassals = { mk_fact_hungary = { "mk_fact_croatia", "mk_fact_serbia" } },
		delays = { mk_fact_croatia = 0, mk_fact_serbia = 0 } })
	env.FACTIONS_VASSALIZED_ANNEXING["mk_fact_croatia"] = true
	env.FACTIONS_VASSALIZED_ANNEXATION_TIME = { mk_fact_croatia = 4 }
	m.cm:model():world():faction_by_key("mk_fact_croatia").has_home_region = function() return false end
	turn_start(m, "mk_fact_hungary", 2)
	eq(env.FACTIONS_TO_FACTIONS_VASSALIZED["mk_fact_hungary"], { "mk_fact_serbia" })
	eq(env.FACTIONS_VASSALIZED_ANNEXATION_TIME["mk_fact_serbia"], 3) -- 1 region x 3 turns: Serbia was reached
end)

-- ANNEX-6: a tracked vassal whose key is not in this session's world (faction_by_key gives a null interface)
-- must be skipped, not stop the master's turn start or the click path with an error.
local GHOST = "mk_fact_abbasids"

test("ANNEX-6 MP: a vassal missing from the world is skipped; the next ready vassal is still offered", function()
	local m, env = machine({ missing_factions = { GHOST }, vassals = { mk_fact_hungary = { GHOST, "mk_fact_croatia" } },
		delays = { [GHOST] = 0, mk_fact_croatia = 0, mk_fact_serbia = 1, mk_fact_bosnia = 1, mk_fact_france = 1 } })
	env.FACTIONS_VASSALIZED_ANNEXING[GHOST] = false
	turn_start(m, "mk_fact_hungary", 2)
	eq(dilemmas(m), { { "mk_fact_hungary", CROATIA } })
	eq(env.Annex_Vassal_MP_Ready("mk_fact_hungary", GHOST), false)
end)

test("ANNEX-6 SP: a vassal missing from the world no longer stops the next vassal's annexation at the master's turn start", function()
	local m, env = machine({ multiplayer = false, missing_factions = { GHOST }, vassals = { mk_fact_hungary = { GHOST, "mk_fact_croatia" } },
		delays = { [GHOST] = 0, mk_fact_croatia = 0 } })
	env.FACTIONS_VASSALIZED_ANNEXING[GHOST] = false
	env.FACTIONS_VASSALIZED_ANNEXING["mk_fact_croatia"] = true
	env.FACTIONS_VASSALIZED_ANNEXATION_TIME = { mk_fact_croatia = 1 }
	turn_start(m, "mk_fact_hungary", 2)
	local handovers = {}
	for _, e in ipairs(m.log) do
		if e[1] == "grant_faction_handover" then table.insert(handovers, { e[2], e[3] }) end
	end
	eq(handovers, { { "mk_fact_hungary", "mk_fact_croatia" } })
	eq(env.FACTIONS_TO_FACTIONS_VASSALIZED["mk_fact_hungary"], { GHOST })
end)

test("ANNEX-6: an AI master with a vassal missing from the world still starts annexing the next vassal", function()
	for _, multiplayer in ipairs({ false, true }) do
		local m, env = machine({ multiplayer = multiplayer, missing_factions = { GHOST }, vassals = { mk_fact_venice = { GHOST, "mk_fact_bosnia" } },
			delays = { [GHOST] = 0, mk_fact_bosnia = 0 } })
		env.FACTIONS_VASSALIZED_ANNEXING[GHOST] = false
		turn_start(m, "mk_fact_venice", 2)
		eq(env.FACTIONS_VASSALIZED_ANNEXING["mk_fact_bosnia"], true)
		eq(env.FACTIONS_VASSALIZED_ANNEXING[GHOST], false)
	end
end)

test("ANNEX-6 MP: the click path ignores a vassal missing from the world", function()
	local m, env = machine({ missing_factions = { GHOST }, vassals = { mk_fact_hungary = { GHOST } },
		delays = { [GHOST] = 0 } })
	env.FACTIONS_VASSALIZED_ANNEXING[GHOST] = false
	env.FACTION_TURN = "mk_fact_hungary"
	m.log = {}
	env.Annex_Vassal_MP_Apply("mk_fact_hungary", GHOST)
	eq(annex_log(m), {})
	eq(env.FACTIONS_VASSALIZED_ANNEXING[GHOST], false)
end)
