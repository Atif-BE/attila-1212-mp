-- PUI-5 (TWASE_PLAN phase 6, step 3): with TWASE on every machine, the army's "Join crusade" button acts in MP as in
-- SP (1212 25.11.26, S-009: the bundle and a point of favour for each army pledged, and the faction joins on its first
-- army), on every machine through MP_Send. 1212's join dilemma is offered either way. PUI-6: the list of armies on
-- crusade is wiped when a crusade ends or begins. S-010: the click path on 1212 25.11.26's pope UI.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")
local Net = require("lib/twase_net")

local CATHOLIC = "att_rel_chr_catholic"
local SUNNI = "att_rel_semitic_paganism"
local CAIRO = "att_reg_aegyptus_oxyrhynchus"
local JERUSALEM = "att_reg_palaestinea_aelia_capitolina"
local ATTACK_KEY = "mk_mission_crusades_take_cairo_fifth_crusade"
local FRANCE, HUNGARY, TARGET = "mk_fact_france", "mk_fact_hungary", "mk_fact_ayyubids"
local JOIN_CAIRO = "mk_dilemma_crusades_join_aegyptus_oxyrhynchus"

local function world()
	return {
		{ name = FRANCE, human = true, religion = CATHOLIC, regions = { "r_fr" }, leader_cqi = 11, forces = {
			{ cqi = 11, x = 1, y = 1, units = 8 }, { cqi = 12, x = 1, y = 2, units = 5 },
			{ cqi = 13, x = 1, y = 3, units = 1 }, { cqi = 14, x = 1, y = 4, units = 6, upkeep = 0 } } },
		{ name = HUNGARY, human = true, religion = CATHOLIC, regions = { "r_hu" }, leader_cqi = 21, forces = { { cqi = 21, x = 2, y = 2, units = 8 } } },
		{ name = "mk_fact_papacy", religion = CATHOLIC, regions = { "r_rome" } },
		{ name = "mk_fact_jerusalem", religion = CATHOLIC, regions = { "att_reg_syria_antiochia" } },
		{ name = "mk_fact_sweden", religion = CATHOLIC, regions = { "r_a", "r_b", "r_c", "r_d" } },
		{ name = TARGET, religion = SUNNI, regions = { "att_reg_aegyptus_alexandria", CAIRO, JERUSALEM } },
	}
end

local function machine(net, local_faction, opts)
	opts = opts or {}
	local m = Mock.new({ multiplayer = opts.sp ~= true, local_faction = local_faction, turn = 11, new_game = true, factions = world() })
	local env = Scenario.load(m, { "common/mk1212_common.lua", "common/mk1212_mp_choice.lua", "common/mk1212_mp_send.lua",
		"mechanics/pope/mechanics_pope_lists.lua", "mechanics/pope/mechanics_pope_college.lua", "mechanics/pope/mechanics_pope_crusades.lua",
		"mechanics/pope/mechanics_pope_ui.lua" })
	env.script_error = function(msg) table.insert(m.log, { "script_error", msg }) end
	env.PAPAL_FAVOUR_SYSTEM_ACTIVE = true
	env.POPE_CONTROLLING_FACTION = "mk_fact_papacy"
	env.PAPAL_STATES_KEY = "mk_fact_papacy"
	env.FACTION_EXCOMMUNICATED = {}
	env.FACTIONS_TO_FACTIONS_VASSALIZED = {}
	env.Pope_Turns_Per_Year = function() return 2 end -- mechanics_pope.lua
	env.SpawnValidSettlement = function() return false end
	env.PopulateCrusaderRecruitmentPanel = function() end
	env.Cutscene_Play = function() end
	env.Add_Pope_Favour = function(faction, amount, reason) table.insert(m.log, { "Add_Pope_Favour", faction, amount, reason }) end
	env.Subtract_Pope_Favour = function() end
	env.Update_Pope_Favour = function(faction) table.insert(m.log, { "Update_Pope_Favour", faction:name() }) end
	env.Remove_Excommunication_Manual = function(faction) table.insert(m.log, { "Remove_Excommunication_Manual", faction }) end
	env.Transfer_Region_To_Faction = function() end
	env.UI_LOCALISATION = setmetatable({}, { __index = function(_, k) return k end })
	local ui = { visible = {}, states = {} }
	local component
	component = setmetatable({}, { __index = function(_, method)
		return function(_, value)
			if method == "SetTooltipText" then ui.tooltip = value end
			if method == "SetVisible" then table.insert(ui.visible, value) end
			if method == "SetState" then table.insert(ui.states, value) end
			if method == "CurrentState" then return ui.current or "active" end
			if method == "Position" or method == "Bounds" or method == "Dimensions" then return 0, 0 end
			return component
		end
	end })
	env.UIComponent = function() return component end
	m.cm.ui_root = function() return component end
	if not opts.no_twase then net.attach(m, env, local_faction) end
	m.env = env
	env.Add_MP_Choice_Listeners()
	env.Add_Crusade_Event_Listeners()
	if opts.sp then env.Add_Pope_UI_Listeners() else env.Add_Pope_UI_MP_Listeners() end
	return m, env, ui
