-- AGS-1/AGS-2: agent starting skills (mechanics/mechanics_agent_skills.lua, new in 1212 25.11.26) in MP.
-- AGS-1: in MP a new agent's experience is not issued from CharacterCreated (it can fire at an AI turn, where a
-- script command is not known to reach every PC, Q11), but at the next human turn start, from saved state.
-- AGS-2: agents already on the map get their points once, at the first human turn start of a new MP game or
-- after loading an MP save made before this fix. SP unchanged.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local SCRIPTS = { "common/mk1212_localisation_lists.lua", "common/mk1212_common.lua", "mechanics/mechanics_agent_skills.lua" }

local function on_map()
	return {
		{ cqi = 11, type = "spy", rank = 1 },
		{ cqi = 12, type = "dignitary", rank = 1 },
		{ cqi = 13, type = "champion", rank = 3 },
		{ cqi = 14, type = "general", rank = 1 },
	}
end

local function machine(opts)
	local m = Mock.new({ multiplayer = opts.multiplayer, new_game = opts.new_game, local_faction = opts.local_faction or "mk_fact_a",
		factions = {
			{ name = "mk_fact_a", human = true },
			{ name = "mk_fact_b", human = opts.multiplayer },
			{ name = "mk_fact_ai", character_details = opts.agents or {} },
		} })
	local env = Scenario.load(m, SCRIPTS, { original = opts.original })
	m.saved = opts.saved or {}
	if opts.saved then m.load() end
	return m, env
end

local function faction(m, key) return m.cm:model():world():faction_by_key(key) end

local function turn_start(m, key)
	local f = faction(m, key)
	table.insert(m.log, { "event", "FactionTurnStart", key })
	m.fire("FactionTurnStart", { faction = function() return f end })
end

-- The engine creates an agent for mk_fact_ai and fires CharacterCreated.
local function create_agent(m, agents, agent)
	table.insert(agents, agent)
	table.insert(m.log, { "event", "CharacterCreated", agent.cqi })
	local character = m.cm:model():character_for_command_queue_index(agent.cqi)
	m.fire("CharacterCreated", { character = function() return character end })
end

local function experience(m)
	local out = {}
	for _, e in ipairs(m.log) do
		if e[1] == "add_agent_experience" then table.insert(out, { e[2], e[3] }) end
	end
	return out
end

-- An MP game that has already handed out the points to the agents on the map.
local CURRENT_SAVE = { AGENT_SKILLS_EXISTING_DONE = true }

