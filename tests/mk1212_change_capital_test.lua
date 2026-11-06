-- CAP-3 (user, 2026-11-06): Change Capital in MP. With TWASE on every machine (and twase.set_faction_capital) the
-- prompt's OK sends the region through MP_Send ("change_capital"), and every machine re-checks it from the model and
-- sets the capital through TWASE. No autosave, exe or reload in MP. Without the path the button never shows in MP.
-- SP unchanged: 1212's exe and reload.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")
local Net = require("lib/twase_net")

local HOST, CLIENT = "mk_fact_england", "mk_fact_france"
local SCRIPTS = { "common/mk1212_common.lua", "common/mk1212_mp_choice.lua", "common/mk1212_mp_send.lua", "mk1212_change_capital.lua" }

local function world_opts(multiplayer, local_faction)
	return { multiplayer = multiplayer, local_faction = local_faction, new_game = false, missing_regions = { "att_reg_nowhere" },
		factions = {
			{ name = HOST, human = true, regions = { "att_reg_london", "att_reg_york" } },
			{ name = CLIENT, human = multiplayer, regions = { "att_reg_paris", "att_reg_rouen" } },
			{ name = "mk_fact_scotland", regions = { "att_reg_eildon" } },
		} }
end

local function setup(m, env, ui)
	env.script_error = function(msg) table.insert(m.log, { "script_error", msg }) end
	local component
	component = setmetatable({}, { __index = function(_, method)
		return function(_, value)
			if method == "SetVisible" then table.insert(ui.visible, value) end
			if method == "SetStateText" or method == "SetTooltipText" then table.insert(ui.texts, value) end
			if method == "Visible" then return ui.prompt_visible end
			if method == "Find" or method == "CreateComponent" then return component end
			return component
		end
	end })
	env.UIComponent = function() return component end
	env.find_uicomponent_by_table = function() return component end
	m.cm.ui_root = function() return component end
	env.UI_LOCALISATION = setmetatable({}, { __index = function(_, k) return k end })
	env.REGIONS_NAMES_LOCALISATION = {}
	env.util = { fileExists = function() return true end }
	env.SETTLEMENT_PANEL_OPEN = true
end

local function machine(net, local_faction, opts)
	opts = opts or {}
	local m = Mock.new(world_opts(opts.multiplayer ~= false, local_faction))
	local scripts = opts.original and { "common/mk1212_common.lua", "mk1212_change_capital.lua" } or SCRIPTS
	local env = Scenario.load(m, scripts, { original = opts.original })
	local ui = { visible = {}, texts = {}, prompt_visible = false }
	setup(m, env, ui)
	if net and not opts.no_twase then net.attach(m, env, local_faction, { capital = opts.capital ~= false }) end
	env.Add_MK1212_Common_Listeners()
	if env.Add_MP_Choice_Listeners then env.Add_MP_Choice_Listeners() end
	if env.Add_MP_Send_Listeners then env.Add_MP_Send_Listeners() end
	env.Add_MK1212_Change_Capital_Listeners()
	return m, env, ui
end

local function session(opts)
	opts = opts or {}
	local net = Net.new()
	local hm, henv, hui = machine(net, HOST, opts.host)
	local cm_, cenv, cui = machine(net, CLIENT, opts.client)
	for _, env in ipairs({ henv, cenv }) do env.FACTION_TURN = opts.turn or HOST end
	net.deliver()
	for _, m in ipairs({ hm, cm_ }) do m.log = {} m.timers = {} end
	return net, hm, henv, hui, cm_, cenv, cui
end

local function capital_log(m)
	local out = {}
	for _, e in ipairs(m.log) do
		if e[1] == "set_faction_capital" or e[1] == "script_error" or e[1] == "autosave_at_next_opportunity"
			or e[1] == "twase_handler_error" or (e[1] == "add_time_trigger" and e[2] ~= "Show_Change_Capital_Button") then
			table.insert(out, e)
		end
	end
	return out
end

-- The player selects a settlement, opens the prompt and confirms, on their own PC
local function confirm(m, env, ui, region)
	env.REGION_SELECTED = region
	m.fire("ComponentLClickUp", { string = "button_change_capital", component = "c" })
	ui.prompt_visible = true
	m.fire("ComponentLClickUp", { string = "button_change_capital_ok", component = "c" })
end

-- Whether the button was shown (Show_Change_Capital_Button run on this PC)
local function button_shown(m, env, ui, region)
	env.REGION_SELECTED = region
	ui.visible = {}
	m.fire("PanelOpenedCampaign", { string = "settlement_panel" })
	m.run_timers()
	for _, v in ipairs(ui.visible) do
		if v == true then return true end
	end
	return false
end

test("CAP-3: the host moves its capital; every machine sets it, nothing else happens", function()
	local net, hm, henv, hui, cm_ = session()
	confirm(hm, henv, hui, "att_reg_york")
	eq(capital_log(hm), {})
	net.deliver()
	eq_log(capital_log(hm), { { "set_faction_capital", HOST, "att_reg_york" } })
	eq_log(capital_log(cm_), capital_log(hm))
	eq_log(hm.draws, cm_.draws)
	eq(hm.cm:model():world():faction_by_key(HOST):home_region():name(), "att_reg_york")
	eq(cm_.cm:model():world():faction_by_key(HOST):home_region():name(), "att_reg_york")
	hm.save()
	cm_.save()
	eq(hm.saved, cm_.saved)
end)

