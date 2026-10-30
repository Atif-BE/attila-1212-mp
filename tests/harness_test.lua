-- Tests for the mock game API (tests/lib/mock_cm.lua) and script loader (tests/lib/scenario.lua).

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")
local T = require("lib/t")

test("state-changing cm calls are recorded in order", function()
	local m = Mock.new()
	m.cm:force_declare_war("a", "b")
	m.cm:trigger_incident("a", "inc")
	eq_log(m.log, { { "force_declare_war", "a", "b" }, { "trigger_incident", "a", "inc" } })
end)

test("function arguments are logged as a placeholder, never as a function", function()
	local m = Mock.new()
	m.cm:create_force("f", "u1,u2", "reg", 1, 2, "id", true, function() end)
	eq_log(m.log, { { "create_force", "f", "u1,u2", "reg", 1, 2, "id", true, "<fn>" } })
end)

test("create_force invokes its callback with a fresh cqi", function()
	local m = Mock.new()
	local got
	m.cm:create_force("f", "u", "reg", 1, 2, "id", true, function(cqi) got = cqi end)
	ok(type(got) == "number", "callback not called with a cqi")
end)

test("unknown cm methods fail loudly", function()
	local m = Mock.new()
	raises(function() m.cm:no_such_command() end, "mock cm: unsupported method no_such_command")
end)

