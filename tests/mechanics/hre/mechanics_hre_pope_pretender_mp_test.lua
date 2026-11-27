-- S-016: the Pope names a pretender in MP. The HRE emperor's turn start asks the College (Pope_Opposes_Emperor_Pope_College) whether
-- the Pope backs another realm against an Emperor out of his favour, and Assign_New_Pretender takes the Pope's realm. A human pick goes
-- through S-005's MP pretender offer, an AI pick is named at once. Machines differ in local faction and pairs() order.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local EMPEROR, BAVARIA, SAXONY = "mk_fact_hre", "mk_fact_bavaria", "mk_fact_saxony"
local FRANCE, SICILY, ENGLAND, PAPACY = "mk_fact_france", "mk_fact_sicily", "mk_fact_england", "mk_fact_papacy"
local MEMBERS = { EMPEROR, BAVARIA, SAXONY }
local ROUND = { EMPEROR, BAVARIA, SAXONY, FRANCE, SICILY, ENGLAND, PAPACY }
local NOMINATION = "mk_dilemma_hre_pretender_nomination"
local MISSING_REGIONS = { "att_reg_gallaecia_bracara", "att_reg_italia_fiorentia", "att_reg_liguria_segusio", "att_reg_liguria_genua",
	"att_reg_liguria_mediolanum", "att_reg_venetia_ravenna", "att_reg_venetia_verona" }

local function ordered_pairs(reverse)
	return function(t)
		local keys = {}
		for k in next, t do table.insert(keys, k) end
		table.sort(keys, function(a, b)
			if reverse then return tostring(a) > tostring(b) end
			return tostring(a) < tostring(b)
		end)
		local i = 0
		return function()
			i = i + 1
			if keys[i] ~= nil then return keys[i], t[keys[i]] end
		end, t, nil
	end
end

-- Sicily outweighs France and England on regions, so only the Pope's backing makes France the pick.
local function world(humans)
	local cat = "att_rel_chr_catholic"
	return {
		{ name = EMPEROR, human = humans[EMPEROR], religion = cat, leader_cqi = 1, regions = { "r_hre_1", "r_hre_2" } },
		{ name = BAVARIA, human = humans[BAVARIA], religion = cat, leader_cqi = 2, regions = { "r_bavaria" } },
		{ name = SAXONY, human = humans[SAXONY], religion = cat, leader_cqi = 3, regions = { "r_saxony" } },
		{ name = FRANCE, human = humans[FRANCE], religion = cat, leader_cqi = 4, regions = { "att_reg_gallia_lutetia" } },
		{ name = SICILY, human = humans[SICILY], religion = cat, leader_cqi = 5, regions = { "att_reg_italia_neapolis", "r_sicily_2", "r_sicily_3" } },
		{ name = ENGLAND, human = humans[ENGLAND], religion = cat, leader_cqi = 6, regions = { "att_reg_britannia_inferior_lindum" } },
		{ name = PAPACY, religion = cat, leader_cqi = 7, regions = { "att_reg_italia_roma" } },
	}
end

