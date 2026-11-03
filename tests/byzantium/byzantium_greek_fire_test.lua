-- GF-1 (R1): Greek fire explosion damage must come from the synced model RNG, not math.random.
-- Latent today (the explosion dilemma is never issued, see the note), fixed so it cannot desync
-- if that is ever repaired.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local function explode(math_seed)
	local m = Mock.new({ seed = 5, factions = { {
		name = "mk_fact_byzantium",
		regions = { "att_reg_thracia_constantinopolis" },
		buildings = { att_reg_thracia_constantinopolis = {
			{ name = "mk_bld_castle_3", health = 100 },
			{ name = "mk_bld_city_2", health = 30 },
			{ name = "mk_bld_port_1", health = 100 },
			{ name = "mk_bld_farm_1", health = 100 },
		} },
	} } })
	local env = Scenario.load(m, { "byzantium/byzantium_greek_fire.lua" }, { math_seed = math_seed })
	env.CONSTANTINOPLE_KEY = env.CONSTANTINOPLE_KEY or "att_reg_thracia_constantinopolis"
	env.DillemaOrIncidentStarted_Byzantium_Greek_Fire({ string = "mk_dilemma_byzantium_greek_fire_explosion" })
	return m
end

test("explosion damage is identical on machines with different math.random streams", function()
	local a, b = explode(1), explode(999)
	eq_log(a.log, b.log)
	eq_log(a.draws, b.draws)
end)

test("explosion damage stays 10-40 points below current health, never below 0; ports are destroyed", function()
	for seed = 1, 30 do
		local log = explode(seed).log
		eq(#log, 3)
		local castle, city, port = log[1][4], log[2][4], log[3][4]
		ok(castle >= 60 and castle <= 90, "castle health out of range: " .. tostring(castle))
		ok(city >= 0 and city <= 20, "city health out of range: " .. tostring(city))
		eq(port, 0)
	end
end)

-- GF-4 (L1): DillemaOrIncidentStarted fires only on the PC that shows the dilemma, so in MP the
-- damage must come from DilemmaChoiceMadeEvent, which fires on every PC.
local EXPLOSION = "mk_dilemma_byzantium_greek_fire_explosion"

local function nicaea_world(opts)
	opts.seed = 5
	opts.factions = {
		{ name = "mk_fact_nicaea", human = true, regions = { "att_reg_thracia_constantinopolis" },
			buildings = { att_reg_thracia_constantinopolis = {
				{ name = "mk_bld_castle_3", health = 100 },
				{ name = "mk_bld_port_1", health = 100 },
			} } },
		{ name = "mk_fact_epirus", human = true },
	}
	return Mock.new(opts)
end

local function choose(m, choice)
	local f = m.cm:model():world():faction_by_key("mk_fact_nicaea")
	m.fire("DilemmaChoiceMadeEvent", { faction = function() return f end, dilemma = function() return EXPLOSION end, choice = function() return choice end })
end

local function damage_count(log)
	local n = 0
	for _, e in ipairs(log) do
		if e[1] == "instant_set_building_health_percent" then n = n + 1 end
	end
	return n
end

local function mp_machine(shows_dilemma, choice)
	local m = nicaea_world({ multiplayer = true, local_faction = shows_dilemma and "mk_fact_nicaea" or "mk_fact_epirus" })
	local env = Scenario.load(m, { "byzantium/byzantium_greek_fire.lua" }, { math_seed = shows_dilemma and 1 or 2 })
	env.Add_Byzantium_Greek_Fire_Listeners()
	m.log = {}
	m.draws = {}
	if shows_dilemma then m.fire("DillemaOrIncidentStarted", { string = EXPLOSION }) end
	choose(m, choice)
	return m
end

test("GF-4 MP: the PC showing the explosion dilemma and the other PC damage Constantinople identically", function()
	for _, choice in ipairs({ 0, 1 }) do
		local host, client = mp_machine(true, choice), mp_machine(false, choice)
		eq_log(host.log, client.log)
		eq_log(host.draws, client.draws)
		eq(damage_count(host.log), 2)
	end
end)

test("GF-4 MP: another dilemma's choice does no damage", function()
	local m = nicaea_world({ multiplayer = true, local_faction = "mk_fact_nicaea" })
	local env = Scenario.load(m, { "byzantium/byzantium_greek_fire.lua" })
	env.Add_Byzantium_Greek_Fire_Listeners()
	m.log = {}
	local f = m.cm:model():world():faction_by_key("mk_fact_nicaea")
	m.fire("DilemmaChoiceMadeEvent", { faction = function() return f end, dilemma = function() return "mk_dilemma_byzantium_greek_fire" end, choice = function() return 1 end })
	eq(damage_count(m.log), 0)
end)

test("GF-4 SP: the damage still lands when the dilemma starts, and not again at the choice", function()
	local m = nicaea_world({ local_faction = "mk_fact_nicaea" })
	local env = Scenario.load(m, { "byzantium/byzantium_greek_fire.lua" })
	env.Add_Byzantium_Greek_Fire_Listeners()
	m.log = {}
	m.fire("DillemaOrIncidentStarted", { string = EXPLOSION })
	eq(damage_count(m.log), 2)
	choose(m, 1)
	eq(damage_count(m.log), 2)
end)
