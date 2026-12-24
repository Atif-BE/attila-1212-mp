-- Test-trigger pack (src-testtrigger): the session scenarios of notes/TEST_CAMPAIGN.md. France (host) and Pisa (client) play a throwaway
-- campaign; the pack brings the Pope, the College, a crusade, Rome, an HRE election and the Pope's pretender within the first turns by
-- setting the features' own state or calling their own entry functions at a human turn start. The machines here run the real Pope,
-- College, favour, crusade and HRE scripts, so the tests show the features' own code taking over after the trigger.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local FRANCE, PISA, PAPACY, SICILY, EMPEROR, BAVARIA, SAXONY, AYYUBIDS, JERUSALEM, POLAND = "mk_fact_france", "mk_fact_pisa", "mk_fact_papacy",
	"mk_fact_sicily", "mk_fact_hre", "mk_fact_bavaria", "mk_fact_saxony", "mk_fact_ayyubids", "mk_fact_jerusalem", "mk_fact_poland"
local CATHOLIC, ISLAM = "att_rel_chr_catholic", "att_rel_semitic_paganism"
local ROME, FIORENTIA, NEAPOLIS, FRANKFURT = "att_reg_italia_roma", "att_reg_italia_fiorentia", "att_reg_italia_neapolis", "att_reg_germania_uburzis"
local ROUND = { FRANCE, PISA, PAPACY, SICILY, EMPEROR, BAVARIA, SAXONY, POLAND, AYYUBIDS, JERUSALEM }
local MEMBERS = { EMPEROR, PISA, SAXONY }
local MONEY_DILEMMA = "mpfix_ask_pope_for_money"
local NOMINATION = "mk_dilemma_hre_pretender_nomination"

local MISSING_REGIONS = { "att_reg_gallaecia_bracara", "att_reg_liguria_segusio", "att_reg_liguria_genua", "att_reg_liguria_mediolanum",
	"att_reg_venetia_ravenna", "att_reg_venetia_verona", "att_reg_aquitania_elusa", "att_reg_britannia_superior_londinium",
	"att_reg_carthaginensis_toletum", "att_reg_lugdunensis_turonum", "att_reg_tarraconensis_tarraco", "att_reg_thracia_constantinopolis",
	"att_reg_macedonia_thessalonica", "att_reg_baetica_corduba", "att_reg_africa_carthago", "att_reg_britannia_inferior_lindum" }

local ADJACENCY = {
	[ROME] = { FIORENTIA, NEAPOLIS },
	[FIORENTIA] = { ROME },
	r_bav_2 = { "r_reb_1", "r_sax_1", "r_pol_1" },
	r_pol_1 = { "r_bav_2" },
	r_bav_1 = { "r_pol_1" },
}

local function world(opts)
	opts = opts or {}
	local bavaria_regions = opts.bavaria_regions or { "r_bav_1", "r_bav_2" }
	return {
		{ name = FRANCE, human = true, religion = CATHOLIC, leader_cqi = 1, treasury = 10000, regions = { "att_reg_gallia_lutetia" } },
		{ name = PISA, human = true, religion = CATHOLIC, leader_cqi = 2, treasury = 10000, regions = { FIORENTIA, "att_reg_mediterraneus_occidentalis_caralis" } },
		{ name = PAPACY, religion = CATHOLIC, leader_cqi = 3, regions = { ROME } },
		{ name = SICILY, religion = CATHOLIC, leader_cqi = 4, treasury = 100000, regions = { NEAPOLIS } },
		{ name = EMPEROR, religion = CATHOLIC, leader_cqi = 5, regions = { FRANKFURT, "r_hre_2" } },
		{ name = BAVARIA, religion = CATHOLIC, leader_cqi = 6, regions = bavaria_regions, governors = opts.governors or { r_bav_2 = 901 } },
		{ name = SAXONY, religion = CATHOLIC, leader_cqi = 8, regions = { "r_sax_1" } },
		{ name = POLAND, religion = CATHOLIC, leader_cqi = 10, regions = { "r_pol_1" } },
		{ name = AYYUBIDS, religion = ISLAM, leader_cqi = 7, regions = { "att_reg_aegyptus_alexandria", "att_reg_aegyptus_oxyrhynchus",
			"att_reg_palaestinea_aelia_capitolina" } },
		{ name = JERUSALEM, religion = CATHOLIC, leader_cqi = 9, regions = { "att_reg_syria_antiochia" } },
	}
end

local function ordered_pairs(reverse)
	return function(t)
		local keys = {}
		for k in next, t do table.insert(keys, k) end
		table.sort(keys, function(a, b)
			if reverse then return tostring(a) > tostring(b) end
			return tostring(a) < tostring(b)
		end)
		local i = 0
		return function()
			i = i + 1
			if keys[i] ~= nil then return keys[i], t[keys[i]] end
		end, t, nil
	end
end

-- opts.features = false: the pack alone, with no Pope, College, crusade or HRE script loaded. opts.pack = false: no pack at all.
local function machine(opts)
	opts = opts or {}
	local m = Mock.new({ multiplayer = true, local_faction = opts.local_faction or FRANCE, turn = opts.turn or 1, seed = opts.seed or 7,
		factions = opts.factions or world(opts), adjacency = ADJACENCY, missing_regions = MISSING_REGIONS, rebel_regions = opts.rebel_regions, missing_factions = { "nil" } })
	m.cm.make_region_visible_in_shroud = function() end
	m.cm.ui_root = function() return { Find = function() return nil end } end
	local scripts = { "mk1212_mp_testtrigger.lua", "common/mk1212_common.lua" }
	local modules = {}

	if opts.features ~= false then
		scripts = { "mk1212_mp_testtrigger.lua", "common/mk1212_common.lua", "common/mk1212_vassal_tracking.lua", "common/mk1212_mp_choice.lua",
			"mechanics/pope/mechanics_pope.lua", "mechanics/hre/mechanics_hre.lua" }
		modules["mechanics/pope/mechanics_pope_ui"] = function(env)
			env.Open_Conclave_Panel_Pope_UI = function() return false end
			env.Remove_Conclave_Panel_Pope_UI = function() end
			env.Add_Pope_UI_MP_Listeners = function() end
			env.Add_Pope_UI_Listeners = function() end
		end
	end

	if opts.pack == false then table.remove(scripts, 1) end

	local env = Scenario.load(m, scripts, { modules = modules })
	if opts.region_transfer ~= false then env.MK1212_TESTTRIGGER_REGION_TRANSFER = true end
	if not opts.quick then env.MK1212_TESTTRIGGER_QUICK = false end
	env.script_error = function(msg) table.insert(m.log, { "script_error", msg }) end
	if opts.pairs then env.pairs = ordered_pairs(opts.pairs == "reverse") end
	if opts.tracer ~= false then
		env.MK1212_MP_TRACER_NOTE = function(...) table.insert(m.log, { "MK1212_MP_TRACER_NOTE", ... }) end
	end
	m.env = env

	if opts.saved then
		for k, v in pairs(opts.saved) do m.saved[k] = v end
		m.load()
	end

	if opts.features ~= false then
		for _, name in ipairs({ "Register_Decision", "Add_Decision", "Enable_Decision", "Disable_Decision", "Remove_Decision" }) do
			env[name] = function(key, faction_name) table.insert(m.log, { name, key, faction_name }) end
		end
		env.Decision_MP_Offer = function(faction_name, key, data)
			table.insert(m.log, { "Decision_MP_Offer", faction_name, key })
			return true
		end
		env.FACTIONS_DFN_LEVEL = {}
		env.FACTIONS_TO_FACTIONS_VASSALIZED = {}
		env.Get_DFN_Localisation = function(key) return key end
		env.SpawnValidSettlement = function() return false end
		env.Cutscene_Play = function() end
		env.Increase_Character_Nickname_Stat = function() end
		env.UpdateUnitInformationPanel = function() end
		env.SetUnitInformationPanelVisible = function() end
		env.UI_LOCALISATION = setmetatable({}, { __index = function(_, k) return k end })
		env.UNIT_NAMES_LOCALISATION = {}
		env.errors = {}
		env.DebugLog = function(msg)
			if msg:find("Error") or msg:find("failed") then table.insert(env.errors, msg) end
		end
		env.Refresh_Region_Growths_Population = function() end

		env.mkHRE.factions_start = env.DeepCopy(MEMBERS)
		env.mkHRE.factions_to_states_start = { [EMPEROR] = "emperor", [PISA] = "discontent", [SAXONY] = "loyal" }
		env.mkHRE.elector_votes_start = {}
		env.mkHRE.historical_electors = { SAXONY, PISA }
		env.mkHRE.regions = {}
		if not opts.saved then env.mkHRE.factions = env.DeepCopy(MEMBERS) end
		env.mkHRE:Add_Faction_Listeners()
		env.Add_MK1212_Common_Listeners()
		env.Add_Pope_Listeners()
		m.ui_created()
		m.first_tick()

		if not opts.saved then
			for _, name in ipairs({ FRANCE, PISA, SICILY, EMPEROR, BAVARIA, SAXONY, POLAND, JERUSALEM }) do env.FACTION_POPE_FAVOUR[name] = 5 end
			for _, c in next, env.COLLEGE_OF_CARDINALS do c.death_turn = math.max(c.death_turn, 200) end
		end
	end

	if opts.active ~= false then env.MK1212_TESTTRIGGER_ACTIVE = true end
	for i = #m.log, 1, -1 do m.log[i] = nil end
	return m, env
