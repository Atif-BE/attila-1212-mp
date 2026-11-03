-- Population slice B (notes/mechanics/population/MP_PLAN.md): Population runs in MP, its model gives the same result on
-- every machine, and in MP a recruit, dequeue, disband or general-replacement click changes no state (POPUI-1..4)
-- until TWASE carries it (slice C). SP's clicks are unchanged.

local P = require("lib/population_machine")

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

local function setup(opts)
	local m, env = P.machine(opts)
	local tooltip = { text = "" }
	env.UIComponent = function() return ui(tooltip) end
	env.Add_Population_Listeners()
	env.LAST_CHARACTER_SELECTED = env.cm:model():character_for_command_queue_index(P.HOST_GENERAL)
	env.Check_Last_Character_Force()
	m.log = {}
	return m, env, tooltip
end

local function click(m, name) m.fire("ComponentLClickUp", { string = name, component = {} }) end

-- Recruit two units, hover and dequeue the first, disband, replace the general: every click Population reacts to.
local function use_clicks(m, env, tooltip)
	click(m, P.UNIT .. "_recruitable")
	click(m, P.UNIT .. "_recruitable")
	m.fire("ComponentMouseOn", { string = "QueuedLandUnit 0", component = {} })
	click(m, "QueuedLandUnit 0")
	click(m, "button_disband")
	tooltip.text = "Accept"
	click(m, "button_tick")
	tooltip.text = ""
	m.run_timers()
	click(m, "button_replace_general")
	env.LAST_CHARACTER_SELECTED = env.cm:model():character_for_command_queue_index(P.CLIENT_GENERAL)
	click(m, "button_accept_general")
	m.run_timers()
end

-- Timers and 1212's UnitDisbanded event stay on the clicking PC: UI, not model state.
local function model_log(log)
	local out = {}
	for _, e in ipairs(log) do
		if e[1] ~= "add_time_trigger" and not (e[1] == "trigger_event" and e[2] == "UnitDisbanded") then table.insert(out, e) end
	end
	return out
end

local function faction_context(env, key)
	local faction = env.cm:model():world():faction_by_key(key)
	return { faction = function() return faction end }
end

local function character_context(env, cqi)
	local character = env.cm:model():character_for_command_queue_index(cqi)
	return { character = function() return character end }
end

test("POPUI-1..4 MP: a player's recruit, dequeue, disband and replace clicks change nothing the other machine lacks", function()
	local am, aenv, atip = setup({})
	local bm, benv = setup({ local_faction = P.CLIENT })
	use_clicks(am, aenv, atip)
	eq(model_log(am.log), {})
	eq_log(model_log(am.log), bm.log)
	eq(P.state(aenv), P.state(benv))
	am.save()
	bm.save()
	eq(am.saved, bm.saved)
end)

test("POPUI-2 MP: hovering a queued unit with no recruitment entry raises no error", function()
	local m = setup({})
	m.fire("ComponentMouseOn", { string = "QueuedLandUnit 0", component = {} })
	click(m, "QueuedLandUnit 0")
	eq(model_log(m.log), {})
end)

test("SP: the clicks spend and refund manpower exactly as in 1212", function()
	local om, oenv, otip = setup({ multiplayer = false, original = true })
	local m, env, tip = setup({ multiplayer = false })
	local function run(mm, e, t)
		click(mm, P.UNIT .. "_recruitable")
		click(mm, P.UNIT .. "_recruitable")
		click(mm, "QueuedLandUnit 0")
		click(mm, "button_disband")
		t.text = "Accept"
		click(mm, "button_tick")
		t.text = ""
		mm.run_timers()
		click(mm, "button_replace_general")
		e.LAST_CHARACTER_SELECTED = e.cm:model():character_for_command_queue_index(P.CLIENT_GENERAL)
		click(mm, "button_accept_general")
		mm.run_timers()
	end
	run(om, oenv, otip)
	run(m, env, tip)
	eq_log(m.log, om.log)
	eq(P.state(env), P.state(oenv))
	ok(env.POPULATION_REGIONS_MANPOWER[P.REGIONS[1]][3] ~= 3375, "SP really spent and refunded")
end)

test("MP: a stretch of turns with growth, raiding, a siege, research, a resettle and training is the same on every machine", function()
	local function run(local_faction)
		local m, env = setup({ local_faction = local_faction, techs = { P.TECH_A } })
		local start = env.DeepCopy(env.POPULATION_REGIONS_POPULATIONS)
		for _, key in ipairs({ P.HOST, P.CLIENT, P.AI }) do
			m.fire("FactionTurnStart", faction_context(env, key))
			for _, cqi in ipairs({ P.HOST_GENERAL, P.CLIENT_GENERAL }) do
				m.fire("CharacterTurnStart", character_context(env, cqi))
			end
			m.fire("CharacterTurnEnd", character_context(env, P.HOST_GENERAL))
			m.fire("FactionTurnEnd", faction_context(env, key))
		end
		local host_force = env.cm:model():character_for_command_queue_index(P.HOST_GENERAL):military_force()
		m.fire("ForceAdoptsStance", { military_force = function() return host_force end, stance_adopted = function() return 3 end })
		local besieged = env.cm:model():world():region_manager():region_by_key(P.REGIONS[3])
		m.fire("CharacterBesiegesSettlement", { region = function() return besieged end })
		m.fire("ResearchCompleted", faction_context(env, P.CLIENT))
		m.fire("RegionResettled", { region = function() return besieged end })
		m.fire("CharacterEntersGarrison", character_context(env, P.CLIENT_GENERAL))
		local general = env.cm:model():character_for_command_queue_index(P.HOST_GENERAL)
		local unit = { faction = function() return general:faction() end, force_commander = function() return general end,
			unit_key = function() return P.UNIT end }
		m.fire("UnitTrained", { unit = function() return unit end })
		m.set_turn(3)
		m.fire("FactionTurnStart", faction_context(env, P.HOST))
		m.save()
		return m, env, start
	end
	local hm, henv, start = run(P.HOST)
	local cm_, cenv = run(P.CLIENT)
	eq_log(cm_.log, hm.log)
	eq(cm_.draws, hm.draws)
	eq(P.state(cenv), P.state(henv))
	eq(cm_.saved, hm.saved)
	ok(henv.POPULATION_REGIONS_POPULATIONS[P.REGIONS[1]][3] ~= start[P.REGIONS[1]][3], "population grew")
	ok(henv.POPULATION_REGIONS_CHARACTERS_RAIDING[tostring(P.HOST_GENERAL)] ~= nil, "the raid was recorded")
end)

test("SP: a disband that removes a unit refunds exactly as in 1212", function()
	local function run(original)
		local m, env, tip = setup({ multiplayer = false, original = original })
		click(m, "button_disband")
		tip.text = "Accept"
		click(m, "button_tick")
		tip.text = ""
		table.remove(m.factions[1].forces[1].unit_details, 3)
		m.run_timers()
		return m, env
	end
	local om, oenv = run(true)
	local m, env = run(false)
	eq_log(m.log, om.log)
	eq(P.state(env), P.state(oenv))
	ok(env.POPULATION_REGIONS_MANPOWER[P.REGIONS[1]][3] > 3375, "SP refunded")
end)
