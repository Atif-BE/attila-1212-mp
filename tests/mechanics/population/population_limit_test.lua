-- S-006: 1212 25.11.26's settlement limit (POPULATION_REGION_LIMIT, Enforce_Population_Limit_Region), taken over
-- our MP Population copy (notes/mechanics/population/mechanics_population.md, POP-11).

local P = require("lib/population_machine")

local OVER = { 600000, 600000, 400000, 300000, 100000 }
local OVER_MANPOWER = { 100000, 100000, 100000, 75000, 25000 }

local function faction_context(env, key)
	local faction = env.cm:model():world():faction_by_key(key)
	return { faction = function() return faction end }
end

local function copy(t)
	local out = {}
	for i, v in ipairs(t) do out[i] = v end
	return out
end

local function over_limit(opts)
	local m, env = P.machine(opts)
	env.Add_Population_Listeners()
	env.POPULATION_REGIONS_POPULATIONS[P.REGIONS[1]] = copy(OVER)
	env.POPULATION_REGIONS_MANPOWER[P.REGIONS[1]] = copy(OVER_MANPOWER)
	m.log = {}
	return m, env
end

local function total(t)
	return t[1] + t[2] + t[3] + t[4] + t[5]
end

test("S-006: a region above the population limit is scaled down to the same numbers on two machines when growth runs", function()
	local function run(local_faction)
		local m, env = over_limit({ local_faction = local_faction })
		m.fire("FactionTurnStart", faction_context(env, P.HOST))
		return m, env
	end
	local hm, henv = run(P.HOST)
	local cm_, cenv = run(P.CLIENT)
	local pops = henv.POPULATION_REGIONS_POPULATIONS[P.REGIONS[1]]
	eq(total(pops), henv.POPULATION_REGION_LIMIT)
	for i = 1, 5 do
		ok(pops[i] < OVER[i], "class " .. i .. " was scaled down")
		ok(henv.POPULATION_REGIONS_MANPOWER[P.REGIONS[1]][i] <= pops[i], "class " .. i .. " manpower within its population")
	end
	eq(P.state(cenv), P.state(henv))
	eq_log(cm_.log, hm.log)
	eq_log(cm_.draws, hm.draws)
end)

test("S-006: every class and its manpower shrink by the same share, and the rounding goes to the largest class", function()
	local _, env = over_limit()
	env.Enforce_Population_Limit_Region(P.REGIONS[1])
	eq(env.POPULATION_REGIONS_POPULATIONS[P.REGIONS[1]], { 300001, 300000, 200000, 150000, 50000 })
	eq(env.POPULATION_REGIONS_MANPOWER[P.REGIONS[1]], { 50000, 50000, 50000, 37500, 12500 })
end)

test("S-006: a population change that would pass the limit is held to it", function()
	local _, env = over_limit()
	env.Enforce_Population_Limit_Region(P.REGIONS[1])
	env.Change_Population_Region(P.REGIONS[1], 3, 5000)
	eq(total(env.POPULATION_REGIONS_POPULATIONS[P.REGIONS[1]]), env.POPULATION_REGION_LIMIT)
end)

test("S-006: a region under the limit is left alone", function()
	local m, env = P.machine()
	env.Add_Population_Listeners()
	local before = copy(env.POPULATION_REGIONS_POPULATIONS[P.REGIONS[1]])
	env.Enforce_Population_Limit_Region(P.REGIONS[1])
	eq(env.POPULATION_REGIONS_POPULATIONS[P.REGIONS[1]], before)
end)

test("SP: growth above the limit ends as in 1212 25.11.26", function()
	local om, oenv = over_limit({ multiplayer = false, original = true })
	local m, env = over_limit({ multiplayer = false })
	om.fire("FactionTurnStart", faction_context(oenv, P.HOST))
	m.fire("FactionTurnStart", faction_context(env, P.HOST))
	eq_log(m.log, om.log)
	eq(P.state(env), P.state(oenv))
end)