test("CAP-3: the client moves its capital on its own turn", function()
	local net, hm, _, _, cm_, cenv, cui = session({ turn = CLIENT })
	confirm(cm_, cenv, cui, "att_reg_rouen")
	net.deliver()
	eq_log(capital_log(hm), { { "set_faction_capital", CLIENT, "att_reg_rouen" } })
	eq_log(capital_log(cm_), capital_log(hm))
end)

test("CAP-3: only the confirming PC sends, once; the other PC's selection plays no part", function()
	local net, hm, henv, hui, cm_, cenv = session()
	cenv.REGION_SELECTED = "att_reg_rouen"
	confirm(hm, henv, hui, "att_reg_york")
	eq(#net.queue, 1)
	net.deliver()
	eq(#capital_log(hm), 1)
	eq(#capital_log(cm_), 1)
end)

for _, case in ipairs({
	{ "not the sender's turn", "mpfix1|change_capital|region=att_reg_york", HOST, CLIENT },
	{ "a region the sender does not own", "mpfix1|change_capital|region=att_reg_paris", HOST },
	{ "the current capital", "mpfix1|change_capital|region=att_reg_london", HOST },
	{ "a region that does not exist", "mpfix1|change_capital|region=att_reg_nowhere", HOST },
	{ "missing data", "mpfix1|change_capital|", HOST },
}) do
	test("CAP-3: a change is dropped on every machine for " .. case[1], function()
		local net, hm, henv, _, cm_, cenv = session()
		if case[4] then henv.FACTION_TURN = case[4] cenv.FACTION_TURN = case[4] end
		net.inject(case[3], case[2])
		net.deliver()
		eq(capital_log(hm), {})
		eq(capital_log(cm_), {})
	end)
end

test("CAP-3: MP shows the button for an own non-capital region on the player's turn, and never without the path", function()
	local _, hm, henv, hui = session()
	ok(button_shown(hm, henv, hui, "att_reg_york"), "own region, own turn")
	ok(not button_shown(hm, henv, hui, "att_reg_london"), "the capital")
	henv.FACTION_TURN = CLIENT
	ok(not button_shown(hm, henv, hui, "att_reg_york"), "another player's turn")
	eq(hui.visible, { false })
	local _, hm2, henv2, hui2 = session({ host = { capital = false }, client = { capital = false } })
	ok(not button_shown(hm2, henv2, hui2, "att_reg_york"), "TWASE without set_faction_capital")
	local _, hm3, henv3, hui3 = session({ host = { no_twase = true }, client = { no_twase = true } })
	ok(not button_shown(hm3, henv3, hui3, "att_reg_york"), "no TWASE")
end)

test("CAP-3: one PC with set_faction_capital and one without, same TWASE version: no button and no change anywhere", function()
	local net, hm, henv, hui, cm_ = session({ host = { capital = true }, client = { capital = false } })
	eq(henv.MP_Send_Available(), false)
	ok(not button_shown(hm, henv, hui, "att_reg_york"), "button shown")
	confirm(hm, henv, hui, "att_reg_york")
	eq(#net.queue, 0)
	net.deliver()
	eq(capital_log(hm), {})
	eq(capital_log(cm_), {})
end)

test("CAP-3: without the path an MP confirm changes and sends nothing", function()
	local net, hm, henv, hui, cm_ = session({ host = { no_twase = true }, client = { no_twase = true } })
	confirm(hm, henv, hui, "att_reg_york")
	net.deliver()
	eq(capital_log(hm), {})
	eq(capital_log(cm_), {})
	eq(#net.queue, 0)
end)

test("CAP-3: the MP prompt says the change is at once with no save or reload; SP keeps 1212's prompt text", function()
	local _, hm, henv, hui = session()
	henv.REGION_SELECTED = "att_reg_york"
	hm.fire("ComponentLClickUp", { string = "button_change_capital", component = "c" })
	eq(hui.texts, { "Change Capital to Unknown Region?", henv.MP_CHANGE_CAPITAL_PROMPT_TEXT, henv.MP_CHANGE_CAPITAL_ACCEPT_TOOLTIP })
	ok(type(henv.MP_CHANGE_CAPITAL_PROMPT_TEXT) == "string" and not henv.MP_CHANGE_CAPITAL_PROMPT_TEXT:lower():find("executable", 1, true), "MP text")
	ok(type(henv.MP_CHANGE_CAPITAL_ACCEPT_TOOLTIP) == "string" and not henv.MP_CHANGE_CAPITAL_ACCEPT_TOOLTIP:lower():find("executable", 1, true), "MP tooltip")
	local m, env, ui = machine(nil, HOST, { multiplayer = false })
	env.REGION_SELECTED = "att_reg_york"
	m.fire("ComponentLClickUp", { string = "button_change_capital", component = "c" })
	eq(ui.texts, { "change_capital_prompt_header" })
end)

test("CAP-3 SP: the confirm autosaves and runs the exe and reload as in 1212", function()
	local function run(original)
		local m, env, ui = machine(nil, HOST, { multiplayer = false, original = original })
		m.log = {}
		confirm(m, env, ui, "att_reg_york")
		return capital_log(m), button_shown(m, env, ui, "att_reg_york")
	end
	local log, shown = run(false)
	local base_log, base_shown = run(true)
	eq_log(log, base_log)
	eq(shown, base_shown)
	eq(log, { { "autosave_at_next_opportunity" }, { "add_time_trigger", "Run_Change_Capital_Executable", 0.5 },
		{ "add_time_trigger", "Reload_Game", 3 } })
end)
