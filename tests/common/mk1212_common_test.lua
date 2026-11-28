-- COM-6 (T1): the governor's temporary immortality around a region transfer must be cleared at
-- the same model point on every machine, not by upstream's 0.5 s time trigger. SP keeps 1212's timer.
-- COM-5 / COM-6 (S1): a deferred transfer and a pending immortality clear must survive a save,
-- including a save from plain 1212 (TEMP_IMMORTAL_CHARACTERS) and from older Rebirth (PENDING_IMMORTALITY_CLEAR).

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local SCRIPTS = { "common/mk1212_common.lua" }

-- own: AI that owns London (governor cqi 55). reb: receives it. x: another AI.
local FACTIONS = {
	{ name = "own", regions = { "r_lon" }, governors = { r_lon = 55 } },
	{ name = "reb" },
	{ name = "x" },
}

-- opts.original: 1212's own file, the SP baseline.
local function machine(opts)
	local m = Mock.new({ multiplayer = opts.multiplayer, factions = FACTIONS })
	local env = Scenario.load(m, SCRIPTS, { original = opts.original })
	env.Religion_Check = function() end -- not under test
	env.Add_MK1212_Common_Listeners()
	return m, env
end

local function faction(m, key) return m.cm:model():world():faction_by_key(key) end

local function turn_start(m, key)
	table.insert(m.log, { "event", "FactionTurnStart", key })
	m.fire("FactionTurnStart", { faction = function() return faction(m, key) end })
end

local function turn_end(m, key)
	table.insert(m.log, { "event", "FactionTurnEnd", key })
	m.fire("FactionTurnEnd", { faction = function() return faction(m, key) end })
end

-- A story script hands London to reb during x's turn. fast: the machine's timers fire right after
-- each step; otherwise only once the turn is over (a slower machine).
local function play(opts, fast)
	local m, env = machine(opts)
	local tick = function() if fast then m.run_timers() end end
	turn_start(m, "x") tick()
	env.Transfer_Region_To_Faction("r_lon", "reb") tick()
	turn_end(m, "x") tick()
	turn_start(m, "own") tick()
	m.run_timers()
	return m
end

test("Given a region transfer in MP, when two machines process the turn, then each issues the same immortality-clear commands at the same boundary", function()
	local fast = play({ multiplayer = true }, true)
	local slow = play({ multiplayer = true }, false)
	eq_log(slow.log, fast.log)
	eq_log(fast.log, {
		{ "event", "FactionTurnStart", "x" },
		{ "set_character_immortality", "character_cqi:55", true },
		{ "transfer_region_to_faction", "r_lon", "reb" },
		{ "event", "FactionTurnEnd", "x" },
		{ "set_character_immortality", "character_cqi:55", false },
		{ "event", "FactionTurnStart", "own" },
	})
end)

test("Given SP, when a region transfer happens, then immortality is cleared as in the new original/", function()
	for _, fast in ipairs({ true, false }) do
		eq_log(play({ multiplayer = false }, fast).log, play({ multiplayer = false, original = true }, fast).log)
	end
	eq_log(play({ multiplayer = false }, true).log, {
		{ "event", "FactionTurnStart", "x" },
		{ "set_character_immortality", "character_cqi:55", true },
		{ "transfer_region_to_faction", "r_lon", "reb" },
		{ "add_time_trigger", "mk1212_clear_temp_immortality", 0.5 },
		{ "set_character_immortality", "character_cqi:55", false },
		{ "event", "FactionTurnEnd", "x" },
		{ "event", "FactionTurnStart", "own" },
	})
end)

-- Save and reload in the middle of a turn, carrying the log over so the two runs compare whole.
local function reload(m, opts)
	m.save()
	local saved, log = m.saved, m.log
	local m2, env2 = machine(opts)
	m2.saved = saved
	m2.load()
	for i = #log, 1, -1 do table.insert(m2.log, 1, log[i]) end
	return m2, env2
end

