-- Test-trigger pack (src-testtrigger): forces what is still unseen in game into an 8-turn test campaign.
-- A scenario leaves the pack once its result is recorded in notes/STATUS.md.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local DILEMMA = "mk_dilemma_story_england_war_with_france"
local LONDON = "att_reg_britannia_superior_londinium"
local POLISH = { "att_reg_gothiscandza_ascaucalis", "att_reg_gothiscandza_gothiscandza", "att_reg_hercynia_budorgis", "att_reg_transcarpathia_belz" }

local WORLD = {
	{ name = "mk_fact_france", human = true, religion = "att_rel_chr_catholic" },
	{ name = "mk_fact_hungary", human = true, religion = "att_rel_chr_catholic" },
	{ name = "mk_fact_england", religion = "att_rel_chr_catholic", regions = { LONDON, "r_york" }, governors = { [LONDON] = 55 } },
	{ name = "mk_fact_scotland", religion = "att_rel_chr_catholic", regions = { "r_sco" } },
	{ name = "mk_fact_portugal", religion = "att_rel_chr_catholic", regions = { "r_por" }, leader_cqi = 71 },
	{ name = "mk_fact_sweden", religion = "att_rel_chr_catholic", regions = { "r_swe" }, leader_cqi = 81 },
}

local function machine(turn, opts)
	opts = opts or {}
	local multiplayer = opts.multiplayer ~= false
	local m = Mock.new({ multiplayer = multiplayer, turn = turn, local_faction = opts.local_faction, factions = opts.world or WORLD,
		missing_factions = opts.missing_factions })
	local env = Scenario.load(m, { "mk1212_mp_testtrigger.lua" })
	if opts.active ~= false then env.MK1212_TESTTRIGGER_ACTIVE = true end -- a test campaign that had the pack from turn 1
	if opts.saved then m.saved = opts.saved m.load() end
	env.MK1212_MP_TRACER_NOTE = function(...) table.insert(m.log, { "MK1212_MP_TRACER_NOTE", ... }) end
	env.Transfer_Region_To_Faction = function(region, faction) table.insert(m.log, { "Transfer_Region_To_Faction", region, faction, env.FACTION_TURN }) end
	return m, env
end

local function turn_start(m, key)
	local f = m.cm:model():world():faction_by_key(key)
	m.fire("FactionTurnStart", { faction = function() return f end })
end

local function turn_end(m, key)
	local f = m.cm:model():world():faction_by_key(key)
	m.fire("FactionTurnEnd", { faction = function() return f end })
end

-- Game state calls: not the tracer notes, and not q15's chat poll, a local timer.
local function state_calls(m)
	local calls = {}
	for _, e in ipairs(m.log) do
		if e[1] ~= "MK1212_MP_TRACER_NOTE" and not (e[1] == "add_time_trigger" and e[2] == "MK1212_TT_Q15_Poll") then table.insert(calls, e) end
	end
	return calls
end

local function has_note(m, ...)
	local want = { ... }
	for _, e in ipairs(m.log) do
		if e[1] == "MK1212_MP_TRACER_NOTE" and e[2] == "scenario" then
			local match = true
			for i = 1, #want do
				if e[2 + i] ~= want[i] then match = false end
			end
			if match then return true end
		end
	end
	return false
end

-- Every turn of the test campaign, all three human moments included.
local function play(m, turn)
	m.set_turn(turn)
	for _, key in ipairs({ "mk_fact_france", "mk_fact_hungary", "mk_fact_portugal", "mk_fact_sweden" }) do
		turn_start(m, key)
		turn_end(m, key)
	end
end

-- Safety and scope
test("added to an existing campaign (no turn 1 with the pack), it does nothing", function()
	local m, env = machine(3, { active = false })
	env.NEXT_CRUSADE_START_TURN = 11
	play(m, 3)
	eq_log(m.log, {})
	eq(env.NEXT_CRUSADE_START_TURN, 11)
end)

test("a campaign started with the pack stays active across a save and load", function()
	local m, env = machine(1, { active = false })
	turn_start(m, "mk_fact_france")
	eq(env.MK1212_TESTTRIGGER_ACTIVE, true)
	m.save()
	local m2, env2 = machine(3, { active = false, saved = m.saved })
	eq(env2.MK1212_TESTTRIGGER_ACTIVE, true)
	turn_start(m2, "mk_fact_france")
	ok(has_note(m2, "com6_transfer", "begin"), "the saved campaign is not active")
end)