-- One machine with the Pope (favour and College, as in game; crusades and the pope UI stubbed) and the HRE.
local function machine(opts)
	local m = Mock.new({ multiplayer = opts.multiplayer ~= false, local_faction = opts.local_faction, turn = 2, seed = 11,
		factions = world(opts.humans), missing_regions = MISSING_REGIONS, missing_factions = { "nil" } })
	m.cm.make_region_visible_in_shroud = function() end
	m.cm.ui_root = function() return { Find = function() return nil end } end
	local modules = {
		["mechanics/pope/mechanics_pope_crusades"] = function() end,
		["mechanics/pope/mechanics_pope_ui"] = function(env)
			env.Open_Conclave_Panel_Pope_UI = function() return false end
			env.Remove_Conclave_Panel_Pope_UI = function() end
		end,
	}
	local env = Scenario.load(m, { "common/mk1212_common.lua", "common/mk1212_vassal_tracking.lua", "common/mk1212_mp_choice.lua",
		"mechanics/pope/mechanics_pope.lua", "mechanics/hre/mechanics_hre.lua" }, { modules = modules })
	if opts.pairs then env.pairs = ordered_pairs(opts.pairs == "reverse") end
	for _, name in ipairs({ "Enable_Decision", "Disable_Decision", "Remove_Decision" }) do
		env[name] = function(key, faction_name) table.insert(m.log, { name, key, faction_name }) end
	end
	env.FACTIONS_DFN_LEVEL = {}
	env.FACTIONS_TO_FACTIONS_VASSALIZED = {}
	env.errors = {}
	env.DebugLog = function(msg)
		if msg:find("Error") or msg:find("failed") then table.insert(env.errors, msg) end
	end
	env.Refresh_Region_Growths_Population = function() end

	env.mkHRE.factions_start = env.DeepCopy(MEMBERS)
	env.mkHRE.factions = env.DeepCopy(MEMBERS)
	env.mkHRE.factions_to_states_start = { [EMPEROR] = "emperor", [BAVARIA] = "loyal", [SAXONY] = "neutral" }
	env.mkHRE.elector_votes_start = {}
	env.mkHRE.historical_electors = { BAVARIA, SAXONY }
	env.mkHRE.regions = {}
	env.mkHRE.emperor_pretender_key = "nil"
	env.mkHRE.emperor_pretender_cooldown = 0
	env.mkHRE:Add_Faction_Listeners()

	env.FACTION_POPE_FAVOUR[EMPEROR] = opts.emperor_favour or 2
	env.Set_Papal_Controller(opts.backed or FRANCE)
	for i = #m.log, 1, -1 do m.log[i] = nil end
	return m, env
end

local function faction(m, key) return m.cm:model():world():faction_by_key(key) end

local function turn_start(m, env, key)
	local f = faction(m, key)
	env.FACTION_TURN = key
	table.insert(m.log, { "turn_start", key })
	m.fire("FactionTurnStart", { faction = function() return f end })
end

local function answer(m, key, choice)
	local f = faction(m, key)
	m.fire("DilemmaChoiceMadeEvent", { faction = function() return f end, dilemma = function() return NOMINATION end,
		choice = function() return choice end })
end

local function entries(log, name)
	local out = {}
	for _, e in ipairs(log) do
		if e[1] == name then table.insert(out, e) end
	end
	return out
end

-- The pretender state as a save restores it (SaveKeyPairTable's strings follow pairs() order, the loaded tables don't).
local function hre_state(env)
	local h = env.mkHRE
	return env.DeepCopy({ pretender = h.emperor_pretender_key, offer = h.mp_pretender_offer, offer_turn = h.mp_pretender_offer_turn,
		cooldown = h.emperor_pretender_cooldown, mission = h.emperor_mission_active, win_turn = h.emperor_mission_win_turn,
		states = h.factions_to_states, votes = h.elector_votes, state_cooldowns = h.faction_state_change_cooldowns,
		authority = h.imperial_authority, factions = h.factions })
end

local function round(m, env, turn)
	m.set_turn(turn)
	for _, key in ipairs(ROUND) do turn_start(m, env, key) end
end

test("S-016: a Pope who opposes the Emperor in MP names the same pretender and offers him on both machines", function()
	local function run(local_faction, order)
		local m, env = machine({ humans = { [BAVARIA] = true, [FRANCE] = true }, local_faction = local_faction, pairs = order })
		ok(env.Pope_Opposes_Emperor_Pope_College(EMPEROR), "the Pope does not oppose the Emperor")
		round(m, env, 2)
		local offer = { env.mkHRE.mp_pretender_offer, env.mkHRE.mp_pretender_offer_turn }
		answer(m, FRANCE, 0)
		round(m, env, 3)
		return m, env, offer
	end
	local a, env_a, offer_a = run(BAVARIA, "forward")
	local b, env_b, offer_b = run(FRANCE, "reverse")
	eq(offer_a, { FRANCE, 2 })
	eq(offer_b, offer_a)
	eq(entries(a.log, "trigger_dilemma"), { { "trigger_dilemma", FRANCE, NOMINATION } })
	eq(env_a.mkHRE.emperor_pretender_key, FRANCE)
	eq(env_b.mkHRE.emperor_pretender_key, FRANCE)
	eq(entries(a.log, "force_declare_war"), { { "force_declare_war", EMPEROR, FRANCE } })
	eq_log(a.log, b.log)
	eq_log(a.draws, b.draws)
	eq(hre_state(env_a), hre_state(env_b))
	eq(env_a.errors, {})
	eq(env_b.errors, {})
end)

