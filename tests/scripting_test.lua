-- BOOT-1 (L1): whether 1212's scripts shut down must not depend on each machine's local faction.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local BOOT_MODULES = {
	"mk1212_start", "common/main", "att_traits", "mk1212_change_capital", "mk1212_discord", "mk1212_slots",
	"byzantium/main", "kingdoms/main", "luckynations/main", "mechanics/main", "mongols/main", "nicknames/main",
	"startingbattles/main", "story/main", "timurids/main", "challenges/main", "ironman/main",
	"pretender_crash_stopgap", "civil_war_fix", "mk1212_mp_tracer", "mk1212_mp_testtrigger",
}

-- One machine booting scripting.lua with every other campaign script stubbed out.
local function boot(multiplayer, local_faction, factions)
	local m = Mock.new({ multiplayer = multiplayer, local_faction = local_faction, factions = factions })
	local modules = {
		["lua_scripts/Campaign_Script_Header"] = function() end,
		["lua_scripts/dev"] = function() return { log = function() end } end,
		["lua_scripts/util"] = function() end,
	}
	for _, name in ipairs(BOOT_MODULES) do modules[name] = function() end end
	local env = Scenario.load(m, {}, { modules = modules })
	env.package = { loaded = {}, path = "" }
	env.ScriptedValueRegistry = { new = function() return {} end }
	env.get_folder_name_and_shortform = function() return "main_attila" end
	env.campaign_manager = { new = function() return m.cm end }
	env.script_error = function(msg) table.insert(m.log, { "script_error" }) end
	env.inc_tab, env.dec_tab, env.is_function = function() end, function() end, function(f) return type(f) == "function" end
	env.getfenv = function() return env end
	Scenario.run(env, "scripting.lua")
	m.ui_created()
	return m
end

local function shut_down(m)
	for _, e in ipairs(m.log) do
		if e[1] == "shutdown" then return true end
	end
	return false
end

local MIXED = { { name = "mk_fact_france", human = true }, { name = "att_fact_other", human = true } }

test("MP: every machine makes the same shutdown decision, whatever its local faction", function()
	eq(shut_down(boot(true, "att_fact_other", MIXED)), shut_down(boot(true, "mk_fact_france", MIXED)))
end)

test("MP: scripts keep running while any human plays a 1212 faction", function()
	ok(not shut_down(boot(true, "att_fact_other", MIXED)), "shut down on the machine with a non-1212 local faction")
end)

test("MP: scripts shut down on every machine when no human plays a 1212 faction", function()
	local factions = { { name = "att_fact_a", human = true }, { name = "att_fact_b", human = true }, { name = "mk_fact_ai" } }
	ok(shut_down(boot(true, "att_fact_a", factions)), "host kept running")
	ok(shut_down(boot(true, "att_fact_b", factions)), "client kept running")
end)

test("SP: the local faction check is unchanged", function()
	ok(shut_down(boot(false, "att_fact_other", MIXED)), "SP non-1212 faction did not shut down")
	ok(not shut_down(boot(false, "mk_fact_france", MIXED)), "SP 1212 faction shut down")
end)
