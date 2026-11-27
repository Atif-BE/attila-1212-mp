-- PFAV-7 (blocker 1, phase 3; decided UX 2026-10-30): "Ask the Pope for money" in MP. A human Catholic faction that is
-- not excommunicated and whose Papal Favour is above 7 is asked once, at its turn start, through a synced dilemma.
-- "Not now" (or no answer) is not asked again until its favour has dropped to 7 or below and risen above 7 again.
-- The panel shows the decision view-only, per faction. SP is unchanged.
-- S-008: on 1212 25.11.26's favour file, with the College loaded (as mechanics_pope.lua requires it); 1212's new rule that
-- there must be a Pope (the See not vacant) holds in MP too.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local SCRIPTS = { "common/mk1212_common.lua", "common/mk1212_mp_choice.lua", "mechanics/decisions/mechanics_decisions.lua",
	"mechanics/pope/mechanics_pope_college.lua", "mechanics/pope/mechanics_pope_favour.lua" }
local CATHOLIC = "att_rel_chr_catholic"
local DILEMMA = "mpfix_ask_pope_for_money"

local function machine(opts)
	opts = opts or {}
	local m = Mock.new({ multiplayer = opts.multiplayer ~= false, local_faction = opts.local_faction, turn = opts.turn or 2,
		factions = {
			{ name = "mk_fact_france", human = opts.france_human ~= false, religion = opts.france_religion or CATHOLIC },
			{ name = "mk_fact_england", human = true, religion = CATHOLIC },
			{ name = "mk_fact_ai", religion = CATHOLIC },
			{ name = "mk_fact_papacy", religion = CATHOLIC, regions = { "r_rome" } },
		} })
	local env = Scenario.load(m, SCRIPTS)
	env.highlight_component = function() end -- UI
	if opts.real_turn_start then
		env.CURRENT_POPE = 1 -- mechanics_pope.lua
		env.FACTIONS_DFN_LEVEL = {} -- mechanics_dynamic_faction_names.lua
	else
		-- 1212's own per-turn favour drift and bundle refresh (mechanics_pope_favour_test.lua), except where a test asks for them.
		env.FactionTurnStart_Check_Catholic_Nations = function() end
		env.Activate_Papal_Favour_System = function() end
	end
	env.PAPAL_FAVOUR_SYSTEM_ACTIVE = true
	env.FACTION_POPE_FAVOUR = { mk_fact_france = opts.favour or 8, mk_fact_england = 5, mk_fact_ai = 9 }
	env.FACTION_EXCOMMUNICATED = {}
	env.Add_MK1212_Common_Listeners()
	env.Add_MP_Choice_Listeners()
	env.Add_Pope_Favour_Listeners()
	return m, env
end

local function faction(m, key) return m.cm:model():world():faction_by_key(key) end

local function turn_start(m, key, turn)
	if turn then m.model.turn_number = function() return turn end end
	local f = faction(m, key)
	m.fire("FactionTurnStart", { faction = function() return f end })
end

local function choose(m, key, choice)
	local f = faction(m, key)
	m.fire("DilemmaChoiceMadeEvent", { faction = function() return f end, dilemma = function() return DILEMMA end, choice = function() return choice end })
end

local function money_log(m)
	local out = {}
	for _, e in ipairs(m.log) do
		if e[1] == "trigger_dilemma" or e[1] == "treasury_mod" then table.insert(out, { e[1], e[2], e[3] }) end
	end
	return out
end

local function decisions(env)
	local out = {}
	for _, d in ipairs(env.PRIORITY_DECISIONS) do table.insert(out, { "priority", d[1], d[2], d[3] }) end
	for _, d in ipairs(env.AVAILABLE_DECISIONS) do table.insert(out, { d[1], d[2], d[3] }) end
	return out
end

local ASKED = { "trigger_dilemma", "mk_fact_france", DILEMMA }

test("MP: a human Catholic with favour above 7 is asked at its turn start", function()
	local m = machine()
	turn_start(m, "mk_fact_france")
	eq(money_log(m), { ASKED })
end)

test("MP: asking for the money pays by favour and costs 3 favour, identically on every machine", function()
	local function run(local_faction, favour)
		local m, env = machine({ local_faction = local_faction, favour = favour })
		turn_start(m, "mk_fact_france")
		choose(m, "mk_fact_france", 0)
		return m, env
	end
	for favour, money in pairs({ [8] = 5000, [9] = 7500, [10] = 10000 }) do
		local m1, env1 = run("mk_fact_france", favour)
		local m2 = run("mk_fact_england", favour)
		eq(money_log(m1), { ASKED, { "treasury_mod", "mk_fact_france", money } })
		eq(env1.FACTION_POPE_FAVOUR["mk_fact_france"], favour - 3)
		eq_log(m1.log, m2.log)
		eq_log(m1.draws, m2.draws)
	end
end)

