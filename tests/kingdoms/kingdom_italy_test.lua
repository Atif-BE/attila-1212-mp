-- KITA-2 (blocker 1, phase 3; as KPOL-2 and KSPA-2): in MP a human Italian faction (ITALIAN_FACTIONS) holding the
-- Italian regions is asked through a synced dilemma (MP_Choice) instead of the kingdom forming on its own. AI factions
-- and SP are unchanged. Nine factions can hold Italy's decision (not a priority decision).

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local SCRIPTS = { "common/mk1212_common.lua", "common/mk1212_mp_choice.lua", "mechanics/decisions/mechanics_decisions.lua",
	"kingdoms/list_regions.lua", "kingdoms/kingdom_italy.lua" }
local ITALIAN_REGIONS = { "att_reg_liguria_mediolanum", "att_reg_liguria_segusio", "att_reg_liguria_genua", "att_reg_venetia_verona",
	"att_reg_venetia_ravenna", "att_reg_italia_fiorentia", "att_reg_italia_neapolis", "att_reg_magna_graecia_tarentum",
	"att_reg_magna_graecia_rhegium", "att_reg_magna_graecia_syracusae" }
local SOME_ITALIAN_REGIONS = { ITALIAN_REGIONS[1], ITALIAN_REGIONS[2], ITALIAN_REGIONS[3], ITALIAN_REGIONS[4], ITALIAN_REGIONS[5],
	ITALIAN_REGIONS[6], ITALIAN_REGIONS[7], ITALIAN_REGIONS[8], ITALIAN_REGIONS[9] }
-- The other seven Italian factions, AI unless a test says otherwise (every one is looked up when the panel is filled).
local OTHER_ITALIANS = { "mk_fact_bologna", "mk_fact_milan", "mk_fact_naples", "mk_fact_pisa", "mk_fact_savoy", "mk_fact_sicily", "mk_fact_verona" }
local DILEMMA = "mpfix_form_kingdom_italy"

local function machine(opts)
	opts = opts or {}
	local world = {
		{ name = "mk_fact_genoa", human = opts.genoa_human ~= false, regions = opts.genoa_regions or ITALIAN_REGIONS },
		{ name = "mk_fact_venice", human = opts.venice_human ~= false, regions = opts.venice_regions },
		{ name = "mk_fact_hungary", human = true, regions = opts.hungary_regions },
		{ name = "mk_fact_ai", regions = opts.ai_regions },
	}
	for _, key in ipairs(OTHER_ITALIANS) do
		local short = key:sub(9)
		table.insert(world, { name = key, human = opts[short .. "_human"], regions = opts[short .. "_regions"] })
	end
	local m = Mock.new({ multiplayer = opts.multiplayer ~= false, local_faction = opts.local_faction, turn = opts.turn, new_game = opts.new_game,
		factions = world })
	local env = Scenario.load(m, SCRIPTS)
	env.FACTIONS_DFN_LEVEL = {}
	env.highlight_component = function() end -- UI
	env.Add_MK1212_Common_Listeners()
	env.Add_MP_Choice_Listeners()
	env.Add_Kingdom_Italy_Listeners()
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
local function italy_log(m)
	local out = {}
	for _, e in ipairs(m.log) do
		if e[1] == "trigger_dilemma" or e[1] == "set_faction_name_override" or e[1] == "show_message_event" then
			table.insert(out, { e[1], e[2], e[3] })
		end
	end
	return out
end

-- Italy's decision is not a priority decision (as in SP).
local function decisions(env)
	local out = {}
	for _, d in ipairs(env.PRIORITY_DECISIONS) do table.insert(out, { "priority", d[1], d[2], d[3] }) end
	for _, d in ipairs(env.AVAILABLE_DECISIONS) do table.insert(out, { d[1], d[2], d[3] }) end
	return out
end

local FORMED = {
	{ "set_faction_name_override", "mk_fact_genoa", "campaign_localised_strings_string_mk_fact_genoa_lvl4" },
	{ "show_message_event", "mk_fact_genoa", "message_event_text_text_mk_event_Italian_kingdom_formed_title" },
}

test("MP: a human Genoa holding the regions is asked at its turn start, and nothing forms yet", function()
	local m, env = machine()
	turn_start(m, "mk_fact_genoa")
	eq(italy_log(m), { { "trigger_dilemma", "mk_fact_genoa", DILEMMA } })
	eq(env.ITALIAN_KINGDOM_FACTION, "NIL")
end)

