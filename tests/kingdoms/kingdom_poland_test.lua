-- KPOL-2 (blocker 1, phase 3): in MP a human Lesser Poland holding the Polish regions is asked through a
-- synced dilemma (MP_Choice) instead of the kingdom forming on its own. AI factions and SP are unchanged.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local SCRIPTS = { "common/mk1212_common.lua", "common/mk1212_mp_choice.lua", "mechanics/decisions/mechanics_decisions.lua",
	"kingdoms/list_regions.lua", "kingdoms/kingdom_poland.lua" }
local POLISH_REGIONS = { "att_reg_gothiscandza_ascaucalis", "att_reg_gothiscandza_gothiscandza", "att_reg_hercynia_budorgis", "att_reg_transcarpathia_belz" }
local DILEMMA = "mpfix_form_kingdom_poland"

local function machine(opts)
	opts = opts or {}
	local poland = { name = "mk_fact_lesserpoland", human = opts.poland_human ~= false, regions = opts.poland_regions or POLISH_REGIONS }
	local m = Mock.new({ multiplayer = opts.multiplayer ~= false, local_faction = opts.local_faction, turn = opts.turn, new_game = opts.new_game,
		factions = { poland, { name = "mk_fact_hungary", human = true, regions = opts.hungary_regions }, { name = "mk_fact_ai", regions = opts.ai_regions } } })
	local env = Scenario.load(m, SCRIPTS)
	env.FACTIONS_DFN_LEVEL = {}
	env.highlight_component = function() end -- UI
	env.Add_MK1212_Common_Listeners()
	env.Add_MP_Choice_Listeners()
	env.Add_Kingdom_Poland_Listeners()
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
local function poland_log(m)
	local out = {}
	for _, e in ipairs(m.log) do
		if e[1] == "trigger_dilemma" or e[1] == "set_faction_name_override" or e[1] == "show_message_event" then
			table.insert(out, { e[1], e[2], e[3] })
		end
	end
	return out
end

local function decisions(env)
	local out = {}
	for _, d in ipairs(env.AVAILABLE_DECISIONS) do table.insert(out, { d[1], d[2], d[3] }) end
	return out
end

local FORMED = {
	{ "set_faction_name_override", "mk_fact_lesserpoland", "campaign_localised_strings_string_mk_fact_lesserpoland_lvl2" },
	{ "show_message_event", "mk_fact_lesserpoland", "message_event_text_text_mk_event_polish_kingdom_formed_title" },
}

test("MP: a human Lesser Poland holding the regions is asked at its turn start, and nothing forms yet", function()
	local m, env = machine()
	turn_start(m, "mk_fact_lesserpoland")
	eq(poland_log(m), { { "trigger_dilemma", "mk_fact_lesserpoland", DILEMMA } })
	eq(env.POLISH_KINGDOM_FACTION, "NIL")
end)

test("MP: answering 'Proclaim the Kingdom' forms Poland on every machine, and it is not asked again", function()
	local function run(local_faction)
		local m, env = machine({ local_faction = local_faction })
		turn_start(m, "mk_fact_lesserpoland")
		choose(m, "mk_fact_lesserpoland", 0)
		m.model.turn_number = function() return 2 end
		turn_start(m, "mk_fact_lesserpoland")
		return m, env
	end
	local m1, env1 = run("mk_fact_lesserpoland")
	local m2 = run("mk_fact_hungary")
	eq(poland_log(m1), { { "trigger_dilemma", "mk_fact_lesserpoland", DILEMMA }, FORMED[1], FORMED[2] })
	eq(env1.POLISH_KINGDOM_FACTION, "mk_fact_lesserpoland")
	eq(env1.FACTIONS_DFN_LEVEL["mk_fact_lesserpoland"], 2)
	eq_log(m1.log, m2.log)
	eq_log(m1.draws, m2.draws)
end)

