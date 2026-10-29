-- MONG-1 (R1): Mongol invasion spawn coordinates must not depend on machine-local math.random.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local SCRIPTS = { "mongols/mongol_lists.lua", "mongols/mongol_invasion.lua" }

-- One MP machine: same synced model seed, its own math.random stream.
local function spawn_invasion(math_seed)
	local m = Mock.new({ seed = 42, turn = 15 })
	local env = Scenario.load(m, SCRIPTS, { math_seed = math_seed })
	env.ApplyMongolInvasionBundle = function() end
	for i = 1, 5 do
		env.SpawnMongolArmyInZone(env.JOCHI_KEY, env.GOLDEN_HORDE_INVASION_ARMY, "att_reg_scythia_sarai", env.GOLDEN_HORDE_SPAWN_ZONE)
		env.SpawnMongolArmyInZone(env.TOLUI_KEY, env.ILKHANATE_INVASION_ARMY, "att_reg_transcaspia_dahistan", env.ILKHANATE_SPAWN_ZONE)
	end
	return m, env
end

test("spawn coordinates are identical on machines with different math.random streams", function()
	local host = spawn_invasion(1)
	local client = spawn_invasion(999)
	eq_log(client.log, host.log)
	eq_log(client.draws, host.draws)
end)

test("spawn coordinates come from the synced model RNG", function()
	local host = spawn_invasion(1)
	ok(#host.draws > 0, "no model RNG draws: coordinates are not synced")
	for _, e in ipairs(host.log) do ok(e[1] ~= "script_error", "random_number rejected its bounds") end
end)

test("spawn coordinates stay inside each spawn zone, ends included", function()
	local seen = {}
	for seed = 1, 60 do
		local m = Mock.new({ seed = seed, turn = 15 })
		local env = Scenario.load(m, SCRIPTS)
		env.ApplyMongolInvasionBundle = function() end
		for _, case in ipairs({
			{ env.JOCHI_KEY, env.GOLDEN_HORDE_SPAWN_ZONE },
			{ env.TOLUI_KEY, env.ILKHANATE_SPAWN_ZONE },
		}) do
			local zone = case[2]
			env.SpawnMongolArmyInZone(case[1], "u", "reg", zone)
			local entry = m.log[#m.log]
			local x, y = entry[5], entry[6]
			ok(x >= zone.x1 and x <= zone.x2, "x out of zone: " .. tostring(x))
			ok(y >= zone.y2 and y <= zone.y1, "y out of zone: " .. tostring(y))
			seen[case[1] .. ":x" .. x] = true
			seen[case[1] .. ":y" .. y] = true
		end
	end
	ok(seen["mk_fact_goldenhorde:x895"] and seen["mk_fact_goldenhorde:x901"], "x range ends never produced")
	ok(seen["mk_fact_goldenhorde:y460"] and seen["mk_fact_goldenhorde:y489"], "y range ends never produced")
end)
