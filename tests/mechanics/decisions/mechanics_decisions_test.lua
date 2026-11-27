-- DEC-1, DEC-UI-1..3 (blocker 1, phase 3): per-faction decisions in MP, a view-only Decisions panel
-- that shows the local faction's decisions, and the panel turned on in MP. SP unchanged.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local FACTIONS = { { name = "mk_fact_hungary", human = true }, { name = "mk_fact_france", human = true }, { name = "mk_fact_ai" } }

local function machine(opts)
	opts = opts or {}
	local m = Mock.new({ multiplayer = opts.multiplayer ~= false, local_faction = opts.local_faction or "mk_fact_hungary", factions = FACTIONS })
	local env = Scenario.load(m, { "mechanics/decisions/mechanics_decisions.lua" })
	local ui = { highlighted = 0, created = {} }
	env.highlight_component = function(name, on) if on then ui.highlighted = ui.highlighted + 1 end end
	env.UI_LOCALISATION = setmetatable({}, { __index = function(_, k) return k end })
	env.Get_DFN_Localisation = function(f) return f end
	-- A UI stub that records the components the panel creates (UI only, kept out of m.log).
	local component
	component = setmetatable({}, { __index = function(_, method)
		return function(_, name)
			if method == "CreateComponent" then table.insert(ui.created, name) end
			if method == "SetTooltipText" then ui.tooltip = name end
			if method == "Position" or method == "Bounds" then return 0, 0 end
			return component
		end
	end })
	env.UIComponent = function() return component end
	m.cm.ui_root = function() return component end
	return m, env, ui
end

local function keys_of(list)
	local out = {}
	for i = 1, #list do table.insert(out, { list[i][1], list[i][2], list[i][3] }) end
	return out
end

test("DEC-1 MP: two humans can hold the same decision, and enable/remove touch only the named faction's", function()
	local m, env = machine()
	env.Add_Decision("found_a_kingdom", "mk_fact_hungary", false, false)
	env.Add_Decision("found_a_kingdom", "mk_fact_france", false, false)
	env.Add_Decision("found_a_kingdom", "mk_fact_france", false, false) -- duplicate for the same faction: ignored
	env.Enable_Decision("found_a_kingdom", "mk_fact_france")
	eq(keys_of(env.AVAILABLE_DECISIONS), { { "found_a_kingdom", "mk_fact_hungary", false }, { "found_a_kingdom", "mk_fact_france", true } })
	env.Disable_Decision("found_a_kingdom", "mk_fact_france")
	env.Remove_Decision("found_a_kingdom", "mk_fact_hungary")
	eq(keys_of(env.AVAILABLE_DECISIONS), { { "found_a_kingdom", "mk_fact_france", false } })
end)

test("DEC-1 MP: priority decisions are per faction too", function()
	local m, env = machine()
	env.Add_Decision("restore_roman_empire", "mk_fact_hungary", false, true)
	env.Add_Decision("restore_roman_empire", "mk_fact_france", false, true)
	env.Enable_Decision("restore_roman_empire", "mk_fact_hungary")
	env.Remove_Decision("restore_roman_empire", "mk_fact_france")
	eq(keys_of(env.PRIORITY_DECISIONS), { { "restore_roman_empire", "mk_fact_hungary", true } })
end)

test("DEC-1 MP: the decision lists are identical on every machine, and no button flashes (1212 25.11.26 removed the flash)", function()
	local function run(local_faction)
		local m, env, ui = machine({ local_faction = local_faction })
		env.Add_Decision("found_a_kingdom", "mk_fact_hungary", false, false)
		env.Add_Decision("found_a_kingdom", "mk_fact_france", false, false)
		env.Enable_Decision("found_a_kingdom", "mk_fact_hungary")
		m.save()
		return m, ui
	end
	local m1, ui1 = run("mk_fact_hungary")
	local m2, ui2 = run("mk_fact_france")
	eq(m1.saved, m2.saved)
	eq(ui1.highlighted, 0)
	eq(ui2.highlighted, 0)
end)

