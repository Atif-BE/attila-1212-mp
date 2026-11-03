-- ANNEX-7 (TWASE_PLAN phase 6, step 2): with TWASE on every machine, the diplomacy-panel annex button acts in MP as
-- in SP (start, or abort), on every machine through MP_Send, and no annexation dilemma is offered. Without the path
-- the button stays view only and the dilemma stays (ANNEX-1).

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")
local Net = require("lib/twase_net")

local HOST, CLIENT = "mk_fact_hungary", "mk_fact_france"
local SCRIPTS = { "common/mk1212_common.lua", "common/mk1212_mp_choice.lua", "common/mk1212_mp_send.lua",
	"common/mk1212_vassal_tracking.lua", "mechanics/mechanics_lists.lua", "mechanics/mechanics_annex_vassals.lua" }

local function machine(net, local_faction, opts)
	opts = opts or {}
	local m = Mock.new({ multiplayer = opts.sp ~= true, local_faction = local_faction, new_game = false,
		factions = {
			{ name = HOST, human = true, regions = { "r_h1" } },
			{ name = CLIENT, human = true, regions = { "r_f1" } },
			{ name = "mk_fact_croatia", regions = { "r_c1", "r_c2" } },
			{ name = "mk_fact_serbia", regions = { "r_s1" } },
		} })
	local env = Scenario.load(m, SCRIPTS)
	env.script_error = function(msg) table.insert(m.log, { "script_error", msg }) end
	local ui = { states = {} }
	local component
	component = setmetatable({}, { __index = function(_, method)
		return function(_, value)
			if method == "SetTooltipText" then ui.tooltip = value end
			if method == "SetState" then table.insert(ui.states, value) end
			return component
		end
	end })
	env.UIComponent = function() return component end
	m.cm.ui_root = function() return component end
	env.FACTIONS_DFN_LEVEL = {}
	env.highlight_component = function() end
	env.UI_LOCALISATION = setmetatable({}, { __index = function(_, k) return k end })
	env.Get_DFN_Localisation = function(f) return f end
	env.POPULATION_REGIONS_POPULATIONS = {}
	env.FACTIONS_TO_FACTIONS_VASSALIZED = { [HOST] = { "mk_fact_croatia" }, [CLIENT] = { "mk_fact_serbia" } }
	env.FACTIONS_VASSALIZED_DELAYS = opts.delays or { mk_fact_croatia = 0, mk_fact_serbia = 0 }
	env.FACTIONS_VASSALIZED_ANNEXING = { mk_fact_croatia = false, mk_fact_serbia = false }
	env.FACTIONS_VASSALIZED_ANNEXATION_TIME = { mk_fact_croatia = 6, mk_fact_serbia = 3 }
	env.ANNEX_MP_TIMERS_SET = true
	if not opts.no_twase then net.attach(m, env, local_faction) end
	env.Add_MK1212_Common_Listeners()
	env.Add_MP_Choice_Listeners()
	env.Add_Annex_Vassals_Listeners()
	return m, env, ui
end

local function session(opts)
	opts = opts or {}
	local net = Net.new()
	local hm, henv, hui = machine(net, HOST, opts.host)
	local cm_, cenv = machine(net, CLIENT, opts.client)
	for _, env in ipairs({ henv, cenv }) do
		env.Add_MP_Send_Listeners()
		env.FACTION_TURN = opts.turn or HOST
	end
	net.deliver()
	return net, hm, henv, hui, cm_, cenv
end

local ANNEX_CALLS = { trigger_dilemma = true, apply_effect_bundle = true, remove_effect_bundle = true, show_message_event = true, script_error = true }

local function annex_log(m)
	local out = {}
	for _, e in ipairs(m.log) do
		if ANNEX_CALLS[e[1]] and not (e[1] == "remove_effect_bundle" and not tostring(e[2]):find("annex")) then
			table.insert(out, { e[1], e[2], e[3] })
		end
	end
	return out
end

local function click(m, env, vassal)
	env.DIPLOMACY_SELECTED_FACTION = vassal
	m.fire("ComponentLClickUp", { string = "button_annex_vassal", component = "c" })
end

local function turn_start(m, key)
	local f = m.cm:model():world():faction_by_key(key)
	m.fire("FactionTurnStart", { faction = function() return f end })
end