test("MP: a pending immortality clear survives a save made before it runs", function()
	local opts = { multiplayer = true }
	local function run(with_reload)
		local m, env = machine(opts)
		turn_start(m, "x")
		env.Transfer_Region_To_Faction("r_lon", "reb")
		if with_reload then m, env = reload(m, opts) end
		turn_end(m, "x")
		turn_start(m, "own")
		return m
	end
	eq_log(run(true).log, run(false).log)
end)

test("SP: a save made before the timer clears the immortality at the next turn start, as in the new original/", function()
	local function run(original)
		local opts = { multiplayer = false, original = original }
		local m, env = machine(opts)
		turn_start(m, "x")
		env.Transfer_Region_To_Faction("r_lon", "reb")
		m = reload(m, opts) -- the time trigger is lost with the session
		turn_end(m, "x")
		turn_start(m, "own")
		return m
	end
	local m = run(false)
	eq_log(m.log, run(true).log)
	eq_log(m.log, {
		{ "event", "FactionTurnStart", "x" },
		{ "set_character_immortality", "character_cqi:55", true },
		{ "transfer_region_to_faction", "r_lon", "reb" },
		{ "add_time_trigger", "mk1212_clear_temp_immortality", 0.5 },
		{ "event", "FactionTurnEnd", "x" },
		{ "event", "FactionTurnStart", "own" },
		{ "set_character_immortality", "character_cqi:55", false },
	})
end)

for _, mode in ipairs({ { "MP", true }, { "SP", false } }) do
	local opts = { multiplayer = mode[2] }

	test(mode[1] .. ": a transfer deferred from the owner's own turn survives a save", function()
		local function run(with_reload)
			local m, env = machine(opts)
			turn_start(m, "own")
			env.Transfer_Region_To_Faction("r_lon", "reb")
			if with_reload then m, env = reload(m, opts) end
			turn_end(m, "own")
			turn_start(m, "x")
			m.run_timers()
			return m
		end
		local kept = run(false)
		eq_log(run(true).log, kept.log)
		local transferred = false
		for _, e in ipairs(kept.log) do
			if e[1] == "transfer_region_to_faction" then transferred = true end
		end
		ok(transferred, "deferred transfer never ran")
	end)
end

-- A save loaded with governors still waiting: 55 and 77 are cleared in their saved order.
local function loaded_save(multiplayer, saved)
	local m = machine({ multiplayer = multiplayer })
	saved.FACTION_TURN = "x"
	m.saved = saved
	m.load()
	turn_end(m, "x")
	turn_start(m, "own")
	return m
end

test("Given a save from plain new 1212 with TEMP_IMMORTAL_CHARACTERS set, when it is loaded, then those characters are cleared at the next boundary", function()
	eq_log(loaded_save(true, { TEMP_IMMORTAL_CHARACTERS = "77,55," }).log, {
		{ "event", "FactionTurnEnd", "x" },
		{ "set_character_immortality", "character_cqi:77", false },
		{ "set_character_immortality", "character_cqi:55", false },
		{ "event", "FactionTurnStart", "own" },
	})
	eq_log(loaded_save(false, { TEMP_IMMORTAL_CHARACTERS = "77,55," }).log, {
		{ "event", "FactionTurnEnd", "x" },
		{ "event", "FactionTurnStart", "own" },
		{ "set_character_immortality", "character_cqi:77", false },
		{ "set_character_immortality", "character_cqi:55", false },
	})
end)

test("MP: a save from older Rebirth (PENDING_IMMORTALITY_CLEAR) clears its governors at the next boundary, each once", function()
	eq_log(loaded_save(true, { PENDING_IMMORTALITY_CLEAR = "55,77,", TEMP_IMMORTAL_CHARACTERS = "55," }).log, {
		{ "event", "FactionTurnEnd", "x" },
		{ "set_character_immortality", "character_cqi:55", false },
		{ "set_character_immortality", "character_cqi:77", false },
		{ "event", "FactionTurnStart", "own" },
	})
end)