end

local function faction(m, key) return m.cm:model():world():faction_by_key(key) end

local function turn_start(m, key)
	local f = faction(m, key)
	table.insert(m.log, { "turn_start", key })
	m.fire("FactionTurnStart", { faction = function() return f end })
end

local function turn_end(m, key)
	local f = faction(m, key)
	table.insert(m.log, { "turn_end", key })
	m.fire("FactionTurnEnd", { faction = function() return f end })
end

local function round(m, turn, order)
	m.set_turn(turn)
	for _, key in ipairs(order or ROUND) do
		turn_start(m, key)
		turn_end(m, key)
	end
end

local function rounds(m, from, to, order)
	for turn = from, to do round(m, turn, order) end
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

local function entries(log, name)
	local out = {}
	for _, e in ipairs(log) do
		if e[1] == name then table.insert(out, e) end
	end
	return out
end

local function last_note(m, name)
	local list = notes(m, name)
	return list[#list]
end

local function no_natural_succession(env)
	env.CURRENT_POPE = #env.POPE_LIST + 1
	env.LAST_POPE = 1000
end

local function supporters(env, key)
	return env.Count_Faction_Supporters_Pope_College(key)
end

-- The new HRE emperor's event timer calls random_number with its bounds reversed, in 1212's own code: it fails the same way on every PC.
local function script_errors(m)
	local out = {}
	for _, e in ipairs(entries(m.log, "script_error")) do
		if not tostring(e[2]):find("random_number: min is not an integer less than max", 1, true) then table.insert(out, e) end
	end
	return out
end

local SCENARIO_NAMES = { "college_ready", "pope_money", "region_transfer", "pope_succession", "crusade_ready", "rome_ready", "hre_election", "hre_pretender" }

-- Safety

test("added to an existing campaign (no turn 1 with the pack), it does nothing: the log and draws are those of a campaign without the pack", function()
	local m, env = machine({ active = false })
	env.MK1212_TESTTRIGGER_ACTIVE = false
	rounds(m, 2, 9)
	local plain = machine({ pack = false })
	rounds(plain, 2, 9)
	eq(notes(m), {})
	eq_log(m.log, plain.log)
	eq_log(m.draws, plain.draws)
	eq(env.CURRENT_POPE, 1)
end)

test("a campaign that has the pack from turn 1 turns it on by itself", function()
	local m, env = machine({ active = false })
	env.MK1212_TESTTRIGGER_ACTIVE = false
	round(m, 1)
	eq(env.MK1212_TESTTRIGGER_ACTIVE, true)
	round(m, 2)
	eq(#notes(m, "college_ready") > 0, true)
end)

test("without the Pope, College, crusade and HRE scripts every scenario skips with a note and nothing raises", function()
	local m = machine({ features = false })
	rounds(m, 1, 11, { FRANCE, PISA, PAPACY })
	local skipped = {}
	for _, e in ipairs(notes(m)) do
		eq(e[2] ~= "error", true, tostring(e[1]) .. " " .. tostring(e[2]) .. " " .. tostring(e[3]))
		if e[2] == "skipped" then skipped[e[1]] = e[3] end
	end
	eq(skipped, { college_ready = "no_pope", pope_money = "no_pope", pope_succession = "no_pope",
		crusade_ready = "no_crusades", rome_ready = "no_pope", hre_election = "no_hre", hre_pretender = "no_hre" })
end)

test("scenarios do not raise when the tracer is not installed", function()
	local m = machine({ tracer = false })
	rounds(m, 1, 10)
	eq(script_errors(m), {})
	eq(#entries(m.log, "treasury_mod") > 0, true)
end)

-- Turn 2, college_ready

test("turn 2: every Catholic human has two cardinals and 40000 gold, and Sicily two cardinals so that an offer of votes comes", function()
	local m, env = machine()
	round(m, 1)
	eq(supporters(env, PISA), 0)
	eq(supporters(env, FRANCE), 2)
	eq(supporters(env, SICILY), 1)
	round(m, 2)
	eq(supporters(env, FRANCE), 2)
	eq(supporters(env, PISA), 2)
	eq(supporters(env, SICILY), 2)
	local gold = {}
	for _, e in ipairs(entries(m.log, "treasury_mod")) do
		if e[3] == 40000 then table.insert(gold, e[2]) end
	end
	eq(gold, { FRANCE, PISA })
	eq(notes(m, "college_ready"), {
		{ "college_ready", "begin" },
		{ "college_ready", "human=" .. FRANCE, "cardinals_given=0", "cardinals=2", "gold=40000" },
		{ "college_ready", "human=" .. PISA, "cardinals_given=2", "cardinals=2", "gold=40000" },
		{ "college_ready", "realm=" .. SICILY, "cardinals_given=1", "cardinals=2" },
		{ "college_ready", "done" },
	})
	round(m, 3)
	eq(#notes(m, "college_ready"), 5)
end)

test("turn 2: only ordinary cardinals who will live through the test are given: no Pope-to-be, priest or dying man", function()
	local m, env = machine()
	round(m, 1)
	for _, c in next, env.COLLEGE_OF_CARDINALS do c.death_turn = 3 end
	round(m, 2)
	eq(supporters(env, PISA), 0)
	eq(supporters(env, SICILY), 1)
	local m2, env2 = machine()
	round(m2, 1)
	env2.COLLEGE_OF_CARDINALS.card_1.cqi = "501"
	env2.COLLEGE_OF_CARDINALS.card_2.pope = 3
	round(m2, 2)
	local given = {}
	for id, c in next, env2.COLLEGE_OF_CARDINALS do
		if c.support == PISA then table.insert(given, id) end
	end
	table.sort(given)
	eq(given, { "card_3", "card_4" })
end)

-- Turn 3, pope_money and region_transfer

test("turn 3: the first Catholic human's favour goes to 9 and 1212's own turn start offers it the money, once, whoever moves first", function()
	for _, order in ipairs({ ROUND, { PISA, FRANCE, PAPACY, SICILY } }) do
		local m, env = machine()
		rounds(m, 1, 3, order)
		eq(env.FACTION_POPE_FAVOUR[FRANCE], 9)
		eq(env.FACTION_POPE_FAVOUR[PISA], 5)
		eq(entries(m.log, "Decision_MP_Offer"), { { "Decision_MP_Offer", FRANCE, MONEY_DILEMMA } })
		eq(notes(m, "pope_money"), { { "pope_money", "begin" }, { "pope_money", "human=" .. FRANCE, "favour=9" }, { "pope_money", "done" } })
		eq(script_errors(m), {})
	end
end)

test("turn 3: an excommunicated human is skipped, and a vacant See ends the scenario, with a note", function()
	local m, env = machine()
	rounds(m, 1, 2)
	env.FACTION_EXCOMMUNICATED[FRANCE] = true
	round(m, 3)
	eq(env.FACTION_POPE_FAVOUR[PISA], 9)
	eq(env.FACTION_POPE_FAVOUR[FRANCE], 5)
	local m2, env2 = machine()
	rounds(m2, 1, 2)
	env2.CONCLAVE_VACANCY_TURN = 2
	round(m2, 3)
	eq(env2.FACTION_POPE_FAVOUR[FRANCE], 5)
	eq(last_note(m2, "pope_money"), { "pope_money", "gave_up", "see_vacant" })
end)

test("turn 3: a region of an AI outside the HRE and not allied to a human goes to its neighbour after 1212's turn start without the pack asking the engine about governors, and a governor's immortality ends at that human's turn end", function()
	local m = machine()
	rounds(m, 1, 2)
	local from = #m.log
	round(m, 3, { FRANCE })
	local log = {}
	for i = from + 1, #m.log do
		local e = m.log[i]
		if e[1] == "set_character_immortality" or e[1] == "transfer_region_to_faction" or e[1] == "turn_start" or e[1] == "turn_end" then table.insert(log, e) end
	end
	eq(log, {
		{ "turn_start", FRANCE },
		{ "set_character_immortality", "character_cqi:901", true },
		{ "transfer_region_to_faction", "r_bav_2", POLAND },
		{ "turn_end", FRANCE },
		{ "set_character_immortality", "character_cqi:901", false },
	})
	eq(last_note(m, "region_transfer"), { "region_transfer", "done" })
	eq(notes(m, "region_transfer")[2], { "region_transfer", "region=r_bav_2", "from=" .. BAVARIA, "to=" .. POLAND })
	eq(#m.env.TEMP_IMMORTAL_CHARACTERS, 0)
	round(m, 4)
	eq(#entries(m.log, "transfer_region_to_faction"), 1)
end)

test("region_transfer is off unless switched on: no transfer and no note, while the other scenarios run", function()
	local m, env = machine({ region_transfer = false })
	rounds(m, 1, 7)
	for _, e in ipairs(entries(m.log, "transfer_region_to_faction")) do ok(e[2] ~= "r_bav_2", "r_bav_2 was handed over") end
	eq(notes(m, "region_transfer"), {})
	eq(env.MK1212_TESTTRIGGER_DONE.region_transfer, nil)
	eq(last_note(m, "pope_money"), { "pope_money", "done" })
end)

test("turn 3: a neighbouring region held by rebels is passed over, and the rebels are never looked up as a faction", function()
	local m = machine({ rebel_regions = { "r_reb_1" } })
	m.set_allied(POLAND, FRANCE, true)
	rounds(m, 1, 3)
	eq(entries(m.log, "transfer_region_to_faction"), {})
	eq(last_note(m, "region_transfer"), { "region_transfer", "waiting", "no_region" })
end)

test("turn 3: the transfer is not postponed by a stale FACTION_TURN, and runs after FactionTurnStart_Global whoever moved last", function()
	local m, env = machine()
	rounds(m, 1, 2)
	env.FACTION_TURN = BAVARIA
	round(m, 3, { FRANCE })
	eq(env.REGION_TO_TRANSFER, nil)
	eq(#entries(m.log, "transfer_region_to_faction"), 1)
end)

test("turn 3: no region to hand over yet waits and tries at each next turn to turn 6, then gives up", function()
	local m = machine({ bavaria_regions = { "r_bav_1" } })
	rounds(m, 1, 6)
	eq(entries(m.log, "transfer_region_to_faction"), {})
	local waiting, gave_up = 0, 0
	for _, e in ipairs(notes(m, "region_transfer")) do
		if e[2] == "waiting" then waiting = waiting + 1 end
		if e[2] == "gave_up" then gave_up = gave_up + 1 end
	end
	eq({ waiting, gave_up }, { 3, 1 })
	eq(last_note(m, "region_transfer"), { "region_transfer", "gave_up", "no_region" })
	round(m, 7)
	eq(#notes(m, "region_transfer"), 8)
end)

test("turn 3: never a capital, an HRE member's region, a human's ally, a region with no neighbour of another AI", function()
	local capital = machine()
	rounds(capital, 1, 3)
	eq(entries(capital.log, "transfer_region_to_faction"), { { "transfer_region_to_faction", "r_bav_2", POLAND } })
	local lonely = machine({ bavaria_regions = { "r_bav_1", "r_bav_3" } })
	rounds(lonely, 1, 3)
	eq(entries(lonely.log, "transfer_region_to_faction"), {})
	local allied = machine({ factions = (function()
		local f = world()
		f[1].allies = { BAVARIA }
		return f
	end)() })
	rounds(allied, 1, 3)
	eq(entries(allied.log, "transfer_region_to_faction"), {})
	local member = machine()
	member.env.mkHRE.factions = { EMPEROR, PISA, SAXONY, POLAND }
	rounds(member, 1, 3)
	eq(entries(member.log, "transfer_region_to_faction"), {})
end)

-- Turn 4, pope_succession

test("turn 4: the Pope's time is up at the first human's turn start: the See is vacant and the humans are told and offered votes", function()
	local m, env = machine()
	rounds(m, 1, 3)
	eq(env.CURRENT_POPE, 1)
	round(m, 4, { FRANCE, PISA })
	eq(env.CURRENT_POPE, 2)
	eq(env.LAST_POPE, 4)
	eq(env.CONCLAVE_VACANCY_TURN, 4)
	eq(env.Is_Sede_Vacante_Pope_College(), true)
	eq(notes(m, "pope_succession")[2][1], "pope_succession")
	eq(notes(m, "pope_succession")[2][2], "pope=2")
	eq(notes(m, "pope_succession")[2][3], "vacant=true")
	eq(entries(m.log, "kill_character"), {})
	local told = {}
	for _, e in ipairs(entries(m.log, "show_message_event")) do
		if e[3] == "message_event_text_text_mk_event_pope_sede_vacante_title" then table.insert(told, e[2]) end
	end
	eq(told, { FRANCE, PISA })
	eq(entries(m.log, "trigger_dilemma"), { { "trigger_dilemma", FRANCE, "mk_dilemma_college_vote_offer_2" } })
end)

test("turn 4: the humans' own turn start does it too when Pisa moves first, and only one human is offered Sicily's votes", function()
	local m, env = machine()
	rounds(m, 1, 3, { PISA, FRANCE })
	round(m, 4, { PISA, FRANCE })
	eq(entries(m.log, "trigger_dilemma"), { { "trigger_dilemma", PISA, "mk_dilemma_college_vote_offer_2" } })
	eq(env.CONCLAVE_VACANCY_TURN, 4)
end)

test("turns 4-12: the College's ballot comes at the next round's first human turn start and a Pope is seated with a queued kill of the old one", function()
	local m, env = machine()
	rounds(m, 1, 4)
	eq(env.CONCLAVE_BALLOTS, 0)
	round(m, 5)
	eq(env.CONCLAVE_BALLOTS >= 1 or env.CONCLAVE_VACANCY_TURN == 0, true)
	local turn = 5
	while env.Is_Sede_Vacante_Pope_College() and turn < 14 do
		turn = turn + 1
		round(m, turn)
	end
	eq(env.Is_Sede_Vacante_Pope_College(), false)
	eq(#entries(m.log, "spawn_character_into_family_tree") >= 1, true)
	local kills = entries(m.log, "kill_character")
	eq(kills[1], { "kill_character", "character_cqi:3", false, true })
	eq(script_errors(m), {})
	eq(env.errors, {})
	eq(env.CURRENT_POPE, 2)
end)

test("turn 4: a succession cannot start while the See is vacant or a Rome dilemma waits: it waits a turn, tries again at turn 5, then gives up", function()
	local m, env = machine()
	rounds(m, 1, 3)
	env.CONCLAVE_VACANCY_TURN = 3
	env.CONCLAVE_LAST_BALLOT_TURN = 100
	round(m, 4)
	eq(env.CURRENT_POPE, 1)
	eq(last_note(m, "pope_succession"), { "pope_succession", "waiting", "see_vacant_or_rome_pending" })
	round(m, 5)
	eq(last_note(m, "pope_succession"), { "pope_succession", "gave_up", "see_vacant_or_rome_pending" })
	eq(env.CURRENT_POPE, 1)
end)

-- Turn 6, crusade_ready and rome_ready

local function without_conclave(m, env)
	env.MK1212_TESTTRIGGER_DONE.pope_succession = true
end

test("turn 6: the Pope backs the first Catholic human, the Fifth Crusade counts as past, and the College says Call a Crusade is allowed", function()
	local m, env = machine()
	without_conclave(m, env)
	rounds(m, 1, 5)
	eq(env.CURRENT_CRUSADE, 4)
	eq(env.POPE_CONTROLLING_FACTION, PAPACY)
	round(m, 6)
	eq(env.POPE_CONTROLLING_FACTION, FRANCE)
	eq(env.CURRENT_CRUSADE, 5)
	eq(env.NEXT_CRUSADE_START_TURN > 6 + 19, true)
	eq(env.Get_Crusade_Request_Pope_College(FRANCE).allowed, true)
	eq(last_note(m, "crusade_ready")[2], "done")
	local note = notes(m, "crusade_ready")[2]
	eq(note, { "crusade_ready", "backer=" .. FRANCE, "crusade=5", "allowed=true", "reason=nil", "targets=1", "first_target=" .. AYYUBIDS })
	eq(env.FACTION_POPE_FAVOUR[FRANCE], 10)
	eq(script_errors(m), {})
end)

test("turn 6: the human the Pope already backs keeps his backing unless he is next to Rome; a crusade already under way is left alone", function()
	local m, env = machine()
	without_conclave(m, env)
	rounds(m, 1, 5)
	env.Set_Papal_Controller(FRANCE)
	round(m, 6)
	eq(env.POPE_CONTROLLING_FACTION, FRANCE)
	eq(notes(m, "crusade_ready")[2][2], "backer=" .. FRANCE)
	local near, near_env = machine()
	without_conclave(near, near_env)
	rounds(near, 1, 5)
	near_env.Set_Papal_Controller(PISA)
	round(near, 6)
	eq(near_env.POPE_CONTROLLING_FACTION, FRANCE)
	eq(notes(near, "crusade_ready")[2][2], "backer=" .. FRANCE)
	eq(near_env.Get_Crusade_Request_Pope_College(FRANCE).allowed, true)
	local m2, env2 = machine()
	without_conclave(m2, env2)
	rounds(m2, 1, 5)
	env2.CRUSADE_ACTIVE = true
	env2.CURRENT_CRUSADE_TARGET = "att_reg_aegyptus_oxyrhynchus"
	env2.CURRENT_CRUSADE_TARGET_OWNER = AYYUBIDS
	round(m2, 6)
	eq(env2.CURRENT_CRUSADE, 4)
	eq(env2.POPE_CONTROLLING_FACTION, PAPACY)
	eq(notes(m2, "crusade_ready")[2], { "crusade_ready", "skipped", "crusade_active" })
end)

test("turn 6: with the See still vacant it waits, however long; once a Pope reigns the crusade is made ready, and only turn 40 gives up", function()
	local m, env = machine()
	without_conclave(m, env)
	rounds(m, 1, 5)
	env.CONCLAVE_VACANCY_TURN = 5
	env.CONCLAVE_LAST_BALLOT_TURN = 100
	round(m, 6)
	eq(last_note(m, "crusade_ready"), { "crusade_ready", "waiting", "see_vacant_or_rome_pending" })
	eq(env.POPE_CONTROLLING_FACTION, PAPACY)
	env.End_Sede_Vacante_Pope_College()
	round(m, 7)
	eq(notes(m, "crusade_ready")[4][2], "backer=" .. FRANCE)
	eq(last_note(m, "crusade_ready"), { "crusade_ready", "done" })
	eq(env.Get_Crusade_Request_Pope_College(FRANCE).allowed, true)

	local late, late_env = machine()
	without_conclave(late, late_env)
	rounds(late, 1, 5)
	late_env.CONCLAVE_VACANCY_TURN = 5
	late_env.CONCLAVE_LAST_BALLOT_TURN = 100
	rounds(late, 6, 14)
	eq(last_note(late, "crusade_ready"), { "crusade_ready", "waiting", "see_vacant_or_rome_pending" })
	eq(late_env.CURRENT_CRUSADE, 4)
	late_env.End_Sede_Vacante_Pope_College()
	no_natural_succession(late_env)
	round(late, 15)
	eq(last_note(late, "crusade_ready"), { "crusade_ready", "done" })
	eq(late_env.CURRENT_CRUSADE, 5)
	eq(late_env.POPE_CONTROLLING_FACTION, FRANCE)

	local stop, stop_env = machine()
	without_conclave(stop, stop_env)
	rounds(stop, 1, 5)
	stop_env.CONCLAVE_VACANCY_TURN = 5
	stop_env.CONCLAVE_LAST_BALLOT_TURN = 1000
	rounds(stop, 6, 39)
	eq(last_note(stop, "crusade_ready"), { "crusade_ready", "waiting", "see_vacant_or_rome_pending" })
	round(stop, 40)
	eq(last_note(stop, "crusade_ready"), { "crusade_ready", "gave_up", "see_vacant_or_rome_pending" })
	round(stop, 41)
	eq(last_note(stop, "crusade_ready"), { "crusade_ready", "gave_up", "see_vacant_or_rome_pending" })
end)

local function start_crusade_stubs(env)
	env.PopulateCrusaderRecruitmentPanel = function() end
	env.Cutscene_Play = function() end
end

test("turn 11: crusade_ready that only becomes ready on the scripted Fifth's turn runs before 1212's start and stops it; without the pack the Fifth starts", function()
	local control, control_env = machine({ pack = false })
	start_crusade_stubs(control_env)
	control_env.Schedule_Next_Crusade_Crusades()
	rounds(control, 1, 10)
	eq(control_env.NEXT_CRUSADE_START_TURN, 11)
	eq(control_env.CRUSADE_ACTIVE, false)
	round(control, 11)
	eq(control_env.CRUSADE_ACTIVE, true)
	eq(control_env.CURRENT_CRUSADE, 5)

	local m, env = machine()
	without_conclave(m, env)
	start_crusade_stubs(env)
	env.Schedule_Next_Crusade_Crusades()
	rounds(m, 1, 5)
	env.CONCLAVE_VACANCY_TURN = 5
	env.CONCLAVE_LAST_BALLOT_TURN = 1000
	rounds(m, 6, 10)
	eq(env.NEXT_CRUSADE_START_TURN, 11)
	env.End_Sede_Vacante_Pope_College()
	no_natural_succession(env)
	round(m, 11)
	eq(notes(m, "crusade_ready")[#notes(m, "crusade_ready") - 1][2], "backer=" .. FRANCE)
	eq(env.CRUSADE_ACTIVE, false)
	eq(env.CURRENT_CRUSADE, 5)
	eq(env.NEXT_CRUSADE_START_TURN > 11, true)
	eq(env.Get_Crusade_Request_Pope_College(FRANCE).allowed, true)
	rounds(m, 12, 14)
	eq(env.CRUSADE_ACTIVE, false)
	eq(script_errors(m), {})
end)

test("turn 12: a scripted crusade already under way when crusade_ready becomes ready is left alone: it skips and touches neither the crusade nor the Pope's backing", function()
	local m, env = machine()
	without_conclave(m, env)
	env.MK1212_TESTTRIGGER_DONE.hre_pretender = true
	start_crusade_stubs(env)
	env.Schedule_Next_Crusade_Crusades()
	rounds(m, 1, 5)
	env.CONCLAVE_VACANCY_TURN = 5
	env.CONCLAVE_LAST_BALLOT_TURN = 1000
	rounds(m, 6, 11)
	eq(env.CRUSADE_ACTIVE, true)
	eq(env.CURRENT_CRUSADE, 5)
	eq(last_note(m, "crusade_ready"), { "crusade_ready", "waiting", "see_vacant_or_rome_pending" })
	local next_start, controller = env.NEXT_CRUSADE_START_TURN, env.POPE_CONTROLLING_FACTION
	env.End_Sede_Vacante_Pope_College()
	no_natural_succession(env)
	round(m, 12)
	eq(notes(m, "crusade_ready")[#notes(m, "crusade_ready") - 1], { "crusade_ready", "skipped", "crusade_active" })
	eq(last_note(m, "crusade_ready"), { "crusade_ready", "done" })
	eq({ env.CRUSADE_ACTIVE, env.CURRENT_CRUSADE, env.NEXT_CRUSADE_START_TURN, env.POPE_CONTROLLING_FACTION }, { true, 5, next_start, controller })
end)

test("turns 4-9: with the real College a Pope is seated and the crusade is made ready, and the backer is never the human next to Rome", function()
	local m, env = machine()
	rounds(m, 1, 9)
	eq(env.Is_Sede_Vacante_Pope_College(), false)
	eq(last_note(m, "crusade_ready"), { "crusade_ready", "done" })
	eq(env.POPE_CONTROLLING_FACTION, FRANCE)
	eq(env.Get_Crusade_Request_Pope_College(FRANCE).allowed, true)
end)

test("turns 2-9: a Pope who backs Pisa (a bribe on turn 2) is made to back France, so that Pisa's war with the Pope cannot end the crusade", function()
	local m, env = machine()
	rounds(m, 1, 2)
	env.Set_Papal_Controller(PISA)
	rounds(m, 3, 9)
	eq(env.Is_Sede_Vacante_Pope_College(), false)
	eq(env.POPE_CONTROLLING_FACTION, FRANCE)
	eq(env.Get_Crusade_Request_Pope_College(FRANCE).allowed, true)
end)

test("turn 6: when the only Catholic human is next to Rome there is no backer to choose: the scenario skips and says why", function()
	local m, env = machine()
	without_conclave(m, env)
	rounds(m, 1, 5)
	env.FACTION_EXCOMMUNICATED[FRANCE] = true
	round(m, 6)
	eq(notes(m, "crusade_ready")[2], { "crusade_ready", "skipped", "no_human_apart_from_rome_neighbour" })
	eq(env.CURRENT_CRUSADE, 4)
	eq(env.POPE_CONTROLLING_FACTION, PAPACY)
end)

test("turn 6: a crusade the College allows is started by Call a Crusade through the College's own function, against the Ayyubids", function()
	local m, env = machine()
	without_conclave(m, env)
	env.PopulateCrusaderRecruitmentPanel = function() end
	env.Cutscene_Play = function() end
	rounds(m, 1, 6)
	eq(env.Request_Crusade_Pope_College(FRANCE, AYYUBIDS), true)
	eq(env.CURRENT_CRUSADE, 6)
	eq(env.CRUSADE_ACTIVE, true)
	eq(env.CURRENT_CRUSADE_TARGET_OWNER, AYYUBIDS)
	eq(env.POPE_CRUSADE_REQUESTED, env.CURRENT_POPE)
end)

test("turn 7: a human next to Rome gets a war with the Papal States at its own turn start, kept across a save, and only once", function()
	local m, env = machine()
	without_conclave(m, env)
	env.MK1212_TESTTRIGGER_DONE.hre_election = true
	env.MK1212_TESTTRIGGER_DONE.hre_pretender = true
	rounds(m, 1, 6)
	m.set_turn(7)
	turn_start(m, FRANCE)
	eq(notes(m, "rome_ready"), { { "rome_ready", "begin" }, { "rome_ready", "human=" .. PISA, "target=" .. PAPACY }, { "rome_ready", "done" } })
	eq(entries(m.log, "force_declare_war"), {})
	m.save()
	local m2, env2 = machine({ saved = m.saved, local_faction = PISA })
	m2.set_turn(7)
	turn_start(m2, PISA)
	eq(entries(m2.log, "force_declare_war"), { { "force_declare_war", PISA, PAPACY } })
	eq(notes(m2, "pending_war"), { { "pending_war", "human=" .. PISA, "target=" .. PAPACY } })
	turn_start(m2, PISA)
	eq(#entries(m2.log, "force_declare_war"), 1)
	round(m2, 8)
	eq(#entries(m2.log, "force_declare_war"), 1)
end)

test("turn 7: rome_ready comes after crusade_ready and hre_pretender, so the crusade can be called and joined before Pisa is excommunicated", function()
	local m, env = machine()
	without_conclave(m, env)
	env.MK1212_TESTTRIGGER_DONE.hre_election = true
	env.MK1212_TESTTRIGGER_DONE.hre_pretender = true
	rounds(m, 1, 6)
	eq(#entries(m.log, "force_declare_war"), 0)
	eq(notes(m, "rome_ready"), {})
	eq(env.POPE_CONTROLLING_FACTION, FRANCE)
	round(m, 7)
	eq(entries(m.log, "force_declare_war")[1], { "force_declare_war", PISA, PAPACY })
	eq(env.POPE_CONTROLLING_FACTION, FRANCE)
end)

test("turn 7: with the See vacant or a Rome dilemma waiting rome_ready waits, however long, goes on once a Pope reigns, and only turn 40 gives up", function()
	local m, env = machine()
	without_conclave(m, env)
	env.MK1212_TESTTRIGGER_DONE.hre_election = true
	env.MK1212_TESTTRIGGER_DONE.hre_pretender = true
	rounds(m, 1, 6)
	env.CONCLAVE_VACANCY_TURN = 6
	env.CONCLAVE_LAST_BALLOT_TURN = 100
	round(m, 7)
	eq(last_note(m, "rome_ready"), { "rome_ready", "waiting", "see_vacant_or_rome_pending" })
	eq(entries(m.log, "force_declare_war"), {})
	env.End_Sede_Vacante_Pope_College()
	round(m, 8)
	eq(notes(m, "rome_ready")[4], { "rome_ready", "human=" .. PISA, "target=" .. PAPACY })
	eq(last_note(m, "rome_ready"), { "rome_ready", "done" })
	eq(entries(m.log, "force_declare_war")[1], { "force_declare_war", PISA, PAPACY })

	local late, late_env = machine()
	without_conclave(late, late_env)
	late_env.MK1212_TESTTRIGGER_DONE.hre_election = true
	late_env.MK1212_TESTTRIGGER_DONE.hre_pretender = true
	rounds(late, 1, 6)
	late_env.CONCLAVE_VACANCY_TURN = 6
	late_env.CONCLAVE_LAST_BALLOT_TURN = 100
	rounds(late, 7, 14)
	eq(last_note(late, "rome_ready"), { "rome_ready", "waiting", "see_vacant_or_rome_pending" })
	eq(entries(late.log, "force_declare_war"), {})
	late_env.End_Sede_Vacante_Pope_College()
	no_natural_succession(late_env)
	round(late, 15)
	eq(entries(late.log, "force_declare_war")[1], { "force_declare_war", PISA, PAPACY })

	local stop, stop_env = machine()
	without_conclave(stop, stop_env)
	stop_env.MK1212_TESTTRIGGER_DONE.hre_election = true
	stop_env.MK1212_TESTTRIGGER_DONE.hre_pretender = true
	rounds(stop, 1, 6)
	stop_env.CONCLAVE_VACANCY_TURN = 6
	stop_env.CONCLAVE_LAST_BALLOT_TURN = 1000
	rounds(stop, 7, 40)
	eq(last_note(stop, "rome_ready"), { "rome_ready", "gave_up", "see_vacant_or_rome_pending" })
	eq(entries(stop.log, "force_declare_war"), {})

	local pending, pending_env = machine()
	without_conclave(pending, pending_env)
	pending_env.MK1212_TESTTRIGGER_DONE.hre_election = true
	pending_env.MK1212_TESTTRIGGER_DONE.hre_pretender = true
	rounds(pending, 1, 6)
	pending_env.Rome_Dilemma_Pending_Pope = function() return true end
	round(pending, 7)
	eq(last_note(pending, "rome_ready"), { "rome_ready", "waiting", "see_vacant_or_rome_pending" })
end)

test("turn 7: no human next to Rome, Rome not the Pope's, or already at war: nothing is declared, and the note says why", function()
	local m = machine({ factions = (function()
		local f = world()
		f[2].regions = { "att_reg_mediterraneus_occidentalis_caralis" }
		return f
	end)() })
	m.env.MK1212_TESTTRIGGER_DONE.hre_pretender = true
	rounds(m, 1, 7)
	eq(notes(m, "rome_ready")[2], { "rome_ready", "skipped", "no_human_next_to_rome" })
	eq(entries(m.log, "force_declare_war"), {})

	local owned = machine()
	owned.env.MK1212_TESTTRIGGER_DONE.pope_succession = true
	owned.env.MK1212_TESTTRIGGER_DONE.hre_election = true
	owned.env.MK1212_TESTTRIGGER_DONE.hre_pretender = true
	rounds(owned, 1, 6)
	owned.set_turn(7)
	owned.set_region_owner(ROME, SICILY)
	turn_start(owned, FRANCE)
	eq(last_note(owned, "rome_ready"), { "rome_ready", "done" })
	eq(notes(owned, "rome_ready")[2], { "rome_ready", "skipped", "rome_not_papal" })

	local war = machine()
	war.env.MK1212_TESTTRIGGER_DONE.pope_succession = true
	war.env.MK1212_TESTTRIGGER_DONE.hre_election = true
	war.env.MK1212_TESTTRIGGER_DONE.hre_pretender = true
	rounds(war, 1, 6)
	war.set_war(PISA, PAPACY, true)
	round(war, 7)
	eq(notes(war, "rome_ready")[2], { "rome_ready", "human=" .. PISA, "already_at_war" })
	eq(entries(war.log, "force_declare_war"), {})
end)

test("turn 7: a target that became an ally or an enemy by the human's turn start gets no war, and says so", function()
	for _, case in ipairs({ "allied", "war" }) do
		local m, env = machine()
		env.MK1212_TESTTRIGGER_DONE.pope_succession = true
		env.MK1212_TESTTRIGGER_DONE.hre_election = true
		env.MK1212_TESTTRIGGER_DONE.hre_pretender = true
		rounds(m, 1, 6)
		m.set_turn(7)
		turn_start(m, FRANCE)
		if case == "allied" then m.set_allied(PISA, PAPACY, true) else m.set_war(PISA, PAPACY, true) end
		turn_start(m, PISA)
		eq(entries(m.log, "force_declare_war"), {}, case)
		eq(notes(m, "pending_war")[1], { "pending_war", "skipped", "human=" .. PISA, "target=" .. PAPACY }, case)
	end
end)

-- Turn 7, hre_election; turn 8, hre_pretender

local function hre_machine(opts)
	local m, env = machine(opts)
	env.MK1212_TESTTRIGGER_DONE.pope_succession = true
	return m, env
end

test("turn 7: the human member who is not the emperor wins the election, through the HRE's own election code, and Frankfurt follows", function()
	local m, env = hre_machine()
	rounds(m, 1, 6)
	eq(env.mkHRE.emperor_key, EMPEROR)
	eq(env.mkHRE.emperor_pretender_key, SICILY)
	round(m, 7)
	eq(env.mkHRE.emperor_key, PISA)
	eq(env.mkHRE.emperor_pretender_key, "nil")
	eq(notes(m, "hre_election"), {
		{ "hre_election", "begin" },
		{ "hre_election", "old_emperor=" .. EMPEROR, "for=" .. PISA, "ai_votes=2" },
		{ "hre_election", "new_emperor=" .. PISA, "pretender=nil" },
		{ "hre_election", "done" },
	})
	local moved = {}
	for _, e in ipairs(entries(m.log, "transfer_region_to_faction")) do
		if e[2] == FRANKFURT then table.insert(moved, e) end
	end
	eq(moved, { { "transfer_region_to_faction", FRANKFURT, PISA } })
	eq(entries(m.log, "force_declare_war"), {})
	eq(last_note(m, "rome_ready"), { "rome_ready", "waiting", "after_hre_pretender" })
	eq(script_errors(m), {})
	eq(env.errors, {})
end)

test("turn 7: no human member besides the emperor, or no HRE: nothing is voted, and the note says why", function()
	local m, env = hre_machine()
	env.mkHRE.factions = { EMPEROR, SAXONY }
	env.mkHRE.factions_start = { EMPEROR, SAXONY }
	rounds(m, 1, 7)
	eq(notes(m, "hre_election")[2], { "hre_election", "skipped", "no_human_member_but_the_emperor" })
	eq(env.mkHRE.emperor_key, EMPEROR)
	local ended, ended_env = hre_machine()
	ended_env.mkHRE.destroyed = true
	rounds(ended, 1, 7)
	eq(notes(ended, "hre_election")[2], { "hre_election", "skipped", "no_hre" })
end)

test("turn 8: the Pope who backs France against Pisa the new emperor: France is offered the claim at its own turn start, through the HRE's own code", function()
	local m, env = hre_machine()
	rounds(m, 1, 7)
	eq(env.POPE_CONTROLLING_FACTION, FRANCE)
	round(m, 8)
	eq(notes(m, "hre_pretender"), {
		{ "hre_pretender", "begin" },
		{ "hre_pretender", "emperor=" .. PISA, "claimant=" .. FRANCE, "favour=3" },
		{ "hre_pretender", "done" },
	})
	eq(env.FACTION_POPE_FAVOUR[PISA], 3)
	eq(env.mkHRE.mp_pretender_offer, FRANCE)
	eq(entries(m.log, "trigger_dilemma"), {})
	round(m, 9)
	eq(entries(m.log, "trigger_dilemma"), { { "trigger_dilemma", FRANCE, NOMINATION } })
	local f = faction(m, FRANCE)
	m.fire("DilemmaChoiceMadeEvent", { faction = function() return f end, dilemma = function() return NOMINATION end, choice = function() return 0 end })
	eq(env.mkHRE.emperor_pretender_key, FRANCE)
	eq(entries(m.log, "force_declare_war"), { { "force_declare_war", PISA, PAPACY }, { "force_declare_war", PISA, FRANCE } })
	eq(script_errors(m), {})
end)

test("turn 8: with the Pope backing nobody the pack makes him back the eligible human itself, the way crusade_ready does, then France is offered the claim", function()
	local m, env = hre_machine()
	m.set_turn(7)
	rounds(m, 1, 7)
	m.set_turn(8)
	env.Set_Papal_Controller(PAPACY)
	env.MK1212_TESTTRIGGER_DONE.crusade_ready = true
	round(m, 8)
	eq(notes(m, "hre_pretender")[2], { "hre_pretender", "emperor=" .. PISA, "claimant=" .. FRANCE, "favour=3" })
	eq(env.POPE_CONTROLLING_FACTION, FRANCE)
	eq(env.mkHRE.mp_pretender_offer, FRANCE)
	round(m, 9)
	eq(entries(m.log, "trigger_dilemma"), { { "trigger_dilemma", FRANCE, NOMINATION } })

	local pisa, pisa_env = hre_machine()
	rounds(pisa, 1, 7)
	pisa_env.MK1212_TESTTRIGGER_DONE.crusade_ready = true
	pisa_env.Set_Papal_Controller(PISA)
	round(pisa, 8)
	eq(pisa_env.POPE_CONTROLLING_FACTION, FRANCE)
	eq(notes(pisa, "hre_pretender")[2], { "hre_pretender", "emperor=" .. PISA, "claimant=" .. FRANCE, "favour=3" })

	local ai, ai_env = hre_machine()
	ai_env.MK1212_TESTTRIGGER_DONE.hre_election = true
	rounds(ai, 1, 11)
	eq(last_note(ai, "hre_pretender"), { "hre_pretender", "waiting", "emperor_not_human" })
	round(ai, 12)
	eq(notes(ai, "hre_pretender")[#notes(ai, "hre_pretender") - 1], { "hre_pretender", "skipped", "emperor_not_human" })
	eq(last_note(ai, "hre_pretender"), { "hre_pretender", "done" })
	eq(ai_env.mkHRE.emperor_key, EMPEROR)

	local held, held_env = hre_machine()
	held_env.MK1212_TESTTRIGGER_DONE.hre_election = true
	held_env.mkHRE.emperor_key = PISA
	rounds(held, 1, 8)
	eq(notes(held, "hre_pretender")[2], { "hre_pretender", "skipped", "pretender=" .. SICILY })
end)

test("turn 8: the claimant must be outside the HRE, no ally of the emperor and not excommunicated", function()
	local cases = {
		function(env) env.mkHRE.factions = { EMPEROR, PISA, SAXONY, FRANCE } end,
		function(env, m) m.set_allied(FRANCE, PISA, true) end,
		function(env) env.FACTION_EXCOMMUNICATED[FRANCE] = true end,
	}
	for i, change in ipairs(cases) do
		local m, env = hre_machine()
		rounds(m, 1, 7)
		change(env, m)
		round(m, 8)
		eq(notes(m, "hre_pretender")[2], { "hre_pretender", "skipped", "pope_backs=" .. tostring(env.POPE_CONTROLLING_FACTION) }, "case " .. i)
	end
end)

-- A long vacancy: the three events become ready together

test("a vacancy that outlasts every old window: crusade_ready, hre_pretender and rome_ready wait, then run on successive turns in that order, one a turn", function()
	local m, env = hre_machine()
	rounds(m, 1, 4)
	env.CONCLAVE_VACANCY_TURN = 5
	env.CONCLAVE_LAST_BALLOT_TURN = 1000
	rounds(m, 5, 14)
	eq(env.CURRENT_CRUSADE, 4)
	eq(last_note(m, "crusade_ready"), { "crusade_ready", "waiting", "see_vacant_or_rome_pending" })
	eq(last_note(m, "hre_pretender"), { "hre_pretender", "waiting", "see_vacant_or_rome_pending" })
	eq(last_note(m, "rome_ready"), { "rome_ready", "waiting", "after_crusade_ready" })
	eq(env.mkHRE.emperor_key, PISA)
	env.End_Sede_Vacante_Pope_College()
	no_natural_succession(env)
	local first = {}
	for turn = 15, 17 do
		round(m, turn)
		for _, name in ipairs({ "crusade_ready", "hre_pretender", "rome_ready" }) do
			if env.MK1212_TESTTRIGGER_DONE[name] and not first[name] then first[name] = turn end
		end
	end
	eq(first, { crusade_ready = 15, hre_pretender = 16, rome_ready = 17 })
	eq(env.POPE_CONTROLLING_FACTION, FRANCE)
	eq(env.mkHRE.mp_pretender_offer, FRANCE)
	eq(entries(m.log, "force_declare_war")[1], { "force_declare_war", PISA, PAPACY })
	eq(script_errors(m), {})
end)

test("two of the three ready on the same turn: the first in the fixed order acts, the other says it waits a turn, and a save keeps the turn that was used", function()
	local m, env = hre_machine()
	rounds(m, 1, 7)
	env.MK1212_TESTTRIGGER_DONE.crusade_ready = false
	env.MK1212_TESTTRIGGER_TRIED.crusade_ready = nil
	env.Set_Papal_Controller(PAPACY)
	m.set_turn(8)
	turn_start(m, FRANCE)
	eq(last_note(m, "crusade_ready"), { "crusade_ready", "done" })
	eq(notes(m, "hre_pretender")[1], { "hre_pretender", "waiting", "one_event_a_turn" })
	eq(env.MK1212_TESTTRIGGER_ACTED, 8)
	m.save()
	local m2, env2 = machine({ saved = m.saved, local_faction = PISA })
	eq(env2.MK1212_TESTTRIGGER_ACTED, 8)
	turn_start(m2, PISA)
	eq(entries(m2.log, "force_declare_war"), {})
	round(m2, 9)
	eq(notes(m2, "hre_pretender")[#notes(m2, "hre_pretender")], { "hre_pretender", "done" })
end)

-- Save and load, windows, determinism

test("a save and load keeps the pack active and every scenario that ran done, and none runs again", function()
	local m = machine({ active = false })
	m.env.MK1212_TESTTRIGGER_ACTIVE = false
	rounds(m, 1, 4)
	m.save()
	local m2, env2 = machine({ active = false, saved = m.saved, local_faction = PISA })
	eq(env2.MK1212_TESTTRIGGER_ACTIVE, true)
	for _, name in ipairs({ "college_ready", "pope_money", "region_transfer", "pope_succession" }) do
		eq(env2.MK1212_TESTTRIGGER_DONE[name], true, name)
	end
	for _, name in ipairs({ "crusade_ready", "rome_ready", "hre_election", "hre_pretender" }) do
		eq(env2.MK1212_TESTTRIGGER_DONE[name], nil, name)
	end
	round(m2, 4)
	eq(notes(m2, "college_ready"), {})
	eq(notes(m2, "pope_succession"), {})
	eq(notes(m2, "pope_money"), {})
end)

test("a save in the middle of a waiting scenario keeps its attempt for the turn: it is not tried twice in one round, and tried again the next", function()
	local m, env = machine({ bavaria_regions = { "r_bav_1" } })
	rounds(m, 1, 3)
	m.save()
	local m2, env2 = machine({ bavaria_regions = { "r_bav_1" }, saved = m.saved })
	eq(env2.MK1212_TESTTRIGGER_TRIED.region_transfer, 3)
	eq(env2.MK1212_TESTTRIGGER_DONE.region_transfer, nil)
	m2.set_turn(3)
	turn_start(m2, PISA)
	eq(notes(m2, "region_transfer"), {})
	round(m2, 4)
	eq(notes(m2, "region_transfer"), { { "region_transfer", "begin" }, { "region_transfer", "waiting", "no_region" } })
end)

test("a scenario whose whole window went by without a human turn start is closed with a note and never runs", function()
	local m, env = machine()
	rounds(m, 1, 1)
	m.set_turn(8)
	turn_start(m, FRANCE)
	eq(last_note(m, "college_ready"), { "college_ready", "expired" })
	eq(last_note(m, "hre_election"), { "hre_election", "expired" })
	eq(notes(m, "crusade_ready")[1], { "crusade_ready", "begin" })
	eq(notes(m, "hre_pretender")[1], { "hre_pretender", "waiting", "one_event_a_turn" })
	eq(env.MK1212_TESTTRIGGER_DONE.region_transfer, true)
	eq(#notes(m, "region_transfer"), 1)
	eq(env.CURRENT_POPE, 1)
end)

test("a scenario runs at the first human turn start of its turn, not at the AI turns or the second human's", function()
	local m = machine()
	rounds(m, 1, 1)
	m.set_turn(2)
	turn_start(m, PAPACY)
	turn_start(m, SICILY)
	eq(notes(m), {})
	turn_start(m, PISA)
	eq(notes(m, "college_ready")[1], { "college_ready", "begin" })
	turn_start(m, FRANCE)
	eq(#notes(m, "college_ready"), 5)
end)

local function run_all(local_faction, order, pairs_order)
	local m, env = machine({ local_faction = local_faction, pairs = pairs_order })
	rounds(m, 1, 12, order)
	return m, env
end

local function pack_state(env)
	return env.DeepCopy({ done = env.MK1212_TESTTRIGGER_DONE, tried = env.MK1212_TESTTRIGGER_TRIED, wars = env.MK1212_TESTTRIGGER_WARS, acted = env.MK1212_TESTTRIGGER_ACTED,
		college = env.COLLEGE_OF_CARDINALS, favour = env.FACTION_POPE_FAVOUR, controller = env.POPE_CONTROLLING_FACTION, pope = env.CURRENT_POPE,
		crusade = env.CURRENT_CRUSADE, next_crusade = env.NEXT_CRUSADE_START_TURN, hre = { env.mkHRE.emperor_key, env.mkHRE.emperor_pretender_key,
		env.mkHRE.mp_pretender_offer, env.mkHRE.factions, env.mkHRE.elector_votes } })
end

test("both machines give the same log, draws and state over turns 1-12, with either local faction, either human first and any pairs() order", function()
	local a, env_a = run_all(FRANCE, ROUND, "forward")
	local b, env_b = run_all(PISA, ROUND, "reverse")
	eq_log(a.log, b.log)
	eq_log(a.draws, b.draws)
	eq(pack_state(env_a), pack_state(env_b))
	local order = { PISA, FRANCE, PAPACY, SICILY, EMPEROR, BAVARIA, SAXONY, POLAND, AYYUBIDS, JERUSALEM }
	local c, env_c = run_all(FRANCE, order, "forward")
	local d, env_d = run_all(PISA, order, "reverse")
	eq_log(c.log, d.log)
	eq_log(c.draws, d.draws)
	eq(pack_state(env_c), pack_state(env_d))
	for _, name in ipairs(SCENARIO_NAMES) do
		eq(last_note(a, name)[2] ~= "error", true, name)
		eq(last_note(c, name)[2] ~= "error", true, name)
	end
	eq(script_errors(a), {})
	eq(script_errors(c), {})
	eq(env_a.errors, {})
end)

test("a machine that saves after turn 5 and reloads, with the model RNG where it was, gives the same log and draws from there as one that kept running", function()
	local function split(turn)
		local m = machine()
		rounds(m, 1, turn)
		return m
	end
	local kept = split(5)
	local saved_at = #kept.log
	local draws_at = #kept.draws
	kept.save()
	local reloaded, renv = machine({ seed = kept.rng_state(), saved = kept.saved, local_faction = PISA })
	rounds(kept, 6, 12)
	rounds(reloaded, 6, 12)
	local tail, tail_draws = {}, {}
	for i = saved_at + 1, #kept.log do table.insert(tail, kept.log[i]) end
	for i = draws_at + 1, #kept.draws do table.insert(tail_draws, kept.draws[i]) end
	eq_log(reloaded.log, tail)
	eq_log(reloaded.draws, tail_draws)
	eq(script_errors(reloaded), {})
end)

-- The quick schedule (MK1212_TESTTRIGGER_QUICK, the pack's default): everything that needs a Pope runs before the See falls vacant.

local function quick_machine(opts)
	opts = opts or {}
	opts.quick = true
	opts.region_transfer = false
	return machine(opts)
end

local function done_turns(m)
	local out, turn_of = {}, nil
	for _, e in ipairs(m.log) do
		if e[1] == "quick_turn" then turn_of = e[2] end
		if e[1] == "MK1212_MP_TRACER_NOTE" and e[2] == "scenario" and e[4] == "done" then out[e[3]] = turn_of end
	end
	return out
end

local function quick_rounds(m, from, to, order)
	for turn = from, to do
		table.insert(m.log, { "quick_turn", turn })
		round(m, turn, order)
	end
end

test("quick: the crusade, the election and the pretender run on turns 2-4 with the first Pope, the See falls vacant on turn 6, and Rome comes once a Pope reigns", function()
	local m, env = quick_machine()
	eq(env.MK1212_TESTTRIGGER_QUICK, true)
	quick_rounds(m, 1, 5)
	eq(env.CURRENT_POPE, 1)
	eq(env.Is_Sede_Vacante_Pope_College(), false)
	quick_rounds(m, 6, 6)
	eq(env.CURRENT_POPE, 2)
	eq(env.Is_Sede_Vacante_Pope_College(), true)
	eq(done_turns(m), { college_ready = 2, crusade_ready = 2, hre_election = 3, hre_pretender = 4, pope_succession = 6 })
	quick_rounds(m, 7, 14)
	eq(env.Is_Sede_Vacante_Pope_College(), false)
	eq(done_turns(m).rome_ready >= 7, true)
	eq(entries(m.log, "force_declare_war"), { { "force_declare_war", PISA, PAPACY } })
	for _, e in ipairs(notes(m)) do
		eq(e[2] ~= "skipped" and e[2] ~= "gave_up" and e[2] ~= "error", true, tostring(e[1]) .. " " .. tostring(e[2]) .. " " .. tostring(e[3]))
	end
	eq(script_errors(m), {})
	eq(env.errors, {})
end)

test("quick: both humans still have cardinals to vote with while the See is vacant, because Pisa's war on the Pope comes after the conclave", function()
	for _, order in ipairs({ ROUND, { PISA, FRANCE, PAPACY, SICILY, EMPEROR, BAVARIA, SAXONY, POLAND, AYYUBIDS, JERUSALEM } }) do
		local m, env = quick_machine()
		local declare = m.cm.force_declare_war
		m.cm.force_declare_war = function(self, a, b, ...)
			m.set_war(a, b, true)
			return declare(self, a, b, ...)
		end
		quick_rounds(m, 1, 5, order)
		local vacant_turns, war_turn = 0, nil
		for turn = 6, 14 do
			quick_rounds(m, turn, turn, order)
			if env.Is_Sede_Vacante_Pope_College() then
				vacant_turns = vacant_turns + 1
				eq(env.Count_Faction_Votes_Pope_College(PISA) >= 2, true, "Pisa turn " .. turn)
				eq(env.Count_Faction_Votes_Pope_College(FRANCE) >= 2, true, "France turn " .. turn)
				eq(entries(m.log, "force_declare_war"), {})
			end
			if not war_turn and #entries(m.log, "force_declare_war") > 0 then war_turn = turn end
		end
		eq(vacant_turns > 0, true)
		eq(war_turn ~= nil, true)
		eq(env.FACTION_EXCOMMUNICATED[PISA], true)
	end
end)

test("quick: on turn 2 the College lets France call a crusade", function()
	local m, env = quick_machine()
	quick_rounds(m, 1, 2)
	eq(env.POPE_CONTROLLING_FACTION, FRANCE)
	eq(env.Get_Crusade_Request_Pope_College(FRANCE).allowed, true)
	eq(env.Request_Crusade_Pope_College(FRANCE, AYYUBIDS), true)
	eq(env.CRUSADE_ACTIVE, true)
end)

test("quick: Pisa is emperor with no pretender after turn 3, and France gets the Pope's claim once, before the See falls vacant", function()
	local m, env = quick_machine()
	quick_rounds(m, 1, 3)
	eq(env.mkHRE.emperor_key, PISA)
	eq(env.mkHRE.emperor_pretender_key, "nil")
	quick_rounds(m, 4, 5)
	local claims = {}
	for _, e in ipairs(entries(m.log, "trigger_dilemma")) do
		if e[3] == NOMINATION then table.insert(claims, e[2]) end
	end
	eq(claims, { FRANCE })
	eq(env.Is_Sede_Vacante_Pope_College(), false)
end)

test("quick: both machines give the same log, draws and state over turns 1-12, with either human first, and across a save", function()
	for _, order in ipairs({ ROUND, { PISA, FRANCE, PAPACY, SICILY, EMPEROR, BAVARIA, SAXONY, POLAND, AYYUBIDS, JERUSALEM } }) do
		local a, env_a = quick_machine({ local_faction = FRANCE, pairs = "forward" })
		local b, env_b = quick_machine({ local_faction = PISA, pairs = "reverse" })
		rounds(a, 1, 12, order)
		rounds(b, 1, 12, order)
		eq_log(a.log, b.log)
		eq_log(a.draws, b.draws)
		eq(pack_state(env_a), pack_state(env_b))
		eq(script_errors(a), {})
	end

	local kept = quick_machine()
	rounds(kept, 1, 4)
	local saved_at = #kept.log
	kept.save()
	local reloaded = quick_machine({ seed = kept.rng_state(), saved = kept.saved, local_faction = PISA })
	rounds(kept, 5, 12)
	rounds(reloaded, 5, 12)
	local tail = {}
	for i = saved_at + 1, #kept.log do table.insert(tail, kept.log[i]) end
	eq_log(reloaded.log, tail)
end)
