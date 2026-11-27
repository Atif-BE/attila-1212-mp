-- MP choice library (blocker 1, phase 2): a player choice offered as a dilemma from a model event,
-- remembered with explicit keys (saved), and applied in DilemmaChoiceMadeEvent on every machine.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local SCRIPTS = { "common/mk1212_common.lua", "common/mk1212_mp_choice.lua" }
local FACTIONS = { { name = "mk_fact_hungary", human = true }, { name = "mk_fact_france", human = true }, { name = "mk_fact_ai" } }

local function machine(opts)
	opts = opts or {}
	local m = Mock.new({ multiplayer = true, local_faction = opts.local_faction, factions = FACTIONS })
	local env = Scenario.load(m, SCRIPTS)
	env.Add_MP_Choice_Listeners()
	-- A feature: record what the handler is given, as a state change would be.
	env.MP_Choice_Register("mpfix_test_annex", function(faction_name, choice, data)
		table.insert(m.log, { "handled", faction_name, choice, data.vassal })
	end)
	return m, env
end

-- Offers are only made during the target faction's own turn (1212's FACTION_TURN).
local function offer(env, faction_name, dilemma_key, data)
	env.FACTION_TURN = faction_name
	return env.MP_Choice_Offer(faction_name, dilemma_key, data)
end

local function choose(m, faction_key, dilemma, choice)
	local f = m.cm:model():world():faction_by_key(faction_key)
	m.fire("DilemmaChoiceMadeEvent", {
		faction = function() return f end,
		dilemma = function() return dilemma end,
		choice = function() return choice end,
	})
end

test("an offer shows the dilemma to that faction, and its answer reaches the handler with the saved keys", function()
	local m, env = machine()
	ok(offer(env, "mk_fact_hungary", "mpfix_test_annex", { vassal = "mk_fact_croatia" }), "offer refused")
	choose(m, "mk_fact_hungary", "mpfix_test_annex", 0)
	eq_log(m.log, {
		{ "trigger_dilemma", "mk_fact_hungary", "mpfix_test_annex" },
		{ "handled", "mk_fact_hungary", 0, "mk_fact_croatia" },
	})
	ok(not env.MP_Choice_Is_Pending("mk_fact_hungary", "mpfix_test_annex"), "still pending after the answer")
end)

