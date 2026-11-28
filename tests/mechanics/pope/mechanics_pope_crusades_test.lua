-- S-009: mechanics_pope_crusades.lua on 1212 25.11.26's crusade flow, with our MP layer (CRUS-1..5, 7..11, 14, PUI-1).
-- Each determinism test runs the same scenario on two machines that differ only in their local faction and their
-- math.random seed, then compares the state logs, the model draws and the saves. SP is compared against the new original/.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local CATHOLIC = "att_rel_chr_catholic"
local SUNNI = "att_rel_semitic_paganism"
local CAIRO = "att_reg_aegyptus_oxyrhynchus"
local ALEXANDRIA = "att_reg_aegyptus_alexandria"
local JERUSALEM = "att_reg_palaestinea_aelia_capitolina"
local FRANCE, HUNGARY, SWEDEN, TARGET = "mk_fact_france", "mk_fact_hungary", "mk_fact_sweden", "mk_fact_ayyubids"
local JERUSALEM_KEY, PAPACY = "mk_fact_jerusalem", "mk_fact_papacy"
local ATTACK_KEY = "mk_mission_crusades_take_cairo_fifth_crusade"
local DEFENSE_KEY = "mk_mission_crusades_defense_cairo"
local JOIN_CAIRO = "mk_dilemma_crusades_join_aegyptus_oxyrhynchus"
local JOIN_PLAIN = "mk_dilemma_crusades_join"
local OWNED_DILEMMA = "mk_dilemma_crusades_owned_target"
local TAKE_JERUSALEM = "mk_mission_crusades_take_jerusalem_dilemma"

-- The crusade cities this test world has, with 1212's weights.
local WORLD_CRUSADE_REGIONS = { [JERUSALEM] = 1000, [CAIRO] = 500, [ALEXANDRIA] = 250 }

-- The Pope calls the next crusade at a realm's request (Request_Crusade_Pope_College), with no other crusade due.
local function college_crusade(m, env, region, target, requester)
	env.CURRENT_CRUSADE = env.CURRENT_CRUSADE + 1
	env.NEXT_CRUSADE_START_TURN = m.cm:model():turn_number()
	env.Begin_Crusade(region, m.cm:model():world():faction_by_key(target), requester)
end

local function world(opts)
	return {
		{ name = FRANCE, human = true, religion = CATHOLIC, regions = opts.france_regions or { "r_fr" }, leader_cqi = 11,
			forces = opts.france_forces or { { cqi = 11, x = 1, y = 1, units = 8 } } },
		{ name = HUNGARY, human = opts.hungary_ai ~= true, religion = CATHOLIC, regions = opts.hungary_regions or { "r_hu" }, leader_cqi = 21,
			forces = { { cqi = 21, x = 2, y = 2, units = 8 } } },
		{ name = PAPACY, religion = CATHOLIC, regions = { "r_rome" } },
		{ name = JERUSALEM_KEY, religion = CATHOLIC, regions = opts.jerusalem_regions or { "att_reg_syria_antiochia" }, forces = opts.jerusalem_forces },
		{ name = SWEDEN, religion = CATHOLIC, regions = { "r_a", "r_b", "r_c", "r_d" } },
		{ name = TARGET, human = opts.target_human == true, religion = SUNNI, regions = opts.target_regions or { ALEXANDRIA, CAIRO, JERUSALEM } },
	}
end

local function machine(opts)
	opts = opts or {}
	local factions = world(opts)
	local m = Mock.new({ multiplayer = opts.multiplayer ~= false, local_faction = opts.local_faction or FRANCE,
		turn = opts.turn or 11, new_game = opts.new_game ~= false, difficulty = opts.difficulty, factions = factions, rebels_object = opts.rebels_object })
	local scripts = { "common/mk1212_common.lua", "mechanics/pope/mechanics_pope_lists.lua", "mechanics/pope/mechanics_pope_college.lua",
		"mechanics/pope/mechanics_pope_crusades.lua" }
	if not opts.original then table.insert(scripts, 2, "common/mk1212_mp_choice.lua") end
	if opts.favour then table.insert(scripts, "mechanics/pope/mechanics_pope_favour.lua") end
	local env = Scenario.load(m, scripts, { original = opts.original, math_seed = opts.math_seed })
	env.script_error = function(msg) table.insert(m.log, { "script_error", msg }) end
	env.PAPAL_FAVOUR_SYSTEM_ACTIVE = true
	env.POPE_CONTROLLING_FACTION = PAPACY
	env.PAPAL_STATES_KEY = PAPACY
	env.FACTION_EXCOMMUNICATED = {}
	for k, v in pairs(opts.excommunicated or {}) do env.FACTION_EXCOMMUNICATED[k] = v end
	env.FACTIONS_TO_FACTIONS_VASSALIZED = {}
	env.Pope_Turns_Per_Year = function() return 2 end -- mechanics_pope.lua, at 2 turns per year
	env.SpawnValidSettlement = function() return opts.spawn == true end
	env.PopulateCrusaderRecruitmentPanel = function() table.insert(m.log, { "PopulateCrusaderRecruitmentPanel" }) end
	env.Cutscene_Play = function(name) table.insert(m.log, { "Cutscene_Play", name }) end
	env.Add_Pope_Favour = function(faction, amount, reason) table.insert(m.log, { "Add_Pope_Favour", faction, amount, reason }) end
	env.Subtract_Pope_Favour = function(faction, amount, reason) table.insert(m.log, { "Subtract_Pope_Favour", faction, amount, reason }) end
	env.Update_Pope_Favour = function(faction) table.insert(m.log, { "Update_Pope_Favour", faction:name() }) end
	env.Remove_Excommunication_Manual = function(faction) table.insert(m.log, { "Remove_Excommunication_Manual", faction }) end
	env.Transfer_Region_To_Faction = function(region, faction) table.insert(m.log, { "Transfer_Region_To_Faction", region, faction }) end
	env.CHARACTERS_ON_CRUSADE = {} -- mechanics_pope_ui.lua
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

-- The Fifth Crusade's start turn (1 + (1217 - 1212) * 2) at France's turn start.
local function begin(m)
	turn_start(m, FRANCE)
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

local function mission_failed(m, faction_key, key)
	m.fire("MissionFailed", { faction = function() return faction(m, faction_key) end,
		mission = function() return { mission_record_key = function() return key end } end })
end

local function calls(m, name)
	local out = {}
	for _, e in ipairs(m.log) do
		if e[1] == name then table.insert(out, e) end
	end
	return out
end

local function asked(m)
	local out = {}
	for _, e in ipairs(calls(m, "trigger_dilemma")) do table.insert(out, { e[2], e[3] }) end
	return out
end

local function two_machines(run, opts)
	local result = {}
	for i, local_faction in ipairs((opts or {}).locals or { FRANCE, HUNGARY }) do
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

-- The same scenario on two machines: equal logs, draws and saves.
local function same(run, opts)
	local a, b = two_machines(run, opts)
	eq_log(a.log, b.log)
	eq_log(a.draws, b.draws)
	a.save()
	b.save()
	eq(a.saved, b.saved)
	return a, b
