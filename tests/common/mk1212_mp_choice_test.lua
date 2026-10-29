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

test("an offer still unanswered at that faction's next turn start expires, so it can be offered again", function()
	local m, env = machine()
	offer(env, "mk_fact_hungary", "mpfix_test_annex", { vassal = "a" })
	turn_start(m, "mk_fact_france")
	ok(env.MP_Choice_Is_Pending("mk_fact_hungary", "mpfix_test_annex"), "expired on another faction's turn")
	turn_start(m, "mk_fact_hungary") -- same turn: an offer made this turn is kept
	ok(env.MP_Choice_Is_Pending("mk_fact_hungary", "mpfix_test_annex"), "expired within the turn it was made")
	m.model.turn_number = function() return 2 end
	turn_start(m, "mk_fact_hungary")
	ok(not env.MP_Choice_Is_Pending("mk_fact_hungary", "mpfix_test_annex"), "still pending at its own next turn start")
	ok(offer(env, "mk_fact_hungary", "mpfix_test_annex", { vassal = "b" }), "could not offer again")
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

test("an offer from an earlier turn does not block a new offer, even before the expiry listener has run", function()
	local m, env = machine()
	offer(env, "mk_fact_hungary", "mpfix_test_annex", { vassal = "a" })
	m.model.turn_number = function() return 2 end
	ok(offer(env, "mk_fact_hungary", "mpfix_test_annex", { vassal = "b" }), "stale offer blocked the new one")
	choose(m, "mk_fact_hungary", "mpfix_test_annex", 0)
	eq(m.log[#m.log], { "handled", "mk_fact_hungary", 0, "b" })
	ok(not env.MP_Choice_Is_Pending("mk_fact_hungary", "mpfix_test_annex"), "stale entry kept")
end)
