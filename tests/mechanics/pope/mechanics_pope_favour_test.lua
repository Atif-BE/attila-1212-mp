-- S-008: mechanics_pope_favour.lua on 1212 25.11.26, with the College loaded as mechanics_pope.lua requires it.
-- PFAV-2 (T1): the post-battle favour debounce must not depend on when each machine's real-time timer fires.
-- AI favour drift, the cardinals' plea and Papal Peace missions run identically on every machine. In MP the Papal Peace
-- cooldown comes from the synced turn start, not from MissionIssued (unverified). SP follows the new original/.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local CATHOLIC = "att_rel_chr_catholic"
local PAPACY = "mk_fact_papacy"
local PEACE = "mk_religious_catholic_intervention_end_war"

local FACTIONS = {
	{ name = "mk_fact_france", human = true, religion = CATHOLIC },
	{ name = "mk_fact_england", religion = CATHOLIC },
	{ name = "mk_fact_germany", religion = CATHOLIC },
	{ name = PAPACY, religion = CATHOLIC, regions = { "att_reg_italia_roma" } },
}

local function scripts(original)
	local list = { "common/mk1212_common.lua", "mechanics/decisions/mechanics_decisions.lua",
		"mechanics/pope/mechanics_pope_college.lua", "mechanics/pope/mechanics_pope_favour.lua" }
	if not original then table.insert(list, 2, "common/mk1212_mp_choice.lua") end
	return list
end

-- One machine with the favour file's own listeners. record: favour changes are logged instead of made.
-- original: 1212's files only.
local function machine(opts)
	opts = opts or {}
	local m = Mock.new({ multiplayer = opts.multiplayer, local_faction = opts.local_faction, turn = opts.turn or 5,
		seed = opts.seed, factions = opts.factions or FACTIONS, stances = opts.stances })
	local env = Scenario.load(m, scripts(opts.original), { original = opts.original })
	env.highlight_component = function() end -- UI
	env.CURRENT_POPE = 1 -- mechanics_pope.lua
	env.Increase_Character_Nickname_Stat = function() end -- nicknames
	env.FACTIONS_DFN_LEVEL = {} -- mechanics_dynamic_faction_names.lua
	if opts.record then
		env.Add_Pope_Favour = function(faction, n, reason) table.insert(m.log, { "Add_Pope_Favour", faction, n, reason }) end
		env.Subtract_Pope_Favour = function(faction, n, reason) table.insert(m.log, { "Subtract_Pope_Favour", faction, n, reason }) end
		env.Update_Pope_Favour = function(faction) table.insert(m.log, { "Update_Pope_Favour", faction:name() }) end
	end
	for k, v in pairs(opts.favour or {}) do env.FACTION_POPE_FAVOUR[k] = v end
	for k, v in pairs(opts.globals or {}) do env[k] = v end
	env.Add_Pope_Favour_Listeners()
	for i = #m.log, 1, -1 do m.log[i] = nil end
	return m, env
end

local function faction(m, key) return m.cm:model():world():faction_by_key(key) end

local function round(m, keys)
	for _, key in ipairs(keys) do
		local f = faction(m, key)
		table.insert(m.log, { "turn_start", key })
		m.fire("FactionTurnStart", { faction = function() return f end })
	end
end

local function calls(m, name)
	local out = {}
	for _, e in ipairs(m.log) do
		if e[1] == name or e[1] == "turn_start" then table.insert(out, e) end
	end
	return out
end

local function count(m, name)
	local n = 0
	for _, e in ipairs(m.log) do
		if e[1] == name then n = n + 1 end
	end
	return n
end

local function character(m, key)
	return {
		faction = function() return faction(m, key) end,
		has_military_force = function() return true end,
		military_force = function() return { command_queue_index = function() return 7 end } end,
	}
end

------------------------------------------------------------------------ PFAV-2: the post-battle debounce