test("MP: 'Not yet' forms nothing and is asked again at the next turn start", function()
	local m, env = machine()
	turn_start(m, "mk_fact_lesserpoland")
	choose(m, "mk_fact_lesserpoland", 1)
	m.model.turn_number = function() return 2 end
	turn_start(m, "mk_fact_lesserpoland")
	eq(poland_log(m), { { "trigger_dilemma", "mk_fact_lesserpoland", DILEMMA }, { "trigger_dilemma", "mk_fact_lesserpoland", DILEMMA } })
	eq(env.POLISH_KINGDOM_FACTION, "NIL")
end)

test("MPC-2: an offer left unanswered is not triggered again: the engine still holds it", function()
	local m = machine()
	turn_start(m, "mk_fact_lesserpoland")
	m.model.turn_number = function() return 2 end
	turn_start(m, "mk_fact_lesserpoland")
	eq(poland_log(m), { { "trigger_dilemma", "mk_fact_lesserpoland", DILEMMA } })
end)

test("MP: the answer re-checks that Poland has not formed meanwhile", function()
	local m, env = machine()
	turn_start(m, "mk_fact_lesserpoland")
	env.POLISH_KINGDOM_FACTION = "mk_fact_ai"
	choose(m, "mk_fact_lesserpoland", 0)
	eq(poland_log(m), { { "trigger_dilemma", "mk_fact_lesserpoland", DILEMMA } })
end)

test("MP: the answer re-checks the HRE: a faction made Holy Roman Emperor before answering forms nothing", function()
	local m, env = machine()
	turn_start(m, "mk_fact_lesserpoland")
	env.mkHRE = { emperor_key = "mk_fact_lesserpoland", factions = { "mk_fact_lesserpoland" } }
	choose(m, "mk_fact_lesserpoland", 0)
	eq(poland_log(m), { { "trigger_dilemma", "mk_fact_lesserpoland", DILEMMA } })
end)

