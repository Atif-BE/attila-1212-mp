-- PUI-2 (TWASE_PLAN phase 6, step 4): with TWASE on every machine, crusader recruitment works in MP as in SP, on
-- every machine through MP_Send, with separate caps per faction (user, 2026-11-03). Off without the path; SP unchanged.
-- S-010: on 1212 25.11.26's pope UI the card is found with Get_Crusader_Card_Pope_UI. As in game, a click comes from a
-- component inside the card, and the card itself only reports NewState (our old "_crusader"/"active" test never matched).

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")
local Net = require("lib/twase_net")

local CATHOLIC = "att_rel_chr_catholic"
local SUNNI = "att_rel_semitic_paganism"
local CAIRO = "att_reg_aegyptus_oxyrhynchus"
local JERUSALEM = "att_reg_palaestinea_aelia_capitolina"
local FRANCE, HUNGARY, TARGET = "mk_fact_france", "mk_fact_hungary", "mk_fact_ayyubids"

local function world()
	return {
		{ name = FRANCE, human = true, religion = CATHOLIC, regions = { "r_fr" }, leader_cqi = 11, forces = {
			{ cqi = 11, x = 1, y = 1, units = 8 }, { cqi = 12, x = 1, y = 2, units = 5 },
			{ cqi = 15, x = 1, y = 5, units = 20 }, { cqi = 16, x = 1, y = 6, units = 5, region_religion = SUNNI } } },
		{ name = HUNGARY, human = true, religion = CATHOLIC, regions = { "r_hu" }, leader_cqi = 21, forces = { { cqi = 21, x = 2, y = 2, units = 8 } } },
		{ name = "mk_fact_papacy", religion = CATHOLIC, regions = { "r_rome" } },
		{ name = "mk_fact_jerusalem", religion = CATHOLIC, regions = { "att_reg_syria_antiochia" } },
		{ name = "mk_fact_sweden", religion = CATHOLIC, regions = { "r_a", "r_b", "r_c", "r_d" } },
		{ name = TARGET, religion = SUNNI, regions = { "att_reg_aegyptus_alexandria", CAIRO, JERUSALEM } },
	}
end

local function machine(net, local_faction, opts)
	opts = opts or {}
	local factions = world()
	local m = Mock.new({ multiplayer = opts.sp ~= true, local_faction = local_faction, turn = 11, new_game = true, factions = factions })
	m.factions_config = factions
	local scripts = { "common/mk1212_common.lua", "mechanics/pope/mechanics_pope_lists.lua", "mechanics/pope/mechanics_pope_college.lua",
		"mechanics/pope/mechanics_pope_crusades.lua", "mechanics/pope/mechanics_pope_ui.lua" }
	if not opts.original then
		table.insert(scripts, 2, "common/mk1212_mp_send.lua")
		table.insert(scripts, 2, "common/mk1212_mp_choice.lua")
	end
	local env = Scenario.load(m, scripts, { original = opts.original })
	if opts.protocol then env.MP_SEND_PROTOCOL = opts.protocol end
	env.script_error = function(msg) table.insert(m.log, { "script_error", msg }) end
	env.PAPAL_FAVOUR_SYSTEM_ACTIVE = true
	env.POPE_CONTROLLING_FACTION = "mk_fact_papacy"
	env.PAPAL_STATES_KEY = "mk_fact_papacy"
	env.FACTION_EXCOMMUNICATED = {}
	env.FACTIONS_TO_FACTIONS_VASSALIZED = {}
	env.Pope_Turns_Per_Year = function() return 2 end -- mechanics_pope.lua
	env.SpawnValidSettlement = function() return false end
	env.Cutscene_Play = function() end
	env.Add_Pope_Favour = function() end
	env.Subtract_Pope_Favour = function() end
	env.Update_Pope_Favour = function() end
	env.Remove_Excommunication_Manual = function() end
	env.Transfer_Region_To_Faction = function() end
	env.UpdateUnitInformationPanel = function() end
	env.SetUnitInformationPanelVisible = function() end
	env.UI_LOCALISATION = setmetatable({}, { __index = function(_, k) return k end })
	env.UNIT_NAMES_LOCALISATION = {}
	local ui = { visible = {}, texts = {} }
	local component
	local function generic(method, value)
		if method == "SetVisible" then table.insert(ui.visible, value) end
		if method == "SetStateText" then table.insert(ui.texts, value) end
		if method == "TriggerShortcut" then ui.shortcuts = (ui.shortcuts or 0) + 1 end
		if method == "CurrentState" then return ui.current or "active" end
		if method == "Visible" then return false end
		if method == "ChildCount" then return 0 end
		if method == "Id" then return "x" end
		if method == "Position" or method == "Bounds" or method == "Dimensions" then return 0, 0 end
		return component
	end
	component = setmetatable({}, { __index = function(_, method) return function(_, value) return generic(method, value) end end })
	-- A component of a card (card_part): its own id, parent and state; anything else as the generic component.
	local function node(n)
		return setmetatable({}, { __index = function(_, method)
			return function(_, value)
				if method == "Id" then return n.id end
				if method == "Parent" then return n.parent end
				if method == "CurrentState" then return n.state end
				return generic(method, value)
			end
		end })
	end
	env.UIComponent = function(address)
		if type(address) == "table" and address.id then return node(address) end
		return component
	end
	m.cm.ui_root = function() return component end
	if not opts.no_twase and not opts.original then net.attach(m, env, local_faction) end
	m.env = env
	if not opts.original then env.Add_MP_Choice_Listeners() end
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