test("a save without any of the new keys loads with nothing pending", function()
	local m, env = machine({ multiplayer = true })
	m.saved = { FACTION_TURN = "x" }
	m.load()
	turn_end(m, "x")
	turn_start(m, "own")
	eq_log(m.log, { { "event", "FactionTurnEnd", "x" }, { "event", "FactionTurnStart", "own" } })
	eq(env.REGION_TO_TRANSFER, nil)
end)

test("MP: once cleared, nothing stays pending or saved", function()
	local m, env = machine({ multiplayer = true })
	turn_start(m, "x")
	env.Transfer_Region_To_Faction("r_lon", "reb")
	turn_end(m, "x")
	m.save()
	eq(m.saved.TEMP_IMMORTAL_CHARACTERS, "")
end)

-- DIFF-1 (C1): story rebel armies must not depend on each player's difficulty setting in MP.
local function civil_war_army(multiplayer, difficulty)
	local m = Mock.new({ multiplayer = multiplayer, difficulty = difficulty, factions = FACTIONS })
	local env = Scenario.load(m, SCRIPTS)
	env.CreateCivilWarArmy("r_lon", "english", "reb", "eng_barons_war_1", 156, 565)
	env.CreateCivilWarArmy("r_lon", "cathar", "reb", "fra_cathar_revolt_1", 164, 411)
	return m
end

test("MP: story rebel armies are identical on machines with different difficulty settings", function()
	eq_log(civil_war_army(true, -3).log, civil_war_army(true, 1).log)
end)

test("MP: story rebel armies use the Normal composition", function()
	eq_log(civil_war_army(true, -3).log, civil_war_army(false, 0).log)
end)

test("SP: story rebel armies still scale with difficulty", function()
	local easy, hard = civil_war_army(false, 1).log, civil_war_army(false, -3).log
	ok(easy[1][3] ~= hard[1][3], "english army does not change with difficulty in SP")
end)

-- COM-7 (R1): Generate_Unit_List has no caller, but must not use math.random if one is ever added.
local function unit_list(math_seed)
	local m = Mock.new({ seed = 7, multiplayer = true, factions = FACTIONS })
	local env = Scenario.load(m, SCRIPTS, { math_seed = math_seed })
	env.SEPARATIST_FACTION_REBELLION_UNITS = { reb = { "u_a", "u_b", "u_c", "u_d", "u_e", "u_f" }, one = { "u_only" } }
	return env.Generate_Unit_List("reb", 8), env.Generate_Unit_List("one", 2), m
end

test("COM-7: separatist unit lists are identical on machines with different math.random streams", function()
	local a, a_one, ma = unit_list(1)
	local b, b_one, mb = unit_list(4242)
	eq(a, b)
	eq(a_one, { "u_only", "u_only" })
	eq(b_one, a_one)
	eq_log(ma.draws, mb.draws)
	eq(#a, 8)
	for _, u in ipairs(a) do ok(u:match("^u_[a-f]$"), "unexpected unit " .. tostring(u)) end
end)

-- E1 (rig 2026-11-28, 27 SERR from turn 5, identical on both PCs): 1212 registers a RegionRebels listener for RegionRebels_Global, a
-- function no 1212 file defines, so every region revolt raised "attempt to call global 'RegionRebels_Global' (a nil value)".
test("E1: a region revolt reaches no listener that calls an undefined function (1212's own bug, SP too; the original raises)", function()
	for _, multiplayer in ipairs({ false, true }) do
		local m = machine({ multiplayer = multiplayer })
		m.fire("RegionRebels", {})
		local original = machine({ multiplayer = multiplayer, original = true })
		raises(function() original.fire("RegionRebels", {}) end, "RegionRebels_Global")
	end
end)

test("E1: FactionIsAlive in mk1212_common.lua says false for the rebels, whose faction_by_key object has no has_home_region", function()
	local m = Mock.new({ rebels_object = true, factions = FACTIONS })
	local env = Scenario.load(m, SCRIPTS, {})
	eq(env.FactionIsAlive("rebels"), false)
	eq(env.FactionIsAlive("own"), true)
	eq(env.FactionIsAlive("reb"), false)
end)
