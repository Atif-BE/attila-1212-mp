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

-- TIM-5 (1212 25.11.26): the invasion start plays 1212's new cutscene once.
local START_FACTIONS = {
	{ name = "p1", human = true, regions = { "r_p1" } },
	{ name = "p2", human = true, regions = { "r_p2" } },
	{ name = "mk_fact_timurids" },
}

local function start_machine(local_faction, math_seed)
	local m = Mock.new({ multiplayer = true, local_faction = local_faction, seed = 9, turn = 336, factions = START_FACTIONS })
	local env = Scenario.load(m, { "common/mk1212_common.lua", "timurids/timurid_lists.lua", "timurids/timurid_invasion.lua" }, { math_seed = math_seed })
	env.HUMAN_FACTIONS = { 101, 102 }
	env.REGIONS_ILKHANATE = { "r_p1" }
	local cutscenes = {}
	env.Cutscene_Play = function(name) table.insert(cutscenes, name) end
	env.Add_Timurid_Invasion_Listeners()
	return m, env, cutscenes
end

local function round(m)
	for _, key in ipairs({ "p1", "p2", "mk_fact_timurids" }) do
		local f = m.cm:model():world():faction_by_key(key)
		m.fire("FactionTurnStart", { faction = function() return f end })
	end
end

test("TIM-5 MP: given the invasion start, when it fires, then Cutscene_Play is called once and both machines' logs are equal", function()
	local function run(local_faction, math_seed)
		local m, env, cutscenes = start_machine(local_faction, math_seed)
		for turn = env.TIMURID_INVASION_TURN - 1, env.TIMURID_INVASION_TURN + 1 do
			m.set_turn(turn)
			round(m)
		end
		return m, cutscenes
	end
	local a, cut_a = run("p1", 1)
	local b, cut_b = run("p2", 999)
	eq(cut_a, { "mk1212_timurid_invasion" })
	eq(cut_b, { "mk1212_timurid_invasion" })
	eq_log(a.log, b.log)
	eq_log(a.draws, b.draws)
end)

test("TIM-5: the invasion cutscene is not played again after a save and load", function()
	local m, env = start_machine("p1")
	m.set_turn(env.TIMURID_INVASION_TURN)
	round(m)
	m.save()
	local m2, env2, cutscenes = start_machine("p1")
	m2.saved = m.saved
	m2.load()
	m2.set_turn(env2.TIMURID_INVASION_TURN)
	round(m2)
	eq(cutscenes, {})
end)

-- E1 (the rebels' faction object has no at_war_with or allied_with, rig 2026-11-28): the war on the Ilkhanate's owners skips regions held by the
-- rebels, as the Mongol invasion already does (1212's own bug in TimeTrigger_Timurid_Invasion, SP too).
test("E1: the Timurid war skips a region held by the rebels and declares on the others", function()
	for _, original in ipairs({ false, true }) do
		local m = Mock.new({ turn = 337, rebels_object = true, rebel_regions = { "r_rebels" },
			factions = { { name = "mk_fact_timurids" }, { name = "mk_fact_ilkhan", regions = { "r_ilkhan" } } } })
		local env = Scenario.load(m, SCRIPTS, { original = original })
		env.REGIONS_ILKHANATE = { "r_rebels", "r_ilkhan" }
		env.SetFactionsHostile = function() end
		if original then
			raises(function() env.TimeTrigger_Timurid_Invasion({ string = "timurid_war" }) end, "at_war_with")
		else
			env.TimeTrigger_Timurid_Invasion({ string = "timurid_war" })
			local declared = {}
			for _, e in ipairs(m.log) do
				if e[1] == "force_declare_war" then table.insert(declared, e[3]) end
			end
			eq(declared, { "mk_fact_ilkhan" })
		end
	end
end)
