-- HRE in MP (notes/mechanics/hre/MP_PLAN.md). Machines differ only in their local faction: every state change,
-- model RNG draw and piece of saved HRE state must match.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local SCRIPTS = { "common/mk1212_common.lua", "common/mk1212_vassal_tracking.lua", "common/mk1212_mp_choice.lua", "mechanics/hre/mechanics_hre.lua" }
local SCRIPTS_ORIGINAL = { "common/mk1212_common.lua", "common/mk1212_vassal_tracking.lua", "mechanics/hre/mechanics_hre.lua" }
local MEMBERS = { "mk_fact_hre", "mk_fact_bavaria", "mk_fact_saxony", "mk_fact_bohemia", "mk_fact_trier", "mk_fact_austria",
	"mk_fact_milan", "mk_fact_genoa", "mk_fact_pisa", "mk_fact_verona", "mk_fact_savoy" }
local IMMEDIACY = "mk_dilemma_hre_imperial_immediacy"

local function machine(opts)
	opts = opts or {}
	local humans = opts.humans or { mk_fact_bavaria = true, mk_fact_saxony = true }
	local factions = {}
	for i, key in ipairs(MEMBERS) do
		-- Weakest last, so the human members are never picked on strength alone.
		table.insert(factions, { name = key, human = humans[key], regions = { "r_" .. i }, treasury = humans[key] and 1 or 5000 - i * 100 })
	end
	-- Outside the empire: the pretender candidate.
	table.insert(factions, { name = "mk_fact_sicily", regions = { "r_sicily" }, religion = "att_rel_chr_catholic", leader_cqi = 900 })
	local m = Mock.new({ multiplayer = opts.multiplayer ~= false, local_faction = opts.local_faction or "mk_fact_bavaria",
		new_game = opts.new_game == true, seed = 7, factions = factions, stances = opts.stances })
	local env = Scenario.load(m, opts.original and SCRIPTS_ORIGINAL or SCRIPTS, { original = opts.original })
	env.FACTIONS_DFN_LEVEL = {}
	env.FACTIONS_TO_FACTIONS_VASSALIZED = {}
	env.FACTION_EXCOMMUNICATED = {}
	env.mkHRE.factions = env.DeepCopy(MEMBERS)
	env.mkHRE.factions_start = env.DeepCopy(MEMBERS)
	env.mkHRE.emperor_pretender_key = "nil"
	env.mkHRE.historical_electors = { "mk_fact_bohemia", "mk_fact_trier" }
	env.mkHRE.regions = {} -- a test that needs regions names its own
	env.errors = {}
	-- 1212 wraps its handlers in pcall and sends the error to DebugLog: keep them, so a test cannot pass on an error.
	env.DebugLog = function(msg)
		if msg:find("Error") or msg:find("failed") then table.insert(env.errors, msg) end
	end
	env.Refresh_Region_Growths_Population = function() table.insert(m.log, { "Refresh_Region_Growths_Population" }) end
	return m, env
end

local function faction(m, key) return m.cm:model():world():faction_by_key(key) end

local function turn_start(m, env, key)
	local f = faction(m, key)
	env.FACTION_TURN = key
	m.fire("FactionTurnStart", { faction = function() return f end })
end

local function turn_end(m, key)
	local f = faction(m, key)
	m.fire("FactionTurnEnd", { faction = function() return f end })
end

local function liberate(m, key, liberator)
	local f, lib = faction(m, key), faction(m, liberator)
	m.fire("FactionBecomesLiberationVassal", { faction = function() return f end,
		liberating_character = function() return { faction = function() return lib end } end })
end

local function answer(m, key, dilemma, choice)
	local f = faction(m, key)
	m.fire("DilemmaChoiceMadeEvent", { faction = function() return f end, dilemma = function() return dilemma end, choice = function() return choice end })
end

local function count(log, name)
	local n = 0
	for _, e in ipairs(log) do
		if e[1] == name then n = n + 1 end
	end
	return n
end

local function entries(log, name)
	local out = {}
	for _, e in ipairs(log) do
		if e[1] == name then table.insert(out, e) end
	end
	return out
end

-- HREL-1: the local faction in the elector list.

