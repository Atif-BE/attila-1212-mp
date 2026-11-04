-- OCC-3 (user, 2026-11-04): gifting a captured settlement in MP. With TWASE on every machine the capturing player's
-- pick and Occupy go through MP_Send ("occupation_gift"), and every machine re-checks the gift from the model and moves
-- the region. The other human, an ally, can be picked and gets it at once. Without the path the gift toggle never shows
-- in MP. SP unchanged.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")
local Net = require("lib/twase_net")

local HOST, CLIENT = "mk_fact_hre", "mk_fact_bohemia"
local SCRIPTS = { "common/mk1212_common.lua", "common/mk1212_mp_choice.lua", "common/mk1212_mp_send.lua",
	"common/mk1212_vassal_tracking.lua", "common/ui/mk1212_occupation_decisions.lua" }

-- The captured settlement is att_reg_won at (11, 10); the capturing army stands at (10, 10).
local function world_opts(multiplayer, local_faction, opts)
	opts = opts or {}
	return { multiplayer = multiplayer, local_faction = local_faction, new_game = false, missing_factions = { "mk_fact_ghost" }, missing_regions = { "att_reg_nowhere" },
		factions = {
			{ name = HOST, human = true, regions = opts.client_won and { "att_reg_hre" } or { "att_reg_hre", "att_reg_won" },
				allies = { CLIENT, "mk_fact_saxony" }, positions = { att_reg_hre = { 50, 50 }, att_reg_won = { 11, 10 } } },
			{ name = CLIENT, human = multiplayer, regions = opts.client_won and { "att_reg_boh", "att_reg_won" } or { "att_reg_boh" },
				allies = { HOST }, positions = { att_reg_boh = { 80, 80 }, att_reg_won = { 11, 10 } } },
			{ name = "mk_fact_saxony", regions = { "att_reg_sax" }, allies = { HOST }, positions = { att_reg_sax = { 30, 30 } } },
			{ name = "mk_fact_croatia", regions = { "att_reg_cro" }, positions = { att_reg_cro = { 60, 20 } } },
			{ name = "mk_fact_serbia", regions = { "att_reg_ser" }, positions = { att_reg_ser = { 70, 20 } } },
			{ name = "mk_fact_bosnia" },
		} }
end

local function setup(m, env, ui)
	env.script_error = function(msg) table.insert(m.log, { "script_error", msg }) end
	local component
	component = setmetatable({}, { __index = function(_, method)
		return function(_, value)
			if method == "SetVisible" then table.insert(ui.visible, value) end
			if method == "Visible" then return true end
			if method == "Position" or method == "Bounds" then return 0, 0 end
			if method == "ChildCount" then return 0 end
			if method == "CurrentState" then return ui.state end
			if method == "CreateComponent" then table.insert(ui.created, value) end
			return component
		end
	end })
	env.UIComponent = function() return component end
	m.cm.ui_root = function() return component end
	env.UI_LOCALISATION = setmetatable({}, { __index = function(_, k) return k end })
	env.Get_DFN_Localisation = function(f) return f end
	env.FACTIONS_WITH_IMAGES = {}
	env.FACTIONS_TO_FACTIONS_VASSALIZED = { [HOST] = { "mk_fact_croatia", "mk_fact_bosnia" } }
end

local function machine(net, local_faction, opts)
	opts = opts or {}
	local m = Mock.new(world_opts(opts.multiplayer ~= false, local_faction, opts))
	local env = Scenario.load(m, opts.scripts or SCRIPTS, { original = opts.original })
	local ui = { visible = {}, created = {}, state = "down" }
	setup(m, env, ui)
	if net and not opts.no_twase then net.attach(m, env, local_faction) end
	env.Add_MK1212_Common_Listeners()
	if env.Add_MP_Choice_Listeners then env.Add_MP_Choice_Listeners() end
	if env.Add_MP_Send_Listeners then env.Add_MP_Send_Listeners() end
	env.Add_MK1212_Occupation_Decision_Listeners()
	return m, env, ui
end

