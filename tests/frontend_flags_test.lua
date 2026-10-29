-- LUCK-1, IRON-1, CHAL-1 (C1): frontend options are read from each machine's local registry,
-- so in MP they may differ per machine. They must be forced off in MP, and keep working in SP.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local FACTIONS = { { name = "mk_fact_england", human = true }, { name = "mk_fact_france" } }

local function listener_names(m)
	local names = {}
	for _, list in pairs(m.listeners) do
		for _, l in ipairs(list) do table.insert(names, l.name) end
	end
	table.sort(names)
	return names
end

local function has_listener(m, pattern)
	for _, name in ipairs(listener_names(m)) do
		if name:find(pattern) then return true end
	end
	return false
end

-- Lucky Nations ------------------------------------------------------------------------

local function lucky(opts)
	local m = Mock.new({ multiplayer = opts.mp, new_game = opts.new_game, factions = FACTIONS })
	local env = Scenario.load(m, { "luckynations/main.lua" }, { registry = { SBOOL_LUCKY_NATIONS_ENABLED = opts.registry } })
	env.FactionIsAlive = function() return true end
	env.HasValue = function(t, v) for _, x in ipairs(t) do if x == v then return true end end return false end
	if opts.saved ~= nil then
		m.saved.LUCKY_NATIONS_ENABLED = opts.saved
		m.load()
	end
	env.Lucky_Nations_Initializer()
	return m, env
end

test("lucky nations: MP new game ignores the local registry flag", function()
	local m, env = lucky({ mp = true, new_game = true, registry = true })
	eq(env.LUCKY_NATIONS_ENABLED, false)
	ok(not has_listener(m, "Lucky_Nations"), "lucky nations listeners registered in MP")
	eq_log(m.log, {})
end)

test("lucky nations: MP loaded save with the flag on stays off", function()
	local m, env = lucky({ mp = true, new_game = false, saved = true })
	eq(env.LUCKY_NATIONS_ENABLED, false)
	ok(not has_listener(m, "Lucky_Nations"))
end)

test("lucky nations: SP behaviour unchanged when enabled", function()
	local m, env = lucky({ mp = false, new_game = true, registry = true })
	eq(env.LUCKY_NATIONS_ENABLED, true)
	ok(has_listener(m, "FactionTurnStart_Lucky_Nations"))
	eq_log(m.log, { { "apply_effect_bundle", "mk_bundle_lucky_nation", "mk_fact_france", 0 } })
end)

test("lucky nations: SP behaviour unchanged when disabled", function()
	local m = lucky({ mp = false, new_game = true, registry = false })
	ok(not has_listener(m, "Lucky_Nations"))
end)

-- Ironman --------------------------------------------------------------------------------

local function ironman(opts)
	local m = Mock.new({ multiplayer = opts.mp, new_game = opts.new_game, local_faction = "mk_fact_england", factions = FACTIONS })
	local env = Scenario.load(m, { "ironman/ironman.lua" }, { registry = { SBOOL_IRONMAN_ENABLED = opts.registry } })
	env.Get_DFN_Localisation = function(key) return "England" end
	if opts.saved ~= nil then
		m.saved.IRONMAN_ENABLED = opts.saved
		m.load()
	end
	env.Add_Ironman_Listeners()
	return m, env
end

test("ironman: MP new game ignores the local registry flag", function()
	local m, env = ironman({ mp = true, new_game = true, registry = true })
	eq(env.IRONMAN_ENABLED, false)
	ok(not has_listener(m, "Ironman"), "ironman listeners registered in MP")
	eq_log(m.log, {})
end)

test("ironman: MP loaded save with the flag on stays off", function()
	local m, env = ironman({ mp = true, new_game = false, saved = true })
	eq(env.IRONMAN_ENABLED, false)
	ok(not has_listener(m, "Ironman"))
end)

test("ironman: SP behaviour unchanged when enabled", function()
	local m, env = ironman({ mp = false, new_game = true, registry = true })
	eq(env.IRONMAN_ENABLED, true)
	ok(has_listener(m, "FactionTurnStart_Ironman"))
	eq_log(m.log, { { "disable_saving_game", true } })
end)

-- Challenges -----------------------------------------------------------------------------

local CHALLENGE_KEYS = { "judgement_day", "no_retreat", "this_is_total_war" }

local function challenges(opts)
	local registry = {}
	for _, k in ipairs(CHALLENGE_KEYS) do registry["SBOOL_challenge_" .. k] = opts.registry end
	local m = Mock.new({ multiplayer = opts.mp, new_game = opts.new_game, factions = FACTIONS })
	local env = Scenario.load(m, { "challenges/main.lua" }, { registry = registry })
	if opts.saved ~= nil then
		local saved = {}
		for _, k in ipairs(CHALLENGE_KEYS) do saved[k] = opts.saved end
		m.saved.CHALLENGES_ENABLED = saved
		env.LoadBooleanPairTable = function(context, key) return m.cm:load_value(key, {}, context) end
		m.load()
	end
	-- Record which challenge registrations happen without running their bodies.
	local added = {}
	env.Add_Challenge_Judgement_Day_Listeners = function() table.insert(added, "judgement_day") end
	env.Add_Challenge_No_Retreat_Listeners = function() table.insert(added, "no_retreat") end
	env.Add_Challenge_This_Is_Total_War_Listeners = function() table.insert(added, "this_is_total_war") end
	env.Challenge_Initializer()
	return added, env
end

test("challenges: MP new game ignores the local registry flags", function()
	local added, env = challenges({ mp = true, new_game = true, registry = true })
	eq(added, {})
	for _, k in ipairs(CHALLENGE_KEYS) do eq(env.CHALLENGES_ENABLED[k], false, k) end
end)

test("challenges: MP loaded save with challenges on stays off", function()
	local added = challenges({ mp = true, new_game = false, saved = true })
	eq(added, {})
end)

test("challenges: SP behaviour unchanged when enabled", function()
	local added = challenges({ mp = false, new_game = true, registry = true })
	eq(added, { "judgement_day", "no_retreat", "this_is_total_war" })
end)
