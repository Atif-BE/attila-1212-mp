-- Test-trigger pack (src-testtrigger): the HRE test campaign (notes/TEST_CAMPAIGN.md). Host plays the HRE (emperor),
-- client plays Bohemia. The scenarios run on top of 1212's real HRE scripts, loaded after the pack as in scripting.lua.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local HOST, CLIENT = "mk_fact_hre", "mk_fact_bohemia"
local MEMBERS = { "mk_fact_hre", "mk_fact_bavaria", "mk_fact_saxony", "mk_fact_bohemia", "mk_fact_trier", "mk_fact_austria",
	"mk_fact_milan", "mk_fact_genoa", "mk_fact_pisa", "mk_fact_verona", "mk_fact_savoy" }
local SCRIPTS = { "mk1212_mp_testtrigger.lua", "common/mk1212_common.lua", "common/mk1212_vassal_tracking.lua",
	"common/mk1212_mp_choice.lua", "mechanics/hre/mechanics_hre.lua" }

local function machine(opts)
	opts = opts or {}
	local humans = opts.humans or { [HOST] = true, [CLIENT] = true }
	local factions = {}
	for i, key in ipairs(MEMBERS) do
		table.insert(factions, { name = key, human = humans[key], regions = { "att_reg_" .. i }, treasury = 5000, leader_cqi = 100 + i,
			religion = "att_rel_chr_catholic" })
	end
	table.insert(factions, { name = "mk_fact_sicily", regions = { "r_sicily" }, religion = "att_rel_chr_catholic", leader_cqi = 900 })
	table.insert(factions, { name = "mk_fact_france", regions = { "r_france", "r_paris" }, religion = "att_rel_chr_catholic", leader_cqi = 901 })
	local m = Mock.new({ multiplayer = opts.multiplayer ~= false, local_faction = opts.local_faction or HOST, new_game = opts.active ~= false,
		seed = 7, turn = 1, factions = factions, missing_factions = { "nil" } })
	local env = Scenario.load(m, opts.scripts or SCRIPTS)
	if opts.active ~= false then env.MK1212_TESTTRIGGER_ACTIVE = true end
	if opts.saved then m.saved = opts.saved m.load() end
	if opts.tracer ~= false then
		env.MK1212_MP_TRACER_NOTE = function(...) table.insert(m.log, { "MK1212_MP_TRACER_NOTE", ... }) end
	end
	env.script_error = function(msg) table.insert(m.log, { "script_error", msg }) end
	env.FACTIONS_DFN_LEVEL = setmetatable({}, { __index = function() return 1 end })
	env.FACTIONS_TO_FACTIONS_VASSALIZED = {}
	env.FACTION_EXCOMMUNICATED = {}
	if env.mkHRE then
		env.mkHRE.factions_start = env.DeepCopy(MEMBERS)
		env.mkHRE.factions_to_states_start = { mk_fact_hre = "emperor", mk_fact_bavaria = "discontent", mk_fact_saxony = "loyal",
			mk_fact_bohemia = "ambitious", mk_fact_sicily = "pretender" }
		env.mkHRE.elector_votes_start = { mk_fact_hre = "mk_fact_hre", mk_fact_bavaria = "mk_fact_sicily", mk_fact_saxony = "mk_fact_hre",
			mk_fact_bohemia = "mk_fact_bohemia", mk_fact_trier = "mk_fact_sicily" }
		env.mkHRE.historical_electors = { "mk_fact_bohemia", "mk_fact_trier", "mk_fact_saxony" }
		env.mkHRE.regions = { "att_reg_1", "att_reg_2", "att_reg_3", "att_reg_4", "att_reg_5", "att_reg_6" }
		env.mkHRE.frankfurt_region_key = "att_reg_1"
		env.mkHRE.regions_to_images = setmetatable({}, { __index = function(_, k) return k end })
		env.mkHRE.region_image_faction_pip_locations = setmetatable({}, { __index = function() return { 0, 0 } end })
	end
	env.DebugLog = function() end
	local stub
	stub = setmetatable({}, { __index = function(_, method)
		if method == "Position" or method == "Bounds" then return function() return 0, 0 end end
		if method == "ChildCount" then return function() return 0 end end
		if method == "CurrentState" then return function() return "active" end end
		if method == "Id" or method == "GetStateText" or method == "GetTooltipText" then return function() return "" end end
		return function() return stub end
	end })
	env.UIComponent = function() return stub end
	env.UI_LOCALISATION = setmetatable({}, { __index = function(_, k) return k end })
	env.REGIONS_NAMES_LOCALISATION = setmetatable({}, { __index = function(_, k) return k end })
	env.NAMES_TO_LOCALISATION = {}
	env.FACTIONS_WITH_IMAGES = {}
	env.FACTIONS_WITH_LEADER_IMAGES = {}
	env.POPULATION_REGIONS_POPULATIONS = {}
	env.POPULATION_FACTION_TOTAL_POPULATIONS = {}
	env.Round_Number_Text = tostring
	env.Get_DFN_Localisation = function(key) return key end
	env.Does_Faction_Border_Faction = function() return true end
	env.DFN_Enable_Forming_Kingdoms = function() end
	env.DFN_Disable_Forming_Kingdoms = function() end
	env.DFN_Refresh_Faction_Name = function() end
	env.Refresh_Region_Growths_Population = function() end
	env.Apply_Region_Economy_Factionwide = function() end
	env.SetFactionsHostile = function() end
	env.SetFactionsNeutral = function() end
	if env.Add_HRE_Listeners then env.Add_HRE_Listeners() end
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

