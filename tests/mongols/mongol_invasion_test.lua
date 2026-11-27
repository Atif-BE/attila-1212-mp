-- MONG-1 (R1): Mongol invasion spawn coordinates must not depend on machine-local math.random.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local SCRIPTS = { "mongols/mongol_lists.lua", "mongols/mongol_invasion.lua" }
local MONGOLS = { { name = "mk_fact_goldenhorde" }, { name = "mk_fact_ilkhanate" } }

-- One MP machine: same synced model seed, its own math.random stream.
local function spawn_invasion(math_seed)
	local m = Mock.new({ seed = 42, turn = 15, factions = MONGOLS })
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
		local m = Mock.new({ seed = seed, turn = 15, factions = MONGOLS })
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

-- MONG-6: vanilla create_force finds the new army by its tile (force_created), and the tile is part of the army id.
-- Two spawns on one tile in a turn, or a spawn on a tile where the faction already has an army, give the bundle to the
-- wrong army and repeat the id. A taken tile is rolled again (synced RNG), so this stays the same on every PC.
local SMALL_ZONE = { x1 = 1, x2 = 3, y1 = 3, y2 = 1 }

local function tiles(m)
	local out = {}
	for _, e in ipairs(m.log) do
		if e[1] == "create_force" then table.insert(out, { x = e[5], y = e[6], id = e[7] }) end
	end
	return out
end

test("MONG-6: spawns in one turn never share a tile or an id", function()
	for seed = 1, 20 do
		local m = Mock.new({ seed = seed, turn = 15, factions = MONGOLS })
		local env = Scenario.load(m, SCRIPTS)
		env.ApplyMongolInvasionBundle = function() end
		for i = 1, 3 do env.SpawnMongolArmyInZone(env.JOCHI_KEY, "u", "reg", SMALL_ZONE) end
		local seen_tiles, seen_ids = {}, {}
		for _, t in ipairs(tiles(m)) do
			ok(not seen_tiles[t.x .. "," .. t.y], "seed " .. seed .. ": two spawns on tile " .. t.x .. "," .. t.y)
			ok(not seen_ids[t.id], "seed " .. seed .. ": repeated id " .. t.id)
			seen_tiles[t.x .. "," .. t.y] = true
			seen_ids[t.id] = true
		end
	end
end)

test("MONG-6: a spawn avoids a tile where the faction already has an army", function()
	for seed = 1, 20 do
		local m = Mock.new({ seed = seed, turn = 15, factions = {
			{ name = "mk_fact_goldenhorde", forces = { { cqi = 7, x = 1, y = 1 } } },
			{ name = "mk_fact_ilkhanate" },
		} })
		local env = Scenario.load(m, SCRIPTS)
		env.ApplyMongolInvasionBundle = function() end
		env.SpawnMongolArmyInZone(env.JOCHI_KEY, "u", "reg", { x1 = 1, x2 = 2, y1 = 1, y2 = 1 })
		local t = tiles(m)[1]
		ok(not (t.x == 1 and t.y == 1), "seed " .. seed .. ": spawned on the existing army's tile")
	end
end)

