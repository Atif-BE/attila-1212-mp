-- Population slice C (notes/mechanics/population/MP_PLAN.md): with TWASE on every machine, the recruit, dequeue,
-- disband and general-replacement clicks spend and refund manpower on every machine through MP_Send, as in SP
-- (POPUI-1..4). Without the path they change nothing (slice B).

local P = require("lib/population_machine")
local Net = require("lib/twase_net")

local PREFIX = "mpfix1|"
local NEW_GENERAL = 12

local function ui(tooltip)
	local stub = {}
	return setmetatable(stub, { __index = function(_, method)
		if method == "CurrentState" then return function() return "active" end end
		if method == "GetTooltipText" then return function() return tooltip.text end end
		if method == "GetStateText" or method == "Id" then return function() return "" end end
		if method == "ChildCount" then return function() return 0 end end
		return function() return stub end
	end })
end

local FORCE = 501

local function host_forces()
	return {
		{ cqi = P.HOST_GENERAL, force_cqi = FORCE, x = 1, y = 1, region = P.REGIONS[1], unit_details = {
			{ key = "mk_general", strength = 100, commander = true }, { key = P.UNIT, strength = 50 }, { key = P.UNIT, strength = 100 } } },
	}
end

local function machine(net, local_faction, opts)
	opts = opts or {}
	local m, env = P.machine({ net = net, local_faction = local_faction, no_twase = opts.no_twase, multiplayer = opts.multiplayer,
		host_forces = host_forces(), host_ports = { [P.REGIONS[1]] = true }, scripts = opts.multiplayer == false and {} or { "common/mk1212_mp_send.lua" } })
	local tooltip = { text = "" }
	env.UIComponent = function() return ui(tooltip) end
	env.Add_Population_Listeners()
	if opts.multiplayer ~= false then env.Add_MP_Send_Listeners() end
	local general = local_faction == P.CLIENT and P.CLIENT_GENERAL or P.HOST_GENERAL
	env.LAST_CHARACTER_SELECTED = env.cm:model():character_for_command_queue_index(general)
	env.Check_Last_Character_Force()
	m.tooltip = tooltip
	m.env = env
	return m, env
end

local function session(opts)
	opts = opts or {}
	local net = Net.new()
	local hm, henv = machine(net, P.HOST, opts.host)
	local cm_, cenv = machine(net, P.CLIENT, opts.client)
	net.deliver()
	hm.log, cm_.log = {}, {}
	return net, hm, henv, cm_, cenv
end

local function click(m, name) m.fire("ComponentLClickUp", { string = name, component = {} }) end

local function disband(m)
	click(m, "button_disband")
	m.tooltip.text = "Accept"
	click(m, "button_tick")
	m.tooltip.text = ""
end

local function select(m, cqi)
	m.env.LAST_CHARACTER_SELECTED = m.env.cm:model():character_for_command_queue_index(cqi)
end

-- The host's army changes on every machine, as a native command that lands does.
local function host_army(machines, change)
	for _, m in ipairs(machines) do change(m.factions[1].forces) end
end

local function disband_lands(machines, position)
	host_army(machines, function(forces) table.remove(forces[1].unit_details, position or 3) end)
end

local function population(env, region, class) return env.POPULATION_REGIONS_POPULATIONS[region][class] end

local function local_errors(m)
	local out = {}
	for _, e in ipairs(m.log) do
		if e[1] == "script_error" and tostring(e[2]):find("not seen on this PC") then table.insert(out, e) end
	end
	return out
end

local function timers(m, name)
	local count = 0
	for _, t in ipairs(m.timers) do
		if t == name then count = count + 1 end
	end
	return count
end

-- Timers and 1212's UnitDisbanded event stay on the clicking PC: UI, not model state.
local function model_log(log)
	local out = {}
	for _, e in ipairs(log) do
		if e[1] ~= "add_time_trigger" and not (e[1] == "trigger_event" and e[2] == "UnitDisbanded")
			and not (e[1] == "script_error" and tostring(e[2]):find("not seen on this PC")) then
			table.insert(out, e)
		end
	end
	return out