-- France's army 12 and Hungary's army 21 on crusade, at France's turn
local function session(opts)
	opts = opts or {}
	local net = Net.new()
	local hm, henv, hui = machine(net, FRANCE, opts.host)
	local cm_, cenv = machine(net, HUNGARY, opts.client)
	henv.Add_MP_Send_Listeners()
	cenv.Add_MP_Send_Listeners()
	net.deliver()
	for _, m in ipairs({ hm, cm_ }) do
		turn_start(m, FRANCE)
		m.env.CHARACTERS_ON_CRUSADE = { 12, 15, 16, 21 }
	end
	return net, hm, henv, hui, cm_, cenv
end

local function recruits(m)
	local out = {}
	for _, e in ipairs(m.log) do
		if e[1] == "add_unit_to_force" or e[1] == "script_error" then table.insert(out, e) end
	end
	return out
end

local function unit_of(env) return env.CURRENT_CRUSADE_RECRUITABLE_UNITS[1] end

-- What the game sends for a click on a crusader card: the card's icon, inside the <unit>_crusader card, whose only state is NewState
local function card_part(unit)
	return { id = "unit_icon", state = "active", parent = { id = unit .. "_crusader", state = "NewState" } }
end

local function click_card(m, env, cqi, unit)
	env.LAST_CHARACTER_SELECTED = m.cm:model():character_for_command_queue_index(cqi)
	env.CRUSADER_RECRUITMENT_PANEL_OPEN = true
	m.fire("ComponentLClickUp", { string = "unit_icon", component = card_part(unit) })
end

local function click_join(m, env, cqi)
	local character = m.cm:model():character_for_command_queue_index(cqi)
	env.LAST_CHARACTER_SELECTED = character
	m.fire("CharacterSelected", { character = function() return character end })
	m.fire("ComponentLClickUp", { string = "button_join_crusade", component = "c" })
end

test("S-010 AC2: given a human recruits a crusader card on one machine, when the message is handled, then the unit and the per-faction cap change identically on both machines", function()
	local net, hm, henv, _, cm_, cenv = session()
	local unit = unit_of(henv)
	ok(unit and henv.MP_Send_Available(), "no unit or path off")
	local cap = henv.CURRENT_CRUSADE_RECRUITABLE_UNITS_CAPS[unit]
	click_card(hm, henv, 12, unit)
	eq(recruits(hm), {}) -- the click itself changes nothing
	net.deliver()
	eq_log(recruits(hm), { { "add_unit_to_force", unit, 12 } })
	eq_log(recruits(cm_), recruits(hm))
	eq({ henv.Crusade_Recruit_Units_Left(unit, FRANCE), cenv.Crusade_Recruit_Units_Left(unit, FRANCE) }, { cap - 1, cap - 1 })
	eq(henv.Crusade_Recruit_Units_Left(unit, HUNGARY), cap)
	eq(henv.CURRENT_CRUSADE_RECRUITABLE_UNITS_CAPS[unit], cap) -- 1212's shared table stays whole in MP
	hm.save()
	cm_.save()
	eq(hm.saved, cm_.saved)
end)