end

local function faction(m, key) return m.cm:model():world():faction_by_key(key) end

local function turn_start(m, key)
	local f = faction(m, key)
	m.env.FACTION_TURN = key
	m.fire("FactionTurnStart", { faction = function() return f end })
end

-- Host France and client Hungary loaded and announced, the Fifth Crusade begun, at France's turn
local function session(opts)
	opts = opts or {}
	local net = Net.new()
	local hm, henv, hui = machine(net, FRANCE, opts.host)
	local cm_, cenv, cui = machine(net, HUNGARY, opts.client)
	henv.Add_MP_Send_Listeners()
	cenv.Add_MP_Send_Listeners()
	net.deliver()
	for _, m in ipairs({ hm, cm_ }) do
		turn_start(m, FRANCE)
	end
	return net, hm, henv, hui, cm_, cenv, cui
end

local JOIN_CALLS = { apply_effect_bundle_to_characters_force = true, force_declare_war = true, trigger_mission = true,
	force_diplomacy = true, Add_Pope_Favour = true, trigger_dilemma = true, script_error = true }

local function join_log(m)
	local out = {}
	for _, e in ipairs(m.log) do
		if JOIN_CALLS[e[1]] then table.insert(out, e) end
	end
	return out
end

local function select_army(m, env, cqi)
	local character = m.cm:model():character_for_command_queue_index(cqi)
	env.LAST_CHARACTER_SELECTED = character
	m.fire("CharacterSelected", { character = function() return character end })
end

local function click_join(m, env, cqi)
	select_army(m, env, cqi)
	m.fire("ComponentLClickUp", { string = "button_join_crusade", component = "c" })
end

