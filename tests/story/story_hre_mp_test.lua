-- STORY-HRE: 1212's HRE and Sicily story runs in MP with HRE itself. The 10-turn realm peace, Sicily's war and the
-- pretender's mission are the same on every machine. Sicily's own crusade dilemma is gone (removed upstream in 25.11.26): every human
-- Catholic is asked by the crusade's own join dilemma (S-009).

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local SCRIPTS = { "common/mk1212_common.lua", "common/mk1212_vassal_tracking.lua", "common/mk1212_mp_choice.lua", "mechanics/hre/mechanics_hre.lua",
	"story/story_hre.lua", "story/story_sicily.lua" }
local WAR_DILEMMA = "mk_dilemma_story_sicily_war_with_hre"

local function machine(opts)
	opts = opts or {}
	local m = Mock.new({ multiplayer = opts.multiplayer ~= false, local_faction = opts.local_faction or "mk_fact_sicily", new_game = true, seed = 3,
		factions = {
			{ name = "mk_fact_hre", human = opts.hre_human, regions = { "r_hre" }, leader_cqi = 1 },
			{ name = "mk_fact_sicily", human = opts.sicily_human ~= false, regions = { "r_sic" }, leader_cqi = 2 },
			{ name = "mk_fact_bavaria", human = opts.bavaria_human ~= false, regions = { "r_bav" }, leader_cqi = 3 },
			{ name = "mk_fact_saxony", regions = { "r_sax" }, leader_cqi = 4 },
		} })
	local env = Scenario.load(m, SCRIPTS)
	env.mkHRE.factions_start = { "mk_fact_hre", "mk_fact_bavaria", "mk_fact_saxony" }
	env.CURRENT_CRUSADE_FACTIONS_JOINED = {}
	env.Add_HRE_Story_Events_Listeners()
	env.Add_Sicily_Story_Events_Listeners()
	return m, env
end

local function faction(m, key) return m.cm:model():world():faction_by_key(key) end

local function turn_start(m, key)
	local f = faction(m, key)
	m.fire("FactionTurnStart", { faction = function() return f end })
end

local function answer(m, key, dilemma, choice)
	local f = faction(m, key)
	m.fire("DilemmaChoiceMadeEvent", { faction = function() return f end, dilemma = function() return dilemma end, choice = function() return choice end })
end

local function count(log, name)
	local n = 0
	for _, e in ipairs(log) do
		if e[1] == name then n = n + 1 end
	end
	return n
end

local function run(local_faction)
	local m, env = machine({ local_faction = local_faction })
	for turn = 1, 12 do
		m.set_turn(turn)
		turn_start(m, "mk_fact_hre")
		turn_start(m, "mk_fact_sicily")
		if turn == 2 then answer(m, "mk_fact_sicily", WAR_DILEMMA, 0) end
	end
	return m, env
end

test("STORY-HRE: the realm peace, Sicily's war and the pretender's mission are the same on every machine", function()
	local a, env_a = run("mk_fact_sicily")
	local b = run("mk_fact_bavaria")
	eq_log(a.log, b.log)
	eq(count(a.log, "trigger_dilemma"), 1)
	eq(count(a.log, "trigger_mission"), 1)
	eq(count(a.log, "force_declare_war"), 1)
	eq(env_a.HRE_PEACE_COUNTDOWN, -1)
end)

test("STORY-HRE: on an old MP save the story skips new-game set-up and turn 2, and plays on the same on every machine", function()
	local function old(local_faction)
		local m = Mock.new({ multiplayer = true, local_faction = local_faction, new_game = false, turn = 30, seed = 3,
			factions = {
				{ name = "mk_fact_hre", regions = { "r_hre" }, leader_cqi = 1 },
				{ name = "mk_fact_sicily", human = true, regions = { "r_sic" }, leader_cqi = 2 },
				{ name = "mk_fact_bavaria", human = true, regions = { "r_bav" }, leader_cqi = 3 },
				{ name = "mk_fact_saxony", regions = { "r_sax" }, leader_cqi = 4 },
			} })
		local env = Scenario.load(m, SCRIPTS)
		env.mkHRE.factions_start = { "mk_fact_hre", "mk_fact_bavaria", "mk_fact_saxony" }
		env.CURRENT_CRUSADE_FACTIONS_JOINED = {}
		env.Add_HRE_Story_Events_Listeners()
		env.Add_Sicily_Story_Events_Listeners()
		for turn = 31, 42 do
			m.set_turn(turn)
			turn_start(m, "mk_fact_hre")
			turn_start(m, "mk_fact_sicily")
		end
		return m, env
	end
	local a, env_a = old("mk_fact_sicily")
	local b = old("mk_fact_bavaria")
	eq_log(a.log, b.log)
	eq(count(a.log, "trigger_dilemma"), 0)
	eq(count(a.log, "force_declare_war"), 0)
	eq(env_a.HRE_PEACE_COUNTDOWN, -1)
end)

test("STORY-HRE: on in MP, in story/main.lua, whenever the story is", function()
	local m = Mock.new({ multiplayer = true, new_game = true, factions = { { name = "mk_fact_hre" } } })
	local called = {}
	local stubs = {}
	for _, name in ipairs({ "story_aragon", "story_england", "story_france", "story_hungary", "story_reconquista", "story_teutonic_order", "story_world" }) do
		stubs["story/" .. name] = function() end
	end
	local env = Scenario.load(m, { "story/main.lua" }, { modules = stubs })
	env.STORY_EVENTS_ENABLED = true
	for _, name in ipairs({ "Aragon", "England", "France", "Hungary", "Reconquista", "HRE", "Sicily", "World" }) do
		env["Add_" .. name .. "_Story_Events_Listeners"] = function() table.insert(called, name) end
	end
	env.Story_Initializer()
	eq(called, { "Aragon", "England", "France", "Hungary", "Reconquista", "HRE", "Sicily", "World" })
end)

test("SSIC-2: given a Sicily campaign, when a crusade is under way, then no removed dilemma key is triggered", function()
	local REMOVED = { mk_dilemma_story_sicily_join_crusade = true, mk_dilemma_crusades_join_fifth_crusade = true }
	local function run_crusade(multiplayer, sicily_human)
		local m, env = machine({ multiplayer = multiplayer, sicily_human = sicily_human, bavaria_human = multiplayer })
		local excommunicated = {}
		env.Force_Excommunication = function(key) table.insert(excommunicated, key) end
		env.mkHRE.emperor_key = "mk_fact_sicily"
		env.CRUSADE_ACTIVE = true
		for turn = 5, 7 do
			m.set_turn(turn)
			turn_start(m, "mk_fact_sicily")
		end
		local removed = {}
		for _, e in ipairs(m.log) do
			if e[1] == "trigger_dilemma" and REMOVED[e[3]] then table.insert(removed, e[3]) end
		end
		return removed, excommunicated, env
	end
	for _, case in ipairs({ { true, true }, { false, true }, { true, false }, { false, false } }) do
		local removed, excommunicated, env = run_crusade(case[1], case[2])
		eq(removed, {})
		eq(excommunicated, {})
		eq(env.SICILY_BECAME_EMPEROR, true)
	end
end)
