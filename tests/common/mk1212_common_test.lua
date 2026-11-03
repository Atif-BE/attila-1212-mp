-- COM-6 (T1): the governor's temporary immortality around a region transfer must be cleared at
-- the same model point on every machine, not by a real-time callback.
-- COM-5 / COM-6 (S1): a deferred transfer and a pending immortality clear must survive a save.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local SCRIPTS = { "common/mk1212_common.lua" }

-- own: AI that owns London (governor cqi 55). reb: receives it. x: another AI.
local FACTIONS = {
	{ name = "own", regions = { "r_lon" }, governors = { r_lon = 55 } },
	{ name = "reb" },
	{ name = "x" },
}

local function machine(opts)
	local m = Mock.new({ multiplayer = opts.multiplayer, factions = FACTIONS })
	local env = Scenario.load(m, SCRIPTS)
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

test("MP: the governor's immortality is cleared at the same model point whether timers fire early or late", function()
	local fast = play({ multiplayer = true }, true)
	local slow = play({ multiplayer = true }, false)
	eq_log(slow.log, fast.log)
end)

test("MP: no real-time callback; immortality is cleared at the next turn boundary", function()
	local m = play({ multiplayer = true }, false)
	eq_log(m.log, {
		{ "event", "FactionTurnStart", "x" },
		{ "set_character_immortality", "character_cqi:55", true },
		{ "transfer_region_to_faction", "r_lon", "reb" },
		{ "event", "FactionTurnEnd", "x" },
		{ "set_character_immortality", "character_cqi:55", false },
		{ "event", "FactionTurnStart", "own" },
	})
end)

-- The original called cm:get_character_by_cqi, which Attila does not have: the callback always
-- errored and the governor stayed immortal. Fixed to the intent (decided 2026-10-29).
test("SP: the 0.1 s callback removes the governor's immortality", function()
	local m = play({ multiplayer = false }, true)
	eq_log(m.log, {
		{ "event", "FactionTurnStart", "x" },
		{ "set_character_immortality", "character_cqi:55", true },
		{ "transfer_region_to_faction", "r_lon", "reb" },
		{ "callback", 0.1 },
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

for _, mode in ipairs({ { "MP", true }, { "SP", false } }) do
	local opts = { multiplayer = mode[2] }

	test(mode[1] .. ": a pending immortality clear survives a save made before it runs", function()
		local function run(with_reload)
			local m, env = machine(opts)
			turn_start(m, "x")
			env.Transfer_Region_To_Faction("r_lon", "reb")
			if with_reload then m, env = reload(m, opts) end -- the callback (SP) is lost with the session
			turn_end(m, "x")
			turn_start(m, "own")
			return m
		end
		local kept, reloaded = run(false), run(true)
		-- In SP a machine that kept running clears through its callback instead, so only MP compares.
		if mode[2] then eq_log(reloaded.log, kept.log) end
		local expected = {
			{ "event", "FactionTurnStart", "x" },
			{ "set_character_immortality", "character_cqi:55", true },
			{ "transfer_region_to_faction", "r_lon", "reb" },
		}
		if not mode[2] then table.insert(expected, { "callback", 0.1 }) end
		table.insert(expected, { "event", "FactionTurnEnd", "x" })
		table.insert(expected, { "set_character_immortality", "character_cqi:55", false })
		table.insert(expected, { "event", "FactionTurnStart", "own" })
		eq_log(reloaded.log, expected)
	end)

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

test("a save from before this fix (no new keys) loads with nothing pending", function()
	local m, env = machine({ multiplayer = true })
	m.saved = { FACTION_TURN = "x" }
	m.load()
	turn_end(m, "x")
	turn_start(m, "own")
	eq_log(m.log, { { "event", "FactionTurnEnd", "x" }, { "event", "FactionTurnStart", "own" } })
	eq(env.REGION_TO_TRANSFER, nil)
end)

test("SP: a transfer at turn start whose callback has not fired by turn end is still cleared by the callback", function()
	local m, env = machine({ multiplayer = false })
	turn_start(m, "x")
	env.Transfer_Region_To_Faction("r_lon", "reb")
	turn_end(m, "x") -- a fast AI turn: within 0.1 s
	m.run_timers()
	eq_log(m.log, {
		{ "event", "FactionTurnStart", "x" },
		{ "set_character_immortality", "character_cqi:55", true },
		{ "transfer_region_to_faction", "r_lon", "reb" },
		{ "callback", 0.1 },
		{ "event", "FactionTurnEnd", "x" },
		{ "set_character_immortality", "character_cqi:55", false },
	})
end)

test("MP: a governor who dies before the clear is skipped, and nothing stays pending", function()
	local m, env = machine({ multiplayer = true })
	turn_start(m, "x")
	env.Transfer_Region_To_Faction("r_lon", "reb")
	m.remove_character(55)
	turn_end(m, "x")
	turn_start(m, "own")
	m.save()
	eq_log(m.log, {
		{ "event", "FactionTurnStart", "x" },
		{ "set_character_immortality", "character_cqi:55", true },
		{ "transfer_region_to_faction", "r_lon", "reb" },
		{ "event", "FactionTurnEnd", "x" },
		{ "event", "FactionTurnStart", "own" },
	})
	eq(m.saved.PENDING_IMMORTALITY_CLEAR, "")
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
