-- STOP-1 (K1): the stopgap kills every character of a separatist faction. In MP an unqueued kill reached one PC only
-- (POPE-6, Q11), so in MP the kills are queued and made only at human turn starts, the one moment a queued kill is
-- proven. SP is unchanged.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local WORLD = {
	{ name = "mk_fact_france", human = true },
	{ name = "mk_fact_hungary", human = true },
	{ name = "mk_fact_separatists_cumans", regions = { "r_a", "r_b" }, character_cqis = { 7, 8 } },
	{ name = "mk_fact_separatists_goldenhorde" },
	{ name = "mk_fact_separatists_ilkhanate" },
	{ name = "mk_fact_cumans" },
	{ name = "mk_fact_goldenhorde" },
	{ name = "mk_fact_ilkhanate" },
}

local QUEUED = {
	{ "kill_character", "character_cqi:7", true, true },
	{ "kill_character", "character_cqi:8", true, true },
	{ "set_region_abandoned", "r_a" },
	{ "set_region_abandoned", "r_b" },
}

local UNQUEUED = {
	{ "kill_character", "character_cqi:7", true, false },
	{ "kill_character", "character_cqi:8", true, false },
	{ "set_region_abandoned", "r_a" },
	{ "set_region_abandoned", "r_b" },
}

local function machine(multiplayer, local_faction)
	local m = Mock.new({ multiplayer = multiplayer, local_faction = local_faction, turn = 20, factions = WORLD })
	local env = Scenario.load(m, { "pretender_crash_stopgap.lua" })
	return m, env
end

local function fire(m, event, key)
	local f = m.cm:model():world():faction_by_key(key)
	m.fire(event, { faction = function() return f end })
end

local function started(multiplayer)
	local m, env = machine(multiplayer)
	env.Add_Stopgap_Listeners()
	return m
end

test("STOP-1 MP: at a human turn start the kills are queued, then the regions are abandoned", function()
	local m = started(true)
	fire(m, "FactionTurnStart", "mk_fact_france")
	eq_log(m.log, QUEUED)
end)

test("STOP-1 MP: nothing is killed at start-up", function()
	eq_log(started(true).log, {})
end)

test("STOP-1 MP: nothing is killed at the separatist faction's own turn start", function()
	local m = started(true)
	fire(m, "FactionTurnStart", "mk_fact_separatists_cumans")
	eq_log(m.log, {})
end)

test("STOP-1 MP: nothing is killed at a human turn end", function()
	local m = started(true)
	fire(m, "FactionTurnEnd", "mk_fact_france")
	eq_log(m.log, {})
end)

test("STOP-1 MP: both machines make the same calls in the same order", function()
	local function run(local_faction)
		local m, env = machine(true, local_faction)
		env.Add_Stopgap_Listeners()
		fire(m, "FactionTurnStart", "mk_fact_separatists_cumans")
		fire(m, "FactionTurnEnd", "mk_fact_france")
		fire(m, "FactionTurnStart", "mk_fact_hungary")
		return m
	end
	local a, b = run("mk_fact_france"), run("mk_fact_hungary")
	eq_log(a.log, b.log)
	eq_log(a.draws, b.draws)
end)

test("STOP-1 SP: the kill stays unqueued at start-up", function()
	eq_log(started(false).log, UNQUEUED)
end)

test("STOP-1 SP: the human's turn start, turn end and the separatist's own turn start each still run the check", function()
	for _, case in ipairs({ { "FactionTurnStart", "mk_fact_france" }, { "FactionTurnEnd", "mk_fact_france" }, { "FactionTurnStart", "mk_fact_separatists_cumans" } }) do
		local m, env = machine(false)
		env.Add_Stopgap_Listeners()
		local at_start = #m.log
		fire(m, case[1], case[2])
		eq_log({ unpack(m.log, at_start + 1) }, UNQUEUED)
	end
end)

test("STOP-1: a separatist faction with no regions or armies is left alone", function()
	local empty = {}
	for i, f in ipairs(WORLD) do empty[i] = { name = f.name, human = f.human } end
	local m = Mock.new({ multiplayer = false, turn = 20, factions = empty })
	local env = Scenario.load(m, { "pretender_crash_stopgap.lua" })
	env.Add_Stopgap_Listeners()
	fire(m, "FactionTurnStart", "mk_fact_france")
	eq_log(m.log, {})
end)

-- 1212's check was "< 0", never true: the regions now go to the parent faction while it holds a region.
test("STOP-2: a separatist's regions go to the parent faction when it holds a region, else are abandoned, in SP and MP", function()
	local cases = {
		{ parent = { regions = { "r_parent" } }, want = { { "transfer_region_to_faction", "r_a", "mk_fact_cumans" }, { "transfer_region_to_faction", "r_b", "mk_fact_cumans" } } },
		{ parent = { forces = { { cqi = 90 } } }, want = { { "set_region_abandoned", "r_a" }, { "set_region_abandoned", "r_b" } } }, -- armies only: maybe a horde
	}
	for _, case in ipairs(cases) do
		local parent = case.parent
		for _, multiplayer in ipairs({ false, true }) do
			local world = {}
			for i, f in ipairs(WORLD) do world[i] = f end
			world[6] = { name = "mk_fact_cumans", regions = parent.regions, forces = parent.forces }
			local m = Mock.new({ multiplayer = multiplayer, turn = 20, factions = world })
			local env = Scenario.load(m, { "pretender_crash_stopgap.lua" })
			env.Add_Stopgap_Listeners()
			m.log = {} -- SP checks at start-up too, and the mock does not move regions
			fire(m, "FactionTurnStart", "mk_fact_france")
			local regions = {}
			for _, e in ipairs(m.log) do
				if e[1] == "transfer_region_to_faction" or e[1] == "set_region_abandoned" then table.insert(regions, e) end
			end
			eq(regions, case.want)
		end
	end
end)
