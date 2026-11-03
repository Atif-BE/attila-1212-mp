-- KBYZ-2 (blocker 1, phase 3; as KPOL-2): in MP a human Epirus, Nicaea or Trebizond holding Constantinople is asked
-- through a synced dilemma (MP_Choice) at its turn start instead of the empire being restored on its own. Taking the city
-- mid-turn only enables the panel entry (the question comes at the next turn start). AI factions and SP are unchanged.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local SCRIPTS = { "common/mk1212_common.lua", "common/mk1212_mp_choice.lua", "mechanics/decisions/mechanics_decisions.lua",
	"kingdoms/kingdom_byzantium.lua" }
local CITY = "att_reg_thracia_constantinopolis"
local DILEMMA = "mpfix_restore_byzantine_empire"

local function machine(opts)
	opts = opts or {}
	local function holds(key) return opts.city_owner == key and { CITY } or nil end
	local m = Mock.new({ multiplayer = opts.multiplayer ~= false, local_faction = opts.local_faction, turn = opts.turn, new_game = opts.new_game,
		factions = {
			{ name = "mk_fact_epirus", human = opts.epirus_human ~= false, regions = holds("mk_fact_epirus") or { "r_epirus" } },
			{ name = "mk_fact_nicaea", human = opts.nicaea_human ~= false, regions = holds("mk_fact_nicaea") },
			{ name = "mk_fact_trebizond", human = opts.trebizond_human, regions = holds("mk_fact_trebizond") },
			{ name = "mk_fact_hungary", human = true, regions = holds("mk_fact_hungary") },
			{ name = "mk_fact_latinempire", regions = holds("mk_fact_latinempire") or (opts.city_owner == nil and { CITY }) or nil },
		} })
	local env = Scenario.load(m, SCRIPTS)
	env.FACTIONS_DFN_LEVEL = {}
	env.highlight_component = function() end -- UI
	env.Add_Byzantium_Reconquest_Listeners = function() table.insert(m.log, { "Add_Byzantium_Reconquest_Listeners" }) end
	env.Add_MK1212_Common_Listeners()
	env.Add_MP_Choice_Listeners()
	env.Add_Kingdom_Byzantium_Listeners()
	return m, env
end

local function faction(m, key) return m.cm:model():world():faction_by_key(key) end

local function turn_start(m, key)
	local f = faction(m, key)
	m.fire("FactionTurnStart", { faction = function() return f end })
end

-- An army of this faction enters the garrison of a region (how 1212 sees Constantinople being taken).
local function enters_garrison(m, key, region_key)
	local f = faction(m, key)
	local character = {
		faction = function() return f end,
		region = function() return { name = function() return region_key end } end,
	}
	m.fire("CharacterEntersGarrison", { character = function() return character end })
end

local function choose(m, key, choice)
	local f = faction(m, key)
	m.fire("DilemmaChoiceMadeEvent", { faction = function() return f end, dilemma = function() return DILEMMA end, choice = function() return choice end })
end

local function byz_log(m)
	local out = {}
	for _, e in ipairs(m.log) do
		if e[1] == "trigger_dilemma" or e[1] == "set_faction_name_override" or e[1] == "show_message_event" or e[1] == "Add_Byzantium_Reconquest_Listeners" then
			table.insert(out, { e[1], e[2], e[3] })
		end
	end
	return out
end