end

------------------------------------------------------------------------ The start (U1, CRUS-1, CRUS-3)

local function ui_start_listeners(m)
	local out = {}
	for _, event in ipairs({ "PanelClosedCampaign", "LoadingScreenDismissed" }) do
		for _, l in ipairs(m.listeners[event] or {}) do
			if string.find(l.name, "Crusade_Start") then table.insert(out, l.name) end
		end
	end
	return out
end

test("S-009 MP: a crusade starts at the first human's turn start on both machines, complete, with no UI event involved", function()
	local a = same(function(m, env)
		turn_start(m, "mk_fact_sweden") -- an AI turn start begins nothing
		eq(env.CRUSADE_ACTIVE, false)
		begin(m)
		eq(env.CRUSADE_ACTIVE, true)
		eq(env.CRUSADE_START_PRESENTATION_PENDING, false)
		eq(ui_start_listeners(m), {})
		turn_start(m, HUNGARY)
		eq(env.CURRENT_CRUSADE, 5)
	end)
	eq_log(calls(a, "Cutscene_Play"), { { "Cutscene_Play", "mk1212_crusades_intro" } })
	eq_log(calls(a, "apply_effect_bundle"), { { "apply_effect_bundle", "mk_bundle_crusade_target", TARGET, 0 } })
	eq_log(asked(a), { { FRANCE, JOIN_CAIRO }, { HUNGARY, JOIN_CAIRO } })
end)

