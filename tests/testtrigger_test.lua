-- Test-trigger pack (src-testtrigger): forces what is still unseen in game into an 8-turn test campaign.
-- A scenario leaves the pack once its result is recorded in notes/STATUS.md.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local DILEMMA = "mk_dilemma_story_england_war_with_france"
local LONDON = "att_reg_britannia_superior_londinium"
local POLISH = { "att_reg_gothiscandza_ascaucalis", "att_reg_gothiscandza_gothiscandza", "att_reg_hercynia_budorgis", "att_reg_transcarpathia_belz" }

local WORLD = {
	{ name = "mk_fact_france", human = true, religion = "att_rel_chr_catholic" },
	{ name = "mk_fact_hungary", human = true, religion = "att_rel_chr_catholic" },
	{ name = "mk_fact_england", religion = "att_rel_chr_catholic", regions = { LONDON, "r_york" }, governors = { [LONDON] = 55 } },
	{ name = "mk_fact_scotland", religion = "att_rel_chr_catholic", regions = { "r_sco" } },
	{ name = "mk_fact_portugal", religion = "att_rel_chr_catholic", regions = { "r_por" }, leader_cqi = 71 },
	{ name = "mk_fact_sweden", religion = "att_rel_chr_catholic", regions = { "r_swe" }, leader_cqi = 81 },
}

local function machine(turn, opts)
	opts = opts or {}
	local multiplayer = opts.multiplayer ~= false
	local m = Mock.new({ multiplayer = multiplayer, turn = turn, local_faction = opts.local_faction, factions = opts.world or WORLD,
		missing_factions = opts.missing_factions })
	local env = Scenario.load(m, { "mk1212_mp_testtrigger.lua" })
	if opts.active ~= false then env.MK1212_TESTTRIGGER_ACTIVE = true end -- a test campaign that had the pack from turn 1
	if opts.saved then m.saved = opts.saved m.load() end
	env.MK1212_MP_TRACER_NOTE = function(...) table.insert(m.log, { "MK1212_MP_TRACER_NOTE", ... }) end
	env.Transfer_Region_To_Faction = function(region, faction) table.insert(m.log, { "Transfer_Region_To_Faction", region, faction, env.FACTION_TURN }) end
	return m, env
end

local function turn_start(m, key)
	local f = m.cm:model():world():faction_by_key(key)
	m.fire("FactionTurnStart", { faction = function() return f end })
end

local function turn_end(m, key)
	local f = m.cm:model():world():faction_by_key(key)
	m.fire("FactionTurnEnd", { faction = function() return f end })
end

local function state_calls(m)
	local calls = {}
	for _, e in ipairs(m.log) do
		if e[1] ~= "MK1212_MP_TRACER_NOTE" then table.insert(calls, e) end
	end
	return calls
end

local function has_note(m, ...)
	local want = { ... }
	for _, e in ipairs(m.log) do
		if e[1] == "MK1212_MP_TRACER_NOTE" and e[2] == "scenario" then
			local match = true
			for i = 1, #want do
				if e[2 + i] ~= want[i] then match = false end
			end
			if match then return true end
		end
	end
	return false
end

-- Every turn of the test campaign, all three human moments included.
local function play(m, turn)
	m.set_turn(turn)
	for _, key in ipairs({ "mk_fact_france", "mk_fact_hungary", "mk_fact_portugal", "mk_fact_sweden" }) do
		turn_start(m, key)
		turn_end(m, key)
	end
end

-- Safety and scope
test("added to an existing campaign (no turn 1 with the pack), it does nothing", function()
	local m, env = machine(3, { active = false })
	env.NEXT_CRUSADE_START_TURN = 11
	play(m, 3)
	eq_log(m.log, {})
	eq(env.NEXT_CRUSADE_START_TURN, 11)
end)

test("a campaign started with the pack stays active across a save and load", function()
	local m, env = machine(1, { active = false })
	turn_start(m, "mk_fact_france")
	eq(env.MK1212_TESTTRIGGER_ACTIVE, true)
	m.save()
	local m2, env2 = machine(3, { active = false, saved = m.saved })
	eq(env2.MK1212_TESTTRIGGER_ACTIVE, true)
	turn_start(m2, "mk_fact_france")
	ok(has_note(m2, "com6_transfer", "begin"), "the saved campaign is not active")
end)

test("the pack leaves the answered scenarios out: nothing happens on turn 1, and the Mongol turns stay 1212's", function()
	local m, env = machine(1)
	env.MONGOL_PRECURSOR_INCIDENT_TURN = 10
	env.MONGOL_INVASION_TURN = 15
	play(m, 1)
	eq_log(state_calls(m), {})
	eq({ env.MONGOL_PRECURSOR_INCIDENT_TURN, env.MONGOL_INVASION_TURN }, { 10, 15 })
end)

test("the answered Q11 kills and the Pope's moved date are gone: turns 5, 7 and 9 force nothing", function()
	local m, env = machine(5)
	env.POPE_LIST = { { year = 1198 }, { year = 1216.5 } }
	for _, turn in ipairs({ 5, 7, 9 }) do play(m, turn) end
	eq_log(state_calls(m), {})
	eq(env.POPE_LIST[2].year, 1216.5)
end)

