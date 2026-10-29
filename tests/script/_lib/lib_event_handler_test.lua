-- EH-1 (E1): an error in one listener must not stop the later listeners for the same event.
-- Otherwise an error on one machine only skips gameplay listeners on that machine only.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

-- The real 1212 event handler (src/ wins over original/), wired to a fake engine.
local function handler()
	local m = Mock.new()
	local env = Scenario.load(m, {}, { modules = { ["lua_scripts/dev"] = function() end } })
	local errors = {}
	env.script_error = function(msg) table.insert(errors, msg) end
	-- Vanilla lib_common.lua type helpers the dispatcher uses.
	env.is_boolean = function(v) return type(v) == "boolean" end
	env.is_function = function(v) return type(v) == "function" end
	env.is_string = function(v) return type(v) == "string" end
	env.is_eventhandler = function(v) return type(v) == "table" and v.listeners ~= nil end
	env.__lib_type_campaign, env.__lib_type_battle, env.__game_mode = 1, 2, 1
	env.events = {} -- the engine's events module (lua_scripts/events.lua)
	Scenario.run_pack_file(env, "script/_lib/lib_event_handler.lua")
	local engine = {}
	-- Like the engine's AddEventCallBack: the dispatcher's closure goes into events[event].
	local eh = env.event_handler:new(function(event, fn)
		engine[event] = fn
		table.insert(env.events[event], fn)
	end)
	return eh, engine, errors, env
end

-- Listeners a, b, c on FactionTurnStart; b fails when `b_fails` (e.g. a machine-local nil).
local function machine(b_fails, failing_condition)
	local eh, engine, errors = handler()
	local ran = {}
	eh:add_listener("a", "FactionTurnStart", true, function() table.insert(ran, "a") end, true)
	eh:add_listener("b", "FactionTurnStart", failing_condition and function() error("bad condition") end or true,
		function()
			if b_fails then error("attempt to index a nil value") end
			table.insert(ran, "b")
		end, true)
	eh:add_listener("c", "FactionTurnStart", true, function() table.insert(ran, "c") end, true)
	local ok_dispatch = pcall(engine.FactionTurnStart, {})
	return ran, errors, ok_dispatch
end

test("a listener error does not stop later listeners for the same event", function()
	local ran, errors, ok_dispatch = machine(true)
	ok(ok_dispatch, "the error escaped the dispatcher")
	eq(ran, { "a", "c" })
	eq(#errors, 1)
	ok(errors[1]:find("FactionTurnStart", 1, true) and errors[1]:find("attempt to index a nil value", 1, true)
		and errors[1]:find("[b]", 1, true),
		"error not reported with event and message: " .. tostring(errors[1]))
end)

test("a machine where one listener fails still runs every other listener (as the machine where it works)", function()
	local failing = machine(true)
	local working = machine(false)
	eq(failing, { "a", "c" })
	eq(working, { "a", "b", "c" })
end)

test("a failing condition counts as no match and does not stop the event", function()
	local ran, errors, ok_dispatch = machine(false, true)
	ok(ok_dispatch, "the condition error escaped the dispatcher")
	eq(ran, { "a", "c" })
	eq(#errors, 1)
end)

test("listeners without errors behave as before (order, non-persistent removal)", function()
	local eh, engine = handler()
	local ran = {}
	eh:add_listener("once", "E", true, function() table.insert(ran, "once") end, false)
	eh:add_listener("always", "E", true, function() table.insert(ran, "always") end, true)
	engine.E({})
	engine.E({})
	eq(ran, { "once", "always", "always" })
end)

test("custom events (trigger_event) are protected too", function()
	local eh, _, errors = handler()
	local ran = {}
	eh:add_listener("bad", "FactionVassalized", true, function() error("boom") end, true)
	eh:add_listener("good", "FactionVassalized", true, function() table.insert(ran, "good") end, true)
	eh:trigger_event("FactionVassalized", "master_obj")
	eq(ran, { "good" })
	eq(#errors, 1)
end)

test("a listener added during dispatch does not run in that dispatch (as before)", function()
	local eh, engine = handler()
	local ran = {}
	eh:add_listener("adder", "E", true, function()
		table.insert(ran, "adder")
		eh:add_listener("late", "E", true, function() table.insert(ran, "late") end, true)
	end, false)
	engine.E({})
	engine.E({})
	eq(ran, { "adder", "late" })
end)

test("a failing error report never escapes the dispatcher", function()
	local eh, engine, _, env = handler()
	env.script_error = function() error("reporter broke") end
	local ran = {}
	eh:add_listener("bad", "E", true, function() error("boom") end, true)
	eh:add_listener("good", "E", true, function() table.insert(ran, "good") end, true)
	ok(pcall(engine.E, {}), "reporting error escaped")
	eq(ran, { "good" })
end)
