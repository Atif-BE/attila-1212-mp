-- POPE-6 (engine, L1-like): 1212's Pope succession kills the Papal States' leader at a human turn start.
-- An unqueued kill reached one PC only in MP (session 2026-10-30). A queued kill reached both, with the leader change
-- later in that turn (Q11), so in MP the kill is queued, once per round, and the trait comes from the leader event.
-- SP is unchanged.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local FACTIONS = {
	{ name = "mk_fact_france", human = true, religion = "att_rel_chr_catholic", leader_cqi = 1 },
	{ name = "mk_fact_england", human = true, religion = "att_rel_chr_catholic", leader_cqi = 2 },
	{ name = "mk_fact_papacy", religion = "att_rel_chr_catholic", leader_cqi = 3, regions = { "r_rome" } },
}

-- Runs the human turn starts of one round and returns the changeovers, CURRENT_POPE and the RNG draws.
local function round(opts)
	local m = Mock.new({ multiplayer = opts.multiplayer, turn = opts.turn, factions = FACTIONS })
	m.cm.make_region_visible_in_shroud = function() end
	local env = Scenario.load(m, { "common/mk1212_common.lua", "mechanics/pope/mechanics_pope.lua" }, { modules = {
		["mechanics/pope/mechanics_pope_crusades"] = function() end,
		["mechanics/pope/mechanics_pope_ui"] = function() end,
	} })
	env.FactionIsAlive = function() return true end
	if opts.no_next_pope then
		env.NextPope = function() return nil end
		env.MAX_YEARS_YEARS_IN_OFFICE = 1000
	end
	local changeovers = {}
	env.Pope_Changeover_Automatic = function() table.insert(changeovers, env.CURRENT_POPE) end
	for _, key in ipairs(opts.humans) do
		local f = m.cm:model():world():faction_by_key(key)
		env.FactionTurnStart_Pope({ faction = function() return f end })
	end
	return changeovers, env.CURRENT_POPE, #m.draws
end

local BOTH = { "mk_fact_france", "mk_fact_england" }

test("POPE-6 MP: Honorius III takes over at turn 10, once per round with two humans", function()
	local changeovers, current = round({ multiplayer = true, turn = 10, humans = BOTH })
	eq(changeovers, { 2 })
	eq(current, 2)
end)

