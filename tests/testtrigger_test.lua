-- Q6 test-trigger pack (src-testtrigger): on turn 2 each human faction gets one existing 1212 dilemma
-- with harmless choices, so both tracer logs show whether DilemmaChoiceMadeEvent reaches every PC.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local DILEMMA = "mk_dilemma_story_england_war_with_france"
local FACTIONS = { { name = "mk_fact_france", human = true }, { name = "mk_fact_hungary", human = true }, { name = "mk_fact_ai" } }

local function machine(turn, saved)
	local m = Mock.new({ multiplayer = true, turn = turn, factions = FACTIONS })
	local env = Scenario.load(m, { "mk1212_mp_testtrigger.lua" })
	env.MK1212_TESTTRIGGER_ACTIVE = true -- a test campaign that had the pack from turn 1
	if saved then m.saved = saved m.load() end
	return m, env
end

local function turn_start(m, key)
	local f = m.cm:model():world():faction_by_key(key)
	m.fire("FactionTurnStart", { faction = function() return f end })
end

local function dilemmas(m)
	local out = {}
	for _, e in ipairs(m.log) do
		if e[1] == "trigger_dilemma" then table.insert(out, { e[2], e[3] }) end
	end
	return out
end

test("on turn 2 every human faction gets the test dilemma once; AI factions get none", function()
	local m = machine(2)
	for _, key in ipairs({ "mk_fact_france", "mk_fact_ai", "mk_fact_hungary", "mk_fact_france" }) do turn_start(m, key) end
	eq(dilemmas(m), { { "mk_fact_france", DILEMMA }, { "mk_fact_hungary", DILEMMA } })
end)

test("nothing happens on other turns", function()
	local m = machine(1)
	turn_start(m, "mk_fact_france")
	m = machine(3)
	turn_start(m, "mk_fact_france")
	eq(dilemmas(m), {})
end)

test("a reload after the dilemma was issued does not issue it again", function()
	local m = machine(2)
	turn_start(m, "mk_fact_france")
	m.save()
	local m2 = machine(2, m.saved)
	turn_start(m2, "mk_fact_france")
	eq(dilemmas(m2), {})
end)

test("both machines issue the same dilemmas in the same order", function()
	local function run(local_faction)
		local m = Mock.new({ multiplayer = true, turn = 2, local_faction = local_faction, factions = FACTIONS })
		local env = Scenario.load(m, { "mk1212_mp_testtrigger.lua" })
		env.MK1212_TESTTRIGGER_ACTIVE = true -- a test campaign that had the pack from turn 1
		env.MK1212_TESTTRIGGER_ACTIVE = true
		turn_start(m, "mk_fact_france")
		turn_start(m, "mk_fact_hungary")
		return m
	end
	eq_log(run("mk_fact_france").log, run("mk_fact_hungary").log)
end)

-- Scenarios on turns 3-5 (COM-6, PFAV-3 manual, PFAV-3 new leader): run once, at the first human
-- turn start of their turn, in SP and MP. The 1212 functions they drive are stubbed here.
local WORLD = {
	{ name = "mk_fact_france", human = true, religion = "att_rel_chr_catholic" },
	{ name = "mk_fact_england", religion = "att_rel_chr_catholic", regions = { "att_reg_britannia_superior_londinium", "r_york" },
		governors = { att_reg_britannia_superior_londinium = 55 } },
	{ name = "mk_fact_scotland", religion = "att_rel_chr_catholic", regions = { "r_sco" } },
	{ name = "mk_fact_hungary", religion = "att_rel_chr_catholic", regions = { "r_hun" }, leader_cqi = 70 },
	{ name = "mk_fact_portugal", religion = "att_rel_chr_catholic", regions = { "r_por" }, leader_cqi = 71 },
	{ name = "mk_fact_papacy", religion = "att_rel_chr_catholic", regions = { "r_rome" }, leader_cqi = 72 },
}