test("MONG-6: a spawn for a faction missing from the world still reaches create_force, as before", function()
	local m = Mock.new({ seed = 3, turn = 15, factions = {}, missing_factions = { "mk_fact_goldenhorde" } })
	local env = Scenario.load(m, SCRIPTS)
	env.ApplyMongolInvasionBundle = function() end
	env.SpawnMongolArmyInZone(env.JOCHI_KEY, "u", "reg", SMALL_ZONE)
	eq(#tiles(m), 1)
end)

test("MONG-6: a new turn can use last turn's tiles again", function()
	local m = Mock.new({ seed = 3, turn = 15, factions = MONGOLS })
	local env = Scenario.load(m, SCRIPTS)
	env.ApplyMongolInvasionBundle = function() end
	local one = { x1 = 1, x2 = 1, y1 = 1, y2 = 1 }
	env.SpawnMongolArmyInZone(env.JOCHI_KEY, "u", "reg", one)
	m.set_turn(16)
	env.SpawnMongolArmyInZone(env.JOCHI_KEY, "u", "reg", one)
	local t = tiles(m)
	eq({ t[1].x, t[1].y, t[2].x, t[2].y }, { 1, 1, 1, 1 })
	ok(t[1].id ~= t[2].id, "ids repeat across turns")
end)

test("MONG-6: spawns that collide are identical on machines with different math.random streams", function()
	local function run(math_seed)
		local m = Mock.new({ seed = 5, turn = 15, factions = MONGOLS })
		local env = Scenario.load(m, SCRIPTS, { math_seed = math_seed })
		env.ApplyMongolInvasionBundle = function() end
		for i = 1, 6 do env.SpawnMongolArmyInZone(env.JOCHI_KEY, "u", "reg", SMALL_ZONE) end
		return m
	end
	local a, b = run(1), run(77)
	eq_log(a.log, b.log)
	eq_log(a.draws, b.draws)
end)

-- MONG-5 / MONG-7 (1212 25.11.26): the Ilkhanate, not the Golden Horde, declares on Khwarazm, and the invasion
-- start plays 1212's new cutscene once.
local START_FACTIONS = {
	{ name = "p1", human = true, regions = { "r_p1" } },
	{ name = "p2", human = true, regions = { "r_p2" } },
	{ name = "mk_fact_goldenhorde" }, { name = "mk_fact_ilkhanate" }, { name = "mk_fact_khwarazm" }, { name = "mk_fact_cumans" },
}

local function start_machine(multiplayer, local_faction, math_seed)
	local factions = START_FACTIONS
	if not multiplayer then factions = { START_FACTIONS[1], { name = "p2", regions = { "r_p2" } }, START_FACTIONS[3], START_FACTIONS[4], START_FACTIONS[5], START_FACTIONS[6] } end
	local m = Mock.new({ multiplayer = multiplayer, local_faction = local_faction, seed = 9, turn = 1, factions = factions })
	local env = Scenario.load(m, { "common/mk1212_common.lua", "mongols/mongol_lists.lua", "mongols/mongol_invasion.lua" }, { math_seed = math_seed })
	env.HUMAN_FACTIONS = multiplayer and { 101, 102 } or { 101 }
	env.REGIONS_ILKHANATE = { "r_p1" }
	env.REGIONS_GOLDEN_HORDE = { "r_p2" }
	env.ApplyMongolInvasionBundle = function() end
	local cutscenes = {}
	env.Cutscene_Play = function(name) table.insert(cutscenes, name) end
	env.Add_Mongol_Invasion_Listeners()
	return m, env, cutscenes
end

local function round(m, keys)
	for _, key in ipairs(keys) do
		local f = m.cm:model():world():faction_by_key(key)
		m.fire("FactionTurnStart", { faction = function() return f end })
	end
end

local function wars(log)
	local out = {}
	for _, e in ipairs(log) do
		if e[1] == "force_declare_war" then table.insert(out, { e[2], e[3] }) end
	end
	return out
end

local ROUND = { "p1", "p2", "mk_fact_goldenhorde", "mk_fact_ilkhanate", "mk_fact_khwarazm", "mk_fact_cumans" }

test("MONG-5: given the Mongol invasion starts, when its war is declared, then the Ilkhanate declares on Khwarazm in SP and MP alike", function()
	for _, multiplayer in ipairs({ false, true }) do
		local m = start_machine(multiplayer, "p1")
		round(m, ROUND)
		eq(wars(m.log), { { "mk_fact_goldenhorde", "mk_fact_cumans" }, { "mk_fact_ilkhanate", "mk_fact_khwarazm" } })
	end
end)

test("MONG-7 MP: given the invasion start, when it fires, then Cutscene_Play is called once and both machines' logs are equal", function()
	local function run(local_faction, math_seed)
		local m, env, cutscenes = start_machine(true, local_faction, math_seed)
		for turn = 1, env.MONGOL_INVASION_TURN + 1 do
			m.set_turn(turn)
			round(m, ROUND)
		end
		return m, cutscenes
	end
	local a, cut_a = run("p1", 1)
	local b, cut_b = run("p2", 999)
	eq(cut_a, { "mk1212_mongol_invasion" })
	eq(cut_b, { "mk1212_mongol_invasion" })
	eq_log(a.log, b.log)
	eq_log(a.draws, b.draws)
end)

test("MONG-7: the invasion cutscene is not played again after a save and load", function()
	local m, env = start_machine(true, "p1")
	m.set_turn(env.MONGOL_INVASION_TURN)
	round(m, ROUND)
	m.save()
	local m2, env2, cutscenes = start_machine(true, "p1")
	m2.saved = m.saved
	m2.load()
	m2.set_turn(env2.MONGOL_INVASION_TURN)
	round(m2, ROUND)
	eq(cutscenes, {})
end)
