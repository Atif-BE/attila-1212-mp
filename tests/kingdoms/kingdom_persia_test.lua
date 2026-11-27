-- KPER-2 (blocker 1, phase 3; as KSPA-2): in MP a human Ghurid, Hazaraspid, Ildegizid or Salghurid faction holding the
-- Persian regions is asked through a synced dilemma (MP_Choice) instead of the empire forming on its own. AI factions and SP
-- are unchanged. Persia's decision is a priority decision, four factions can hold it, and 1212 excludes HRE members.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local SCRIPTS = { "common/mk1212_common.lua", "common/mk1212_mp_choice.lua", "mechanics/decisions/mechanics_decisions.lua",
	"kingdoms/list_regions.lua", "kingdoms/kingdom_persia.lua" }
local PERSIAN_REGIONS = { "att_reg_asorstan_arbela", "att_reg_asorstan_ctesiphon", "att_reg_asorstan_meshan", "att_reg_khwarasan_abarshahr", "att_reg_khwarasan_harey", "att_reg_khwarasan_merv", "att_reg_makran_harmosia", "att_reg_makran_phra", "att_reg_makran_pura", "att_reg_media_atropatene_ecbatana", "att_reg_media_atropatene_ganzaga", "att_reg_media_atropatene_rhaga", "att_reg_persis_behdeshir", "att_reg_persis_siraf", "att_reg_persis_stakhr", "att_reg_spahan_issatis", "att_reg_spahan_spahan", "att_reg_spahan_susa" }
local SOME_PERSIAN_REGIONS = { PERSIAN_REGIONS[1], PERSIAN_REGIONS[2], PERSIAN_REGIONS[3], PERSIAN_REGIONS[4], PERSIAN_REGIONS[5], PERSIAN_REGIONS[6], PERSIAN_REGIONS[7], PERSIAN_REGIONS[8], PERSIAN_REGIONS[9], PERSIAN_REGIONS[10], PERSIAN_REGIONS[11], PERSIAN_REGIONS[12], PERSIAN_REGIONS[13], PERSIAN_REGIONS[14], PERSIAN_REGIONS[15], PERSIAN_REGIONS[16], PERSIAN_REGIONS[17] }
local DILEMMA = "mpfix_form_empire_persia"

local function machine(opts)
	opts = opts or {}
	local ghurids = { name = "mk_fact_ghurids", human = opts.ghurids_human ~= false, regions = opts.ghurids_regions or PERSIAN_REGIONS }
	local m = Mock.new({ multiplayer = opts.multiplayer ~= false, local_faction = opts.local_faction, turn = opts.turn, new_game = opts.new_game,
		factions = { ghurids, { name = "mk_fact_hazaraspids", human = opts.hazaraspids_human ~= false, regions = opts.hazaraspids_regions }, { name = "mk_fact_ildegizids", human = opts.ildegizids_human, regions = opts.ildegizids_regions }, { name = "mk_fact_salghurids" }, { name = "mk_fact_hungary", human = true, regions = opts.hungary_regions }, { name = "mk_fact_ai", regions = opts.ai_regions } } })
	local env = Scenario.load(m, SCRIPTS)
	env.FACTIONS_DFN_LEVEL = {}
	env.highlight_component = function() end -- UI
	env.Add_MK1212_Common_Listeners()
	env.Add_MP_Choice_Listeners()
	env.Add_Kingdom_Persia_Listeners()
	return m, env
end

local function faction(m, key) return m.cm:model():world():faction_by_key(key) end

local function turn_start(m, key)
	local f = faction(m, key)
	m.fire("FactionTurnStart", { faction = function() return f end })
end

local function choose(m, key, choice)
	local f = faction(m, key)
	m.fire("DilemmaChoiceMadeEvent", { faction = function() return f end, dilemma = function() return DILEMMA end, choice = function() return choice end })
end

-- Only the calls this feature makes (common's turn-start housekeeping is not under test).
local function persia_log(m)
	local out = {}
	for _, e in ipairs(m.log) do
		if e[1] == "trigger_dilemma" or e[1] == "set_faction_name_override" or e[1] == "show_message_event" then
			table.insert(out, { e[1], e[2], e[3] })
		end
	end
	return out
end

-- Persia's decision is a priority decision (Add_Decision's fourth argument, as in SP).
local function decisions(env)
	local out = {}
	for _, d in ipairs(env.PRIORITY_DECISIONS) do table.insert(out, { d[1], d[2], d[3] }) end
	for _, d in ipairs(env.AVAILABLE_DECISIONS) do table.insert(out, { "available", d[1], d[2], d[3] }) end
	return out