test("ANNEX-7: with the path on, the annex button starts the annexation on every machine, as in SP", function()
	local net, hm, henv, hui, cm_, cenv = session()
	ok(henv.MP_Send_Available(), "path off")
	click(hm, henv, "mk_fact_croatia")
	eq(annex_log(hm), {}) -- the click itself changes nothing
	eq(#net.queue, 1)
	net.deliver()
	eq_log(annex_log(hm), {
		{ "apply_effect_bundle", "mk_bundle_annex_vassal_regions_2", HOST },
		{ "show_message_event", HOST, "message_event_text_text_mpfix_annexation_begun_title" },
	})
	eq_log(annex_log(cm_), annex_log(hm))
	eq({ henv.FACTIONS_VASSALIZED_ANNEXING.mk_fact_croatia, cenv.FACTIONS_VASSALIZED_ANNEXING.mk_fact_croatia }, { true, true })
	eq(hui.states[#hui.states], "inactive")
	hm.save()
	cm_.save()
	eq(hm.saved, cm_.saved)
end)

test("ANNEX-7: a second click aborts it on every machine, with SP's message", function()
	local net, hm, henv, _, cm_, cenv = session()
	click(hm, henv, "mk_fact_croatia")
	net.deliver()
	click(hm, henv, "mk_fact_croatia")
	net.deliver()
	local messages = {}
	for _, e in ipairs(annex_log(hm)) do if e[1] == "show_message_event" then table.insert(messages, e) end end
	eq(messages, {
		{ "show_message_event", HOST, "message_event_text_text_mpfix_annexation_begun_title" },
		{ "show_message_event", HOST, "message_event_text_text_mk_event_annexation_aborted_title" },
	})
	eq({ henv.FACTIONS_VASSALIZED_ANNEXING.mk_fact_croatia, cenv.FACTIONS_VASSALIZED_ANNEXING.mk_fact_croatia }, { false, false })
	eq_log(annex_log(cm_), annex_log(hm))
end)

test("ANNEX-7: a click that isn't valid in the model is dropped the same way on every machine", function()
	local cases = {
		{ "the delay still runs", function(env) env.FACTIONS_VASSALIZED_DELAYS.mk_fact_croatia = 3 end },
		{ "not the sender's turn", function(env) env.FACTION_TURN = CLIENT end },
		{ "not the sender's vassal", function(env) env.FACTIONS_TO_FACTIONS_VASSALIZED[HOST] = {} end },
		{ "annexing another vassal", function(env)
			env.FACTIONS_TO_FACTIONS_VASSALIZED[HOST] = { "mk_fact_croatia", "mk_fact_serbia" }
			env.FACTIONS_VASSALIZED_ANNEXING.mk_fact_serbia = true
		end },
	}
	for _, case in ipairs(cases) do
		local net, hm, henv, _, cm_, cenv = session()
		net.inject(HOST, "mpfix1|annex_vassal|vassal=mk_fact_croatia")
		case[2](henv)
		case[2](cenv)
		net.deliver()
		eq(annex_log(hm), {}, case[1])
		eq(annex_log(cm_), {}, case[1])
	end
end)

test("ANNEX-7: a human vassal is never annexed by a click", function()
	local net, hm, henv, _, cm_, cenv = session()
	for _, env in ipairs({ henv, cenv }) do env.FACTIONS_TO_FACTIONS_VASSALIZED[HOST] = { CLIENT } end
	henv.FACTIONS_VASSALIZED_DELAYS[CLIENT] = 0
	cenv.FACTIONS_VASSALIZED_DELAYS[CLIENT] = 0
	henv.FACTIONS_VASSALIZED_ANNEXING[CLIENT] = false
	cenv.FACTIONS_VASSALIZED_ANNEXING[CLIENT] = false
	click(hm, henv, CLIENT)
	net.inject(HOST, "mpfix1|annex_vassal|vassal=" .. CLIENT)
	net.deliver()
	eq(annex_log(hm), {})
	eq(annex_log(cm_), {})
end)

test("ANNEX-7: with the path off (a machine without TWASE), the button sends nothing and changes nothing", function()
	local net, hm, henv, _, cm_ = session({ client = { no_twase = true } })
	ok(not henv.MP_Send_Available(), "path on")
	click(hm, henv, "mk_fact_croatia")
	eq(#net.queue, 0)
	eq(annex_log(hm), {})
end)

test("ANNEX-7: with the path on, no annexation dilemma is offered at the turn start; with it off, it is", function()
	local _, hm = session()
	turn_start(hm, HOST)
	eq(annex_log(hm), {})
	local _, hm2 = session({ client = { no_twase = true } })
	turn_start(hm2, HOST)
	eq(annex_log(hm2), { { "trigger_dilemma", HOST, "mpfix_annex_croatia" } })
end)

test("ANNEX-7: the tooltip is SP's when the path is on (a human vassal keeps the MP text), the MP one when off", function()
	local _, hm, henv, hui = session()
	henv.DIPLOMACY_SELECTED_FACTION = "mk_fact_croatia"
	hm.fire("ComponentMouseOn", { string = "button_annex_vassal", component = "c" })
	ok(hui.tooltip:find("^annex_vassal_tooltip_pt1mk_fact_croatiaannex_vassal_tooltip_pt2"), "SP tooltip: " .. tostring(hui.tooltip))
	henv.FACTIONS_TO_FACTIONS_VASSALIZED[HOST] = { CLIENT }
	henv.DIPLOMACY_SELECTED_FACTION = CLIENT
	hm.fire("ComponentMouseOn", { string = "button_annex_vassal", component = "c" })
	ok(hui.tooltip:find("cannot be annexed"), "human vassal tooltip: " .. tostring(hui.tooltip))
	local _, hm2, henv2, hui2 = session({ client = { no_twase = true } })
	henv2.DIPLOMACY_SELECTED_FACTION = "mk_fact_croatia"
	hm2.fire("ComponentMouseOn", { string = "button_annex_vassal", component = "c" })
	ok(hui2.tooltip:find("asked at the start of your turn"), "path-off tooltip: " .. tostring(hui2.tooltip))
end)

test("ANNEX-7: the client's own click acts too, at its turn, on every machine", function()
	local net, hm, henv, _, cm_, cenv = session({ turn = CLIENT })
	click(cm_, cenv, "mk_fact_serbia")
	net.deliver()
	eq_log(annex_log(cm_), {
		{ "apply_effect_bundle", "mk_bundle_annex_vassal_regions_1", CLIENT },
		{ "show_message_event", CLIENT, "message_event_text_text_mpfix_annexation_begun_title" },
	})
	eq_log(annex_log(hm), annex_log(cm_))
end)

test("ANNEX-7: a vassal that is dead or not in the world is dropped the same way on every machine", function()
	local net, hm, henv, _, cm_, cenv = session()
	for _, env in ipairs({ henv, cenv }) do env.FactionIsAlive = function() return false end end
	net.inject(HOST, "mpfix1|annex_vassal|vassal=mk_fact_croatia")
	net.deliver()
	eq(annex_log(hm), {})
	eq(annex_log(cm_), {})
end)

test("ANNEX-7: a dilemma offered before the path came on, answered after a click start, does nothing more", function()
	local net, hm, henv, _, cm_, cenv = session()
	for _, env in ipairs({ henv, cenv }) do
		table.insert(env.MP_CHOICE_PENDING, { faction = HOST, dilemma = "mpfix_annex_croatia", turn = 1, data = { vassal = "mk_fact_croatia" } })
	end
	click(hm, henv, "mk_fact_croatia")
	net.deliver()
	for _, m in ipairs({ hm, cm_ }) do
		local f = m.cm:model():world():faction_by_key(HOST)
		m.fire("DilemmaChoiceMadeEvent", { faction = function() return f end, dilemma = function() return "mpfix_annex_croatia" end, choice = function() return 0 end })
	end
	eq_log(annex_log(hm), {
		{ "apply_effect_bundle", "mk_bundle_annex_vassal_regions_2", HOST },
		{ "show_message_event", HOST, "message_event_text_text_mpfix_annexation_begun_title" },
	})
	eq_log(annex_log(cm_), annex_log(hm))
end)

test("ANNEX-8: the begun message names the vassal, as the abort message does, and a click while the 20-turn delay still runs shows none", function()
	local net, hm, henv, _, cm_, cenv = session()
	click(hm, henv, "mk_fact_croatia")
	net.deliver()
	local begun
	for _, e in ipairs(hm.log) do if e[1] == "show_message_event" then begun = e end end
	eq({ begun[2], begun[3], begun[4], begun[5] }, { HOST, "message_event_text_text_mpfix_annexation_begun_title",
		"factions_screen_name_mk_fact_croatia", "message_event_text_text_mpfix_annexation_begun_secondary" })

	local net2, hm2, henv2, _, cm2, cenv2 = session()
	for _, env in ipairs({ henv2, cenv2 }) do env.FACTIONS_VASSALIZED_DELAYS.mk_fact_croatia = 3 end
	click(hm2, henv2, "mk_fact_croatia")
	net2.deliver()
	eq(annex_log(hm2), {})
	eq(annex_log(cm2), {})
end)

test("ANNEX-7: the button is redrawn on the clicking machine once the message has run, never on the others", function()
	local net, hm, henv, _, cm_ = session()
	local function redraws(m)
		local n = 0
		for _, e in ipairs(m.log) do if e[1] == "add_time_trigger" and e[2] == "annex_diplo_hud_check" then n = n + 1 end end
		return n
	end
	click(hm, henv, "mk_fact_croatia")
	eq(redraws(hm), 0)
	net.deliver()
	eq({ redraws(hm), redraws(cm_) }, { 1, 0 })
end)

test("ANNEX-7: with the path on, neither machine offers a dilemma at the turn start", function()
	local _, hm, _, _, cm_ = session()
	turn_start(hm, HOST)
	turn_start(cm_, HOST)
	eq(annex_log(hm), {})
	eq(annex_log(cm_), {})
end)

test("ANNEX-7 SP: unchanged, the button starts the annexation for the local faction and sends nothing", function()
	local net = Net.new()
	local m, env = machine(net, HOST, { sp = true })
	env.Add_MP_Send_Listeners()
	click(m, env, "mk_fact_croatia")
	eq(#net.queue, 0)
	eq_log(annex_log(m), { { "apply_effect_bundle", "mk_bundle_annex_vassal_regions_2", HOST } })
end)