test("answers to other dilemmas, or from a faction without that offer, are ignored", function()
	local m, env = machine()
	local errors = {}
	env.script_error = function(msg) table.insert(errors, msg) end
	offer(env, "mk_fact_hungary", "mpfix_test_annex", { vassal = "mk_fact_croatia" })
	choose(m, "mk_fact_hungary", "mk_dilemma_story_hungary_golden_bull_1222", 1)
	choose(m, "mk_fact_france", "mpfix_test_annex", 1)
	eq(#errors, 1) -- France had no such offer: reported
	eq_log(m.log, { { "trigger_dilemma", "mk_fact_hungary", "mpfix_test_annex" } })
	ok(env.MP_Choice_Is_Pending("mk_fact_hungary", "mpfix_test_annex"), "offer lost")
end)

test("two factions with the same dilemma pending are answered separately", function()
	local m, env = machine()
	offer(env, "mk_fact_hungary", "mpfix_test_annex", { vassal = "mk_fact_croatia" })
	offer(env, "mk_fact_france", "mpfix_test_annex", { vassal = "mk_fact_brittany" })
	choose(m, "mk_fact_france", "mpfix_test_annex", 1)
	choose(m, "mk_fact_hungary", "mpfix_test_annex", 0)
	eq_log({ m.log[3], m.log[4] }, {
		{ "handled", "mk_fact_france", 1, "mk_fact_brittany" },
		{ "handled", "mk_fact_hungary", 0, "mk_fact_croatia" },
	})
end)

test("a second offer of a dilemma already pending for that faction is refused (no duplicate pop-up)", function()
	local m, env = machine()
	ok(offer(env, "mk_fact_hungary", "mpfix_test_annex", { vassal = "a" }), "first offer refused")
	ok(not offer(env, "mk_fact_hungary", "mpfix_test_annex", { vassal = "b" }), "duplicate offer accepted")
	eq(#m.log, 1)
end)

test("a pending offer survives a save and load (rejoin or reload before answering)", function()
	local m, env = machine()
	offer(env, "mk_fact_hungary", "mpfix_test_annex", { vassal = "mk_fact_croatia" })
	m.save()
	local m2, env2 = machine()
	m2.saved = m.saved
	m2.load()
	choose(m2, "mk_fact_hungary", "mpfix_test_annex", 1)
	eq_log(m2.log, { { "handled", "mk_fact_hungary", 1, "mk_fact_croatia" } })
end)

test("a save from before the library (no key) loads with nothing pending", function()
	local m, env = machine()
	local errors = {}
	env.script_error = function(msg) table.insert(errors, msg) end
	m.saved = {}
	m.load()
	choose(m, "mk_fact_hungary", "mpfix_test_annex", 0)
	eq_log(m.log, {})
	eq(#errors, 1) -- nothing pending: the stray answer is reported
end)

test("every machine applies the same answers in the same order, whatever its local faction", function()
	local function run(local_faction)
		local m, env = machine({ local_faction = local_faction })
		offer(env, "mk_fact_hungary", "mpfix_test_annex", { vassal = "mk_fact_croatia" })
		offer(env, "mk_fact_france", "mpfix_test_annex", { vassal = "mk_fact_brittany" })
		choose(m, "mk_fact_france", "mpfix_test_annex", 0)
		choose(m, "mk_fact_hungary", "mpfix_test_annex", 1)
		return m
	end
	eq_log(run("mk_fact_hungary").log, run("mk_fact_france").log)
end)

test("data values must be keys that the save format can hold", function()
	local m, env = machine()
	raises(function() env.MP_Choice_Offer("mk_fact_hungary", "mpfix_test_annex", { vassal = "a;b" }) end, "MP_Choice_Offer")
	raises(function() env.MP_Choice_Offer("mk_fact_hungary", "mpfix_test_annex", { vassal = 5 }) end, "MP_Choice_Offer")
	raises(function() env.MP_Choice_Offer("mk_fact_hungary", "mpfix_unregistered", {}) end, "not registered")
	eq(#m.log, 0)
end)

test("common/main.lua loads the library and Common_Initializer registers its listener", function()
	local m = Mock.new({ multiplayer = true, factions = FACTIONS })
	local env = Scenario.load(m, { "common/main.lua" })
	ok(type(env.MP_Choice_Offer) == "function", "library not loaded by common/main.lua")
	-- The other areas' setup is not under test.
	for _, name in ipairs({ "Add_MK1212_Common_Listeners", "Add_MK1212_Campaign_Cutscene_Listeners", "Add_MK1212_Global_UI_Listeners",
		"Add_MK1212_Update_Region_Name_Listeners", "Add_MK1212_Unit_Information_Listeners", "Add_MK1212_Vassal_Tracking_Listeners" }) do
		env[name] = function() end
	end
	env.Common_Initializer()
	local names = {}
	for _, l in ipairs(m.listeners.DilemmaChoiceMadeEvent or {}) do table.insert(names, l.name) end
	eq(names, { "DilemmaChoiceMadeEvent_MP_Choice" })
end)

local function turn_start(m, key)
	local f = m.cm:model():world():faction_by_key(key)
	m.fire("FactionTurnStart", { faction = function() return f end })
end

local function triggers_of(m)
	local out = {}
	for _, e in ipairs(m.log) do
		if e[1] == "trigger_dilemma" then table.insert(out, e) end
	end
	return out
end

-- MPC-2: the engine keeps every cm:trigger_dilemma and delivers them late (2026-10-31: up to 4 turns), so an unanswered
-- offer is still on its way. Offering it again would queue a second copy.
test("MPC-2: an unanswered offer stays pending across turns and is never triggered a second time", function()
	local m, env = machine()
	offer(env, "mk_fact_hungary", "mpfix_test_annex", { vassal = "a" })
	turn_start(m, "mk_fact_france")
	turn_start(m, "mk_fact_hungary") -- same turn
	for turn = 2, 5 do
		m.set_turn(turn)
		turn_start(m, "mk_fact_hungary")
		ok(not offer(env, "mk_fact_hungary", "mpfix_test_annex", { vassal = "b" }), "offered again on turn " .. turn)
	end
	eq_log(m.log, { { "trigger_dilemma", "mk_fact_hungary", "mpfix_test_annex" } })
	ok(env.MP_Choice_Is_Pending("mk_fact_hungary", "mpfix_test_annex"), "offer dropped before it was shown")
end)

test("MPC-2: a late answer reaches the handler with the first offer's data, and the question can then be offered again", function()
	local m, env = machine()
	offer(env, "mk_fact_hungary", "mpfix_test_annex", { vassal = "a" })
	m.set_turn(4)
	turn_start(m, "mk_fact_hungary")
	choose(m, "mk_fact_hungary", "mpfix_test_annex", 0)
	eq(m.log[#m.log], { "handled", "mk_fact_hungary", 0, "a" })
	ok(offer(env, "mk_fact_hungary", "mpfix_test_annex", { vassal = "b" }), "could not offer again after the answer")
end)

test("MPC-2: a late answer's 'never' holds, and no stale copy is left to ask again", function()
	local m, env = machine()
	env.MP_Choice_Register("mpfix_test_decision", function() end, true)
	offer(env, "mk_fact_hungary", "mpfix_test_decision", {})
	m.set_turn(4)
	turn_start(m, "mk_fact_hungary")
	choose(m, "mk_fact_hungary", "mpfix_test_decision", 3)
	m.set_turn(5)
	ok(not offer(env, "mk_fact_hungary", "mpfix_test_decision", {}), "asked again after 'never'")
	eq(#triggers_of(m), 1)
end)

test("MPC-2: two questions wait side by side, one copy each, as the engine delivers them", function()
	local m, env = machine()
	env.MP_Choice_Register("mpfix_test_other", function() end)
	offer(env, "mk_fact_hungary", "mpfix_test_annex", { vassal = "a" })
	ok(offer(env, "mk_fact_hungary", "mpfix_test_other", {}), "a second question was refused")
	for turn = 2, 4 do
		m.set_turn(turn)
		offer(env, "mk_fact_hungary", "mpfix_test_annex", { vassal = "a" })
		offer(env, "mk_fact_hungary", "mpfix_test_other", {})
	end
	eq(#triggers_of(m), 2)
end)

test("MPC-2: an unanswered offer survives a save and load, and is still not triggered again", function()
	local m, env = machine()
	offer(env, "mk_fact_hungary", "mpfix_test_annex", { vassal = "a" })
	m.save()
	local m2, env2 = machine()
	m2.saved = m.saved
	m2.set_turn(3)
	m2.load()
	turn_start(m2, "mk_fact_hungary")
	ok(not offer(env2, "mk_fact_hungary", "mpfix_test_annex", { vassal = "b" }), "offered again after a load")
	eq(#triggers_of(m2), 0)
	choose(m2, "mk_fact_hungary", "mpfix_test_annex", 1)
	eq(m2.log[#m2.log], { "handled", "mk_fact_hungary", 1, "a" })
end)

test("MPC-2: an offer unshown after MP_CHOICE_LOST_TURNS counts as lost, is reported, and can be offered again", function()
	local m, env = machine()
	local errors = {}
	env.script_error = function(msg) table.insert(errors, msg) end
	offer(env, "mk_fact_hungary", "mpfix_test_annex", { vassal = "a" })
	eq(env.MP_CHOICE_LOST_TURNS, 10) -- the queue holds one copy per dilemma now, and it took 4 turns with several
	m.set_turn(env.MP_CHOICE_LOST_TURNS) -- offered on turn 1: one turn short
	turn_start(m, "mk_fact_hungary")
	ok(env.MP_Choice_Is_Pending("mk_fact_hungary", "mpfix_test_annex"), "dropped too early")
	eq(#errors, 0)
	m.set_turn(env.MP_CHOICE_LOST_TURNS + 1)
	turn_start(m, "mk_fact_hungary")
	ok(not env.MP_Choice_Is_Pending("mk_fact_hungary", "mpfix_test_annex"), "still pending")
	eq(#errors, 1)
	ok(errors[1]:find("mpfix_test_annex", 1, true) and errors[1]:find("mk_fact_hungary", 1, true), errors[1])
	ok(offer(env, "mk_fact_hungary", "mpfix_test_annex", { vassal = "b" }), "could not offer again")
end)

test("MPC-2: a lost offer does not block a new offer, even before the turn-start listener has run", function()
	local m, env = machine()
	env.script_error = function() end
	offer(env, "mk_fact_hungary", "mpfix_test_annex", { vassal = "a" })
	m.set_turn(1 + env.MP_CHOICE_LOST_TURNS)
	ok(offer(env, "mk_fact_hungary", "mpfix_test_annex", { vassal = "b" }), "the lost offer blocked the new one")
	choose(m, "mk_fact_hungary", "mpfix_test_annex", 0)
	eq(m.log[#m.log], { "handled", "mk_fact_hungary", 0, "b" })
	ok(not env.MP_Choice_Is_Pending("mk_fact_hungary", "mpfix_test_annex"), "the lost entry was kept")
end)

test("MPC-2: a late offer plays out the same on every machine", function()
	local function run(local_faction)
		local m, env = machine({ local_faction = local_faction })
		offer(env, "mk_fact_hungary", "mpfix_test_annex", { vassal = "a" })
		offer(env, "mk_fact_france", "mpfix_test_annex", { vassal = "b" })
		for turn = 2, 6 do
			m.set_turn(turn)
			turn_start(m, "mk_fact_hungary")
			offer(env, "mk_fact_hungary", "mpfix_test_annex", { vassal = "a" })
			turn_start(m, "mk_fact_france")
			offer(env, "mk_fact_france", "mpfix_test_annex", { vassal = "b" })
			if turn == 4 then choose(m, "mk_fact_france", "mpfix_test_annex", 1) end
		end
		m.save()
		return m
	end
	local a, b = run("mk_fact_hungary"), run("mk_fact_france")
	eq_log(a.log, b.log)
	eq(a.saved.MP_CHOICE_PENDING, b.saved.MP_CHOICE_PENDING)
end)

test("offers go to human factions only (AI factions keep 1212's automatic path)", function()
	local m, env = machine()
	ok(not offer(env, "mk_fact_ai", "mpfix_test_annex", { vassal = "a" }), "AI faction offered a dilemma")
	eq(#m.log, 0)
end)

test("faction and dilemma keys are validated, and dilemma keys must be mpfix_ keys", function()
	local m, env = machine()
	raises(function() env.MP_Choice_Register("mk_dilemma_crusades_owned_target", function() end) end, "mpfix_")
	raises(function() env.MP_Choice_Offer({}, "mpfix_test_annex", {}) end, "MP_Choice_Offer")
	raises(function() env.MP_Choice_Offer("mk_fact_hungary", "mpfix_test_annex", { [""] = "x" }) end, "MP_Choice_Offer")
	eq(#m.log, 0)
end)

test("S-009: one of 1212's own dilemmas is taken over only by name, through MP_Choice_Register_1212", function()
	local m, env = machine()
	raises(function() env.MP_Choice_Register_1212("mpfix_test_annex", function() end) end, "mk_")
	raises(function() env.MP_Choice_Register_1212("", function() end) end, "mk_")
	env.MP_Choice_Register_1212("mk_dilemma_crusades_join", function(faction_name, choice, data)
		table.insert(m.log, { "handled", faction_name, choice, data.crusade })
	end)
	ok(offer(env, "mk_fact_hungary", "mk_dilemma_crusades_join", { crusade = "5" }), "offer refused")
	ok(not offer(env, "mk_fact_hungary", "mk_dilemma_crusades_join", { crusade = "5" }), "a second pop-up")
	choose(m, "mk_fact_hungary", "mk_dilemma_crusades_join", 1)
	eq_log(m.log, {
		{ "trigger_dilemma", "mk_fact_hungary", "mk_dilemma_crusades_join" },
		{ "handled", "mk_fact_hungary", 1, "5" },
	})
	ok(env.MP_Choice_Snoozed_Until("mk_fact_hungary", "mk_dilemma_crusades_join") == nil, "a 1212 dilemma has no snooze")
end)

test("S-009: an answer to a taken-over 1212 dilemma with no pending offer is left to 1212's own listeners, unreported", function()
	local m, env = machine()
	local errors = {}
	env.script_error = function(msg) table.insert(errors, msg) end
	env.MP_Choice_Register_1212("mk_dilemma_crusades_join", function() table.insert(m.log, { "handled" }) end)
	choose(m, "mk_fact_hungary", "mk_dilemma_crusades_join", 0)
	eq(#errors, 0)
	eq(#m.log, 0)
end)

test("the offer keeps its own copy of data", function()
	local m, env = machine()
	local data = { vassal = "mk_fact_croatia" }
	offer(env, "mk_fact_hungary", "mpfix_test_annex", data)
	data.vassal = "changed"
	choose(m, "mk_fact_hungary", "mpfix_test_annex", 0)
	eq(m.log[2], { "handled", "mk_fact_hungary", 0, "mk_fact_croatia" })
end)

test("a saved offer whose handler is not registered is dropped with a script error, not a crash", function()
	local m, env = machine()
	env.MP_Choice_Register("mpfix_other", function() end)
	offer(env, "mk_fact_hungary", "mpfix_other", {})
	m.save()
	local m2 = Mock.new({ multiplayer = true, factions = FACTIONS })
	local env2 = Scenario.load(m2, SCRIPTS)
	local errors = {}
	env2.script_error = function(msg) table.insert(errors, msg) end
	env2.Add_MP_Choice_Listeners()
	m2.saved = m.saved
	m2.load()
	choose(m2, "mk_fact_hungary", "mpfix_other", 0)
	eq(#errors, 1)
	ok(not env2.MP_Choice_Is_Pending("mk_fact_hungary", "mpfix_other"), "entry kept")
end)

test("several offers (one with no data) save identically on machines that built data in different orders", function()
	local function run(reverse)
		local m, env = machine()
		local data = {}
		if reverse then data.b = "2" data.a = "1" else data.a = "1" data.b = "2" end
		offer(env, "mk_fact_hungary", "mpfix_test_annex", data)
		offer(env, "mk_fact_france", "mpfix_test_annex", {})
		m.save()
		return m.saved.MP_CHOICE_PENDING
	end
	eq(run(true), run(false))
end)

test("a handler may make a new offer of the same dilemma while handling the answer", function()
	local m, env = machine()
	env.MP_Choice_Register("mpfix_again", function(faction_name, choice)
		if choice == 1 then offer(env, faction_name, "mpfix_again", {}) end
	end)
	offer(env, "mk_fact_hungary", "mpfix_again", {})
	choose(m, "mk_fact_hungary", "mpfix_again", 1)
	ok(env.MP_Choice_Is_Pending("mk_fact_hungary", "mpfix_again"), "re-offer from the handler lost")
end)

test("an offer outside the target faction's own turn is refused (it could expire before being answered)", function()
	local m, env = machine()
	env.FACTION_TURN = "mk_fact_france"
	ok(not env.MP_Choice_Offer("mk_fact_hungary", "mpfix_test_annex", { vassal = "a" }), "offered during another faction's turn")
	eq(#m.log, 0)
end)

test("an answer to an mpfix_ dilemma with no pending offer is reported, not silently dropped", function()
	local m, env = machine()
	local errors = {}
	env.script_error = function(msg) table.insert(errors, msg) end
	choose(m, "mk_fact_hungary", "mpfix_test_annex", 0)
	choose(m, "mk_fact_hungary", "mk_dilemma_story_hungary_golden_bull_1222", 0)
	eq(#errors, 1)
end)

test("a dilemma can set its own snooze lengths", function()
	local m, env = machine()
	env.MP_Choice_Register("mpfix_test_short", function() end, { [1] = 1, [2] = 5, [3] = env.MP_CHOICE_NEVER })
	offer(env, "mk_fact_hungary", "mpfix_test_short", {})
	choose(m, "mk_fact_hungary", "mpfix_test_short", 2)
	eq(env.MP_Choice_Snoozed_Until("mk_fact_hungary", "mpfix_test_short"), m.cm:model():turn_number() + 5)
end)

-- MPC-1: snoozable dilemmas. Choices 1-3 (SECOND-FOURTH) mean "ask again next turn / in 15 turns / never".
local function snooze_machine(opts)
	local m, env = machine(opts)
	env.MP_Choice_Register("mpfix_test_decision", function(faction_name, choice)
		table.insert(m.log, { "decided", faction_name, choice })
	end, true)
	return m, env
end

local function offers_on(m, env, turn, faction_name, dilemma_key)
	m.set_turn(turn)
	return offer(env, faction_name or "mk_fact_hungary", dilemma_key or "mpfix_test_decision", {})
end

test("MPC-1: 'not for 15 turns' refuses offers until 15 turns later, then asks again", function()
	local m, env = snooze_machine()
	ok(offers_on(m, env, 3, "mk_fact_hungary"), "first offer refused")
	choose(m, "mk_fact_hungary", "mpfix_test_decision", 2)
	eq(env.MP_Choice_Snoozed_Until("mk_fact_hungary", "mpfix_test_decision"), 18)
	ok(not offers_on(m, env, 4), "asked on the next turn")
	ok(not offers_on(m, env, 17), "asked before the 15 turns were up")
	ok(offers_on(m, env, 18), "not asked once the 15 turns were up")
	eq(env.MP_Choice_Snoozed_Until("mk_fact_hungary", "mpfix_test_decision"), nil)
end)

test("MPC-1: 'not yet' asks again next turn", function()
	local m, env = snooze_machine()
	offers_on(m, env, 1)
	choose(m, "mk_fact_hungary", "mpfix_test_decision", 1)
	ok(offers_on(m, env, 2), "'not yet' not asked on the next turn")
end)

test("MPC-1: 'never' refuses every later offer, even after the snooze is cleared, and survives a save", function()
	local m, env = snooze_machine()
	offers_on(m, env, 1)
	choose(m, "mk_fact_hungary", "mpfix_test_decision", 3)
	eq(env.MP_Choice_Snoozed_Until("mk_fact_hungary", "mpfix_test_decision"), env.MP_CHOICE_NEVER)
	env.MP_Choice_Clear_Snooze("mk_fact_hungary", "mpfix_test_decision") -- the requirements were met again
	ok(not offers_on(m, env, 500), "asked again after 'never'")
	m.save()
	local m2, env2 = snooze_machine()
	m2.saved = m.saved
	m2.load()
	ok(not offers_on(m2, env2, 501), "'never' lost on load")
end)

test("MPC-1: the feature's handler still gets every answer", function()
	local m, env = snooze_machine()
	offers_on(m, env, 1)
	choose(m, "mk_fact_hungary", "mpfix_test_decision", 2)
	eq(m.log[#m.log], { "decided", "mk_fact_hungary", 2 })
end)

test("MPC-1: a snooze is per faction and per dilemma", function()
	local m, env = snooze_machine()
	env.MP_Choice_Register("mpfix_test_other", function() end, true)
	offers_on(m, env, 1, "mk_fact_hungary")
	choose(m, "mk_fact_hungary", "mpfix_test_decision", 3)
	ok(offers_on(m, env, 2, "mk_fact_france"), "another faction was snoozed")
	ok(offers_on(m, env, 2, "mk_fact_hungary", "mpfix_test_other"), "another dilemma was snoozed")
end)

test("MPC-1: dilemmas registered without snoozing ignore those choices (Ask the Pope for money)", function()
	local m, env = machine()
	offers_on(m, env, 1, "mk_fact_hungary", "mpfix_test_annex")
	choose(m, "mk_fact_hungary", "mpfix_test_annex", 3)
	eq(env.MP_Choice_Snoozed_Until("mk_fact_hungary", "mpfix_test_annex"), nil)
	ok(offers_on(m, env, 2, "mk_fact_hungary", "mpfix_test_annex"), "a non-snoozable dilemma was snoozed")
end)

test("MPC-1: clearing a snooze (the requirements were met again) lets the offer through at once", function()
	local m, env = snooze_machine()
	offers_on(m, env, 1)
	choose(m, "mk_fact_hungary", "mpfix_test_decision", 2)
	env.MP_Choice_Clear_Snooze("mk_fact_hungary", "mpfix_test_decision")
	ok(offers_on(m, env, 2), "still snoozed after clearing")
end)

test("MPC-1: a snooze survives a save and load; a save from before snoozing loads with none", function()
	local m, env = snooze_machine()
	offers_on(m, env, 1)
	choose(m, "mk_fact_hungary", "mpfix_test_decision", 2)
	m.save()
	local m2, env2 = snooze_machine()
	m2.saved = m.saved
	m2.load()
	eq(env2.MP_Choice_Snoozed_Until("mk_fact_hungary", "mpfix_test_decision"), 16)
	ok(not offers_on(m2, env2, 5), "snooze lost on load")
	local m3, env3 = snooze_machine()
	m3.saved = { MP_CHOICE_PENDING = "" }
	m3.load()
	ok(offers_on(m3, env3, 1), "an old save came back snoozed")
end)

test("MPC-1: every machine skips and makes the same offers, and saves the same snoozes", function()
	local function run(local_faction)
		local m, env = snooze_machine({ local_faction = local_faction })
		offers_on(m, env, 1, "mk_fact_hungary")
		offers_on(m, env, 1, "mk_fact_france")
		choose(m, "mk_fact_france", "mpfix_test_decision", 2)
		choose(m, "mk_fact_hungary", "mpfix_test_decision", 2)
		for turn = 2, 40 do
			if offers_on(m, env, turn, "mk_fact_hungary") then choose(m, "mk_fact_hungary", "mpfix_test_decision", 2) end
			if offers_on(m, env, turn, "mk_fact_france") then choose(m, "mk_fact_france", "mpfix_test_decision", 3) end
		end
		m.save()
		return m
	end
	local a, b = run("mk_fact_hungary"), run("mk_fact_france")
	eq_log(a.log, b.log)
	eq(a.saved.MP_CHOICE_SNOOZED, b.saved.MP_CHOICE_SNOOZED)
	local asked = {}
	for _, e in ipairs(a.log) do
		if e[1] == "trigger_dilemma" then asked[e[2]] = (asked[e[2]] or 0) + 1 end
	end
	eq(asked, { mk_fact_hungary = 3, mk_fact_france = 2 }) -- turns 1, 16, 31 and 1, 16 (then never)
end)