test("no scenario runs after turn 8, and each runs once", function()
	local m = machine(1, { world = {
		WORLD[1], WORLD[2], WORLD[3], WORLD[4], WORLD[5], WORLD[6],
		{ name = "mk_fact_lesserpoland" },
		{ name = "mk_fact_separatists_cumans" },
	} })
	for turn = 1, 8 do play(m, turn) end
	local before = #m.log
	for turn = 9, 12 do play(m, turn) end
	eq(#m.log, before)
end)

test("scenarios do not raise when the tracer is not installed", function()
	local m, env = machine(3)
	env.MK1212_MP_TRACER_NOTE = nil
	turn_start(m, "mk_fact_france")
end)

test("the scenarios give the same log and draws on both machines", function()
	local function run(local_faction)
		local m = machine(1, { local_faction = local_faction })
		for turn = 1, 8 do play(m, turn) end
		return m
	end
	local a, b = run("mk_fact_france"), run("mk_fact_hungary")
	eq_log(a.log, b.log)
	eq_log(a.draws, b.draws)
end)

-- Moved dates
test("turn 1: the Fifth Crusade's message and start move to turns 2 and 3", function()
	local m, env = machine(1)
	env.CURRENT_CRUSADE = 4
	env.NEXT_CRUSADE_MESSAGE_TURN = 7
	env.NEXT_CRUSADE_START_TURN = 11
	turn_start(m, "mk_fact_portugal")
	eq({ env.NEXT_CRUSADE_MESSAGE_TURN, env.NEXT_CRUSADE_START_TURN }, { 2, 3 })
end)

test("the crusade schedule is not touched once the first turn has passed", function()
	local m, env = machine(2)
	env.CURRENT_CRUSADE = 4
	env.NEXT_CRUSADE_MESSAGE_TURN = -1
	env.NEXT_CRUSADE_START_TURN = 40
	turn_start(m, "mk_fact_france")
	eq({ env.NEXT_CRUSADE_MESSAGE_TURN, env.NEXT_CRUSADE_START_TURN }, { -1, 40 })
end)

-- Turn 2, kpol2_regions (MPC-1: the four-choice decision dilemma)
local function poland_machine(human, regions)
	local m = machine(2, { world = {
		{ name = "mk_fact_france", human = true },
		{ name = "mk_fact_lesserpoland", human = human, regions = regions or { POLISH[4] } },
		{ name = "mk_fact_greaterpoland", regions = { POLISH[1], POLISH[2], POLISH[3] } },
	} })
	return m
end

test("turn 2: a human Lesser Poland is given the Polish regions it lacks, with FACTION_TURN set to the human", function()
	local m = poland_machine(true)
	turn_start(m, "mk_fact_france")
	eq_log(state_calls(m), {
		{ "Transfer_Region_To_Faction", POLISH[1], "mk_fact_lesserpoland", "mk_fact_france" },
		{ "Transfer_Region_To_Faction", POLISH[2], "mk_fact_lesserpoland", "mk_fact_france" },
		{ "Transfer_Region_To_Faction", POLISH[3], "mk_fact_lesserpoland", "mk_fact_france" },
	})
end)

test("turn 2: skipped when Lesser Poland is AI", function()
	local m = poland_machine(false)
	turn_start(m, "mk_fact_france")
	eq_log(state_calls(m), {})
	ok(has_note(m, "kpol2_regions", "skipped", "lesser_poland_not_human"), "no skip note")
end)

-- Turn 3, com6_transfer
test("turn 3 (COM-6): London goes to the first AI candidate through Transfer_Region_To_Faction, once", function()
	local m = machine(3)
	turn_start(m, "mk_fact_france")
	turn_start(m, "mk_fact_hungary")
	eq_log(state_calls(m), { { "Transfer_Region_To_Faction", LONDON, "mk_fact_scotland", nil } })
	ok(has_note(m, "com6_transfer", "begin"), "no begin note")
	ok(has_note(m, "com6_transfer", "done"), "no done note")
end)

test("turn 3 (COM-6): a region that is its owner's only region is not used, and London needs a governor", function()
	local m = machine(3, { world = {
		{ name = "mk_fact_france", human = true },
		{ name = "mk_fact_epirus", regions = { "r_dyrrhachium" }, governors = { r_dyrrhachium = 230 } },
		{ name = "mk_fact_england", regions = { LONDON, "r_york" }, governors = { r_york = 56 } },
		{ name = "mk_fact_scotland", regions = { "r_sco" } },
	} })
	turn_start(m, "mk_fact_france")
	eq_log(state_calls(m), { { "Transfer_Region_To_Faction", "r_york", "mk_fact_scotland", nil } })
end)

-- Turns 3-4, ANNEX-1
local ANNEX_WORLD = {
	{ name = "mk_fact_france", human = true },
	{ name = "mk_fact_hungary", human = true },
	{ name = "mk_fact_serbia", regions = { "r_ser" } },
	{ name = "mk_fact_bulgaria", regions = { "r_bul" } },
}

-- The real tracking: it checks a master's vassals at the master's turn start and end, and listens after this pack.
local function annex_tracking_machine(saved)
	local world = {
		{ name = "mk_fact_france", human = true, regions = { "r_fra" }, wars = { "mk_fact_serbia" } },
		{ name = "mk_fact_hungary", human = true, regions = { "r_hun" }, wars = { "mk_fact_bulgaria" } },
		{ name = "mk_fact_serbia", regions = { "r_ser" }, wars = { "mk_fact_france" } },
		{ name = "mk_fact_bulgaria", regions = { "r_bul" }, wars = { "mk_fact_hungary" } },
		{ name = "mk_fact_sweden", regions = { "r_swe" } },
	}
	local m = Mock.new({ multiplayer = true, new_game = true, turn = 3, factions = world })
	local env = Scenario.load(m, { "mk1212_mp_testtrigger.lua", "common/mk1212_common.lua", "common/mk1212_vassal_tracking.lua" })
	env.MK1212_TESTTRIGGER_ACTIVE = true
	env.FACTIONS_TO_FACTIONS_VASSALIZED_START = {}
	env.FACTIONS_VASSALIZED_DELAYS = {}
	env.Get_Vassal_Currently_Annexing = function() return nil end
	env.Transfer_Region_To_Faction = function() end
	env.Add_MK1212_Vassal_Tracking_Listeners()
	if saved then m.saved = saved m.load() end
	return m, env
end

local function vassal_calls(m)
	local out = {}
	for _, e in ipairs(m.log) do
		if e[1] == "force_make_vassal" then table.insert(out, e) end
	end
	return out
end

test("turn 3 (ANNEX-1): each human gets one AI vassal at the first human turn start, once", function()
	local m = annex_tracking_machine()
	turn_start(m, "mk_fact_sweden")
	eq(vassal_calls(m), {})
	turn_start(m, "mk_fact_france")
	turn_start(m, "mk_fact_hungary")
	eq(vassal_calls(m), {
		{ "force_make_vassal", "mk_fact_france", "mk_fact_serbia" },
		{ "force_make_vassal", "mk_fact_hungary", "mk_fact_bulgaria" },
	})
end)

test("turn 3 (ANNEX-1): the vassals are recorded at the next AI turn, so 1212's check of the master's own turn cannot drop them", function()
	local m, env = annex_tracking_machine()
	turn_start(m, "mk_fact_france")
	turn_end(m, "mk_fact_france") -- the force has not landed: still at war
	eq(env.FACTIONS_TO_FACTIONS_VASSALIZED.mk_fact_france, {})
	m.set_war("mk_fact_france", "mk_fact_serbia", false)
	m.set_war("mk_fact_serbia", "mk_fact_france", false)
	m.set_war("mk_fact_hungary", "mk_fact_bulgaria", false)
	m.set_war("mk_fact_bulgaria", "mk_fact_hungary", false)
	turn_start(m, "mk_fact_sweden")
	turn_start(m, "mk_fact_hungary")
	m.set_turn(4)
	turn_start(m, "mk_fact_france")
	eq(env.FACTIONS_TO_FACTIONS_VASSALIZED.mk_fact_france, { "mk_fact_serbia" })
	eq(env.FACTIONS_TO_FACTIONS_VASSALIZED.mk_fact_hungary, { "mk_fact_bulgaria" })
end)

test("turn 3 (ANNEX-1): a vassal forced before a save is still recorded after the load", function()
	local m = annex_tracking_machine()
	turn_start(m, "mk_fact_france")
	m.save()
	local m2, env2 = annex_tracking_machine(m.saved)
	turn_start(m2, "mk_fact_sweden")
	eq(env2.FACTIONS_TO_FACTIONS_VASSALIZED.mk_fact_france, { "mk_fact_serbia" })
	eq(vassal_calls(m2), {})
end)

test("turn 4 (ANNEX-1): the record runs at an AI turn start before the first human, if turn 3 had no AI turn after the humans'", function()
	local m, env = annex_tracking_machine()
	turn_start(m, "mk_fact_france")
	m.set_war("mk_fact_france", "mk_fact_serbia", false)
	m.set_war("mk_fact_serbia", "mk_fact_france", false)
	m.set_turn(4)
	turn_start(m, "mk_fact_sweden")
	eq(env.FACTIONS_TO_FACTIONS_VASSALIZED.mk_fact_france, { "mk_fact_serbia" })
end)

test("turn 4 (ANNEX-1): a tracked vassal of a human is made ready to annex; an untracked one is noted", function()
	local m, env = machine(4, { world = ANNEX_WORLD })
	env.FACTIONS_TO_FACTIONS_VASSALIZED = { mk_fact_france = { "mk_fact_serbia" } }
	env.FACTIONS_VASSALIZED_DELAYS = { mk_fact_serbia = 20 }
	turn_start(m, "mk_fact_france")
	eq(env.FACTIONS_VASSALIZED_DELAYS, { mk_fact_serbia = 0 })
	ok(has_note(m, "annex1_ready", "master=mk_fact_france", "vassal=mk_fact_serbia"), "no ready note")
	ok(has_note(m, "annex1_ready", "skipped", "no_tracked_vassal=mk_fact_hungary"), "no note for the untracked vassal")
	eq_log(state_calls(m), {})
end)

-- Turn 6, stop1_separatist_region (STOP-1)
local STOP1_WORLD = {
	{ name = "mk_fact_france", human = true, regions = { "r_paris" }, governors = { r_paris = 54 } },
	{ name = "mk_fact_hungary", human = true },
	{ name = "mk_fact_serbia", regions = { "r_serbia" }, governors = { r_serbia = 53 } }, -- may be a human's annex1_vassal
	{ name = "mk_fact_england", regions = { LONDON, "r_york" }, governors = { [LONDON] = 55 } },
	{ name = "mk_fact_wales", regions = { "r_wales" }, governors = { r_wales = 56 } },
	{ name = "mk_fact_gwent", regions = { "r_gwent" } },
	{ name = "mk_fact_separatists_cumans" },
}

test("turn 6 in MP: an AI faction's last governed region, not a human's vassal, goes to the separatist Cumans at the first human turn start, once", function()
	local m, env = machine(6, { world = STOP1_WORLD })
	env.FACTIONS_TO_FACTIONS_VASSALIZED = { mk_fact_france = { "mk_fact_serbia" } }
	turn_start(m, "mk_fact_england")
	eq_log(state_calls(m), {})
	turn_start(m, "mk_fact_france")
	turn_start(m, "mk_fact_hungary")
	eq_log(state_calls(m), { { "transfer_region_to_faction", "r_wales", "mk_fact_separatists_cumans" } })
	ok(has_note(m, "stop1_separatist_region", "region=r_wales", "from=mk_fact_wales", "kept_faction_region=false"), "no note")
end)

-- Session 2026-10-31: 1212's vassal lists name a key that is not in the world, and is_human on its null interface
-- errored, so the turn 6 scenario never ran.
test("turn 6 in MP: a vassal-list key that is not in the world does not stop the scenario", function()
	local m, env = machine(6, { world = STOP1_WORLD, missing_factions = { "mk_fact_gone" } })
	env.FACTIONS_TO_FACTIONS_VASSALIZED = { mk_fact_gone = { "mk_fact_wales" }, mk_fact_france = { "mk_fact_serbia" } }
	turn_start(m, "mk_fact_france")
	ok(not has_note(m, "stop1_separatist_region", "error"), "the scenario errored")
	eq_log(state_calls(m), { { "transfer_region_to_faction", "r_wales", "mk_fact_separatists_cumans" } })
end)

test("turn 4 (ANNEX-1): a tracked vassal that is not in the world is passed over", function()
	local m, env = machine(4, { world = ANNEX_WORLD, missing_factions = { "mk_fact_gone" } })
	env.FACTIONS_TO_FACTIONS_VASSALIZED = { mk_fact_france = { "mk_fact_gone", "mk_fact_serbia" } }
	env.FACTIONS_VASSALIZED_DELAYS = { mk_fact_serbia = 20 }
	turn_start(m, "mk_fact_france")
	ok(not has_note(m, "annex1_ready", "error"), "the scenario errored")
	eq(env.FACTIONS_VASSALIZED_DELAYS, { mk_fact_serbia = 0 })
end)

test("turn 6 in MP: with no such last region it uses one whose owner keeps another, and says so", function()
	local m = machine(6, { world = { STOP1_WORLD[1], STOP1_WORLD[2], STOP1_WORLD[4], STOP1_WORLD[6], STOP1_WORLD[7] } })
	turn_start(m, "mk_fact_france")
	eq_log(state_calls(m), { { "transfer_region_to_faction", LONDON, "mk_fact_separatists_cumans" } })
	ok(has_note(m, "stop1_separatist_region", "region=" .. LONDON, "from=mk_fact_england", "kept_faction_region=true"), "no note")
end)

test("turn 6 in SP: nothing is transferred", function()
	local m = machine(6, { multiplayer = false, world = STOP1_WORLD })
	turn_start(m, "mk_fact_france")
	eq_log(state_calls(m), {})
end)

-- Turn 8, u1_click_dilemma (MP only, Blocker 1): clicking the objectives button issues a dilemma to the clicking
-- player's faction, on the clicking PC only. The logs show whether the dilemma and its choice reach the other PC.
local function click(m, component)
	m.fire("ComponentLClickUp", { string = component })
end

test("turn 8 in MP: the first objectives-button click issues the dilemma to the clicker's faction", function()
	local m = machine(8, { local_faction = "mk_fact_hungary" })
	click(m, "button_end_turn")
	click(m, "button_missions")
	click(m, "button_missions")
	eq_log(state_calls(m), { { "trigger_dilemma", "mk_fact_hungary", DILEMMA } })
	ok(has_note(m, "u1_click_dilemma", "clicked_by=mk_fact_hungary"), "no click note")
end)

test("the click does nothing on other turns, in SP, or in a campaign without the pack from turn 1", function()
	for _, turn in ipairs({ 7, 9 }) do
		local m = machine(turn, { local_faction = "mk_fact_hungary" })
		click(m, "button_missions")
		eq_log(state_calls(m), {})
	end
	local sp = machine(8, { multiplayer = false, local_faction = "mk_fact_france" })
	click(sp, "button_missions")
	eq_log(state_calls(sp), {})
	local other = machine(8, { active = false, local_faction = "mk_fact_hungary" })
	click(other, "button_missions")
	eq_log(state_calls(other), {})
end)

test("turn 8 issues no dilemma without a click", function()
	local m = machine(8)
	play(m, 8)
	eq_log(state_calls(m), {})
end)

-- Turns 1-7, sim_click_recruit (Blocker 1): with the recruitment list open, an objectives-button click simulates a
-- click on the first unit card. The clicks alternate SimulateClick and SimulateLClick. The result is whether the engine sends
-- it as a native command: the listeners below note the native events on every PC.
local function sim_ui(m, env, cards, opts)
	opts = opts or {}
	local clicks = {}
	local function card(id)
		return { id = id, Id = function(self) return self.id end,
			CurrentState = function(self) return (opts.inactive or {})[self.id] and "inactive" or "active" end,
			SimulateClick = function(self) table.insert(clicks, { "SimulateClick", self.id }) end,
			SimulateLClick = function(self) table.insert(clicks, { "SimulateLClick", self.id }) end }
	end
	local items = {}
	for i, id in ipairs(cards) do items[i - 1] = card(id) end
	local box = { ChildCount = function() return #cards end, Find = function(_, i) return items[i] end }
	local list = { Visible = function() return opts.visible ~= false end, Find = function() return box end }
	local root = { Find = function(_, name) if opts.closed or name ~= "recuitment_list" then return nil end return list end }
	env.UIComponent = function(address) return address end
	m.cm.ui_root = function() return root end
	return clicks
end

test("turns 1-7: an objectives click simulates clicking the first recruitable card, alternating the two click calls", function()
	local m, env = machine(1, { local_faction = "mk_fact_hungary" })
	local clicks = sim_ui(m, env, { "header", "unit_a_recruitable", "unit_b_recruitable" })
	click(m, "button_end_turn")
	click(m, "button_missions")
	click(m, "button_missions")
	eq(clicks, { { "SimulateClick", "unit_a_recruitable" }, { "SimulateLClick", "unit_a_recruitable" } })
	eq_log(state_calls(m), {})
	ok(has_note(m, "sim_click_recruit", "clicked_by=mk_fact_hungary", "call=SimulateClick", "card=unit_a_recruitable", "state=active"), "no click note")
end)

test("sim_click_recruit skips an inactive card, which would queue nothing", function()
	local m, env = machine(1, { local_faction = "mk_fact_hungary" })
	local clicks = sim_ui(m, env, { "unit_a_recruitable", "unit_b_recruitable" }, { inactive = { unit_a_recruitable = true } })
	click(m, "button_missions")
	eq(clicks, { { "SimulateClick", "unit_b_recruitable" } })
end)

test("sim_click_recruit also runs in SP, as a dry run", function()
	local m, env = machine(2, { multiplayer = false, local_faction = "mk_fact_france" })
	local clicks = sim_ui(m, env, { "unit_a_recruitable" })
	click(m, "button_missions")
	eq(#clicks, 1)
end)

test("with the recruitment list closed, or no card, the click only notes why, and the next click still uses SimulateClick", function()
	for _, case in ipairs({ { {}, { closed = true } }, { { "unit_a_recruitable" }, { visible = false } }, { { "header" }, {} } }) do
		local m, env = machine(1, { local_faction = "mk_fact_hungary" })
		local clicks = sim_ui(m, env, case[1], case[2])
		click(m, "button_missions")
		eq(clicks, {})
		ok(has_note(m, "sim_click_recruit", "skipped"), "no skip note")
		sim_ui(m, env, { "unit_a_recruitable" })
		local after = sim_ui(m, env, { "unit_a_recruitable" })
		click(m, "button_missions")
		eq(after, { { "SimulateClick", "unit_a_recruitable" } })
	end
end)

test("sim_click_recruit does not run at another player's turn, on turn 8, or without the pack from turn 1", function()
	local m, env = machine(1, { local_faction = "mk_fact_hungary" })
	local clicks = sim_ui(m, env, { "unit_a_recruitable" })
	turn_start(m, "mk_fact_france")
	click(m, "button_missions")
	eq(clicks, {})
	ok(has_note(m, "sim_click_recruit", "skipped", "not_your_turn=mk_fact_france"), "no skip note")

	local m8, env8 = machine(8, { local_faction = "mk_fact_hungary" })
	local clicks8 = sim_ui(m8, env8, { "unit_a_recruitable" })
	click(m8, "button_missions")
	eq(clicks8, {})

	local m0, env0 = machine(1, { active = false, local_faction = "mk_fact_hungary" })
	local clicks0 = sim_ui(m0, env0, { "unit_a_recruitable" })
	click(m0, "button_missions")
	eq(clicks0, {})
end)

test("native player-action events are noted with their data and accessor names, the same on every machine", function()
	local function run(local_faction)
		local m = machine(1, { local_faction = local_faction })
		local france = m.cm:model():world():faction_by_key("mk_fact_france")
		local context = setmetatable({ string = "unit_a", faction = function() return france end },
			{ __index = { unit_key = function() return "unit_a" end } })
		m.fire("RecruitmentItemIssuedByPlayer", context)
		m.fire("BuildingConstructionIssuedByPlayer", { faction = function() return france end })
		m.fire("ResearchStarted", {})
		m.fire("GovernorshipTaxRateChanged", {})
		return m
	end
	local a, b = run("mk_fact_france"), run("mk_fact_hungary")
	eq_log(a.log, b.log)
	eq_log(state_calls(a), {})
	ok(has_note(a, "sim_click_event", "event=RecruitmentItemIssuedByPlayer", "faction=mk_fact_france;string=unit_a", "methods=faction+string+unit_key"), "no event note")
	ok(has_note(a, "sim_click_event", "event=GovernorshipTaxRateChanged"), "tax event not listened to")
end)

test("a native player-action event's type is noted", function()
	local m = machine(1)
	m.fire("RecruitmentItemIssuedByPlayer", { string = "", type = function() return "some_type" end })
	ok(has_note(m, "sim_click_event", "event=RecruitmentItemIssuedByPlayer", "type=some_type;string="), "no type in the note")
end)

test("a building event's settlement is noted", function()
	local m = machine(1)
	local region = { name = function() return "r_sco" end }
	local residence = { region = function() return region end }
	m.fire("BuildingConstructionIssuedByPlayer", { string = "", garrison_residence = function() return residence end })
	ok(has_note(m, "sim_click_event", "event=BuildingConstructionIssuedByPlayer", "residence_region=r_sco;string="), "no settlement in the note")
end)

test("a click on a building card notes its path in the UI, for the scripted build; other clicks do not", function()
	local m, env = machine(1, { local_faction = "mk_fact_hungary" })
	local root = { Id = function() return "root" end }
	local parent = { Id = function() return "building_browser" end, Parent = function() return root end }
	local card = { Id = function() return "mk_bld_castle_2" end, Parent = function() return parent end, CurrentState = function() return "active" end }
	env.UIComponent = function(address) return address end
	m.fire("ComponentLClickUp", { string = "mk_bld_castle_2", component = card })
	m.fire("ComponentLClickUp", { string = "button_end_turn", component = card })
	eq_log(state_calls(m), {})
	ok(has_note(m, "building_click", "path=root > building_browser > mk_bld_castle_2", "state=active"), "no path note")
	local notes = 0
	for _, e in ipairs(m.log) do if e[3] == "building_click" then notes = notes + 1 end end
	eq(notes, 1)
end)

test("a click on a building card notes nothing in a campaign without the pack from turn 1", function()
	local m = machine(3, { active = false })
	m.fire("ComponentLClickUp", { string = "mk_bld_castle_2" })
	eq_log(m.log, {})
end)

-- sim_click_build (Blocker 1): the objectives click arms it, because it closes the settlement panel. The next settlement
-- panel clicks the first usable card in the hidden popup_upgrades, then the same card in its slot to cancel it. Runs take
-- turns through the ways to click (SIM_BUILD_VARIANTS). All of it is on the clicking PC; the logs show whether the build
-- event and the refund reach the other.
local function build_ui(m, env, opts)
	opts = opts or {}
	local calls = {}
	local function uic(id, children, extra)
		local c = { id = id, children = children or {}, state = "normal", shown = true }
		for k, v in pairs(extra or {}) do c[k] = v end
		function c:Id() return self.id end
		function c:Visible() return self.shown end
		function c:SetVisible(shown) table.insert(calls, { "SetVisible", self.id, shown }) self.shown = shown end
		function c:CurrentState() return self.state end
		function c:ChildCount() return #self.children end
		function c:Find(i)
			if type(i) == "number" then return self.children[i + 1] end
			for _, child in ipairs(self.children) do
				if child.id == i then return child end
				local found = child:Find(i)
				if found then return found end
			end
			return false
		end
		function c:SimulateClick() table.insert(calls, { "SimulateClick", self.id }) if self.on_click then self.on_click() end end
		function c:SimulateLClick() table.insert(calls, { "SimulateLClick", self.id }) if self.on_click then self.on_click() end end
		function c:SimulateMouseOn() table.insert(calls, { "SimulateMouseOn", self.id }) end
		return c
	end
	local slot_1 = uic("building_slot_1", { uic("mk_bld_city_1") })
	local slot_2 = uic("building_slot_2", { uic("mk_bld_port_1") })
	local queued = uic("mk_bld_market_1")
	local card = uic("mk_bld_market_1", {}, { state = opts.card_state or "normal" })
	if opts.queue ~= false then card.on_click = function() slot_2.children = { queued } end end
	local popup = uic("popup_upgrades", { uic("button_raze", {}, { state = "active" }), uic("mk_bld_greyed_2", {}, { state = "greyed" }), card }, { shown = false })
	local hidden = uic("building_slot_3", {}, { shown = false })
	if opts.slots_hidden then slot_1.shown = false slot_2.shown = false end
	local panel = uic("settlement_panel", { uic("main_settlement_panel", { uic("settlement_capital", { slot_1, hidden, slot_2 }, { shown = not opts.parent_hidden }) }) }, { shown = not opts.parent_hidden })
	local root = { Find = function(_, name)
		if opts.closed and name ~= "popup_upgrades" then return nil end
		if name == "settlement_panel" then return panel end
		if name == "main_settlement_panel" then return panel:Find(name) end
		if name == "popup_upgrades" and not opts.no_popup then return popup end
	end }
	env.UIComponent = function(address) return address end
	m.cm.ui_root = function() return root end
	return calls
end

local function timer(m, name)
	m.fire("TimeTrigger", { string = name })
end

-- The objectives click closes the settlement panel, so it only arms the probe: the next settlement panel runs it.
local function open_settlement(m)
	m.fire("PanelOpenedCampaign", { string = "settlement_panel" })
	timer(m, "MK1212_TT_Sim_Build_Start")
end

local function arm_and_open(m)
	click(m, "button_missions")
	open_settlement(m)
end

test("sim_click_build: the first run hovers the first usable hidden card and clicks it, then cancels it in its slot", function()
	local m, env = machine(1, { local_faction = "mk_fact_hungary" })
	local calls = build_ui(m, env)
	arm_and_open(m)
	timer(m, "MK1212_TT_Sim_Build_Cancel")
	eq(calls, { { "SimulateMouseOn", "mk_bld_market_1" }, { "SimulateClick", "mk_bld_market_1" }, { "SimulateClick", "mk_bld_market_1" } })
	ok(has_note(m, "sim_click_build", "built_by=mk_fact_hungary", "card=mk_bld_market_1", "state=normal", "variant=1"), "no build note")
	ok(has_note(m, "sim_click_build", "cancel", "slot=building_slot_2", "card=mk_bld_market_1"), "no cancel note")
	for _, e in ipairs(state_calls(m)) do eq(e[1], "add_time_trigger") end
end)

test("sim_click_build: the second run also shows the popup and uses SimulateLClick, and hides it at the cancel", function()
	local m, env = machine(1, { local_faction = "mk_fact_hungary" })
	build_ui(m, env)
	arm_and_open(m)
	timer(m, "MK1212_TT_Sim_Build_Cancel")
	local calls = build_ui(m, env)
	arm_and_open(m)
	timer(m, "MK1212_TT_Sim_Build_Cancel")
	eq(calls, {
		{ "SetVisible", "popup_upgrades", true },
		{ "SimulateMouseOn", "mk_bld_market_1" },
		{ "SimulateLClick", "mk_bld_market_1" },
		{ "SetVisible", "popup_upgrades", false },
		{ "SimulateClick", "mk_bld_market_1" },
	})
end)

test("sim_click_build: the third run waits 3 seconds for the player's own hover, then only clicks", function()
	local m, env = machine(1, { local_faction = "mk_fact_hungary" })
	build_ui(m, env)
	for _ = 1, 2 do
		arm_and_open(m)
		timer(m, "MK1212_TT_Sim_Build_Cancel")
	end
	local calls = build_ui(m, env)
	local before = #state_calls(m)
	click(m, "button_missions")
	m.fire("PanelOpenedCampaign", { string = "settlement_panel" })
	eq(state_calls(m)[before + 1], { "add_time_trigger", "MK1212_TT_Sim_Build_Start", 3 })
	timer(m, "MK1212_TT_Sim_Build_Start")
	eq(calls, { { "SimulateClick", "mk_bld_market_1" } })
	ok(has_note(m, "sim_click_build", "built_by=mk_fact_hungary", "card=mk_bld_market_1", "state=normal", "variant=3"), "no build note")
end)

test("sim_click_build: no usable card, or no popup, only notes it", function()
	for _, opts in ipairs({ { card_state = "inactive" }, { card_state = "greyed" }, { no_popup = true } }) do
		local m, env = machine(1, { local_faction = "mk_fact_hungary" })
		local calls = build_ui(m, env, opts)
		arm_and_open(m)
		eq(calls, {})
		ok(has_note(m, "sim_click_build", "skipped", "no_card"), "no skip note")
	end
end)

test("sim_click_build: a card that never reached a slot only notes it", function()
	local m, env = machine(1, { local_faction = "mk_fact_hungary" })
	local calls = build_ui(m, env, { queue = false })
	arm_and_open(m)
	timer(m, "MK1212_TT_Sim_Build_Cancel")
	eq(#calls, 2)
	ok(has_note(m, "sim_click_build", "cancel", "skipped", "card_not_in_a_slot=mk_bld_market_1"), "no skip note")
end)

test("sim_click_build: a second settlement panel while one runs changes nothing, so the card is still cancelled", function()
	local m, env = machine(1, { local_faction = "mk_fact_hungary" })
	local calls = build_ui(m, env)
	arm_and_open(m)
	arm_and_open(m)
	timer(m, "MK1212_TT_Sim_Build_Cancel")
	eq(#calls, 3)
	ok(has_note(m, "sim_click_build", "skipped", "already_running"), "no skip note")
	ok(has_note(m, "sim_click_build", "cancel", "slot=building_slot_2", "card=mk_bld_market_1"), "no cancel note")
end)

test("sim_click_build: the objectives click only arms it, it runs once on the next settlement panel, and an unarmed panel does nothing", function()
	local m, env = machine(1, { local_faction = "mk_fact_hungary" })
	local calls = build_ui(m, env)
	m.fire("PanelOpenedCampaign", { string = "settlement_panel" })
	eq_log(state_calls(m), {})
	click(m, "button_missions")
	eq(calls, {})
	ok(has_note(m, "sim_click_build", "armed"), "no armed note")
	m.fire("PanelOpenedCampaign", { string = "units_panel" })
	eq_log(state_calls(m), {})
	m.fire("PanelOpenedCampaign", { string = "settlement_panel" })
	eq_log(state_calls(m), { { "add_time_trigger", "MK1212_TT_Sim_Build_Start", 0.3 } })
	timer(m, "MK1212_TT_Sim_Build_Start")
	eq(#calls, 2)
	local before = #state_calls(m)
	m.fire("PanelOpenedCampaign", { string = "settlement_panel" })
	eq(#state_calls(m), before)
end)

test("sim_click_build: notes the panel's UI tree and the popup's contents", function()
	local m, env = machine(1, { local_faction = "mk_fact_hungary" })
	build_ui(m, env, { parent_hidden = true })
	arm_and_open(m)
	ok(has_note(m, "sim_click_build", "ui=settlement_panel:false(main_settlement_panel:true(settlement_capital:false(building_slot_1:true,building_slot_3:false,building_slot_2:true)))"), "no UI tree note")
	ok(has_note(m, "sim_click_build", "popup", "visible=false", "children=3", "button_raze:active+mk_bld_greyed_2:greyed+mk_bld_market_1:normal"), "no popup note")
end)

test("sim_click_build: the cancel finds its card in a slot that reports as not visible", function()
	local m, env = machine(1, { local_faction = "mk_fact_hungary" })
	local calls = build_ui(m, env, { slots_hidden = true })
	arm_and_open(m)
	timer(m, "MK1212_TT_Sim_Build_Cancel")
	eq(#calls, 3)
end)

test("sim_click_build: armed on turn 7, it does not run on turn 8", function()
	local m, env = machine(7, { local_faction = "mk_fact_hungary" })
	local calls = build_ui(m, env)
	click(m, "button_missions")
	m.set_turn(8)
	open_settlement(m)
	eq(calls, {})
	ok(has_note(m, "sim_click_build", "skipped", "past_turn_7"), "no skip note")
end)

test("sim_click_build: at another player's turn, or with the panel closed, it only notes why", function()
	local m, env = machine(1, { local_faction = "mk_fact_hungary" })
	local calls = build_ui(m, env)
	click(m, "button_missions")
	turn_start(m, "mk_fact_france")
	open_settlement(m)
	eq(calls, {})
	ok(has_note(m, "sim_click_build", "skipped", "not_your_turn=mk_fact_france"), "no skip note")

	local m2, env2 = machine(1, { local_faction = "mk_fact_hungary" })
	build_ui(m2, env2, { closed = true })
	arm_and_open(m2)
	ok(has_note(m2, "sim_click_build", "skipped", "no_building_slot"), "no skip note")
end)

test("sim_click_build: an open recruitment list wins, a closed settlement panel notes why, stray timers do nothing", function()
	local m, env = machine(1, { local_faction = "mk_fact_hungary" })
	local clicks = sim_ui(m, env, { "unit_a_recruitable" })
	click(m, "button_missions")
	eq(clicks, { { "SimulateClick", "unit_a_recruitable" } })

	local m2, env2 = machine(1, { local_faction = "mk_fact_hungary" })
	local calls = build_ui(m2, env2, { closed = true })
	click(m2, "button_missions")
	timer(m2, "MK1212_TT_Sim_Build_Cancel")
	eq(calls, {})
	eq_log(state_calls(m2), {})
	ok(has_note(m2, "sim_click_recruit", "skipped", "no_recruitment_list"), "no skip note")
end)

test("native player-action events note nothing in a campaign without the pack from turn 1", function()
	local m = machine(3, { active = false })
	m.fire("RecruitmentItemIssuedByPlayer", {})
	eq_log(m.log, {})
end)