local function scenario_turn(turn, multiplayer)
	local m = Mock.new({ multiplayer = multiplayer, turn = turn, factions = WORLD })
	local env = Scenario.load(m, { "mk1212_mp_testtrigger.lua" })
	env.MK1212_TESTTRIGGER_ACTIVE = true -- a test campaign that had the pack from turn 1
	local function stub(name) env[name] = function(...) table.insert(m.log, { name, ... }) end end
	stub("Transfer_Region_To_Faction")
	stub("Force_Excommunication")
	stub("Remove_Excommunication_Manual")
	stub("MK1212_MP_TRACER_NOTE")
	env.Pope_Changeover_Automatic = function() table.insert(m.log, { "Pope_Changeover_Automatic", env.CURRENT_POPE, env.LAST_POPE }) end
	env.PAPAL_FAVOUR_SYSTEM_ACTIVE = true
	env.PAPAL_STATES_DEAD = false
	env.CURRENT_POPE = 1
	env.LAST_POPE = 0
	turn_start(m, "mk_fact_france")
	turn_start(m, "mk_fact_france")
	local calls = {}
	for _, e in ipairs(m.log) do
		if e[1] ~= "MK1212_MP_TRACER_NOTE" then table.insert(calls, e) end
	end
	return calls, m
end

test("turn 3 (COM-6): London goes to the first AI candidate through Transfer_Region_To_Faction, once", function()
	eq_log(scenario_turn(3, false), { { "Transfer_Region_To_Faction", "att_reg_britannia_superior_londinium", "mk_fact_scotland" } })
end)

test("turn 4 (PFAV-3 manual): an AI Catholic faction is excommunicated, then the excommunication is lifted", function()
	eq_log(scenario_turn(4, false), {
		{ "Force_Excommunication", "mk_fact_hungary", false },
		{ "Remove_Excommunication_Manual", "mk_fact_hungary" },
	})
end)

test("turn 5 in SP: another AI Catholic faction is excommunicated and its leader killed, then the Pope is replaced", function()
	eq_log(scenario_turn(5, false), {
		{ "Force_Excommunication", "mk_fact_portugal", true },
		{ "kill_character", "character_cqi:71", false, false },
		{ "Pope_Changeover_Automatic", 2, 5 },
	})
end)