end

local FORMED = {
	{ "set_faction_name_override", "mk_fact_ghurids", "campaign_localised_strings_string_mk_fact_ghurids_lvl4" },
	{ "show_message_event", "mk_fact_ghurids", "message_event_text_text_mk_event_persian_empire_formed_title" },
}

test("MP: human Ghurids holding the regions is asked at its turn start, and nothing forms yet", function()
	local m, env = machine()
	turn_start(m, "mk_fact_ghurids")
	eq(persia_log(m), { { "trigger_dilemma", "mk_fact_ghurids", DILEMMA } })
	eq(env.PERSIAN_EMPIRE_FACTION, "NIL")
end)

test("MP: answering 'Proclaim the Empire' forms Persia on every machine, and it is not asked again", function()
	local function run(local_faction)
		local m, env = machine({ local_faction = local_faction })
		turn_start(m, "mk_fact_ghurids")
		choose(m, "mk_fact_ghurids", 0)
		m.model.turn_number = function() return 2 end
		turn_start(m, "mk_fact_ghurids")
		return m, env
	end
	local m1, env1 = run("mk_fact_ghurids")
	local m2 = run("mk_fact_hungary")
	eq(persia_log(m1), { { "trigger_dilemma", "mk_fact_ghurids", DILEMMA }, FORMED[1], FORMED[2] })
	eq(env1.PERSIAN_EMPIRE_FACTION, "mk_fact_ghurids")
	eq(env1.FACTIONS_DFN_LEVEL["mk_fact_ghurids"], 4)
	eq_log(m1.log, m2.log)
	eq_log(m1.draws, m2.draws)
end)

test("MP: 'Not yet' forms nothing and is asked again at the next turn start", function()
	local m, env = machine()
	turn_start(m, "mk_fact_ghurids")
	choose(m, "mk_fact_ghurids", 1)
	m.model.turn_number = function() return 2 end
	turn_start(m, "mk_fact_ghurids")
	eq(persia_log(m), { { "trigger_dilemma", "mk_fact_ghurids", DILEMMA }, { "trigger_dilemma", "mk_fact_ghurids", DILEMMA } })
	eq(env.PERSIAN_EMPIRE_FACTION, "NIL")
end)

test("MPC-2: an offer left unanswered is not triggered again: the engine still holds it", function()
	local m = machine()
	turn_start(m, "mk_fact_ghurids")
	m.model.turn_number = function() return 2 end
	turn_start(m, "mk_fact_ghurids")
	eq(persia_log(m), { { "trigger_dilemma", "mk_fact_ghurids", DILEMMA } })
end)

test("MP: the answer re-checks that Persia has not formed meanwhile", function()
	local m, env = machine()
	turn_start(m, "mk_fact_ghurids")
	env.PERSIAN_EMPIRE_FACTION = "mk_fact_ai"
	choose(m, "mk_fact_ghurids", 0)
	eq(persia_log(m), { { "trigger_dilemma", "mk_fact_ghurids", DILEMMA } })
end)

test("MP: the answer re-checks the HRE: a faction that joined the Holy Roman Empire before answering forms nothing", function()
	local m, env = machine()
	turn_start(m, "mk_fact_ghurids")
	env.mkHRE = { emperor_key = "mk_fact_hre", factions = { "mk_fact_hre", "mk_fact_ghurids" } }
	choose(m, "mk_fact_ghurids", 0)
	eq(persia_log(m), { { "trigger_dilemma", "mk_fact_ghurids", DILEMMA } })
end)

test("MP: a pending offer is answered after a save and load", function()
	local m = machine()
	turn_start(m, "mk_fact_ghurids")
	m.save()
	local m2, env2 = machine()
	m2.saved = m.saved
	m2.load()
	choose(m2, "mk_fact_ghurids", 0)
	eq(persia_log(m2), FORMED)
	eq(env2.PERSIAN_EMPIRE_FACTION, "mk_fact_ghurids")
end)

test("MP: the AI Ghurids still forms the empire on its own", function()
	local m, env = machine({ ghurids_human = false })
	turn_start(m, "mk_fact_ghurids")
	eq(persia_log(m), FORMED)
end)