test("the pack leaves the answered scenarios out: nothing happens on turn 1, and the Mongol turns stay 1212's", function()
	local m, env = machine(1)
	env.MONGOL_PRECURSOR_INCIDENT_TURN = 10
	env.MONGOL_INVASION_TURN = 15
	play(m, 1)
	eq_log(state_calls(m), {})
	eq({ env.MONGOL_PRECURSOR_INCIDENT_TURN, env.MONGOL_INVASION_TURN }, { 10, 15 })
end)

test("the answered Q11 kills and the Pope's moved date are gone: turns 5, 7 and 9 force nothing", function()
	local m, env = machine(5)
	env.POPE_LIST = { { year = 1198 }, { year = 1216.5 } }
	for _, turn in ipairs({ 5, 7, 9 }) do play(m, turn) end
	eq_log(state_calls(m), {})
	eq(env.POPE_LIST[2].year, 1216.5)
end)

test("no scenario runs after turn 8, and each runs once", function()
	local m = machine(1, { world = {
		WORLD[1], WORLD[2], WORLD[3], WORLD[4], WORLD[5], WORLD[6],
		{ name = "mk_fact_lesserpoland" },
		{ name = "mk_fact_separatists_cumans" },
	} })
	for turn = 1, 8 do play(m, turn) end
	local before = #m.log
	for turn = 9, 12 do play(m, turn) end
	eq(#m.log, before)
end)

test("scenarios do not raise when the tracer is not installed", function()
	local m, env = machine(3)
	env.MK1212_MP_TRACER_NOTE = nil
	turn_start(m, "mk_fact_france")
end)

test("the scenarios give the same log and draws on both machines", function()
	local function run(local_faction)
		local m = machine(1, { local_faction = local_faction })
		for turn = 1, 8 do play(m, turn) end
		return m
	end
	local a, b = run("mk_fact_france"), run("mk_fact_hungary")
	eq_log(a.log, b.log)
	eq_log(a.draws, b.draws)
end)

-- Moved dates
test("turn 1: the Fifth Crusade's message and start move to turns 2 and 3", function()
	local m, env = machine(1)
	env.CURRENT_CRUSADE = 4
	env.NEXT_CRUSADE_MESSAGE_TURN = 7
	env.NEXT_CRUSADE_START_TURN = 11
	turn_start(m, "mk_fact_portugal")
	eq({ env.NEXT_CRUSADE_MESSAGE_TURN, env.NEXT_CRUSADE_START_TURN }, { 2, 3 })
end)

test("the crusade schedule is not touched once the first turn has passed", function()
	local m, env = machine(2)
	env.CURRENT_CRUSADE = 4
	env.NEXT_CRUSADE_MESSAGE_TURN = -1
	env.NEXT_CRUSADE_START_TURN = 40
	turn_start(m, "mk_fact_france")
	eq({ env.NEXT_CRUSADE_MESSAGE_TURN, env.NEXT_CRUSADE_START_TURN }, { -1, 40 })
end)

-- Turn 2, kpol2_regions (MPC-1: the four-choice decision dilemma)
local function poland_machine(human, regions)
	local m = machine(2, { world = {
		{ name = "mk_fact_france", human = true },
		{ name = "mk_fact_lesserpoland", human = human, regions = regions or { POLISH[4] } },
		{ name = "mk_fact_greaterpoland", regions = { POLISH[1], POLISH[2], POLISH[3] } },
	} })
	return m
end

test("turn 2: a human Lesser Poland is given the Polish regions it lacks, with FACTION_TURN set to the human", function()
	local m = poland_machine(true)
	turn_start(m, "mk_fact_france")
	eq_log(state_calls(m), {
		{ "Transfer_Region_To_Faction", POLISH[1], "mk_fact_lesserpoland", "mk_fact_france" },
		{ "Transfer_Region_To_Faction", POLISH[2], "mk_fact_lesserpoland", "mk_fact_france" },
		{ "Transfer_Region_To_Faction", POLISH[3], "mk_fact_lesserpoland", "mk_fact_france" },
	})
end)

test("turn 2: skipped when Lesser Poland is AI", function()
	local m = poland_machine(false)
	turn_start(m, "mk_fact_france")
	eq_log(state_calls(m), {})
	ok(has_note(m, "kpol2_regions", "skipped", "lesser_poland_not_human"), "no skip note")
end)

-- Turn 3, com6_transfer
test("turn 3 (COM-6): London goes to the first AI candidate through Transfer_Region_To_Faction, once", function()
	local m = machine(3)
	turn_start(m, "mk_fact_france")
	turn_start(m, "mk_fact_hungary")
	eq_log(state_calls(m), { { "Transfer_Region_To_Faction", LONDON, "mk_fact_scotland", nil } })
	ok(has_note(m, "com6_transfer", "begin"), "no begin note")
	ok(has_note(m, "com6_transfer", "done"), "no done note")
end)

test("turn 3 (COM-6): a region that is its owner's only region is not used, and London needs a governor", function()
	local m = machine(3, { world = {
		{ name = "mk_fact_france", human = true },
		{ name = "mk_fact_epirus", regions = { "r_dyrrhachium" }, governors = { r_dyrrhachium = 230 } },
		{ name = "mk_fact_england", regions = { LONDON, "r_york" }, governors = { r_york = 56 } },
		{ name = "mk_fact_scotland", regions = { "r_sco" } },
	} })
	turn_start(m, "mk_fact_france")
	eq_log(state_calls(m), { { "Transfer_Region_To_Faction", "r_york", "mk_fact_scotland", nil } })
end)

-- Turns 3-4, ANNEX-1
local ANNEX_WORLD = {
	{ name = "mk_fact_france", human = true },
	{ name = "mk_fact_hungary", human = true },
	{ name = "mk_fact_serbia", regions = { "r_ser" } },
	{ name = "mk_fact_bulgaria", regions = { "r_bul" } },
}

-- The real tracking: it checks a master's vassals at the master's turn start and end, and listens after this pack.
local function annex_tracking_machine(saved)
	local world = {
		{ name = "mk_fact_france", human = true, regions = { "r_fra" }, wars = { "mk_fact_serbia" } },
		{ name = "mk_fact_hungary", human = true, regions = { "r_hun" }, wars = { "mk_fact_bulgaria" } },
		{ name = "mk_fact_serbia", regions = { "r_ser" }, wars = { "mk_fact_france" } },
		{ name = "mk_fact_bulgaria", regions = { "r_bul" }, wars = { "mk_fact_hungary" } },
		{ name = "mk_fact_sweden", regions = { "r_swe" } },
	}
	local m = Mock.new({ multiplayer = true, new_game = true, turn = 3, factions = world })
	local env = Scenario.load(m, { "mk1212_mp_testtrigger.lua", "common/mk1212_common.lua", "common/mk1212_vassal_tracking.lua" })
	env.MK1212_TESTTRIGGER_ACTIVE = true
	env.FACTIONS_TO_FACTIONS_VASSALIZED_START = {}
	env.FACTIONS_VASSALIZED_DELAYS = {}
	env.Get_Vassal_Currently_Annexing = function() return nil end
	env.Transfer_Region_To_Faction = function() end
	env.Add_MK1212_Vassal_Tracking_Listeners()
	if saved then m.saved = saved m.load() end
	return m, env
end

local function vassal_calls(m)
	local out = {}
	for _, e in ipairs(m.log) do
		if e[1] == "force_make_vassal" then table.insert(out, e) end
	end
	return out
end

test("turn 3 (ANNEX-1): each human gets one AI vassal at the first human turn start, once", function()
	local m = annex_tracking_machine()
	turn_start(m, "mk_fact_sweden")
	eq(vassal_calls(m), {})
	turn_start(m, "mk_fact_france")
	turn_start(m, "mk_fact_hungary")
	eq(vassal_calls(m), {
		{ "force_make_vassal", "mk_fact_france", "mk_fact_serbia" },
		{ "force_make_vassal", "mk_fact_hungary", "mk_fact_bulgaria" },
	})
end)

test("turn 3 (ANNEX-1): the vassals are recorded at the next AI turn, so 1212's check of the master's own turn cannot drop them", function()
	local m, env = annex_tracking_machine()
	turn_start(m, "mk_fact_france")
	turn_end(m, "mk_fact_france") -- the force has not landed: still at war
	eq(env.FACTIONS_TO_FACTIONS_VASSALIZED.mk_fact_france, {})
	m.set_war("mk_fact_france", "mk_fact_serbia", false)
	m.set_war("mk_fact_serbia", "mk_fact_france", false)
	m.set_war("mk_fact_hungary", "mk_fact_bulgaria", false)
	m.set_war("mk_fact_bulgaria", "mk_fact_hungary", false)
	turn_start(m, "mk_fact_sweden")
	turn_start(m, "mk_fact_hungary")
	m.set_turn(4)
	turn_start(m, "mk_fact_france")
	eq(env.FACTIONS_TO_FACTIONS_VASSALIZED.mk_fact_france, { "mk_fact_serbia" })
	eq(env.FACTIONS_TO_FACTIONS_VASSALIZED.mk_fact_hungary, { "mk_fact_bulgaria" })
end)

test("turn 3 (ANNEX-1): a vassal forced before a save is still recorded after the load", function()
	local m = annex_tracking_machine()
	turn_start(m, "mk_fact_france")
	m.save()
	local m2, env2 = annex_tracking_machine(m.saved)
	turn_start(m2, "mk_fact_sweden")
	eq(env2.FACTIONS_TO_FACTIONS_VASSALIZED.mk_fact_france, { "mk_fact_serbia" })
	eq(vassal_calls(m2), {})
end)

test("turn 4 (ANNEX-1): the record runs at an AI turn start before the first human, if turn 3 had no AI turn after the humans'", function()
	local m, env = annex_tracking_machine()
	turn_start(m, "mk_fact_france")
	m.set_war("mk_fact_france", "mk_fact_serbia", false)
	m.set_war("mk_fact_serbia", "mk_fact_france", false)
	m.set_turn(4)
	turn_start(m, "mk_fact_sweden")
	eq(env.FACTIONS_TO_FACTIONS_VASSALIZED.mk_fact_france, { "mk_fact_serbia" })
end)

test("turn 4 (ANNEX-1): a tracked vassal of a human is made ready to annex; an untracked one is noted", function()
	local m, env = machine(4, { world = ANNEX_WORLD })
	env.FACTIONS_TO_FACTIONS_VASSALIZED = { mk_fact_france = { "mk_fact_serbia" } }
	env.FACTIONS_VASSALIZED_DELAYS = { mk_fact_serbia = 20 }
	turn_start(m, "mk_fact_france")
	eq(env.FACTIONS_VASSALIZED_DELAYS, { mk_fact_serbia = 0 })
	ok(has_note(m, "annex1_ready", "master=mk_fact_france", "vassal=mk_fact_serbia"), "no ready note")
	ok(has_note(m, "annex1_ready", "skipped", "no_tracked_vassal=mk_fact_hungary"), "no note for the untracked vassal")
	eq_log(state_calls(m), {})
end)

-- Turn 6, stop1_separatist_region (STOP-1)
local STOP1_WORLD = {
	{ name = "mk_fact_france", human = true, regions = { "r_paris" }, governors = { r_paris = 54 } },
	{ name = "mk_fact_hungary", human = true },
	{ name = "mk_fact_serbia", regions = { "r_serbia" }, governors = { r_serbia = 53 } }, -- may be a human's annex1_vassal
	{ name = "mk_fact_england", regions = { LONDON, "r_york" }, governors = { [LONDON] = 55 } },
	{ name = "mk_fact_wales", regions = { "r_wales" }, governors = { r_wales = 56 } },
	{ name = "mk_fact_gwent", regions = { "r_gwent" } },
	{ name = "mk_fact_separatists_cumans" },
}

test("turn 6 in MP: an AI faction's last governed region, not a human's vassal, goes to the separatist Cumans at the first human turn start, once", function()
	local m, env = machine(6, { world = STOP1_WORLD })
	env.FACTIONS_TO_FACTIONS_VASSALIZED = { mk_fact_france = { "mk_fact_serbia" } }
	turn_start(m, "mk_fact_england")
	eq_log(state_calls(m), {})
	turn_start(m, "mk_fact_france")
	turn_start(m, "mk_fact_hungary")
	eq_log(state_calls(m), { { "transfer_region_to_faction", "r_wales", "mk_fact_separatists_cumans" } })
	ok(has_note(m, "stop1_separatist_region", "region=r_wales", "from=mk_fact_wales", "kept_faction_region=false"), "no note")
end)

-- Session 2026-10-31: 1212's vassal lists name a key that is not in the world, and is_human on its null interface
-- errored, so the turn 6 scenario never ran.
test("turn 6 in MP: a vassal-list key that is not in the world does not stop the scenario", function()
	local m, env = machine(6, { world = STOP1_WORLD, missing_factions = { "mk_fact_gone" } })
	env.FACTIONS_TO_FACTIONS_VASSALIZED = { mk_fact_gone = { "mk_fact_wales" }, mk_fact_france = { "mk_fact_serbia" } }
	turn_start(m, "mk_fact_france")
	ok(not has_note(m, "stop1_separatist_region", "error"), "the scenario errored")
	eq_log(state_calls(m), { { "transfer_region_to_faction", "r_wales", "mk_fact_separatists_cumans" } })
end)

test("turn 4 (ANNEX-1): a tracked vassal that is not in the world is passed over", function()
	local m, env = machine(4, { world = ANNEX_WORLD, missing_factions = { "mk_fact_gone" } })
	env.FACTIONS_TO_FACTIONS_VASSALIZED = { mk_fact_france = { "mk_fact_gone", "mk_fact_serbia" } }
	env.FACTIONS_VASSALIZED_DELAYS = { mk_fact_serbia = 20 }
	turn_start(m, "mk_fact_france")
	ok(not has_note(m, "annex1_ready", "error"), "the scenario errored")
	eq(env.FACTIONS_VASSALIZED_DELAYS, { mk_fact_serbia = 0 })
end)

test("turn 6 in MP: with no such last region it uses one whose owner keeps another, and says so", function()
	local m = machine(6, { world = { STOP1_WORLD[1], STOP1_WORLD[2], STOP1_WORLD[4], STOP1_WORLD[6], STOP1_WORLD[7] } })
	turn_start(m, "mk_fact_france")
	eq_log(state_calls(m), { { "transfer_region_to_faction", LONDON, "mk_fact_separatists_cumans" } })
	ok(has_note(m, "stop1_separatist_region", "region=" .. LONDON, "from=mk_fact_england", "kept_faction_region=true"), "no note")
end)

test("turn 6 in SP: nothing is transferred", function()
	local m = machine(6, { multiplayer = false, world = STOP1_WORLD })
	turn_start(m, "mk_fact_france")
	eq_log(state_calls(m), {})
end)

-- Turn 8, u1_click_dilemma (MP only, Blocker 1): clicking the objectives button issues a dilemma to the clicking
-- player's faction, on the clicking PC only. The logs show whether the dilemma and its choice reach the other PC.
local function click(m, component)
	m.fire("ComponentLClickUp", { string = component })
end

test("turn 8 in MP: the first objectives-button click issues the dilemma to the clicker's faction", function()
	local m = machine(8, { local_faction = "mk_fact_hungary" })
	click(m, "button_end_turn")
	click(m, "button_missions")
	click(m, "button_missions")
	eq_log(state_calls(m), { { "trigger_dilemma", "mk_fact_hungary", DILEMMA } })
	ok(has_note(m, "u1_click_dilemma", "clicked_by=mk_fact_hungary"), "no click note")
end)

test("the click issues no dilemma on turn 9, in SP, or in a campaign without the pack from turn 1", function()
	for _, turn in ipairs({ 9 }) do
		local m = machine(turn, { local_faction = "mk_fact_hungary" })
		click(m, "button_missions")
		eq_log(state_calls(m), {})
	end
	local sp = machine(8, { multiplayer = false, local_faction = "mk_fact_france" })
	click(sp, "button_missions")
	eq_log(state_calls(sp), {})
	local other = machine(8, { active = false, local_faction = "mk_fact_hungary" })
	click(other, "button_missions")
	eq_log(state_calls(other), {})
end)

test("turn 8 issues no dilemma without a click", function()
	local m = machine(8)
	play(m, 8)
	eq_log(state_calls(m), {})
end)

-- Turns 1-7, q15_relay (Blocker 1): an objectives click types a request into the MP chat; every PC reads the chat and
-- sends a queued create_force for each new request; at ScriptedForceCreated every PC queues the marker army's kill.
local Q14_WORLD = {
	{ name = "mk_fact_france", human = true, regions = { "r_paris" },
		forces = { { cqi = 11, x = 5, y = 6, unit_details = { { key = "mk_fre_spearmen", strength = 100 } } },
			{ cqi = 14, x = 5, y = 9, unit_details = { { key = "mk_fre_bodyguard", strength = 100 }, { key = "att_rom_cohors", strength = 100 }, { key = "mk_fre_spearmen", strength = 100 } } },
			{ cqi = 12, x = 5, y = 7, unit_details = { { key = "mk_fre_bodyguard", strength = 100 }, { key = "att_rom_cohors", strength = 100 } } },
			{ cqi = 13, x = 5, y = 8, unit_details = { { key = "att_rom_cohors", strength = 100 } } } } },
	{ name = "mk_fact_hungary", human = true, regions = { "r_buda" } },
	{ name = "mk_fact_denmark", human = true },
	{ name = "mk_fact_portugal", regions = { "r_por" } },
}

local function chat_ui(m, env, opts)
	opts = opts or {}
	local calls = {}
	local function uic(id, children, text)
		local c = { id = id, children = children or {}, text = text or "" }
		function c:Id() return self.id end
		function c:Visible() return true end
		function c:GetStateText() return self.text end
		function c:SetStateText(t) table.insert(calls, { "SetStateText", self.id, t }) self.text = t end
		function c:ChildCount() return #self.children end
		function c:Find(i)
			if type(i) == "number" then return self.children[i + 1] end
			for _, child in ipairs(self.children) do
				if child.id == i then return child end
				local found = child:Find(i)
				if found then return found end
			end
			return false
		end
		function c:SimulateClick() table.insert(calls, { "SimulateClick", self.id }) end
		return c
	end
	local list = uic("chat_listview", {})
	local chat = uic("multiplayer_chat", { uic("chat_input_box"), uic(opts.no_button and "button_other" or "button_send_chat"), list })
	local root = { Find = function(_, name)
		if opts.no_chat then return nil end
		if name == "multiplayer_chat" then return chat end
		return chat:Find(name)
	end }
	env.UIComponent = function(address) return address end
	m.cm.ui_root = function() return root end
	local function add_line(text) table.insert(list.children, uic("line_" .. (#list.children + 1), {}, text)) end
	return calls, add_line
end

local function poll(m)
	m.fire("TimeTrigger", { string = "MK1212_TT_Q15_Poll" })
end

local function sends(m)
	local out = {}
	for _, e in ipairs(state_calls(m)) do
		if e[1] == "create_force" or e[1] == "kill_character" then
			table.insert(out, { e[1], e[2], e[3], e[4], e[5], e[6], e[7], e[8] })
		end
	end
	return out
end

test("Q15 A: an objectives click on turns 1-7 types the PC's request into the MP chat and presses send", function()
	local m, env = machine(1, { local_faction = "mk_fact_france", world = Q14_WORLD })
	local calls = chat_ui(m, env)
	click(m, "button_end_turn")
	click(m, "button_missions")
	click(m, "button_missions")
	eq(calls, {
		{ "SimulateClick", "chat_input_box" }, { "SetStateText", "chat_input_box", "#mpfix_q15 mk_fact_france 1" }, { "SimulateClick", "button_send_chat" },
		{ "SimulateClick", "chat_input_box" }, { "SetStateText", "chat_input_box", "#mpfix_q15 mk_fact_france 2" }, { "SimulateClick", "button_send_chat" },
	})
	eq_log(state_calls(m), {})
	ok(has_note(m, "q15_relay", "request", "text=#mpfix_q15 mk_fact_france 1", "send_button=true"), "no request note")
	ok(has_note(m, "q15_relay", "chat"), "no chat layout note")
end)

test("Q15 A: with no chat it sends its own spawn directly, so B can still be tested; no send button is noted; nothing on turn 8, or without the pack", function()
	local m, env = machine(1, { local_faction = "mk_fact_france", world = Q14_WORLD })
	local calls = chat_ui(m, env, { no_chat = true })
	click(m, "button_missions")
	click(m, "button_missions")
	eq(calls, {})
	eq(sends(m), {
		{ "create_force", "mk_fact_france", "att_rom_cohors", "r_paris", 1, 2, "mpfix_q15_mk_fact_france_1", true },
		{ "create_force", "mk_fact_france", "att_rom_cohors", "r_paris", 1, 2, "mpfix_q15_mk_fact_france_2", true },
	})
	ok(has_note(m, "q15_relay", "request", "no_chat", "send_direct"), "no direct-send note")

	local m2, env2 = machine(1, { local_faction = "mk_fact_france", world = Q14_WORLD })
	local calls2 = chat_ui(m2, env2, { no_button = true })
	click(m2, "button_missions")
	eq(#calls2, 2)
	ok(has_note(m2, "q15_relay", "request", "text=#mpfix_q15 mk_fact_france 1", "send_button=false"), "no request note")

	for _, opts in ipairs({ { turn = 8 }, { turn = 1, active = false } }) do
		local m3, env3 = machine(opts.turn, { local_faction = "mk_fact_france", world = Q14_WORLD, active = opts.active })
		local calls3 = chat_ui(m3, env3)
		click(m3, "button_missions")
		eq(calls3, {})
	end
end)

test("Q15 A: each PC reads the chat once a second and sends one queued create_force per new request, for the requester", function()
	local m, env = machine(1, { local_faction = "mk_fact_france", world = Q14_WORLD })
	local _, add_line = chat_ui(m, env)
	turn_start(m, "mk_fact_france")
	turn_start(m, "mk_fact_hungary")
	add_line("Hungary: hello")
	add_line("Hungary: #mpfix_q15 mk_fact_hungary 1")
	poll(m)
	poll(m)
	add_line("France: #mpfix_q15 mk_fact_france 1")
	poll(m)
	eq(sends(m), {
		{ "create_force", "mk_fact_hungary", "att_rom_cohors", "r_buda", 1, 2, "mpfix_q15_mk_fact_hungary_1", true },
		{ "create_force", "mk_fact_france", "att_rom_cohors", "r_paris", 1, 2, "mpfix_q15_mk_fact_france_1", true },
	})
	local triggers = 0
	for _, e in ipairs(m.log) do if e[1] == "add_time_trigger" and e[2] == "MK1212_TT_Q15_Poll" then triggers = triggers + 1 end end
	eq(triggers, 4)
	ok(has_note(m, "q15_relay", "relay", "request=mk_fact_hungary_1", "by=mk_fact_france", "id=mpfix_q15_mk_fact_hungary_1"), "no relay note")
end)

test("Q15 A: a request for a faction with no home region only notes it, and polling stops on turn 8", function()
	local m, env = machine(7, { local_faction = "mk_fact_france", world = Q14_WORLD })
	local _, add_line = chat_ui(m, env)
	turn_start(m, "mk_fact_france")
	add_line("#mpfix_q15 mk_fact_denmark 1")
	poll(m)
	eq(sends(m), {})
	ok(has_note(m, "q15_relay", "relay", "skipped", "no_home_region=mk_fact_denmark_1"), "no skip note")
	m.set_turn(8)
	local before = #m.log
	poll(m)
	eq(#m.log, before)
end)

test("Q15 A: polling starts once, at a turn start of an active campaign before turn 8", function()
	local m = machine(1, { local_faction = "mk_fact_france", world = Q14_WORLD })
	turn_start(m, "mk_fact_france")
	turn_start(m, "mk_fact_hungary")
	local polls = {}
	for _, e in ipairs(m.log) do if e[2] == "MK1212_TT_Q15_Poll" then table.insert(polls, e) end end
	eq_log(polls, { { "add_time_trigger", "MK1212_TT_Q15_Poll", 1 } })
	local late = machine(8, { local_faction = "mk_fact_france", world = Q14_WORLD })
	turn_start(late, "mk_fact_france")
	for _, e in ipairs(late.log) do ok(e[2] ~= "MK1212_TT_Q15_Poll", "polled on turn 8") end
end)

test("Q15 B: at ScriptedForceCreated with a q15 id, every PC queues the kill of that faction's first marker army, the same way", function()
	local function run(local_faction)
		local m = machine(1, { local_faction = local_faction, world = Q14_WORLD })
		m.fire("ScriptedForceCreated", { string = "mk_fact_goldenhorde8954622" })
		m.fire("ScriptedForceCreated", { string = "mpfix_q15_mk_fact_france_1" })
		m.fire("ScriptedForceCreated", { string = "mpfix_q15_mk_fact_hungary_1" })
		return m
	end
	local a, b = run("mk_fact_france"), run("mk_fact_hungary")
	eq_log(a.log, b.log)
	eq(sends(a), { { "kill_character", "character_cqi:12", true, true } })
	ok(has_note(a, "q15_cleanup", "id=mpfix_q15_mk_fact_france_1", "general_cqi=12"), "no clean-up note")
	ok(has_note(a, "q15_cleanup", "id=mpfix_q15_mk_fact_hungary_1", "skipped", "no_marker_army"), "no skip note")
end)

test("Q15 B: a second spawn event for the same faction kills the next marker army, not the one already targeted", function()
	local m = machine(1, { local_faction = "mk_fact_france", world = Q14_WORLD })
	m.fire("ScriptedForceCreated", { string = "mpfix_q15_mk_fact_france_1" })
	m.fire("ScriptedForceCreated", { string = "mpfix_q15_mk_fact_france_2" })
	m.fire("ScriptedForceCreated", { string = "mpfix_q15_mk_fact_france_3" })
	eq(sends(m), { { "kill_character", "character_cqi:12", true, true }, { "kill_character", "character_cqi:13", true, true } })
	ok(has_note(m, "q15_cleanup", "id=mpfix_q15_mk_fact_france_3", "skipped", "no_marker_army"), "no skip note")
end)

test("Q15 A: a request's number follows the highest one already in the chat, so a reload does not reuse it", function()
	local m, env = machine(1, { local_faction = "mk_fact_france", world = Q14_WORLD })
	local calls, add_line = chat_ui(m, env)
	add_line("France: #mpfix_q15 mk_fact_france 4")
	add_line("Hungary: #mpfix_q15 mk_fact_hungary 9")
	click(m, "button_missions")
	eq(calls[2], { "SetStateText", "chat_input_box", "#mpfix_q15 mk_fact_france 5" })
end)

test("Q15 A: a click also starts this PC's chat poll, once", function()
	local m, env = machine(1, { local_faction = "mk_fact_france", world = Q14_WORLD })
	chat_ui(m, env)
	local function polls()
		local n = 0
		for _, e in ipairs(m.log) do if e[2] == "MK1212_TT_Q15_Poll" then n = n + 1 end end
		return n
	end
	click(m, "button_missions")
	click(m, "button_missions")
	eq(polls(), 1)
	turn_start(m, "mk_fact_france")
	eq(polls(), 1)
end)

test("Q15 B: no clean-up in a campaign without the pack from turn 1", function()
	local m = machine(1, { active = false, world = Q14_WORLD })
	m.fire("ScriptedForceCreated", { string = "mpfix_q15_mk_fact_france_1" })
	eq_log(m.log, {})
end)

test("Q14: ScriptedForceCreated is noted with its data and accessor names, the same on every PC, and changes nothing", function()
	local function run(local_faction)
		local m = machine(1, { local_faction = local_faction, world = Q14_WORLD })
		local france = m.cm:model():world():faction_by_key("mk_fact_france")
		local context = setmetatable({ string = "mpfix_q14_mk_fact_france_1" }, { __index = { faction = function() return france end } })
		m.fire("ScriptedForceCreated", context)
		return m
	end
	local a, b = run("mk_fact_france"), run("mk_fact_hungary")
	eq_log(a.log, b.log)
	eq_log(state_calls(a), {})
	ok(has_note(a, "q14_event", "event=ScriptedForceCreated", "faction=mk_fact_france;string=mpfix_q14_mk_fact_france_1", "methods=faction+string"), "no event note")
end)

test("Q14: ScriptedForceCreated notes nothing in a campaign without the pack from turn 1", function()
	local m = machine(3, { active = false })
	m.fire("ScriptedForceCreated", { string = "x" })
	eq_log(m.log, {})
end)
