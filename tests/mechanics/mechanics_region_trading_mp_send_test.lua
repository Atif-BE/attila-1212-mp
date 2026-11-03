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
					if type(arg) == "number" then return self.rows and self.rows[arg + 1] end
					self.children[arg] = self.children[arg] or node(arg, self)
					return self.children[arg]
				elseif method == "CreateComponent" then
					self.rows = self.rows or {}
					local row = node(arg, self)
					table.insert(self.rows, row)
					return row
				elseif method == "DestroyChildren" then self.rows = {}
				elseif method == "ChildCount" then return self.rows and #self.rows or 0
				elseif method == "Id" then return self.name
				elseif method == "Parent" then return self.parent
				elseif method == "CurrentState" then return self.state or "active"
				elseif method == "SetState" then
					self.state = arg
					if self.name == "button_send" then table.insert(ui.send_states, arg) end
				elseif method == "Visible" then return self.visible ~= false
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
			for _, row in ipairs(box.rows or {}) do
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

test("RT-3 MP: the trade button activates for an AI only with the path on, and never for a human", function()
	local _, hm, henv, hui = session()
	henv.DIPLOMACY_SELECTED_FACTION = VENICE
	hm.fire("TimeTrigger", { string = "region_trading_diplo_hud_check" })
	eq(hui.trade_button.state, "active")
	henv.DIPLOMACY_SELECTED_FACTION = CLIENT
	hm.fire("TimeTrigger", { string = "region_trading_diplo_hud_check" })
	eq(hui.trade_button.state, "inactive")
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