test("MP: an HRE member that is not the emperor still forms it at the answer", function()
	local m, env = machine()
	turn_start(m, "mk_fact_lesserpoland")
	env.mkHRE = { emperor_key = "mk_fact_hre", factions = { "mk_fact_hre", "mk_fact_lesserpoland" } }
	choose(m, "mk_fact_lesserpoland", 0)
	ok(#poland_log(m) > 1, "nothing formed")
end)

test("MP: a pending offer is answered after a save and load", function()
	local m = machine()
	turn_start(m, "mk_fact_lesserpoland")
	m.save()
	local m2, env2 = machine()
	m2.saved = m.saved
	m2.load()
	choose(m2, "mk_fact_lesserpoland", 0)
	eq(poland_log(m2), FORMED)
	eq(env2.POLISH_KINGDOM_FACTION, "mk_fact_lesserpoland")
end)

test("MP: an AI Lesser Poland still forms the kingdom on its own", function()
	local m, env = machine({ poland_human = false })
	turn_start(m, "mk_fact_lesserpoland")
	eq(poland_log(m), FORMED)
end)

test("MP: a human of another faction taking the last region is not asked (as in SP, the decision is Lesser Poland's)", function()
	local m, env = machine({ poland_regions = {}, hungary_regions = POLISH_REGIONS })
	env.FACTION_TURN = "mk_fact_hungary"
	local f = faction(m, "mk_fact_hungary")
	m.fire("SettlementOccupied", { faction = function() return f end })
	eq(poland_log(m), {})
	eq(env.POLISH_KINGDOM_FACTION, "NIL")
end)

test("MP: no second pop-up while the offer is pending (turn start, then a capture)", function()
	local m = machine()
	turn_start(m, "mk_fact_lesserpoland")
	choose(m, "mk_fact_lesserpoland", 1)
	local f = faction(m, "mk_fact_lesserpoland")
	m.model.turn_number = function() return 2 end
	turn_start(m, "mk_fact_lesserpoland") -- asked again
	m.fire("SettlementOccupied", { faction = function() return f end }) -- already pending: no second pop-up
	eq(#poland_log(m), 2)
end)

test("MP: not asked while a region is missing", function()
	local m = machine({ poland_regions = { POLISH_REGIONS[1], POLISH_REGIONS[2], POLISH_REGIONS[3] }, ai_regions = { POLISH_REGIONS[4] } })
	turn_start(m, "mk_fact_lesserpoland")
	eq(poland_log(m), {})
end)

test("MP: the Holy Roman Emperor is not asked (as in SP)", function()
	local m, env = machine()
	env.mkHRE = { emperor_key = "mk_fact_lesserpoland" }
	turn_start(m, "mk_fact_lesserpoland")
	eq(poland_log(m), {})
end)

test("SP: unchanged, a human Lesser Poland gets the decision enabled and no dilemma", function()
	local m, env = machine({ multiplayer = false, new_game = true, local_faction = "mk_fact_lesserpoland" })
	eq(decisions(env), { { "form_kingdom_poland", "mk_fact_lesserpoland", false } })
	turn_start(m, "mk_fact_lesserpoland")
	eq(poland_log(m), {})
	eq(decisions(env), { { "form_kingdom_poland", "mk_fact_lesserpoland", true } })
	eq(env.POLISH_KINGDOM_FACTION, "NIL")
end)

test("SP: unchanged, an AI Lesser Poland forms the kingdom on its own", function()
	local m = machine({ multiplayer = false, poland_human = false })
	turn_start(m, "mk_fact_lesserpoland")
	eq(poland_log(m), FORMED)
end)

test("MP: after 'Not yet', capturing more settlements that turn does not ask again", function()
	local m = machine()
	turn_start(m, "mk_fact_lesserpoland")
	choose(m, "mk_fact_lesserpoland", 1)
	local f = faction(m, "mk_fact_lesserpoland")
	m.fire("SettlementOccupied", { faction = function() return f end })
	m.fire("SettlementOccupied", { faction = function() return f end })
	eq(#poland_log(m), 1)
end)

test("MP: Lesser Poland completing the regions mid-turn is asked then", function()
	local m, env = machine()
	env.POLISH_KINGDOM_REGIONS_OWNED = false -- its last check (e.g. its turn start) found a region missing
	env.FACTION_TURN = "mk_fact_lesserpoland"
	local f = faction(m, "mk_fact_lesserpoland")
	m.fire("SettlementOccupied", { faction = function() return f end })
	eq(poland_log(m), { { "trigger_dilemma", "mk_fact_lesserpoland", DILEMMA } })
end)

test("MP: the answer re-checks that the regions are still held", function()
	local m, env = machine()
	turn_start(m, "mk_fact_lesserpoland")
	env.Has_Required_Regions = function() return false end -- a region was lost before the answer
	choose(m, "mk_fact_lesserpoland", 0)
	eq(poland_log(m), { { "trigger_dilemma", "mk_fact_lesserpoland", DILEMMA } })
	eq(env.POLISH_KINGDOM_FACTION, "NIL")
end)

test("MP panel: a human Lesser Poland holds the decision (same list on every machine), enabled when it is asked", function()
	local function run(local_faction)
		local m, env = machine({ local_faction = local_faction })
		local before = decisions(env)
		turn_start(m, "mk_fact_lesserpoland")
		m.save()
		return before, decisions(env), m.saved.AVAILABLE_DECISIONS
	end
	local before1, after1, saved1 = run("mk_fact_lesserpoland")
	local before2, after2, saved2 = run("mk_fact_hungary")
	eq(before1, { { "form_kingdom_poland", "mk_fact_lesserpoland", false } })
	eq(after1, { { "form_kingdom_poland", "mk_fact_lesserpoland", true } })
	eq({ before2, after2, saved2 }, { before1, after1, saved1 })
end)

test("MP panel: the decision is removed when Poland forms, and is not added back on load", function()
	local m, env = machine()
	turn_start(m, "mk_fact_lesserpoland")
	choose(m, "mk_fact_lesserpoland", 0)
	eq(decisions(env), {})
	m.save()
	local m2, env2 = machine()
	m2.saved = m.saved
	m2.load()
	env2.Add_Kingdom_Poland_Listeners()
	eq(decisions(env2), {})
end)

test("MP panel: an MP save from before the panel gets the decision on load", function()
	local m, env = machine()
	m.saved = { AVAILABLE_DECISIONS = "", PRIORITY_DECISIONS = "", POLISH_KINGDOM_FACTION = "NIL" }
	m.load()
	env.Add_Kingdom_Poland_Listeners()
	eq(decisions(env), { { "form_kingdom_poland", "mk_fact_lesserpoland", false } })
end)

test("MP panel: no decision for an AI Lesser Poland", function()
	local m, env = machine({ poland_human = false, poland_regions = {}, ai_regions = POLISH_REGIONS })
	eq(decisions(env), {})
end)

test("MP panel: the human's decision is removed when an AI faction forms Poland instead", function()
	local m, env = machine({ poland_regions = { POLISH_REGIONS[1] }, ai_regions = { POLISH_REGIONS[2], POLISH_REGIONS[3], POLISH_REGIONS[4] } })
	eq(decisions(env), { { "form_kingdom_poland", "mk_fact_lesserpoland", false } })
	env.Has_Required_Regions = function(faction_name) return faction_name == "mk_fact_ai" end
	env.FACTION_TURN = "mk_fact_ai"
	local ai = faction(m, "mk_fact_ai")
	m.fire("SettlementOccupied", { faction = function() return ai end })
	eq(env.POLISH_KINGDOM_FACTION, "mk_fact_ai")
	eq(decisions(env), {})
end)

-- MPC-1: the snooze choices (SECOND/THIRD/FOURTH = ask again in 1 turn / in 15 turns / never) are kept by the MP choice library.
test("MPC-1 MP: 'not for 15 turns' is not asked again until 15 turns later", function()
	local m = machine()
	turn_start(m, "mk_fact_lesserpoland")
	choose(m, "mk_fact_lesserpoland", 2)
	for turn = 2, 15 do
		m.set_turn(turn)
		turn_start(m, "mk_fact_lesserpoland")
	end
	eq(#poland_log(m), 1)
	m.set_turn(16)
	turn_start(m, "mk_fact_lesserpoland")
	eq(poland_log(m), { { "trigger_dilemma", "mk_fact_lesserpoland", DILEMMA }, { "trigger_dilemma", "mk_fact_lesserpoland", DILEMMA } })
end)

test("MPC-1 MP: while snoozed, completing the regions again after losing one asks at once", function()
	local m, env = machine()
	turn_start(m, "mk_fact_lesserpoland")
	choose(m, "mk_fact_lesserpoland", 2)
	local has_required_regions = env.Has_Required_Regions
	env.Has_Required_Regions = function() return false end -- a region was lost
	m.set_turn(2)
	turn_start(m, "mk_fact_lesserpoland")
	env.Has_Required_Regions = has_required_regions -- and taken back
	local f = faction(m, "mk_fact_lesserpoland")
	m.fire("SettlementOccupied", { faction = function() return f end })
	eq(poland_log(m), { { "trigger_dilemma", "mk_fact_lesserpoland", DILEMMA }, { "trigger_dilemma", "mk_fact_lesserpoland", DILEMMA } })
end)

test("MPC-1 MP: after 'never', completing the regions again after losing one is never asked again", function()
	local m, env = machine()
	turn_start(m, "mk_fact_lesserpoland")
	choose(m, "mk_fact_lesserpoland", 3)
	local has_required_regions = env.Has_Required_Regions
	env.Has_Required_Regions = function() return false end -- a region was lost
	m.set_turn(2)
	turn_start(m, "mk_fact_lesserpoland")
	env.Has_Required_Regions = has_required_regions -- and taken back
	local f = faction(m, "mk_fact_lesserpoland")
	m.fire("SettlementOccupied", { faction = function() return f end })
	eq(poland_log(m), { { "trigger_dilemma", "mk_fact_lesserpoland", DILEMMA } })
end)

test("MPC-1 MP: another faction's capture between turns does not end a 15-turn snooze", function()
	local m = machine()
	turn_start(m, "mk_fact_lesserpoland")
	choose(m, "mk_fact_lesserpoland", 2)
	local other = faction(m, "mk_fact_ai")
	m.fire("SettlementOccupied", { faction = function() return other end })
	m.set_turn(2)
	turn_start(m, "mk_fact_lesserpoland")
	eq(poland_log(m), { { "trigger_dilemma", "mk_fact_lesserpoland", DILEMMA } })
end)
