-- WW-1 (C1): in MP, war weariness must not depend on each player's difficulty setting.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local SCRIPTS = { "common/mk1212_common.lua", "mechanics/mechanics_war_weariness.lua" }

local FACTIONS = {
	{ name = "fra", human = true, wars = { "eng" } },
	{ name = "eng" },
}

-- One machine whose own difficulty setting is `difficulty` (0 normal, -1 hard, 1 easy).
local function play(multiplayer, difficulty, turns)
	local m = Mock.new({ multiplayer = multiplayer, new_game = true, difficulty = difficulty, factions = FACTIONS })
	local env = Scenario.load(m, SCRIPTS)
	env.Add_War_Weariness_Listeners()
	local fra = m.cm:model():world():faction_by_key("fra")
	for _ = 1, turns or 8 do
		m.fire("FactionTurnStart", { faction = function() return fra end })
	end
	return m, env
end

-- Only the war weariness bundle actually applied each turn.
local function applied(m)
	local out = {}
	for _, e in ipairs(m.log) do
		if e[1] == "apply_effect_bundle" then table.insert(out, { e[2], e[3] }) end
	end
	return out
end

test("MP: war weariness is identical on machines with different difficulty settings", function()
	local hard = play(true, -1)
	local easy = play(true, 1)
	eq_log(hard.log, easy.log)
end)

test("MP: war weariness grows at the normal rate whatever the difficulty", function()
	for _, difficulty in ipairs({ 1, 0, -1, -2, -3 }) do
		local _, env = play(true, difficulty, 0)
		eq(env.TURN_AT_WAR, 1)
	end
end)

test("SP: difficulty still scales war weariness as in the original", function()
	local expected = { [1] = 0.5, [0] = 1, [-1] = 1.5, [-2] = 2, [-3] = 2 }
	for difficulty, rate in pairs(expected) do
		local _, env = play(false, difficulty, 0)
		eq(env.TURN_AT_WAR, rate)
	end
	ok(#applied(play(false, -1)) > 0, "no bundles applied in the SP scenario")
end)

-- WW-2 (E1): a battle result missing from battle_result_values must not abort the listener halfway
-- (attacker updated, defender not).
local function battle(attacker_result, defender_result)
	local m = Mock.new({ multiplayer = true, factions = FACTIONS })
	local env = Scenario.load(m, SCRIPTS)
	env.Add_War_Weariness_Listeners()
	env.PLAYER_WAR_WEARINESS = { fra = 10, eng = 10 }
	m.pending_battle = {
		attacker_battle_result = function() return attacker_result end,
		defender_battle_result = function() return defender_result end,
	}
	m.cm.pending_battle_cache_get_attacker = function() return 1, 2, "fra" end
	m.cm.pending_battle_cache_get_defender = function() return 3, 4, "eng" end
	local ok_run, err = pcall(m.fire, "BattleCompleted", {})
	return env, ok_run, err
end

test("an unknown battle result changes nothing for that side and the other side is still updated", function()
	local env, ok_run, err = battle("heroic_victory", "some_new_result")
	ok(ok_run, "raised: " .. tostring(err))
	eq(env.PLAYER_WAR_WEARINESS, { fra = 0, eng = 10 })
	env, ok_run, err = battle("some_new_result", "crushing_defeat")
	ok(ok_run, "raised: " .. tostring(err))
	eq(env.PLAYER_WAR_WEARINESS, { fra = 10, eng = 20 })
end)

test("known battle results are unchanged", function()
	local env = battle("close_victory", "valiant_defeat")
	eq(env.PLAYER_WAR_WEARINESS, { fra = 7, eng = 14 })
end)