test("HREL-1: the prince-electors are the same whichever faction is local", function()
	local function run(local_faction)
		local m, env = machine({ local_faction = local_faction })
		env.mkHRE.current_reform = 1
		env.mkHRE:Add_New_Electors_HRE_Elections()
		return m, env
	end
	local a, env_a = run("mk_fact_bavaria")
	local b, env_b = run("mk_fact_saxony")
	eq(env_a.mkHRE.elector_factions, env_b.mkHRE.elector_factions)
	eq(env_a.mkHRE.elector_votes, env_b.mkHRE.elector_votes)
	eq_log(a.log, b.log)
	eq_log(a.draws, b.draws)
end)

test("HREL-1: every human member is an elector, and trimming to seven never removes one", function()
	local m, env = machine()
	env.mkHRE.current_reform = 1
	env.mkHRE.elector_factions = { "mk_fact_bohemia", "mk_fact_trier", "mk_fact_austria", "mk_fact_milan", "mk_fact_genoa",
		"mk_fact_pisa", "mk_fact_verona", "mk_fact_savoy" }
	env.mkHRE:Add_New_Electors_HRE_Elections()
	eq(#env.mkHRE.elector_factions, 7)
	ok(env.HasValue(env.mkHRE.elector_factions, "mk_fact_bavaria"), "Bavaria left out")
	ok(env.HasValue(env.mkHRE.elector_factions, "mk_fact_saxony"), "Saxony left out")
end)

test("HREL-1: SP still adds only the local faction", function()
	local m, env = machine({ multiplayer = false, humans = { mk_fact_bavaria = true } })
	env.mkHRE.current_reform = 1
	env.mkHRE:Add_New_Electors_HRE_Elections()
	eq(env.mkHRE.elector_factions[1], "mk_fact_bavaria")
end)

test("S-005: a human member who isn't a historical elector keeps a seat when reform 1 builds the prince-electors, on every machine", function()
	-- The last two members, so filling the seats in member order alone leaves them out.
	local humans = { "mk_fact_verona", "mk_fact_savoy" }
	local function run(local_faction)
		local m, env = machine({ local_faction = local_faction, humans = { mk_fact_verona = true, mk_fact_savoy = true } })
		env.mkHRE:Add_Election_Listeners()
		env.mkHRE:Pass_Reform(1)
		turn_start(m, env, "mk_fact_hre") -- the emperor's turn start prunes the electors
		turn_start(m, env, humans[1])
		turn_start(m, env, humans[2])
		return m, env
	end
	local a, env_a = run(humans[1])
	local b, env_b = run(humans[2])
	for _, human in ipairs(humans) do
		ok(not env_a.HasValue(env_a.mkHRE.historical_electors, human), human .. " is a historical elector")
		ok(env_a.HasValue(env_a.mkHRE.elector_factions, human), human .. " lost the seat")
	end
	eq(#env_a.mkHRE.elector_factions, 7)
	eq(env_a.mkHRE.elector_factions, env_b.mkHRE.elector_factions)
	eq(env_a.mkHRE.elector_votes, env_b.mkHRE.elector_votes)
	eq_log(a.log, b.log)
	eq_log(a.draws, b.draws)
	eq(env_a.errors, {})
end)

-- HREF-2: the two 0.5 s timers.

test("HREF-2: in MP a liberation waits for the next turn boundary, with no timer, whatever each clock does", function()
	local function run(local_faction, timers_first)
		local m, env = machine({ local_faction = local_faction })
		env.mkHRE:Add_Faction_Listeners()
		env.mkHRE.factions = { "mk_fact_hre", "mk_fact_bavaria" }
		liberate(m, "mk_fact_saxony", "mk_fact_hre")
		if timers_first then m.run_timers() end
		ok(not env.HasValue(env.mkHRE.factions, "mk_fact_saxony"), "resolved before the turn boundary")
		turn_end(m, "mk_fact_hre")
		m.run_timers()
		return m, env
	end
	local a, env_a = run("mk_fact_bavaria", true)
	local b, env_b = run("mk_fact_saxony", false)
	eq(count(a.log, "add_time_trigger"), 0)
	ok(env_a.HasValue(env_a.mkHRE.factions, "mk_fact_saxony"), "not resolved at the turn boundary")
	eq(env_a.mkHRE.factions_to_states.mk_fact_saxony, "puppet")
	eq(env_a.mkHRE.factions_to_states, env_b.mkHRE.factions_to_states)
	eq_log(a.log, b.log)
	eq_log(a.draws, b.draws)
	eq(env_a.errors, {})
end)

test("HREF-2: an ally at the turn boundary was liberated, not vassalized, and two in a turn both resolve", function()
	local m, env = machine()
	env.mkHRE:Add_Faction_Listeners()
	env.mkHRE.factions = { "mk_fact_hre", "mk_fact_bavaria" }
	liberate(m, "mk_fact_saxony", "mk_fact_hre")
	liberate(m, "mk_fact_trier", "mk_fact_hre")
	m.set_allied("mk_fact_hre", "mk_fact_saxony", true)
	turn_end(m, "mk_fact_hre")
	eq(env.mkHRE.factions_to_states.mk_fact_saxony, "loyal")
	eq(env.mkHRE.factions_to_states.mk_fact_trier, "puppet")
end)

test("HREF-2: a pending liberation survives a save and load", function()
	local m, env = machine()
	env.mkHRE:Add_Faction_Listeners()
	env.mkHRE.factions = { "mk_fact_hre", "mk_fact_bavaria" }
	liberate(m, "mk_fact_saxony", "mk_fact_hre")
	m.save()
	local m2, env2 = machine()
	env2.mkHRE:Add_Faction_Listeners()
	m2.saved = m.saved
	m2.load()
	turn_end(m2, "mk_fact_hre")
	ok(env2.HasValue(env2.mkHRE.factions, "mk_fact_saxony"), "lost in the save")
end)

test("HREF-2: the liberator decides loyal or puppet, even if the emperor changes before the boundary", function()
	local m, env = machine()
	env.mkHRE:Add_Faction_Listeners()
	env.mkHRE.factions = { "mk_fact_hre", "mk_fact_bavaria" }
	liberate(m, "mk_fact_saxony", "mk_fact_hre")
	m.set_allied("mk_fact_hre", "mk_fact_saxony", true)
	env.mkHRE.emperor_key = "mk_fact_bavaria"
	turn_end(m, "mk_fact_hre")
	eq(env.mkHRE.factions_to_states.mk_fact_saxony, "loyal")
end)

test("HREF-2: a pending liberation also resolves at the next turn start", function()
	local m, env = machine()
	env.mkHRE:Add_Faction_Listeners()
	env.mkHRE.factions = { "mk_fact_hre", "mk_fact_bavaria" }
	liberate(m, "mk_fact_saxony", "mk_fact_hre")
	turn_start(m, env, "mk_fact_trier")
	ok(env.HasValue(env.mkHRE.factions, "mk_fact_saxony"), "not resolved at the turn start")
	eq(env.errors, {})
end)

test("HREF-2: a pending Frankfurt transfer survives a save and load", function()
	local m, env = machine()
	env.mkHRE:Add_Faction_Listeners()
	env.mkHRE.frankfurt_region_key = "r_2"
	env.FACTION_TURN = "mk_fact_hre"
	env.mkHRE:Replace_Emperor("mk_fact_saxony")
	m.save()
	local m2, env2 = machine()
	env2.mkHRE:Add_Faction_Listeners()
	env2.mkHRE.frankfurt_region_key = "r_2"
	m2.saved = m.saved
	m2.load()
	turn_end(m2, "mk_fact_hre")
	eq(count(m2.log, "transfer_region_to_faction"), 1)
end)

test("HREF-2: in MP Frankfurt goes to a new emperor at the next turn boundary, once, with no timer", function()
	local m, env = machine()
	env.mkHRE:Add_Faction_Listeners()
	env.mkHRE.frankfurt_region_key = "r_2" -- Bavaria's region
	env.FACTION_TURN = "mk_fact_hre"
	env.mkHRE:Replace_Emperor("mk_fact_saxony")
	eq(count(m.log, "add_time_trigger"), 0)
	eq(count(m.log, "transfer_region_to_faction"), 0)
	turn_end(m, "mk_fact_hre")
	eq(entries(m.log, "transfer_region_to_faction"), { { "transfer_region_to_faction", "r_2", "mk_fact_saxony" } })
	turn_end(m, "mk_fact_hre")
	eq(count(m.log, "transfer_region_to_faction"), 1)
end)

test("HREF-2: SP keeps its timer", function()
	local m, env = machine({ multiplayer = false, humans = { mk_fact_bavaria = true } })
	env.mkHRE:Add_Faction_Listeners()
	env.mkHRE.factions = { "mk_fact_hre", "mk_fact_bavaria" }
	liberate(m, "mk_fact_saxony", "mk_fact_hre")
	eq(count(m.log, "add_time_trigger"), 1)
	m.run_timers()
	ok(env.HasValue(env.mkHRE.factions, "mk_fact_saxony"), "SP timer did not resolve it")
end)

-- HREF-4, HREG-1: world-wide checks at "the human's" turn start.

test("HREF-4: the world checks run once per round with two humans", function()
	local m, env = machine()
	env.mkHRE:Add_Faction_Listeners()
	env.mkHRE.emperor_replacement_cooldown = 5
	turn_start(m, env, "mk_fact_bavaria")
	turn_start(m, env, "mk_fact_saxony")
	eq(env.mkHRE.emperor_replacement_cooldown, 4)
	m.set_turn(2)
	turn_start(m, env, "mk_fact_bavaria")
	eq(env.mkHRE.emperor_replacement_cooldown, 3)
	eq(env.errors, {})
end)

local function calls(env, method)
	local n = 0
	local real = env.mkHRE[method]
	env.mkHRE[method] = function(...) n = n + 1; return real(...) end
	return function() return n end
end

test("HREF-4: the empire's membership is checked once per round with two humans", function()
	local m, env = machine()
	env.mkHRE:Add_Faction_Listeners()
	local checks = calls(env, "Check_Factions_In_Empire")
	turn_start(m, env, "mk_fact_bavaria")
	turn_start(m, env, "mk_fact_saxony")
	eq(checks(), 1)
end)

test("HRER-3: reform votes are recalculated once per round with two humans", function()
	local m, env = machine()
	env.mkHRE:Add_Reform_Listeners()
	local checks = calls(env, "Calculate_Reform_Votes")
	turn_start(m, env, "mk_fact_bavaria")
	turn_start(m, env, "mk_fact_saxony")
	eq(checks(), 1)
end)

test("HREG-1: the expansionism bundles are rebuilt once per round with two humans", function()
	local m, env = machine()
	env.mkHRE:Add_Region_Listeners()
	env.mkHRE.regions = { "r_1", "r_2", "r_3", "r_4", "r_5", "r_6" }
	turn_start(m, env, "mk_fact_bavaria")
	local after_first = count(m.log, "remove_effect_bundle")
	ok(after_first > 0, "no check ran")
	turn_start(m, env, "mk_fact_saxony")
	eq(count(m.log, "remove_effect_bundle"), after_first)
end)

-- HREV-2, HREV-3, HREV-4: events for a human emperor.

local function event_machine(opts)
	local m, env = machine(opts)
	env.mkHRE.emperor_key = "mk_fact_bavaria"
	env.mkHRE:Add_Event_Listeners()
	env.find_uicomponent_by_table = function()
		return { GetStateText = function() return "the subject of faction1, number" end, SetStateText = function() end }
	end
	env.Get_DFN_Localisation = function(key) return key end
	return m, env
end

test("HREV-3: a dilemma starting on one machine changes nothing there", function()
	local function run(local_only)
		local m, env = event_machine()
		if local_only then m.fire("DillemaOrIncidentStarted", { string = "mk_dilemma_anything" }) end
		m.set_turn(2)
		turn_start(m, env, "mk_fact_bavaria")
		return m, env
	end
	local a = run(true)
	local b = run(false)
	eq_log(a.draws, b.draws)
	eq_log(a.log, b.log)
end)

test("HREV-2: opening the dilemma panel on one machine draws no model random number", function()
	local m, env = event_machine()
	env.mkHRE:Event_Trigger(IMMEDIACY)
	local draws = #m.draws
	m.fire("PanelOpenedCampaign", { string = "events" })
	eq(#m.draws, draws)
end)

local function saved_timer(m, env, timer)
	m.save()
	m.saved.hre_events_timer = timer
	m.load()
end

test("HREV-3: no new event until the last is answered, as the engine can hold a dilemma for turns (MPC-2)", function()
	local m, env = event_machine()
	env.Does_Faction_Border_Faction = function() return true end
	env.mkHRE:Event_Trigger(IMMEDIACY)
	saved_timer(m, env, 0) -- without the hold, the next turn start picks a new event
	eq(count(m.log, "trigger_dilemma"), 1)
	local draws = #m.draws
	for turn = 2, 8 do
		m.set_turn(turn)
		turn_start(m, env, "mk_fact_bavaria")
	end
	eq(count(m.log, "trigger_dilemma"), 1)
	eq(#m.draws, draws)
	answer(m, "mk_fact_bavaria", IMMEDIACY, 2)
	ok(#m.draws > draws, "no timer drawn at the answer")
	eq(env.errors, {})
end)

test("HREV-3: the hold survives a save and load", function()
	local m, env = event_machine()
	env.mkHRE:Event_Trigger(IMMEDIACY)
	m.save()
	m.saved.hre_events_timer = 0
	local m2, env2 = event_machine()
	m2.saved = m.saved
	m2.load()
	m2.set_turn(3)
	turn_start(m2, env2, "mk_fact_bavaria")
	eq(count(m2.log, "trigger_dilemma"), 0)
	eq(#m2.draws, 0)
	eq(env2.errors, {})
end)

test("HREV-3: an HRE event's panel text only touches that event's dilemma, on the machine showing it", function()
	local m, env = event_machine()
	local lookups = 0
	local find = env.find_uicomponent_by_table
	env.find_uicomponent_by_table = function(...) lookups = lookups + 1; return find(...) end
	env.mkHRE:Event_Trigger(IMMEDIACY)
	m.fire("DillemaOrIncidentStarted", { string = "mpfix_annex_croatia" })
	m.fire("PanelOpenedCampaign", { string = "events" })
	eq(lookups, 0)
	m.fire("DillemaOrIncidentStarted", { string = IMMEDIACY })
	m.fire("PanelOpenedCampaign", { string = "events" })
	ok(lookups > 0, "the event's own text was not rewritten")
end)

test("HREV-3: a late answer to an event counted as lost changes nothing, and starts no timer", function()
	local m, env = event_machine()
	env.mkHRE:Event_Trigger(IMMEDIACY)
	m.set_turn(1 + env.MP_CHOICE_LOST_TURNS)
	turn_start(m, env, "mk_fact_bavaria")
	env.mkHRE.imperial_authority = 50
	local draws = #m.draws
	answer(m, "mk_fact_bavaria", IMMEDIACY, 0)
	eq(env.mkHRE.imperial_authority, 50)
	eq(#m.draws, draws)
end)

test("HREV-3: an event never answered counts as lost, and events resume", function()
	local m, env = event_machine()
	env.mkHRE:Event_Trigger(IMMEDIACY)
	local draws = #m.draws
	m.set_turn(1 + env.MP_CHOICE_LOST_TURNS)
	turn_start(m, env, "mk_fact_bavaria")
	ok(#m.draws > draws, "still waiting")
end)

test("HREV-3: a late answer to a lost event leaves the event that replaced it alone", function()
	local m, env = event_machine()
	env.mkHRE:Event_Trigger("mk_dilemma_hre_noble_conflict")
	m.set_turn(1 + env.MP_CHOICE_LOST_TURNS)
	turn_start(m, env, "mk_fact_bavaria")
	env.mkHRE:Event_Trigger(IMMEDIACY)
	env.mkHRE.imperial_authority = 50
	local draws = #m.draws
	answer(m, "mk_fact_bavaria", "mk_dilemma_hre_noble_conflict", 2)
	eq(env.mkHRE.imperial_authority, 50)
	eq(#m.draws, draws)
	answer(m, "mk_fact_bavaria", IMMEDIACY, 0)
	eq(env.mkHRE.imperial_authority, 65)
	ok(#m.draws > draws, "the event that replaced it was not still open")
end)

test("HREV-4: in MP the listeners register once, so a choice applies once after a human takes the throne", function()
	local m, env = event_machine()
	env.mkHRE:Add_Event_Listeners("mk_fact_saxony")
	env.mkHRE:Add_Event_Listeners("mk_fact_bavaria")
	env.mkHRE.imperial_authority = 50
	env.mkHRE:Event_Trigger(IMMEDIACY)
	answer(m, "mk_fact_bavaria", IMMEDIACY, 0)
	eq(env.mkHRE.imperial_authority, 65)
end)

test("HREV-4: in MP the listeners exist under an AI emperor too, so a human who takes the throne later has them", function()
	local m, env = machine()
	env.mkHRE:Add_Event_Listeners()
	env.mkHRE.emperor_key = "mk_fact_bavaria"
	env.mkHRE.imperial_authority = 50
	env.mkHRE:Event_Trigger(IMMEDIACY)
	answer(m, "mk_fact_bavaria", IMMEDIACY, 0)
	eq(env.mkHRE.imperial_authority, 65)
end)

-- HRE-1, HREF-6, HRED-3, HRER-4, HREG-2: messages.

test("HREG-2: each human member is told of a reconquest, the same on every machine", function()
	local function run(local_faction)
		local m, env = machine({ local_faction = local_faction })
		env.mkHRE.emperor_key = "mk_fact_bavaria"
		env.mkHRE:Region_Reconquered("r_1")
		return m
	end
	local a, b = run("mk_fact_bavaria"), run("mk_fact_saxony")
	eq_log(a.log, b.log)
	eq(count(a.log, "show_message_event"), 2)
end)

test("HREG-2: each human member is told of a loss, the same on every machine", function()
	local function run(local_faction)
		local m, env = machine({ local_faction = local_faction })
		env.mkHRE.emperor_key = "mk_fact_bavaria"
		env.mkHRE:Region_Lost("r_1")
		return m
	end
	local a, b = run("mk_fact_bavaria"), run("mk_fact_saxony")
	eq_log(a.log, b.log)
	eq(count(a.log, "show_message_event"), 2)
end)

test("HREF-6: an AI pretender is announced to every human, the same on every machine", function()
	local function run(local_faction)
		local m, env = machine({ local_faction = local_faction })
		env.mkHRE:Assign_New_Pretender(true)
		return m, env
	end
	local a, env_a = run("mk_fact_bavaria")
	local b = run("mk_fact_saxony")
	eq(env_a.mkHRE.emperor_pretender_key, "mk_fact_sicily")
	eq_log(a.log, b.log)
	eq(count(a.log, "show_message_event"), 2)
end)

test("HREF-6: a human pretender's acceptance is announced to every human, the same on every machine", function()
	local function run(local_faction)
		local m, env = machine({ local_faction = local_faction })
		env.mkHRE:Add_Faction_Listeners()
		env.mkHRE.factions = { "mk_fact_hre", "mk_fact_saxony" } -- Bavaria is outside the empire, so it can be offered
		env.mkHRE.mp_pretender_offer = "mk_fact_bavaria"
		env.mkHRE.mp_pretender_offer_turn = 1
		answer(m, "mk_fact_bavaria", "mk_dilemma_hre_pretender_nomination", 0)
		return m, env
	end
	local a, env_a = run("mk_fact_bavaria")
	local b = run("mk_fact_saxony")
	eq(env_a.mkHRE.emperor_pretender_key, "mk_fact_bavaria")
	eq_log(a.log, b.log)
	eq(count(a.log, "show_message_event"), 2)
end)

local function saved_hre(m)
	local out = {}
	for key, value in pairs(m.saved) do
		if key:find("^mkHRE") then out[key] = value end
	end
	return out
end

test("S-005: a pretender dilemma accepted in MP tells every human, and two machines' state logs are equal", function()
	local function run(local_faction)
		local m, env = machine({ local_faction = local_faction })
		env.mkHRE:Add_Faction_Listeners()
		env.mkHRE.factions = { "mk_fact_hre", "mk_fact_saxony" } -- Bavaria is outside the empire, so it can be offered
		env.mkHRE.mp_pretender_offer = "mk_fact_bavaria"
		env.mkHRE.mp_pretender_offer_turn = 1
		answer(m, "mk_fact_bavaria", "mk_dilemma_hre_pretender_nomination", 0)
		m.save()
		return m, env
	end
	local a, env_a = run("mk_fact_bavaria")
	local b, env_b = run("mk_fact_saxony")
	eq(env_a.mkHRE.emperor_pretender_key, "mk_fact_bavaria")
	eq(env_a.mkHRE.mp_pretender_offer, "nil")
	local told = {}
	for _, e in ipairs(entries(a.log, "show_message_event")) do table.insert(told, e[2]) end
	eq(told, { "mk_fact_bavaria", "mk_fact_saxony" })
	eq(entries(a.log, "force_declare_war"), { { "force_declare_war", "mk_fact_hre", "mk_fact_bavaria" } })
	eq_log(a.log, b.log)
	eq_log(a.draws, b.draws)
	eq(saved_hre(a), saved_hre(b))
	eq(env_a.errors, {})
end)

test("S-005: the Pope naming a pretender in MP tells every human, the same on every machine", function()
	local function run(local_faction)
		local m, env = machine({ local_faction = local_faction })
		ok(env.mkHRE:Pope_Names_Pretender("mk_fact_sicily"), "Sicily not named")
		return m, env
	end
	local a, env_a = run("mk_fact_bavaria")
	local b = run("mk_fact_saxony")
	eq(env_a.mkHRE.emperor_pretender_key, "mk_fact_sicily")
	eq(count(a.log, "show_message_event"), 2)
	eq_log(a.log, b.log)
end)

test("HRED-3: each human member is told of a decree, the same on every machine; a non-member is not", function()
	local function run(local_faction)
		local m, env = machine({ local_faction = local_faction })
		env.mkHRE.factions = { "mk_fact_hre", "mk_fact_bavaria" }
		env.mkHRE:Activate_Decree("hre_decree_imperial_levies")
		return m
	end
	local a, b = run("mk_fact_bavaria"), run("mk_fact_saxony")
	eq_log(a.log, b.log)
	eq(count(a.log, "show_message_event"), 1)
	eq(entries(a.log, "show_message_event")[1][2], "mk_fact_bavaria")
end)

test("HRER-4: each human member is told of a reform, the same on every machine", function()
	local function run(local_faction)
		local m, env = machine({ local_faction = local_faction })
		env.mkHRE:Pass_Reform(2)
		return m
	end
	local a, b = run("mk_fact_bavaria"), run("mk_fact_saxony")
	eq_log(a.log, b.log)
	eq(count(a.log, "show_message_event"), 2)
end)

test("HREF-6: the empire's end is told to every human, the same on every machine", function()
	local function run(local_faction)
		local m, env = machine({ local_faction = local_faction })
		env.mkHRE.factions = {}
		env.mkHRE:Destroyed_Check()
		return m
	end
	local a, b = run("mk_fact_bavaria"), run("mk_fact_saxony")
	eq_log(a.log, b.log)
	eq(count(a.log, "show_message_event"), 2)
end)

test("HRE-1: the intro goes to each human member on a new game, the same on every machine", function()
	local function run(local_faction)
		local m, env = machine({ local_faction = local_faction, new_game = true })
		env.mkHRE.factions = { "mk_fact_hre", "mk_fact_bavaria" }
		env.mkHRE:Intro_Message()
		return m
	end
	local a, b = run("mk_fact_bavaria"), run("mk_fact_saxony")
	eq_log(a.log, b.log)
	eq(count(a.log, "show_message_event"), 1)
end)

test("Messages in SP still go to the local faction only", function()
	local m, env = machine({ multiplayer = false, humans = { mk_fact_bavaria = true } })
	env.mkHRE.emperor_key = "mk_fact_bavaria"
	env.mkHRE:Region_Lost("r_1")
	eq(count(m.log, "show_message_event"), 1)
	eq(entries(m.log, "show_message_event")[1][2], "mk_fact_bavaria")
end)

-- HRED-4: Population runs in MP since its slice B, so HRE calls it as in SP.

test("HRED-4: the final reform applies Population's bundles in MP, as in SP", function()
	local m, env = machine()
	env.POPULATION_REGIONS_POPULATIONS = {} -- always set at require time in game
	env.Apply_Region_Economy_Factionwide = function() table.insert(m.log, { "Apply_Region_Economy_Factionwide" }) end
	env.mkHRE:Pass_Reform(9)
	eq(count(m.log, "Apply_Region_Economy_Factionwide"), 1)
	ok(count(m.log, "apply_effect_bundle_to_region") > 0)
end)

test("HRED-4: a decree refreshes Population in MP, as in SP", function()
	local m, env = machine()
	env.mkHRE:Activate_Decree("hre_decree_imperial_levies")
	env.mkHRE:Deactivate_Decree("hre_decree_imperial_levies")
	eq(count(m.log, "Refresh_Region_Growths_Population"), 2)
	local sp, sp_env = machine({ multiplayer = false, humans = { mk_fact_bavaria = true } })
	sp_env.mkHRE:Activate_Decree("hre_decree_imperial_levies")
	eq(count(sp.log, "Refresh_Region_Growths_Population"), 1)
end)

-- SP regression: the same scenario on 1212's own scripts and on src/ gives the same calls, draws and state.

test("SP: src matches 1212's original through a full run of the changed paths", function()
	local function run(original)
		local m, env = machine({ multiplayer = false, new_game = true, original = original,
			humans = { mk_fact_bavaria = true }, stances = { ["mk_fact_saxony|mk_fact_bavaria"] = 3 } })
		env.mkHRE.emperor_key = "mk_fact_bavaria"
		env.mkHRE.frankfurt_region_key = "r_4" -- Bohemia's: a member other than the new emperor, so the transfer runs
		env.mkHRE.regions = { "r_1", "r_2", "r_3", "r_4", "r_5", "r_6" }
		env.mkHRE.factions_to_states_start = { mk_fact_bavaria = "emperor", mk_fact_saxony = "neutral" }
		env.mkHRE.elector_votes_start = {}
		env.find_uicomponent_by_table = function()
			return { GetStateText = function() return "the subject of faction1, number" end, SetStateText = function() end }
		end
		env.Get_DFN_Localisation = function(key) return key end
		env.Does_Faction_Border_Faction = function() return true end
		env.DFN_Enable_Forming_Kingdoms = function() end
		env.DFN_Disable_Forming_Kingdoms = function() end
		env.DFN_Refresh_Faction_Name = function() end
		env.mkHRE.Add_UI_Listeners = function() end -- builds the panel; no state
		env.Add_HRE_Listeners()
		liberate(m, "mk_fact_trier", "mk_fact_bavaria")
		m.run_timers()
		for turn = 1, 6 do
			m.set_turn(turn)
			turn_start(m, env, "mk_fact_bavaria")
			turn_start(m, env, "mk_fact_saxony")
			turn_end(m, "mk_fact_saxony")
		end
		m.fire("DillemaOrIncidentStarted", { string = IMMEDIACY })
		m.fire("PanelOpenedCampaign", { string = "events" })
		answer(m, "mk_fact_bavaria", IMMEDIACY, 0)
		env.mkHRE:Activate_Decree("hre_decree_imperial_levies")
		env.mkHRE:Region_Reconquered("r_1")
		env.mkHRE:Region_Lost("r_2")
		env.mkHRE:Pass_Reform(1)
		env.mkHRE:Assign_New_Pretender(false)
		env.mkHRE:Replace_Emperor("mk_fact_saxony")
		m.run_timers()
		m.save()
		return m, env
	end
	local a, env_a = run(true)
	local b, env_b = run(false)
	eq(env_a.errors, {})
	eq(env_b.errors, {})
	eq_log(a.log, b.log)
	eq_log(a.draws, b.draws)
	eq(env_a.mkHRE.factions, env_b.mkHRE.factions)
	eq(env_a.mkHRE.factions_to_states, env_b.mkHRE.factions_to_states)
	eq(env_a.mkHRE.elector_factions, env_b.mkHRE.elector_factions)
	eq(env_a.mkHRE.imperial_authority, env_b.mkHRE.imperial_authority)
	ok(#a.draws > 0 and #a.log > 0, "the scenario did nothing")
	eq(count(a.log, "add_time_trigger") > 0, true)
	eq(count(a.log, "transfer_region_to_faction"), 1)
	-- SaveKeyPairTable writes in pairs() order, so compare its entries, not the string.
	local function entries_of(value)
		if type(value) ~= "string" then return value end
		local list = {}
		for entry in value:gmatch("[^;]+") do table.insert(list, entry) end
		table.sort(list)
		return list
	end
	for key, value in pairs(a.saved) do
		if key:find("^mkHRE") or key:find("^hre_") then eq(entries_of(b.saved[key]), entries_of(value), key) end
	end
end)
