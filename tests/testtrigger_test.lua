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
-- neither runs (POPE-6 turns 1212's own succession off in MP too).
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
