-- ENG-3 (E1): England's Normandy mission success reads an undefined global.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local FACTIONS = {
	{ name = "mk_fact_france", human = true, wars = { "mk_fact_england", "eng_ally" } },
	{ name = "mk_fact_england", allies = { "eng_ally" } },
	{ name = "eng_ally" },
	{ name = "bystander", wars = { "mk_fact_france" } },
}

local function load(script)
	local m = Mock.new({ multiplayer = true, factions = FACTIONS })
	local env = Scenario.load(m, { "common/mk1212_common.lua", script })
	return m, env
end

test("ENG-3: England taking Normandy ends the English mission and neutralises England and France", function()
	local m, env = load("story/story_england.lua")
	env.ENGLISH_MISSION_ACTIVE = true
	local england = m.cm:model():world():faction_by_key("mk_fact_england")
	env.MissionSucceeded_England({
		faction = function() return england end,
		mission = function() return { mission_record_key = function() return "mk_mission_story_england_take_normandy" end } end,
	})
	eq(env.ENGLISH_MISSION_ACTIVE, false)
	-- The real SetFactionsNeutral: the forced England/France AI stances are cleared both ways.
	eq_log(m.log, {
		{ "cai_strategic_stance_manager_clear_all_promotions_between_factions", "mk_fact_england", "mk_fact_france" },
		{ "cai_strategic_stance_manager_clear_all_blocking_between_factions", "mk_fact_england", "mk_fact_france" },
		{ "cai_strategic_stance_manager_clear_all_promotions_between_factions", "mk_fact_france", "mk_fact_england" },
		{ "cai_strategic_stance_manager_clear_all_blocking_between_factions", "mk_fact_france", "mk_fact_england" },
	})
end)

test("ENG-3: other England missions change nothing", function()
	local m, env = load("story/story_england.lua")
	env.ENGLISH_MISSION_ACTIVE = true
	local england = m.cm:model():world():faction_by_key("mk_fact_england")
	env.MissionSucceeded_England({
		faction = function() return england end,
		mission = function() return { mission_record_key = function() return "some_other_mission" end } end,
	})
	eq(env.ENGLISH_MISSION_ACTIVE, true)
	eq_log(m.log, {})
end)

-- ENG-1 / FRA-2 (M1): on France's mission turn, only France's own story script decides France's
-- "survive the invasion" mission (user decision, 2026-10-29). England's script used to force it
-- to succeed first, whenever France is human.
local function france_mission_turn(rouen_owner, england_human)
	local factions = {
		{ name = "mk_fact_france", human = true },
		{ name = "mk_fact_england", human = england_human, wars = { "mk_fact_france" } },
		{ name = "mk_fact_earldoms" }, { name = "mk_fact_toulouse" }, { name = "mk_fact_hre" },
	}
	for _, f in ipairs(factions) do
		if f.name == rouen_owner then f.regions = { "att_reg_lugdunensis_rotomagus" } end
	end
	local m = Mock.new({ multiplayer = true, turn = 6, factions = factions })
	local env = Scenario.load(m, { "common/mk1212_common.lua", "story/story_england.lua", "story/story_france.lua" })
	env.FRANCE_MISSION_ACTIVE = true
	env.FRANCE_SECOND_DILEMMA_ISSUED = true -- not under test
	local france = m.cm:model():world():faction_by_key("mk_fact_france")
	local ctx = { faction = function() return france end }
	env.FactionTurnStart_England(ctx)
	env.FactionTurnStart_France(ctx)
	local overrides = {}
	for _, e in ipairs(m.log) do
		if e[1] == "override_mission_succeeded_status" and e[3] == "mk_mission_story_france_survive_invasion" then
			table.insert(overrides, e[4])
		end
	end
	return overrides
end

test("ENG-1/FRA-2: France holding Rouen succeeds, decided once by France's script", function()
	eq(france_mission_turn("mk_fact_france", true), { true })
end)

test("ENG-1/FRA-2: England holding Rouen fails France's mission; England's script no longer forces success", function()
	eq(france_mission_turn("mk_fact_england", true), { false })
	eq(france_mission_turn("mk_fact_england", false), { false })
end)

-- ENG-4 (1212 25.11.26): a save from before ENG-3 still has ENGLISH_MISSION_ACTIVE with Normandy won. England's
-- next turn start does the clean-up once.
local function old_save_turns(multiplayer)
	local factions = {
		{ name = "mk_fact_france", human = multiplayer },
		{ name = "mk_fact_england", human = true, regions = { "att_reg_lugdunensis_rotomagus" }, wars = { "mk_fact_france" } },
		{ name = "mk_fact_earldoms" }, { name = "mk_fact_hre" },
	}
	local m = Mock.new({ multiplayer = multiplayer, turn = 20, factions = factions })
	local env = Scenario.load(m, { "common/mk1212_common.lua", "story/story_england.lua" })
	env.ENGLISH_MISSION_ACTIVE = true
	env.ENGLAND_HRE_MESSAGE_SENT = true -- not under test
	local england = m.cm:model():world():faction_by_key("mk_fact_england")
	for turn = 20, 22 do
		m.set_turn(turn)
		env.FactionTurnStart_England({ faction = function() return england end })
	end
	local neutral, succeeded = 0, 0
	for _, e in ipairs(m.log) do
		if e[1] == "cai_strategic_stance_manager_clear_all_blocking_between_factions" and e[2] == "mk_fact_england" and e[3] == "mk_fact_france" then
			neutral = neutral + 1
		elseif e[1] == "override_mission_succeeded_status" and e[3] == "mk_mission_story_england_take_normandy" then
			succeeded = succeeded + 1
		end
	end
	return neutral, succeeded, env
end

test("ENG-4: given an old save where Normandy was already won, when England's turn starts, then England and France are set neutral once", function()
	for _, multiplayer in ipairs({ false, true }) do
		local neutral, succeeded, env = old_save_turns(multiplayer)
		eq(neutral, 1)
		eq(succeeded, 1)
		eq(env.ENGLISH_MISSION_ACTIVE, false)
	end
end)
