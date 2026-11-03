-- BUFF-4 (user, 2026-11-04): Buffer States on in MP. With TWASE on every machine, the release button acts as in SP:
-- the confirm click sends "buffer_release" (MP_Send) and every machine re-checks it from the model, spawns and
-- vassalizes. SP's 0.1 s real-time transfer becomes a second message, "buffer_transfer", sent by the releasing machine
-- 0.1 s later, so the region moves on every machine at the same point; a saved fallback moves it at the next turn
-- boundary if that message never comes. Without the path the button never shows in MP. SP unchanged.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")
local Net = require("lib/twase_net")

local HOST, CLIENT = "mk_fact_hungary", "mk_fact_france"
local SCRIPTS = { "common/mk1212_common.lua", "common/mk1212_mp_choice.lua", "common/mk1212_mp_send.lua",
	"common/mk1212_vassal_tracking.lua", "mechanics/mechanics_buffer_states.lua" }

local function world_opts(multiplayer, local_faction)
	return { multiplayer = multiplayer, local_faction = local_faction, new_game = false, queue_forces = true, missing_factions = { "mk_fact_ghost" },
		factions = {
			{ name = HOST, human = true, regions = { "att_reg_a", "att_reg_b", "att_reg_x" } },
			{ name = CLIENT, human = true, regions = { "att_reg_c" } },
			{ name = "mk_fact_croatia" },
			{ name = "mk_fact_bosnia" },
			{ name = "mk_fact_serbia", regions = { "att_reg_s" } },
		} }
end

local function setup(m, env, ui)
	env.script_error = function(msg) table.insert(m.log, { "script_error", msg }) end
	local component
	component = setmetatable({}, { __index = function(_, method)
		return function(_, value)
			if method == "SetVisible" then table.insert(ui.visible, value) end
			if method == "Visible" then return ui.panel_visible end
			if method == "Position" then return 0, 0 end
			return component
		end
	end })
	env.UIComponent = function() return component end
	m.cm.ui_root = function() return component end
	env.UI_LOCALISATION = setmetatable({}, { __index = function(_, k) return k end })
	env.Get_DFN_Localisation = function(f) return f end
	env.FACTIONS_DFN_LEVEL = {}
	env.REGIONS_LIBERATION_FACTIONS = { att_reg_a = "mk_fact_croatia", att_reg_b = "mk_fact_serbia", att_reg_c = "mk_fact_bosnia",
		att_reg_s = "mk_fact_croatia" }
	env.BUFFER_STATE_SPEAR_UNITS = { mk_fact_croatia = "spear_cro" }
	env.FACTIONS_TO_FACTIONS_VASSALIZED = {}
end

local function machine(net, local_faction, opts)
	opts = opts or {}
	local m = Mock.new(world_opts(true, local_faction))
	local env = Scenario.load(m, SCRIPTS)
	local ui = { visible = {}, panel_visible = true } -- the prompt is open when its confirm is clicked
	setup(m, env, ui)
	if not opts.no_twase then net.attach(m, env, local_faction) end
	env.Add_MK1212_Common_Listeners()
	env.Add_MP_Choice_Listeners()
	env.Add_Buffer_States_Listeners()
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

local CALLS = { create_force = true, force_make_vassal = true, transfer_region_to_faction = true, trigger_event = true, script_error = true }

local function buffer_log(m)
	local out = {}
	for _, e in ipairs(m.log) do
		if CALLS[e[1]] then
			if e[1] == "create_force" then
				table.insert(out, { e[1], e[2], e[3], e[4], e[7] })
			else
				table.insert(out, { e[1], e[2], e[3] })
			end
		end
	end
	return out
end

local function confirm(m, env, region)
	env.REGION_SELECTED = region
	m.fire("ComponentLClickUp", { string = "button_buffer_confirm", component = "c" })
end

local function select_settlement(m, region)
	local r = m.cm:model():world():region_manager():region_by_key(region)
	local residence = { region = function() return r end }
	m.fire("SettlementSelected", { garrison_residence = function() return residence end })
end

-- The releasing machine's 0.1 s timer fires and its follow-up message runs everywhere.
local function settle(net, ...)
	for _, m in ipairs({ ... }) do m.create_queued_forces() end
	for _, m in ipairs({ ... }) do m.run_timers() end
	net.deliver()
end