-- Sessions 2026-10-29 and 2026-10-30: a script kill at a human's MP turn start reached the client only
-- (host crash, then a desync with the Pope's kill). Both turn-5 scenarios kill a leader, so in MP
-- neither runs (1212's own succession comes at turn 10 in MP, with a queued kill: POPE-6).
test("turn 5 in MP: nothing is killed and the Pope is not replaced", function()
	eq_log(scenario_turn(5, true), {})
end)

test("turn 5 in MP: the Pope succession scenario notes that it was skipped", function()
	local _, m = scenario_turn(5, true)
	local found = false
	for _, e in ipairs(m.log) do
		if e[1] == "MK1212_MP_TRACER_NOTE" and e[3] == "pope_changeover" and e[4] == "skipped" and e[5] == "multiplayer" then found = true end
	end
	ok(found, "no skipped note for pope_changeover in MP")
end)

test("turn 5 in MP: the new-leader scenario notes that it was skipped", function()
	local _, m = scenario_turn(5, true)
	local found = false
	for _, e in ipairs(m.log) do
		if e[1] == "MK1212_MP_TRACER_NOTE" and e[3] == "pfav3_new_leader" and e[4] == "skipped" and e[5] == "multiplayer" then found = true end
	end
	ok(found, "no skipped note for pfav3_new_leader in MP")
end)

test("turn 5 (Pope succession): skipped when the Papal States are dead", function()
	local m = Mock.new({ multiplayer = false, turn = 5, factions = WORLD })
	local env = Scenario.load(m, { "mk1212_mp_testtrigger.lua" })
	env.MK1212_TESTTRIGGER_ACTIVE = true
	local called = false
	env.Pope_Changeover_Automatic = function() called = true end
	env.PAPAL_STATES_DEAD = true
	env.CURRENT_POPE = 1
	env.LAST_POPE = 0
	turn_start(m, "mk_fact_france")
	eq({ called, env.CURRENT_POPE, env.LAST_POPE }, { false, 1, 0 })
end)

test("each scenario writes tracer notes (begin and done)", function()
	local _, m = scenario_turn(3, false)
	local notes = {}
	for _, e in ipairs(m.log) do
		if e[1] == "MK1212_MP_TRACER_NOTE" then table.insert(notes, e[4]) end
	end
	ok(notes[1] == "begin" and notes[#notes] == "done", "notes: " .. table.concat(notes, ","))
end)

test("scenarios do not raise when the tracer is not installed", function()
	local m = Mock.new({ turn = 3, factions = WORLD })
	local env = Scenario.load(m, { "mk1212_mp_testtrigger.lua" })
	env.MK1212_TESTTRIGGER_ACTIVE = true -- a test campaign that had the pack from turn 1
	env.Transfer_Region_To_Faction = function() end
	turn_start(m, "mk_fact_france")
end)

-- Session 2026-10-29: the picked region was its owner's last one, and its governor disappeared with the
-- faction's army, so the immortality clear (false) could not be observed. The owner must keep a region.
test("turn 3 (COM-6): a region that is its owner's only region is not used", function()
	local world = {
		{ name = "mk_fact_france", human = true, religion = "att_rel_chr_catholic" },
		{ name = "mk_fact_epirus", regions = { "r_dyrrhachium" }, governors = { r_dyrrhachium = 230 } },
		{ name = "mk_fact_england", regions = { "att_reg_britannia_superior_londinium", "r_york" }, governors = { r_york = 56 } },
		{ name = "mk_fact_scotland", regions = { "r_sco" } },
	}
	local m = Mock.new({ turn = 3, factions = world })
	local env = Scenario.load(m, { "mk1212_mp_testtrigger.lua" })
	env.MK1212_TESTTRIGGER_ACTIVE = true
	env.Transfer_Region_To_Faction = function(region, faction) table.insert(m.log, { "Transfer_Region_To_Faction", region, faction }) end
	turn_start(m, "mk_fact_france")
	eq_log(m.log, { { "Transfer_Region_To_Faction", "r_york", "mk_fact_scotland" } })
end)

test("turn 3 (COM-6): if London has no governor, the first AI region with a governor is used instead", function()
	local world = {
		{ name = "mk_fact_france", human = true, religion = "att_rel_chr_catholic" },
		{ name = "mk_fact_england", regions = { "att_reg_britannia_superior_londinium", "r_york" }, governors = { r_york = 56 } },
		{ name = "mk_fact_scotland", regions = { "r_sco" } },
	}
	local m = Mock.new({ turn = 3, factions = world })
	local env = Scenario.load(m, { "mk1212_mp_testtrigger.lua" })
	env.MK1212_TESTTRIGGER_ACTIVE = true -- a test campaign that had the pack from turn 1
	env.Transfer_Region_To_Faction = function(region, faction) table.insert(m.log, { "Transfer_Region_To_Faction", region, faction }) end
	turn_start(m, "mk_fact_france")
	eq_log(m.log, { { "Transfer_Region_To_Faction", "r_york", "mk_fact_scotland" } })
end)

-- Safety: the pack only acts in a campaign that had it on turn 1.
test("added to an existing campaign (no turn 1 with the pack), it does nothing", function()
	local m = Mock.new({ multiplayer = true, turn = 2, factions = FACTIONS })
	local env = Scenario.load(m, { "mk1212_mp_testtrigger.lua" })
	env.MONGOL_INVASION_TURN = 15
	turn_start(m, "mk_fact_france")
	eq(m.log, {})
	eq(env.MONGOL_INVASION_TURN, 15)
end)

test("a campaign started with the pack stays active across a save and load", function()
	local m = Mock.new({ multiplayer = true, turn = 1, factions = FACTIONS })
	Scenario.load(m, { "mk1212_mp_testtrigger.lua" })
	turn_start(m, "mk_fact_france")
	m.save()
	local m2 = Mock.new({ multiplayer = true, turn = 2, factions = FACTIONS })
	Scenario.load(m2, { "mk1212_mp_testtrigger.lua" })
	m2.saved = m.saved
	m2.load()
	turn_start(m2, "mk_fact_france")
	eq(dilemmas(m2), { { "mk_fact_france", DILEMMA } })
end)

test("Mongol precursor and invasion turns are moved to 7 and 8 in a test campaign", function()
	local m, env = machine(3)
	env.MONGOL_PRECURSOR_INCIDENT_TURN = 10
	env.MONGOL_INVASION_TURN = 15
	turn_start(m, "mk_fact_ai")
	eq({ env.MONGOL_PRECURSOR_INCIDENT_TURN, env.MONGOL_INVASION_TURN }, { 7, 8 })
end)

local POLISH = { "att_reg_gothiscandza_ascaucalis", "att_reg_gothiscandza_gothiscandza", "att_reg_hercynia_budorgis", "att_reg_transcarpathia_belz" }

local function turn6(poland_human)
	local world = {
		{ name = "mk_fact_france", human = true },
		{ name = "mk_fact_lesserpoland", human = poland_human, regions = { POLISH[4] } },
		{ name = "mk_fact_greaterpoland", regions = { POLISH[1], POLISH[2], POLISH[3] } },
	}
	local m = Mock.new({ multiplayer = true, turn = 6, factions = world })
	local env = Scenario.load(m, { "mk1212_mp_testtrigger.lua" })
	env.MK1212_TESTTRIGGER_ACTIVE = true
	env.Transfer_Region_To_Faction = function(region, faction) table.insert(m.log, { "Transfer_Region_To_Faction", region, faction }) end
	turn_start(m, "mk_fact_france")
	return m
end

test("turn 6 (KPOL-2): a human Lesser Poland is given the Polish regions it lacks", function()
	eq_log(turn6(true).log, {
		{ "Transfer_Region_To_Faction", POLISH[1], "mk_fact_lesserpoland" },
		{ "Transfer_Region_To_Faction", POLISH[2], "mk_fact_lesserpoland" },
		{ "Transfer_Region_To_Faction", POLISH[3], "mk_fact_lesserpoland" },
	})
end)

test("turn 6 (KPOL-2): skipped when Lesser Poland is AI", function()
	eq_log(turn6(false).log, {})
end)

test("turn 7 (VAS-1): an AI faction is made the vassal of another AI faction, once", function()
	eq_log(scenario_turn(7, true), { { "force_make_vassal", "mk_fact_hungary", "mk_fact_portugal" } })
end)

test("turn 6 (KPOL-2): transfers run with FACTION_TURN already set to the human, so none is deferred", function()
	local world = {
		{ name = "mk_fact_lesserpoland", human = true },
		{ name = "mk_fact_greaterpoland", regions = POLISH },
	}
	local m = Mock.new({ multiplayer = true, turn = 6, factions = world })
	local env = Scenario.load(m, { "mk1212_mp_testtrigger.lua" })
	env.MK1212_TESTTRIGGER_ACTIVE = true
	env.FACTION_TURN = "mk_fact_greaterpoland" -- the AI whose turn just ended
	local seen = {}
	env.Transfer_Region_To_Faction = function() table.insert(seen, env.FACTION_TURN) end
	turn_start(m, "mk_fact_lesserpoland")
	eq(seen, { "mk_fact_lesserpoland", "mk_fact_lesserpoland", "mk_fact_lesserpoland", "mk_fact_lesserpoland" })
end)

test("the moved Mongol turns are applied again when a test campaign is loaded", function()
	local m, env = machine(8)
	m.saved = { MK1212_TESTTRIGGER_ACTIVE = true }
	env.MONGOL_INVASION_TURN = 15
	m.load()
	eq(env.MONGOL_INVASION_TURN, 8)
end)

-- Q11 / POPE-6 probes (turns 9 and 11, MP only): where does a script kill reach every PC? Turn 9 replaces the Pope
-- TDD's way (see below); turn 11 kills an AI leader through the queue at the other human's turn start. The AI turn is
-- answered (2026-10-30: the kill reached the host only), so no probe kills there any more.
local Q11_WORLD = {
	{ name = "mk_fact_france", human = true, religion = "att_rel_chr_catholic" },
	{ name = "mk_fact_hungary", human = true, religion = "att_rel_chr_catholic" },
	{ name = "mk_fact_portugal", religion = "att_rel_chr_catholic", regions = { "r_por" }, leader_cqi = 71 },
	{ name = "mk_fact_sweden", religion = "att_rel_chr_catholic", regions = { "r_swe" }, leader_cqi = 81 },
	{ name = "mk_fact_papacy", religion = "att_rel_chr_catholic", regions = { "r_rome" }, leader_cqi = 72 },
}

local function q11_machine(turn, multiplayer, saved)
	local m = Mock.new({ multiplayer = multiplayer, turn = turn, factions = Q11_WORLD })
	local env = Scenario.load(m, { "mk1212_mp_testtrigger.lua" })
	env.MK1212_TESTTRIGGER_ACTIVE = true
	if saved then m.saved = saved m.load() end
	env.MK1212_MP_TRACER_NOTE = function(...) table.insert(m.log, { "MK1212_MP_TRACER_NOTE", ... }) end
	env.PAPAL_STATES_DEAD = false
	env.CURRENT_POPE = 1
	env.LAST_POPE = 0
	return m, env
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

test("Q11 turn 11 in MP: the first human is only noted; the kill comes at the other human's turn start", function()
	local m = q11_machine(11, true)
	turn_start(m, "mk_fact_france")
	eq_log(state_calls(m), {})
	ok(has_note(m, "q11_first_human", "faction=mk_fact_france"), "no first-human note")
	turn_start(m, "mk_fact_hungary")
	turn_start(m, "mk_fact_hungary")
	eq_log(state_calls(m), {
		{ "set_character_immortality", "character_cqi:71", false },
		{ "kill_character", "character_cqi:71", false, true },
	})
	ok(has_note(m, "q11_kill_second_human_turn", "turn_of=mk_fact_hungary", "faction=mk_fact_portugal", "old_leader_cqi=71"), "no begin note")
	ok(has_note(m, "q11_kill_second_human_turn", "leader_after_kill=71"), "no read-back note")
end)

test("Q11 turn 11 in MP: the second human is still found after a reload between the two turn starts", function()
	local m = q11_machine(11, true)
	turn_start(m, "mk_fact_france")
	m.save()
	local m2 = q11_machine(11, true, m.saved)
	turn_start(m2, "mk_fact_france")
	eq_log(state_calls(m2), {})
	turn_start(m2, "mk_fact_hungary")
	eq_log(state_calls(m2), {
		{ "set_character_immortality", "character_cqi:71", false },
		{ "kill_character", "character_cqi:71", false, true },
	})
end)

test("Q11 turn 11 in SP: nothing is killed", function()
	local m = q11_machine(11, false)
	for _, key in ipairs({ "mk_fact_france", "mk_fact_hungary", "mk_fact_sweden" }) do turn_start(m, key) end
	eq_log(state_calls(m), {})
end)

test("Q11 probes give the same state log and draws on both machines", function()
	local function run(local_faction)
		local m = Mock.new({ multiplayer = true, turn = 9, local_faction = local_faction, factions = Q11_WORLD })
		local env = Scenario.load(m, { "mk1212_mp_testtrigger.lua" })
		env.MK1212_TESTTRIGGER_ACTIVE = true
		env.CURRENT_POPE = 1
		env.POPE_LIST = { { name = "p1", age = 50 }, { name = "names_name_honorius", age = 66 } }
		for _, key in ipairs({ "mk_fact_france", "mk_fact_hungary", "mk_fact_sweden" }) do turn_start(m, key) end
		m.set_turn(11)
		for _, key in ipairs({ "mk_fact_france", "mk_fact_hungary", "mk_fact_sweden" }) do turn_start(m, key) end
		return m
	end
	local a, b = run("mk_fact_france"), run("mk_fact_hungary")
	eq_log(a.log, b.log)
	eq_log(a.draws, b.draws)
end)

-- The Pope's queued kill is no longer a probe: 1212's own succession now does it, at turn 10's first human turn start
-- (POPE-6). The pack only notes who that was, so turn 11's kill covers the other human's turn.
test("Q11 turns 9 and 10 in MP: the pack replaces no Pope and notes the first human of turn 10", function()
	local m = q11_machine(9, true)
	turn_start(m, "mk_fact_france")
	eq(has_note(m, "q11_first_human", "faction=mk_fact_france"), false)
	m.set_turn(10)
	turn_start(m, "mk_fact_hungary")
	turn_start(m, "mk_fact_france")
	eq_log(state_calls(m), {})
	ok(has_note(m, "q11_first_human", "faction=mk_fact_hungary"), "no first-human note")
end)

test("Q11: no probe of turns 9-12 runs at an AI turn start", function()
	for _, turn in ipairs({ 9, 10, 11, 12 }) do
		local m, env = q11_machine(turn, true)
		env.MK1212_TESTTRIGGER_Q11_HUMAN = "mk_fact_france"
		for _, key in ipairs({ "mk_fact_papacy", "mk_fact_sweden", "mk_fact_portugal" }) do turn_start(m, key) end
		eq_log(state_calls(m), {})
		ok(not has_note(m, "q11_kill_second_human_turn", "begin"), "the leader kill began at an AI turn start")
	end
end)

test("Q11: turn 11's kill goes to the human who did not go first on turn 10, even if that human goes first on turn 11", function()
	local m = q11_machine(10, true)
	turn_start(m, "mk_fact_hungary")
	m.set_turn(11)
	turn_start(m, "mk_fact_france")
	eq_log(state_calls(m), {
		{ "set_character_immortality", "character_cqi:71", false },
		{ "kill_character", "character_cqi:71", false, true },
	})
	turn_start(m, "mk_fact_hungary")
	eq(#state_calls(m), 2)
	ok(has_note(m, "q11_kill_second_human_turn", "turn_of=mk_fact_france", "faction=mk_fact_portugal", "old_leader_cqi=71"), "no begin note")
end)

test("Q11: the first human of turn 10 survives a save and load before turn 11", function()
	local m = q11_machine(10, true)
	turn_start(m, "mk_fact_hungary")
	m.save()
	local m2 = q11_machine(11, true, m.saved)
	turn_start(m2, "mk_fact_france")
	eq_log(state_calls(m2), {
		{ "set_character_immortality", "character_cqi:71", false },
		{ "kill_character", "character_cqi:71", false, true },
	})
end)

-- Turn 13 only, u1_click_dilemma (MP only): Nenya's pattern. Clicking the objectives button (button_missions) issues
-- the Q6 dilemma to the clicking player's faction, on the clicking PC only. The logs show whether the dilemma and
-- its choice reach the other PC.
local function click(m, component)
	m.fire("ComponentLClickUp", { string = component })
end

local function click_machine(turn, multiplayer, local_faction)
	local m = Mock.new({ multiplayer = multiplayer, turn = turn, local_faction = local_faction, factions = Q11_WORLD })
	local env = Scenario.load(m, { "mk1212_mp_testtrigger.lua" })
	env.MK1212_TESTTRIGGER_ACTIVE = true
	env.MK1212_MP_TRACER_NOTE = function(...) table.insert(m.log, { "MK1212_MP_TRACER_NOTE", ... }) end
	return m, env
end

test("U1 click probe on turn 13 in MP: the first objectives-button click issues the dilemma to the clicker's faction", function()
	local m = click_machine(13, true, "mk_fact_hungary")
	click(m, "button_end_turn")
	click(m, "button_missions")
	click(m, "button_missions")
	eq_log(state_calls(m), { { "trigger_dilemma", "mk_fact_hungary", DILEMMA } })
	ok(has_note(m, "u1_click_dilemma", "clicked_by=mk_fact_hungary"), "no click note")
end)

test("U1 click probe: nothing on other turns than 13 (also after a reload), in SP, or in a campaign without the pack from turn 1", function()
	for _, turn in ipairs({ 12, 14 }) do
		local m = click_machine(turn, true, "mk_fact_hungary")
		click(m, "button_missions")
		eq_log(state_calls(m), {})
	end
	local m
	m = click_machine(13, false, "mk_fact_france")
	click(m, "button_missions")
	eq_log(state_calls(m), {})
	local m3, env3 = click_machine(13, true, "mk_fact_hungary")
	env3.MK1212_TESTTRIGGER_ACTIVE = false
	click(m3, "button_missions")
	eq_log(state_calls(m3), {})
end)

-- ANNEX-1 (turns 13-14): each human gets an AI vassal (turn 13, the engine's own vassal command), and on turn 14
-- the vassal that 1212's tracking recorded is made ready to annex, so the MP annex dilemma comes at once.
local ANNEX_WORLD = {
	{ name = "mk_fact_france", human = true },
	{ name = "mk_fact_hungary", human = true },
	{ name = "mk_fact_serbia", regions = { "r_ser" } },
	{ name = "mk_fact_bulgaria", regions = { "r_bul" } },
}

local function annex_machine(turn, multiplayer)
	local m = Mock.new({ multiplayer = multiplayer, turn = turn, factions = ANNEX_WORLD })
	local env = Scenario.load(m, { "mk1212_mp_testtrigger.lua" })
	env.MK1212_TESTTRIGGER_ACTIVE = true
	env.MK1212_MP_TRACER_NOTE = function(...) table.insert(m.log, { "MK1212_MP_TRACER_NOTE", ... }) end
	return m, env
end

test("turn 13 (ANNEX-1): each human gets one AI vassal, once, in SP and MP", function()
	for _, multiplayer in ipairs({ true, false }) do
		local m = annex_machine(13, multiplayer)
		turn_start(m, "mk_fact_france")
		turn_start(m, "mk_fact_hungary")
		local vassal_calls = {}
		for _, e in ipairs(state_calls(m)) do
			if e[1] == "force_make_vassal" then table.insert(vassal_calls, e) end
		end
		eq(vassal_calls, { { "force_make_vassal", "mk_fact_france", "mk_fact_serbia" }, { "force_make_vassal", "mk_fact_hungary", "mk_fact_bulgaria" } })
	end
end)

test("turn 13 (ANNEX-1): the forced vassal is also recorded in 1212's tracking, as Buffer States does", function()
	local m, env = annex_machine(13, true)
	env.FACTIONS_TO_FACTIONS_VASSALIZED = {}
	env.Faction_Vassalized = function(...) table.insert(m.log, { "Faction_Vassalized", ... }) end
	turn_start(m, "mk_fact_france")
	local recorded = {}
	for _, e in ipairs(state_calls(m)) do
		if e[1] == "Faction_Vassalized" then table.insert(recorded, e) end
	end
	eq(recorded, {
		{ "Faction_Vassalized", "mk_fact_france", "mk_fact_serbia", true, false, false },
		{ "Faction_Vassalized", "mk_fact_hungary", "mk_fact_bulgaria", true, false, false },
	})
end)

test("turn 14 (ANNEX-1): a tracked vassal of a human is made ready to annex; an untracked one is noted", function()
	local m, env = annex_machine(14, true)
	env.FACTIONS_TO_FACTIONS_VASSALIZED = { mk_fact_france = { "mk_fact_serbia" } }
	env.FACTIONS_VASSALIZED_DELAYS = { mk_fact_serbia = 20 }
	env.FACTIONS_VASSALIZED_ANNEXING = { mk_fact_serbia = false }
	turn_start(m, "mk_fact_france")
	eq(env.FACTIONS_VASSALIZED_DELAYS, { mk_fact_serbia = 0 })
	ok(has_note(m, "annex1_ready", "master=mk_fact_france", "vassal=mk_fact_serbia"), "no ready note")
	ok(has_note(m, "annex1_ready", "skipped", "no_tracked_vassal=mk_fact_hungary"), "no note for the untracked vassal")
	eq(state_calls(m), {})
end)

-- Q11 follow-up: a queued kill at the moments STOP-1 gave up in MP (an AI faction's own turn start, a human's turn end),
-- and the real stopgap path. Their result decides whether those checks can come back in MP.
local function turn_end(m, key)
	local f = m.cm:model():world():faction_by_key(key)
	m.fire("FactionTurnEnd", { faction = function() return f end })
end

local QUEUED_PORTUGAL = {
	{ "set_character_immortality", "character_cqi:71", false },
	{ "kill_character", "character_cqi:71", false, true },
}

test("Q11 turn 17 in MP: Portugal's leader is killed queued at Portugal's own turn start, once", function()
	local m = q11_machine(17, true)
	for _, key in ipairs({ "mk_fact_france", "mk_fact_sweden", "mk_fact_hungary" }) do turn_start(m, key) end
	eq_log(state_calls(m), {})
	turn_start(m, "mk_fact_portugal")
	turn_start(m, "mk_fact_portugal")
	eq_log(state_calls(m), QUEUED_PORTUGAL)
	ok(has_note(m, "q11_queued_ai_turn", "turn_of=mk_fact_portugal", "faction=mk_fact_portugal", "old_leader_cqi=71"), "no begin note")
end)

test("Q11 turn 16 in MP: the queued kill comes at the first human's turn end, once", function()
	local m = q11_machine(16, true)
	turn_start(m, "mk_fact_france")
	turn_end(m, "mk_fact_sweden")
	eq_log(state_calls(m), {})
	turn_end(m, "mk_fact_france")
	turn_end(m, "mk_fact_hungary")
	eq_log(state_calls(m), QUEUED_PORTUGAL)
	ok(has_note(m, "q11_queued_turn_end", "turn_of=mk_fact_france", "faction=mk_fact_portugal", "old_leader_cqi=71"), "no begin note")
end)

test("Q11 turns 16 and 17 in SP: nothing is killed", function()
	for _, turn in ipairs({ 16, 17 }) do
		local m = q11_machine(turn, false)
		turn_start(m, "mk_fact_portugal")
		turn_start(m, "mk_fact_france")
		turn_end(m, "mk_fact_france")
		eq_log(state_calls(m), {})
	end
end)

local STOP1_LONDON = "att_reg_britannia_superior_londinium"
local STOP1_WORLD = {
	{ name = "mk_fact_france", human = true, regions = { "r_paris" }, governors = { r_paris = 54 } },
	{ name = "mk_fact_hungary", human = true },
	{ name = "mk_fact_serbia", regions = { "r_serbia" }, governors = { r_serbia = 53 } }, -- may be a human's annex1_vassal
	{ name = "mk_fact_england", regions = { STOP1_LONDON, "r_york" }, governors = { [STOP1_LONDON] = 55 } },
	{ name = "mk_fact_wales", regions = { "r_wales" }, governors = { r_wales = 56 } },
	{ name = "mk_fact_gwent", regions = { "r_gwent" } },
	{ name = "mk_fact_separatists_cumans" },
}

local function stop1_machine(multiplayer, local_faction, world)
	local m = Mock.new({ multiplayer = multiplayer, local_faction = local_faction, turn = 15, factions = world or STOP1_WORLD })
	local env = Scenario.load(m, { "mk1212_mp_testtrigger.lua" })
	env.MK1212_TESTTRIGGER_ACTIVE = true
	env.MK1212_MP_TRACER_NOTE = function(...) table.insert(m.log, { "MK1212_MP_TRACER_NOTE", ... }) end
	return m
end

test("turn 15 in MP (STOP-1): an AI faction's last governed region goes to the separatist Cumans at the first human turn start, once", function()
	local m = stop1_machine(true)
	turn_start(m, "mk_fact_england")
	eq_log(state_calls(m), {})
	turn_start(m, "mk_fact_france")
	turn_start(m, "mk_fact_hungary")
	eq_log(state_calls(m), { { "transfer_region_to_faction", "r_wales", "mk_fact_separatists_cumans" } })
	ok(has_note(m, "stop1_separatist_region", "region=r_wales", "from=mk_fact_wales", "kept_faction_region=false"), "no note")
end)

test("turn 15 in MP (STOP-1): with no such last region it uses a region whose owner keeps another, and says so", function()
	local world = { STOP1_WORLD[1], STOP1_WORLD[2], STOP1_WORLD[4], STOP1_WORLD[6], STOP1_WORLD[7] }
	local m = stop1_machine(true, nil, world)
	turn_start(m, "mk_fact_france")
	eq_log(state_calls(m), { { "transfer_region_to_faction", STOP1_LONDON, "mk_fact_separatists_cumans" } })
	ok(has_note(m, "stop1_separatist_region", "region=" .. STOP1_LONDON, "from=mk_fact_england", "kept_faction_region=true"), "no note")
end)

test("turn 15 in SP (STOP-1): nothing is transferred", function()
	local m = stop1_machine(false)
	turn_start(m, "mk_fact_france")
	eq_log(state_calls(m), {})
end)

test("turn 15 (STOP-1) gives the same calls on both machines", function()
	local function run(local_faction)
		local m = stop1_machine(true, local_faction)
		turn_start(m, "mk_fact_hungary")
		turn_start(m, "mk_fact_france")
		return m
	end
	eq_log(run("mk_fact_france").log, run("mk_fact_hungary").log)
end)

test("the probes of turns 16 and 17 give the same calls on both machines", function()
	local function run(local_faction)
		local m = Mock.new({ multiplayer = true, local_faction = local_faction, turn = 16, factions = Q11_WORLD })
		local env = Scenario.load(m, { "mk1212_mp_testtrigger.lua" })
		env.MK1212_TESTTRIGGER_ACTIVE = true
		turn_start(m, "mk_fact_france")
		turn_end(m, "mk_fact_france")
		m.set_turn(17)
		turn_start(m, "mk_fact_france")
		turn_start(m, "mk_fact_portugal")
		return m
	end
	local a, b = run("mk_fact_france"), run("mk_fact_hungary")
	eq(#state_calls(a), 4)
	eq_log(a.log, b.log)
	eq_log(a.draws, b.draws)
end)

test("turn 17's probe keeps its done flag across a save and load", function()
	local m = q11_machine(17, true)
	turn_start(m, "mk_fact_portugal")
	m.save()
	local m2 = q11_machine(17, true, m.saved)
	turn_start(m2, "mk_fact_portugal")
	eq_log(state_calls(m2), {})
end)