test("MP: answering 'Proclaim the Kingdom' forms Italy on every machine, and it is not asked again", function()
	local function run(local_faction)
		local m, env = machine({ local_faction = local_faction })
		turn_start(m, "mk_fact_genoa")
		choose(m, "mk_fact_genoa", 0)
		m.model.turn_number = function() return 2 end
		turn_start(m, "mk_fact_genoa")
		return m, env
	end
	local m1, env1 = run("mk_fact_genoa")
	local m2 = run("mk_fact_hungary")
	eq(italy_log(m1), { { "trigger_dilemma", "mk_fact_genoa", DILEMMA }, FORMED[1], FORMED[2] })
	eq(env1.ITALIAN_KINGDOM_FACTION, "mk_fact_genoa")
	eq(env1.FACTIONS_DFN_LEVEL["mk_fact_genoa"], 4)
	eq_log(m1.log, m2.log)
	eq_log(m1.draws, m2.draws)
end)

test("MP: 'Not yet' forms nothing and is asked again at the next turn start", function()
	local m, env = machine()
	turn_start(m, "mk_fact_genoa")
	choose(m, "mk_fact_genoa", 1)
	m.model.turn_number = function() return 2 end
	turn_start(m, "mk_fact_genoa")
	eq(italy_log(m), { { "trigger_dilemma", "mk_fact_genoa", DILEMMA }, { "trigger_dilemma", "mk_fact_genoa", DILEMMA } })
	eq(env.ITALIAN_KINGDOM_FACTION, "NIL")
end)

test("MPC-2: an offer left unanswered is not triggered again: the engine still holds it", function()
	local m = machine()
	turn_start(m, "mk_fact_genoa")
	m.model.turn_number = function() return 2 end
	turn_start(m, "mk_fact_genoa")
	eq(italy_log(m), { { "trigger_dilemma", "mk_fact_genoa", DILEMMA } })
end)

test("MP: the answer re-checks that Italy has not formed meanwhile", function()
	local m, env = machine()
	turn_start(m, "mk_fact_genoa")
	env.ITALIAN_KINGDOM_FACTION = "mk_fact_ai"
	choose(m, "mk_fact_genoa", 0)
	eq(italy_log(m), { { "trigger_dilemma", "mk_fact_genoa", DILEMMA } })
end)

test("MP: the answer re-checks the HRE: a faction made Holy Roman Emperor before answering forms nothing", function()
	local m, env = machine()
	turn_start(m, "mk_fact_genoa")
	env.mkHRE = { emperor_key = "mk_fact_genoa", factions = { "mk_fact_genoa" } }
	choose(m, "mk_fact_genoa", 0)
	eq(italy_log(m), { { "trigger_dilemma", "mk_fact_genoa", DILEMMA } })
end)