end

local function same_everywhere(hm, henv, cm_, cenv)
	eq_log(model_log(cm_.log), model_log(hm.log))
	eq(P.state(cenv), P.state(henv))
	cm_.save()
	hm.save()
	eq(cm_.saved, hm.saved)
end

local function errors(m)
	local out = {}
	for _, e in ipairs(m.log) do
		if e[1] == "script_error" or e[1] == "timer_error" or e[1] == "twase_handler_error" then table.insert(out, e) end
	end
	return out
end

local function manpower(env, region, class) return env.POPULATION_REGIONS_MANPOWER[region][class] end

test("POPUI-1: a host's recruit click spends manpower on every machine once the message runs", function()
	local net, hm, henv, cm_, cenv = session()
	local before = manpower(henv, P.REGIONS[1], 3)
	click(hm, P.UNIT .. "_recruitable")
	click(hm, P.UNIT .. "_recruitable")
	eq(manpower(henv, P.REGIONS[1], 3), before, "nothing changes before the message runs")
	net.deliver()
	eq(manpower(henv, P.REGIONS[1], 3), before - 260)
	eq(henv.POPULATION_UNITS_IN_RECRUITMENT[tostring(P.HOST_GENERAL)], { P.UNIT, P.UNIT })
	same_everywhere(hm, henv, cm_, cenv)
	eq(errors(hm), {})
	eq(errors(cm_), {})
end)

test("POPUI-1: a client's recruit click spends in the client's region on every machine", function()
	local net, hm, henv, cm_, cenv = session()
	local before = manpower(cenv, P.REGIONS[2], 3)
	click(cm_, P.UNIT .. "_recruitable")
	net.deliver()
	eq(manpower(henv, P.REGIONS[2], 3), before - 130)
	same_everywhere(hm, henv, cm_, cenv)
end)

test("POPUI-2: dequeuing refunds the unit at that place in the queue, on every machine", function()
	local net, hm, henv, cm_, cenv = session()
	local before = manpower(henv, P.REGIONS[1], 3)
	click(hm, P.UNIT .. "_recruitable")
	click(hm, P.UNIT .. "_recruitable")
	net.deliver()
	hm.fire("ComponentMouseOn", { string = "QueuedLandUnit 1", component = {} })
	click(hm, "QueuedLandUnit 1")
	eq(manpower(henv, P.REGIONS[1], 3), before - 260, "nothing changes before the message runs")
	net.deliver()
	eq(manpower(henv, P.REGIONS[1], 3), before - 130)
	eq(henv.POPULATION_UNITS_IN_RECRUITMENT[tostring(P.HOST_GENERAL)], { P.UNIT })
	same_everywhere(hm, henv, cm_, cenv)
	eq(errors(hm), {})
end)

test("POPUI-2: a dequeue of a unit already trained refunds nothing", function()
	local net, hm, henv, cm_, cenv = session()
	click(hm, P.UNIT .. "_recruitable")
	net.deliver()
	local before = manpower(henv, P.REGIONS[1], 3)
	for _, m in ipairs({ hm, cm_ }) do
		local general = m.env.cm:model():character_for_command_queue_index(P.HOST_GENERAL)
		local unit = { faction = function() return general:faction() end, force_commander = function() return general end,
			unit_key = function() return P.UNIT end }
		m.fire("UnitTrained", { unit = function() return unit end })
	end
	click(hm, "QueuedLandUnit 0")
	net.deliver()
	eq(manpower(henv, P.REGIONS[1], 3), before)
	same_everywhere(hm, henv, cm_, cenv)
end)

