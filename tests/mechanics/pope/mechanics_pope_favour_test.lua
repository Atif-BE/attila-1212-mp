-- PFAV-2 (T1): the post-battle favour debounce must not depend on when each machine's real-time
-- timer fires relative to the battle events.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local SCRIPTS = { "common/mk1212_common.lua", "mechanics/pope/mechanics_pope_favour.lua" }
local CATHOLIC = "att_rel_chr_catholic"

local FACTIONS = {
	{ name = "fra", human = true, religion = CATHOLIC },
	{ name = "eng", religion = CATHOLIC },
	{ name = "ger", religion = CATHOLIC },
}

local function machine(opts)
	local m = Mock.new({ multiplayer = opts.multiplayer, factions = FACTIONS })
	local env = Scenario.load(m, SCRIPTS)
	-- The favour changes themselves are not under test: record them.
	env.Add_Pope_Favour = function(faction, n, reason) table.insert(m.log, { "Add_Pope_Favour", faction, n, reason }) end
	env.Subtract_Pope_Favour = function(faction, n, reason) table.insert(m.log, { "Subtract_Pope_Favour", faction, n, reason }) end
	env.Update_Pope_Favour = function(faction) table.insert(m.log, { "Update_Pope_Favour", faction:name() }) end
	env.Activate_Papal_Favour_System()
	return m, env
end

local function faction(m, key) return m.cm:model():world():faction_by_key(key) end

local function character(m, key)
	return {
		faction = function() return faction(m, key) end,
		has_military_force = function() return true end,
		military_force = function() return { command_queue_index = function() return 7 end } end,
	}
end

-- One battle: fra (human) against a Catholic AI, then the captive decision, plus a second
-- post-battle event for the same battle (e.g. a reinforcing army).
local function battle(m, enemy, decision, tick)
	local side = function(key)
		return { has_military_force = function() return true end, faction = function() return faction(m, key) end }
	end
	m.pending_battle = {
		has_attacker = function() return true end,
		has_defender = function() return true end,
		attacker_battle_result = function() return "heroic_victory" end,
		defender_battle_result = function() return "crushing_defeat" end,
		attacker = function() return side("fra") end,
		defender = function() return side(enemy) end,
	}
	m.fire("PendingBattle", {}) tick()
	m.fire("CharacterCompletedBattle", { character = function() return character(m, "fra") end }) tick()
	m.fire("CharacterPostBattle" .. decision, { character = function() return character(m, "fra") end }) tick()
	m.fire("CharacterPostBattle" .. decision, { character = function() return character(m, "fra") end }) tick()
end

-- fast: timers fire right after each event; otherwise only at the end (a slower machine).
local function play(opts, fast)
	local m, env = machine(opts)
	local tick = function() if fast then m.run_timers() end end
	battle(m, "eng", "Release", tick)
	battle(m, "ger", "Slaughter", tick)
	m.run_timers()
	return m
end

test("MP: post-battle favour is identical whether timers fire early or late", function()
	local fast = play({ multiplayer = true }, true)
	local slow = play({ multiplayer = true }, false)
	eq_log(slow.log, fast.log)
	eq_log(slow.draws, fast.draws)
end)

test("MP: one favour change per battle, and no time trigger", function()
	local m = play({ multiplayer = true }, false)
	eq_log(m.log, {
		{ "Add_Pope_Favour", "fra", 1, "released_captives" },
		{ "Update_Pope_Favour", "fra" },
		{ "Subtract_Pope_Favour", "fra", 1, "slaughtered_captives" },
		{ "Update_Pope_Favour", "fra" },
	})
end)

test("SP: the timer debounce is unchanged", function()
	local m = play({ multiplayer = false }, false)
	eq_log(m.log, {
		{ "Add_Pope_Favour", "fra", 1, "released_captives" },
		{ "add_time_trigger", "Postbattle_Decision_Pope", 1 },
		{ "Update_Pope_Favour", "fra" },
	})
end)

-- S1: the post-battle flags are not saved. A machine that reloads between battles must still agree.
test("MP: a save and reload between battles gives the same favour changes", function()
	local function run(reload)
		local m, env = machine({ multiplayer = true })
		local tick = function() end
		battle(m, "eng", "Release", tick)
		if reload then
			m.save()
			local saved, log = m.saved, m.log
			m, env = machine({ multiplayer = true })
			m.saved = saved
			m.load()
			for i = #log, 1, -1 do table.insert(m.log, 1, log[i]) end
		end
		battle(m, "ger", "Slaughter", tick)
		return m
	end
	eq_log(run(true).log, run(false).log)
end)

-- PFAV-6: the favour system can be activated twice; the debounce still allows one change per battle.
test("MP: activating the favour system twice still gives one change per battle", function()
	local function run(twice)
		local m, env = machine({ multiplayer = true })
		if twice then env.Activate_Papal_Favour_System() end
		local tick = function() end
		battle(m, "eng", "Release", tick)
		battle(m, "ger", "Slaughter", tick)
		return m
	end
	eq_log(run(true).log, run(false).log)
end)
