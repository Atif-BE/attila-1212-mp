-- BYZR-3 / BYZR-4 (blocker 1, phase 3): in MP restoring the Roman Empire is a choice (user, 2026-10-30): a human Byzantine
-- Empire meeting 1212's conditions is asked at its turn start through a synced dilemma (MP_Choice), as the Byzantine
-- restoration (KBYZ-2); meeting them mid-turn only enables the panel entry. The panel shows the decision view-only. AI
-- factions and SP are unchanged.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local SCRIPTS = { "common/mk1212_common.lua", "common/mk1212_mp_choice.lua", "mechanics/decisions/mechanics_decisions.lua",
	"byzantium/byzantium_regions.lua", "byzantium/byzantium_reconquest.lua" }
local CITY = "att_reg_thracia_constantinopolis"
local DILEMMA = "mpfix_restore_roman_empire"

local function machine(opts)
	opts = opts or {}
	local m = Mock.new({ multiplayer = opts.multiplayer ~= false, local_faction = opts.local_faction,
		factions = {
			{ name = "mk_fact_nicaea", human = opts.nicaea_human ~= false, regions = { CITY }, leader_cqi = 5 },
			{ name = "mk_fact_epirus", human = true },
			{ name = "mk_fact_latinempire", regions = opts.latins_alive and { "r_latin" } or nil },
		} })
	local env = Scenario.load(m, SCRIPTS)
	env.highlight_component = function() end -- UI
	env.LATIN_EMPIRE_KEY = "mk_fact_latinempire" -- from byzantium/main.lua
	env.FACTIONS_DFN_LEVEL = {}
	env.Check_Character_Age = function() end -- common's leader age check, not under test
	env.BYZANTINE_EMPIRE_FACTION = "mk_fact_nicaea"
	env.ROMAN_EMPIRE_RESTORED = opts.restored or false
	-- Every old Byzantine province held, unless a test says otherwise (1212's lists are long).
	-- The list must be a real one: a misspelled BYZ_REGIONS_* (nil) would fail in game inside the answer handler.
	env.Has_Required_Regions = function(_, list)
		if type(list) ~= "table" then error("Has_Required_Regions: not a region list") end
		return opts.provinces ~= false
	end
	env.Add_MK1212_Common_Listeners()
	env.Add_MP_Choice_Listeners()
	env.Add_Byzantium_Reconquest_Listeners()
	return m, env
end

local function faction(m, key) return m.cm:model():world():faction_by_key(key) end

local function turn_start(m, key, turn)
	if turn then m.model.turn_number = function() return turn end end
	local f = faction(m, key)
	m.fire("FactionTurnStart", { faction = function() return f end })
end

local function enters_garrison(m, key)
	local f = faction(m, key)
	local character = { faction = function() return f end }
	m.fire("CharacterEntersGarrison", { character = function() return character end })
end

local function choose(m, key, choice)
	local f = faction(m, key)
	m.fire("DilemmaChoiceMadeEvent", { faction = function() return f end, dilemma = function() return DILEMMA end, choice = function() return choice end })
end

local function decisions(env)
	local out = {}
	for _, d in ipairs(env.PRIORITY_DECISIONS) do table.insert(out, { d[1], d[2], d[3] }) end
	for _, d in ipairs(env.AVAILABLE_DECISIONS) do table.insert(out, { "available", d[1], d[2], d[3] }) end
	return out
end

local function rome_log(m)
	local out = {}
	for _, e in ipairs(m.log) do
		if e[1] == "trigger_dilemma" or (e[1] == "set_faction_name_override" and e[3]:find("roman", 1, true)) then
			table.insert(out, { e[1], e[2], e[3] })
		end
	end
	return out
end

local ENTRY = { "restore_roman_empire", "mk_fact_nicaea", false }
local ASKED = { "trigger_dilemma", "mk_fact_nicaea", DILEMMA }
local RESTORED = { "set_faction_name_override", "mk_fact_nicaea", "campaign_localised_strings_string_mk_faction_roman_empire" }

test("MP panel: a human Byzantine Empire holds 'Restore the Roman Empire' (same list on every machine), registered", function()
	local function run(local_faction)
		local m, env = machine({ local_faction = local_faction })
		m.save()
		return decisions(env), m.saved.PRIORITY_DECISIONS, env.REGISTRY_DECISIONS["restore_roman_empire"] ~= nil
	end
	local list1, saved1, registered = run("mk_fact_nicaea")
	local list2, saved2 = run("mk_fact_epirus")
	eq(list1, { ENTRY })
	ok(registered, "not registered in MP")
	eq({ list2, saved2 }, { list1, saved1 })
end)

test("MP panel: no entry for an AI Byzantine Empire, or once the Roman Empire is restored", function()
	local _, env = machine({ nicaea_human = false })
	eq(decisions(env), {})
	local _, env2 = machine({ restored = true })
	eq(decisions(env2), {})
end)

test("MP: a human Byzantine Empire meeting the conditions is asked at its turn start, and nothing is restored yet", function()
	local m, env = machine()
	turn_start(m, "mk_fact_nicaea")
	eq(rome_log(m), { ASKED })
	eq(env.ROMAN_EMPIRE_RESTORED, false)
	eq(decisions(env), { { "restore_roman_empire", "mk_fact_nicaea", true } })
end)

test("MP: 'Restore the Empire' restores it identically on every machine, and the entry goes", function()
	local function run(local_faction)
		local m, env = machine({ local_faction = local_faction })
		turn_start(m, "mk_fact_nicaea")
		choose(m, "mk_fact_nicaea", 0)
		turn_start(m, "mk_fact_nicaea", 2)
		return m, env
	end
	local m1, env1 = run("mk_fact_nicaea")
	local m2 = run("mk_fact_epirus")
	eq(rome_log(m1), { ASKED, RESTORED })
	eq(env1.ROMAN_EMPIRE_RESTORED, true)
	eq(decisions(env1), {})
	eq_log(m1.log, m2.log)
	eq_log(m1.draws, m2.draws)
end)

test("MP: 'Not yet' restores nothing and is asked again at the next turn start", function()
	local m, env = machine()
	turn_start(m, "mk_fact_nicaea")
	choose(m, "mk_fact_nicaea", 1)
	turn_start(m, "mk_fact_nicaea", 2)
	eq(rome_log(m), { ASKED, ASKED })
	eq(env.ROMAN_EMPIRE_RESTORED, false)
end)

test("MP: meeting the conditions mid-turn only enables the panel entry; the question comes at the next turn start", function()
	local m, env = machine()
	env.FACTION_TURN = "mk_fact_nicaea"
	enters_garrison(m, "mk_fact_nicaea")
	eq(rome_log(m), {})
	eq(decisions(env), { { "restore_roman_empire", "mk_fact_nicaea", true } })
end)

test("MP: the answer re-checks the conditions", function()
	local m, env = machine()
	turn_start(m, "mk_fact_nicaea")
	env.Has_Required_Regions = function() return false end -- a province was lost before the answer
	choose(m, "mk_fact_nicaea", 0)
	eq(rome_log(m), { ASKED })
	eq(env.ROMAN_EMPIRE_RESTORED, false)
end)

test("MP: the answer re-checks the HRE: a faction that joined the Holy Roman Empire before answering forms nothing", function()
	local m, env = machine()
	turn_start(m, "mk_fact_nicaea")
	env.mkHRE = { emperor_key = "mk_fact_hre", factions = { "mk_fact_hre", "mk_fact_nicaea" } }
	choose(m, "mk_fact_nicaea", 0)
	eq(rome_log(m), { ASKED })
end)

test("MP: the answer re-checks Constantinople and the Latin Empire's fall", function()
	local m, env = machine()
	turn_start(m, "mk_fact_nicaea")
	m.cm:model():world():region_manager():region_by_key(CITY).owning_faction = function() return faction(m, "mk_fact_epirus") end
	choose(m, "mk_fact_nicaea", 0)
	eq(env.ROMAN_EMPIRE_RESTORED, false)
	local m2, env2 = machine()
	turn_start(m2, "mk_fact_nicaea")
	faction(m2, "mk_fact_latinempire").has_faction_leader = function() return true end -- the Latins are back
	choose(m2, "mk_fact_nicaea", 0)
	eq(env2.ROMAN_EMPIRE_RESTORED, false)
end)

test("MP: not asked while the Latin Empire lives or a province is missing", function()
	local m = machine({ latins_alive = true })
	turn_start(m, "mk_fact_nicaea")
	eq(rome_log(m), {})
	local m2 = machine({ provinces = false })
	turn_start(m2, "mk_fact_nicaea")
	eq(rome_log(m2), {})
end)

test("MP: a member of the Holy Roman Empire is not asked (as in SP)", function()
	local m, env = machine()
	env.mkHRE = { emperor_key = "mk_fact_epirus", factions = { "mk_fact_nicaea" } }
	turn_start(m, "mk_fact_nicaea")
	eq(rome_log(m), {})
end)

test("MP: a pending offer is answered after a save and load", function()
	local m = machine()
	turn_start(m, "mk_fact_nicaea")
	m.save()
	local m2, env2 = machine()
	m2.saved = m.saved
	m2.load()
	choose(m2, "mk_fact_nicaea", 0)
	eq(env2.ROMAN_EMPIRE_RESTORED, true)
end)

test("MP: an AI Byzantine Empire still restores the Roman Empire on its own", function()
	local m = machine({ nicaea_human = false })
	turn_start(m, "mk_fact_nicaea")
	eq(rome_log(m), { RESTORED })
end)

test("SP: unchanged, a human Byzantine Empire gets the decision enabled and no dilemma", function()
	local m, env = machine({ multiplayer = false, local_faction = "mk_fact_nicaea" })
	env.Add_Decision("restore_roman_empire", "mk_fact_nicaea", false, true) -- SP adds it on the Byzantine restoration
	turn_start(m, "mk_fact_nicaea")
	eq(rome_log(m), {})
	eq(decisions(env), { { "restore_roman_empire", "mk_fact_nicaea", true } })
	ok(env.REGISTRY_DECISIONS["restore_roman_empire"] ~= nil, "SP registration lost")
end)

-- MPC-1: the snooze choices (SECOND/THIRD/FOURTH = ask again in 1 turn / in 15 turns / never) are kept by the MP choice library.
test("MPC-1 MP: 'not for 15 turns' is not asked again until 15 turns later, even when armies enter garrisons", function()
	local m = machine()
	turn_start(m, "mk_fact_nicaea")
	choose(m, "mk_fact_nicaea", 2)
	for turn = 2, 15 do
		turn_start(m, "mk_fact_nicaea", turn)
		enters_garrison(m, "mk_fact_nicaea")
	end
	eq(rome_log(m), { ASKED })
	turn_start(m, "mk_fact_nicaea", 16)
	eq(rome_log(m), { ASKED, ASKED })
end)

test("MPC-1 MP: while snoozed, losing a province and meeting the conditions again asks at the next turn start", function()
	local m, env = machine()
	turn_start(m, "mk_fact_nicaea")
	choose(m, "mk_fact_nicaea", 2)
	local has_required_regions = env.Has_Required_Regions
	env.Has_Required_Regions = function() return false end -- a province was lost
	turn_start(m, "mk_fact_nicaea", 2)
	env.Has_Required_Regions = has_required_regions -- and taken back
	enters_garrison(m, "mk_fact_nicaea")
	eq(rome_log(m), { ASKED })
	turn_start(m, "mk_fact_nicaea", 3)
	eq(rome_log(m), { ASKED, ASKED })
end)

test("MPC-1 MP: after 'never', losing a province and meeting the conditions again is never asked again", function()
	local m, env = machine()
	turn_start(m, "mk_fact_nicaea")
	choose(m, "mk_fact_nicaea", 3)
	local has_required_regions = env.Has_Required_Regions
	env.Has_Required_Regions = function() return false end -- a province was lost
	turn_start(m, "mk_fact_nicaea", 2)
	env.Has_Required_Regions = has_required_regions -- and taken back
	enters_garrison(m, "mk_fact_nicaea")
	eq(rome_log(m), { ASKED })
	turn_start(m, "mk_fact_nicaea", 3)
	eq(rome_log(m), { ASKED })
end)

test("BYZR-5 SP: restoring Rome names the restoring faction to Unlock_Achievement (1212 25.11.26: no achievement for an AI realm)", function()
	local m, env = machine({ multiplayer = false })
	local unlocked = {}
	env.IRONMAN_ENABLED = true
	env.Unlock_Achievement = function(key, faction_name) table.insert(unlocked, { key, faction_name }) end
	env.Roman_Empire_Restored("mk_fact_nicaea")
	eq(unlocked, { { "achievement_basileia_rhomaion", "mk_fact_nicaea" } })
end)