test("POPUI-3: a disband refunds the disbanded unit on every machine once it has landed on the sender", function()
	local net, hm, henv, cm_, cenv = session()
	local before, pop_before = manpower(henv, P.REGIONS[1], 3), population(henv, P.REGIONS[1], 3)
	disband(hm)
	hm.run_timers_once() -- the disband hasn't landed yet: the sender waits
	net.deliver()
	eq(manpower(henv, P.REGIONS[1], 3), before, "nothing refunded before the disband landed")
	disband_lands({ hm, cm_ })
	hm.run_timers_once()
	net.deliver()
	eq(manpower(henv, P.REGIONS[1], 3), before + 130) -- the full-strength unit: 130, as SP's own sum
	eq(population(henv, P.REGIONS[1], 3), pop_before + 130)
	hm.run_timers()
	net.deliver()
	eq(manpower(henv, P.REGIONS[1], 3), before + 130, "refunded once")
	same_everywhere(hm, henv, cm_, cenv)
	eq(errors(hm), {})
	eq(errors(cm_), {})
end)

test("POP-6: a disband at sea refunds the unit to the faction's closest port on every machine, as SP now does", function()
	local net, hm, henv, cm_, cenv = session()
	host_army({ hm, cm_ }, function(forces) forces[1].at_sea = true end)
	local before = manpower(henv, P.REGIONS[1], 3)
	disband(hm)
	disband_lands({ hm, cm_ })
	hm.run_timers()
	net.deliver()
	eq(manpower(henv, P.REGIONS[1], 3), before + 130)
	same_everywhere(hm, henv, cm_, cenv)
	eq(errors(hm), {})
	eq(errors(cm_), {})
end)

test("POPUI-3: a unit hired after selecting the army does not hide the disband", function()
	local net, hm, henv, cm_, cenv = session()
	local before = manpower(henv, P.REGIONS[1], 3)
	host_army({ hm, cm_ }, function(forces) table.insert(forces[1].unit_details, { key = "mk_merc_hired", strength = 100 }) end)
	disband(hm)
	disband_lands({ hm, cm_ }, 3)
	hm.run_timers()
	net.deliver()
	eq(manpower(henv, P.REGIONS[1], 3), before + 130)
	same_everywhere(hm, henv, cm_, cenv)
end)

test("POPUI-3: selecting another army while waiting still refunds the army disbanded", function()
	local net, hm, henv, cm_, cenv = session()
	local before = manpower(henv, P.REGIONS[1], 3)
	disband(hm)
	hm.run_timers_once()
	select(hm, P.CLIENT_GENERAL)
	hm.env.Check_Last_Character_Force()
	disband_lands({ hm, cm_ })
	hm.run_timers()
	net.deliver()
	eq(manpower(henv, P.REGIONS[1], 3), before + 130)
	same_everywhere(hm, henv, cm_, cenv)
end)

test("POPUI-3: two disbands that land together are each refunded once", function()
	local net, hm, henv, cm_, cenv = session()
	local before = manpower(henv, P.REGIONS[1], 3)
	disband(hm)
	disband(hm)
	disband_lands({ hm, cm_ }, 3)
	disband_lands({ hm, cm_ }, 2)
	hm.run_timers()
	net.deliver()
	eq(manpower(henv, P.REGIONS[1], 3), before + 195)
	same_everywhere(hm, henv, cm_, cenv)
	eq(errors(hm), {})
end)

test("POPUI-3: disbanding the whole army refunds every unit to the army's region, once", function()
	local net, hm, henv, cm_, cenv = session()
	local before = manpower(henv, P.REGIONS[1], 3)
	disband(hm)
	host_army({ hm, cm_ }, function(forces) table.remove(forces, 1) end)
	hm.run_timers()
	net.deliver()
	eq(manpower(henv, P.REGIONS[1], 3), before + 195)
	same_everywhere(hm, henv, cm_, cenv)
end)

