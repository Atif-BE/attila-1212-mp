-- FRA-1 (E1): story handler that errors the same way on every machine (undefined locals).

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
	env.SetFactionsNeutral = function(a, b) table.insert(m.log, { "SetFactionsNeutral", a, b }) end
	return m, env
end

test("FRA-1: choosing peace makes peace with England and with England's allies at war with France", function()
	local m, env = load("story/story_france.lua")
	local ok_run, err = pcall(env.DilemmaChoiceMadeEvent_France, {
		dilemma = function() return "mk_dilemma_story_france_pursue_england" end,
		choice = function() return 1 end,
	})
	ok(ok_run, "raised: " .. tostring(err))
	local peace = {}
	for _, e in ipairs(m.log) do
		if e[1] == "force_make_peace" then table.insert(peace, e[3]) end
	end
	eq(peace, { "mk_fact_england", "eng_ally" })
end)
