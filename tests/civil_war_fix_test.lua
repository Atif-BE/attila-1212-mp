-- E1 (rig 2026-11-28, 15 SERR, the same on both PCs): FactionIsAlive("rebels") raised "attempt to call method 'has_home_region' (a nil value)"
-- from every Catholic realm's FactionTurnStart_Pope_College at each rebels turn start. The rebels are no faction of the world's list, and
-- faction_by_key("rebels") answers with an object that has no has_home_region. civil_war_fix.lua's FactionIsAlive is the one in force
-- (scripting.lua loads it after mk1212_common.lua).

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local function machine(original)
	local m = Mock.new({ rebels_object = true, factions = {
		{ name = "mk_fact_france", regions = { "r_fr" } },
		{ name = "mk_fact_horde", forces = { { cqi = 7, x = 1, y = 1, units = 3 } } },
		{ name = "mk_fact_dead" },
	} })
	local env = Scenario.load(m, { "civil_war_fix.lua" }, { original = original, modules = { civil_war_string = function() end } })
	return m, env
end

test("E1: FactionIsAlive says false for the rebels, whose faction_by_key object has no has_home_region", function()
	local _, env = machine(false)
	eq(env.FactionIsAlive("rebels"), false)
end)

test("E1: FactionIsAlive still answers by home region or army for a real faction, and nothing for nil", function()
	local _, env = machine(false)
	eq(env.FactionIsAlive("mk_fact_france"), true)
	eq(env.FactionIsAlive("mk_fact_horde"), true)
	eq(env.FactionIsAlive("mk_fact_dead"), false)
	eq(env.FactionIsAlive("nil"), nil)
	eq(env.FactionIsAlive(nil), nil)
end)

test("E1: 1212's own FactionIsAlive fails on the rebels (the baseline of the bug, in SP too)", function()
	local _, env = machine(true)
	raises(function() env.FactionIsAlive("rebels") end, "has_home_region")
end)
