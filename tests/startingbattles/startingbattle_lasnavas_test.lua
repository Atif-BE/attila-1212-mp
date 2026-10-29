-- NAV-1 (M1): the Las Navas starting battle must not force a fight between co-op partners.
-- User decision (2026-10-29): skip it in co-op, keep it in head-to-head. Co-op partners are
-- detected as allied humans (UNVERIFIED that the engine reports them as allied, Q10).

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local setup_env, setup_mock

local function setup(multiplayer, humans, coop)
	local factions = {}
	for _, key in ipairs({ "mk_fact_almohads", "mk_fact_aragon", "mk_fact_castile", "mk_fact_navarre" }) do
		table.insert(factions, { name = key, human = humans[key] == true })
	end
	if coop then factions[1].allies = { "mk_fact_castile" } end
	local m = Mock.new({ multiplayer = multiplayer, new_game = true, factions = factions })
	local env = Scenario.load(m, { "startingbattles/startingbattle_lasnavas.lua" })
	-- Vanilla lib_misc_campaign helpers, not under test.
	env.get_closest_commander_to_position_from_faction = function(faction) return faction:name() .. "_general" end
	env.char_lookup_str = function(general) return general end
	env.Add_Las_Navas_Listeners()
	setup_env, setup_mock = env, m
	local attacks = {}
	for _, e in ipairs(m.log) do
		if e[1] == "attack" then table.insert(attacks, { e[2], e[3] }) end
	end
	return attacks
end

local ALMOHADS_AND_CASTILE = { mk_fact_almohads = true, mk_fact_castile = true }

test("MP co-op: no forced battle between the Almohad and Castilian partners", function()
	eq(setup(true, ALMOHADS_AND_CASTILE, true), {})
end)

test("MP co-op: the skipped Las Navas is closed, so a later battle is not taken for it", function()
	setup(true, ALMOHADS_AND_CASTILE, true)
	eq(setup_env.BATTLE_LAS_NAVAS_OCCURED, true)
	eq(#(setup_mock.listeners.BattleCompleted or {}), 0)
	eq(#(setup_mock.listeners.ComponentLClickUp or {}), 0)
end)

test("MP head-to-head: the Almohads still attack Castile", function()
	eq(setup(true, ALMOHADS_AND_CASTILE, false), { { "mk_fact_almohads_general", "mk_fact_castile_general" } })
end)

test("MP co-op on the same side: Aragon and Castile still attack the AI Almohads", function()
	eq(setup(true, { mk_fact_aragon = true, mk_fact_castile = true }, false), { { "mk_fact_aragon_general", "mk_fact_almohads_general" } })
end)

test("SP: the starting battle is unchanged", function()
	eq(setup(false, { mk_fact_almohads = true }, false), { { "mk_fact_almohads_general", "mk_fact_castile_general" } })
	eq(setup(false, { mk_fact_navarre = true }, false), { { "mk_fact_navarre_general", "mk_fact_almohads_general" } })
end)
