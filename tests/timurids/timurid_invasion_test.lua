-- TIM-1 (R1): Timurid invasion spawn coordinates must not depend on machine-local math.random.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local SCRIPTS = { "timurids/timurid_lists.lua", "timurids/timurid_invasion.lua" }

local function spawn_invasion(model_seed, math_seed)
	local m = Mock.new({ seed = model_seed, turn = 337 })
	local env = Scenario.load(m, SCRIPTS, { math_seed = math_seed })
	for i = 1, 5 do
		env.SpawnTimuridArmyInZone(env.TIMURIDS_KEY, env.TIMURID_INVASION_ARMY, "att_reg_scythia_sarai", env.TIMURID_SPAWN_ZONE)
	end
	return m, env
end

test("spawn coordinates are identical on machines with different math.random streams", function()
	local host = spawn_invasion(42, 1)
	local client = spawn_invasion(42, 999)
	eq_log(client.log, host.log)
	eq_log(client.draws, host.draws)
end)

test("spawn coordinates come from the synced model RNG", function()
	local host = spawn_invasion(42, 1)
	ok(#host.draws > 0, "no model RNG draws: coordinates are not synced")
	for _, e in ipairs(host.log) do ok(e[1] ~= "script_error", "random_number rejected its bounds") end
end)

test("spawn coordinates stay inside the spawn zone, ends included", function()
	local xs, ys = {}, {}
	for seed = 1, 60 do
		local m, env = spawn_invasion(seed, 1)
		local zone = env.TIMURID_SPAWN_ZONE
		for _, entry in ipairs(m.log) do
			if entry[1] == "create_force" then
				local x, y = entry[5], entry[6]
				ok(x >= zone.x1 and x <= zone.x2, "x out of zone: " .. tostring(x))
				ok(y >= zone.y2 and y <= zone.y1, "y out of zone: " .. tostring(y))
				xs[x] = true
				ys[y] = true
			end
		end
	end
	ok(xs[920] and xs[931], "x range ends never produced")
	ok(ys[324] and ys[352], "y range ends never produced")
end)