test("MP: 'Not now' is not asked again while the favour stays above 7", function()
	local m = machine()
	turn_start(m, "mk_fact_france", 2)
	choose(m, "mk_fact_france", 1)
	turn_start(m, "mk_fact_france", 3)
	turn_start(m, "mk_fact_france", 4)
	eq(money_log(m), { ASKED })
end)

test("MP: an unanswered offer is not asked again either", function()
	local m = machine()
	turn_start(m, "mk_fact_france", 2)
	turn_start(m, "mk_fact_france", 3)
	eq(money_log(m), { ASKED })
end)

test("MP: asked again once the favour has dropped to 7 or below and risen above 7 again", function()
	local m, env = machine()
	turn_start(m, "mk_fact_france", 2)
	choose(m, "mk_fact_france", 1)
	env.FACTION_POPE_FAVOUR["mk_fact_france"] = 7
	turn_start(m, "mk_fact_france", 3)
	env.FACTION_POPE_FAVOUR["mk_fact_france"] = 8
	turn_start(m, "mk_fact_france", 4)
	eq(money_log(m), { ASKED, ASKED })
end)

test("MP: after taking the money (favour then 7 or below), asked again when the favour is back above 7", function()
	local m, env = machine({ favour = 10 })
	turn_start(m, "mk_fact_france", 2)
	choose(m, "mk_fact_france", 0)
	turn_start(m, "mk_fact_france", 3) -- favour 7
	env.FACTION_POPE_FAVOUR["mk_fact_france"] = 8
	turn_start(m, "mk_fact_france", 4)
	eq(money_log(m), { ASKED, { "treasury_mod", "mk_fact_france", 10000 }, ASKED })
end)

test("MP: not asked at favour 7, when excommunicated, when not Catholic, or as an AI faction", function()
	local m = machine({ favour = 7 })
	turn_start(m, "mk_fact_france")
	eq(money_log(m), {})
	local m2, env2 = machine()
	env2.FACTION_EXCOMMUNICATED["mk_fact_france"] = true
	turn_start(m2, "mk_fact_france")
	eq(money_log(m2), {})
	local m3 = machine({ france_religion = "att_rel_chr_orthodox" })
	turn_start(m3, "mk_fact_france")
	eq(money_log(m3), {})
	local m4 = machine()
	turn_start(m4, "mk_fact_ai")
	eq(money_log(m4), {})
end)

test("MP: not asked while the papal favour system is off (the Papal States are dead)", function()
	local m, env = machine()
	env.PAPAL_FAVOUR_SYSTEM_ACTIVE = false
	turn_start(m, "mk_fact_france")
	eq(money_log(m), {})
end)

test("MP: the answer re-checks the favour and excommunication", function()
	local m, env = machine()
	turn_start(m, "mk_fact_france")
	env.FACTION_POPE_FAVOUR["mk_fact_france"] = 6
	choose(m, "mk_fact_france", 0)
	eq(money_log(m), { ASKED })
	local m2, env2 = machine()
	turn_start(m2, "mk_fact_france")
	env2.FACTION_EXCOMMUNICATED["mk_fact_france"] = true
	choose(m2, "mk_fact_france", 0)
	eq(money_log(m2), { ASKED })
end)

test("MP: 'already asked' survives a save and load", function()
	local m = machine()
	turn_start(m, "mk_fact_france", 2)
	choose(m, "mk_fact_france", 1)
	m.save()
	local m2, env2 = machine()
	m2.saved = m.saved
	m2.load()
	env2.FACTION_POPE_FAVOUR["mk_fact_france"] = 8
	turn_start(m2, "mk_fact_france", 3)
	eq(money_log(m2), {})
end)

test("MP panel: each human Catholic holds the decision, enabled above favour 7 (same list on every machine)", function()
	local function run(local_faction)
		local m, env = machine({ local_faction = local_faction })
		turn_start(m, "mk_fact_france")
		turn_start(m, "mk_fact_england")
		m.save()
		return decisions(env), m.saved.AVAILABLE_DECISIONS
	end
	local list1, saved1 = run("mk_fact_france")
	local list2, saved2 = run("mk_fact_england")
	eq(list1, { { "ask_pope_for_money", "mk_fact_france", true }, { "ask_pope_for_money", "mk_fact_england", false } })
	eq({ list2, saved2 }, { list1, saved1 })
end)