test("POPE-6 MP: a missed Pope is caught up once, e.g. in a save from when the succession was off", function()
	local changeovers, current = round({ multiplayer = true, turn = 40, humans = BOTH })
	eq(#changeovers, 1)
	eq(changeovers[1], current)
end)

test("POPE-6 MP: one replacement roll per round once the fixed Popes run out", function()
	local _, _, draws = round({ multiplayer = true, turn = 30, humans = BOTH, no_next_pope = true })
	eq(draws, 1)
end)

test("POPE-6 SP: Honorius III still takes over at turn 10", function()
	local changeovers, current = round({ multiplayer = false, turn = 10, humans = { "mk_fact_france" } })
	eq(changeovers, { 2 })
	eq(current, 2)
end)

test("POPE-6 SP: a missed Pope is still caught up", function()
	local changeovers, current = round({ multiplayer = false, turn = 40, humans = { "mk_fact_france" } })
	eq(#changeovers, 1)
	eq(changeovers[1], current)
end)

test("POPE-6 SP: the random replacement roll still happens", function()
	local _, _, draws = round({ multiplayer = false, turn = 30, humans = { "mk_fact_france" }, no_next_pope = true })
	eq(draws, 1)
end)

-- The real Pope_Changeover.
local function real_changeover(multiplayer, local_faction, saved, factions)
	local m = Mock.new({ multiplayer = multiplayer, local_faction = local_faction, turn = 10, factions = factions or FACTIONS })
	m.cm.make_region_visible_in_shroud = function() end
	local env = Scenario.load(m, { "common/mk1212_common.lua", "mechanics/pope/mechanics_pope.lua" }, { modules = {
		["mechanics/pope/mechanics_pope_crusades"] = function() end,
		["mechanics/pope/mechanics_pope_ui"] = function() end,
	} })
	env.FactionIsAlive = function() return true end
	if saved then m.saved = saved m.load() end
	return m, env
end

-- The real registration; the log then holds only what the test itself causes.
local function listen_for_leaders(m, env)
	env.Add_Pope_Favour_Listeners = function() end
	env.Add_Crusade_Event_Listeners = function() end
	env.Add_Pope_UI_Listeners = function() end
	env.Add_Pope_UI_MP_Listeners = function() end
	env.Add_Pope_Listeners()
	for i = #m.log, 1, -1 do m.log[i] = nil end
end

local function leader_event(m, faction_key, cqi)
	local character = {
		faction = function() return { name = function() return faction_key end } end,
		command_queue_index = function() return cqi end,
	}
	m.fire("CharacterBecomesFactionLeader", { character = function() return character end })
end

local function run_succession(m, env, humans)
	listen_for_leaders(m, env)
	for _, key in ipairs(humans) do
		local f = m.cm:model():world():faction_by_key(key)
		env.FactionTurnStart_Pope({ faction = function() return f end })
	end
end

local function kill_and_trait(m)
	local out = {}
	for _, e in ipairs(m.log) do
		if e[1] == "kill_character" or e[1] == "force_add_trait" or e[1] == "hide_character" or e[1] == "set_character_immortality" then
			table.insert(out, e)
		end
	end
	return out
end

test("POPE-6 MP: the old Pope's kill is queued, and the trait waits for the leader event", function()
	local m, env = real_changeover(true)
	run_succession(m, env, BOTH)
	eq_log(kill_and_trait(m), {
		{ "set_character_immortality", "character_cqi:3", false },
		{ "kill_character", "character_cqi:3", false, true },
	})
end)

test("POPE-6 MP: the trait and hide go to the Papal States' leader event's character, once", function()
	local m, env = real_changeover(true)
	run_succession(m, env, BOTH)
	local before = #kill_and_trait(m)
	leader_event(m, "mk_fact_portugal", 500)
	leader_event(m, "mk_fact_papacy", 737)
	leader_event(m, "mk_fact_papacy", 738)
	local calls = kill_and_trait(m)
	eq_log({ calls[before + 1], calls[before + 2] }, {
		{ "force_add_trait", "character_cqi:737", "cha_trait_pope", false },
		{ "hide_character", "character_cqi:737", true },
	})
	eq(#calls, before + 2)
end)

test("POPE-6 MP: a leader change of the Papal States with no succession pending gives no trait", function()
	local m, env = real_changeover(true)
	listen_for_leaders(m, env)
	leader_event(m, "mk_fact_papacy", 737)
	eq_log(kill_and_trait(m), {})
end)

test("POPE-6 MP: the pending trait survives a save and load", function()
	local m, env = real_changeover(true)
	run_succession(m, env, BOTH)
	m.save()
	local m2, env2 = real_changeover(true, nil, m.saved)
	listen_for_leaders(m2, env2)
	leader_event(m2, "mk_fact_papacy", 737)
	eq_log(kill_and_trait(m2), {
		{ "force_add_trait", "character_cqi:737", "cha_trait_pope", false },
		{ "hide_character", "character_cqi:737", true },
	})
end)

test("POPE-6 MP: the trait listener survives the favour system removing the listeners named _Pope (POPE-4)", function()
	local m, env = real_changeover(true)
	run_succession(m, env, BOTH)
	m.cm:remove_listener("CharacterBecomesFactionLeader_Pope")
	local before = #kill_and_trait(m)
	leader_event(m, "mk_fact_papacy", 737)
	eq(#kill_and_trait(m), before + 2)
end)

test("POPE-6 MP: with no Pope to kill nothing is pending, so a revived Papacy's leader gets no trait", function()
	local world = {
		FACTIONS[1], FACTIONS[2],
		{ name = "mk_fact_papacy", religion = "att_rel_chr_catholic", regions = { "r_rome" } },
	}
	local m, env = real_changeover(true, nil, nil, world)
	run_succession(m, env, BOTH)
	eq(env.POPE_TRAIT_PENDING, false)
	leader_event(m, "mk_fact_papacy", 737)
	eq_log(kill_and_trait(m), {})
end)

test("POPE-6 MP: a save from before this fix loads with nothing pending", function()
	local _, env = real_changeover(true, nil, { CURRENT_POPE = 1, LAST_POPE = 0 })
	eq(env.POPE_TRAIT_PENDING, false)
end)

test("POPE-6 MP: the succession gives the same log and draws on both machines", function()
	local function run(local_faction)
		local m, env = real_changeover(true, local_faction)
		run_succession(m, env, BOTH)
		leader_event(m, "mk_fact_papacy", 737)
		return m
	end
	local a, b = run("mk_fact_france"), run("mk_fact_england")
	eq_log(a.log, b.log)
	eq_log(a.draws, b.draws)
end)

test("POPE-6 SP: the kill stays unqueued and the trait goes straight to the leader read back", function()
	local m, env = real_changeover(false)
	run_succession(m, env, { "mk_fact_france" })
	eq_log(kill_and_trait(m), {
		{ "set_character_immortality", "character_cqi:3", false },
		{ "kill_character", "character_cqi:3", false, false },
		{ "force_add_trait", "character_cqi:3", "cha_trait_pope", false },
		{ "hide_character", "character_cqi:3", true },
	})
	local before = #kill_and_trait(m)
	leader_event(m, "mk_fact_papacy", 737)
	eq(#kill_and_trait(m), before)
end)