-- One battle: France (human) against a Catholic AI, then the captive decision, plus a second post-battle event for the
-- same battle (e.g. a reinforcing army).
local function battle(m, enemy, decision, tick)
	local side = function(key)
		return { has_military_force = function() return true end, faction = function() return faction(m, key) end }
	end
	m.pending_battle = {
		has_attacker = function() return true end,
		has_defender = function() return true end,
		attacker_battle_result = function() return "heroic_victory" end,
		defender_battle_result = function() return "crushing_defeat" end,
		attacker = function() return side("mk_fact_france") end,
		defender = function() return side(enemy) end,
	}
	m.fire("PendingBattle", {}) tick()
	m.fire("CharacterCompletedBattle", { character = function() return character(m, "mk_fact_france") end }) tick()
	m.fire("CharacterPostBattle" .. decision, { character = function() return character(m, "mk_fact_france") end }) tick()
	m.fire("CharacterPostBattle" .. decision, { character = function() return character(m, "mk_fact_france") end }) tick()
end

-- fast: timers fire right after each event; otherwise only at the end (a slower machine).
local function play(opts, fast)
	opts.record = true
	local m = machine(opts)
	local tick = function() if fast then m.run_timers() end end
	battle(m, "mk_fact_england", "Release", tick)
	battle(m, "mk_fact_germany", "Slaughter", tick)
	m.run_timers()
	return m
end

test("MP: post-battle favour is identical whether timers fire early or late", function()
	local fast = play({ multiplayer = true }, true)
	local slow = play({ multiplayer = true }, false)
	eq_log(slow.log, fast.log)
	eq_log(slow.draws, fast.draws)
end)