-- One round: the two humans, then two AI factions.
local function play(m, env, turn)
	m.set_turn(turn)
	for _, key in ipairs({ HOST, CLIENT, "mk_fact_saxony", "mk_fact_france" }) do
		turn_start(m, env, key)
		turn_end(m, key)
	end
end

local function notes(m, name)
	local out = {}
	for _, e in ipairs(m.log) do
		if e[1] == "MK1212_MP_TRACER_NOTE" and e[2] == "scenario" and (name == nil or e[3] == name) then
			table.insert(out, { select(3, unpack(e)) })
		end
	end
	return out
end

local function has_note(m, name, field)
	for _, n in ipairs(notes(m, name)) do
		for i = 2, #n do
			if n[i] == field then return true end
		end
	end
	return false
end

local function count(log, name)
	local n = 0
	for _, e in ipairs(log) do
		if e[1] == name then n = n + 1 end
	end
	return n
end

local function pass_allowed(env)
	local h = env.mkHRE
	return h.imperial_authority == h.reform_cost and #h.reforms_votes >= math.ceil((#h.factions - 1) / 2)
end

-- Safety

test("added to an existing campaign (no turn 1 with the pack), it does nothing", function()
	local m, env = machine({ active = false })
	m.set_turn(3)
	env.MK1212_TESTTRIGGER_ACTIVE = false
	local before = env.mkHRE.imperial_authority
	play(m, env, 3)
	play(m, env, 4)
	eq(notes(m), {})
	eq(env.mkHRE.emperor_key, HOST)
	eq(env.mkHRE.imperial_authority >= before, true)
	ok(env.mkHRE.imperial_authority ~= 100 or before == 100, "authority forced")
end)

test("a campaign started with the pack stays active across a save and load, and a done scenario stays done", function()
	local m, env = machine({ active = false })
	env.MK1212_TESTTRIGGER_ACTIVE = false
	play(m, env, 1)
	play(m, env, 2)
	eq(env.MK1212_TESTTRIGGER_ACTIVE, true)
	ok(has_note(m, "hre_reform_ready", "done"), "turn 2 did not run")
	m.save()
	local m2, env2 = machine({ active = false, saved = m.saved })
	eq(env2.MK1212_TESTTRIGGER_ACTIVE, true)
	eq(env2.MK1212_TESTTRIGGER_DONE.hre_reform_ready, true)
	play(m2, env2, 2)
	eq(notes(m2, "hre_reform_ready"), {})
end)

test("the old scenarios are gone: no region transfer, vassal, favour or crusade date change on turns 1-8", function()
	local m, env = machine()
	env.NEXT_CRUSADE_MESSAGE_TURN, env.NEXT_CRUSADE_START_TURN, env.CURRENT_CRUSADE = 7, 11, 4
	for turn = 1, 8 do play(m, env, turn) end
	eq({ env.NEXT_CRUSADE_MESSAGE_TURN, env.NEXT_CRUSADE_START_TURN }, { 7, 11 })
	eq(count(m.log, "force_make_vassal"), 0)
	for _, name in ipairs({ "kpol2_regions", "pfav7_favour", "com6_transfer", "annex1_vassal", "annex1_record", "annex1_ready", "stop1_separatist_region" }) do
		eq(notes(m, name), {}, name)
	end
end)