test("MP: a human of another faction taking the last region is not asked (as in SP, the decision is the Persian factions')", function()
	local m, env = machine({ ghurids_regions = {}, hungary_regions = PERSIAN_REGIONS })
	env.FACTION_TURN = "mk_fact_hungary"
	local f = faction(m, "mk_fact_hungary")
	m.fire("SettlementOccupied", { faction = function() return f end })
	eq(persia_log(m), {})
	eq(env.PERSIAN_EMPIRE_FACTION, "NIL")
end)

test("MP: no second pop-up while the offer is pending (turn start, then a capture)", function()
	local m = machine()
	turn_start(m, "mk_fact_ghurids")
	choose(m, "mk_fact_ghurids", 1)
	local f = faction(m, "mk_fact_ghurids")
	m.model.turn_number = function() return 2 end
	turn_start(m, "mk_fact_ghurids") -- asked again
	m.fire("SettlementOccupied", { faction = function() return f end }) -- already pending: no second pop-up
	eq(#persia_log(m), 2)
end)

test("MP: not asked while a region is missing", function()
	local m = machine({ ghurids_regions = SOME_PERSIAN_REGIONS, ai_regions = { PERSIAN_REGIONS[18] } })
	turn_start(m, "mk_fact_ghurids")
	eq(persia_log(m), {})
end)

test("MP: a member of the Holy Roman Empire is not asked (as in SP)", function()
	local m, env = machine()
	env.mkHRE = { emperor_key = "mk_fact_ai", factions = { "mk_fact_ghurids" } }
	turn_start(m, "mk_fact_ghurids")
	eq(persia_log(m), {})
end)

test("SP: unchanged, human Ghurids gets the decision enabled and no dilemma", function()
	local m, env = machine({ multiplayer = false, new_game = true, local_faction = "mk_fact_ghurids" })
	eq(decisions(env), { { "form_empire_persia", "mk_fact_ghurids", false } })
	turn_start(m, "mk_fact_ghurids")
	eq(persia_log(m), {})
	eq(decisions(env), { { "form_empire_persia", "mk_fact_ghurids", true } })
	eq(env.PERSIAN_EMPIRE_FACTION, "NIL")
end)

test("SP: unchanged, the AI Ghurids forms the empire on its own", function()
	local m = machine({ multiplayer = false, ghurids_human = false })
	turn_start(m, "mk_fact_ghurids")
	eq(persia_log(m), FORMED)
end)

test("MP: after 'Not yet', capturing more settlements that turn does not ask again", function()
	local m = machine()
	turn_start(m, "mk_fact_ghurids")
	choose(m, "mk_fact_ghurids", 1)
	local f = faction(m, "mk_fact_ghurids")
	m.fire("SettlementOccupied", { faction = function() return f end })
	m.fire("SettlementOccupied", { faction = function() return f end })
	eq(#persia_log(m), 1)
end)

test("MP: the Ghurids completing the regions mid-turn is asked then", function()
	local m, env = machine()
	env.PERSIAN_EMPIRE_REGIONS_OWNED = false -- its last check (e.g. its turn start) found a region missing
	env.FACTION_TURN = "mk_fact_ghurids"
	local f = faction(m, "mk_fact_ghurids")
	m.fire("SettlementOccupied", { faction = function() return f end })
	eq(persia_log(m), { { "trigger_dilemma", "mk_fact_ghurids", DILEMMA } })
end)

test("MP: the answer re-checks that the regions are still held", function()
	local m, env = machine()
	turn_start(m, "mk_fact_ghurids")
	env.Has_Required_Regions = function() return false end -- a region was lost before the answer
	choose(m, "mk_fact_ghurids", 0)
	eq(persia_log(m), { { "trigger_dilemma", "mk_fact_ghurids", DILEMMA } })
	eq(env.PERSIAN_EMPIRE_FACTION, "NIL")
end)

test("MP panel: both human Persian factions hold the decision (same list on every machine), enabled when asked", function()
	local function run(local_faction)
		local m, env = machine({ local_faction = local_faction })
		local before = decisions(env)
		turn_start(m, "mk_fact_ghurids")
		m.save()
		return before, decisions(env), m.saved.PRIORITY_DECISIONS
	end
	local before1, after1, saved1 = run("mk_fact_ghurids")
	local before2, after2, saved2 = run("mk_fact_hungary")
	eq(before1, { { "form_empire_persia", "mk_fact_ghurids", false }, { "form_empire_persia", "mk_fact_hazaraspids", false } })
	eq(after1, { { "form_empire_persia", "mk_fact_ghurids", true }, { "form_empire_persia", "mk_fact_hazaraspids", false } })
	eq({ before2, after2, saved2 }, { before1, after1, saved1 })
end)

test("MP panel: the decision is removed when Persia forms, and is not added back on load", function()
	local m, env = machine()
	turn_start(m, "mk_fact_ghurids")
	choose(m, "mk_fact_ghurids", 0)
	eq(decisions(env), {})
	m.save()
	local m2, env2 = machine()
	m2.saved = m.saved
	m2.load()
	env2.Add_Kingdom_Persia_Listeners()
	eq(decisions(env2), {})
end)

test("MP panel: an MP save from before the panel gets the decision on load", function()
	local m, env = machine()
	m.saved = { AVAILABLE_DECISIONS = "", PRIORITY_DECISIONS = "", PERSIAN_EMPIRE_FACTION = "NIL" }
	m.load()
	env.Add_Kingdom_Persia_Listeners()
	eq(decisions(env), { { "form_empire_persia", "mk_fact_ghurids", false }, { "form_empire_persia", "mk_fact_hazaraspids", false } })
end)

test("MP panel: no decision for the AI Ghurids", function()
	local m, env = machine({ ghurids_human = false, hazaraspids_human = false, ghurids_regions = {}, ai_regions = PERSIAN_REGIONS })
	eq(decisions(env), {})
end)

test("MP panel: the humans' decisions are removed when an AI faction forms Persia instead", function()
	local m, env = machine({ ghurids_regions = SOME_PERSIAN_REGIONS, ai_regions = { PERSIAN_REGIONS[18] } })
	eq(decisions(env), { { "form_empire_persia", "mk_fact_ghurids", false }, { "form_empire_persia", "mk_fact_hazaraspids", false } })
	env.Has_Required_Regions = function(faction_name) return faction_name == "mk_fact_ai" end
	env.FACTION_TURN = "mk_fact_ai"
	local ai = faction(m, "mk_fact_ai")
	m.fire("SettlementOccupied", { faction = function() return ai end })
	eq(env.PERSIAN_EMPIRE_FACTION, "mk_fact_ai")
	eq(decisions(env), {})
end)

test("MP: human Hazaraspids holding the regions is asked too, and forming removes the Ghurids' entry as well", function()
	local m, env = machine({ ghurids_regions = {}, hazaraspids_regions = PERSIAN_REGIONS })
	turn_start(m, "mk_fact_hazaraspids")
	eq(persia_log(m), { { "trigger_dilemma", "mk_fact_hazaraspids", DILEMMA } })
	choose(m, "mk_fact_hazaraspids", 0)
	eq(env.PERSIAN_EMPIRE_FACTION, "mk_fact_hazaraspids")
	eq(env.FACTIONS_DFN_LEVEL["mk_fact_hazaraspids"], 4)
	eq(decisions(env), {})
end)

test("MP: human Ildegizids holding the regions is asked as well", function()
	local m = machine({ ghurids_regions = {}, ildegizids_human = true, ildegizids_regions = PERSIAN_REGIONS })
	turn_start(m, "mk_fact_ildegizids")
	eq(persia_log(m), { { "trigger_dilemma", "mk_fact_ildegizids", DILEMMA } })
end)

-- Forming Persia gives its leader 1212's "the Glorious" nickname (display-only state, saved): the same on every machine.
test("MP: the new leader's 'the Glorious' nickname is the same on every machine", function()
	local function run(local_faction)
		local m = Mock.new({ multiplayer = true, local_faction = local_faction, factions = {
			{ name = "mk_fact_ghurids", human = true, regions = PERSIAN_REGIONS, leader_cqi = 77 },
			{ name = "mk_fact_hazaraspids", human = true }, { name = "mk_fact_ildegizids" }, { name = "mk_fact_salghurids" },
		} })
		local env = Scenario.load(m, { "common/mk1212_common.lua", "common/mk1212_mp_choice.lua", "mechanics/decisions/mechanics_decisions.lua",
			"kingdoms/list_regions.lua", "nicknames/main.lua", "kingdoms/kingdom_persia.lua" }, { modules = {
			["nicknames/nicknames_tracking"] = function() end,
			["nicknames/nicknames_ui"] = function() end,
		} })
		env.FACTIONS_DFN_LEVEL = {}
		env.highlight_component = function() end -- UI
		env.Check_Character_Age = function() end -- common's leader age check, not under test
		env.CHARACTERS_TO_NICKNAMES = {} -- set up by nicknames_tracking (stubbed here)
		env.Add_MK1212_Common_Listeners()
		env.Add_MP_Choice_Listeners()
		env.Add_Kingdom_Persia_Listeners()
		turn_start(m, "mk_fact_ghurids")
		choose(m, "mk_fact_ghurids", 0)
		return env.CHARACTERS_TO_NICKNAMES, m
	end
	local nicknames1, m1 = run("mk_fact_ghurids")
	local nicknames2, m2 = run("mk_fact_hazaraspids")
	eq(nicknames1["77"], "the_glorious")
	eq(nicknames1, nicknames2)
	eq_log(m1.log, m2.log)
end)

-- MPC-1: the snooze choices (SECOND/THIRD/FOURTH = ask again in 1 turn / in 15 turns / never) are kept by the MP choice library.
test("MPC-1 MP: 'not for 15 turns' is not asked again until 15 turns later", function()
	local m = machine()
	turn_start(m, "mk_fact_ghurids")
	choose(m, "mk_fact_ghurids", 2)
	for turn = 2, 15 do
		m.set_turn(turn)
		turn_start(m, "mk_fact_ghurids")
	end
	eq(#persia_log(m), 1)
	m.set_turn(16)
	turn_start(m, "mk_fact_ghurids")
	eq(persia_log(m), { { "trigger_dilemma", "mk_fact_ghurids", DILEMMA }, { "trigger_dilemma", "mk_fact_ghurids", DILEMMA } })
end)

test("MPC-1 MP: while snoozed, completing the regions again after losing one asks at once", function()
	local m, env = machine()
	turn_start(m, "mk_fact_ghurids")
	choose(m, "mk_fact_ghurids", 2)
	local has_required_regions = env.Has_Required_Regions
	env.Has_Required_Regions = function() return false end -- a region was lost
	m.set_turn(2)
	turn_start(m, "mk_fact_ghurids")
	env.Has_Required_Regions = has_required_regions -- and taken back
	local f = faction(m, "mk_fact_ghurids")
	m.fire("SettlementOccupied", { faction = function() return f end })
	eq(persia_log(m), { { "trigger_dilemma", "mk_fact_ghurids", DILEMMA }, { "trigger_dilemma", "mk_fact_ghurids", DILEMMA } })
end)

test("MPC-1 MP: after 'never', completing the regions again after losing one is never asked again", function()
	local m, env = machine()
	turn_start(m, "mk_fact_ghurids")
	choose(m, "mk_fact_ghurids", 3)
	local has_required_regions = env.Has_Required_Regions
	env.Has_Required_Regions = function() return false end -- a region was lost
	m.set_turn(2)
	turn_start(m, "mk_fact_ghurids")
	env.Has_Required_Regions = has_required_regions -- and taken back
	local f = faction(m, "mk_fact_ghurids")
	m.fire("SettlementOccupied", { faction = function() return f end })
	eq(persia_log(m), { { "trigger_dilemma", "mk_fact_ghurids", DILEMMA } })
end)

test("MPC-1 MP: another faction's capture between turns does not end a 15-turn snooze", function()
	local m = machine()
	turn_start(m, "mk_fact_ghurids")
	choose(m, "mk_fact_ghurids", 2)
	local other = faction(m, "mk_fact_hazaraspids")
	m.fire("SettlementOccupied", { faction = function() return other end })
	m.set_turn(2)
	turn_start(m, "mk_fact_ghurids")
	eq(persia_log(m), { { "trigger_dilemma", "mk_fact_ghurids", DILEMMA } })
end)

test("MPC-1 MP: another candidate's turn start does not end a 15-turn snooze", function()
	local m = machine()
	turn_start(m, "mk_fact_ghurids")
	choose(m, "mk_fact_ghurids", 2)
	m.set_turn(2)
	turn_start(m, "mk_fact_hazaraspids")
	turn_start(m, "mk_fact_ghurids")
	eq(persia_log(m), { { "trigger_dilemma", "mk_fact_ghurids", DILEMMA } })
end)

test("KPER-4 SP: forming Persia names the forming faction to Unlock_Achievement (1212 25.11.26: no achievement for an AI realm)", function()
	local m, env = machine({ multiplayer = false })
	local unlocked = {}
	env.IRONMAN_ENABLED = true
	env.Unlock_Achievement = function(key, faction_name) table.insert(unlocked, { key, faction_name }) end
	env.Persian_Empire_Formed("mk_fact_ghurids")
	eq(unlocked, { { "achievement_king_of_kings", "mk_fact_ghurids" } })
end)
