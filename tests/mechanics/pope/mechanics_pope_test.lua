-- POPE-6 (engine, L1-like): 1212's Pope succession kills the Papal States' leader at a human turn start.
-- In MP that kill reached one PC only (session 2026-10-30), so in MP the succession is off and the
-- first Pope stays. SP is unchanged.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local FACTIONS = {
	{ name = "mk_fact_france", human = true, religion = "att_rel_chr_catholic", leader_cqi = 1 },
	{ name = "mk_fact_england", human = true, religion = "att_rel_chr_catholic", leader_cqi = 2 },
	{ name = "mk_fact_papacy", religion = "att_rel_chr_catholic", leader_cqi = 3, regions = { "r_rome" } },
}

-- Runs the human turn starts of one round and returns the changeovers, CURRENT_POPE and the RNG draws.
local function round(opts)
	local m = Mock.new({ multiplayer = opts.multiplayer, turn = opts.turn, factions = FACTIONS })
	m.cm.make_region_visible_in_shroud = function() end
	local env = Scenario.load(m, { "common/mk1212_common.lua", "mechanics/pope/mechanics_pope.lua" }, { modules = {
		["mechanics/pope/mechanics_pope_crusades"] = function() end,
		["mechanics/pope/mechanics_pope_ui"] = function() end,
	} })
	env.FactionIsAlive = function() return true end
	if opts.no_next_pope then
		env.NextPope = function() return nil end
		env.MAX_YEARS_YEARS_IN_OFFICE = 1000
	end
	local changeovers = {}
	env.Pope_Changeover_Automatic = function() table.insert(changeovers, env.CURRENT_POPE) end
	for _, key in ipairs(opts.humans) do
		local f = m.cm:model():world():faction_by_key(key)
		env.FactionTurnStart_Pope({ faction = function() return f end })
	end
	return changeovers, env.CURRENT_POPE, #m.draws
end

local BOTH = { "mk_fact_france", "mk_fact_england" }

test("POPE-6 MP: no Pope succession at turn 10 (Honorius III's scheduled date)", function()
	local changeovers, current, draws = round({ multiplayer = true, turn = 10, humans = BOTH })
	eq(changeovers, {})
	eq(current, 1)
	eq(draws, 0)
end)

test("POPE-6 MP: the catch-up branch for a missed Pope does not run either", function()
	local changeovers, current = round({ multiplayer = true, turn = 40, humans = BOTH })
	eq(changeovers, {})
	eq(current, 1)
end)

test("POPE-6 MP: no random replacement roll once the fixed Popes run out", function()
	local changeovers, _, draws = round({ multiplayer = true, turn = 30, humans = BOTH, no_next_pope = true })
	eq(changeovers, {})
	eq(draws, 0)
end)

test("POPE-6 SP: Honorius III still takes over at turn 10", function()
	local changeovers, current = round({ multiplayer = false, turn = 10, humans = { "mk_fact_france" } })
	eq(changeovers, { 2 })
	eq(current, 2)
end)

test("POPE-6 SP: a missed Pope is still caught up", function()
	local changeovers, current = round({ multiplayer = false, turn = 40, humans = { "mk_fact_france" } })
	eq(#changeovers, 1)
	eq(changeovers[1], current)
end)

test("POPE-6 SP: the random replacement roll still happens", function()
	local _, _, draws = round({ multiplayer = false, turn = 30, humans = { "mk_fact_france" }, no_next_pope = true })
	eq(draws, 1)
end)
