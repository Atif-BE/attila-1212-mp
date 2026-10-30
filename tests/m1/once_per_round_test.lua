-- COM-2 / POPE-2 / MONG-4 / TIM-3 (M1): checks that 1212 runs "on the human's turn start" must run
-- once per round in MP, not once per human (two humans doubled them). SP is unchanged.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local TWO_HUMANS = {
	{ name = "mk_fact_france", human = true, religion = "att_rel_chr_catholic", leader_cqi = 1 },
	{ name = "mk_fact_england", human = true, religion = "att_rel_chr_catholic", leader_cqi = 2 },
	{ name = "mk_fact_papacy", religion = "att_rel_chr_catholic", leader_cqi = 3, regions = { "r_rome" } },
}

local function turn_starts(m, keys)
	for _, key in ipairs(keys) do
		local f = m.cm:model():world():faction_by_key(key)
		m.fire("FactionTurnStart", { faction = function() return f end })
	end
end

-- COM-2: old-age check of every faction leader.
local function age_checks(multiplayer, factions, humans)
	local m = Mock.new({ multiplayer = multiplayer, turn = 20, factions = factions })
	local env = Scenario.load(m, { "common/mk1212_common.lua" })
	env.Religion_Check = function() end
	local checks = 0
	env.Check_Character_Age = function() checks = checks + 1 end
	env.Add_MK1212_Common_Listeners()
	turn_starts(m, humans)
	return checks
end

test("COM-2 MP: faction leader age checks run once per round with two humans", function()
	eq(age_checks(true, TWO_HUMANS, { "mk_fact_france", "mk_fact_england" }), 3)
end)

test("COM-2 SP: one human, one check per round as before", function()
	local one = { TWO_HUMANS[1], { name = "mk_fact_england", leader_cqi = 2 }, TWO_HUMANS[3] }
	eq(age_checks(false, one, { "mk_fact_france" }), 3)
end)

test("COM-2 MP: the once-per-round guard survives a save and load", function()
	local m = Mock.new({ multiplayer = true, turn = 20, factions = TWO_HUMANS })
	local env = Scenario.load(m, { "common/mk1212_common.lua" })
	env.Religion_Check = function() end
	local checks = 0
	env.Check_Character_Age = function() checks = checks + 1 end
	env.Add_MK1212_Common_Listeners()
	turn_starts(m, { "mk_fact_france" })
	m.save()
	local saved = m.saved
	local m2 = Mock.new({ multiplayer = true, turn = 20, factions = TWO_HUMANS })
	local env2 = Scenario.load(m2, { "common/mk1212_common.lua" })
	env2.Religion_Check = function() end
	env2.Check_Character_Age = function() checks = checks + 1 end
	env2.Add_MK1212_Common_Listeners()
	m2.saved = saved
	m2.load()
	turn_starts(m2, { "mk_fact_england" })
	eq(checks, 3)
end)

-- POPE-2: random Pope replacement roll.
local function pope_rolls(multiplayer, humans)
	local m = Mock.new({ multiplayer = multiplayer, turn = 30, factions = TWO_HUMANS })
	m.cm.make_region_visible_in_shroud = function() end
	local env = Scenario.load(m, { "common/mk1212_common.lua", "mechanics/pope/mechanics_pope.lua" }, { modules = {
		["mechanics/pope/mechanics_pope_crusades"] = function() end,
		["mechanics/pope/mechanics_pope_ui"] = function() end,
	} })
	env.FactionIsAlive = function() return true end
	env.NextPope = function() return nil end
	env.LAST_POPE = 0
	env.MAX_YEARS_YEARS_IN_OFFICE = 1000 -- tiny replacement chance, so a success never hides the next roll
	env.Pope_Changeover_Automatic = function() end
	for _, key in ipairs(humans) do
		local f = m.cm:model():world():faction_by_key(key)
		env.FactionTurnStart_Pope({ faction = function() return f end })
	end
	return #m.draws
end

test("POPE-2 MP: no Pope replacement roll at all (succession is off in MP, POPE-6)", function()
	eq(pope_rolls(true, { "mk_fact_france", "mk_fact_england" }), 0)
end)

test("POPE-2 SP: one roll per round as before", function()
	eq(pope_rolls(false, { "mk_fact_france" }), 1)
end)

-- MONG-4 / TIM-3: the precursor incident goes to the first human holding a target region, once.
local function precursor(script_paths, handler, turn_key, incident, humans_hold, human_jochi)
	local factions = {
		{ name = "p1", human = true, regions = { "r_target" } },
		{ name = "p2", human = true },
		{ name = "mk_fact_ilkhanate" }, { name = "mk_fact_goldenhorde", human = human_jochi }, { name = "mk_fact_khwarazm" },
		{ name = "mk_fact_cumans" }, { name = "mk_fact_timurids" },
	}
	local m = Mock.new({ multiplayer = true, factions = factions })
	local env = Scenario.load(m, script_paths)
	env.REGIONS_ILKHANATE = { "r_target" }
	env.REGIONS_GOLDEN_HORDE = {}
	env.HUMAN_FACTIONS = { 101, 102 }
	local turn = env[turn_key]
	m.cm.model = nil -- keep the engine model
	local model = m.model
	local old = model.turn_number
	model.turn_number = function() return turn end
	for _, key in ipairs(humans_hold) do
		local f = m.cm:model():world():faction_by_key(key)
		env[handler]({ faction = function() return f end })
	end
	model.turn_number = old
	local n = 0
	for _, e in ipairs(m.log) do
		if e[1] == "trigger_incident" and e[3] == incident then n = n + 1 end
	end
	return n
end

test("MONG-4 MP: the Mongol precursor incident is issued once, not once per human", function()
	eq(precursor({ "common/mk1212_common.lua", "mongols/mongol_lists.lua", "mongols/mongol_invasion.lua" }, "FactionTurnStart_Mongols",
		"MONGOL_PRECURSOR_INCIDENT_TURN", "mk_incident_mongol_invasion_precursor", { "p1", "p2" }), 1)
end)

test("TIM-3 MP: the Timurid precursor incident is issued once, not once per human", function()
	eq(precursor({ "common/mk1212_common.lua", "timurids/timurid_lists.lua", "timurids/timurid_invasion.lua" }, "FactionTurnStart_Timurid_Preservation",
		"TIMURID_PRECURSOR_INCIDENT_TURN", "mk_incident_timurid_invasion_precursor", { "p1", "p2" }), 1)
end)

test("MONG-4 MP: a human Golden Horde taking its turn first does not use up the check", function()
	eq(precursor({ "common/mk1212_common.lua", "mongols/mongol_lists.lua", "mongols/mongol_invasion.lua" }, "FactionTurnStart_Mongols",
		"MONGOL_PRECURSOR_INCIDENT_TURN", "mk_incident_mongol_invasion_precursor", { "mk_fact_goldenhorde", "p1" }, true), 1)
end)
