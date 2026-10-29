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