test("PUI-2: caps are per faction: one faction using up a unit leaves the other's untouched", function()
	local net, hm, henv, _, cm_, cenv = session()
	local unit = unit_of(henv)
	local cap = henv.CURRENT_CRUSADE_RECRUITABLE_UNITS_CAPS[unit]
	for _ = 1, cap + 1 do click_card(hm, henv, 12, unit) end
	net.deliver()
	eq(#recruits(hm), cap) -- the extra one is dropped
	eq(henv.Crusade_Recruit_Units_Left(unit, FRANCE), 0)
	for _, m in ipairs({ hm, cm_ }) do turn_start(m, HUNGARY) end
	click_card(cm_, cenv, 21, unit)
	net.deliver()
	eq(recruits(cm_)[#recruits(cm_)], { "add_unit_to_force", unit, 21 })
	eq({ henv.Crusade_Recruit_Units_Left(unit, HUNGARY), cenv.Crusade_Recruit_Units_Left(unit, HUNGARY) }, { cap - 1, cap - 1 })
	eq_log(recruits(cm_), recruits(hm))
end)

test("PUI-2: a recruit that isn't valid in the model is dropped the same way on every machine", function()
	local cases = {
		{ "an army not on crusade", 11, nil, function() end },
		{ "an army of 20 units", 15, nil, function() end },
		{ "an army in a non-Catholic region", 16, nil, function() end },
		{ "another faction's army", 21, nil, function() end },
		{ "not the sender's turn", 12, nil, function(env) env.FACTION_TURN = HUNGARY end },
		{ "no crusade", 12, nil, function(env) env.CRUSADE_ACTIVE = false end },
		{ "a unit not of this crusade", 12, "mk_not_a_crusader_unit", function() end },
		{ "a faction no longer Catholic", 12, nil, function(env) env.TEST_NOT_CATHOLIC = true end },
	}
	for _, case in ipairs(cases) do
		local net, hm, henv, _, cm_, cenv = session()
		case[4](henv)
		case[4](cenv)
		if henv.TEST_NOT_CATHOLIC then
			hm.factions_config[1].religion = "att_rel_chr_orthodox"
			cm_.factions_config[1].religion = "att_rel_chr_orthodox"
		end
		net.inject(FRANCE, "mpfix1|crusade_recruit|character=" .. case[2] .. ",crusade=5,unit=" .. (case[3] or unit_of(henv)))
		net.deliver()
		eq(recruits(hm), {}, case[1])
		eq(recruits(cm_), {}, case[1])
	end
	local net, hm, henv = session()
	net.inject(FRANCE, "mpfix1|crusade_recruit|character=12,crusade=6,unit=" .. unit_of(henv))
	net.deliver()
	eq(recruits(hm), {}, "an old crusade's click")
end)

test("PUI-2: the counts survive a save and load; an old save has none; a new crusade starts them again", function()
	local net, hm, henv = session()
	local unit = unit_of(henv)
	local cap = henv.CURRENT_CRUSADE_RECRUITABLE_UNITS_CAPS[unit]
	click_card(hm, henv, 12, unit)
	net.deliver()
	hm.save()
	local saved = hm.saved
	local _, m2, env2 = session()
	m2.saved = saved
	m2.load()
	eq(env2.Crusade_Recruit_Units_Left(unit, FRANCE), cap - 1)
	local _, m3, env3 = session()
	m3.saved = { MP_CRUSADE_RECRUITED = nil }
	m3.load()
	eq(env3.MP_CRUSADE_RECRUITED, {})
	env2.Begin_Crusade(CAIRO, faction(m2, TARGET))
	eq(env2.MP_CRUSADE_RECRUITED, {})
end)

test("PUI-2: with the path off the card sends nothing; with it on, the refresh is queued on the sending machine only", function()
	local net, hm, henv = session({ client = { no_twase = true } })
	click_card(hm, henv, 12, unit_of(henv))
	eq(#net.queue, 0)
	local net2, hm2, henv2, _, cm2 = session()
	local function refreshes(m)
		local n = 0
		for _, e in ipairs(m.log) do if e[1] == "add_time_trigger" and e[2] == "Crusader_Recruit_MP_Refresh" then n = n + 1 end end
		return n
	end
	click_card(hm2, henv2, 12, unit_of(henv2))
	net2.deliver()
	eq({ refreshes(hm2), refreshes(cm2) }, { 1, 0 })
end)

test("PUI-2: the crusaders button shows for the local army on crusade in a Catholic region, and not otherwise", function()
	local _, hm, henv, hui = session()
	local function shown(cqi)
		hui.visible = {}
		local character = hm.cm:model():character_for_command_queue_index(cqi)
		hm.fire("CharacterSelected", { character = function() return character end })
		return hui.visible[1]
	end
	eq(shown(12), true)
	eq(shown(16), false)
	eq(shown(11), false)
end)

test("PUI-2: the refresh after a recruit never fires the auto-merge shortcut in MP (UI only); SP's click fires it once", function()
	local net, hm, henv, hui = session()
	click_card(hm, henv, 12, unit_of(henv))
	net.deliver()
	for _, tab in ipairs({ "selected", "active" }) do
		hui.current = tab
		hm.run_timers()
		hm.run_timers()
	end
	eq(hui.shortcuts, nil)
	local sp, spenv, spui = machine(Net.new(), FRANCE, { sp = true })
	turn_start(sp, FRANCE)
	click_card(sp, spenv, 12, unit_of(spenv))
	eq(spui.shortcuts, 1)
end)

test("PUI-2: the crusaders button doesn't show for a lone general on crusade (SP parity)", function()
	local _, hm, henv, hui = session()
	hm.factions_config[1].forces[2].units = 1
	hui.visible = {}
	local character = hm.cm:model():character_for_command_queue_index(12)
	hm.fire("CharacterSelected", { character = function() return character end })
	eq(hui.visible[1], false)
end)

test("PUI-2 SP: unchanged, the card recruits into the selected army and uses up 1212's shared cap", function()
	local net = Net.new()
	local m, env = machine(net, FRANCE, { sp = true })
	turn_start(m, FRANCE)
	local unit = unit_of(env)
	local cap = env.CURRENT_CRUSADE_RECRUITABLE_UNITS_CAPS[unit]
	click_card(m, env, 12, unit)
	eq(#net.queue, 0)
	eq_log(recruits(m), { { "add_unit_to_force", unit, 12 } })
	eq(env.CURRENT_CRUSADE_RECRUITABLE_UNITS_CAPS[unit], cap - 1)
	eq(env.Crusade_Recruit_Units_Left(unit, FRANCE), cap - 1)
end)

test("S-010 SP: Join and a crusader card do what the new original/ does, call for call", function()
	local runs = {}
	for _, original in ipairs({ false, true }) do
		local m, env, ui = machine(Net.new(), FRANCE, { sp = true, original = original })
		turn_start(m, FRANCE)
		click_join(m, env, 12)
		local unit = unit_of(env)
		click_card(m, env, 12, unit)
		click_card(m, env, 12, unit)
		click_card(m, env, 12, unit)
		table.insert(runs, { m = m, env = env, ui = ui, unit = unit })
	end
	local ours, base = runs[1], runs[2]
	ok(#recruits(base.m) > 0, "the original recruited nothing")
	eq_log(ours.m.log, base.m.log)
	eq_log(ours.m.draws, base.m.draws)
	eq(ours.env.CURRENT_CRUSADE_RECRUITABLE_UNITS_CAPS, base.env.CURRENT_CRUSADE_RECRUITABLE_UNITS_CAPS)
	eq(ours.env.CHARACTERS_ON_CRUSADE, base.env.CHARACTERS_ON_CRUSADE)
	eq(ours.ui.shortcuts, base.ui.shortcuts)
end)

test("S-010 AC3: given a peer on the older protocol 14, when its announcement arrives, then it is refused: the path stays off on both machines, and Join and the crusader cards send nothing", function()
	local net, hm, henv, hui, cm_, cenv = session({ client = { protocol = "14" } })
	eq(henv.MP_SEND_PROTOCOL, "17") -- S-014 conclave_vote after S-013's College actions
	ok(not henv.MP_Send_Available() and not cenv.MP_Send_Available(), "the path is on with an older peer")
	for _, m in ipairs({ hm, cm_ }) do m.env.CHARACTERS_ON_CRUSADE = { 12 } end
	local before = { [hm] = #hm.log, [cm_] = #cm_.log }
	hui.visible = {}
	click_join(hm, henv, 11)
	eq(hui.visible[#hui.visible], false) -- no join button
	click_card(hm, henv, 12, unit_of(henv))
	eq(#net.queue, 0)
	net.inject(HUNGARY, "mpfix1|hello|c=none,p=14,r=0,t=1.4.0") -- the older peer announces itself again
	net.deliver()
	ok(not henv.MP_Send_Available() and not cenv.MP_Send_Available(), "the path came on")
	click_join(hm, henv, 11)
	click_card(hm, henv, 12, unit_of(henv))
	eq(#net.queue, 0)
	for _, m in ipairs({ hm, cm_ }) do
		for i = before[m] + 1, #m.log do
			ok(m.log[i][1] ~= "apply_effect_bundle_to_characters_force" and m.log[i][1] ~= "add_unit_to_force", "state changed with the path off")
		end
	end
	eq({ henv.CHARACTERS_ON_CRUSADE, cenv.CHARACTERS_ON_CRUSADE }, { { 12 }, { 12 } })
	eq({ henv.Crusade_Recruit_Units_Left(unit_of(henv), FRANCE), cenv.Crusade_Recruit_Units_Left(unit_of(cenv), FRANCE) },
		{ henv.CURRENT_CRUSADE_RECRUITABLE_UNITS_CAPS[unit_of(henv)], cenv.CURRENT_CRUSADE_RECRUITABLE_UNITS_CAPS[unit_of(cenv)] })
end)
