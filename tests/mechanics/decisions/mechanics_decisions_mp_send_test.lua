-- DEC-UI-5, DEC-UI-6 (TWASE_PLAN phase 6): with TWASE on every machine, a decision's Accept in the MP panel acts at
-- once through MP_Send (on every machine, through the decision's own synced handler), and the decision is no longer
-- offered as a turn-start dilemma. Without the path the panel stays view only and the dilemmas stay.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")
local Net = require("lib/twase_net")

local HOST, CLIENT = "mk_fact_hungary", "mk_fact_france"
local FACTIONS = { { name = HOST, human = true }, { name = CLIENT, human = true }, { name = "mk_fact_ai" } }
local SCRIPTS = { "common/mk1212_common.lua", "common/mk1212_mp_choice.lua", "common/mk1212_mp_send.lua",
	"mechanics/decisions/mechanics_decisions.lua" }
local DECISION, DILEMMA = "form_kingdom_test", "mpfix_form_kingdom_test"

local function machine(net, local_faction, opts)
	opts = opts or {}
	local m = Mock.new({ multiplayer = opts.sp ~= true, local_faction = local_faction, factions = FACTIONS })
	local env = Scenario.load(m, SCRIPTS)
	env.script_error = function(msg) table.insert(m.log, { "script_error", msg }) end
	local ui = { tooltip = nil, states = {} }
	env.highlight_component = function() end
	env.UI_LOCALISATION = setmetatable({}, { __index = function(_, k) return k end })
	env.Get_DFN_Localisation = function(f) return f end
	local component
	component = setmetatable({}, { __index = function(_, method)
		return function(_, value)
			if method == "SetTooltipText" then ui.tooltip = value end
			if method == "SetState" then table.insert(ui.states, value) end
			if method == "Position" or method == "Bounds" then return 0, 0 end
			return component
		end
	end })
	env.UIComponent = function() return component end
	m.cm.ui_root = function() return component end
	if not opts.no_twase then net.attach(m, env, local_faction) end
	-- A decision like the 10 MP ones: its dilemma's handler applies choice 0 after re-checking (here: logs it).
	env.Register_Decision(DECISION, function() return "" end, {}, nil, function(f) table.insert(m.log, { "sp_callback", f }) end)
	env.MP_Choice_Register(DILEMMA, function(faction_name, choice, data)
		table.insert(m.log, { "handled", faction_name, choice })
	end, true)
	env.Add_MP_Choice_Listeners()
	env.Add_Decisions_Listeners()
	return m, env, ui
end

-- Host and client loaded, the handshake run, the host holding the decision enabled, at the host's turn.
local function session(opts)
	opts = opts or {}
	local net = Net.new()
	local hm, henv, hui = machine(net, HOST, opts.host)
	local cm_, cenv, cui = machine(net, CLIENT, opts.client)
	for _, env in ipairs({ henv, cenv }) do
		env.Add_MP_Send_Listeners()
		env.Add_Decision(DECISION, HOST, opts.enabled ~= false, false)
		env.FACTION_TURN = opts.turn or HOST
	end
	net.deliver()
	return net, hm, henv, hui, cm_, cenv, cui
end

local function click(m, name)
	m.fire("ComponentLClickUp", { string = name, component = "c" })
end

local function accept(m)
	click(m, "button_decisions")
	click(m, DECISION .. "_Decision_Button")
end

local function hover(m, env)
	env.DECISION_PANEL_OPEN = true
	m.fire("ComponentMouseOn", { string = DECISION .. "_Decision_Button", component = "c" })
end

local function not_ui(log)
	local out = {}
	for _, e in ipairs(log) do
		if e[1] ~= "io.open" then table.insert(out, e) end
	end
	return out
end

test("DEC-UI-5: with the path on, Accept runs the decision's handler with choice 0 on every machine, at once", function()
	local net, hm, henv, hui, cm_ = session()
	ok(henv.MP_Send_Available(), "path off")
	accept(hm)
	eq(#net.queue, 1)
	net.deliver()
	eq_log(not_ui(hm.log), { { "handled", HOST, 0 } })
	eq_log(not_ui(cm_.log), not_ui(hm.log))
	eq(hui.states[#hui.states], "inactive") -- the clicked button, as in SP
end)

test("DEC-UI-5: a machine that only watches (the other player's panel, hovering, its own clicks elsewhere) changes nothing", function()
	local net, hm, henv, hui, cm_, cenv = session()
	click(cm_, "button_decisions")
	hover(cm_, cenv)
	click(cm_, "root")
	net.deliver()
	eq(not_ui(hm.log), {})
	eq(not_ui(cm_.log), {})
end)

test("DEC-UI-5: with the path off (a machine without TWASE), Accept sends nothing and runs nothing", function()
	local net, hm, henv, hui, cm_ = session({ client = { no_twase = true } })
	ok(not henv.MP_Send_Available(), "path on")
	accept(hm)
	eq(#net.queue, 0)
	net.deliver()
	eq(not_ui(hm.log), {})
	eq(not_ui(cm_.log), {})
end)

test("DEC-UI-5: an Accept that isn't valid in the model is dropped the same way on every machine", function()
	local cases = {
		{ "not enabled", function(env) env.Disable_Decision(DECISION, HOST) end },
		{ "not the sender's turn", function(env) env.FACTION_TURN = CLIENT end },
		{ "not the sender's decision", function(env) env.Remove_Decision(DECISION, HOST); env.Add_Decision(DECISION, CLIENT, true, false) end },
	}
	for _, case in ipairs(cases) do
		local net, hm, henv, _, cm_, cenv = session()
		-- the click was made on a UI a moment out of date: the model changed before the message ran
		net.inject(HOST, "mpfix1|accept_decision|decision=" .. DECISION)
		case[2](henv)
		case[2](cenv)
		net.deliver()
		eq(not_ui(hm.log), {}, case[1])
		eq(not_ui(cm_.log), {}, case[1])
	end
end)

test("DEC-UI-5: an automatic decision is never sent, and a message for one is dropped", function()
	local net, hm, henv, _, cm_, cenv = session()
	for _, env in ipairs({ henv, cenv }) do
		env.Register_Decision("found_a_kingdom", function() return "" end, {}, nil, function() end)
		env.Add_Decision("found_a_kingdom", HOST, true, false)
	end
	click(hm, "button_decisions")
	click(hm, "found_a_kingdom_Decision_Button")
	eq(#net.queue, 0)
	net.inject(HOST, "mpfix1|accept_decision|decision=found_a_kingdom")
	net.deliver()
	eq(not_ui(hm.log), {})
	eq(not_ui(cm_.log), {})
end)

test("DEC-UI-5: a decision without its synced handler is reported and does nothing", function()
	local net, hm, henv, _, cm_, cenv = session()
	for _, env in ipairs({ henv, cenv }) do
		env.Register_Decision("form_kingdom_unhandled", function() return "" end, {}, nil, function() end)
		env.Add_Decision("form_kingdom_unhandled", HOST, true, false)
	end
	net.inject(HOST, "mpfix1|accept_decision|decision=form_kingdom_unhandled")
	net.deliver()
	eq(#hm.log, 1)
	eq(hm.log[1][1], "script_error")
	eq_log(hm.log, cm_.log)
end)

test("DEC-UI-5: a snoozed or 'never' dilemma doesn't stop an explicit Accept", function()
	local net, hm, henv, _, cm_, cenv = session()
	for _, env in ipairs({ henv, cenv }) do
		table.insert(env.MP_CHOICE_SNOOZED, { faction = HOST, dilemma = DILEMMA, turn = env.MP_CHOICE_NEVER })
	end
	accept(hm)
	net.deliver()
	eq_log(not_ui(hm.log), { { "handled", HOST, 0 } })
	eq_log(not_ui(cm_.log), not_ui(hm.log))
end)

test("DEC-UI-5: the accept tooltip offers to enact the decision when the path is on, and says 'asked at turn start' when off", function()
	local _, hm, henv, hui = session()
	hover(hm, henv)
	eq(hui.tooltip, "decision_enact_decision")
	local _, hm2, henv2, hui2 = session({ client = { no_twase = true } })
	hover(hm2, henv2)
	eq(hui2.tooltip, "You will be asked at the start of your turn.")
end)

test("DEC-UI-5 SP: unchanged, Accept runs 1212's callback for the local faction and sends nothing", function()
	local net = Net.new()
	local m, env = machine(net, HOST, { sp = true })
	env.Add_MP_Send_Listeners()
	env.Add_Decision(DECISION, HOST, true, false)
	accept(m)
	eq(#net.queue, 0)
	eq(not_ui(m.log), { { "sp_callback", HOST } })
end)

test("DEC-UI-6: with the path on, a decision isn't offered as a turn-start dilemma; with it off, it is", function()
	local _, hm, henv = session()
	ok(not henv.Decision_MP_Offer(HOST, DILEMMA, {}), "offered with the path on")
	eq(not_ui(hm.log), {})
	local _, hm2, henv2 = session({ client = { no_twase = true } })
	ok(henv2.Decision_MP_Offer(HOST, DILEMMA, {}), "not offered with the path off")
	eq(not_ui(hm2.log), { { "trigger_dilemma", HOST, DILEMMA } })
end)

test("DEC-UI-5/6 with Poland's real decision: no pop-up at turn start, and Accept forms the kingdom on both machines", function()
	local POLISH_REGIONS = { "att_reg_gothiscandza_ascaucalis", "att_reg_gothiscandza_gothiscandza", "att_reg_hercynia_budorgis", "att_reg_transcarpathia_belz" }
	local POLAND = "mk_fact_lesserpoland"
	local net = Net.new()
	local function poland_machine(local_faction)
		local m = Mock.new({ multiplayer = true, local_faction = local_faction,
			factions = { { name = POLAND, human = true, regions = POLISH_REGIONS }, { name = CLIENT, human = true }, { name = "mk_fact_ai" } } })
		local env = Scenario.load(m, { "common/mk1212_common.lua", "common/mk1212_mp_choice.lua", "common/mk1212_mp_send.lua",
			"mechanics/decisions/mechanics_decisions.lua", "kingdoms/list_regions.lua", "kingdoms/kingdom_poland.lua" })
		env.FACTIONS_DFN_LEVEL = {}
		env.highlight_component = function() end
		env.UI_LOCALISATION = setmetatable({}, { __index = function(_, k) return k end })
		env.Get_DFN_Localisation = function(f) return f end
		local component
		component = setmetatable({}, { __index = function(_, method)
			return function()
				if method == "Position" or method == "Bounds" then return 0, 0 end
				return component
			end
		end })
		env.UIComponent = function() return component end
		m.cm.ui_root = function() return component end
		net.attach(m, env, local_faction)
		env.Add_MK1212_Common_Listeners()
		env.Add_MP_Choice_Listeners()
		env.Add_Decisions_Listeners()
		env.Add_Kingdom_Poland_Listeners()
		env.Add_MP_Send_Listeners()
		return m, env
	end
	local pm, penv = poland_machine(POLAND)
	local om, oenv = poland_machine(CLIENT)
	net.deliver()
	ok(penv.MP_Send_Available() and oenv.MP_Send_Available(), "path off")
	for _, m in ipairs({ pm, om }) do
		local f = m.cm:model():world():faction_by_key(POLAND)
		m.fire("FactionTurnStart", { faction = function() return f end })
	end
	local function relevant(m)
		local out = {}
		for _, e in ipairs(m.log) do
			if e[1] == "trigger_dilemma" or e[1] == "set_faction_name_override" or e[1] == "show_message_event" then
				table.insert(out, { e[1], e[2], e[3] })
			end
		end
		return out
	end
	eq(relevant(pm), {}) -- enabled in the panel, no dilemma
	eq(penv.AVAILABLE_DECISIONS[1][3], true)
	pm.fire("ComponentLClickUp", { string = "button_decisions", component = "c" })
	pm.fire("ComponentLClickUp", { string = "form_kingdom_poland_Decision_Button", component = "c" })
	net.deliver()
	local formed = {
		{ "set_faction_name_override", POLAND, "campaign_localised_strings_string_mk_fact_lesserpoland_lvl2" },
		{ "show_message_event", POLAND, "message_event_text_text_mk_event_polish_kingdom_formed_title" },
	}
	eq(relevant(pm), formed)
	eq(relevant(om), formed)
	eq(penv.POLISH_KINGDOM_FACTION, POLAND)
	eq(oenv.POLISH_KINGDOM_FACTION, POLAND)
	pm.save()
	om.save()
	eq(pm.saved, om.saved)
end)

test("DEC-UI-5/6 with the real Pope money decision: no pop-up, Accept pays on both machines once, the entry turns off", function()
	local CATHOLIC = "att_rel_chr_catholic"
	local net = Net.new()
	local function pope_machine(local_faction)
		local m = Mock.new({ multiplayer = true, local_faction = local_faction, turn = 2, factions = {
			{ name = HOST, human = true, religion = CATHOLIC }, { name = CLIENT, human = true, religion = CATHOLIC },
			{ name = "mk_fact_papacy", religion = CATHOLIC, regions = { "r_rome" } } } })
		local env = Scenario.load(m, { "common/mk1212_common.lua", "common/mk1212_mp_choice.lua", "common/mk1212_mp_send.lua",
			"mechanics/decisions/mechanics_decisions.lua", "mechanics/pope/mechanics_pope_college.lua", "mechanics/pope/mechanics_pope_favour.lua" })
		env.highlight_component = function() end
		env.UI_LOCALISATION = setmetatable({}, { __index = function(_, k) return k end })
		env.Get_DFN_Localisation = function(f) return f end
		local component
		component = setmetatable({}, { __index = function(_, method)
			return function()
				if method == "Position" or method == "Bounds" then return 0, 0 end
				return component
			end
		end })
		env.UIComponent = function() return component end
		m.cm.ui_root = function() return component end
		-- 1212's per-turn favour drift is not under test (as in pope_money_mp_test.lua)
		env.FactionTurnStart_Check_Catholic_Nations = function() end
		env.Activate_Papal_Favour_System = function() end
		env.PAPAL_FAVOUR_SYSTEM_ACTIVE = true
		env.FACTION_POPE_FAVOUR = { [HOST] = 8, [CLIENT] = 5 }
		env.FACTION_EXCOMMUNICATED = {}
		net.attach(m, env, local_faction)
		env.Add_MK1212_Common_Listeners()
		env.Add_MP_Choice_Listeners()
		env.Add_Decisions_Listeners()
		env.Add_Pope_Favour_Listeners()
		env.Add_MP_Send_Listeners()
		return m, env
	end
	local hm, henv = pope_machine(HOST)
	local cm_, cenv = pope_machine(CLIENT)
	net.deliver()
	for _, m in ipairs({ hm, cm_ }) do
		local f = m.cm:model():world():faction_by_key(HOST)
		m.fire("FactionTurnStart", { faction = function() return f end })
	end
	local function money(m)
		local out = {}
		for _, e in ipairs(m.log) do
			if e[1] == "trigger_dilemma" or e[1] == "treasury_mod" then table.insert(out, { e[1], e[2], e[3] }) end
		end
		return out
	end
	eq(money(hm), {}) -- enabled in the panel, no dilemma
	eq(henv.AVAILABLE_DECISIONS[1], { "ask_pope_for_money", HOST, true })
	for _ = 1, 2 do -- a double click
		hm.fire("ComponentLClickUp", { string = "button_decisions", component = "c" })
		hm.fire("ComponentLClickUp", { string = "ask_pope_for_money_Decision_Button", component = "c" })
		hm.fire("ComponentLClickUp", { string = "root", component = "c" })
	end
	net.deliver()
	eq(money(hm), { { "treasury_mod", HOST, 5000 } })
	eq(money(cm_), money(hm))
	eq({ henv.FACTION_POPE_FAVOUR[HOST], cenv.FACTION_POPE_FAVOUR[HOST] }, { 5, 5 })
	eq({ henv.AVAILABLE_DECISIONS[1][3], cenv.AVAILABLE_DECISIONS[1][3] }, { false, false })
	hm.save()
	cm_.save()
	eq(hm.saved, cm_.saved)
end)

test("DEC-UI-6: every MP decision offers through Decision_MP_Offer, and the other dilemmas keep MP_Choice_Offer", function()
	local function count(path, pattern)
		local f = assert(io.open(path, "r"))
		local text = f:read("*a")
		f:close()
		local n = 0
		for _ in text:gmatch(pattern) do n = n + 1 end
		return n
	end
	local root = "src/campaigns/main_attila/"
	for _, path in ipairs({ "kingdoms/kingdom_poland.lua", "kingdoms/kingdom_armenia.lua", "kingdoms/kingdom_spain.lua",
		"kingdoms/kingdom_italy.lua", "kingdoms/kingdom_golden_horde.lua", "kingdoms/kingdom_ilkhanate.lua",
		"kingdoms/kingdom_persia.lua", "kingdoms/kingdom_byzantium.lua", "byzantium/byzantium_reconquest.lua",
		"mechanics/pope/mechanics_pope_favour.lua" }) do
		eq({ path, count(root .. path, "Decision_MP_Offer%("), count(root .. path, "MP_Choice_Offer%(") }, { path, 1, 0 })
		-- the Accept finds its handler as mpfix_<decision key>: each file registers both under matching names
		local f = assert(io.open(root .. path, "r"))
		local text = f:read("*a")
		f:close()
		local key = text:match('Register_Decision%(%s*"([%w_]+)"')
		ok(key and text:find('MP_Choice_Register%("mpfix_' .. key .. '"'), path .. ": no MP_Choice handler for mpfix_" .. tostring(key))
	end
	eq(count(root .. "mechanics/mechanics_annex_vassals.lua", "MP_Choice_Offer%("), 1)
	eq(count(root .. "mechanics/pope/mechanics_pope_crusades.lua", "MP_Choice_Offer%("), 1)
end)