test("S-009 MP: a later crusade, with no intro movie, starts the same way; a random target is drawn on the model's RNG", function()
	local a = same(function(m, env)
		env.CURRENT_CRUSADE = 5
		env.CRUSADE_INTRO_CUTSCENE_PLAYED = true
		env.NEXT_CRUSADE_START_TURN = 11
		env.CRUSADE_PRELIMINARY_SENT = true
		env.CRUSADE_REGIONS = WORLD_CRUSADE_REGIONS
		begin(m)
		eq(env.CRUSADE_ACTIVE, true)
		eq(ui_start_listeners(m), {})
	end)
	ok(#a.draws > 0, "no target draw: the test proved nothing")
	eq(#calls(a, "Cutscene_Play"), 0)
end)

test("S-009 MP: a save made while the start was still pending completes it once, at the next human turn start", function()
	local m, env = machine({ multiplayer = false, hungary_ai = true, original = true })
	begin(m)
	eq(env.CRUSADE_START_PRESENTATION_PENDING, true) -- SP waits for the movie panel to close
	m.save()
	local saved = m.saved
	local a = same(function(m2, env2)
		eq(ui_start_listeners(m2), {})
		eq(#asked(m2), 0)
		turn_start(m2, "mk_fact_sweden")
		eq(#asked(m2), 0)
		turn_start(m2, HUNGARY)
		turn_start(m2, HUNGARY)
		eq(env2.CRUSADE_START_PRESENTATION_PENDING, false)
	end, { saved = saved, new_game = false })
	eq_log(asked(a), { { HUNGARY, JOIN_CAIRO } })
end)

test("S-009 MP: the preliminary warning reaches every human once, a turn before the start", function()
	local a = same(function(m, env)
		begin(m)
		turn_start(m, HUNGARY)
	end, { turn = 10 })
	local seen = {}
	for _, e in ipairs(calls(a, "show_message_event")) do
		eq(e[4], "message_event_text_text_mk_event_crusade_preliminary_5_primary")
		seen[e[2]] = (seen[e[2]] or 0) + 1
	end
	eq(seen, { [FRANCE] = 1, [HUNGARY] = 1 })
end)

test("CRUS-3: the reveal, the start message and the aborted message reach every human, on every PC", function()
	local a = same(function(m) begin(m) end)
	eq_log(calls(a, "make_region_seen_in_shroud"), {
		{ "make_region_seen_in_shroud", FRANCE, CAIRO },
		{ "make_region_seen_in_shroud", HUNGARY, CAIRO },
	})
	local b = same(function(m, env, factions)
		factions[6].religion = CATHOLIC
		begin(m)
	end)
	local seen = {}
	for _, e in ipairs(calls(b, "show_message_event")) do seen[e[2]] = e[4] end
	eq(seen, { [FRANCE] = "message_event_text_text_mk_event_crusade_aborted_primary",
		[HUNGARY] = "message_event_text_text_mk_event_crusade_aborted_primary" })
end)

test("CRUS-1: against an AI target every PC keeps the attack key and issues no defence mission", function()
	local envs = {}
	local a = same(function(m, env) begin(m) table.insert(envs, env) end)
	eq({ envs[1].CURRENT_CRUSADE_MISSION_KEY, envs[2].CURRENT_CRUSADE_MISSION_KEY }, { ATTACK_KEY, ATTACK_KEY })
	for _, e in ipairs(calls(a, "trigger_mission")) do ok(e[3] ~= DEFENSE_KEY, "a defence mission against an AI") end
end)

test("CRUS-1: mission keys come from the faction, not the local one: the human target defends, a joiner attacks", function()
	local envs = {}
	local a = same(function(m, env)
		begin(m)
		dilemma_choice(m, FRANCE, JOIN_CAIRO, 0)
		table.insert(envs, env)
	end, { target_human = true, locals = { TARGET, FRANCE } })
	eq_log(calls(a, "trigger_mission"), {
		{ "trigger_mission", TARGET, DEFENSE_KEY },
		{ "trigger_mission", FRANCE, ATTACK_KEY },
	})
	eq(envs[1].CURRENT_CRUSADE_DEFENSE_MISSION_KEY, DEFENSE_KEY)
	eq(#asked(a), 1) -- the target is not asked to join its own crusade
end)

test("CRUS-1: a random crusade against a human uses that city's attack and defence keys", function()
	local a = same(function(m, env)
		env.CURRENT_CRUSADE = 5
		env.CRUSADE_PRELIMINARY_SENT = true
		env.CRUSADE_REGIONS = { [CAIRO] = 2500 }
		begin(m)
		eq(env.CURRENT_CRUSADE_MISSION_KEY, "mk_mission_crusades_take_aegyptus_oxyrhynchus")
	end, { target_human = true })
	eq_log(calls(a, "trigger_mission"), { { "trigger_mission", TARGET, "mk_mission_crusades_defense_aegyptus_oxyrhynchus" } })
end)

test("CRUS-1: the end of a crusade resolves a human owner's own defence mission key", function()
	local function ended(reason)
		local m, env = machine({ target_human = true })
		begin(m)
		env.End_Crusade(reason)
		return calls(m, "override_mission_succeeded_status")
	end
	eq_log(ended("lost"), { { "override_mission_succeeded_status", TARGET, DEFENSE_KEY, true } })
	eq_log(ended("aborted"), { { "override_mission_succeeded_status", TARGET, DEFENSE_KEY, false } })
end)

test("CRUS-1: the defence mission failing does not end the crusade, which fails it itself", function()
	local m, env = machine({ target_human = true })
	begin(m)
	mission_failed(m, TARGET, DEFENSE_KEY)
	eq(env.CRUSADE_ACTIVE, true)
end)

test("CRUS-4: the random target is walked in sorted key order", function()
	local function draws(order)
		local m, env = machine()
		env.CRUSADE_REGIONS = {}
		for _, key in ipairs(order) do env.CRUSADE_REGIONS[key] = 2500 end
		env.GetCrusadeTarget_Crusades()
		return m.draws
	end
	local keys = { ALEXANDRIA, CAIRO, JERUSALEM }
	eq_log(draws(keys), draws({ keys[3], keys[1], keys[2] }))
end)

test("CRUS-4: with equal weights and every roll failing, the fallback is the first key in sorted order", function()
	local m, env = machine()
	env.CRUSADE_REGIONS = { [CAIRO] = 2500, [JERUSALEM] = 2500, [ALEXANDRIA] = 2500 }
	m.model.random_percent = function() return false end
	eq(env.GetCrusadeTarget_Crusades(), ALEXANDRIA)
end)

------------------------------------------------------------------------ Joining (CRUS-14, PUI-1)

test("S-009 MP: each human gets 1212's join dilemma at its own turn start, once, and the answers apply identically", function()
	local a = same(function(m, env)
		begin(m)
		eq(asked(m), { { FRANCE, JOIN_CAIRO } })
		dilemma_choice(m, FRANCE, JOIN_CAIRO, 0)
		turn_start(m, "mk_fact_sweden")
		eq(#asked(m), 1)
		turn_start(m, HUNGARY)
		eq(asked(m), { { FRANCE, JOIN_CAIRO }, { HUNGARY, JOIN_CAIRO } })
		dilemma_choice(m, HUNGARY, JOIN_CAIRO, 1)
		m.set_turn(12)
		turn_start(m, FRANCE)
		turn_start(m, HUNGARY)
		eq(#asked(m), 2)
		eq(env.CURRENT_CRUSADE_FACTIONS_JOINED, { FRANCE })
		eq(env.CRUSADE_PLAYER_INVITATIONS, { [FRANCE] = 2, [HUNGARY] = 3 })
	end)
	eq_log(calls(a, "force_declare_war"), { { "force_declare_war", FRANCE, TARGET } })
	eq_log(calls(a, "trigger_mission"), { { "trigger_mission", FRANCE, ATTACK_KEY } })
	eq_log(calls(a, "Add_Pope_Favour"), {
		{ "Add_Pope_Favour", FRANCE, 2, "joined_crusade" },
		{ "Add_Pope_Favour", FRANCE, 1, "joined_crusade" },
	})
	eq_log(calls(a, "Subtract_Pope_Favour"), { { "Subtract_Pope_Favour", HUNGARY, 3, "refused_crusade" } })
end)

test("S-009 MP: without the click path the leader's army marches for the realm that joins; it is recorded once", function()
	local envs = {}
	local a = same(function(m, env)
		begin(m)
		dilemma_choice(m, FRANCE, JOIN_CAIRO, 0)
		table.insert(envs, env)
	end)
	eq_log(calls(a, "apply_effect_bundle_to_characters_force"), { { "apply_effect_bundle_to_characters_force", "mk_bundle_army_crusade", 11, 0, true } })
	eq(envs[1].CHARACTERS_ON_CRUSADE, { 11 })
	local b = same(function(m, env, factions)
		factions[1].leader_cqi = 99 -- leads no army
		begin(m)
		dilemma_choice(m, FRANCE, JOIN_CAIRO, 0)
	end)
	eq(#calls(b, "apply_effect_bundle_to_characters_force"), 0)
	eq(#calls(b, "trigger_mission"), 1)
end)

test("S-009 MP: an answer is applied once, by MP_Choice; 1212's own listener does not apply it a second time", function()
	local m, env = machine()
	begin(m)
	dilemma_choice(m, FRANCE, JOIN_CAIRO, 0)
	dilemma_choice(m, FRANCE, JOIN_CAIRO, 0)
	eq(#calls(m, "trigger_mission"), 1)
	eq(#calls(m, "Update_Pope_Favour"), 1)
	dilemma_choice(m, HUNGARY, JOIN_CAIRO, 0) -- never offered: no pending offer
	eq(env.CURRENT_CRUSADE_FACTIONS_JOINED, { FRANCE })
end)

test("S-009 MP: an answer to an earlier crusade's offer does nothing, and an answer after the end does nothing", function()
	local m, env = machine()
	begin(m)
	env.MP_CHOICE_PENDING[1].data.crusade = "4"
	dilemma_choice(m, FRANCE, JOIN_CAIRO, 0)
	eq(env.CURRENT_CRUSADE_FACTIONS_JOINED, {})
	local m2, env2 = machine()
	begin(m2)
	env2.End_Crusade("aborted")
	dilemma_choice(m2, FRANCE, JOIN_CAIRO, 0)
	eq(#calls(m2, "trigger_mission"), 0)
end)

test("S-009 MP: an unanswered offer is not shown again; once lost after 10 turns it is asked again", function()
	local m, env = machine()
	begin(m)
	for turn = 12, 20 do
		m.set_turn(turn)
		turn_start(m, FRANCE)
	end
	eq(#asked(m), 1)
	m.set_turn(21)
	turn_start(m, FRANCE)
	eq(asked(m), { { FRANCE, JOIN_CAIRO }, { FRANCE, JOIN_CAIRO } })
	dilemma_choice(m, FRANCE, JOIN_CAIRO, 0)
	eq(env.CURRENT_CRUSADE_FACTIONS_JOINED, { FRANCE })
end)

test("S-009 MP: who is asked, as in SP: every living Catholic human but the target, army or not, allied or not; not a non-Catholic", function()
	local function asked_with(change, opts)
		local m, env, factions = machine(opts)
		change(m, env, factions)
		begin(m)
		turn_start(m, HUNGARY)
		return asked(m)
	end
	eq(asked_with(function(_, _, f) f[2].religion = SUNNI end), { { FRANCE, JOIN_CAIRO } })
	eq(asked_with(function() end, { france_forces = {} }), { { FRANCE, JOIN_CAIRO }, { HUNGARY, JOIN_CAIRO } })
	eq(asked_with(function(m) m.set_allied(FRANCE, TARGET, true) end, { target_human = true }), { { FRANCE, JOIN_CAIRO }, { HUNGARY, JOIN_CAIRO } })
end)

test("S-009 MP: joining lifts an excommunication, as in SP", function()
	local m = machine({ excommunicated = { [FRANCE] = true } })
	begin(m)
	dilemma_choice(m, FRANCE, JOIN_CAIRO, 0)
	eq_log(calls(m, "Remove_Excommunication_Manual"), { { "Remove_Excommunication_Manual", FRANCE } })
end)

test("S-009 MP: an offer pending across a save and load is answered after it, once", function()
	local m, env = machine()
	begin(m)
	m.save()
	local m2, env2 = machine({ saved = m.saved, new_game = false })
	turn_start(m2, FRANCE)
	eq(#asked(m2), 0)
	dilemma_choice(m2, FRANCE, JOIN_CAIRO, 0)
	eq(env2.CURRENT_CRUSADE_FACTIONS_JOINED, { FRANCE })
end)

test("S-009 MP: the requester of a College crusade is on it from the start and the others are asked at their own turns", function()
	local a = same(function(m, env)
		env.CURRENT_CRUSADE = 5
		env.NEXT_CRUSADE_START_TURN = 99
		turn_start(m, FRANCE)
		college_crusade(m, env, CAIRO, TARGET, FRANCE)
		eq(env.CURRENT_CRUSADE_FACTIONS_JOINED, { FRANCE })
		eq(#asked(m), 0)
		turn_start(m, HUNGARY)
	end)
	eq_log(asked(a), { { HUNGARY, JOIN_CAIRO } })
	local joined = false
	for _, e in ipairs(calls(a, "show_message_event")) do
		if e[2] == FRANCE and e[4] == "message_event_text_text_mk_event_crusade_joined_primary" then joined = true end
	end
	ok(joined, "the requester got no joined message")
end)

------------------------------------------------------------------------ AI crusade armies

test("S-009 MP: AI crusaders join at their own turn start and their armies in the target's lands get the bundle, on every PC", function()
	local a = same(function(m)
		begin(m)
		turn_start(m, JERUSALEM_KEY)
		turn_start(m, "mk_fact_sweden")
	end, { jerusalem_forces = { { cqi = 41, x = 4, y = 4, units = 6, region = CAIRO }, { cqi = 42, x = 4, y = 5, units = 6, region = "att_reg_syria_antiochia" } } })
	eq_log(calls(a, "force_declare_war"), { { "force_declare_war", JERUSALEM_KEY, TARGET } })
	eq_log(calls(a, "apply_effect_bundle_to_characters_force"), { { "apply_effect_bundle_to_characters_force", "mk_bundle_army_crusade", 41, 0, true } })
end)

------------------------------------------------------------------------ A crusade against an excommunicated Catholic

local EXCOMMUNICATED = { [SWEDEN] = true }
local SWEDEN_FORCES = { { cqi = 41, x = 4, y = 4, units = 6, region = "r_b" } }

local function catholic_crusade(m, env)
	env.CURRENT_CRUSADE = 5
	env.NEXT_CRUSADE_START_TURN = 99
	env.POPE_CONTROLLING_FACTION = FRANCE
	turn_start(m, FRANCE)
	college_crusade(m, env, "r_a", SWEDEN, FRANCE)
	turn_start(m, HUNGARY)
	dilemma_choice(m, HUNGARY, JOIN_PLAIN, 0)
	turn_start(m, JERUSALEM_KEY)
	turn_start(m, SWEDEN)
end

test("S-009 MP: a crusade against an excommunicated Catholic runs and ends as won, with equal state on both machines", function()
	local envs = {}
	local a = same(function(m, env)
		catholic_crusade(m, env)
		eq(env.CURRENT_CRUSADE_TARGET_CATHOLIC, true)
		eq(env.CURRENT_CRUSADE_MISSION_KEY, "mk_mission_crusades_take_excommunicated")
		garrison(m, "r_a", HUNGARY)
		table.insert(envs, env)
	end, { excommunicated = EXCOMMUNICATED, jerusalem_forces = SWEDEN_FORCES })
	eq(envs[1].CRUSADE_ACTIVE, false)
	eq_log(calls(a, "apply_effect_bundle_to_characters_force"), {
		{ "apply_effect_bundle_to_characters_force", "mk_bundle_army_crusade_excommunicated", 21, 0, true },
		{ "apply_effect_bundle_to_characters_force", "mk_bundle_army_crusade_excommunicated", 41, 0, true },
	})
	eq_log(calls(a, "override_mission_succeeded_status"), {
		{ "override_mission_succeeded_status", FRANCE, "mk_mission_crusades_take_excommunicated", true },
		{ "override_mission_succeeded_status", HUNGARY, "mk_mission_crusades_take_excommunicated", true },
	})
	eq(#calls(a, "Transfer_Region_To_Faction"), 0) -- the target keeps its own lands
	eq(#calls(a, "create_force"), 0)
end)

test("S-009 MP: a crusade against an excommunicated Catholic ends when it is reconciled, with equal state on both machines", function()
	local a = same(function(m, env)
		catholic_crusade(m, env)
		env.FACTION_EXCOMMUNICATED[SWEDEN] = nil
		m.set_turn(12)
		turn_start(m, FRANCE)
		eq(env.CRUSADE_ACTIVE, false)
	end, { excommunicated = { [SWEDEN] = true }, jerusalem_forces = SWEDEN_FORCES })
	local secondary = {}
	for _, e in ipairs(calls(a, "show_message_event")) do
		if e[4] == "message_event_text_text_mk_event_crusade_aborted_primary" then secondary[e[2]] = e[5] end
	end
	eq(secondary, { [FRANCE] = "message_event_text_text_mk_event_crusade_aborted_reconciled_secondary",
		[HUNGARY] = "message_event_text_text_mk_event_crusade_aborted_reconciled_secondary" })
	ok(#calls(a, "cancel_custom_mission") == 2, "the joined humans' missions were not cancelled")
end)

------------------------------------------------------------------------ The Fifth Crusade's Cairo settlement (CRUS-11, CRUS-5)

-- Hungary, a human crusader, takes Cairo; the Fifth is won at France's turn start, outside Hungary's turn.
local function cairo_taken(m, env)
	begin(m)
	turn_start(m, HUNGARY)
	dilemma_choice(m, HUNGARY, JOIN_CAIRO, 0)
	m.set_war(HUNGARY, TARGET, true)
	m.set_region_owner(CAIRO, HUNGARY)
	m.set_turn(12)
	turn_start(m, FRANCE)
	eq(env.CRUSADE_ACTIVE, false)
	eq(#calls(m, "trigger_dilemma"), 2) -- the join offers only: Hungary is asked at its own turn
end

local function cairo_won(m, env)
	cairo_taken(m, env)
	turn_start(m, HUNGARY)
end

test("S-009 MP: the Fifth takes Cairo: the owner is asked at its own turn, and selling Cairo resolves identically", function()
	local envs = {}
	local a = same(function(m, env)
		cairo_won(m, env)
		dilemma_choice(m, HUNGARY, OWNED_DILEMMA, 0)
		table.insert(envs, env)
	end)
	eq(asked(a)[3], { HUNGARY, OWNED_DILEMMA })
	eq_log(calls(a, "Transfer_Region_To_Faction"), { { "Transfer_Region_To_Faction", CAIRO, JERUSALEM_KEY } })
	eq_log(calls(a, "force_make_peace"), { { "force_make_peace", TARGET, HUNGARY } })
	eq({ envs[1].FIFTH_CRUSADE_OUTCOME_FACTION, envs[1].FIFTH_CRUSADE_OUTCOME_CHOICE }, { HUNGARY, 0 })
	eq(envs[1].Is_Fifth_Crusade_Aftermath_Pending_Crusades(), false)
end)

test("S-009 MP: the Fifth takes Cairo: pushing on to Jerusalem resolves identically and gives the owner the mission", function()
	local envs = {}
	local a = same(function(m, env)
		cairo_won(m, env)
		dilemma_choice(m, HUNGARY, OWNED_DILEMMA, 1)
		table.insert(envs, env)
	end)
	local missions = calls(a, "trigger_mission")
	eq(missions[#missions], { "trigger_mission", HUNGARY, TAKE_JERUSALEM })
	eq({ envs[1].MISSION_TAKE_JERUSALEM_ACTIVE, envs[1].MISSION_TAKE_JERUSALEM_FACTION }, { true, HUNGARY })
	eq(#calls(a, "Transfer_Region_To_Faction"), 0)
	eq(#calls(a, "force_make_peace"), 0)
end)

test("S-009 MP: pushing on when Jerusalem is already Christian ends the settlement at once, identically", function()
	local envs = {}
	local a = same(function(m, env)
		cairo_won(m, env)
		m.set_region_owner(JERUSALEM, JERUSALEM_KEY)
		dilemma_choice(m, HUNGARY, OWNED_DILEMMA, 1)
		table.insert(envs, env)
	end)
	eq(envs[1].MISSION_TAKE_JERUSALEM_ACTIVE, false)
	eq(envs[1].Is_Fifth_Crusade_Aftermath_Pending_Crusades(), false)
	local messages = calls(a, "show_message_event")
	eq({ messages[#messages][2], messages[#messages][4] }, { HUNGARY, "message_event_text_text_mk_event_crusade_jerusalem_christian_primary" })
end)

test("S-009 MP: an owner who has lost Cairo by its turn is not asked, makes peace, and the next crusade is not blocked", function()
	local envs = {}
	local a = same(function(m, env)
		cairo_taken(m, env)
		eq(env.Is_Fifth_Crusade_Aftermath_Pending_Crusades(), true)
		m.set_region_owner(CAIRO, TARGET)
		turn_start(m, HUNGARY)
		table.insert(envs, env)
	end)
	eq(#calls(a, "trigger_dilemma"), 2)
	eq_log(calls(a, "force_make_peace"), { { "force_make_peace", TARGET, HUNGARY } })
	eq(envs[1].Is_Fifth_Crusade_Aftermath_Pending_Crusades(), false)
	eq(envs[1].NEXT_CRUSADE_START_TURN > 12, true)
end)

test("S-009 MP: a deferred Cairo question survives a save and load and is asked once", function()
	local m, env = machine()
	cairo_taken(m, env)
	m.save()
	local m2 = machine({ saved = m.saved, new_game = false, turn = 12, hungary_regions = { CAIRO }, target_regions = { ALEXANDRIA, JERUSALEM } })
	turn_start(m2, HUNGARY)
	turn_start(m2, HUNGARY)
	eq(asked(m2), { { HUNGARY, OWNED_DILEMMA } })
end)

test("CRUS-2, CRUS-5: the mission holder taking Jerusalem completes it, and the hand-over waits for the next turn start", function()
	local a = same(function(m, env)
		env.CURRENT_CRUSADE = 5
		env.CURRENT_CRUSADE_TARGET = CAIRO
		env.CURRENT_CRUSADE_TARGET_OWNER = TARGET
		env.MISSION_TAKE_JERUSALEM_ACTIVE = true
		env.MISSION_TAKE_JERUSALEM_FACTION = HUNGARY
		m.cm:add_listener("CharacterEntersGarrison_Jerusalem", "CharacterEntersGarrison", true, function(context) env.CharacterEntersGarrison_Jerusalem(context) end, true)
		m.set_war(HUNGARY, TARGET, true)
		garrison(m, JERUSALEM, FRANCE)
		garrison(m, JERUSALEM, HUNGARY)
		m.run_timers()
		eq(#calls(m, "Transfer_Region_To_Faction"), 0)
		turn_start(m, "mk_fact_sweden")
		turn_start(m, "mk_fact_sweden")
	end, { hungary_regions = { JERUSALEM }, target_regions = { CAIRO } })
	eq_log(calls(a, "override_mission_succeeded_status"), { { "override_mission_succeeded_status", HUNGARY, TAKE_JERUSALEM, true } })
	eq_log(calls(a, "Transfer_Region_To_Faction"), { { "Transfer_Region_To_Faction", JERUSALEM, JERUSALEM_KEY } })
	eq(#calls(a, "add_time_trigger"), 0)
end)

test("CRUS-5: a pending hand-over survives a save and load, and so does one from an older Rebirth save", function()
	for _, key in ipairs({ "FIFTH_CRUSADE_TRANSFER_PENDING", "CRUSADE_JERUSALEM_TRANSFER_PENDING" }) do
		local m2 = machine({ new_game = false, hungary_regions = { JERUSALEM }, target_regions = { CAIRO },
			saved = { [key] = true, MISSION_TAKE_JERUSALEM_FACTION = HUNGARY, CURRENT_CRUSADE = 5 } })
		turn_start(m2, "mk_fact_sweden")
		turn_start(m2, "mk_fact_sweden")
		eq_log(calls(m2, "Transfer_Region_To_Faction"), { { "Transfer_Region_To_Faction", JERUSALEM, JERUSALEM_KEY } }, key)
		eq(#calls(m2, "add_time_trigger"), 0, key)
	end
end)

------------------------------------------------------------------------ The end (CRUS-7, 8, 9, 10)

test("CRUS-7: a win resolves every joined human's mission, whoever takes the city", function()
	local a = same(function(m, env)
		begin(m)
		env.CURRENT_CRUSADE_FACTIONS_JOINED = { FRANCE, HUNGARY }
		garrison(m, CAIRO, "mk_fact_sweden")
	end)
	eq_log(calls(a, "override_mission_succeeded_status"), {
		{ "override_mission_succeeded_status", FRANCE, ATTACK_KEY, true },
		{ "override_mission_succeeded_status", HUNGARY, ATTACK_KEY, true },
	})
end)

test("CRUS-7: the timeout fails every joined human's mission, against an AI and against a human target", function()
	for _, target_human in ipairs({ false, true }) do
		local a = same(function(m, env)
			begin(m)
			env.CURRENT_CRUSADE_FACTIONS_JOINED = { FRANCE, HUNGARY }
			m.set_turn(36)
			turn_start(m, FRANCE)
			eq(env.CRUSADE_ACTIVE, false)
		end, { target_human = target_human })
		local failed = {}
		for _, e in ipairs(calls(a, "override_mission_succeeded_status")) do
			if e[3] == ATTACK_KEY then table.insert(failed, { e[2], e[4] }) end
		end
		eq(failed, { { FRANCE, false }, { HUNGARY, false } })
	end
end)

test("CRUS-7: one human's expired mission fails the other joined humans' after the end", function()
	local a = same(function(m, env)
		begin(m)
		env.CURRENT_CRUSADE_FACTIONS_JOINED = { FRANCE, HUNGARY }
		mission_failed(m, FRANCE, ATTACK_KEY)
		eq(env.CRUSADE_ACTIVE, false)
	end)
	eq_log(calls(a, "override_mission_succeeded_status"), { { "override_mission_succeeded_status", HUNGARY, ATTACK_KEY, false } })
	local ended, overridden
	for i, e in ipairs(a.log) do
		if e[1] == "apply_effect_bundle" and e[2] == "mk_bundle_crusade_failure" then ended = ended or i end
		if e[1] == "override_mission_succeeded_status" then overridden = i end
	end
	ok(ended and overridden > ended, "the mission failed before End_Crusade: it could re-enter MissionFailed_Crusades")
end)

test("CRUS-8: the owned-target dilemma starting on one PC leaves the saved flag alone in MP", function()
	local m, env = machine()
	env.CURRENT_CRUSADE = 5
	env.CURRENT_CRUSADE_TARGET = CAIRO
	m.fire("DillemaOrIncidentStarted", { string = OWNED_DILEMMA })
	eq(env.CRUSADE_END_EVENT_OPEN, false)
end)

test("CRUS-9: defence armies are killed queued, at the next human turn start, not at the end of the crusade", function()
	local a = same(function(m, env)
		begin(m)
		env.CRUSADE_DEFENSIVE_FORCES = { 901 }
		env.End_Crusade("aborted")
		eq(#calls(m, "kill_character"), 0)
		turn_start(m, "mk_fact_sweden")
		eq(#calls(m, "kill_character"), 0)
		turn_start(m, HUNGARY)
		turn_start(m, FRANCE)
	end)
	eq_log(calls(a, "kill_character"), { { "kill_character", "character_cqi:901", true, true } })
end)

test("CRUS-9: a pending purge survives a save and load and runs once", function()
	local m, env = machine()
	env.CRUSADE_DEFENSIVE_FORCES = { 901 }
	env.CRUSADE_DEFENSIVE_PURGE_PENDING = true
	m.save()
	local m2 = machine({ saved = m.saved, new_game = false })
	turn_start(m2, HUNGARY)
	turn_start(m2, FRANCE)
	eq(#calls(m2, "kill_character"), 1)
end)

test("CRUS-10: defence army experience uses Normal in MP, whatever each player's difficulty", function()
	local function run(local_faction, difficulty)
		local m, env = machine({ local_faction = local_faction, difficulty = difficulty })
		env.Crusade_Defense_Force(901)
		return m
	end
	local a, b = run(FRANCE, 0), run(HUNGARY, -3)
	eq_log(a.log, b.log)
	eq_log(calls(a, "award_experience_level"), { { "award_experience_level", "character_cqi:901", 2 } })
end)

------------------------------------------------------------------------ Every other listener that runs in MP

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
		is_faction_leader = function() return is_leader end,
		trait_level = function() return 0 end,
	}
end

test("battles: crusaders and defenders get the same traits on every PC, from either battle event", function()
	local a = same(function(m, env)
		begin(m)
		env.CURRENT_CRUSADE_FACTIONS_JOINED = { FRANCE }
		battle(m, FRANCE, TARGET, true)
		m.fire("CharacterCompletedBattle", { character = function() return general(m, FRANCE, 11, true) end })
		m.fire("CharacterParticipatedAsSecondaryGeneralInBattle", { character = function() return general(m, FRANCE, 12, false) end })
		battle(m, FRANCE, TARGET, false)
		m.fire("CharacterCompletedBattle", { character = function() return general(m, TARGET, 31, false) end })
	end)
	eq_log(calls(a, "force_add_trait"), {
		{ "force_add_trait", "character_cqi:11", "mk_trait_crusades_crusader_king", true },
		{ "force_add_trait", "character_cqi:12", "mk_trait_crusades_crusader", true },
		{ "force_add_trait", "character_cqi:31", "mk_trait_crusades_mujahid", true },
	})
end)

-- E1 (rig 2026-11-28, 62 SERR from turn 11, identical on both PCs): a battle against the rebels, whose faction object has no allied_with.
test("E1: a crusader's battle against the rebels ends the listener quietly, from either battle event, and gives no crusade trait", function()
	for _, mp in ipairs({ true, false }) do
		local m, env = machine({ rebels_object = true, multiplayer = mp })
		begin(m)
		env.CURRENT_CRUSADE_FACTIONS_JOINED = { FRANCE }
		for _, event in ipairs({ "CharacterCompletedBattle", "CharacterParticipatedAsSecondaryGeneralInBattle" }) do
			for _, rebels_attack in ipairs({ false, true }) do
				m.pending_battle = {
					has_attacker = function() return true end, has_defender = function() return true end,
					attacker_battle_result = function() return "heroic_victory" end, defender_battle_result = function() return "crushing_defeat" end,
					attacker = function() return { faction = function() return faction(m, rebels_attack and "rebels" or FRANCE) end, won_battle = function() return not rebels_attack end } end,
					defender = function() return { faction = function() return faction(m, rebels_attack and FRANCE or "rebels") end, won_battle = function() return rebels_attack end } end,
				}
				m.fire(event, { character = function() return general(m, FRANCE, 11, true) end })
			end
		end
		eq(#calls(m, "force_add_trait"), 0)
	end
end)

-- E1 (rig 2026-11-28, 62 SERR from turn 11, identical on both PCs; CRUS-13): the listener called allied_with on the character, which only a faction has.
test("E1: a battle of a realm that is neither on the crusade nor the target's side ends quietly with no trait, from either battle event", function()
	local m = machine({ rebels_object = true })
	begin(m)
	m.env.CURRENT_CRUSADE_FACTIONS_JOINED = { FRANCE }
	battle(m, HUNGARY, SWEDEN, true)
	m.fire("CharacterCompletedBattle", { character = function() return general(m, HUNGARY, 41, false) end })
	m.fire("CharacterParticipatedAsSecondaryGeneralInBattle", { character = function() return general(m, HUNGARY, 42, false) end })
	eq(#calls(m, "force_add_trait"), 0)
end)

test("E1: an ally of the target owner gets the mujahid trait for beating a crusader, and nothing for beating a realm that isn't on the crusade", function()
	local m = machine({ rebels_object = true })
	begin(m)
	m.env.CURRENT_CRUSADE_FACTIONS_JOINED = { FRANCE }
	m.set_allied(SWEDEN, TARGET, true)
	battle(m, FRANCE, SWEDEN, false)
	m.fire("CharacterCompletedBattle", { character = function() return general(m, SWEDEN, 51, false) end })
	battle(m, HUNGARY, SWEDEN, false)
	m.fire("CharacterCompletedBattle", { character = function() return general(m, SWEDEN, 52, false) end })
	eq_log(calls(m, "force_add_trait"), { { "force_add_trait", "character_cqi:51", "mk_trait_crusades_mujahid", true } })
end)

test("E1: a crusader's battle against the target owner's ally still gives the trait, and the rebels' own battle against the target is left alone", function()
	local m = machine({ rebels_object = true })
	begin(m)
	m.env.CURRENT_CRUSADE_FACTIONS_JOINED = { FRANCE }
	battle(m, FRANCE, TARGET, true)
	m.fire("CharacterCompletedBattle", { character = function() return general(m, FRANCE, 11, true) end })
	eq_log(calls(m, "force_add_trait"), { { "force_add_trait", "character_cqi:11", "mk_trait_crusades_crusader_king", true } })
end)

test("ancillaries: the roll is the model's, so every PC gives the same ancillaries", function()
	local a = same(function(m, env)
		begin(m)
		env.CURRENT_CRUSADE_FACTIONS_JOINED = { FRANCE }
		env.CURRENT_CRUSADE_TARGET_OWNED_REGIONS = { CAIRO }
		for i = 1, 400 do
			local character = {
				has_region = function() return true end,
				region = function() return { name = function() return CAIRO end } end,
				faction = function() return faction(m, FRANCE) end,
				has_ancillary = function() return false end,
				cqi = function() return i end,
			}
			m.fire("CharacterTurnStart", { character = function() return character end })
		end
	end)
	ok(#calls(a, "force_add_ancillary") > 0, "no ancillary rolled: the test proved nothing")
end)

test("defence armies: every PC spawns the same armies, each set up in its create_force callback; a human target gets none", function()
	local a = same(function(m) begin(m) end, { spawn = true })
	eq(#calls(a, "create_force"), 3)
	eq(#calls(a, "set_character_immortality"), 3)
	eq(#calls(a, "disable_movement_for_character"), 3)
	local b = same(function(m) begin(m) end, { spawn = true, target_human = true, locals = { FRANCE, TARGET } })
	eq(#calls(b, "create_force"), 0)
end)

test("a crusade mission issued after the end is cancelled on every PC", function()
	local a = same(function(m, env)
		begin(m)
		env.End_Crusade("aborted")
		m.fire("MissionIssued", { faction = function() return faction(m, FRANCE) end,
			mission = function() return { mission_record_key = function() return ATTACK_KEY end } end })
	end)
	eq_log(calls(a, "cancel_custom_mission"), { { "cancel_custom_mission", FRANCE, ATTACK_KEY } })
end)

test("the end of a Levant crusade hands AI Catholic conquests to Jerusalem, on every PC", function()
	local a = same(function(m, env)
		begin(m)
		env.CURRENT_CRUSADE_TARGET_OWNED_REGIONS = { "r_a", "r_fr" }
		env.End_Crusade("aborted")
	end)
	eq_log(calls(a, "Transfer_Region_To_Faction"), { { "Transfer_Region_To_Faction", "r_a", JERUSALEM_KEY } })
end)

test("a faction leaving the crusade leaves it on every PC", function()
	local envs = {}
	local a = same(function(m, env)
		begin(m)
		env.CURRENT_CRUSADE_FACTIONS_JOINED = { FRANCE, HUNGARY }
		m.set_war(HUNGARY, TARGET, true)
		env.Remove_Faction_From_Crusade(HUNGARY)
		table.insert(envs, env)
	end)
	eq(envs[1].CURRENT_CRUSADE_FACTIONS_JOINED, { FRANCE })
	eq(#calls(a, "force_make_peace"), 1)
end)

test("reload: a crusade saved while active still ends, and a reloaded game matches one that never reloaded", function()
	local function run(reload)
		local m, env = machine()
		begin(m)
		dilemma_choice(m, FRANCE, JOIN_CAIRO, 0)
		if reload then
			m.save()
			m, env = machine({ saved = m.saved, new_game = false })
		end
		local before = #m.log
		garrison(m, CAIRO, FRANCE)
		local out = {}
		for i = before + 1, #m.log do table.insert(out, m.log[i]) end
		return out, env
	end
	local continuous = run(false)
	local reloaded, env = run(true)
	eq(env.CRUSADE_ACTIVE, false)
	eq_log(reloaded, continuous)
end)

test("MP: the recruitment panel is not populated, and the intro movie plays once", function()
	local a = same(function(m, env)
		begin(m)
		env.End_Crusade("aborted")
		env.CRUSADE_REGIONS = { [CAIRO] = 2500 }
		env.CRUSADE_PRELIMINARY_SENT = true
		env.NEXT_CRUSADE_START_TURN = 11
		turn_start(m, FRANCE)
		eq(env.CRUSADE_ACTIVE, true)
	end)
	eq(#calls(a, "PopulateCrusaderRecruitmentPanel"), 0)
	eq_log(calls(a, "Cutscene_Play"), { { "Cutscene_Play", "mk1212_crusades_intro" } })
end)

test("MP: an old save where crusades never ran starts the Fifth at the next human turn start, for its full length", function()
	local m, env = machine({ new_game = false, turn = 30, saved = { CURRENT_CRUSADE = 4 } })
	eq(env.CRUSADE_ACTIVE, false)
	turn_start(m, "mk_fact_sweden")
	eq(env.CRUSADE_ACTIVE, false)
	turn_start(m, FRANCE)
	eq(env.CRUSADE_ACTIVE, true)
	eq(env.NEXT_CRUSADE_START_TURN + env.CRUSADE_DURATION, 55)
end)

test("MP: our crusade state survives a save and load", function()
	local m, env = machine({ target_human = true })
	begin(m)
	env.CRUSADE_OWNED_TARGET_DILEMMA_FACTION = HUNGARY
	env.MP_CRUSADE_RECRUITED = { [FRANCE] = { mk_mio_t1_templar_knights = 1 } }
	m.save()
	local _, env2 = machine({ saved = m.saved, new_game = false, target_human = true })
	eq(env2.CURRENT_CRUSADE_DEFENSE_MISSION_KEY, DEFENSE_KEY)
	eq(env2.CRUSADE_OWNED_TARGET_DILEMMA_FACTION, HUNGARY)
	eq(env2.Crusade_Recruit_Units_Left("mk_mio_t1_templar_knights", FRANCE), env2.CURRENT_CRUSADE_RECRUITABLE_UNITS_CAPS.mk_mio_t1_templar_knights - 1)
end)

test("MP: a human's religion change only ends the Jerusalem mission of the human who holds it", function()
	local a = same(function(m, env)
		env.MISSION_TAKE_JERUSALEM_ACTIVE = true
		env.MISSION_TAKE_JERUSALEM_FACTION = HUNGARY
		env.CURRENT_CRUSADE_TARGET_OWNER = TARGET
		m.fire("FactionReligionConverted", { faction = function() return faction(m, FRANCE) end })
	end)
	eq(#calls(a, "cancel_custom_mission"), 0)
end)

test("MP: after a crusade, the old target owner turning Catholic does not end it a second time", function()
	local m, env = machine({ favour = true })
	env.PAPAL_FAVOUR_SYSTEM_ACTIVE = true
	env.Update_Pope_Favour = function() end
	begin(m)
	env.End_Crusade("aborted")
	local start = env.NEXT_CRUSADE_START_TURN
	local messages = #calls(m, "show_message_event")
	local owner = faction(m, TARGET)
	env.FactionReligionConverted_Pope({ faction = function()
		return setmetatable({ state_religion = function() return CATHOLIC end }, { __index = owner })
	end })
	eq(#calls(m, "show_message_event"), messages)
	eq(env.NEXT_CRUSADE_START_TURN, start)
end)

------------------------------------------------------------------------ SP: the flow matches the new original/

local function sp_log(opts, run)
	opts.multiplayer = false
	opts.hungary_ai = true
	local m, env = machine(opts)
	run(m, env)
	return m.log, m.draws
end

local function sp_same(name, run, extra)
	test("SP unchanged: " .. name, function()
		local base, src = { original = true }, {}
		for k, v in pairs(extra or {}) do base[k] = v src[k] = v end
		local log_a, draws_a = sp_log(base, run)
		local log_b, draws_b = sp_log(src, run)
		ok(#log_a > 0, "the scenario logged nothing: the test proves nothing")
		eq_log(log_b, log_a)
		eq_log(draws_b, draws_a)
	end)
end

local function close_movie(m) m.fire("PanelClosedCampaign", { string = "event_movie_panel" }) end

sp_same("the preliminary message", function(m) turn_start(m, FRANCE) end, { turn = 10 })

sp_same("the start, after the intro movie closes", function(m)
	begin(m)
	close_movie(m)
end)

sp_same("the start of a save made with the movie open, after the loading screen", function(m, env)
	begin(m)
	m.save()
	m.load()
	env.Add_Crusade_Event_Listeners()
	m.fire("LoadingScreenDismissed", {})
end)

sp_same("joining through the dilemma, and refusing it", function(m, env)
	begin(m)
	close_movie(m)
	dilemma_choice(m, FRANCE, JOIN_CAIRO, 0)
	dilemma_choice(m, FRANCE, JOIN_CAIRO, 1)
end)

sp_same("refusing the dilemma", function(m)
	begin(m)
	close_movie(m)
	dilemma_choice(m, FRANCE, JOIN_CAIRO, 1)
end)

sp_same("a crusade against an AI, won", function(m)
	begin(m)
	close_movie(m)
	dilemma_choice(m, FRANCE, JOIN_CAIRO, 0)
	turn_start(m, "mk_fact_sweden")
	turn_start(m, JERUSALEM_KEY)
	garrison(m, CAIRO, FRANCE)
end)

sp_same("a crusade against the human player", function(m)
	turn_start(m, "mk_fact_sweden")
	begin(m)
	close_movie(m)
	mission_failed(m, TARGET, DEFENSE_KEY)
end, { local_faction = TARGET, target_human = true })

sp_same("the timeout", function(m)
	begin(m)
	close_movie(m)
	dilemma_choice(m, FRANCE, JOIN_CAIRO, 0)
	m.set_turn(36)
	turn_start(m, FRANCE)
end)

sp_same("the timeout of a crusade against the human player", function(m)
	turn_start(m, TARGET)
	close_movie(m)
	m.set_turn(36)
	turn_start(m, TARGET)
end, { local_faction = TARGET, target_human = true })

sp_same("the old target owner turning Catholic after a crusade does not end it again", function(m, env)
	begin(m)
	env.End_Crusade("aborted")
	local owner = faction(m, TARGET)
	env.FactionReligionConverted_Pope({ faction = function()
		return setmetatable({ state_religion = function() return CATHOLIC end }, { __index = owner })
	end })
end, { favour = true })

sp_same("defence armies are spawned, then killed at once, unqueued", function(m, env)
	begin(m)
	env.End_Crusade("aborted")
end, { spawn = true })

sp_same("difficulty sets the defence army's experience", function(m, env) env.Crusade_Defense_Force(901) end, { difficulty = -3 })

local function sp_cairo_won(m)
	begin(m)
	close_movie(m)
	dilemma_choice(m, FRANCE, JOIN_CAIRO, 0)
	m.set_war(FRANCE, TARGET, true)
	m.set_region_owner(CAIRO, FRANCE)
	m.set_turn(12)
	turn_start(m, FRANCE)
end

sp_same("the Fifth takes Cairo and the player sells it", function(m, env)
	sp_cairo_won(m)
	dilemma_choice(m, FRANCE, OWNED_DILEMMA, 0)
end)

sp_same("the Fifth takes Cairo and the player pushes on to Jerusalem and takes it", function(m, env)
	sp_cairo_won(m)
	dilemma_choice(m, FRANCE, OWNED_DILEMMA, 1)
	m.set_region_owner(JERUSALEM, FRANCE)
	garrison(m, JERUSALEM, FRANCE)
	m.run_timers()
end)

sp_same("the Jerusalem mission completed at the player's turn start, then handed over on the timer", function(m, env)
	env.CURRENT_CRUSADE = 5
	env.CURRENT_CRUSADE_TARGET = CAIRO
	env.CURRENT_CRUSADE_TARGET_OWNER = TARGET
	env.MISSION_TAKE_JERUSALEM_ACTIVE = true
	env.MISSION_TAKE_JERUSALEM_FACTION = FRANCE
	m.set_war(FRANCE, TARGET, true)
	turn_start(m, FRANCE)
	m.run_timers()
end, { france_regions = { JERUSALEM }, target_regions = { CAIRO } })

sp_same("a College crusade against an excommunicated Catholic, joined by AI, won", function(m, env)
	env.CURRENT_CRUSADE = 5
	env.NEXT_CRUSADE_START_TURN = 99
	env.CRUSADE_INTRO_CUTSCENE_PLAYED = true
	turn_start(m, FRANCE)
	college_crusade(m, env, "r_a", SWEDEN, FRANCE)
	turn_start(m, JERUSALEM_KEY)
	garrison(m, "r_a", FRANCE)
end, { excommunicated = EXCOMMUNICATED, jerusalem_forces = SWEDEN_FORCES })

sp_same("a College crusade against an excommunicated Catholic, reconciled", function(m, env)
	env.CURRENT_CRUSADE = 5
	env.NEXT_CRUSADE_START_TURN = 99
	env.CRUSADE_INTRO_CUTSCENE_PLAYED = true
	turn_start(m, FRANCE)
	college_crusade(m, env, "r_a", SWEDEN, FRANCE)
	env.FACTION_EXCOMMUNICATED[SWEDEN] = nil
	m.set_turn(12)
	turn_start(m, FRANCE)
end, { excommunicated = { [SWEDEN] = true } })

sp_same("a random crusade, scheduled after the Fifth", function(m, env)
	env.CRUSADE_REGIONS = WORLD_CRUSADE_REGIONS
	begin(m)
	close_movie(m)
	env.End_Crusade("aborted")
	m.set_turn(env.NEXT_CRUSADE_START_TURN - 1)
	turn_start(m, FRANCE)
	m.set_turn(env.NEXT_CRUSADE_START_TURN)
	turn_start(m, FRANCE)
end)

test("SP unchanged: the owned-target dilemma sets the saved flag", function()
	local m, env = machine({ multiplayer = false, hungary_ai = true })
	env.CURRENT_CRUSADE = 5
	env.CURRENT_CRUSADE_TARGET = CAIRO
	m.fire("DillemaOrIncidentStarted", { string = OWNED_DILEMMA })
	eq(env.CRUSADE_END_EVENT_OPEN, true)
end)