test("original/ in MP: an early timer lets a duplicate post-battle event count (the desync PFAV-2 removes)", function()
	local fast = play({ multiplayer = true, original = true }, true)
	local slow = play({ multiplayer = true, original = true }, false)
	ok(#fast.log ~= #slow.log, "original/ no longer differs between early and late timers")
end)

test("MP: one favour change per battle, and no time trigger", function()
	local m = play({ multiplayer = true }, false)
	eq_log(m.log, {
		{ "Add_Pope_Favour", "mk_fact_france", 1, "released_captives" },
		{ "Update_Pope_Favour", "mk_fact_france" },
		{ "Subtract_Pope_Favour", "mk_fact_france", 1, "slaughtered_captives" },
		{ "Update_Pope_Favour", "mk_fact_france" },
	})
end)

test("SP: the timer debounce is unchanged", function()
	local m = play({ multiplayer = false }, false)
	eq_log(m.log, {
		{ "Add_Pope_Favour", "mk_fact_france", 1, "released_captives" },
		{ "add_time_trigger", "Postbattle_Decision_Pope", 1 },
		{ "Update_Pope_Favour", "mk_fact_france" },
	})
	eq_log(m.log, play({ multiplayer = false, original = true }, false).log)
end)

-- S1: the post-battle flags are not saved. A machine that reloads between battles must still agree.
test("MP: a save and reload between battles gives the same favour changes", function()
	local function run(reload)
		local m = machine({ multiplayer = true, record = true })
		local tick = function() end
		battle(m, "mk_fact_england", "Release", tick)
		if reload then
			m.save()
			local saved, log = m.saved, m.log
			m = machine({ multiplayer = true, record = true })
			m.saved = saved
			m.load()
			for i = #log, 1, -1 do table.insert(m.log, 1, log[i]) end
		end
		battle(m, "mk_fact_germany", "Slaughter", tick)
		return m
	end
	eq_log(run(true).log, run(false).log)
end)

-- PFAV-6: the favour system can be activated twice; the debounce still allows one change per battle.
test("MP: activating the favour system twice still gives one change per battle", function()
	local function run(twice)
		local m, env = machine({ multiplayer = true, record = true })
		if twice then env.Activate_Papal_Favour_System() end
		local tick = function() end
		battle(m, "mk_fact_england", "Release", tick)
		battle(m, "mk_fact_germany", "Slaughter", tick)
		return m
	end
	eq_log(run(true).log, run(false).log)
end)

------------------------------------------------------------------------ Lifting an excommunication (PFAV-3, now 1212's)

local TWO_HUMANS = {
	{ name = "mk_fact_france", human = true, religion = CATHOLIC },
	{ name = "mk_fact_england", human = true, religion = CATHOLIC },
	{ name = PAPACY, religion = CATHOLIC, regions = { "att_reg_italia_roma" } },
}

local function lift(how, dfn_level)
	local m, env = machine({ multiplayer = true, record = true, factions = TWO_HUMANS })
	env.FACTIONS_DFN_LEVEL = { mk_fact_france = dfn_level }
	env.FACTION_EXCOMMUNICATED = { mk_fact_france = true }
	env.FACTION_POPE_FAVOUR = { mk_fact_france = 0 }
	local france = faction(m, "mk_fact_france")
	local ok_run, err = pcall(function()
		if how == "manual" then
			env.Remove_Excommunication_Manual("mk_fact_france")
		else
			-- CharacterBecomesFactionLeader: only character() is relied on.
			env.Remove_Excommunication({
				character = function() return { faction = function() return france end } end,
			})
		end
	end)
	return m, env, ok_run, err
end

for _, how in ipairs({ "manual", "new leader" }) do
	test("lifting excommunication (" .. how .. ") with another human informs them and completes", function()
		local m, env, ok_run, err = lift(how, 3)
		ok(ok_run, "raised: " .. tostring(err))
		local told = false
		for _, e in ipairs(m.log) do
			if e[1] == "show_message_event" and e[2] == "mk_fact_england" then
				told = true
				eq(e[4], "campaign_localised_strings_string_mk_fact_france_lvl3")
			end
		end
		ok(told, "the other human was not told")
		eq(env.FACTION_POPE_FAVOUR.mk_fact_france, 2)
	end)

	test("lifting excommunication (" .. how .. ") names a level-1 faction by its screen name", function()
		local m, _, ok_run, err = lift(how, nil)
		ok(ok_run, "raised: " .. tostring(err))
		local told = false
		for _, e in ipairs(m.log) do
			if e[1] == "show_message_event" and e[2] == "mk_fact_england" then
				told = true
				eq(e[4], "factions_screen_name_mk_fact_france")
			end
		end
		ok(told, "the other human was not told")
	end)
end

test("lifting excommunication manually still updates favour bundles afterwards", function()
	local m = lift("manual", 2)
	eq(m.log[#m.log], { "Update_Pope_Favour", "mk_fact_france" })
end)

------------------------------------------------------------------------ AI favour drift and the cardinals' plea

local DRIFT = {
	{ name = "mk_fact_france", human = true, religion = CATHOLIC },
	{ name = "mk_fact_england", human = true, religion = CATHOLIC },
	{ name = "mk_fact_sicily", religion = CATHOLIC },
	{ name = "mk_fact_aragon", religion = CATHOLIC },
	{ name = "mk_fact_hungary", religion = CATHOLIC },
	{ name = "mk_fact_castile", religion = CATHOLIC, leader_cqi = 41 },
	{ name = "mk_fact_portugal", religion = CATHOLIC },
	{ name = PAPACY, religion = CATHOLIC, regions = { "att_reg_italia_roma" } },
}
local DRIFT_KEYS = {}
for _, f in ipairs(DRIFT) do table.insert(DRIFT_KEYS, f.name) end
local DRIFT_STANCES = {
	[PAPACY .. "|mk_fact_sicily"] = 2, [PAPACY .. "|mk_fact_aragon"] = -2, [PAPACY .. "|mk_fact_hungary"] = 3,
	[PAPACY .. "|mk_fact_castile"] = -3, [PAPACY .. "|mk_fact_england"] = 2,
}
local DRIFT_FAVOUR = { mk_fact_france = 5, mk_fact_england = 5, mk_fact_sicily = 9, mk_fact_aragon = 2, mk_fact_hungary = 8,
	mk_fact_castile = 1, mk_fact_portugal = 1 }

local function drift_machine(opts)
	opts.factions, opts.stances, opts.favour = DRIFT, DRIFT_STANCES, DRIFT_FAVOUR
	return machine(opts)
end

local function rounds(m, from, to)
	for turn = from, to do
		m.set_turn(turn)
		round(m, DRIFT_KEYS)
	end
end

local function drift_reasons(m)
	local seen = {}
	for _, e in ipairs(m.log) do
		if e[1] == "show_message_event" and (e[2] ~= "mk_fact_france" and e[2] ~= "mk_fact_england") then
			seen[e[4]] = true
		end
	end
	return seen
end

test("MP: AI favour drifts identically on two machines, values and draws", function()
	local a, aenv = drift_machine({ multiplayer = true, local_faction = "mk_fact_france" })
	local b, benv = drift_machine({ multiplayer = true, local_faction = "mk_fact_england" })
	rounds(a, 2, 25)
	rounds(b, 2, 25)
	eq_log(b.log, a.log)
	eq_log(b.draws, a.draws)
	eq(benv.FACTION_POPE_FAVOUR, aenv.FACTION_POPE_FAVOUR)
	eq(benv.FACTION_EXCOMMUNICATED, aenv.FACTION_EXCOMMUNICATED)
	local seen = drift_reasons(a)
	ok(seen["message_event_text_text_mk_event_pope_favour_decrease_primary_relations_decay"], "no AI favour fell")
	ok(seen["message_event_text_text_mk_event_pope_favour_increase_primary_relations_increase"], "no AI favour rose")
	ok(aenv.FACTION_EXCOMMUNICATED.mk_fact_castile == true, "Castile, at favour 1 and hostile, was never excommunicated")
end)

test("MP: AI favour drift on a machine that saves and reloads matches one that keeps running", function()
	local a, aenv = drift_machine({ multiplayer = true })
	rounds(a, 2, 25)
	local b = drift_machine({ multiplayer = true })
	rounds(b, 2, 12)
	b.save()
	local c, cenv = drift_machine({ multiplayer = true })
	c.saved = b.saved
	c.load()
	for _ = 1, #b.draws do c.model:random_percent(50) end -- the model RNG is the game's, not reset by a load
	c.draws = {}
	rounds(c, 13, 25)
	local log, draws = {}, {}
	for _, list in ipairs({ { log, b.log }, { log, c.log }, { draws, b.draws }, { draws, c.draws } }) do
		for _, e in ipairs(list[2]) do table.insert(list[1], e) end
	end
	eq_log(log, a.log)
	eq_log(draws, a.draws)
	eq(cenv.FACTION_POPE_FAVOUR, aenv.FACTION_POPE_FAVOUR)
end)

test("MP: an AI at favour 0 with two cardinals is pleaded for once, identically on two machines", function()
	local function run(local_faction)
		local m, env = drift_machine({ multiplayer = true, local_faction = local_faction })
		env.COLLEGE_OF_CARDINALS = {
			c1 = { key = "c1", name = "names_name_c1", support = "mk_fact_castile", cqi = "" },
			c2 = { key = "c2", name = "names_name_c2", support = "mk_fact_castile", cqi = "" },
		}
		env.Get_Members_Pope_College = function()
			local out = {}
			for _, k in ipairs({ "c1", "c2" }) do if env.COLLEGE_OF_CARDINALS[k] then table.insert(out, env.COLLEGE_OF_CARDINALS[k]) end end
			return out
		end
		env.Release_Cardinal_Pope_College = function(id, reason)
			table.insert(m.log, { "Release_Cardinal", id, reason })
			env.COLLEGE_OF_CARDINALS[id] = nil
		end
		env.Subtract_Pope_Favour("mk_fact_castile", 1, "relations_decay")
		local pleaded = env.FACTION_POPE_FAVOUR.mk_fact_castile
		env.FACTION_POPE_FAVOUR.mk_fact_castile = 1
		env.Subtract_Pope_Favour("mk_fact_castile", 1, "relations_decay")
		return m, env, pleaded
	end
	local a, aenv, pleaded = run("mk_fact_france")
	local b = run("mk_fact_england")
	eq(pleaded, 1)
	eq(aenv.FACTION_EXCOMMUNICATED.mk_fact_castile, true)
	eq(calls(a, "Release_Cardinal"), { { "Release_Cardinal", "c2", "he pleaded for mk_fact_castile" },
		{ "Release_Cardinal", "c1", "mk_fact_castile is excommunicated" } })
	eq_log(b.log, a.log)
	eq_log(b.draws, a.draws)
end)

test("SP: AI favour drift follows the new original/", function()
	local function run(original)
		local factions = {}
		for i, f in ipairs(DRIFT) do factions[i] = f end
		factions[2] = { name = "mk_fact_england", religion = CATHOLIC }
		local m, env = machine({ multiplayer = false, local_faction = "mk_fact_france", factions = factions,
			stances = DRIFT_STANCES, favour = DRIFT_FAVOUR, original = original })
		rounds(m, 2, 25)
		return m, env
	end
	local a, aenv = run(true)
	local b, benv = run(false)
	eq_log(b.log, a.log)
	eq_log(b.draws, a.draws)
	eq(benv.FACTION_POPE_FAVOUR, aenv.FACTION_POPE_FAVOUR)
end)

------------------------------------------------------------------------ Papal Peace missions

local PEACE_WORLD = {
	{ name = "mk_fact_france", human = true, religion = CATHOLIC, wars = { "mk_fact_sicily", "mk_fact_ayyubids" } },
	{ name = "mk_fact_sicily", religion = CATHOLIC },
	{ name = "mk_fact_england", human = true, religion = CATHOLIC, wars = { "mk_fact_aragon" } },
	{ name = "mk_fact_aragon", religion = CATHOLIC },
	{ name = "mk_fact_ayyubids", religion = "att_rel_semitic_paganism" },
	{ name = PAPACY, religion = CATHOLIC, regions = { "att_reg_italia_roma" } },
}
local PEACE_KEYS = { "mk_fact_france", "mk_fact_sicily", "mk_fact_england", "mk_fact_aragon", "mk_fact_ayyubids", PAPACY }

local function peace_machine(opts)
	opts.factions = PEACE_WORLD
	opts.turn = opts.turn or 4
	return machine(opts)
end

local function peace_rounds(m, from, to)
	for turn = from, to do
		m.set_turn(turn)
		round(m, PEACE_KEYS)
	end
end

local function missions(m)
	local out = {}
	for _, e in ipairs(m.log) do
		if e[1] == "trigger_mission" then table.insert(out, e) end
		if e[1] == "turn_start" and (e[2] == "mk_fact_france" or e[2] == "mk_fact_england") then table.insert(out, e) end
	end
	return out
end

local function mission_issued(m, key, mission)
	local f = faction(m, key)
	m.fire("MissionIssued", { faction = function() return f end,
		mission = function() return { mission_record_key = function() return mission end } end })
end

test("MP: a Papal Peace mission goes to the human at war, at that human's own turn start, on both machines", function()
	local function run(local_faction)
		local m, env = peace_machine({ multiplayer = true, local_faction = local_faction,
			globals = { PAPAL_PEACE_MISSION_CHANCE = 100 } })
		peace_rounds(m, 4, 4)
		return m, env
	end
	local a, aenv = run("mk_fact_france")
	local b, benv = run("mk_fact_england")
	eq(missions(a), {
		{ "turn_start", "mk_fact_france" }, { "trigger_mission", "mk_fact_france", PEACE .. "_mk_fact_sicily" },
		{ "turn_start", "mk_fact_england" }, { "trigger_mission", "mk_fact_england", PEACE .. "_mk_fact_aragon" },
	})
	eq_log(b.log, a.log)
	eq_log(b.draws, a.draws)
	eq(aenv.PAPAL_PEACE_LAST_ISSUED, { mk_fact_france = 4, mk_fact_england = 4 })
	eq(benv.PAPAL_PEACE_LAST_ISSUED, aenv.PAPAL_PEACE_LAST_ISSUED)
end)

test("original/ in MP: no Papal Peace mission is issued (the gate S-008 lifts)", function()
	local m = peace_machine({ multiplayer = true, original = true, globals = { PAPAL_PEACE_MISSION_CHANCE = 100 } })
	peace_rounds(m, 4, 4)
	eq(count(m, "trigger_mission"), 0)
end)

test("MP: at the real chance, Papal Peace missions and their draws are equal on two machines over many turns", function()
	local a = peace_machine({ multiplayer = true, local_faction = "mk_fact_france" })
	local b = peace_machine({ multiplayer = true, local_faction = "mk_fact_england" })
	peace_rounds(a, 2, 60)
	peace_rounds(b, 2, 60)
	eq_log(b.log, a.log)
	eq_log(b.draws, a.draws)
	local issued = 0
	for _, e in ipairs(missions(a)) do if e[1] == "trigger_mission" then issued = issued + 1 end end
	ok(issued >= 2, "only " .. issued .. " missions in 59 turns")
end)

test("MP: a MissionIssued heard on one machine only changes nothing; the cooldown comes from the turn start", function()
	local function run(hears)
		local m, env = peace_machine({ multiplayer = true, globals = { PAPAL_PEACE_MISSION_CHANCE = 100 } })
		peace_rounds(m, 4, 4)
		if hears then mission_issued(m, "mk_fact_france", PEACE .. "_mk_fact_sicily") end
		peace_rounds(m, 5, 50)
		return m, env
	end
	local a, aenv = run(true)
	local b, benv = run(false)
	eq_log(b.log, a.log)
	eq_log(b.draws, a.draws)
	eq(benv.PAPAL_PEACE_LAST_ISSUED, aenv.PAPAL_PEACE_LAST_ISSUED)
	local france = {}
	for _, e in ipairs(a.log) do
		if e[1] == "trigger_mission" and e[2] == "mk_fact_france" then table.insert(france, e) end
	end
	eq(#france, 2) -- turn 4, then again once the 40-turn cooldown has run out (turn 44)
end)

test("MP: the Papal Peace cooldown survives a save and load", function()
	local m = peace_machine({ multiplayer = true, globals = { PAPAL_PEACE_MISSION_CHANCE = 100 } })
	peace_rounds(m, 4, 4)
	m.save()
	local m2, env2 = peace_machine({ multiplayer = true, globals = { PAPAL_PEACE_MISSION_CHANCE = 100 } })
	m2.saved = m.saved
	m2.load()
	eq(env2.PAPAL_PEACE_LAST_ISSUED, { mk_fact_france = 4, mk_fact_england = 4 })
	peace_rounds(m2, 5, 10)
	eq(count(m2, "trigger_mission"), 0)
end)

test("SP: Papal Peace missions follow the new original/, the cooldown from MissionIssued", function()
	local function run(original)
		local factions = {}
		for i, f in ipairs(PEACE_WORLD) do factions[i] = f end
		factions[3] = { name = "mk_fact_england", religion = CATHOLIC, wars = { "mk_fact_aragon" } }
		local m, env = machine({ multiplayer = false, local_faction = "mk_fact_france", factions = factions, turn = 4,
			original = original, globals = { PAPAL_PEACE_MISSION_CHANCE = 100 } })
		peace_rounds(m, 4, 4)
		mission_issued(m, "mk_fact_france", PEACE .. "_mk_fact_sicily")
		peace_rounds(m, 5, 6)
		return m, env
	end
	local a, aenv = run(true)
	local b, benv = run(false)
	eq_log(b.log, a.log)
	eq_log(b.draws, a.draws)
	eq(benv.PAPAL_PEACE_LAST_ISSUED, { mk_fact_france = 4 })
	eq(aenv.PAPAL_PEACE_LAST_ISSUED, benv.PAPAL_PEACE_LAST_ISSUED)
end)