test("S-016: an AI realm the Pope backs is named at the Emperor's turn and every human is told, the same on both machines", function()
	local function run(local_faction, order)
		local m, env = machine({ humans = { [BAVARIA] = true, [FRANCE] = true }, local_faction = local_faction, pairs = order, backed = ENGLAND })
		round(m, env, 2)
		return m, env
	end
	local a, env_a = run(BAVARIA, "forward")
	local b, env_b = run(FRANCE, "reverse")
	eq(env_a.mkHRE.emperor_pretender_key, ENGLAND)
	eq(env_a.mkHRE.mp_pretender_offer, "nil")
	eq(entries(a.log, "trigger_dilemma"), {})
	local told = {}
	for _, e in ipairs(entries(a.log, "show_message_event")) do
		if e[3] == "message_event_text_text_mk_event_hre_pretender_nominated_title" then table.insert(told, e[2]) end
	end
	eq(told, { BAVARIA, FRANCE })
	eq_log(a.log, b.log)
	eq_log(a.draws, b.draws)
	eq(hre_state(env_a), hre_state(env_b))
end)

test("S-016: with a human Emperor in MP, the other human the Pope backs is offered the claim", function()
	local function run(local_faction, order)
		local m, env = machine({ humans = { [EMPEROR] = true, [FRANCE] = true }, local_faction = local_faction, pairs = order })
		round(m, env, 2)
		return m, env
	end
	local a, env_a = run(EMPEROR, "forward")
	local b = run(FRANCE, "reverse")
	eq(env_a.mkHRE.emperor_pretender_key, "nil")
	eq(entries(a.log, "trigger_dilemma"), { { "trigger_dilemma", FRANCE, NOMINATION } })
	eq_log(a.log, b.log)
	eq_log(a.draws, b.draws)
end)

test("S-016: a human who refuses the Pope's claim in MP is not asked again: the Pope names an AI realm, as in SP", function()
	local function run(local_faction, order)
		local m, env = machine({ humans = { [EMPEROR] = true, [FRANCE] = true, [SICILY] = true }, local_faction = local_faction, pairs = order })
		env.FACTION_POPE_FAVOUR[FRANCE] = 6
		round(m, env, 2)
		answer(m, FRANCE, 1)
		round(m, env, 3)
		return m, env
	end
	local a, env_a = run(FRANCE, "forward")
	local b, env_b = run(SICILY, "reverse")
	eq(entries(a.log, "trigger_dilemma"), { { "trigger_dilemma", FRANCE, NOMINATION } })
	eq(env_a.FACTION_POPE_FAVOUR[FRANCE], 6) -- the Pope's own realm keeps its favour (Subtract_Pope_Favour)
	eq(env_a.mkHRE.emperor_pretender_key, ENGLAND)
	eq(env_a.mkHRE.mp_pretender_offer, "nil")
	eq_log(a.log, b.log)
	eq_log(a.draws, b.draws)
	eq(hre_state(env_a), hre_state(env_b))
end)

test("S-016: no pretender while the Emperor keeps the Pope's favour, or the See is vacant", function()
	local cases = {
		function(env) env.FACTION_POPE_FAVOUR[EMPEROR] = 4 end,
		function(env) env.CONCLAVE_VACANCY_TURN = 1 end,
		function(env) env.Set_Papal_Controller(PAPACY) end,
		function(env) env.PAPAL_FAVOUR_SYSTEM_ACTIVE = false end,
	}
	for i, change in ipairs(cases) do
		local m, env = machine({ humans = { [BAVARIA] = true, [FRANCE] = true }, local_faction = BAVARIA })
		change(env)
		round(m, env, 2)
		eq(env.mkHRE.mp_pretender_offer, "nil", "case " .. i)
		eq(env.mkHRE.emperor_pretender_key, "nil", "case " .. i)
		eq(entries(m.log, "trigger_dilemma"), {}, "case " .. i)
	end
end)

test("S-016: in SP a human Emperor still never gets a human pretender", function()
	local m, env = machine({ multiplayer = false, humans = { [EMPEROR] = true }, local_faction = EMPEROR, backed = SICILY })
	round(m, env, 2)
	eq(env.mkHRE.emperor_pretender_key, SICILY)
	eq(entries(m.log, "trigger_dilemma"), {})
end)
