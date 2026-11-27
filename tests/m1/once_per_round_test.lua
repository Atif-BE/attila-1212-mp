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

-- COM-2: upstream's old-age check of every character (Check_All_Character_Ages).
-- Everyone except 21 (too young) and 22 (already at level 3) is due a level.
local AGED = {
	{ name = "p1", human = true, character_details = { { cqi = 11, age = 46 }, { cqi = 12, age = 61, traits = { mk_trait_old = 1 } }, { cqi = 13, age = 80 } } },
	{ name = "p2", human = true, character_details = { { cqi = 21, age = 30 }, { cqi = 22, age = 76, traits = { mk_trait_old = 3 } } } },
	{ name = "ai", character_details = { { cqi = 31, age = 59 }, { cqi = 32, age = 90 } } },
}
local AGE_SEED = 3

-- rounds[r] = the factions whose turns start in round 19 + r.
local function aged(opts, rounds, factions)
	local m = Mock.new({ multiplayer = opts.multiplayer, local_faction = opts.local_faction, new_game = opts.new_game,
		seed = AGE_SEED, turn = 20, factions = factions or AGED })
	local env = Scenario.load(m, { "common/mk1212_common.lua" }, { original = opts.original })
	env.Religion_Check = function() end
	env.Add_MK1212_Common_Listeners()
	for r, keys in ipairs(rounds) do
		m.set_turn(19 + r)
		turn_starts(m, keys)
	end
	return m
end

local function traits_added(m)
	local n = 0
	for _, e in ipairs(m.log) do
		if e[1] == "force_add_trait" and e[3] == "mk_trait_old" then n = n + 1 end
	end
	return n
end

test("Given a turn with characters due an age level, when two humans start their turns, then old age is checked once per round and the draws are equal on both machines", function()
	local both = { { "p1", "p2", "ai" }, { "p1", "p2", "ai" } }
	local host = aged({ multiplayer = true, local_faction = "p1" }, both)
	local client = aged({ multiplayer = true, local_faction = "p2" }, both)
	eq_log(host.log, client.log)
	eq_log(host.draws, client.draws)
	local one_human = aged({ multiplayer = true, local_faction = "p1" }, { { "p1", "ai" }, { "p1", "ai" } })
	eq_log(host.draws, one_human.draws)
	eq_log(host.log, one_human.log)
	local one_round = aged({ multiplayer = true, local_faction = "p1" }, { { "p1", "p2", "ai" } })
	ok(#one_round.draws > 0, "no age roll in the first round")
	ok(#host.draws > #one_round.draws, "the second round did not check again")
	ok(traits_added(host) > 0, "no old-age trait added (pick another AGE_SEED)")
end)

test("COM-2 SP: old age matches the new original/ on a new game and at the human's turn starts", function()
	local one = { AGED[1], { name = "p2", character_details = AGED[2].character_details }, AGED[3] }
	local rounds = { { "p1", "p2", "ai" }, { "p1", "p2", "ai" } }
	local m = aged({ new_game = true }, rounds, one)
	local base = aged({ new_game = true, original = true }, rounds, one)
	eq_log(m.log, base.log)
	eq_log(m.draws, base.draws)
	ok(traits_added(m) > 0, "no old-age trait added")
end)

test("COM-2 MP: the once-per-round guard survives a save and load", function()
	local m = aged({ multiplayer = true }, { { "p1" } })
	ok(#m.draws > 0, "no age roll at p1's turn start")
	m.save()
	local m2 = aged({ multiplayer = true }, {})
	m2.saved = m.saved
	m2.load()
	turn_starts(m2, { "p2" })
	eq(#m2.draws, 0)
end)

test("COM-2 MP: a plain 1212 save made after the round's age check does not check again that round", function()
	local m = aged({ multiplayer = true }, {})
	m.saved = { LAST_AGE_CHECK_TURN = 20 }
	m.load()
	turn_starts(m, { "p2" })
	eq(#m.draws, 0)
	m.set_turn(21)
	turn_starts(m, { "p1" })
	ok(#m.draws > 0, "the next round did not check")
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
	env.Pope_Succession = function() end
	for _, key in ipairs(humans) do
		local f = m.cm:model():world():faction_by_key(key)
		env.FactionTurnStart_Pope({ faction = function() return f end })
	end
	return #m.draws
end

test("POPE-2 MP: one Pope replacement roll per round, not one per human", function()
	eq(pope_rolls(true, { "mk_fact_france", "mk_fact_england" }), 1)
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
