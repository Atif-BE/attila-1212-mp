-- TIM-1 (R1): Timurid invasion spawn coordinates must not depend on machine-local math.random.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local SCRIPTS = { "timurids/timurid_lists.lua", "timurids/timurid_invasion.lua" }

local function spawn_invasion(model_seed, math_seed)
	local m = Mock.new({ seed = model_seed, turn = 337, factions = { { name = "mk_fact_timurids" } } })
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

-- TIM-4: as MONG-6. Vanilla create_force finds the new army by its tile, and the tile is part of the army id, so a
-- spawn must not land on a tile used by another spawn this turn or holding one of the faction's armies.
local SMALL_ZONE = { x1 = 1, x2 = 3, y1 = 3, y2 = 1 }

local function tiles(m)
	local out = {}
	for _, e in ipairs(m.log) do
		if e[1] == "create_force" then table.insert(out, { x = e[5], y = e[6], id = e[7] }) end
	end
	return out
end

test("TIM-4: spawns in one turn never share a tile or an id", function()
	for seed = 1, 20 do
		local m = Mock.new({ seed = seed, turn = 337, factions = { { name = "mk_fact_timurids" } } })
		local env = Scenario.load(m, SCRIPTS)
		for i = 1, 3 do env.SpawnTimuridArmyInZone(env.TIMURIDS_KEY, "u", "reg", SMALL_ZONE) end
		local seen_tiles, seen_ids = {}, {}
		for _, t in ipairs(tiles(m)) do
			ok(not seen_tiles[t.x .. "," .. t.y], "seed " .. seed .. ": two spawns on tile " .. t.x .. "," .. t.y)
			ok(not seen_ids[t.id], "seed " .. seed .. ": repeated id " .. t.id)
			seen_tiles[t.x .. "," .. t.y] = true
			seen_ids[t.id] = true
		end
	end
end)

test("TIM-4: a spawn avoids a tile where the faction already has an army", function()
	for seed = 1, 20 do
		local m = Mock.new({ seed = seed, turn = 337, factions = { { name = "mk_fact_timurids", forces = { { cqi = 7, x = 1, y = 1 } } } } })
		local env = Scenario.load(m, SCRIPTS)
		env.SpawnTimuridArmyInZone(env.TIMURIDS_KEY, "u", "reg", { x1 = 1, x2 = 2, y1 = 1, y2 = 1 })
		local t = tiles(m)[1]
		ok(not (t.x == 1 and t.y == 1), "seed " .. seed .. ": spawned on the existing army's tile")
	end
end)

test("TIM-4: a spawn for a faction missing from the world still reaches create_force, as before", function()
	local m = Mock.new({ seed = 3, turn = 337, factions = {}, missing_factions = { "mk_fact_timurids" } })
	local env = Scenario.load(m, SCRIPTS)
	env.SpawnTimuridArmyInZone(env.TIMURIDS_KEY, "u", "reg", SMALL_ZONE)
	eq(#tiles(m), 1)
end)

test("TIM-4: a new turn can use last turn's tiles again", function()
	local m = Mock.new({ seed = 3, turn = 337, factions = { { name = "mk_fact_timurids" } } })
	local env = Scenario.load(m, SCRIPTS)
	local one = { x1 = 1, x2 = 1, y1 = 1, y2 = 1 }
	env.SpawnTimuridArmyInZone(env.TIMURIDS_KEY, "u", "reg", one)
	m.set_turn(338)
	env.SpawnTimuridArmyInZone(env.TIMURIDS_KEY, "u", "reg", one)
	local t = tiles(m)
	eq({ t[1].x, t[1].y, t[2].x, t[2].y }, { 1, 1, 1, 1 })
	ok(t[1].id ~= t[2].id, "ids repeat across turns")
end)

test("TIM-4: spawns that collide are identical on machines with different math.random streams", function()
	local function run(math_seed)
		local m = Mock.new({ seed = 5, turn = 337, factions = { { name = "mk_fact_timurids" } } })
		local env = Scenario.load(m, SCRIPTS, { math_seed = math_seed })
		for i = 1, 6 do env.SpawnTimuridArmyInZone(env.TIMURIDS_KEY, "u", "reg", SMALL_ZONE) end
		return m
	end
	local a, b = run(1), run(77)
	eq_log(a.log, b.log)
	eq_log(a.draws, b.draws)
end)