local function session(opts)
	opts = opts or {}
	local net = Net.new()
	local hm, henv, hui = machine(net, HOST, opts.host)
	local cm_, cenv, cui = machine(net, CLIENT, opts.client)
	for _, env in ipairs({ henv, cenv }) do env.FACTION_TURN = opts.turn or HOST end
	net.deliver()
	for _, m in ipairs({ hm, cm_ }) do m.log = {} end
	return net, hm, henv, hui, cm_, cenv, cui
end

local function gift_log(m)
	local out = {}
	for _, e in ipairs(m.log) do
		if e[1] == "transfer_region_to_faction" or e[1] == "script_error" then table.insert(out, { e[1], e[2], e[3] }) end
	end
	return out
end

-- The capturing player's PC: the captured panel opens, the gift toggle is pressed, a faction row is picked
local function pick(m, faction_name)
	m.fire("PanelOpenedCampaign", { string = "settlement_captured", component = "c" })
	m.fire("ComponentLClickUp", { string = "button_gift_region", component = "c" })
	m.fire("ComponentLClickUp", { string = "faction_row_" .. faction_name, component = "c" })
end

-- The Occupy decision, on the given machines (the engine's own synced action)
local function occupy(faction_key, ...)
	for _, m in ipairs({ ... }) do
		local f = m.cm:model():world():faction_by_key(faction_key)
		local character = { faction = function() return f end, logical_position_x = function() return 10 end,
			logical_position_y = function() return 10 end }
		m.fire("CharacterPerformsOccupationDecisionOccupy", { character = function() return character end })
	end
end

local function settle(net, ...)
	for _, m in ipairs({ ... }) do m.run_timers() end
	net.deliver()
end

local function created_rows(ui)
	local out = {}
	for _, name in ipairs(ui.created) do
		if type(name) == "string" and name:find("^faction_row_") then table.insert(out, name) end
	end
	return out
end

test("OCC MP: common/main.lua loads and registers the occupation decisions in MP", function()
	local m = Mock.new(world_opts(true, HOST))
	local env = Scenario.load(m, { "common/main.lua" })
	ok(type(env.Add_MK1212_Occupation_Decision_Listeners) == "function", "not required in MP")
	local registered = false
	for _, name in ipairs({ "Add_MK1212_Common_Listeners", "Add_MK1212_Campaign_Cutscene_Listeners", "Add_MK1212_Global_UI_Listeners",
		"Add_MK1212_Update_Region_Name_Listeners", "Add_MK1212_Unit_Information_Listeners", "Add_MK1212_Vassal_Tracking_Listeners",
		"Add_MP_Choice_Listeners", "Add_MP_Send_Listeners" }) do
		env[name] = function() end
	end
	env.Add_MK1212_Occupation_Decision_Listeners = function() registered = true end
	env.Common_Initializer()
	eq(registered, true)
end)

test("OCC MP: gifting to an AI ally moves the region on every machine; the pick and Occupy change nothing themselves", function()
	local net, hm, _, hui, cm_ = session()
	pick(hm, "mk_fact_saxony")
	occupy(HOST, hm, cm_)
	eq(gift_log(hm), {})
	eq(#net.queue, 0) -- SP's 0.1 s delay, then the message
	settle(net, hm, cm_)
	eq_log(gift_log(hm), { { "transfer_region_to_faction", "att_reg_won", "mk_fact_saxony" } })
	eq_log(gift_log(cm_), gift_log(hm))
	eq_log(hm.draws, cm_.draws)
	eq(created_rows(hui), { "faction_row_mk_fact_bohemia", "faction_row_mk_fact_saxony", "faction_row_mk_fact_croatia" })
	hm.save()
	cm_.save()
	eq(hm.saved, cm_.saved)
end)

test("OCC MP: the other human, an ally, gets the region at once; so does a tracked vassal", function()
	for _, recipient in ipairs({ CLIENT, "mk_fact_croatia" }) do
		local net, hm, _, _, cm_ = session()
		pick(hm, recipient)
		occupy(HOST, hm, cm_)
		settle(net, hm, cm_)
		eq_log(gift_log(hm), { { "transfer_region_to_faction", "att_reg_won", recipient } }, recipient)
		eq_log(gift_log(cm_), gift_log(hm), recipient)
	end
end)

test("OCC MP: the client's gift on its own turn", function()
	local net, hm, _, _, cm_ = session({ turn = CLIENT, host = { client_won = true }, client = { client_won = true } })
	pick(cm_, HOST)
	occupy(CLIENT, hm, cm_)
	settle(net, hm, cm_)
	eq_log(gift_log(hm), { { "transfer_region_to_faction", "att_reg_won", HOST } })
	eq_log(gift_log(cm_), gift_log(hm))
end)

test("OCC MP: only the capturing machine sends, once, and only with a pick", function()
	local net, hm, _, _, cm_, cenv = session()
	pick(cm_, "mk_fact_saxony") -- the other PC's panel state plays no part
	occupy(HOST, hm, cm_)
	settle(net, hm, cm_)
	eq(gift_log(hm), {})
	eq(gift_log(cm_), {})
	pick(hm, "mk_fact_saxony")
	occupy(HOST, hm, cm_)
	settle(net, hm, cm_)
	settle(net, hm, cm_)
	eq(#gift_log(hm), 1)
	eq(#gift_log(cm_), 1)
end)

for _, case in ipairs({
	{ "not the sender's turn", "mpfix1|occupation_gift|faction=mk_fact_saxony,region=att_reg_won", HOST, CLIENT },
	{ "a region the sender does not own", "mpfix1|occupation_gift|faction=mk_fact_saxony,region=att_reg_sax", HOST },
	{ "a recipient that is neither ally nor tracked vassal", "mpfix1|occupation_gift|faction=mk_fact_serbia,region=att_reg_won", HOST },
	{ "a tracked vassal that is dead", "mpfix1|occupation_gift|faction=mk_fact_bosnia,region=att_reg_won", HOST },
	{ "a recipient that is not in the world", "mpfix1|occupation_gift|faction=mk_fact_ghost,region=att_reg_won", HOST },
	{ "the sender itself", "mpfix1|occupation_gift|faction=mk_fact_hre,region=att_reg_won", HOST },
	{ "a region that does not exist", "mpfix1|occupation_gift|faction=mk_fact_saxony,region=att_reg_nowhere", HOST },
	{ "missing data", "mpfix1|occupation_gift|region=att_reg_won", HOST },
}) do
	test("OCC MP: a gift is dropped on every machine for " .. case[1], function()
		local net, hm, henv, _, cm_, cenv = session()
		if case[4] then henv.FACTION_TURN = case[4] cenv.FACTION_TURN = case[4] end
		net.inject(case[3], case[2])
		net.deliver()
		eq(gift_log(hm), {})
		eq(gift_log(cm_), {})
	end)
end

test("OCC MP: without TWASE the gift toggle never shows, and Occupy stays plain Occupy", function()
	local hm, _, hui = machine(nil, HOST)
	hm.log = {}
	hm.fire("PanelOpenedCampaign", { string = "settlement_captured", component = "c" })
	eq(hui.visible, { false })
	eq(created_rows(hui), {})
	pick(hm, "mk_fact_saxony") -- even a pick that got through
	occupy(HOST, hm)
	hm.run_timers()
	eq(gift_log(hm), {})
end)

test("OCC SP: unchanged, the region goes to the pick 0.1 s after Occupy, against original/", function()
	local function run(original)
		local scripts = original and { "common/mk1212_common.lua", "common/mk1212_vassal_tracking.lua", "common/ui/mk1212_occupation_decisions.lua" }
		local m, _, ui = machine(nil, HOST, { multiplayer = false, scripts = scripts, original = original })
		m.log = {}
		pick(m, "mk_fact_saxony")
		occupy(HOST, m)
		m.run_timers()
		return gift_log(m), ui
	end
	local ours, ui = run(false)
	eq(ours, { { "transfer_region_to_faction", "att_reg_won", "mk_fact_saxony" } })
	local base, base_ui = run(true)
	eq_log(base, ours)
	eq(ui.visible, base_ui.visible)
	eq(ui.created, base_ui.created)
	eq(created_rows(ui), { "faction_row_mk_fact_bohemia", "faction_row_mk_fact_saxony", "faction_row_mk_fact_croatia" })
end)