test("model random_percent is deterministic per seed and recorded", function()
	local a, b = Mock.new({ seed = 7 }), Mock.new({ seed = 7 })
	local ra, rb = {}, {}
	for i = 1, 20 do
		table.insert(ra, a.cm:model():random_percent(50))
		table.insert(rb, b.cm:model():random_percent(50))
	end
	eq(ra, rb)
	eq(#a.draws, 20)
end)

test("different model seeds give different sequences", function()
	local a, b = Mock.new({ seed = 1 }), Mock.new({ seed = 2 })
	local ra, rb = {}, {}
	for i = 1, 20 do
		table.insert(ra, a.cm:model():random_percent(50))
		table.insert(rb, b.cm:model():random_percent(50))
	end
	ok(not T.deep_eq(ra, rb), "sequences should differ")
end)

test("cm:random_number stays within [min, max] and draws from the model RNG", function()
	local m = Mock.new({ seed = 3 })
	for i = 1, 200 do
		local v = m.cm:random_number(931, 920)
		ok(v >= 920 and v <= 931 and v == math.floor(v), "out of range: " .. tostring(v))
	end
	ok(#m.draws > 0)
end)

test("cm:random_number defaults to 1..100 and covers both ends", function()
	local m = Mock.new({ seed = 5 })
	local seen_min, seen_max = false, false
	for i = 1, 3000 do
		local v = m.cm:random_number()
		ok(v >= 1 and v <= 100)
		if v == 1 then seen_min = true end
		if v == 100 then seen_max = true end
	end
	ok(seen_min and seen_max, "range ends never produced")
end)

test("turn number, multiplayer flag and local faction come from options", function()
	local m = Mock.new({ turn = 15, multiplayer = true, local_faction = "mk_fact_x" })
	eq(m.cm:model():turn_number(), 15)
	eq(m.cm:is_multiplayer(), true)
	eq(m.cm:get_local_faction(), "mk_fact_x")
end)

test("save and load callbacks round-trip values through the mock save", function()
	local m = Mock.new()
	local value = "x"
	m.cm:register_saving_game_callback(function(ctx) m.cm:save_value("K", value, ctx) end)
	m.cm:register_loading_game_callback(function(ctx) value = m.cm:load_value("K", "default", ctx) end)
	m.save()
	value = "changed"
	m.load()
	eq(value, "x")
	eq(m.saved, { K = "x" })
end)

test("load_value returns the default for missing keys", function()
	local m = Mock.new()
	local got
	m.cm:register_loading_game_callback(function(ctx) got = m.cm:load_value("missing", 7, ctx) end)
	m.load()
	eq(got, 7)
end)

test("world exposes configured factions by key and as a list", function()
	local m = Mock.new({ factions = { { name = "a", human = true }, { name = "b" } } })
	local list = m.cm:model():world():faction_list()
	eq(list:num_items(), 2)
	eq(list:item_at(1):name(), "b")
	eq(list:item_at(0):is_human(), true)
	eq(m.cm:model():world():faction_by_key("b"):is_human(), false)
end)

test("scenario registry stub returns configured flags for both svr forms", function()
	local env = Scenario.load(Mock.new(), {}, { registry = { SBOOL_X = true } })
	eq(env.svr:LoadBool("SBOOL_X"), true)
	eq(env.ScriptedValueRegistry:new():LoadBool("SBOOL_X"), true)
	eq(env.svr:LoadBool("SBOOL_MISSING"), false)
end)

test("scenario sandboxes os.execute and io.open into the log instead of running them", function()
	local m = Mock.new()
	local env = Scenario.load(m, {}, { dirs = { "tests" } })
	env.os.execute("rem harness-sandbox-check")
	local f = env.io.open("tests/harness-sandbox-check.tmp", "wb")
	f:write("data")
	f:close()
	eq_log(m.log, { { "os.execute", "rem harness-sandbox-check" }, { "io.open", "tests/harness-sandbox-check.tmp", "wb" } })
end)

test("scenario os.date and os.time are fixed values", function()
	local env = Scenario.load(Mock.new(), {})
	eq(env.os.time(), 0)
	eq(env.os.date("%Y"), "1970")
end)

test("ui_root and UIComponent are inert stubs that never log", function()
	local m = Mock.new()
	local env = Scenario.load(m, {})
	local root = m.cm:ui_root()
	local c = env.UIComponent(root:Find("anything"))
	c:SetVisible(false)
	c:CreateComponent("a", "b")
	eq_log(m.log, {})
end)

test("scripts load from src/ when present, else original/", function()
	eq(Scenario.resolve("mongols/mongol_lists.lua"),
		Scenario.exists("src/campaigns/main_attila/mongols/mongol_lists.lua")
			and "src/campaigns/main_attila/mongols/mongol_lists.lua"
			or "original/campaigns/main_attila/mongols/mongol_lists.lua")
end)

test("loaded scripts see the scenario's cm and their globals stay in the scenario", function()
	local m = Mock.new()
	local env = Scenario.load(m, { "mongols/mongol_lists.lua" })
	eq(env.GOLDEN_HORDE_SPAWN_ZONE.x1, 895)
	eq(rawget(_G, "GOLDEN_HORDE_SPAWN_ZONE"), nil)
	ok(env.cm == m.cm)
end)

test("math.random inside a scenario follows the scenario's math seed", function()
	local function roll(seed)
		local env = Scenario.load(Mock.new(), {}, { math_seed = seed })
		local out = {}
		for i = 1, 10 do table.insert(out, env.math.random(1, 1000)) end
		return out
	end
	eq(roll(11), roll(11))
	ok(not T.deep_eq(roll(11), roll(12)), "different math seeds should differ")
end)

test("scenario registry stub stores SaveBool values for later LoadBool", function()
	local env = Scenario.load(Mock.new(), {})
	env.svr:SaveBool("SBOOL_Y", true)
	eq(env.svr:LoadBool("SBOOL_Y"), true)
end)

-- Review follow-ups (sandbox hardening, faithful API edges) --------------------------------

test("scenario os.date is UTC at the epoch, independent of the machine timezone", function()
	local env = Scenario.load(Mock.new(), {})
	eq(env.os.date("%Y-%m-%d %H:%M"), "1970-01-01 00:00")
end)

test("scenario env does not fall through to the real globals", function()
	rawset(_G, "HARNESS_LEAK_CHECK", 1)
	local env = Scenario.load(Mock.new(), {})
	local leaked = env.HARNESS_LEAK_CHECK
	rawset(_G, "HARNESS_LEAK_CHECK", nil)
	eq(leaked, nil)
end)

test("scenario blocks getfenv, package, debug and module", function()
	local env = Scenario.load(Mock.new(), {})
	for _, name in ipairs({ "getfenv", "package", "debug", "module" }) do
		raises(function() local _ = env[name].x end, "not available")
	end
end)

test("loadstring and loadfile chunks run inside the scenario env", function()
	local env = Scenario.load(Mock.new(), {})
	ok(env.loadstring("return os")() == env.os, "loadstring escaped the sandbox")
end)

test("io.open for reading returns nil unless the file is provided", function()
	local env = Scenario.load(Mock.new(), {}, { files = { ["present.txt"] = "hello" } })
	eq(env.io.open("missing.txt", "r"), nil)
	eq(env.io.open("present.txt", "r"):read("*a"), "hello")
end)

test("non-campaign modules resolve to provided stubs, unknown ones fail loudly", function()
	local env = Scenario.load(Mock.new(), {}, { modules = {
		["lua_scripts/slots_binaries"] = function(e) e.slots_binaries = { "4D" } end,
	} })
	env.require("lua_scripts/slots_binaries")
	eq(env.slots_binaries, { "4D" })
	raises(function() env.require("lua_scripts/unknown_module") end, "no stub for module")
end)

test("fire removes non-persistent listeners and ignores listeners added mid-dispatch", function()
	local m = Mock.new()
	local calls = {}
	m.cm:add_listener("once", "E", true, function()
		table.insert(calls, "once")
		m.cm:add_listener("late", "E", true, function() table.insert(calls, "late") end, true)
	end, false)
	m.fire("E", {})
	eq(calls, { "once" })
	m.fire("E", {})
	eq(calls, { "once", "late" })
end)

test("random_number with invalid bounds behaves like vanilla: script_error, 0, no draw", function()
	local m = Mock.new()
	eq(m.cm:random_number(0), 0)
	eq(m.cm:random_number(5, 9), 0)
	eq(#m.draws, 0)
	eq(m.log[1][1], "script_error")
end)

-- World detail for state snapshots ---------------------------------------------------------

local RICH = {
	difficulty = 2,
	factions = {
		{ name = "a", human = true, treasury = 1500, characters = 3,
			regions = { "r1", "r2" }, forces = { { cqi = 11, x = 5, y = 6, units = 9 } } },
		{ name = "b", treasury = 300, regions = { "r3" } },
	},
}

test("factions expose treasury, regions, forces and characters", function()
	local w = Mock.new(RICH).cm:model():world()
	local a = w:faction_by_key("a")
	eq(a:treasury(), 1500)
	eq(a:region_list():num_items(), 2)
	eq(a:region_list():item_at(1):name(), "r2")
	eq(a:character_list():num_items(), 3)
	local force = a:military_force_list():item_at(0)
	eq(force:command_queue_index(), 11)
	eq(force:has_general(), true)
	eq(force:general_character():logical_position_x(), 5)
	eq(force:general_character():logical_position_y(), 6)
	eq(force:unit_list():num_items(), 9)
end)

test("region manager lists every faction's regions with their owner", function()
	local rm = Mock.new(RICH).cm:model():world():region_manager()
	local list = rm:region_list()
	eq(list:num_items(), 3)
	eq(list:item_at(2):name(), "r3")
	eq(list:item_at(2):owning_faction():name(), "b")
	eq(rm:region_by_key("r1"):owning_faction():name(), "a")
end)

test("difficulty_level comes from options", function()
	eq(Mock.new(RICH).cm:model():difficulty_level(), 2)
end)

test("scenario records written file contents in opts.written", function()
	local written = {}
	local env = Scenario.load(Mock.new(), {}, { written = written })
	local f = env.io.open("out.log", "a")
	f:write("one\n", "two\n")
	f:close()
	eq(written["out.log"], "one\ntwo\n")
end)

test("first tick callbacks run on m.first_tick()", function()
	local m = Mock.new()
	local ran = false
	m.cm:register_first_tick_callback(function() ran = true end)
	m.first_tick()
	ok(ran)
end)

test("scripts in src-tracer/ resolve when not in src/ or original/", function()
	eq(Scenario.resolve("mk1212_mp_tracer.lua"), "src-tracer/campaigns/main_attila/mk1212_mp_tracer.lua")
end)

-- Vanilla boot semantics: engine methods only exist after NewSession ------------------------

test("before NewSession, engine methods are missing (script_error, nil) but lib methods work", function()
	local m = Mock.new({ session = false })
	eq(m.cm.treasury_mod, nil)
	eq(m.log[1][1], "script_error")
	ok(type(m.cm.add_listener) == "function", "lib method missing before session")
	ok(type(rawget(getmetatable(m.cm), "create_force")) == "function", "lib methods must live on the class")
end)

test("new_session makes engine methods available and runs session callbacks in order", function()
	local m = Mock.new({ session = false })
	local order = {}
	m.cm:register_session_created_callback(function() table.insert(order, 1) end)
	m.cm:register_session_created_callback(function() table.insert(order, 2) end)
	m.new_session()
	eq(order, { 1, 2 })
	ok(type(m.cm.treasury_mod) == "function")
end)

test("abandoned regions have a null owning faction", function()
	local m = Mock.new({ factions = { { name = "a", regions = { "r1" } } }, abandoned = { "r9" } })
	local owner = m.cm:model():world():region_manager():region_by_key("r9"):owning_faction()
	eq(owner:is_null_interface(), true)
	raises(function() owner:name() end, "null interface")
end)

test("read-only filesystem: io.open for writing returns nil", function()
	local env = Scenario.load(Mock.new(), {}, { readonly_fs = true })
	eq(env.io.open("x.log", "a"), nil)
end)

test("scenario folders: writing into a missing folder fails, into a listed folder works", function()
	local written = {}
	local env = Scenario.load(Mock.new(), {}, { dirs = { "logs" }, written = written })
	eq(env.io.open("missing/x.log", "a"), nil)
	local f = env.io.open("logs/x.log", "a")
	f:write("ok")
	f:close()
	eq(written["logs/x.log"], "ok")
end)

test("diplomacy relations are symmetric and can change mid-scenario", function()
	local m = Mock.new({ factions = { { name = "a", allies = { "b" } }, { name = "b" }, { name = "c", wars = { "a" } } } })
	local w = m.cm:model():world()
	local a, b, c = w:faction_by_key("a"), w:faction_by_key("b"), w:faction_by_key("c")
	ok(a:allied_with(b) and b:allied_with(a), "allies not symmetric")
	ok(a:at_war_with(c) and c:at_war_with(a), "wars not symmetric")
	ok(not a:allied_with(c), "unexpected alliance")
	m.set_allied("a", "b", false)
	m.set_war("b", "c", true)
	ok(not b:allied_with(a), "alliance not removed")
	ok(c:at_war_with(b), "war not added")
end)

test("trigger_event logs game objects by key", function()
	local m = Mock.new({ factions = { { name = "a" }, { name = "b" } } })
	local w = m.cm:model():world()
	m.cm:trigger_event("FactionVassalized", w:faction_by_key("a"), w:faction_by_key("b"))
	eq_log(m.log, { { "trigger_event", "FactionVassalized", "a", "b" } })
end)

test("time triggers queue until run_timers, fire oldest first, and log handler errors", function()
	local m = Mock.new()
	local fired = {}
	m.cm:add_listener("t", "TimeTrigger", true, function(context)
		if context.string == "bad" then error("boom") end
		table.insert(fired, context.string)
	end, true)
	m.cm:add_time_trigger("one", 0.1)
	m.cm:add_time_trigger("bad", 0.1)
	m.cm:add_time_trigger("two", 0.5)
	eq(fired, {})
	m.run_timers()
	eq(fired, { "one", "two" })
	eq_log(m.log, { { "add_time_trigger", "one", 0.1 }, { "add_time_trigger", "bad", 0.1 },
		{ "add_time_trigger", "two", 0.5 }, { "timer_error", "bad" } })
	eq(#m.timers, 0)
end)

test("cm:callback is queued with time triggers and runs from run_timers", function()
	local m = Mock.new()
	local ran = 0
	m.cm:callback(function() ran = ran + 1 end, 0.1)
	eq(ran, 0)
	m.run_timers()
	eq(ran, 1)
	eq_log(m.log, { { "callback", 0.1 } })
end)

test("regions can have governors that character_for_command_queue_index finds", function()
	local m = Mock.new({ factions = { { name = "a", regions = { "r1", "r2" }, governors = { r1 = 55 } } } })
	local rm = m.cm:model():world():region_manager()
	ok(rm:region_by_key("r1"):has_governor(), "r1 has no governor")
	ok(not rm:region_by_key("r2"):has_governor(), "r2 has a governor")
	eq(rm:region_by_key("r1"):governor():command_queue_index(), 55)
	ok(not m.cm:model():character_for_command_queue_index(55):is_null_interface(), "governor not found by cqi")
	ok(m.cm:model():character_for_command_queue_index(99):is_null_interface(), "unknown cqi found")
	m.remove_character(55)
	ok(m.cm:model():character_for_command_queue_index(55):is_null_interface(), "removed character still found")
	raises(function() m.cm:get_character_by_cqi(55) end, "unsupported method get_character_by_cqi")
end)

test("Scenario: original = true loads 1212's original/ script, not our src/ copy", function()
	eq(Scenario.resolve("mechanics/main.lua", true), "original/campaigns/main_attila/mechanics/main.lua")
	eq(Scenario.resolve("mechanics/main.lua"), "src/campaigns/main_attila/mechanics/main.lua")
	local m = Mock.new({ multiplayer = true })
	local env = Scenario.load(m, { "common/mk1212_mp_choice.lua" }, { original = true, modules = { ["common/mk1212_mp_choice"] = function() end } })
	ok(env.MP_Choice_Offer == nil, "a stubbed module still loaded")
	raises(function() Scenario.load(Mock.new({}), { "common/mk1212_mp_choice.lua" }, { original = true }) end, "cannot load original/")
end)