test("DEC-1 SP: unchanged, decisions match on key alone, and the button no longer flashes", function()
	local m, env, ui = machine({ multiplayer = false })
	env.Add_Decision("found_a_kingdom", "mk_fact_hungary", false, false)
	env.Add_Decision("found_a_kingdom", "mk_fact_france", false, false)
	env.Enable_Decision("found_a_kingdom")
	eq(keys_of(env.AVAILABLE_DECISIONS), { { "found_a_kingdom", "mk_fact_hungary", true } })
	eq(ui.highlighted, 0)
	env.Remove_Decision("found_a_kingdom")
	eq(#env.AVAILABLE_DECISIONS, 0)
end)

test("DEC-1: saves keep their format (old saves load the same)", function()
	local m, env = machine()
	env.Add_Decision("found_a_kingdom", "mk_fact_hungary", true, false)
	env.Add_Decision("restore_roman_empire", "mk_fact_france", false, true)
	m.save()
	eq(m.saved.AVAILABLE_DECISIONS, "found_a_kingdom,mk_fact_hungary,true,;")
	eq(m.saved.PRIORITY_DECISIONS, "restore_roman_empire,mk_fact_france,false,;")
end)

local function register(env, calls)
	env.Register_Decision("found_a_kingdom", function() return "" end, {}, { map_name = "map", x = "100", y = "100", map_pips = {} },
		function(f) table.insert(calls, f) end)
end

local function click(m, name)
	m.fire("ComponentLClickUp", { string = name, component = "c" })
end

test("DEC-UI-1 MP: clicking a decision's accept button runs no callback (the choice is the turn-start dilemma)", function()
	local m, env = machine()
	local calls = {}
	register(env, calls)
	env.Add_Decision("found_a_kingdom", "mk_fact_hungary", true, false)
	env.Add_Decisions_Listeners()
	click(m, "button_decisions")
	click(m, "found_a_kingdom_Decision_Button")
	eq(calls, {})
	eq(keys_of(env.AVAILABLE_DECISIONS), { { "found_a_kingdom", "mk_fact_hungary", true } })
end)

test("DEC-UI-1 MP: the accept button's tooltip says the player will be asked at turn start", function()
	for _, key in ipairs({ "form_kingdom_poland", "restore_roman_empire" }) do
		local m, env, ui = machine()
		env.Add_Decisions_Listeners()
		env.DECISION_PANEL_OPEN = true
		m.fire("ComponentMouseOn", { string = key .. "_Decision_Button", component = "c" })
		ok(ui.tooltip and ui.tooltip:find("start of your turn"), key .. " tooltip: " .. tostring(ui.tooltip))
	end
end)

-- MPC-1: the tooltip reads the local faction's saved snooze (UI only; the same saved state on every machine).
test("MPC-1 MP: the accept button's tooltip shows a snooze's turn, or that the player chose never", function()
	local function tooltip(turn)
		local m, env, ui = machine()
		env.MP_CHOICE_NEVER = -1
		env.MP_Choice_Snoozed_Until = function(faction_name, dilemma_key)
			if faction_name == "mk_fact_hungary" and dilemma_key == "mpfix_form_kingdom_poland" then return turn end
		end
		env.Add_Decisions_Listeners()
		env.DECISION_PANEL_OPEN = true
		m.fire("ComponentMouseOn", { string = "form_kingdom_poland_Decision_Button", component = "c" })
		eq(m.log, {})
		return ui.tooltip
	end
	ok(tooltip(20):find("turn 20", 1, true), tooltip(20))
	ok(tooltip(-1):find("never", 1, true), tooltip(-1))
	ok(tooltip(nil):find("start of your turn", 1, true), tooltip(nil))
end)

-- DEC-UI-4: decisions that MP keeps automatic (rank-ups, the Roman Empire) are shown with their conditions, and the
-- accept button says they happen on their own.
test("DEC-UI-4 MP: the automatic decisions' accept button says they happen automatically", function()
	for _, key in ipairs({ "found_a_kingdom", "found_an_empire" }) do
		local m, env, ui = machine()
		env.Add_Decisions_Listeners()
		env.DECISION_PANEL_OPEN = true
		m.fire("ComponentMouseOn", { string = key .. "_Decision_Button", component = "c" })
		ok(ui.tooltip and ui.tooltip:find("automatically") and not ui.tooltip:find("start of your turn"), key .. " tooltip: " .. tostring(ui.tooltip))
	end
end)

test("DEC-UI-4 SP: unchanged, the automatic decisions' accept button offers to enact them", function()
	local m, env, ui = machine({ multiplayer = false })
	env.Add_Decisions_Listeners()
	env.DECISION_PANEL_OPEN = true
	m.fire("ComponentMouseOn", { string = "found_a_kingdom_Decision_Button", component = "c" })
	eq(ui.tooltip, "decision_enact_decision")
end)

test("DEC-UI-1 SP: unchanged, clicking runs the callback for the local faction", function()
	local m, env = machine({ multiplayer = false })
	local calls = {}
	register(env, calls)
	env.Add_Decision("found_a_kingdom", "mk_fact_hungary", true, false)
	env.Add_Decisions_Listeners()
	click(m, "button_decisions")
	click(m, "found_a_kingdom_Decision_Button")
	eq(calls, { "mk_fact_hungary" })
end)

test("DEC-UI-2 MP: the panel lists only the local faction's decisions", function()
	local m, env, ui = machine({ local_faction = "mk_fact_france" })
	register(env, {})
	env.Register_Decision("ask_pope_for_money", function() return "" end, nil, nil, function() end)
	env.Add_Decision("found_a_kingdom", "mk_fact_hungary", true, false)
	env.Add_Decision("ask_pope_for_money", "mk_fact_france", false, false)
	env.Add_Decisions_Listeners()
	ui.created = {}
	click(m, "button_decisions")
	local buttons = {}
	for _, name in ipairs(ui.created) do
		if name:find("_Decision_Button$") then table.insert(buttons, name) end
	end
	eq(buttons, { "ask_pope_for_money_Decision_Button" })
end)

test("DEC-UI-2 SP: unchanged, the panel lists every decision", function()
	local m, env, ui = machine({ multiplayer = false })
	register(env, {})
	env.Register_Decision("ask_pope_for_money", function() return "" end, nil, nil, function() end)
	env.Add_Decision("found_a_kingdom", "mk_fact_hungary", true, false)
	env.Add_Decision("ask_pope_for_money", "mk_fact_hungary", false, false)
	env.Add_Decisions_Listeners()
	ui.created = {}
	click(m, "button_decisions")
	local buttons = {}
	for _, name in ipairs(ui.created) do
		if name:find("_Decision_Button$") then table.insert(buttons, name) end
	end
	eq(buttons, { "found_a_kingdom_Decision_Button", "ask_pope_for_money_Decision_Button" })
end)

test("DEC-UI-2 MP: another human's turn end does not close the local player's panel", function()
	local m, env = machine({ local_faction = "mk_fact_hungary" })
	env.Add_Decisions_Listeners()
	env.DECISION_PANEL_OPEN = true
	local france = m.cm:model():world():faction_by_key("mk_fact_france")
	m.fire("FactionTurnEnd", { faction = function() return france end })
	eq(env.DECISION_PANEL_OPEN, true)
	local hungary = m.cm:model():world():faction_by_key("mk_fact_hungary")
	m.fire("FactionTurnEnd", { faction = function() return hungary end })
	eq(env.DECISION_PANEL_OPEN, false)
end)

-- mechanics/main.lua with every mechanic stubbed: which Add_*_Listeners run.
local MECHANIC_FILES = {
	"mechanics/mechanics_lists", "mechanics/mechanics_agent_skills", "mechanics/mechanics_annex_vassals", "mechanics/mechanics_buffer_states",
	"mechanics/mechanics_dynamic_faction_names", "mechanics/mechanics_plague", "mechanics/mechanics_region_trading",
	"mechanics/mechanics_settle_upkeep", "mechanics/mechanics_silk_road", "mechanics/mechanics_war_weariness",
	"mechanics/islam/mechanics_islam", "mechanics/pope/mechanics_pope", "mechanics/decisions/mechanics_decisions",
	"mechanics/hre/mechanics_hre", "mechanics/population/mechanics_population",
}
local LISTENERS = { "Agent_Skills", "Annex_Vassals", "Buffer_States", "Decisions", "Dynamic_Faction_Names", "HRE", "Islamic", "Plague",
	"Pope", "Population", "Region_Trading", "Settle_Upkeep", "Silk_Road", "War_Weariness" }

local function initialized(multiplayer)
	local m = Mock.new({ multiplayer = multiplayer, factions = FACTIONS })
	local called = {}
	local modules = {}
	for _, file in ipairs(MECHANIC_FILES) do
		modules[file] = function(env)
			for _, name in ipairs(LISTENERS) do
				env["Add_" .. name .. "_Listeners"] = function() table.insert(called, name) end
			end
		end
	end
	local env = Scenario.load(m, { "mechanics/main.lua" }, { modules = modules })
	env.Mechanic_Initializer()
	return called
end

test("DEC-UI-3, ANNEX-1, BUFF, Population slice B, RT, AGS-1: MP turns the Decisions panel, Annex Vassals, Buffer States, Population, Region Trading and agent skills on, SP is unchanged", function()
	eq(initialized(true), { "Agent_Skills", "Annex_Vassals", "Buffer_States", "Decisions", "Dynamic_Faction_Names", "HRE", "Islamic", "Plague", "Pope", "Population",
		"Region_Trading", "Settle_Upkeep", "Silk_Road", "War_Weariness" })
	eq(initialized(false), { "Agent_Skills", "Annex_Vassals", "Buffer_States", "Decisions", "Dynamic_Faction_Names", "HRE", "Islamic", "Plague",
		"Pope", "Population", "Region_Trading", "Settle_Upkeep", "Silk_Road", "War_Weariness" })
end)

test("DEC-UI MP: one player using the panel (open, map, hover, accept, turn end) changes nothing the other machine lacks", function()
	local function run(uses_panel)
		local m, env = machine({ local_faction = "mk_fact_hungary" })
		register(env, {})
		env.Add_Decision("found_a_kingdom", "mk_fact_hungary", true, false)
		env.Add_Decisions_Listeners()
		if uses_panel then
			click(m, "button_decisions")
			click(m, "found_a_kingdom_Decision_Map_Button")
			m.fire("ComponentMouseOn", { string = "found_a_kingdom_Decision_Button", component = "c" })
			click(m, "found_a_kingdom_Decision_Button")
			click(m, "map_accept")
			click(m, "root")
		end
		local hungary = m.cm:model():world():faction_by_key("mk_fact_hungary")
		m.fire("FactionTurnEnd", { faction = function() return hungary end })
		m.save()
		return m
	end
	local a, b = run(true), run(false)
	eq_log(a.log, b.log)
	eq_log(a.draws, b.draws)
	eq(a.saved, b.saved)
end)

test("DEC-UI MP: an entry with no registered decision is skipped by the panel, not an error", function()
	local m, env, ui = machine()
	env.Add_Decision("unregistered_decision", "mk_fact_hungary", true, false)
	env.Add_Decisions_Listeners()
	click(m, "button_decisions")
	m.fire("PanelOpenedCampaign", {})
	for _, name in ipairs(ui.created) do ok(not name:find("unregistered"), "listed " .. name) end
end)
