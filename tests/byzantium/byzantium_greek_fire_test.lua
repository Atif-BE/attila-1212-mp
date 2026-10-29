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