local function boundary(m, event, key)
	local f = m.cm:model():world():faction_by_key(key)
	m.fire(event, { faction = function() return f end })
end

local RELEASE_A = {
	{ "create_force", "mk_fact_croatia", "spear_cro,spear_cro,spear_cro,spear_cro", "att_reg_a", "VassalArmy_att_reg_a1" },
	{ "force_make_vassal", HOST, "mk_fact_croatia" },
	{ "trigger_event", "FactionVassalized", HOST },
	{ "transfer_region_to_faction", "att_reg_a", "mk_fact_croatia" },
}

test("BUFF MP: the confirm click releases the buffer state on every machine, as in SP", function()
	local net, hm, henv, _, cm_, cenv = session()
	ok(henv.MP_Send_Available(), "path off")
	confirm(hm, henv, "att_reg_a")
	eq(buffer_log(hm), {}) -- the click itself changes nothing
	eq(#net.queue, 1)
	net.deliver()
	eq(#buffer_log(hm), 3) -- spawned and vassalized; the region moves at the follow-up
	settle(net, hm, cm_)
	eq_log(buffer_log(hm), RELEASE_A)
	eq_log(buffer_log(cm_), buffer_log(hm))
	eq_log(hm.draws, cm_.draws)
	eq(henv.FACTIONS_TO_FACTIONS_VASSALIZED[HOST], { "mk_fact_croatia" })
	eq(cenv.FACTIONS_TO_FACTIONS_VASSALIZED[HOST], { "mk_fact_croatia" })
	hm.save()
	cm_.save()
	eq(hm.saved, cm_.saved)
end)

test("BUFF MP: the client releases one of its own settlements on its turn", function()
	local net, hm, _, _, cm_, cenv = session({ turn = CLIENT })
	confirm(cm_, cenv, "att_reg_c")
	net.deliver()
	settle(net, hm, cm_)
	eq_log(buffer_log(hm), {
		{ "create_force", "mk_fact_bosnia", "att_rom_cohors", "att_reg_c", "VassalArmy_att_reg_c1" },
		{ "force_make_vassal", CLIENT, "mk_fact_bosnia" },
		{ "trigger_event", "FactionVassalized", CLIENT },
		{ "transfer_region_to_faction", "att_reg_c", "mk_fact_bosnia" },
	})
	eq_log(buffer_log(cm_), buffer_log(hm))
end)

for _, case in ipairs({
	{ "not the sender's turn", "att_reg_a", function(env) env.FACTION_TURN = CLIENT end },
	{ "a settlement the sender does not own", "att_reg_s", nil },
	{ "a liberation faction that is alive", "att_reg_b", nil },
	{ "a region with no liberation faction", "att_reg_x", nil },
	{ "an HRE member before Renovatio Imperii", "att_reg_a",
		function(env) env.mkHRE = { factions_start = { "mk_fact_croatia" }, current_reform = 8, factions = {} } end },
	{ "a liberation faction that is not in the world", "att_reg_a",
		function(env) env.REGIONS_LIBERATION_FACTIONS.att_reg_a = "mk_fact_ghost" end },
}) do
	test("BUFF MP: a release is dropped on every machine for " .. case[1], function()
		local net, hm, henv, _, cm_, cenv = session()
		if case[3] then case[3](henv) case[3](cenv) end
		confirm(hm, henv, case[2])
		net.deliver()
		settle(net, hm, cm_)
		eq(buffer_log(hm), {})
		eq(buffer_log(cm_), {})
	end)
end

test("BUFF MP: only the releasing machine sends the follow-up, once", function()
	local net, hm, henv, _, cm_ = session()
	confirm(hm, henv, "att_reg_a")
	net.deliver()
	cm_.run_timers()
	eq(#net.queue, 0)
	hm.run_timers()
	eq(#net.queue, 1)
end)

test("BUFF MP: a follow-up from another faction, or for a region not pending, moves nothing", function()
	local net, hm, henv, _, cm_ = session()
	confirm(hm, henv, "att_reg_a")
	net.deliver()
	net.inject(CLIENT, "mpfix1|buffer_transfer|region=att_reg_a")
	net.inject(HOST, "mpfix1|buffer_transfer|region=att_reg_c")
	net.deliver()
	eq(#buffer_log(hm), 3)
	eq(#buffer_log(cm_), 3)
end)

test("BUFF MP: a second release of a pending region is dropped", function()
	local net, hm, henv, _, cm_ = session()
	confirm(hm, henv, "att_reg_a")
	confirm(hm, henv, "att_reg_a")
	net.deliver()
	settle(net, hm, cm_)
	eq_log(buffer_log(hm), RELEASE_A)
	eq_log(buffer_log(cm_), RELEASE_A)
end)

test("BUFF MP: a region the sender no longer owns when the transfer comes is kept by its new owner", function()
	local net, hm, henv, _, cm_, cenv = session()
	confirm(hm, henv, "att_reg_a")
	net.deliver()
	for _, env in ipairs({ henv, cenv }) do env.BUFFER_MP_PENDING.att_reg_a[1] = CLIENT end -- as if the sender had lost it
	net.inject(CLIENT, "mpfix1|buffer_transfer|region=att_reg_a")
	net.deliver()
	eq(#buffer_log(hm), 3)
	eq(#buffer_log(cm_), 3)
	eq(henv.BUFFER_MP_PENDING.att_reg_a, nil)
end)

test("BUFF MP: if the follow-up never comes, the region moves at the next turn boundary on every machine", function()
	local net, hm, henv, _, cm_, cenv = session()
	confirm(hm, henv, "att_reg_a")
	net.deliver()
	local moved = function(m)
		for _, e in ipairs(m.log) do if e[1] == "transfer_region_to_faction" then return true end end
		return false
	end
	ok(not moved(hm) and not moved(cm_), "moved before the boundary")
	hm.save()
	cm_.save()
	eq(hm.saved, cm_.saved)
	boundary(hm, "FactionTurnEnd", HOST)
	boundary(cm_, "FactionTurnEnd", HOST)
	eq_log(buffer_log(hm), RELEASE_A)
	eq_log(buffer_log(cm_), buffer_log(hm))
	boundary(hm, "FactionTurnStart", CLIENT)
	eq_log(buffer_log(hm), RELEASE_A) -- once only
end)

test("BUFF MP: a pending transfer survives a save and reload", function()
	local net, hm, henv = session()
	confirm(hm, henv, "att_reg_a")
	net.deliver()
	hm.save()
	local m2 = Mock.new(world_opts(true, HOST))
	local env2 = Scenario.load(m2, SCRIPTS)
	setup(m2, env2, { visible = {} })
	m2.saved = hm.saved
	m2.load()
	env2.Add_MK1212_Common_Listeners()
	env2.Add_Buffer_States_Listeners()
	env2.FACTION_TURN = HOST
	boundary(m2, "FactionTurnEnd", HOST)
	eq(buffer_log(m2), { { "transfer_region_to_faction", "att_reg_a", "mk_fact_croatia" } })
end)

test("BUFF MP: the release button shows on the player's own settlement only with the path on", function()
	local _, hm, henv, hui = session()
	select_settlement(hm, "att_reg_a")
	eq(hui.visible[#hui.visible], true)
	local _, hm2, _, hui2 = session({ client = { no_twase = true } })
	select_settlement(hm2, "att_reg_a")
	ok(hui2.visible[#hui2.visible] ~= true, "button shown with the path off")
end)

test("BUFF MP: with the path off, a confirm sends nothing and changes nothing", function()
	local net, hm, henv, _, cm_ = session({ client = { no_twase = true } })
	ok(not henv.MP_Send_Available(), "path on")
	confirm(hm, henv, "att_reg_a")
	net.deliver()
	eq(#net.queue, 0)
	eq(buffer_log(hm), {})
	eq(buffer_log(cm_), {})
end)

test("BUFF SP: unchanged against original/ (spawn, vassal, then the transfer on the 0.1 s trigger)", function()
	local function run(original)
		local m = Mock.new(world_opts(false, HOST))
		local env = Scenario.load(m, { "common/mk1212_common.lua", "common/mk1212_vassal_tracking.lua", "mechanics/mechanics_buffer_states.lua" },
			{ original = original })
		setup(m, env, { visible = {} })
		env.Add_MK1212_Common_Listeners()
		env.Add_Buffer_States_Listeners()
		env.FACTION_TURN = HOST
		m.log = {}
		select_settlement(m, "att_reg_a")
		confirm(m, env, "att_reg_a")
		m.fire("TimeTrigger", { string = "region_transfer" })
		return buffer_log(m)
	end
	local ours = run(false)
	eq(ours, run(true))
	eq_log(ours, RELEASE_A)
end)