test("AGS-1 MP: an agent created at an AI turn gets the same experience commands on both machines, at the next human turn start", function()
	local function play(local_faction)
		local agents = {}
		local m, env = machine({ multiplayer = true, local_faction = local_faction, agents = agents, saved = CURRENT_SAVE })
		env.Add_Agent_Skills_Listeners()
		turn_start(m, "mk_fact_ai")
		create_agent(m, agents, { cqi = 21, type = "spy", rank = 1 })
		create_agent(m, agents, { cqi = 22, type = "general", rank = 1 })
		table.insert(m.log, { "mark", "ai turn done", #experience(m) })
		turn_start(m, "mk_fact_a")
		turn_start(m, "mk_fact_b")
		return m
	end
	local host, client = play("mk_fact_a"), play("mk_fact_b")
	eq_log(host.log, client.log)
	eq_log(host.draws, client.draws)
	eq(experience(host), { { "character_cqi:21", 8 } })
	local at_ai_turn
	for _, e in ipairs(host.log) do
		if e[1] == "mark" then at_ai_turn = e[3] end
	end
	eq(at_ai_turn, 0)
end)

test("AGS-1 MP: an agent created before a save gets its experience after the load, as on the machine that kept playing", function()
	local kept_agents = {}
	local kept, kept_env = machine({ multiplayer = true, agents = kept_agents, saved = CURRENT_SAVE })
	kept_env.Add_Agent_Skills_Listeners()
	create_agent(kept, kept_agents, { cqi = 31, type = "dignitary", rank = 1 })
	kept.save()

	local loaded, loaded_env = machine({ multiplayer = true, local_faction = "mk_fact_b", agents = { { cqi = 31, type = "dignitary", rank = 1 } },
		saved = kept.saved })
	loaded_env.Add_Agent_Skills_Listeners()

	kept.log, loaded.log = {}, {}
	turn_start(kept, "mk_fact_a")
	turn_start(loaded, "mk_fact_a")
	eq_log(kept.log, loaded.log)
	eq(experience(loaded), { { "character_cqi:31", 8 } })
end)

test("AGS-1 MP: an agent that is gone by the next human turn start is skipped", function()
	local agents = {}
	local m, env = machine({ multiplayer = true, agents = agents, saved = CURRENT_SAVE })
	env.Add_Agent_Skills_Listeners()
	create_agent(m, agents, { cqi = 41, type = "champion", rank = 1 })
	create_agent(m, agents, { cqi = 42, type = "spy", rank = 1 })
	m.remove_character(41)
	turn_start(m, "mk_fact_a")
	eq(experience(m), { { "character_cqi:42", 8 } })
end)

test("AGS-2 MP: loading an old MP save gives the agents already on the map their starting skills once", function()
	local m, env = machine({ multiplayer = true, agents = on_map(), saved = {} })
	env.Add_Agent_Skills_Listeners()
	eq(experience(m), {})
	turn_start(m, "mk_fact_a")
	turn_start(m, "mk_fact_b")
	eq(experience(m), { { "character_cqi:11", 8 }, { "character_cqi:12", 8 } })

	m.save()
	local again, again_env = machine({ multiplayer = true, agents = on_map(), saved = m.saved })
	again_env.Add_Agent_Skills_Listeners()
	turn_start(again, "mk_fact_a")
	eq(experience(again), {})
end)

test("AGS-2 MP: an agent created between an old save's load and the first human turn start gets its points once", function()
	local agents = on_map()
	local m, env = machine({ multiplayer = true, agents = agents, saved = {} })
	env.Add_Agent_Skills_Listeners()
	create_agent(m, agents, { cqi = 15, type = "spy", rank = 1 })
	turn_start(m, "mk_fact_a")
	eq(experience(m), { { "character_cqi:11", 8 }, { "character_cqi:12", 8 }, { "character_cqi:15", 8 } })
end)

test("AGS-2 MP: a new MP game gives the agents on the map their points at the first human turn start, not at start-up", function()
	local m, env = machine({ multiplayer = true, new_game = true, agents = on_map() })
	env.Add_Agent_Skills_Listeners()
	eq(experience(m), {})
	turn_start(m, "mk_fact_ai")
	eq(experience(m), {})
	turn_start(m, "mk_fact_a")
	turn_start(m, "mk_fact_b")
	eq(experience(m), { { "character_cqi:11", 8 }, { "character_cqi:12", 8 } })
end)

local function sp_run(original, opts)
	local agents = opts.agents or {}
	local m, env = machine({ multiplayer = false, new_game = opts.new_game, original = original, agents = agents, saved = opts.saved })
	env.Add_Agent_Skills_Listeners()
	turn_start(m, "mk_fact_ai")
	create_agent(m, agents, { cqi = 51, type = "spy", rank = 1 })
	turn_start(m, "mk_fact_a")
	return m
end

test("AGS SP: a new campaign and its new agents get their points as in original/", function()
	local src, base = sp_run(false, { new_game = true, agents = on_map() }), sp_run(true, { new_game = true, agents = on_map() })
	eq_log(src.log, base.log)
	eq(experience(src), { { "character_cqi:11", 8 }, { "character_cqi:12", 8 }, { "character_cqi:51", 8 } })
end)

test("AGS SP: a loaded save gives the agents on the map nothing, as in original/", function()
	local src, base = sp_run(false, { agents = on_map(), saved = {} }), sp_run(true, { agents = on_map(), saved = {} })
	eq_log(src.log, base.log)
	eq(experience(src), { { "character_cqi:51", 8 } })
end)
