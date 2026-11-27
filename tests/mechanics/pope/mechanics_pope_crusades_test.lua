-- Crusades in MP (CRUS-1..11): the crusade runs identically on every PC. Each determinism test runs the same scenario on
-- two machines that differ only in their local faction (and, where it matters, difficulty). SP is compared against
-- 1212's original script.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local CATHOLIC = "att_rel_chr_catholic"
local SUNNI = "att_rel_semitic_paganism"
local CAIRO = "att_reg_aegyptus_oxyrhynchus"
local JERUSALEM = "att_reg_palaestinea_aelia_capitolina"
local ATTACK_KEY = "mk_mission_crusades_take_cairo_fifth_crusade"
local DEFENSE_KEY = "mk_mission_crusades_defense_cairo"
local OWNED_DILEMMA = "mk_dilemma_crusades_owned_target"

local function world(opts)
	return {
		{ name = "mk_fact_france", human = true, religion = CATHOLIC, regions = opts.france_regions or { "r_fr" }, leader_cqi = 11, forces = opts.france_forces or { { cqi = 11, x = 1, y = 1, units = 8 } } },
		{ name = "mk_fact_hungary", human = opts.hungary_ai ~= true, religion = CATHOLIC, regions = opts.hungary_regions or { "r_hu" }, leader_cqi = 21, forces = { { cqi = 21, x = 2, y = 2, units = 8 } } },
		{ name = "mk_fact_papacy", religion = CATHOLIC, regions = { "r_rome" } },
		{ name = "mk_fact_jerusalem", religion = CATHOLIC, regions = { "att_reg_syria_antiochia" } },
		{ name = "mk_fact_sweden", religion = CATHOLIC, regions = { "r_a", "r_b", "r_c", "r_d" } },
		{ name = "mk_fact_ayyubids", human = opts.target_human == true, religion = SUNNI, regions = opts.target_regions or { "att_reg_aegyptus_alexandria", CAIRO, JERUSALEM } },
	}
end

local function machine(opts)
	opts = opts or {}
	local factions = world(opts)
	local m = Mock.new({ multiplayer = opts.multiplayer ~= false, local_faction = opts.local_faction or "mk_fact_france",
		turn = opts.turn or 11, new_game = opts.new_game ~= false, difficulty = opts.difficulty, factions = factions })
	local scripts = { "common/mk1212_common.lua", "mechanics/pope/mechanics_pope_lists.lua", "mechanics/pope/mechanics_pope_crusades.lua" }
	if not opts.original then table.insert(scripts, 2, "common/mk1212_mp_choice.lua") end
	if opts.favour then table.insert(scripts, "mechanics/pope/mechanics_pope_favour.lua") end
	local env = Scenario.load(m, scripts, { original = opts.original, math_seed = opts.math_seed })
	env.PAPAL_FAVOUR_SYSTEM_ACTIVE = true
	env.POPE_CONTROLLING_FACTION = "mk_fact_papacy"
	env.PAPAL_STATES_KEY = "mk_fact_papacy"
	env.FACTION_EXCOMMUNICATED = {}
	env.FACTIONS_TO_FACTIONS_VASSALIZED = {}
	env.Pope_Turns_Per_Year = function() return 2 end -- mechanics_pope.lua, at 2 turns per year
	env.SpawnValidSettlement = function() return false end
	env.PopulateCrusaderRecruitmentPanel = function() table.insert(m.log, { "PopulateCrusaderRecruitmentPanel" }) end
	env.Cutscene_Play = function(name) table.insert(m.log, { "Cutscene_Play", name }) end
	env.Add_Pope_Favour = function(faction, amount, reason) table.insert(m.log, { "Add_Pope_Favour", faction, amount, reason }) end
	env.Subtract_Pope_Favour = function(faction, amount, reason) table.insert(m.log, { "Subtract_Pope_Favour", faction, amount, reason }) end
	env.Update_Pope_Favour = function(faction) table.insert(m.log, { "Update_Pope_Favour", faction:name() }) end
	env.Remove_Excommunication_Manual = function(faction) table.insert(m.log, { "Remove_Excommunication_Manual", faction }) end
	env.Transfer_Region_To_Faction = function(region, faction) table.insert(m.log, { "Transfer_Region_To_Faction", region, faction }) end
	m.env = env
	if not opts.original then env.Add_MP_Choice_Listeners() end
	if opts.saved then m.saved = opts.saved m.load() end
	env.Add_Crusade_Event_Listeners()
	return m, env, factions
end

local function faction(m, key) return m.cm:model():world():faction_by_key(key) end

local function turn_start(m, key)
	local f = faction(m, key)
	m.env.FACTION_TURN = key -- common's listener does this first in game
	m.fire("FactionTurnStart", { faction = function() return f end })
end

local function begin(m, env)
	env.NEXT_CRUSADE_MESSAGE_TURN = -1
	turn_start(m, "mk_fact_france")
end

local function garrison(m, region_key, faction_key)
	local character = {
		has_region = function() return true end,
		region = function() return { name = function() return region_key end } end,
		faction = function() return faction(m, faction_key) end,
	}
	m.fire("CharacterEntersGarrison", { character = function() return character end })
end

local function dilemma_choice(m, faction_key, dilemma, choice)
	m.fire("DilemmaChoiceMadeEvent", { faction = function() return faction(m, faction_key) end,
		dilemma = function() return dilemma end, choice = function() return choice end })
end

local function calls(m, name)
	local out = {}
	for _, e in ipairs(m.log) do
		if e[1] == name then table.insert(out, e) end
	end
	return out
end

local function two_machines(run, opts)
	local result = {}
	for i, local_faction in ipairs((opts or {}).locals or { "mk_fact_france", "mk_fact_hungary" }) do
		local o = {}
		for k, v in pairs(opts or {}) do o[k] = v end
		o.local_faction = local_faction
		o.math_seed = i * 7919 -- each PC's math.random differs
		local m, env, factions = machine(o)
		run(m, env, factions)
		table.insert(result, m)
	end
	return result[1], result[2]