test("MP: an HRE member that is not the emperor still forms it at the answer", function()
	local m, env = machine()
	turn_start(m, "mk_fact_genoa")
	env.mkHRE = { emperor_key = "mk_fact_hre", factions = { "mk_fact_hre", "mk_fact_genoa" } }
	choose(m, "mk_fact_genoa", 0)
	ok(#italy_log(m) > 1, "nothing formed")
end)

test("MP: a pending offer is answered after a save and load", function()
	local m = machine()
	turn_start(m, "mk_fact_genoa")
	m.save()
	local m2, env2 = machine()
	m2.saved = m.saved
	m2.load()
	choose(m2, "mk_fact_genoa", 0)
	eq(italy_log(m2), FORMED)
	eq(env2.ITALIAN_KINGDOM_FACTION, "mk_fact_genoa")
end)

test("MP: an AI Genoa still forms the kingdom on its own", function()
	local m, env = machine({ genoa_human = false })
	turn_start(m, "mk_fact_genoa")
	eq(italy_log(m), FORMED)
end)

test("MP: a human of another faction taking the last region is not asked (as in SP, the decision is Genoa's)", function()
	local m, env = machine({ genoa_regions = {}, hungary_regions = ITALIAN_REGIONS })
	env.FACTION_TURN = "mk_fact_hungary"
	local f = faction(m, "mk_fact_hungary")
	m.fire("SettlementOccupied", { faction = function() return f end })
	eq(italy_log(m), {})
	eq(env.ITALIAN_KINGDOM_FACTION, "NIL")
end)

test("MP: no second pop-up while the offer is pending (turn start, then a capture)", function()
	local m = machine()
	turn_start(m, "mk_fact_genoa")
	choose(m, "mk_fact_genoa", 1)
	local f = faction(m, "mk_fact_genoa")
	m.model.turn_number = function() return 2 end
	turn_start(m, "mk_fact_genoa") -- asked again
	m.fire("SettlementOccupied", { faction = function() return f end }) -- already pending: no second pop-up
	eq(#italy_log(m), 2)
end)

test("MP: not asked while a region is missing", function()
	local m = machine({ genoa_regions = SOME_ITALIAN_REGIONS, ai_regions = { ITALIAN_REGIONS[10] } })
	turn_start(m, "mk_fact_genoa")
	eq(italy_log(m), {})
end)

test("MP: the Holy Roman Emperor is not asked (as in SP)", function()
	local m, env = machine()
	env.mkHRE = { emperor_key = "mk_fact_genoa" }
	turn_start(m, "mk_fact_genoa")
	eq(italy_log(m), {})
end)

test("SP: unchanged, a human Genoa gets the decision enabled and no dilemma", function()
	local m, env = machine({ multiplayer = false, new_game = true, local_faction = "mk_fact_genoa" })
	eq(decisions(env), { { "form_kingdom_italy", "mk_fact_genoa", false } })
	turn_start(m, "mk_fact_genoa")
	eq(italy_log(m), {})
	eq(decisions(env), { { "form_kingdom_italy", "mk_fact_genoa", true } })
	eq(env.ITALIAN_KINGDOM_FACTION, "NIL")
end)

test("SP: unchanged, an AI Genoa forms the kingdom on its own", function()
	local m = machine({ multiplayer = false, genoa_human = false })
	turn_start(m, "mk_fact_genoa")
	eq(italy_log(m), FORMED)
end)

test("MP: after 'Not yet', capturing more settlements that turn does not ask again", function()
	local m = machine()
	turn_start(m, "mk_fact_genoa")
	choose(m, "mk_fact_genoa", 1)
	local f = faction(m, "mk_fact_genoa")
	m.fire("SettlementOccupied", { faction = function() return f end })
	m.fire("SettlementOccupied", { faction = function() return f end })
	eq(#italy_log(m), 1)
end)

test("MP: Genoa completing the regions mid-turn is asked then", function()
	local m, env = machine()
	env.ITALIAN_KINGDOM_REGIONS_OWNED = false -- its last check (e.g. its turn start) found a region missing
	env.FACTION_TURN = "mk_fact_genoa"
	local f = faction(m, "mk_fact_genoa")
	m.fire("SettlementOccupied", { faction = function() return f end })
	eq(italy_log(m), { { "trigger_dilemma", "mk_fact_genoa", DILEMMA } })
end)

test("MP: the answer re-checks that the regions are still held", function()
	local m, env = machine()
	turn_start(m, "mk_fact_genoa")
	env.Has_Required_Regions = function() return false end -- a region was lost before the answer
	choose(m, "mk_fact_genoa", 0)
	eq(italy_log(m), { { "trigger_dilemma", "mk_fact_genoa", DILEMMA } })
	eq(env.ITALIAN_KINGDOM_FACTION, "NIL")
end)

test("MP panel: both human Italian factions hold the decision (same list on every machine), enabled when asked", function()
	local function run(local_faction)
		local m, env = machine({ local_faction = local_faction })
		local before = decisions(env)
		turn_start(m, "mk_fact_genoa")
		m.save()
		return before, decisions(env), m.saved.AVAILABLE_DECISIONS
	end
	local before1, after1, saved1 = run("mk_fact_genoa")
	local before2, after2, saved2 = run("mk_fact_hungary")
	eq(before1, { { "form_kingdom_italy", "mk_fact_genoa", false }, { "form_kingdom_italy", "mk_fact_venice", false } })
	eq(after1, { { "form_kingdom_italy", "mk_fact_genoa", true }, { "form_kingdom_italy", "mk_fact_venice", false } })
	eq({ before2, after2, saved2 }, { before1, after1, saved1 })
end)

test("MP panel: the decision is removed when Italy forms, and is not added back on load", function()
	local m, env = machine()
	turn_start(m, "mk_fact_genoa")
	choose(m, "mk_fact_genoa", 0)
	eq(decisions(env), {})
	m.save()
	local m2, env2 = machine()
	m2.saved = m.saved
	m2.load()
	env2.Add_Kingdom_Italy_Listeners()
	eq(decisions(env2), {})
end)

test("MP panel: an MP save from before the panel gets the decision on load", function()
	local m, env = machine()
	m.saved = { AVAILABLE_DECISIONS = "", PRIORITY_DECISIONS = "", ITALIAN_KINGDOM_FACTION = "NIL" }
	m.load()
	env.Add_Kingdom_Italy_Listeners()
	eq(decisions(env), { { "form_kingdom_italy", "mk_fact_genoa", false }, { "form_kingdom_italy", "mk_fact_venice", false } })
end)

test("MP panel: no decision for an AI Genoa", function()
	local m, env = machine({ genoa_human = false, venice_human = false, genoa_regions = {}, ai_regions = ITALIAN_REGIONS })
	eq(decisions(env), {})
end)

test("MP panel: the humans' decisions are removed when an AI faction forms Italy instead", function()
	local m, env = machine({ genoa_regions = SOME_ITALIAN_REGIONS, ai_regions = { ITALIAN_REGIONS[10] } })
	eq(decisions(env), { { "form_kingdom_italy", "mk_fact_genoa", false }, { "form_kingdom_italy", "mk_fact_venice", false } })
	env.Has_Required_Regions = function(faction_name) return faction_name == "mk_fact_ai" end
	env.FACTION_TURN = "mk_fact_ai"
	local ai = faction(m, "mk_fact_ai")
	m.fire("SettlementOccupied", { faction = function() return ai end })
	eq(env.ITALIAN_KINGDOM_FACTION, "mk_fact_ai")
	eq(decisions(env), {})
end)

test("MP: a human Venice holding the regions is asked too, and forming removes Genoa's entry as well", function()
	local m, env = machine({ genoa_regions = {}, venice_regions = ITALIAN_REGIONS })
	turn_start(m, "mk_fact_venice")
	eq(italy_log(m), { { "trigger_dilemma", "mk_fact_venice", DILEMMA } })
	choose(m, "mk_fact_venice", 0)
	eq(env.ITALIAN_KINGDOM_FACTION, "mk_fact_venice")
	eq(env.FACTIONS_DFN_LEVEL["mk_fact_venice"], 4)
	eq(decisions(env), {})
end)

test("MP: a human from the rest of the Italian list (Sicily) holding the regions is asked as well", function()
	local m = machine({ genoa_regions = {}, sicily_human = true, sicily_regions = ITALIAN_REGIONS })
	turn_start(m, "mk_fact_sicily")
	eq(italy_log(m), { { "trigger_dilemma", "mk_fact_sicily", DILEMMA } })
end)

-- MPC-1: the snooze choices (SECOND/THIRD/FOURTH = ask again in 1 turn / in 15 turns / never) are kept by the MP choice library.
test("MPC-1 MP: 'not for 15 turns' is not asked again until 15 turns later", function()
	local m = machine()
	turn_start(m, "mk_fact_genoa")
	choose(m, "mk_fact_genoa", 2)
	for turn = 2, 15 do
		m.set_turn(turn)
		turn_start(m, "mk_fact_genoa")
	end
	eq(#italy_log(m), 1)
	m.set_turn(16)
	turn_start(m, "mk_fact_genoa")
	eq(italy_log(m), { { "trigger_dilemma", "mk_fact_genoa", DILEMMA }, { "trigger_dilemma", "mk_fact_genoa", DILEMMA } })
end)

test("MPC-1 MP: while snoozed, completing the regions again after losing one asks at once", function()
	local m, env = machine()
	turn_start(m, "mk_fact_genoa")
	choose(m, "mk_fact_genoa", 2)
	local has_required_regions = env.Has_Required_Regions
	env.Has_Required_Regions = function() return false end -- a region was lost
	m.set_turn(2)
	turn_start(m, "mk_fact_genoa")
	env.Has_Required_Regions = has_required_regions -- and taken back
	local f = faction(m, "mk_fact_genoa")
	m.fire("SettlementOccupied", { faction = function() return f end })
	eq(italy_log(m), { { "trigger_dilemma", "mk_fact_genoa", DILEMMA }, { "trigger_dilemma", "mk_fact_genoa", DILEMMA } })
end)

test("MPC-1 MP: after 'never', completing the regions again after losing one is never asked again", function()
	local m, env = machine()
	turn_start(m, "mk_fact_genoa")
	choose(m, "mk_fact_genoa", 3)
	local has_required_regions = env.Has_Required_Regions
	env.Has_Required_Regions = function() return false end -- a region was lost
	m.set_turn(2)
	turn_start(m, "mk_fact_genoa")
	env.Has_Required_Regions = has_required_regions -- and taken back
	local f = faction(m, "mk_fact_genoa")
	m.fire("SettlementOccupied", { faction = function() return f end })
	eq(italy_log(m), { { "trigger_dilemma", "mk_fact_genoa", DILEMMA } })
end)

test("MPC-1 MP: another faction's capture between turns does not end a 15-turn snooze", function()
	local m = machine()
	turn_start(m, "mk_fact_genoa")
	choose(m, "mk_fact_genoa", 2)
	local other = faction(m, "mk_fact_ai")
	m.fire("SettlementOccupied", { faction = function() return other end })
	m.set_turn(2)
	turn_start(m, "mk_fact_genoa")
	eq(italy_log(m), { { "trigger_dilemma", "mk_fact_genoa", DILEMMA } })
end)

test("MPC-1 MP: another candidate's turn start does not end a 15-turn snooze", function()
	local m = machine()
	turn_start(m, "mk_fact_genoa")
	choose(m, "mk_fact_genoa", 2)
	m.set_turn(2)
	turn_start(m, "mk_fact_venice")
	turn_start(m, "mk_fact_genoa")
	eq(italy_log(m), { { "trigger_dilemma", "mk_fact_genoa", DILEMMA } })
end)
