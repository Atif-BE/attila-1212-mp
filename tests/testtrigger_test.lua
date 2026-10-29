-- Q6 test-trigger pack (src-testtrigger): on turn 2 each human faction gets one existing 1212 dilemma
-- with harmless choices, so both tracer logs show whether DilemmaChoiceMadeEvent reaches every PC.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local DILEMMA = "mk_dilemma_story_england_war_with_france"
local FACTIONS = { { name = "mk_fact_france", human = true }, { name = "mk_fact_hungary", human = true }, { name = "mk_fact_ai" } }

local function machine(turn, saved)
	local m = Mock.new({ multiplayer = true, turn = turn, factions = FACTIONS })
	local env = Scenario.load(m, { "mk1212_mp_testtrigger.lua" })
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
		Scenario.load(m, { "mk1212_mp_testtrigger.lua" })
		turn_start(m, "mk_fact_france")
		turn_start(m, "mk_fact_hungary")
		return m
	end
	eq_log(run("mk_fact_france").log, run("mk_fact_hungary").log)
end)