end

local function same(run, opts)
	local a, b = two_machines(run, opts)
	eq_log(a.log, b.log)
	eq_log(a.draws, b.draws)
	return a
end

test("CRUS-1: an AI target: both PCs keep the attack mission key and issue no defence mission", function()
	local env_a, env_b
	local a, b = two_machines(function(m, env)
		begin(m, env)
		if env_a then env_b = env else env_a = env end
	end)
	eq_log(a.log, b.log)
	eq(env_a.CURRENT_CRUSADE_MISSION_KEY, ATTACK_KEY)
	eq(env_b.CURRENT_CRUSADE_MISSION_KEY, ATTACK_KEY)
	eq(#calls(a, "trigger_mission"), 0)
end)

test("CRUS-1: a human target gets the defence mission on every PC, and the attack key stays for those who join", function()
	local envs = {}
	local a = same(function(m, env)
		begin(m, env)
		table.insert(envs, env)
	end, { target_human = true })
	eq_log(calls(a, "trigger_mission"), { { "trigger_mission", "mk_fact_ayyubids", DEFENSE_KEY } })
	eq(envs[1].CURRENT_CRUSADE_MISSION_KEY, ATTACK_KEY)
	eq(envs[1].CURRENT_CRUSADE_DEFENSE_MISSION_KEY, DEFENSE_KEY)
end)

test("CRUS-1: the defence mission failing cannot re-enter End_Crusade, which fails it itself", function()
	local m, env = machine({ target_human = true })
	begin(m, env)
	m.fire("MissionFailed", { faction = function() return faction(m, "mk_fact_ayyubids") end,
		mission = function() return { mission_record_key = function() return DEFENSE_KEY end } end })
	eq(env.CRUSADE_ACTIVE, true)
end)

test("CRUS-1: a random crusade against a human uses that target's attack and defence keys", function()
	local m, env = machine({ target_human = true })
	env.CURRENT_CRUSADE = 5
	env.NEXT_CRUSADE_MESSAGE_TURN = -1
	env.CRUSADE_REGIONS = { [CAIRO] = 2500 }
	turn_start(m, "mk_fact_france")
	eq(env.CURRENT_CRUSADE_MISSION_KEY, "mk_mission_crusades_take_aegyptus_oxyrhynchus")
	eq_log(calls(m, "trigger_mission"), { { "trigger_mission", "mk_fact_ayyubids", "mk_mission_crusades_defense_aegyptus_oxyrhynchus" } })
end)

test("CRUS-1: the end of a crusade resolves a human owner's own defence mission key", function()
	local function ended(reason)
		local m, env = machine({ target_human = true })
		begin(m, env)
		env.End_Crusade(reason)
		return calls(m, "override_mission_succeeded_status")
	end
	eq_log(ended("lost"), { { "override_mission_succeeded_status", "mk_fact_ayyubids", DEFENSE_KEY, true } })
	eq_log(ended("aborted"), { { "override_mission_succeeded_status", "mk_fact_ayyubids", DEFENSE_KEY, false } })
end)

test("CRUS-3: the reveal and the crusade messages reach every human, on every PC", function()
	local a = same(function(m, env) begin(m, env) end)
	eq_log(calls(a, "make_region_seen_in_shroud"), {
		{ "make_region_seen_in_shroud", "mk_fact_france", CAIRO },
		{ "make_region_seen_in_shroud", "mk_fact_hungary", CAIRO },
	})
	local seen = {}
	for _, e in ipairs(calls(a, "show_message_event")) do seen[e[2]] = true end
	eq(seen, { mk_fact_france = true, mk_fact_hungary = true })
end)

test("CRUS-3: the preliminary and aborted messages reach every human, whichever turn starts first", function()
	local a = same(function(m, env) turn_start(m, "mk_fact_france") end, { turn = 7 })
	eq(#calls(a, "show_message_event"), 2)
	local b = same(function(m, env, factions)
		env.NEXT_CRUSADE_MESSAGE_TURN = -1
		factions[6].religion = CATHOLIC
		turn_start(m, "mk_fact_france")
	end)
	eq(#calls(b, "show_message_event"), 2)
end)

test("CRUS-4: the random target is walked in sorted key order", function()
	local function draws(order)
		local m, env = machine()
		env.CRUSADE_REGIONS = {}
		for _, key in ipairs(order) do env.CRUSADE_REGIONS[key] = 2500 end
		env.GetCrusadeTarget_Crusades()
		return m.draws, env
	end
	local keys = { "att_reg_aegyptus_alexandria", CAIRO, JERUSALEM }
	local a = draws(keys)
	local b = draws({ keys[3], keys[1], keys[2] })
	eq_log(a, b)
end)

test("CRUS-4: with equal weights and every roll failing, the fallback is the first key in sorted order", function()
	local m, env = machine()
	env.CRUSADE_REGIONS = { [CAIRO] = 2500, [JERUSALEM] = 2500, ["att_reg_aegyptus_alexandria"] = 2500 }
	m.model.random_percent = function() return false end
	eq(env.GetCrusadeTarget_Crusades(), "att_reg_aegyptus_alexandria")
end)

test("CRUS-2: taking Jerusalem resolves the mission holder, whichever PC it is, and hands over at a model event", function()
	local a = same(function(m, env)
		env.CURRENT_CRUSADE_TARGET_OWNER = "mk_fact_ayyubids"
		env.CURRENT_CRUSADE_TARGET = CAIRO
		dilemma_choice(m, "mk_fact_hungary", OWNED_DILEMMA, 2)
		m.set_war("mk_fact_hungary", "mk_fact_ayyubids", true)
		garrison(m, JERUSALEM, "mk_fact_hungary")
		m.run_timers()
		turn_start(m, "mk_fact_sweden")
	end)
	eq_log(calls(a, "override_mission_succeeded_status"), { { "override_mission_succeeded_status", "mk_fact_hungary", "mk_mission_crusades_take_jerusalem_dilemma", true } })
	eq_log(calls(a, "force_make_peace"), { { "force_make_peace", "mk_fact_ayyubids", "mk_fact_hungary" } })
	eq_log(calls(a, "Transfer_Region_To_Faction"), { { "Transfer_Region_To_Faction", JERUSALEM, "mk_fact_jerusalem" } })
	eq(#calls(a, "add_time_trigger"), 0)
end)

test("CRUS-2: at turn start, a human owning Jerusalem without the mission does not complete it", function()
	local a = same(function(m, env)
		env.MISSION_TAKE_JERUSALEM_ACTIVE = true
		env.MISSION_TAKE_JERUSALEM_FACTION = "mk_fact_hungary"
		env.CURRENT_CRUSADE_TARGET_OWNER = "mk_fact_ayyubids"
		turn_start(m, "mk_fact_france")
	end, { france_regions = { JERUSALEM }, target_regions = { CAIRO } })
	eq(#calls(a, "override_mission_succeeded_status"), 0)
end)

test("CRUS-2: at turn start, the mission holder owning Jerusalem completes it", function()
	local a = same(function(m, env)
		env.MISSION_TAKE_JERUSALEM_ACTIVE = true
		env.MISSION_TAKE_JERUSALEM_FACTION = "mk_fact_hungary"
		env.CURRENT_CRUSADE_TARGET_OWNER = "mk_fact_ayyubids"
		turn_start(m, "mk_fact_hungary")
	end, { hungary_regions = { JERUSALEM }, target_regions = { CAIRO } })
	eq_log(calls(a, "override_mission_succeeded_status"), { { "override_mission_succeeded_status", "mk_fact_hungary", "mk_mission_crusades_take_jerusalem_dilemma", true } })
end)

test("CRUS-5: a pending Jerusalem transfer survives a save and load", function()
	local m, env = machine()
	env.CRUSADE_JERUSALEM_TRANSFER_PENDING = true
	m.save()
	local m2 = machine({ saved = m.saved, new_game = false })
	turn_start(m2, "mk_fact_sweden")
	eq_log(calls(m2, "Transfer_Region_To_Faction"), { { "Transfer_Region_To_Faction", JERUSALEM, "mk_fact_jerusalem" } })
	turn_start(m2, "mk_fact_sweden")
	eq(#calls(m2, "Transfer_Region_To_Faction"), 1)
end)

test("CRUS-7: a win resolves every joined human's mission, on every PC", function()
	local a = same(function(m, env)
		begin(m, env)
		table.insert(env.CURRENT_CRUSADE_FACTIONS_JOINED, "mk_fact_france")
		table.insert(env.CURRENT_CRUSADE_FACTIONS_JOINED, "mk_fact_hungary")
		garrison(m, CAIRO, "mk_fact_france")
	end)
	eq_log(calls(a, "override_mission_succeeded_status"), {
		{ "override_mission_succeeded_status", "mk_fact_france", ATTACK_KEY, true },
		{ "override_mission_succeeded_status", "mk_fact_hungary", ATTACK_KEY, true },
	})
end)

test("CRUS-7: a human who did not join is not resolved, and an AI capture still resolves the humans who joined", function()
	local a = same(function(m, env)
		begin(m, env)
		table.insert(env.CURRENT_CRUSADE_FACTIONS_JOINED, "mk_fact_hungary")
		garrison(m, CAIRO, "mk_fact_sweden")
	end)
	eq_log(calls(a, "override_mission_succeeded_status"), { { "override_mission_succeeded_status", "mk_fact_hungary", ATTACK_KEY, true } })
end)

test("CRUS-7: the timeout fails every joined human's mission", function()
	local a = same(function(m, env)
		begin(m, env)
		table.insert(env.CURRENT_CRUSADE_FACTIONS_JOINED, "mk_fact_france")
		table.insert(env.CURRENT_CRUSADE_FACTIONS_JOINED, "mk_fact_hungary")
		env.script_error = function() end -- these join offers stay unanswered, so they are reported as lost
		m.set_turn(31)
		turn_start(m, "mk_fact_france")
	end)
	eq_log(calls(a, "override_mission_succeeded_status"), {
		{ "override_mission_succeeded_status", "mk_fact_france", ATTACK_KEY, false },
		{ "override_mission_succeeded_status", "mk_fact_hungary", ATTACK_KEY, false },
	})
end)

test("CRUS-7: when one human's mission expires, every other joined human's mission is failed too, after the end", function()
	local a = same(function(m, env)
		begin(m, env)
		env.CURRENT_CRUSADE_FACTIONS_JOINED = { "mk_fact_france", "mk_fact_hungary" }
		m.fire("MissionFailed", { faction = function() return faction(m, "mk_fact_france") end,
			mission = function() return { mission_record_key = function() return ATTACK_KEY end } end })
		eq(env.CRUSADE_ACTIVE, false)
	end)
	eq_log(calls(a, "override_mission_succeeded_status"), { { "override_mission_succeeded_status", "mk_fact_hungary", ATTACK_KEY, false } })
	local ended, overridden
	for i, e in ipairs(a.log) do
		if e[1] == "apply_effect_bundle" and e[2] == "mk_bundle_crusade_failure" then ended = ended or i end
		if e[1] == "override_mission_succeeded_status" then overridden = i end
	end
	ok(ended and overridden > ended, "the mission failed before End_Crusade: it could re-enter MissionFailed_Crusades")
end)

test("CRUS-7: against a human target the timeout fails the joined humans' attack missions too", function()
	local a = same(function(m, env)
		begin(m, env)
		env.CURRENT_CRUSADE_FACTIONS_JOINED = { "mk_fact_france" }
		env.script_error = function() end -- these join offers stay unanswered, so they are reported as lost
		m.set_turn(31)
		turn_start(m, "mk_fact_france")
	end, { target_human = true })
	eq_log(calls(a, "override_mission_succeeded_status"), {
		{ "override_mission_succeeded_status", "mk_fact_ayyubids", DEFENSE_KEY, true },
		{ "override_mission_succeeded_status", "mk_fact_france", ATTACK_KEY, false },
	})
end)

test("CRUS-8: the owned-target dilemma starting on one PC leaves the saved flag alone in MP", function()
	local m, env = machine()
	m.fire("DillemaOrIncidentStarted", { string = OWNED_DILEMMA })
	eq(env.CRUSADE_END_EVENT_OPEN, false)
end)

test("CRUS-8: the owned-target dilemma's impossible choices are greyed on the answering PC only", function()
	local m, env = machine({ local_faction = "mk_fact_hungary" })
	local states = {}
	env.find_uicomponent_by_table = function(_, path)
		return { SetState = function(_, state) table.insert(states, { path[4], state }) end }
	end
	env.CURRENT_CRUSADE_TARGET_OWNED_REGIONS = { CAIRO }
	m.fire("PanelOpenedCampaign", { string = "events" })
	eq(states, {})
	m.fire("DillemaOrIncidentStarted", { string = OWNED_DILEMMA })
	m.fire("PanelOpenedCampaign", { string = "events" })
	eq(states, { { "dilemma4_window", "inactive" }, { "dilemma3_window", "inactive" } })
	eq(#m.log, 0)
end)

test("CRUS-9: defence armies are killed queued, at the next human turn start, not at the end of the crusade", function()
	local a = same(function(m, env)
		begin(m, env)
		env.CRUSADE_DEFENSIVE_FORCES = { 901 }
		env.End_Crusade("aborted")
		eq(#calls(m, "kill_character"), 0)
		turn_start(m, "mk_fact_sweden")
		eq(#calls(m, "kill_character"), 0)
		turn_start(m, "mk_fact_hungary")
	end)
	eq_log(calls(a, "kill_character"), { { "kill_character", "character_cqi:901", true, true } })
end)

test("CRUS-9: a pending purge survives a save and load and runs once", function()
	local m, env = machine()
	env.CRUSADE_DEFENSIVE_FORCES = { 901 }
	env.CRUSADE_DEFENSIVE_PURGE_PENDING = true
	m.save()
	local m2 = machine({ saved = m.saved, new_game = false })
	turn_start(m2, "mk_fact_hungary")
	turn_start(m2, "mk_fact_france")
	eq(#calls(m2, "kill_character"), 1)
end)

test("CRUS-10: defence army experience uses Normal in MP, whatever each player's difficulty", function()
	local function run(local_faction, difficulty)
		local m, env = machine({ local_faction = local_faction, difficulty = difficulty })
		env.Crusade_Defense_Force(901)
		return m
	end
	local a, b = run("mk_fact_france", 0), run("mk_fact_hungary", -3)
	eq_log(a.log, b.log)
	eq_log(calls(a, "award_experience_level"), { { "award_experience_level", "character_cqi:901", 2 } })
end)

test("CRUS-11: the owned-target dilemma waits for the owner's own turn when the crusade ends in another's", function()
	local function ended_at(m, env)
		env.CRUSADE_ACTIVE = true
		env.CURRENT_CRUSADE = 5
		env.CURRENT_CRUSADE_TARGET = CAIRO
		env.CURRENT_CRUSADE_TARGET_OWNER = "mk_fact_ayyubids"
		env.CURRENT_CRUSADE_FACTIONS_JOINED = { "mk_fact_hungary" }
		env.Crusade_Issue_Owned_Target_Dilemma("mk_fact_hungary")
	end
	local a = same(function(m, env)
		turn_start(m, "mk_fact_france")
		ended_at(m, env)
		eq(#calls(m, "trigger_dilemma"), 0)
		turn_start(m, "mk_fact_sweden")
		eq(#calls(m, "trigger_dilemma"), 0)
		turn_start(m, "mk_fact_hungary")
		turn_start(m, "mk_fact_hungary")
	end)
	eq_log(calls(a, "trigger_dilemma"), { { "trigger_dilemma", "mk_fact_hungary", OWNED_DILEMMA } })
end)

test("CRUS-11: End_Crusade itself defers the dilemma for a human who took the target in another's turn", function()
	local a = same(function(m, env)
		turn_start(m, "mk_fact_france")
		env.CRUSADE_ACTIVE = true
		env.CURRENT_CRUSADE = 5
		env.CURRENT_CRUSADE_TARGET = CAIRO
		env.CURRENT_CRUSADE_TARGET_OWNER = "mk_fact_ayyubids"
		env.CURRENT_CRUSADE_FACTIONS_JOINED = { "mk_fact_hungary" }
		env.End_Crusade("won")
		eq(#calls(m, "trigger_dilemma"), 0)
		turn_start(m, "mk_fact_hungary")
	end, { hungary_regions = { CAIRO }, target_regions = { "att_reg_aegyptus_alexandria", JERUSALEM } })
	eq_log(calls(a, "trigger_dilemma"), { { "trigger_dilemma", "mk_fact_hungary", OWNED_DILEMMA } })
end)

test("CRUS-11: the dilemma is issued at once in the owner's own turn", function()
	local m, env = machine()
	turn_start(m, "mk_fact_hungary")
	env.Crusade_Issue_Owned_Target_Dilemma("mk_fact_hungary")
	eq_log(calls(m, "trigger_dilemma"), { { "trigger_dilemma", "mk_fact_hungary", OWNED_DILEMMA } })
end)

test("MP: a religion change only ends the mission of the human who holds it", function()
	local a = same(function(m, env)
		env.MISSION_TAKE_JERUSALEM_ACTIVE = true
		env.MISSION_TAKE_JERUSALEM_FACTION = "mk_fact_hungary"
		env.CURRENT_CRUSADE_TARGET_OWNER = "mk_fact_ayyubids"
		m.fire("FactionReligionConverted", { faction = function() return faction(m, "mk_fact_france") end })
	end)
	eq(#calls(a, "cancel_custom_mission"), 0)
end)

test("MP: in the favour script too, a human's religion change only ends the mission of the human who holds it", function()
	local m, env = machine({ favour = true })
	env.PAPAL_FAVOUR_SYSTEM_ACTIVE = true
	env.FACTION_POPE_FAVOUR = { mk_fact_france = 5 }
	env.Remove_Decision = function() end
	env.MISSION_TAKE_JERUSALEM_ACTIVE = true
	env.MISSION_TAKE_JERUSALEM_FACTION = "mk_fact_hungary"
	local france = faction(m, "mk_fact_france")
	m.factions_changed = true
	env.FactionReligionConverted_Pope({ faction = function()
		return setmetatable({ state_religion = function() return SUNNI end }, { __index = france })
	end })
	eq(env.MISSION_TAKE_JERUSALEM_ACTIVE, true)
end)

test("MP: after a crusade, the old target owner turning Catholic does not end it a second time", function()
	local m, env = machine({ favour = true })
	env.PAPAL_FAVOUR_SYSTEM_ACTIVE = true
	env.Update_Pope_Favour = function() end
	begin(m, env)
	env.End_Crusade("aborted")
	local start = env.NEXT_CRUSADE_START_TURN
	local messages = #calls(m, "show_message_event")
	local owner = faction(m, "mk_fact_ayyubids")
	env.FactionReligionConverted_Pope({ faction = function()
		return setmetatable({ state_religion = function() return CATHOLIC end }, { __index = owner })
	end })
	eq(#calls(m, "show_message_event"), messages)
	eq(env.NEXT_CRUSADE_START_TURN, start)
end)

-- Every listener and path that runs in MP, compared across the two PCs (PLAYBOOK, MP-READY).
local function battle(m, attacker_key, defender_key, attacker_won)
	local function side(key, won)
		return { faction = function() return faction(m, key) end, won_battle = function() return won end }
	end
	m.pending_battle = {
		has_attacker = function() return true end, has_defender = function() return true end,
		attacker_battle_result = function() return attacker_won and "heroic_victory" or "crushing_defeat" end,
		defender_battle_result = function() return attacker_won and "crushing_defeat" or "heroic_victory" end,
		attacker = function() return side(attacker_key, attacker_won) end,
		defender = function() return side(defender_key, not attacker_won) end,
	}
end

local function general(m, faction_key, cqi, is_leader)
	return {
		cqi = function() return cqi end,
		has_military_force = function() return true end,
		military_force = function() return { command_queue_index = function() return cqi end } end,
		faction = function() return faction(m, faction_key) end,
		allied_with = function() return false end,
		is_faction_leader = function() return is_leader end,
		trait_level = function() return 0 end,
	}
end

test("battles: crusaders and defenders get the same traits on every PC, from either battle event", function()
	local a = same(function(m, env)
		begin(m, env)
		env.CURRENT_CRUSADE_FACTIONS_JOINED = { "mk_fact_france" }
		battle(m, "mk_fact_france", "mk_fact_ayyubids", true)
		m.fire("CharacterCompletedBattle", { character = function() return general(m, "mk_fact_france", 11, true) end })
		m.fire("CharacterParticipatedAsSecondaryGeneralInBattle", { character = function() return general(m, "mk_fact_france", 12, false) end })
		battle(m, "mk_fact_france", "mk_fact_ayyubids", false)
		m.fire("CharacterCompletedBattle", { character = function() return general(m, "mk_fact_ayyubids", 31, false) end })
	end)
	eq_log(calls(a, "force_add_trait"), {
		{ "force_add_trait", "character_cqi:11", "mk_trait_crusades_crusader_king", true },
		{ "force_add_trait", "character_cqi:12", "mk_trait_crusades_crusader", true },
		{ "force_add_trait", "character_cqi:31", "mk_trait_crusades_mujahid", true },
	})
end)

test("ancillaries: the roll is the model's, so every PC gives the same ancillaries", function()
	local a = same(function(m, env)
		begin(m, env)
		env.CURRENT_CRUSADE_FACTIONS_JOINED = { "mk_fact_france" }
		env.CURRENT_CRUSADE_TARGET_OWNED_REGIONS = { CAIRO }
		for i = 1, 400 do
			local character = {
				has_region = function() return true end,
				region = function() return { name = function() return CAIRO end } end,
				faction = function() return faction(m, "mk_fact_france") end,
				has_ancillary = function() return false end,
				cqi = function() return i end,
			}
			m.fire("CharacterTurnStart", { character = function() return character end })
		end
	end)
	ok(#calls(a, "force_add_ancillary") > 0, "no ancillary rolled: the test proved nothing")
end)

test("defence armies: every PC spawns the same armies, each set up in its create_force callback", function()
	local a = same(function(m, env)
		env.SpawnValidSettlement = function() return true end
		begin(m, env)
	end)
	eq(#calls(a, "create_force"), 3)
	eq(#calls(a, "set_character_immortality"), 3)
	eq(#calls(a, "disable_movement_for_character"), 3)
end)

test("defence armies: a human target gets none, on every PC, including that human's own", function()
	local a = same(function(m, env)
		env.SpawnValidSettlement = function() return true end
		begin(m, env)
	end, { target_human = true, locals = { "mk_fact_france", "mk_fact_ayyubids" } })
	eq(#calls(a, "create_force"), 0)
	eq_log(calls(a, "trigger_mission"), { { "trigger_mission", "mk_fact_ayyubids", DEFENSE_KEY } })
end)

test("a crusade mission issued after the end is cancelled on every PC", function()
	local a = same(function(m, env)
		begin(m, env)
		env.End_Crusade("aborted")
		m.fire("MissionIssued", { faction = function() return faction(m, "mk_fact_france") end,
			mission = function() return { mission_record_key = function() return ATTACK_KEY end } end })
	end)
	eq_log(calls(a, "cancel_custom_mission"), { { "cancel_custom_mission", "mk_fact_france", ATTACK_KEY } })
end)

test("the end of a Levant crusade hands AI Catholic conquests to Jerusalem, on every PC", function()
	local a = same(function(m, env)
		begin(m, env)
		env.CURRENT_CRUSADE_TARGET_OWNED_REGIONS = { "r_a", "r_fr" }
		env.End_Crusade("aborted")
	end)
	eq_log(calls(a, "Transfer_Region_To_Faction"), { { "Transfer_Region_To_Faction", "r_a", "mk_fact_jerusalem" } })
end)

test("a faction leaving the crusade leaves it on every PC", function()
	local envs = {}
	local a = same(function(m, env)
		begin(m, env)
		env.CURRENT_CRUSADE_FACTIONS_JOINED = { "mk_fact_france", "mk_fact_hungary" }
		m.set_war("mk_fact_hungary", "mk_fact_ayyubids", true)
		env.Remove_Faction_From_Crusade("mk_fact_hungary")
		table.insert(envs, env)
	end)
	eq(envs[1].CURRENT_CRUSADE_FACTIONS_JOINED, { "mk_fact_france" })
	eq(#calls(a, "force_make_peace"), 1)
end)

test("reload: a crusade saved while active still ends, and a reloaded game matches one that never reloaded", function()
	local function run(reload)
		local m, env = machine({ new_game = reload and true or true })
		begin(m, env)
		env.CURRENT_CRUSADE_FACTIONS_JOINED = { "mk_fact_france" }
		if reload then
			m.save()
			local saved = m.saved
			m, env = machine({ saved = saved, new_game = false })
		end
		local before = #m.log
		garrison(m, CAIRO, "mk_fact_france")
		local out = {}
		for i = before + 1, #m.log do table.insert(out, m.log[i]) end
		return out, env
	end
	local continuous, env_a = run(false)
	local reloaded, env_b = run(true)
	eq(env_b.CRUSADE_ACTIVE, false)
	eq_log(reloaded, continuous)
end)

test("MP: the recruitment panel is not populated, and the intro cutscene plays once", function()
	local a = same(function(m, env)
		begin(m, env)
		env.End_Crusade("aborted")
		env.CRUSADE_REGIONS = { [CAIRO] = 2500 }
		env.NEXT_CRUSADE_START_TURN = 11
		turn_start(m, "mk_fact_france")
	end)
	eq(#calls(a, "PopulateCrusaderRecruitmentPanel"), 0)
	eq_log(calls(a, "Cutscene_Play"), { { "Cutscene_Play", "mk1212_crusades_intro" } })
end)

test("MP: an old save, where crusades never ran, gets the schedule instead of a crusade at once", function()
	local m, env = machine({ new_game = false, turn = 30, saved = { CURRENT_CRUSADE = 4 } })
	eq(env.NEXT_CRUSADE_START_TURN, 30)
	eq(env.NEXT_CRUSADE_MESSAGE_TURN, 7)
	eq(env.CRUSADE_ACTIVE, false)
end)

test("MP: an old save past the start turn still times the crusade out after its full duration", function()
	local m, env = machine({ new_game = false, turn = 30, saved = { CURRENT_CRUSADE = 4 } })
	turn_start(m, "mk_fact_france")
	turn_start(m, "mk_fact_sweden")
	eq(env.CRUSADE_ACTIVE, true)
	eq(env.NEXT_CRUSADE_START_TURN + env.CRUSADE_DURATION, 50)
end)

test("MP: a new game keeps 1212's schedule, and a save with a running schedule is left alone", function()
	local _, env = machine({ turn = 1 })
	eq({ env.NEXT_CRUSADE_MESSAGE_TURN, env.NEXT_CRUSADE_START_TURN }, { 7, 11 })
	local _, env2 = machine({ new_game = false, turn = 5, saved = { NEXT_CRUSADE_START_TURN = 42, NEXT_CRUSADE_MESSAGE_TURN = -1, CURRENT_CRUSADE = 5 } })
	eq({ env2.NEXT_CRUSADE_MESSAGE_TURN, env2.NEXT_CRUSADE_START_TURN }, { -1, 42 })
end)

test("MP: the new crusade state survives a save and load", function()
	local m, env = machine({ target_human = true })
	begin(m, env)
	env.MISSION_TAKE_JERUSALEM_FACTION = "mk_fact_hungary"
	env.CRUSADE_OWNED_TARGET_DILEMMA_FACTION = "mk_fact_hungary"
	m.save()
	local _, env2 = machine({ saved = m.saved, new_game = false, target_human = true })
	eq(env2.CURRENT_CRUSADE_DEFENSE_MISSION_KEY, DEFENSE_KEY)
	eq(env2.MISSION_TAKE_JERUSALEM_FACTION, "mk_fact_hungary")
	eq(env2.CRUSADE_OWNED_TARGET_DILEMMA_FACTION, "mk_fact_hungary")
end)

-- PUI-1: a human joins through a synced dilemma at its turn start, since the army button's click only runs on one PC.
local JOIN_5 = "mpfix_crusade_join_5"
local JOIN_6 = "mpfix_crusade_join_6"

local function asked(m)
	local out = {}
	for _, e in ipairs(calls(m, "trigger_dilemma")) do table.insert(out, { e[2], e[3] }) end
	return out
end

local function joined_crusade(m, env, world_opts)
	begin(m, env)
	dilemma_choice(m, "mk_fact_france", JOIN_5, 0)
end

test("PUI-1: each human Catholic with an army is asked at its own turn start, from the turn the crusade begins", function()
	local a = same(function(m, env)
		begin(m, env)
		turn_start(m, "mk_fact_sweden")
		turn_start(m, "mk_fact_hungary")
	end)
	eq(asked(a), { { "mk_fact_france", JOIN_5 }, { "mk_fact_hungary", JOIN_5 } })
end)

test("PUI-1: joining does what SP's button does, identically on every PC, with the bundle on the leader's army", function()
	local a = same(function(m, env) joined_crusade(m, env) end)
	local function one(name) return calls(a, name) end
	eq_log(one("force_declare_war"), { { "force_declare_war", "mk_fact_france", "mk_fact_ayyubids" } })
	eq_log(one("trigger_mission"), { { "trigger_mission", "mk_fact_france", ATTACK_KEY } })
	eq_log(one("apply_effect_bundle_to_characters_force"), { { "apply_effect_bundle_to_characters_force", "mk_bundle_army_crusade", 11, 0, true } })
	eq_log(one("Add_Pope_Favour"), { { "Add_Pope_Favour", "mk_fact_france", 2, "joined_crusade" } })
	eq_log(one("Update_Pope_Favour"), { { "Update_Pope_Favour", "mk_fact_france" } })
	eq_log(one("force_diplomacy"), {
		{ "force_diplomacy", "mk_fact_france", "mk_fact_ayyubids", "peace", false, false },
		{ "force_diplomacy", "mk_fact_ayyubids", "mk_fact_france", "peace", false, false },
	})
	local joined = false
	for _, e in ipairs(one("show_message_event")) do
		if e[2] == "mk_fact_france" and e[4] == "message_event_text_text_mk_event_crusade_joined_primary" then joined = true end
	end
	ok(joined, "no joined message")
end)

test("PUI-1: a joined human counts for the crusade's end, and is not asked again", function()
	local m, env = machine()
	joined_crusade(m, env)
	eq(env.CURRENT_CRUSADE_FACTIONS_JOINED, { "mk_fact_france" })
	m.set_turn(12)
	turn_start(m, "mk_fact_france")
	eq(asked(m), { { "mk_fact_france", JOIN_5 } })
end)

test("PUI-1: a leader who leads no army still joins, without a bundle", function()
	local a = same(function(m, env, factions)
		factions[1].leader_cqi = 99
		joined_crusade(m, env)
	end)
	eq(#calls(a, "trigger_mission"), 1)
	eq(#calls(a, "apply_effect_bundle_to_characters_force"), 0)
end)

test("PUI-1: joining lifts an excommunication, as in SP", function()
	local m, env = machine()
	env.FACTION_EXCOMMUNICATED = { mk_fact_france = true }
	joined_crusade(m, env)
	eq_log(calls(m, "Remove_Excommunication_Manual"), { { "Remove_Excommunication_Manual", "mk_fact_france" } })
end)

test("PUI-1: a faction already at war with the target gets no new war", function()
	local m, env = machine()
	m.set_war("mk_fact_france", "mk_fact_ayyubids", true)
	joined_crusade(m, env)
	eq(#calls(m, "force_declare_war"), 0)
end)

test("PUI-1: who is not asked: not Catholic, no army of more than one unit, the target's owner, its human ally", function()
	local function asked_with(change, opts)
		local m, env, factions = machine(opts)
		change(m, env, factions)
		begin(m, env)
		return asked(m)
	end
	eq(asked_with(function(_, _, f) f[1].religion = SUNNI end, { hungary_ai = true }), {})
	local function nothing() end
	eq(asked_with(nothing, { france_forces = { { cqi = 11, x = 1, y = 1, units = 1 } } }), {})
	eq(asked_with(nothing, { france_forces = {} }), {})
	eq(asked_with(nothing, { france_forces = { { cqi = 11, x = 1, y = 1, units = 8, upkeep = 0 } } }), {}) -- a garrison is no army
	eq(asked_with(function(m) m.set_allied("mk_fact_france", "mk_fact_ayyubids", true) end, { target_human = true }), {})
	eq(#asked_with(function(m) m.set_allied("mk_fact_france", "mk_fact_ayyubids", true) end), 1) -- an AI ally can be fought, as in SP
	local m, env = machine({ target_human = true })
	begin(m, env)
	turn_start(m, "mk_fact_ayyubids")
	eq(asked(m), { { "mk_fact_france", JOIN_5 } })
end)

test("PUI-1: not yet asks next turn, not for 5 turns asks on the fifth, and neither joins", function()
	local m, env = machine()
	begin(m, env)
	dilemma_choice(m, "mk_fact_france", JOIN_5, 1)
	m.set_turn(12)
	turn_start(m, "mk_fact_france")
	eq(#asked(m), 2)
	dilemma_choice(m, "mk_fact_france", JOIN_5, 2)
	m.set_turn(16)
	turn_start(m, "mk_fact_france")
	eq(#asked(m), 2)
	m.set_turn(17)
	turn_start(m, "mk_fact_france")
	eq(#asked(m), 3)
	eq(env.CURRENT_CRUSADE_FACTIONS_JOINED, {})
end)

test("PUI-1: not this crusade holds for this crusade only", function()
	local m, env = machine()
	begin(m, env)
	dilemma_choice(m, "mk_fact_france", JOIN_5, 3)
	m.set_turn(20)
	turn_start(m, "mk_fact_france")
	eq(asked(m), { { "mk_fact_france", JOIN_5 } })
	env.End_Crusade("aborted")
	env.CRUSADE_REGIONS = { [CAIRO] = 2500 }
	env.NEXT_CRUSADE_START_TURN = 21
	m.set_turn(21)
	turn_start(m, "mk_fact_france")
	eq(asked(m), { { "mk_fact_france", JOIN_5 }, { "mk_fact_france", JOIN_6 } })
end)

test("PUI-1: an answer that arrives after the crusade ended does nothing", function()
	local m, env = machine()
	begin(m, env)
	env.End_Crusade("aborted")
	dilemma_choice(m, "mk_fact_france", JOIN_5, 0)
	eq(#calls(m, "trigger_mission"), 0)
	eq(env.CURRENT_CRUSADE_FACTIONS_JOINED, {})
end)

test("PUI-1: an offer pending across a save and load can still be answered", function()
	local m, env = machine()
	begin(m, env)
	m.save()
	local m2, env2 = machine({ saved = m.saved, new_game = false })
	dilemma_choice(m2, "mk_fact_france", JOIN_5, 0)
	eq(env2.CURRENT_CRUSADE_FACTIONS_JOINED, { "mk_fact_france" })
end)

test("SP unchanged: no join dilemma", function()
	local m, env = machine({ multiplayer = false, hungary_ai = true })
	begin(m, env)
	eq(asked(m), {})
end)

-- SP regression: the same scenario against 1212's original script.
local function sp_log(opts, run)
	opts.multiplayer = false
	opts.hungary_ai = true
	local m, env = machine(opts)
	run(m, env)
	return m.log, m.draws
end

local function sp_compare(run, extra)
	return function()
		local base, src = { original = true }, {}
		for k, v in pairs(extra or {}) do base[k] = v src[k] = v end
		local log_a, draws_a = sp_log(base, run)
		local log_b, draws_b = sp_log(src, run)
		eq_log(log_b, log_a)
		eq_log(draws_b, draws_a)
	end
end

local function sp_same(name, run, extra)
	test("SP unchanged: " .. name, sp_compare(run, extra))
end

-- 1212 25.11 reworked the crusade flow (scheduling, preliminary warning, joining); src/ follows it in S-009.
local function sp_diverges(name, run, extra)
	pending("S-009", "SP unchanged: " .. name, sp_compare(run, extra))
end

sp_diverges("the preliminary message", function(m, env) turn_start(m, "mk_fact_france") end, { turn = 7 })

sp_diverges("a crusade against an AI, won", function(m, env)
	begin(m, env)
	table.insert(env.CURRENT_CRUSADE_FACTIONS_JOINED, "mk_fact_france")
	turn_start(m, "mk_fact_sweden")
	garrison(m, CAIRO, "mk_fact_france")
end)

sp_diverges("a crusade against the human player", function(m, env)
	env.NEXT_CRUSADE_MESSAGE_TURN = -1
	turn_start(m, "mk_fact_sweden")
	m.fire("MissionFailed", { faction = function() return faction(m, "mk_fact_ayyubids") end,
		mission = function() return { mission_record_key = function() return DEFENSE_KEY end } end })
end, { local_faction = "mk_fact_ayyubids", target_human = true })

sp_diverges("the timeout", function(m, env)
	begin(m, env)
	table.insert(env.CURRENT_CRUSADE_FACTIONS_JOINED, "mk_fact_france")
	m.set_turn(31)
	turn_start(m, "mk_fact_france")
end)

sp_diverges("the timeout of a crusade against the human player", function(m, env)
	env.NEXT_CRUSADE_MESSAGE_TURN = -1
	turn_start(m, "mk_fact_sweden")
	m.set_turn(31)
	turn_start(m, "mk_fact_ayyubids")
end, { local_faction = "mk_fact_ayyubids", target_human = true })

sp_diverges("the old target owner turning Catholic after a crusade ends it again", function(m, env)
	begin(m, env)
	env.End_Crusade("aborted")
	local owner = faction(m, "mk_fact_ayyubids")
	env.FactionReligionConverted_Pope({ faction = function()
		return setmetatable({ state_religion = function() return CATHOLIC end }, { __index = owner })
	end })
end, { favour = true })

sp_diverges("defence armies are killed at once, unqueued", function(m, env)
	begin(m, env)
	env.CRUSADE_DEFENSIVE_FORCES = { 901 }
	env.End_Crusade("aborted")
end)

sp_same("difficulty sets the defence army's experience", function(m, env) env.Crusade_Defense_Force(901) end, { difficulty = -3 })

sp_diverges("the Jerusalem mission", function(m, env)
	env.CURRENT_CRUSADE_TARGET_OWNER = "mk_fact_ayyubids"
	env.CURRENT_CRUSADE_TARGET = CAIRO
	dilemma_choice(m, "mk_fact_france", OWNED_DILEMMA, 2)
	m.set_war("mk_fact_france", "mk_fact_ayyubids", true)
	garrison(m, JERUSALEM, "mk_fact_france")
	m.run_timers()
end)

test("SP unchanged: the random target walks 1212's own order", function()
	local function run(original)
		local m, env = machine({ multiplayer = false, hungary_ai = true, original = original })
		env.CRUSADE_REGIONS = { [CAIRO] = 2500, [JERUSALEM] = 500, ["att_reg_aegyptus_alexandria"] = 250 }
		return env.GetCrusadeTarget_Crusades(), m.draws
	end
	local target_a, draws_a = run(true)
	local target_b, draws_b = run(false)
	eq(target_b, target_a)
	eq_log(draws_b, draws_a)
end)

sp_diverges("a defence army spawn", function(m, env)
	env.SpawnValidSettlement = function() return true end
	begin(m, env)
end)

test("SP unchanged: an old save without the mission holder's name still resolves the player's mission", function()
	local m, env = machine({ multiplayer = false, hungary_ai = true })
	env.MISSION_TAKE_JERUSALEM_ACTIVE = true
	env.CURRENT_CRUSADE_TARGET_OWNER = "mk_fact_ayyubids"
	m.cm:add_listener("CharacterEntersGarrison_Jerusalem", "CharacterEntersGarrison", true, function(context) env.CharacterEntersGarrison_Jerusalem(context) end, true)
	garrison(m, JERUSALEM, "mk_fact_france")
	eq_log(calls(m, "override_mission_succeeded_status"), { { "override_mission_succeeded_status", "mk_fact_france", "mk_mission_crusades_take_jerusalem_dilemma", true } })
end)

test("SP unchanged: the owned-target dilemma sets the saved flag", function()
	local m, env = machine({ multiplayer = false, hungary_ai = true })
	m.fire("DillemaOrIncidentStarted", { string = OWNED_DILEMMA })
	eq(env.CRUSADE_END_EVENT_OPEN, true)
end)