test("S-010 AC1: given a human clicks Join on one machine, when the message is handled, then the same army gets the bundle and the same favour on both machines", function()
	local net, hm, henv, _, cm_, cenv = session()
	ok(henv.MP_Send_Available() and henv.CRUSADE_ACTIVE, "path off or no crusade")
	local before = #join_log(hm)
	click_join(hm, henv, 12)
	eq(#join_log(hm), before) -- the click itself changes nothing
	net.deliver()
	local log = join_log(hm)
	local new = {}
	for i = before + 1, #log do table.insert(new, log[i]) end
	eq_log(new, {
		{ "apply_effect_bundle_to_characters_force", "mk_bundle_army_crusade", 12, 0, true },
		{ "force_declare_war", FRANCE, TARGET },
		{ "force_diplomacy", FRANCE, TARGET, "peace", false, false },
		{ "force_diplomacy", TARGET, FRANCE, "peace", false, false },
		{ "trigger_mission", FRANCE, ATTACK_KEY },
		{ "Add_Pope_Favour", FRANCE, 1, "joined_crusade" },
	})
	eq_log(join_log(cm_), join_log(hm))
	eq({ henv.CHARACTERS_ON_CRUSADE, cenv.CHARACTERS_ON_CRUSADE }, { { 12 }, { 12 } })
	hm.save()
	cm_.save()
	eq(hm.saved, cm_.saved)
end)

test("PUI-5: a second army of a joined faction joins on its own: its bundle and favour only, no second war or mission", function()
	local net, hm, henv, _, cm_, cenv = session()
	click_join(hm, henv, 12)
	net.deliver()
	local before = #join_log(hm)
	click_join(hm, henv, 11)
	net.deliver()
	local log = join_log(hm)
	eq_log({ log[before + 1], log[before + 2] }, {
		{ "apply_effect_bundle_to_characters_force", "mk_bundle_army_crusade", 11, 0, true },
		{ "Add_Pope_Favour", FRANCE, 1, "joined_crusade" },
	})
	eq(#log, before + 2)
	eq_log(join_log(cm_), log)
	eq(cenv.CHARACTERS_ON_CRUSADE, { 12, 11 })
end)

test("PUI-5: a click that isn't valid in the model is dropped the same way on every machine", function()
	local cases = {
		{ "the army has joined already", 12, function(env) env.CHARACTERS_ON_CRUSADE = { 12 } end },
		{ "not the sender's turn", 12, function(env) env.FACTION_TURN = HUNGARY end },
		{ "an army of one unit", 13, function() end },
		{ "a garrison", 14, function() end },
		{ "another faction's army", 21, function() end },
		{ "no crusade", 12, function(env) env.CRUSADE_ACTIVE = false end },
		{ "an unknown character", 999, function() end },
	}
	for _, case in ipairs(cases) do
		local net, hm, henv, _, cm_, cenv = session()
		local before_h, before_c = #join_log(hm), #join_log(cm_)
		case[3](henv)
		case[3](cenv)
		net.inject(FRANCE, "mpfix1|crusade_join|character=" .. case[2] .. ",crusade=5")
		net.deliver()
		eq(#join_log(hm), before_h, case[1])
		eq(#join_log(cm_), before_c, case[1])
	end
	local net, hm, henv, _, cm_ = session()
	local before = #join_log(hm)
	net.inject(FRANCE, "mpfix1|crusade_join|character=12,crusade=6")
	net.deliver()
	eq(#join_log(hm), before, "an old crusade's click")
end)

test("S-009: 1212's join dilemma is offered with the path on and off, as in SP; with it off the button sends nothing", function()
	for _, opts in ipairs({ {}, { client = { no_twase = true } } }) do
		local _, hm = session(opts)
		local asked = 0
		for _, e in ipairs(join_log(hm)) do if e[1] == "trigger_dilemma" and e[3] == JOIN_CAIRO then asked = asked + 1 end end
		eq(asked, 1)
	end
	local net, hm2, henv2 = session({ client = { no_twase = true } })
	click_join(hm2, henv2, 12)
	eq(#net.queue, 0)
end)

test("PUI-5: the button shows, active, for the local faction's field army that can join; not for others", function()
	local _, hm, henv, hui = session()
	hui.visible, hui.states = {}, {}
	select_army(hm, henv, 12)
	eq({ hui.visible[#hui.visible], hui.states[#hui.states] }, { true, "active" })
	hui.visible, hui.states = {}, {}
	select_army(hm, henv, 13)
	eq(hui.visible[#hui.visible], false)
	hui.visible = {}
	select_army(hm, henv, 21)
	eq(hui.visible[#hui.visible], false)
end)

test("PUI-5: the client's own click joins its army at its turn, on every machine", function()
	local net, hm, henv, _, cm_, cenv = session()
	for _, m in ipairs({ hm, cm_ }) do turn_start(m, HUNGARY) end
	click_join(cm_, cenv, 21)
	net.deliver()
	eq({ henv.CHARACTERS_ON_CRUSADE, cenv.CHARACTERS_ON_CRUSADE }, { { 21 }, { 21 } })
	eq_log(join_log(hm), join_log(cm_))
	ok(henv.HasValue(henv.CURRENT_CRUSADE_FACTIONS_JOINED, HUNGARY), "Hungary did not join")
end)

test("PUI-5: the join dilemma answered after a click has joined the realm does nothing more", function()
	local net, hm, henv, _, cm_, cenv = session()
	click_join(hm, henv, 12)
	net.deliver()
	local before = #join_log(hm)
	for _, m in ipairs({ hm, cm_ }) do
		local f = faction(m, FRANCE)
		m.fire("DilemmaChoiceMadeEvent", { faction = function() return f end, dilemma = function() return JOIN_CAIRO end, choice = function() return 0 end })
	end
	eq(#join_log(hm), before)
	eq_log(join_log(cm_), join_log(hm))
end)

test("PUI-5: a click for a general who has died since is dropped on every machine", function()
	local net, hm, henv, _, cm_ = session()
	click_join(hm, henv, 12)
	hm.remove_character(12)
	cm_.remove_character(12)
	local before = #join_log(hm)
	net.deliver()
	eq(#join_log(hm), before)
	eq_log(join_log(cm_), join_log(hm))
end)

test("PUI-5: a click sends while the button reports its hover or pressed state (as it does in game when clicked)", function()
	for _, state in ipairs({ "hover", "down", "selected" }) do
		local net, hm, henv, hui = session()
		select_army(hm, henv, 12)
		hui.current = state
		hm.fire("ComponentLClickUp", { string = "button_join_crusade", component = "c" })
		eq(#net.queue, 1, state)
	end
end)

test("PUI-5: a click with an army already on crusade sends nothing, whatever the button's state", function()
	local net, hm, henv, hui = session()
	select_army(hm, henv, 12)
	table.insert(henv.CHARACTERS_ON_CRUSADE, henv.LAST_CHARACTER_SELECTED:cqi())
	hui.current = "hover"
	hm.fire("ComponentLClickUp", { string = "button_join_crusade", component = "c" })
	eq(#net.queue, 0)
end)

test("PUI-5: an army that joined through the dilemma is recorded, so its button can't give the bundle again", function()
	local net, hm, henv, _, cm_, cenv = session({ client = { no_twase = true } })
	local f = faction(hm, FRANCE)
	hm.fire("DilemmaChoiceMadeEvent", { faction = function() return f end, dilemma = function() return JOIN_CAIRO end, choice = function() return 0 end })
	eq(henv.CHARACTERS_ON_CRUSADE, { 11 })
end)

test("PUI-6: the armies on crusade are wiped when the crusade ends (MP and SP), so they can join the next one", function()
	local net, hm, henv, _, cm_, cenv = session()
	click_join(hm, henv, 12)
	net.deliver()
	henv.End_Crusade("aborted")
	cenv.End_Crusade("aborted")
	eq({ henv.CHARACTERS_ON_CRUSADE, cenv.CHARACTERS_ON_CRUSADE }, { {}, {} })
	local sp = machine(Net.new(), FRANCE, { sp = true })
	sp.env.CHARACTERS_ON_CRUSADE = { 11 }
	turn_start(sp, FRANCE)
	ok(sp.env.CRUSADE_ACTIVE, "SP crusade did not begin")
	eq(sp.env.CHARACTERS_ON_CRUSADE, {}) -- an old save's list from an earlier crusade
	sp.env.CHARACTERS_ON_CRUSADE = { 11 }
	sp.env.End_Crusade("aborted")
	eq(sp.env.CHARACTERS_ON_CRUSADE, {})
end)

test("PUI-5 SP: unchanged, the button joins with the selected army and sends nothing", function()
	local net = Net.new()
	local m, env = machine(net, FRANCE, { sp = true })
	turn_start(m, FRANCE)
	local before = #join_log(m)
	click_join(m, env, 12)
	eq(#net.queue, 0)
	eq(join_log(m)[before + 1], { "apply_effect_bundle_to_characters_force", "mk_bundle_army_crusade", 12, 0, true })
	eq(env.CHARACTERS_ON_CRUSADE, { 12 })
end)