test("POPUI-3: a disband that never lands sends nothing, and the sender reports it locally", function()
	local net, hm, henv, cm_, cenv = session()
	local before = manpower(henv, P.REGIONS[1], 3)
	disband(hm)
	hm.run_timers()
	eq(#net.queue, 0)
	net.deliver()
	eq(manpower(henv, P.REGIONS[1], 3), before)
	eq(#local_errors(hm), 1)
	eq(#local_errors(cm_), 0)
	same_everywhere(hm, henv, cm_, cenv)
end)

test("POPUI-3: a merge after selecting the army is not taken for the disband", function()
	local net, hm, henv, cm_, cenv = session()
	local before = manpower(henv, P.REGIONS[1], 3)
	host_army({ hm, cm_ }, function(forces) table.insert(forces[1].unit_details, { key = P.UNIT, strength = 20 }) end)
	hm.env.Check_Last_Character_Force() -- the army as selected: four units
	disband_lands({ hm, cm_ }, 4) -- a merge since: the 20% unit is gone, and the snapshot doesn't know
	disband(hm)
	hm.run_timers_once() -- the disband itself hasn't landed: nothing to refund yet
	net.deliver()
	eq(manpower(henv, P.REGIONS[1], 3), before)
	disband_lands({ hm, cm_ })
	hm.run_timers()
	net.deliver()
	eq(manpower(henv, P.REGIONS[1], 3), before + 130)
	same_everywhere(hm, henv, cm_, cenv)
end)

test("POPUI-3: an accept with another faction's army selected starts nothing", function()
	local net, hm, henv, cm_, cenv = session()
	select(hm, P.CLIENT_GENERAL)
	hm.env.Check_Last_Character_Force()
	disband(hm)
	hm.run_timers()
	eq(#net.queue, 0)
	eq(local_errors(hm), {})
end)

test("POPUI-1: no card refresh when the recruitment panel is closed", function()
	local net, hm, henv, cm_, cenv = session()
	hm.cm.ui_root = function() return { Find = function() return nil end } end
	click(hm, "QueuedLandUnit 0")
	hm.run_timers()
	net.deliver()
	eq(timers(hm, "Unit_Cards"), 0)
end)

test("POPUI-4: replacing a general moves its queue to the force's new general on every machine", function()
	local net, hm, henv, cm_, cenv = session()
	click(hm, P.UNIT .. "_recruitable")
	net.deliver()
	click(hm, "button_replace_general")
	click(hm, "button_accept_general")
	hm.run_timers_once() -- the new general hasn't landed yet: the sender waits
	net.deliver()
	eq(henv.POPULATION_UNITS_IN_RECRUITMENT[tostring(P.HOST_GENERAL)], { P.UNIT })
	select(hm, P.CLIENT_GENERAL) -- another selection doesn't matter
	host_army({ hm, cm_ }, function(forces) forces[1].cqi = NEW_GENERAL end)
	hm.run_timers()
	net.deliver()
	eq(henv.POPULATION_UNITS_IN_RECRUITMENT[tostring(NEW_GENERAL)], { P.UNIT })
	eq(henv.POPULATION_UNITS_IN_RECRUITMENT[tostring(P.HOST_GENERAL)], nil)
	same_everywhere(hm, henv, cm_, cenv)
	eq(errors(hm), {})
end)

test("POPUI-4: an accept with no replace click before it sends nothing", function()
	local net, hm, henv, cm_, cenv = session()
	click(hm, P.UNIT .. "_recruitable")
	net.deliver()
	click(hm, "button_accept_general")
	hm.run_timers()
	eq(#net.queue, 0)
	eq(henv.POPULATION_UNITS_IN_RECRUITMENT[tostring(P.HOST_GENERAL)], { P.UNIT })
end)

test("POPUI-1: the sender's recruit cards are re-checked once its message has run, on the sender only", function()
	local net, hm, henv, cm_, cenv = session()
	click(hm, P.UNIT .. "_recruitable")
	hm.run_timers()
	net.deliver()
	eq(timers(hm, "Unit_Cards"), 1)
	eq(timers(cm_, "Unit_Cards"), 0)
end)

test("SP parity: recruit twice and dequeue once give SP's tables", function()
	local net, hm, henv = session()
	click(hm, P.UNIT .. "_recruitable")
	click(hm, P.UNIT .. "_recruitable")
	net.deliver()
	click(hm, "QueuedLandUnit 0")
	net.deliver()
	local sm, senv = machine(nil, P.HOST, { multiplayer = false })
	click(sm, P.UNIT .. "_recruitable")
	click(sm, P.UNIT .. "_recruitable")
	click(sm, "QueuedLandUnit 0")
	eq(P.state(henv), P.state(senv))
end)

test("Without TWASE on every PC the clicks change nothing anywhere and send nothing", function()
	local net, hm, henv, cm_, cenv = session({ client = { no_twase = true } })
	local before = henv.DeepCopy(henv.POPULATION_REGIONS_MANPOWER)
	click(hm, P.UNIT .. "_recruitable")
	click(hm, "QueuedLandUnit 0")
	disband(hm)
	disband_lands({ hm, cm_ })
	hm.run_timers()
	eq(#net.queue, 0)
	net.deliver()
	eq(henv.POPULATION_REGIONS_MANPOWER, before)
	same_everywhere(hm, henv, cm_, cenv)
end)

test("Handlers act only for the sender's own characters and valid data", function()
	local net, hm, henv, cm_, cenv = session()
	local before = henv.DeepCopy(henv.POPULATION_REGIONS_MANPOWER)
	net.inject(P.CLIENT, PREFIX .. "pop_recruit|character=" .. P.HOST_GENERAL .. ",unit=" .. P.UNIT)
	net.inject(P.HOST, PREFIX .. "pop_recruit|character=" .. P.HOST_GENERAL .. ",unit=not_a_unit")
	net.inject(P.HOST, PREFIX .. "pop_recruit|character=999,unit=" .. P.UNIT)
	net.inject(P.HOST, PREFIX .. "pop_dequeue|character=" .. P.HOST_GENERAL .. ",index=1")
	net.inject(P.CLIENT, PREFIX .. "pop_replace|new=" .. P.CLIENT_GENERAL .. ",old=" .. P.HOST_GENERAL)
	net.inject(P.HOST, PREFIX .. "pop_replace|force=" .. FORCE .. ",new=" .. P.HOST_GENERAL .. ",old=" .. P.HOST_GENERAL)
	net.inject(P.HOST, PREFIX .. "pop_replace|force=999,new=" .. P.HOST_GENERAL .. ",old=5")
	local disband = "pop_disband|character=" .. P.HOST_GENERAL .. ",c1=0,c2=0,"
	net.inject(P.HOST, PREFIX .. disband .. "c3=-500,c4=0,c5=0,region=" .. P.REGIONS[1])
	net.inject(P.HOST, PREFIX .. disband .. "c3=1.5,c4=0,c5=0,region=" .. P.REGIONS[1])
	net.inject(P.HOST, PREFIX .. disband .. "c3=99999999,c4=0,c5=0,region=" .. P.REGIONS[1])
	net.inject(P.HOST, PREFIX .. disband .. "c3=10,c4=0,c5=0,region=att_reg_nowhere")
	net.inject(P.CLIENT, PREFIX .. disband .. "c3=10,c4=0,c5=0,region=" .. P.REGIONS[1])
	net.inject(P.HOST, PREFIX .. "pop_disband|c3=10,region=" .. P.REGIONS[1])
	net.deliver()
	eq(henv.POPULATION_REGIONS_MANPOWER, before)
	eq(henv.POPULATION_UNITS_IN_RECRUITMENT, {})
	same_everywhere(hm, henv, cm_, cenv)
	eq(errors(hm), {})
end)

test("MP_SEND_PROTOCOL is at least 9: the population actions changed what the handlers do", function()
	local net, hm, henv = session()
	ok(tonumber(henv.MP_SEND_PROTOCOL) >= 9, henv.MP_SEND_PROTOCOL)
end)
