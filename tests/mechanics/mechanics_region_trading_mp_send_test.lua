-- RT-3 (user, 2026-11-04): Region Trading on in MP with AI factions. With TWASE on every machine the trade panel works as
-- in SP; Send sends "region_trade" (MP_Send) with the target and the ticked regions, and every machine re-checks the
-- trade from the model (the regions, the target, 1212's value rule) and moves the regions, or tells the sender it was
-- refused. Without the path the trade button never activates in MP. SP unchanged.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")
local Net = require("lib/twase_net")

local HOST, CLIENT, VENICE, GENOA = "mk_fact_hungary", "mk_fact_france", "mk_fact_venice", "mk_fact_genoa"
local HOST_REGIONS = { "att_reg_h_cap" }
for i = 1, 20 do table.insert(HOST_REGIONS, "att_reg_h" .. i) end
local SCRIPTS = { "common/mk1212_common.lua", "common/mk1212_mp_choice.lua", "common/mk1212_mp_send.lua",
	"mechanics/mechanics_region_trading.lua" }

local function world_opts(multiplayer, local_faction)
	return { multiplayer = multiplayer, local_faction = local_faction, new_game = false,
		missing_regions = { "att_reg_nowhere" },
		factions = {
			{ name = HOST, human = true, regions = HOST_REGIONS,
				buildings = { att_reg_h1 = { { name = "rich" } }, att_reg_h5 = { { name = "b1500" } }, att_reg_h6 = { { name = "b1499" } },
					att_reg_h7 = { { name = "rich" } } },
				sieges = { att_reg_h3 = true }, positions = { att_reg_h7 = { 300, 300 } } },
			{ name = CLIENT, human = true, regions = { "att_reg_c_cap", "att_reg_c1" } },
			{ name = VENICE, regions = { "att_reg_v_cap", "att_reg_v1", "att_reg_v2", "att_reg_v3" },
				buildings = { att_reg_v1 = { { name = "poor" } }, att_reg_v2 = { { name = "rich" } }, att_reg_v3 = { { name = "b1500" } } } },
			{ name = GENOA, regions = { "att_reg_g_cap", "att_reg_g1" }, buildings = { att_reg_g1 = { { name = "poor" } } } },
			{ name = "mk_fact_cumans", horde = true, regions = { "att_reg_k_cap", "att_reg_k1" } },
			{ name = "mk_fact_serbia", regions = { "att_reg_s_cap", "att_reg_s1" } },
		},
		stances = { [HOST .. "|" .. GENOA] = 3 } }
end

-- The diplomacy trade panel, as far as region trading reads it: two list boxes of region rows with checkboxes.
local function fake_ui(m, ui)
	local nodes = {}
	local function node(name, parent)
		local n = { name = name, parent = parent, children = {} }
		setmetatable(n, { __index = function(_, method)
			return function(self, arg)
				if method == "Find" then
					if type(arg) == "number" then return rawget(self, "rows") and self.rows[arg + 1] end
					self.children[arg] = self.children[arg] or node(arg, self)
					return self.children[arg]
				elseif method == "CreateComponent" then
					self.rows = rawget(self, "rows") or {}
					local row = node(arg, self)
					table.insert(self.rows, row)
					return row
				elseif method == "DestroyChildren" then self.rows = {}
				elseif method == "ChildCount" then return rawget(self, "rows") and #self.rows or 0
				elseif method == "Id" then return self.name
				elseif method == "Parent" then return self.parent
				elseif method == "CurrentState" then return rawget(self, "state") or "active"
				elseif method == "SetState" then
					self.state = arg
					if self.name == "button_send" then table.insert(ui.send_states, arg) end
				elseif method == "Position" then return 0, 0
				elseif method == "Visible" then return rawget(self, "visible") ~= false
				elseif method == "SetVisible" then self.visible = arg
				end
				return nil
			end
		end })
		return n
	end
	local root = node("root")
	local panel = root:Find("diplomacy_dropdown"):Find("offers_panel"):Find("offers_list_panel")
	ui.offers = panel:Find("list_offers"):Find("list_box")
	ui.demands = panel:Find("list_demands"):Find("list_box")
	ui.trade_button = root:Find("diplomacy_dropdown"):Find("button_trade_regions")
	ui.root = root
	return root
end

local function setup(m, env, ui)
	m.set_war(HOST, "mk_fact_serbia", true)
	m.set_war("mk_fact_serbia", HOST, true)
	env.script_error = function(msg) table.insert(m.log, { "script_error", msg }) end
	local root = fake_ui(m, ui)
	env.UIComponent = function(c) return c end
	m.cm.ui_root = function() return root end
	env.REGIONS_NAMES_LOCALISATION = setmetatable({}, { __index = function(_, k) return k end })
	env.REGION_TRADING_BUILDING_VALUES = { rich = 3000, poor = 500, b1500 = 1500, b1499 = 1499 }
	env.REGION_TRADING_STANCE_MODIFIERS = { ["3"] = -2600 }
	env.FACTIONS_VASSALIZED_ANNEXING = {}
	env.Get_DFN_Localisation = function(f) return f end -- mechanics_dynamic_faction_names.lua, loaded in game
	env.DIPLOMACY_PANEL_OPEN = true
end

local function machine(net, local_faction, opts)
	opts = opts or {}
	local m = Mock.new(world_opts(true, local_faction))
	local env = Scenario.load(m, SCRIPTS)
	local ui = { send_states = {} }
	setup(m, env, ui)
	if not opts.no_twase then net.attach(m, env, local_faction) end
	env.Add_MK1212_Common_Listeners()
	env.Add_MP_Choice_Listeners()
	env.Add_Region_Trading_Listeners()
	return m, env, ui
end

local function session(opts)
	opts = opts or {}
	local net = Net.new()
	local hm, henv, hui = machine(net, HOST, opts.host)
	local cm_, cenv, cui = machine(net, CLIENT, opts.client)
	for _, env in ipairs({ henv, cenv }) do
		env.Add_MP_Send_Listeners()
		env.FACTION_TURN = opts.turn or HOST
	end
	net.deliver()
	for _, m in ipairs({ hm, cm_ }) do m.log = {} end
	return net, hm, henv, hui, cm_, cenv, cui
end

local CALLS = { transfer_region_to_faction = true, show_message_event = true, script_error = true }

local function trade_log(m)
	local out = {}
	for _, e in ipairs(m.log) do
		if CALLS[e[1]] then table.insert(out, { e[1], e[2], e[3] }) end
	end
	return out
end

local function timer_errors(m)
	local out = {}
	for _, e in ipairs(m.log) do if e[1] == "timer_error" then table.insert(out, e) end end
	return out
end

-- Opens the trade panel with target (1212's own code lists the rows), ticks the given regions among the listed rows,
-- and clicks Send, on machine m. Returns the regions the panel did not list.
local function trade(m, env, ui, target, giving, demanding)
	env.DIPLOMACY_SELECTED_FACTION = target
	m.fire("ComponentLClickUp", { string = "button_trade_regions", component = ui.trade_button })
	m.run_timers()
	eq(timer_errors(m), {})
	local unlisted = {}
	local function tick(box, keys)
		for _, k in ipairs(keys) do
			local found = false
			for _, row in ipairs(rawget(box, "rows") or {}) do
				if row.name == k then row:Find("checkbox"):SetState("selected") found = true end
			end
			if not found then table.insert(unlisted, k) end
		end
	end
	tick(ui.offers, giving)
	tick(ui.demands, demanding)
	m.fire("ComponentLClickUp", { string = "checkbox", component = "c" })
	m.fire("ComponentLClickUp", { string = "button_send", component = "c" })
	return unlisted
end

local GOOD_TRADE = {
	{ "transfer_region_to_faction", "att_reg_h1", VENICE },
	{ "transfer_region_to_faction", "att_reg_v1", HOST },
}

test("RT-3 MP: a trade with an AI moves the regions on every machine, as SP's Send", function()
	local net, hm, henv, hui, cm_ = session()
	ok(henv.MP_Send_Available(), "path off")
	eq(trade(hm, henv, hui, VENICE, { "att_reg_h1" }, { "att_reg_v1" }), {})
	eq(hui.send_states[#hui.send_states], "active")
	eq(trade_log(hm), {}) -- the click itself changes nothing
	eq(#net.queue, 1)
	net.deliver()
	eq_log(trade_log(hm), GOOD_TRADE)
	eq_log(trade_log(cm_), GOOD_TRADE)
	eq_log(hm.draws, cm_.draws)
end)

local REFUSED = { { "show_message_event", HOST, "message_event_text_text_mpfix_region_trade_refused_title" } }

local function send_raw(net, sender, text)
	net.inject(sender, "mpfix1|region_trade|" .. text)
	net.deliver()
end

for _, case in ipairs({
	{ "a trade worth less to the AI than it gives", "d1=att_reg_v2,g1=att_reg_h2,t=" .. VENICE },
	{ "a gift below 1212's minimum", "g1=att_reg_h2,t=" .. VENICE },
	{ "a human target", "g1=att_reg_h1,t=" .. CLIENT },
	{ "a horde target", "g1=att_reg_h1,t=mk_fact_cumans" },
	{ "a target at war with the sender", "g1=att_reg_h1,t=mk_fact_serbia" },
	{ "the sender's capital", "g1=att_reg_h_cap,t=" .. VENICE },
	{ "the target's capital", "d1=att_reg_v_cap,g1=att_reg_h1,t=" .. VENICE },
	{ "a besieged region", "g1=att_reg_h3,t=" .. VENICE },
	{ "a region the sender does not own", "g1=att_reg_v2,t=" .. VENICE },
	{ "a region the target does not own", "d1=att_reg_c1,g1=att_reg_h1,t=" .. VENICE },
	{ "a region listed twice", "g1=att_reg_h1,g2=att_reg_h1,t=" .. VENICE },
	{ "a region not in the world", "g1=att_reg_nowhere,t=" .. VENICE },
	{ "no regions", "t=" .. VENICE },
	{ "the sender itself as target", "g1=att_reg_h1,t=" .. HOST },
}) do
	test("RT-3 MP: refused on every machine, nothing moves: " .. case[1], function()
		local net, hm, _, _, cm_ = session()
		send_raw(net, HOST, case[2])
		eq_log(trade_log(hm), REFUSED)
		eq_log(trade_log(cm_), REFUSED)
	end)
end

test("RT-3 MP: refused when it is not the sender's turn, or the target is being annexed", function()
	local net, hm, henv, _, cm_, cenv = session({ turn = CLIENT })
	send_raw(net, HOST, "d1=att_reg_v1,g1=att_reg_h1,t=" .. VENICE)
	eq_log(trade_log(hm), REFUSED)
	eq_log(trade_log(cm_), REFUSED)
	local net2, hm2, henv2, _, cm2, cenv2 = session()
	henv2.FACTIONS_VASSALIZED_ANNEXING[VENICE] = true
	cenv2.FACTIONS_VASSALIZED_ANNEXING[VENICE] = true
	send_raw(net2, HOST, "d1=att_reg_v1,g1=att_reg_h1,t=" .. VENICE)
	eq_log(trade_log(hm2), REFUSED)
	eq_log(trade_log(cm2), REFUSED)
end)

test("RT-3 MP: the panel lists neither capital nor a besieged region", function()
	local _, hm, henv, hui = session()
	eq(trade(hm, henv, hui, VENICE, { "att_reg_h_cap", "att_reg_h3", "att_reg_h1" }, { "att_reg_v_cap", "att_reg_v1" }),
		{ "att_reg_h_cap", "att_reg_h3", "att_reg_v_cap" })
end)

test("RT-3 MP: the handler accepts exactly what the sender's Send button allows", function()
	local expected = {}
	for _, case in ipairs({
		{ { "att_reg_h1" }, { "att_reg_v1" }, VENICE, true },
		{ { "att_reg_h1" }, { "att_reg_v2" }, VENICE, true }, -- equal values: accepted
		{ { "att_reg_h2" }, { "att_reg_v1" }, VENICE, false },
		{ { "att_reg_h1" }, {}, VENICE, true },
		{ { "att_reg_h2" }, {}, VENICE, false },
		{ { "att_reg_h1", "att_reg_h2" }, { "att_reg_v1", "att_reg_v2" }, VENICE, false },
		{ { "att_reg_h5" }, { "att_reg_v3" }, VENICE, true }, -- 1500 for 1500
		{ { "att_reg_h5" }, {}, VENICE, true }, -- a gift of exactly 1500
		{ { "att_reg_h6" }, {}, VENICE, false }, -- a gift of 1499
		{ { "att_reg_h7" }, { "att_reg_v1" }, VENICE, false }, -- far away: the distance penalty
		{ { "att_reg_h1" }, { "att_reg_g1" }, GENOA, false }, -- Genoa's stance towards the host
	}) do
		local net, hm, henv, hui = session()
		eq(trade(hm, henv, hui, case[3], case[1], case[2]), {})
		local active = hui.send_states[#hui.send_states] == "active"
		net.inject(HOST, "mpfix1|region_trade|" .. (function()
			local parts = {}
			for i, k in ipairs(case[2]) do table.insert(parts, "d" .. i .. "=" .. k) end
			for i, k in ipairs(case[1]) do table.insert(parts, "g" .. i .. "=" .. k) end
			table.insert(parts, "t=" .. case[3])
			return table.concat(parts, ",")
		end)())
		net.queue = { net.queue[#net.queue] }
		net.deliver()
		local moved = false
		for _, e in ipairs(trade_log(hm)) do if e[1] == "transfer_region_to_faction" then moved = true end end
		eq({ moved, active }, { case[4], case[4] })
	end
end)

test("RT-3/RT-2 MP: the trade button activates for an AI or a human only with the path on", function()
	local _, hm, henv, hui = session()
	henv.DIPLOMACY_SELECTED_FACTION = VENICE
	hm.fire("TimeTrigger", { string = "region_trading_diplo_hud_check" })
	eq(hui.trade_button.state, "active")
	henv.DIPLOMACY_SELECTED_FACTION = CLIENT
	hm.fire("TimeTrigger", { string = "region_trading_diplo_hud_check" })
	eq(hui.trade_button.state, "active")
	henv.DIPLOMACY_SELECTED_FACTION = VENICE
	local _, hm2, henv2, hui2 = session({ client = { no_twase = true } })
	henv2.DIPLOMACY_SELECTED_FACTION = VENICE
	hm2.fire("TimeTrigger", { string = "region_trading_diplo_hud_check" })
	eq(hui2.trade_button.state, "inactive")
end)

test("RT-3 MP: with the path off, Send sends nothing and nothing moves", function()
	local net, hm, henv, hui, cm_ = session({ client = { no_twase = true } })
	trade(hm, henv, hui, VENICE, { "att_reg_h1" }, { "att_reg_v1" })
	eq(#net.queue, 0)
	net.deliver()
	eq(trade_log(hm), {})
	eq(trade_log(cm_), {})
end)

test("RT-3 MP: a trade too long for one message cannot be sent", function()
	local net, hm, henv, hui = session()
	local many = {}
	for i = 1, 20 do table.insert(many, "att_reg_h" .. i) end
	eq(trade(hm, henv, hui, VENICE, many, {}), { "att_reg_h3" })
	eq(hui.send_states[#hui.send_states], "inactive")
end)

test("RT-3 SP: unchanged against original/ (Send moves the regions on the click)", function()
	local function run(original)
		local m = Mock.new(world_opts(false, HOST))
		local env = Scenario.load(m, { "common/mk1212_common.lua", "mechanics/mechanics_region_trading.lua" }, { original = original })
		local ui = { send_states = {} }
		setup(m, env, ui)
		env.Add_MK1212_Common_Listeners()
		env.Add_Region_Trading_Listeners()
		env.FACTION_TURN = HOST
		m.log = {}
		eq(trade(m, env, ui, VENICE, { "att_reg_h1" }, { "att_reg_v1" }), {})
		return trade_log(m), ui.send_states
	end
	local ours, our_states = run(false)
	local theirs, their_states = run(true)
	eq(ours, theirs)
	eq(our_states, their_states)
	eq_log(ours, GOOD_TRADE)
end)

-- RT-2 (user, 2026-11-04): with a human on the other side, Send makes an offer ("region_offer"), which every machine
-- checks and keeps (saved). The other player sees it in a pop-up (1212's buffer prompt layout, on their machine only)
-- and answers ("region_offer_reply"); on Accept every machine checks it again and moves the regions both ways. One offer
-- per player at a time; an unanswered offer lapses at the proposer's next turn start.

local function offer_panel(ui)
	local panel = ui.root.children.Region_Trade_Offer
	return panel and { visible = rawget(panel, "visible") }
end

local function answer(m, ui, accept)
	local name = accept and "button_buffer_confirm" or "button_buffer_cancel"
	m.fire("ComponentLClickUp", { string = name, component = ui.root:Find("Region_Trade_Offer"):Find(name) })
end

local function titles(m)
	local out = {}
	for _, e in ipairs(m.log) do
		if e[1] == "show_message_event" then
			table.insert(out, { e[2], (e[3]:gsub("message_event_text_text_mpfix_region_trade_", "")) })
		elseif e[1] == "transfer_region_to_faction" then
			table.insert(out, { e[1], e[2], e[3] })
		end
	end
	return out
end

local OFFER_MADE = { { HOST, "offer_sent_title" }, { CLIENT, "offer_title" } }

local function offered(opts)
	local net, hm, henv, hui, cm_, cenv, cui = session(opts)
	eq(trade(hm, henv, hui, CLIENT, { "att_reg_h1" }, { "att_reg_c1" }), {})
	net.deliver()
	return net, hm, henv, hui, cm_, cenv, cui
end

test("RT-2 MP: an offer to a human is kept on every machine and shown to that player only; nothing moves yet", function()
	local net, hm, henv, hui, cm_, cenv, cui = offered()
	eq(hui.send_states[#hui.send_states], "active")
	eq_log(titles(hm), OFFER_MADE)
	eq_log(titles(cm_), OFFER_MADE)
	eq(henv.REGION_TRADE_OFFERS, { [CLIENT] = { id = 1, from = HOST, turn = 1, giving = { "att_reg_h1" }, receiving = { "att_reg_c1" } } })
	eq(cenv.REGION_TRADE_OFFERS, henv.REGION_TRADE_OFFERS)
	eq(offer_panel(cui).visible, true)
	eq(offer_panel(hui), nil)
	for _, m in ipairs({ hm, cm_ }) do
		for _, e in ipairs(m.log) do ok(e[1] ~= "script_error", tostring(e[2])) end
	end
	hm.save()
	cm_.save()
	eq(hm.saved, cm_.saved)
end)

test("RT-2 MP: Accept moves the regions both ways on every machine", function()
	local net, hm, henv, hui, cm_, cenv, cui = offered()
	answer(cm_, cui, true)
	eq(offer_panel(cui).visible, false)
	eq(#net.queue, 1)
	net.deliver()
	local expected = { OFFER_MADE[1], OFFER_MADE[2],
		{ "transfer_region_to_faction", "att_reg_h1", CLIENT },
		{ "transfer_region_to_faction", "att_reg_c1", HOST },
		{ HOST, "accepted_title" }, { CLIENT, "accepted_title" } }
	eq_log(titles(hm), expected)
	eq_log(titles(cm_), expected)
	eq({ henv.REGION_TRADE_OFFERS, cenv.REGION_TRADE_OFFERS }, { {}, {} })
	hm.save()
	cm_.save()
	eq(hm.saved, cm_.saved)
end)

test("RT-2 MP: Decline moves nothing and tells the proposer", function()
	local net, hm, henv, _, cm_, cenv, cui = offered()
	answer(cm_, cui, false)
	net.deliver()
	local expected = { OFFER_MADE[1], OFFER_MADE[2], { HOST, "declined_title" } }
	eq_log(titles(hm), expected)
	eq_log(titles(cm_), expected)
	eq(cenv.REGION_TRADE_OFFERS, {})
end)

test("RT-2 MP: an Accept that no longer holds (now at war) is refused for both, nothing moves", function()
	local net, hm, henv, _, cm_, cenv, cui = offered()
	for _, m in ipairs({ hm, cm_ }) do
		m.set_war(HOST, CLIENT, true)
		m.set_war(CLIENT, HOST, true)
	end
	answer(cm_, cui, true)
	net.deliver()
	local expected = { OFFER_MADE[1], OFFER_MADE[2], { HOST, "refused_title" }, { CLIENT, "refused_title" } }
	eq_log(titles(hm), expected)
	eq_log(titles(cm_), expected)
end)

test("RT-2 MP: an unanswered offer lapses at the proposer's next turn start; a late Accept then does nothing", function()
	local net, hm, henv, _, cm_, cenv, cui = offered()
	for _, m in ipairs({ hm, cm_ }) do
		local f = m.cm:model():world():faction_by_key(HOST)
		m.fire("FactionTurnStart", { faction = function() return f end }) -- same round: kept
	end
	eq(cenv.REGION_TRADE_OFFERS[CLIENT].from, HOST)
	for _, m in ipairs({ hm, cm_ }) do
		m.set_turn(2)
		local f = m.cm:model():world():faction_by_key(HOST)
		m.fire("FactionTurnStart", { faction = function() return f end })
	end
	eq(offer_panel(cui).visible, false)
	net.inject(CLIENT, "mpfix1|region_offer_reply|a=1,f=" .. HOST)
	net.deliver()
	local expected = { OFFER_MADE[1], OFFER_MADE[2], { HOST, "lapsed_title" }, { CLIENT, "lapsed_title" } }
	eq_log(titles(hm), expected)
	eq_log(titles(cm_), expected)
end)

test("RT-2 MP: one offer per player at a time; others are refused to their sender", function()
	local net, hm, henv, _, cm_, cenv = offered()
	net.inject(HOST, "mpfix1|region_offer|g1=att_reg_h2,t=" .. CLIENT)
	net.deliver()
	for _, env in ipairs({ henv, cenv }) do env.FACTION_TURN = CLIENT end
	net.inject(CLIENT, "mpfix1|region_offer|g1=att_reg_c1,t=" .. HOST)
	net.deliver()
	local expected = { OFFER_MADE[1], OFFER_MADE[2], { HOST, "refused_title" }, { CLIENT, "refused_title" } }
	eq_log(titles(hm), expected)
	eq_log(titles(cm_), expected)
	eq(cenv.REGION_TRADE_OFFERS[CLIENT].giving, { "att_reg_h1" })
end)

test("RT-2 MP: replies from the wrong player or about another offer change nothing", function()
	local net, hm, henv, _, cm_, cenv = offered()
	net.inject(HOST, "mpfix1|region_offer_reply|a=1,f=" .. HOST)
	net.inject(CLIENT, "mpfix1|region_offer_reply|a=1,f=" .. VENICE)
	net.deliver()
	eq_log(titles(hm), OFFER_MADE)
	eq_log(titles(cm_), OFFER_MADE)
	eq(cenv.REGION_TRADE_OFFERS[CLIENT].from, HOST)
end)

for _, case in ipairs({
	{ "not the sender's turn", "g1=att_reg_h1,t=" .. CLIENT, function(env) env.FACTION_TURN = CLIENT end },
	{ "an AI target (a trade, not an offer)", "g1=att_reg_h1,t=" .. VENICE },
	{ "the other player's capital", "d1=att_reg_c_cap,g1=att_reg_h1,t=" .. CLIENT },
}) do
	test("RT-2 MP: an offer is refused on every machine for " .. case[1], function()
		local net, hm, henv, _, cm_, cenv = session()
		if case[3] then case[3](henv) case[3](cenv) end
		net.inject(HOST, "mpfix1|region_offer|" .. case[2])
		net.deliver()
		eq_log(titles(hm), { { HOST, "refused_title" } })
		eq_log(titles(cm_), { { HOST, "refused_title" } })
		eq(henv.REGION_TRADE_OFFERS, {})
	end)
end

test("RT-2 MP: an offer survives a save and reload, and comes back to the other player at their turn start", function()
	local net, hm, henv, _, cm_ = offered()
	cm_.save()
	local m2 = Mock.new(world_opts(true, CLIENT))
	local env2 = Scenario.load(m2, SCRIPTS)
	local ui2 = { send_states = {} }
	setup(m2, env2, ui2)
	m2.saved = cm_.saved
	m2.load()
	env2.Add_MK1212_Common_Listeners()
	env2.Add_Region_Trading_Listeners()
	eq(env2.REGION_TRADE_OFFERS, henv.REGION_TRADE_OFFERS)
	local f = m2.cm:model():world():faction_by_key(CLIENT)
	m2.fire("FactionTurnStart", { faction = function() return f end })
	eq(offer_panel(ui2).visible, true)
end)

test("RT-2 MP: Send to a human is open whatever the AI value rule says", function()
	local _, hm, henv, hui = session()
	eq(trade(hm, henv, hui, CLIENT, { "att_reg_h2" }, { "att_reg_c1" }), {})
	eq(hui.send_states[#hui.send_states], "active")
end)

test("RT-2 MP: the offer pop-up's buttons never release a buffer state", function()
	local net = Net.new()
	local function buffer_machine(local_faction)
		local m = Mock.new(world_opts(true, local_faction))
		local env = Scenario.load(m, { "common/mk1212_common.lua", "common/mk1212_mp_choice.lua", "common/mk1212_mp_send.lua",
			"common/mk1212_vassal_tracking.lua", "mechanics/mechanics_buffer_states.lua", "mechanics/mechanics_region_trading.lua" })
		local ui = { send_states = {} }
		setup(m, env, ui)
		env.REGIONS_LIBERATION_FACTIONS = { att_reg_h1 = "mk_fact_croatia" }
		env.BUFFER_STATE_SPEAR_UNITS = {}
		env.UI_LOCALISATION = setmetatable({}, { __index = function(_, k) return k end })
		env.Get_DFN_Localisation = function(f) return f end
		net.attach(m, env, local_faction)
		env.Add_MK1212_Common_Listeners()
		env.Add_MP_Choice_Listeners()
		env.Add_Buffer_States_Listeners()
		env.Add_Region_Trading_Listeners()
		return m, env, ui
	end
	local hm, henv, hui = buffer_machine(HOST)
	local cm_, cenv, cui = buffer_machine(CLIENT)
	for _, env in ipairs({ henv, cenv }) do
		env.Add_MP_Send_Listeners()
		env.FACTION_TURN = HOST
	end
	net.deliver()
	eq(trade(hm, henv, hui, CLIENT, { "att_reg_h1" }, {}), {})
	net.deliver()
	cenv.REGION_SELECTED = "att_reg_h1"
	cui.root:Find("Buffer_Warning").visible = true -- both prompts open: only the guard tells them apart
	answer(cm_, cui, true)
	eq(#net.queue, 1)
	ok(net.queue[1].text:find("region_offer_reply", 1, true), net.queue[1].text)
end)

test("RT-2 MP: a stale Accept for a lapsed offer never accepts the proposer's next offer", function()
	local net, hm, henv, _, cm_, cenv = offered()
	for _, m in ipairs({ hm, cm_ }) do
		m.set_turn(2)
		local f = m.cm:model():world():faction_by_key(HOST)
		m.fire("FactionTurnStart", { faction = function() return f end })
	end
	net.inject(HOST, "mpfix1|region_offer|g1=att_reg_h2,t=" .. CLIENT)
	net.inject(CLIENT, "mpfix1|region_offer_reply|a=1,f=" .. HOST .. ",n=1") -- answered on the old pop-up
	net.deliver()
	eq(cenv.REGION_TRADE_OFFERS[CLIENT].id, 2)
	for _, e in ipairs(cm_.log) do ok(e[1] ~= "transfer_region_to_faction", "moved on a stale Accept") end
	net.inject(CLIENT, "mpfix1|region_offer_reply|a=1,f=" .. HOST .. ",n=2")
	net.deliver()
	eq(cenv.REGION_TRADE_OFFERS, {})
	local moved = {}
	for _, e in ipairs(cm_.log) do if e[1] == "transfer_region_to_faction" then table.insert(moved, { e[2], e[3] }) end end
	eq(moved, { { "att_reg_h2", CLIENT } })
	eq(henv.REGION_TRADE_OFFERS, cenv.REGION_TRADE_OFFERS)
end)

test("RT-2 MP: an offer from a faction that has died lapses at the next turn start", function()
	local net, hm, henv, _, cm_, cenv = offered()
	for _, env in ipairs({ henv, cenv }) do
		local alive = env.FactionIsAlive
		env.FactionIsAlive = function(f) if f == HOST then return false end return alive(f) end
	end
	for _, m in ipairs({ hm, cm_ }) do
		local f = m.cm:model():world():faction_by_key(VENICE)
		m.fire("FactionTurnStart", { faction = function() return f end })
	end
	eq({ henv.REGION_TRADE_OFFERS, cenv.REGION_TRADE_OFFERS }, { {}, {} })
	eq_log(titles(cm_), { OFFER_MADE[1], OFFER_MADE[2], { HOST, "lapsed_title" }, { CLIENT, "lapsed_title" } })
end)

test("RT-2 MP: with an offer pop-up open, the buffer prompt's own confirm still releases (and sends no reply)", function()
	local net = Net.new()
	local function buffer_machine(local_faction)
		local m = Mock.new(world_opts(true, local_faction))
		local env = Scenario.load(m, { "common/mk1212_common.lua", "common/mk1212_mp_choice.lua", "common/mk1212_mp_send.lua",
			"common/mk1212_vassal_tracking.lua", "mechanics/mechanics_buffer_states.lua", "mechanics/mechanics_region_trading.lua" })
		local ui = { send_states = {} }
		setup(m, env, ui)
		env.REGIONS_LIBERATION_FACTIONS = { att_reg_c1 = "mk_fact_croatia" }
		env.BUFFER_STATE_SPEAR_UNITS = {}
		env.UI_LOCALISATION = setmetatable({}, { __index = function(_, k) return k end })
		net.attach(m, env, local_faction)
		env.Add_MK1212_Common_Listeners()
		env.Add_MP_Choice_Listeners()
		env.Add_Buffer_States_Listeners()
		env.Add_Region_Trading_Listeners()
		return m, env, ui
	end
	local hm, henv, hui = buffer_machine(HOST)
	local cm_, cenv, cui = buffer_machine(CLIENT)
	for _, env in ipairs({ henv, cenv }) do
		env.Add_MP_Send_Listeners()
		env.FACTION_TURN = HOST
	end
	net.deliver()
	eq(trade(hm, henv, hui, CLIENT, { "att_reg_h1" }, {}), {})
	net.deliver()
	for _, env in ipairs({ henv, cenv }) do env.FACTION_TURN = CLIENT end
	cenv.REGION_SELECTED = "att_reg_c1"
	local buffer_prompt = cui.root:Find("Buffer_Warning")
	buffer_prompt.visible = true
	cm_.fire("ComponentLClickUp", { string = "button_buffer_confirm", component = buffer_prompt:Find("button_buffer_confirm") })
	eq(#net.queue, 1)
	ok(net.queue[1].text:find("buffer_release", 1, true), net.queue[1].text)
	eq(rawget(cui.root.children.Region_Trade_Offer, "visible"), true)
end)

test("RT-2 MP: if the answer cannot be sent, the pop-up stays open to answer again", function()
	local net, hm, henv, _, cm_, cenv, cui = offered()
	cenv.twase.send = function() error("refused") end
	answer(cm_, cui, true)
	eq(#net.queue, 0)
	eq(offer_panel(cui).visible, true)
	eq(cenv.REGION_TRADE_OFFERS[CLIENT].from, HOST)
end)

test("RT-2 MP: an Accept is refused if the proposer is no longer a human player", function()
	local net, hm, henv, _, cm_, cenv, cui = offered()
	for _, m in ipairs({ hm, cm_ }) do
		local world = m.cm:model():world()
		local host = world:faction_by_key(HOST)
		local proxy = setmetatable({ is_human = function() return false end }, { __index = function(_, k) return host[k] end })
		local original = world.faction_by_key
		world.faction_by_key = function(self, key) if key == HOST then return proxy end return original(self, key) end
	end
	answer(cm_, cui, true)
	net.deliver()
	local expected = { OFFER_MADE[1], OFFER_MADE[2], { HOST, "refused_title" }, { CLIENT, "refused_title" } }
	eq_log(titles(hm), expected)
	eq_log(titles(cm_), expected)
end)