test("MP panel: the entry is removed at the turn start after the faction is excommunicated", function()
	local m, env = machine()
	turn_start(m, "mk_fact_france")
	eq(decisions(env), { { "ask_pope_for_money", "mk_fact_france", true } })
	env.FACTION_EXCOMMUNICATED["mk_fact_france"] = true
	turn_start(m, "mk_fact_france", 3)
	eq(decisions(env), {})
end)

test("SP: unchanged, no dilemma at the turn start", function()
	local m = machine({ multiplayer = false, local_faction = "mk_fact_france" })
	turn_start(m, "mk_fact_france")
	eq(money_log(m), {})
end)

-- 1212's own conversion handler clears the faction's favour at once; the panel entry must go with it (its tooltip reads
-- the favour), not wait for the next turn start.
test("MP panel: leaving the Church mid-turn removes the entry at once", function()
	local m, env = machine()
	turn_start(m, "mk_fact_france")
	eq(decisions(env), { { "ask_pope_for_money", "mk_fact_france", true } })
	local f = faction(m, "mk_fact_france")
	f.state_religion = function() return "att_rel_chr_orthodox" end
	env.Update_Pope_Favour = function() end
	env.Remove_Excommunication_Manual = function() end
	env.FactionReligionConverted_Pope({ faction = function() return f end }) -- registered by Activate_Papal_Favour_System (stubbed here)
	eq(env.FACTION_POPE_FAVOUR["mk_fact_france"], nil)
	eq(decisions(env), {})
end)

-- DEC-UI-5 review: now that the MP panel can act, the entry follows the favour at once, per faction, as in SP
-- (Update_Pope_Favour), not only at the next turn start.
test("MP: a favour change mid-turn enables or disables that faction's entry at once, as SP does", function()
	local m, env = machine()
	turn_start(m, "mk_fact_france")
	turn_start(m, "mk_fact_england")
	eq(decisions(env), { { "ask_pope_for_money", "mk_fact_france", true }, { "ask_pope_for_money", "mk_fact_england", false } })
	env.Subtract_Pope_Favour("mk_fact_france", 3, "borrowed_money")
	eq(decisions(env)[1], { "ask_pope_for_money", "mk_fact_france", false })
	env.Add_Pope_Favour("mk_fact_england", 4, "test")
	eq(decisions(env)[2], { "ask_pope_for_money", "mk_fact_england", true })
	eq(decisions(env)[1], { "ask_pope_for_money", "mk_fact_france", false })
end)

-- 1212 25.11.26: no money while the See is vacant (the College is electing a Pope).
test("MP: not asked while the See is vacant, and an answer given then pays nothing", function()
	local m, env = machine()
	env.CONCLAVE_VACANCY_TURN = 2
	turn_start(m, "mk_fact_france")
	eq(money_log(m), {})
	eq(decisions(env), { { "ask_pope_for_money", "mk_fact_france", false } })
	local m2, env2 = machine()
	turn_start(m2, "mk_fact_france")
	env2.CONCLAVE_VACANCY_TURN = 2
	choose(m2, "mk_fact_france", 0)
	eq(money_log(m2), { ASKED })
	eq(env2.FACTION_POPE_FAVOUR["mk_fact_france"], 8)
end)

test("MP: once a Pope is elected, a faction kept waiting by the vacancy is asked", function()
	local m, env = machine()
	env.CONCLAVE_VACANCY_TURN = 2
	turn_start(m, "mk_fact_france", 2)
	env.CONCLAVE_VACANCY_TURN = 0
	turn_start(m, "mk_fact_france", 3)
	eq(money_log(m), { ASKED })
end)

-- The whole turn start: 1212's own favour listener (bundles, drift, Papal Peace) runs first, then the offer, then the answer.
test("MP: with 1212's own turn-start listener first, the money is asked and paid identically on two machines", function()
	local function run(local_faction)
		local m, env = machine({ local_faction = local_faction, favour = 9, real_turn_start = true })
		turn_start(m, "mk_fact_france")
		turn_start(m, "mk_fact_england")
		choose(m, "mk_fact_france", 0)
		return m, env
	end
	local m1, env1 = run("mk_fact_france")
	local m2, env2 = run("mk_fact_england")
	eq(money_log(m1), { ASKED, { "treasury_mod", "mk_fact_france", 7500 } })
	eq(env1.FACTION_POPE_FAVOUR["mk_fact_france"], 6)
	eq_log(m2.log, m1.log)
	eq_log(m2.draws, m1.draws)
	eq(decisions(env2), decisions(env1))
end)