test("scenarios do not raise when the tracer is not installed", function()
	local m, env = machine({ tracer = false })
	for turn = 1, 8 do play(m, env, turn) end
	eq(env.mkHRE.current_reform, 8)
end)

test("without HRE (destroyed) each scenario is skipped and says so", function()
	local m, env = machine()
	env.mkHRE.destroyed = true
	for turn = 1, 7 do play(m, env, turn) end
	for _, name in ipairs({ "hre_reform_ready", "hre_decree_ready", "hre_election", "hre_new_emperor_decree_ready", "hre_pretender", "hre_last_reform_ready" }) do
		ok(has_note(m, name, "no_hre"), name)
	end
end)

-- The HRE state line

test("each human turn start notes the HRE state; AI turn starts don't", function()
	local m, env = machine()
	play(m, env, 1)
	local states = notes(m, "hre_state")
	eq(#states, 2)
	eq(states[1][2], "emperor=" .. HOST)
	ok(has_note(m, "hre_state", "human_votes=mk_fact_hre>mk_fact_hre;mk_fact_bohemia>mk_fact_bohemia"), "human votes")
	ok(has_note(m, "hre_state", "frankfurt=" .. HOST), "frankfurt owner")
end)

-- The turns

test("turn 2: AI members become puppets and authority is full, so the human emperor's reform button can pass", function()
	local m, env = machine()
	play(m, env, 1)
	ok(not pass_allowed(env), "already passable on turn 1")
	play(m, env, 2)
	eq(env.mkHRE:Get_Faction_State("mk_fact_bavaria"), "puppet")
	eq(env.mkHRE:Get_Faction_State(CLIENT) == "puppet", false)
	ok(pass_allowed(env), "the reform can't be passed")
	env.FACTION_TURN = HOST
	env.HRE_MP_Reform(HOST, { reform = "1" })
	eq(env.mkHRE.current_reform, 1)
end)

test("turn 3: authority is full again, so the emperor can issue a decree", function()
	local m, env = machine()
	for turn = 1, 2 do play(m, env, turn) end
	env.FACTION_TURN = HOST
	env.HRE_MP_Reform(HOST, { reform = "1" })
	eq(env.mkHRE.imperial_authority, 0)
	play(m, env, 3)
	eq(env.mkHRE.imperial_authority, 100)
	env.FACTION_TURN = HOST
	env.HRE_MP_Decree(HOST, { decree = "hre_decree_imperial_levies" })
	eq(env.mkHRE.active_decree, "hre_decree_imperial_levies")
end)

test("turn 4: after reform 1, a forced election makes the human member emperor; Frankfurt goes to them at the same turn start", function()
	local m, env = machine()
	for turn = 1, 2 do play(m, env, turn) end
	env.FACTION_TURN = HOST
	env.HRE_MP_Reform(HOST, { reform = "1" })
	play(m, env, 3)
	eq(env.mkHRE.current_reform, 1)
	eq(env.mkHRE.emperor_pretender_key, "mk_fact_sicily")
	m.set_turn(4)
	local before = #m.log
	turn_start(m, env, HOST)
	eq(env.mkHRE.emperor_key, CLIENT)
	eq(env.mkHRE.emperor_pretender_key, "nil")
	ok(has_note(m, "hre_election", "new_emperor=" .. CLIENT), "result not noted")
	local transferred, peace = false, false
	for i = before + 1, #m.log do
		local e = m.log[i]
		if e[1] == "transfer_region_to_faction" and e[2] == "att_reg_1" and e[3] == CLIENT then transferred = true end
		if e[1] == "force_diplomacy" and e[2] == CLIENT and e[3] == "mk_fact_sicily" and e[4] == "peace" then peace = true end
	end
	ok(transferred, "Frankfurt not handed to the new emperor at the host's turn start")
	ok(peace, "the vanquish's peace is not between the new emperor and the pretender")
end)

test("turn 4: with no human member besides the emperor, the election is skipped and says so", function()
	local m, env = machine({ humans = { [HOST] = true } })
	for turn = 1, 4 do play(m, env, turn) end
	eq(env.mkHRE.emperor_key, HOST)
	ok(has_note(m, "hre_election", "no_human_member_but_the_emperor"), "no skip note")
end)

test("turn 2: the client's vote, back and reform vote, and turn 5's cast-then-withdraw by the host, all act", function()
	local m, env = machine()
	for turn = 1, 2 do play(m, env, turn) end
	env.FACTION_TURN = CLIENT
	env.HRE_MP_Vote(CLIENT, { candidate = "mk_fact_saxony" })
	eq(env.mkHRE.elector_votes[CLIENT], "mk_fact_saxony")
	env.mkHRE.elector_votes.mk_fact_trier = "mk_fact_hre"
	env.HRE_MP_Back(CLIENT, { faction = "mk_fact_trier" })
	eq(env.mkHRE.elector_votes[CLIENT], "mk_fact_hre")
	env.HRE_MP_Reform_Vote(CLIENT, { reform = "1", support = "yes" })
	ok(env.HasValue(env.mkHRE.reforms_votes, CLIENT), "reform vote not cast")
	for turn = 3, 5 do play(m, env, turn) end
	env.FACTION_TURN = HOST
	local reform = tostring(env.mkHRE.current_reform + 1)
	env.HRE_MP_Reform_Vote(HOST, { reform = reform, support = "yes" })
	ok(env.HasValue(env.mkHRE.reforms_votes, HOST), "host's reform vote not cast")
	env.HRE_MP_Reform_Vote(HOST, { reform = reform, support = "no" })
	ok(not env.HasValue(env.mkHRE.reforms_votes, HOST), "host's reform vote not withdrawn")
end)

test("turn 5: the new emperor has full authority for a decree; turn 6: a new pretender is named against them, with the mission", function()
	local m, env = machine()
	for turn = 1, 5 do play(m, env, turn) end
	eq(env.mkHRE.imperial_authority, 100)
	env.FACTION_TURN = CLIENT
	env.HRE_MP_Decree(CLIENT, { decree = "hre_decree_promote_commerce" })
	eq(env.mkHRE.active_decree, "hre_decree_promote_commerce")
	play(m, env, 6)
	ok(env.mkHRE.emperor_pretender_key ~= "nil", "no pretender")
	ok(not env.HasValue(env.mkHRE.factions, env.mkHRE.emperor_pretender_key), "a member was made pretender")
	ok(count(m.log, "force_declare_war") > 0, "no war on the emperor")
	play(m, env, 7)
	local missions = 0
	for _, e in ipairs(m.log) do
		if e[1] == "trigger_mission" and e[2] == CLIENT and e[3] == "mk_mission_story_hre_survive_pretender" then missions = missions + 1 end
	end
	eq(missions, 1)
	eq(env.mkHRE.emperor_mission_win_turn ~= 10, true)
end)

test("turn 7: the reform before the last, full authority and puppets, so the emperor can pass reform 9; human members stay", function()
	local m, env = machine()
	for turn = 1, 7 do play(m, env, turn) end
	eq(env.mkHRE.current_reform, 8)
	ok(pass_allowed(env), "reform 9 can't be passed")
	env.FACTION_TURN = CLIENT
	env.HRE_MP_Reform(CLIENT, { reform = "9" })
	eq(env.mkHRE.current_reform, 9)
	for _, e in ipairs(m.log) do
		if e[1] == "grant_faction_handover" then ok(e[3] ~= HOST, "the human member was annexed") end
	end
	ok(count(m.log, "grant_faction_handover") > 0, "no AI member annexed")
end)

test("the whole campaign gives the same log, draws and HRE state on both machines", function()
	local function run(local_faction)
		local m, env = machine({ local_faction = local_faction })
		for turn = 1, 8 do
			play(m, env, turn)
			if turn == 2 then env.FACTION_TURN = HOST; env.HRE_MP_Reform(HOST, { reform = "1" }) end
		end
		local h = env.mkHRE
		return m, { h.emperor_key, h.emperor_pretender_key, h.current_reform, h.imperial_authority, h.active_decree,
			env.DeepCopy(h.reforms_votes), env.DeepCopy(h.elector_votes), env.DeepCopy(h.factions_to_states) }
	end
	local hm, hstate = run(HOST)
	local cm_, cstate = run(CLIENT)
	eq_log(cm_.log, hm.log)
	eq(cm_.draws, hm.draws)
	eq(cstate, hstate)
end)