-- Restoring the empire is a priority decision (Add_Decision's fourth argument, as in SP).
local function decisions(env)
	local out = {}
	for _, d in ipairs(env.PRIORITY_DECISIONS) do table.insert(out, { d[1], d[2], d[3] }) end
	for _, d in ipairs(env.AVAILABLE_DECISIONS) do table.insert(out, { "available", d[1], d[2], d[3] }) end
	return out
end

local function restored(key)
	return {
		{ "set_faction_name_override", key, "campaign_localised_strings_string_" .. key .. "_lvl4" },
		{ "Add_Byzantium_Reconquest_Listeners" },
		{ "show_message_event", key, "message_event_text_text_mk_event_byz_empire_restored_title" },
	}
end

local ASKED = { { "trigger_dilemma", "mk_fact_epirus", DILEMMA } }

test("MP: a human Epirus holding Constantinople is asked at its turn start, and nothing is restored yet", function()
	local m, env = machine({ city_owner = "mk_fact_epirus" })
	turn_start(m, "mk_fact_epirus")
	eq(byz_log(m), ASKED)
	eq(env.BYZANTINE_EMPIRE_FACTION, "NIL")
end)

test("MP: 'Restore the Empire' restores it identically on every machine, and it is not asked again", function()
	local function run(local_faction)
		local m, env = machine({ city_owner = "mk_fact_epirus", local_faction = local_faction })
		turn_start(m, "mk_fact_epirus")
		choose(m, "mk_fact_epirus", 0)
		m.model.turn_number = function() return 2 end
		turn_start(m, "mk_fact_epirus")
		return m, env
	end
	local m1, env1 = run("mk_fact_epirus")
	local m2 = run("mk_fact_nicaea")
	local expected = { ASKED[1] }
	for _, e in ipairs(restored("mk_fact_epirus")) do table.insert(expected, e) end
	eq(byz_log(m1), expected)
	eq(env1.BYZANTINE_EMPIRE_FACTION, "mk_fact_epirus")
	eq(env1.FACTIONS_DFN_LEVEL["mk_fact_epirus"], 4)
	eq_log(m1.log, m2.log)
	eq_log(m1.draws, m2.draws)
end)

test("MP: 'Not yet' restores nothing and is asked again at the next turn start", function()
	local m, env = machine({ city_owner = "mk_fact_epirus" })
	turn_start(m, "mk_fact_epirus")
	choose(m, "mk_fact_epirus", 1)
	m.model.turn_number = function() return 2 end
	turn_start(m, "mk_fact_epirus")
	eq(byz_log(m), { ASKED[1], ASKED[1] })
	eq(env.BYZANTINE_EMPIRE_FACTION, "NIL")
end)

test("MP: taking Constantinople mid-turn enables the panel entry; the question comes at the next turn start", function()
	local m, env = machine({ city_owner = "mk_fact_epirus" })
	env.FACTION_TURN = "mk_fact_epirus"
	enters_garrison(m, "mk_fact_epirus", CITY)
	enters_garrison(m, "mk_fact_epirus", CITY)
	eq(byz_log(m), {})
	eq(decisions(env)[1], { "restore_byzantine_empire", "mk_fact_epirus", true })
	m.model.turn_number = function() return 2 end
	turn_start(m, "mk_fact_epirus")
	eq(byz_log(m), ASKED)
end)

test("MP: the answer re-checks that the empire has not been restored meanwhile", function()
	local m, env = machine({ city_owner = "mk_fact_epirus" })
	turn_start(m, "mk_fact_epirus")
	env.BYZANTINE_EMPIRE_FACTION = "mk_fact_trebizond"
	choose(m, "mk_fact_epirus", 0)
	eq(byz_log(m), ASKED)
end)

test("MP: the answer re-checks the HRE: a faction that joined the Holy Roman Empire before answering forms nothing", function()
	local m, env = machine({ city_owner = "mk_fact_epirus" })
	turn_start(m, "mk_fact_epirus")
	env.mkHRE = { emperor_key = "mk_fact_hre", factions = { "mk_fact_hre", "mk_fact_epirus" } }
	choose(m, "mk_fact_epirus", 0)
	eq(byz_log(m), ASKED)
end)

test("MP: the answer re-checks that Constantinople is still held", function()
	local m, env = machine({ city_owner = "mk_fact_epirus" })
	turn_start(m, "mk_fact_epirus")
	m.cm:model():world():region_manager():region_by_key(CITY).owning_faction = function() return faction(m, "mk_fact_hungary") end
	choose(m, "mk_fact_epirus", 0)
	eq(byz_log(m), ASKED)
	eq(env.BYZANTINE_EMPIRE_FACTION, "NIL")
end)

test("MP: a pending offer is answered after a save and load", function()
	local m = machine({ city_owner = "mk_fact_epirus" })
	turn_start(m, "mk_fact_epirus")
	m.save()
	local m2, env2 = machine({ city_owner = "mk_fact_epirus" })
	m2.saved = m.saved
	m2.load()
	choose(m2, "mk_fact_epirus", 0)
	eq(byz_log(m2), restored("mk_fact_epirus"))
	eq(env2.BYZANTINE_EMPIRE_FACTION, "mk_fact_epirus")
end)

test("MP: an AI Trebizond taking Constantinople still restores the empire on its own", function()
	local m, env = machine({ city_owner = "mk_fact_trebizond" })
	enters_garrison(m, "mk_fact_trebizond", CITY)
	eq(byz_log(m), restored("mk_fact_trebizond"))
end)

test("MP: a human of another faction taking Constantinople is not asked (as in SP)", function()
	local m, env = machine({ city_owner = "mk_fact_hungary" })
	env.FACTION_TURN = "mk_fact_hungary"
	enters_garrison(m, "mk_fact_hungary", CITY)
	turn_start(m, "mk_fact_hungary")
	eq(byz_log(m), {})
	eq(env.BYZANTINE_EMPIRE_FACTION, "NIL")
end)

test("MP: a member of the Holy Roman Empire is not asked (as in SP)", function()
	local m, env = machine({ city_owner = "mk_fact_epirus" })
	env.mkHRE = { emperor_key = "mk_fact_hungary", factions = { "mk_fact_epirus" } }
	turn_start(m, "mk_fact_epirus")
	eq(byz_log(m), {})
end)

test("MP: not asked while Constantinople is held by someone else, and the panel entry is disabled again", function()
	local m, env = machine({ city_owner = "mk_fact_epirus" })
	turn_start(m, "mk_fact_epirus")
	choose(m, "mk_fact_epirus", 1)
	m.cm:model():world():region_manager():region_by_key(CITY).owning_faction = function() return faction(m, "mk_fact_latinempire") end
	m.model.turn_number = function() return 2 end
	turn_start(m, "mk_fact_epirus")
	eq(byz_log(m), ASKED)
	eq(decisions(env)[1], { "restore_byzantine_empire", "mk_fact_epirus", false })
end)

test("MP: a human Nicaea holding Constantinople is asked too, and restoring removes Epirus' entry as well", function()
	local m, env = machine({ city_owner = "mk_fact_nicaea" })
	turn_start(m, "mk_fact_nicaea")
	eq(byz_log(m), { { "trigger_dilemma", "mk_fact_nicaea", DILEMMA } })
	m.fire("DilemmaChoiceMadeEvent", { faction = function() return faction(m, "mk_fact_nicaea") end, dilemma = function() return DILEMMA end, choice = function() return 0 end })
	eq(env.BYZANTINE_EMPIRE_FACTION, "mk_fact_nicaea")
	eq(decisions(env), {})
end)

test("SP: unchanged, a human Epirus holding Constantinople gets the decision enabled and no dilemma", function()
	local m, env = machine({ multiplayer = false, new_game = true, local_faction = "mk_fact_epirus", city_owner = "mk_fact_epirus" })
	eq(decisions(env), { { "restore_byzantine_empire", "mk_fact_epirus", false } })
	turn_start(m, "mk_fact_epirus")
	eq(byz_log(m), {})
	eq(decisions(env), { { "restore_byzantine_empire", "mk_fact_epirus", true } })
	eq(env.BYZANTINE_EMPIRE_FACTION, "NIL")
end)

test("SP: unchanged, an AI Trebizond taking Constantinople restores the empire on its own", function()
	local m = machine({ multiplayer = false, city_owner = "mk_fact_trebizond" })
	enters_garrison(m, "mk_fact_trebizond", CITY)
	eq(byz_log(m), restored("mk_fact_trebizond"))
end)

test("MP panel: both human Byzantine successors hold the decision (same list on every machine), enabled when asked", function()
	local function run(local_faction)
		local m, env = machine({ city_owner = "mk_fact_epirus", local_faction = local_faction })
		local before = decisions(env)
		turn_start(m, "mk_fact_epirus")
		m.save()
		return before, decisions(env), m.saved.PRIORITY_DECISIONS
	end
	local before1, after1, saved1 = run("mk_fact_epirus")
	local before2, after2, saved2 = run("mk_fact_hungary")
	eq(before1, { { "restore_byzantine_empire", "mk_fact_epirus", false }, { "restore_byzantine_empire", "mk_fact_nicaea", false } })
	eq(after1, { { "restore_byzantine_empire", "mk_fact_epirus", true }, { "restore_byzantine_empire", "mk_fact_nicaea", false } })
	eq({ before2, after2, saved2 }, { before1, after1, saved1 })
end)

test("MP panel: the decision is removed on restoration, and is not added back on load", function()
	local m, env = machine({ city_owner = "mk_fact_epirus" })
	turn_start(m, "mk_fact_epirus")
	choose(m, "mk_fact_epirus", 0)
	eq(decisions(env), {})
	m.save()
	local m2, env2 = machine({ city_owner = "mk_fact_epirus" })
	m2.saved = m.saved
	m2.load()
	env2.Add_Kingdom_Byzantium_Listeners()
	eq(decisions(env2), {})
end)

test("MP panel: an MP save from before the panel gets the decision on load", function()
	local m, env = machine()
	m.saved = { AVAILABLE_DECISIONS = "", PRIORITY_DECISIONS = "", BYZANTINE_EMPIRE_FACTION = "NIL" }
	m.load()
	env.Add_Kingdom_Byzantium_Listeners()
	eq(decisions(env), { { "restore_byzantine_empire", "mk_fact_epirus", false }, { "restore_byzantine_empire", "mk_fact_nicaea", false } })
end)

test("MP panel: the humans' decisions are removed when an AI faction restores the empire", function()
	local m, env = machine({ city_owner = "mk_fact_trebizond" })
	eq(decisions(env), { { "restore_byzantine_empire", "mk_fact_epirus", false }, { "restore_byzantine_empire", "mk_fact_nicaea", false } })
	enters_garrison(m, "mk_fact_trebizond", CITY)
	eq(env.BYZANTINE_EMPIRE_FACTION, "mk_fact_trebizond")
	eq(decisions(env), {})
end)

test("MP: the Byzantine mission being issued only enables the panel entry; it asks nothing", function()
	local m, env = machine({ city_owner = "mk_fact_epirus" })
	env.FACTION_TURN = "mk_fact_epirus"
	local f = faction(m, "mk_fact_epirus")
	local mission = { mission_record_key = function() return "mk_mission_kingdom_byzantium" end }
	m.fire("MissionIssued", { faction = function() return f end, mission = function() return mission end })
	eq(byz_log(m), {})
	eq(decisions(env)[1], { "restore_byzantine_empire", "mk_fact_epirus", true })
end)

-- MPC-1: the snooze choices (SECOND/THIRD/FOURTH = ask again in 1 turn / in 15 turns / never) are kept by the MP choice library.
test("MPC-1 MP: 'not for 15 turns' is not asked again until 15 turns later, even when armies enter the city", function()
	local m = machine({ city_owner = "mk_fact_epirus" })
	turn_start(m, "mk_fact_epirus")
	choose(m, "mk_fact_epirus", 2)
	for turn = 2, 15 do
		m.set_turn(turn)
		turn_start(m, "mk_fact_epirus")
		enters_garrison(m, "mk_fact_epirus", CITY)
	end
	eq(byz_log(m), ASKED)
	m.set_turn(16)
	turn_start(m, "mk_fact_epirus")
	eq(byz_log(m), { ASKED[1], ASKED[1] })
end)

test("MPC-1 MP: while snoozed, losing Constantinople and taking it back asks at the next turn start", function()
	local m = machine({ city_owner = "mk_fact_epirus" })
	turn_start(m, "mk_fact_epirus")
	choose(m, "mk_fact_epirus", 2)
	local city = m.cm:model():world():region_manager():region_by_key(CITY)
	local epirus = city.owning_faction
	local hungary = faction(m, "mk_fact_hungary")
	city.owning_faction = function() return hungary end -- lost
	m.set_turn(2)
	turn_start(m, "mk_fact_epirus")
	city.owning_faction = epirus -- and taken back
	enters_garrison(m, "mk_fact_epirus", CITY)
	eq(byz_log(m), ASKED)
	m.set_turn(3)
	turn_start(m, "mk_fact_epirus")
	eq(byz_log(m), { ASKED[1], ASKED[1] })
end)

test("MPC-1 MP: after 'never', losing Constantinople and taking it back is never asked again", function()
	local m = machine({ city_owner = "mk_fact_epirus" })
	turn_start(m, "mk_fact_epirus")
	choose(m, "mk_fact_epirus", 3)
	local city = m.cm:model():world():region_manager():region_by_key(CITY)
	local epirus = city.owning_faction
	local hungary = faction(m, "mk_fact_hungary")
	city.owning_faction = function() return hungary end -- lost
	m.set_turn(2)
	turn_start(m, "mk_fact_epirus")
	city.owning_faction = epirus -- and taken back
	enters_garrison(m, "mk_fact_epirus", CITY)
	eq(byz_log(m), ASKED)
	m.set_turn(3)
	turn_start(m, "mk_fact_epirus")
	eq(byz_log(m), ASKED)
end)

test("MPC-1 MP: one successor's 'never' does not stop another human successor being asked later", function()
	local m = machine({ city_owner = "mk_fact_epirus" })
	turn_start(m, "mk_fact_epirus")
	choose(m, "mk_fact_epirus", 3)
	local city = m.cm:model():world():region_manager():region_by_key(CITY)
	local nicaea = faction(m, "mk_fact_nicaea")
	city.owning_faction = function() return nicaea end -- Nicaea takes Constantinople
	m.set_turn(2)
	turn_start(m, "mk_fact_epirus")
	turn_start(m, "mk_fact_nicaea")
	eq(byz_log(m), { ASKED[1], { "trigger_dilemma", "mk_fact_nicaea", DILEMMA } })
end)
