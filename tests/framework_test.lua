-- Self-tests for tests/lib/t.lua.

local T = require("lib/t")

local function quiet_run(path)
	local r = T.new()
	r.load_file(path)
	local lines = {}
	local passed = r.run(function(s) table.insert(lines, s) end)
	return passed, table.concat(lines, "\n")
end

test("runs under Lua 5.1 (Attila's version)", function()
	eq(_VERSION, "Lua 5.1")
end)

test("eq passes on deep-equal tables", function()
	eq({ a = 1, b = { 2, 3 } }, { b = { 2, 3 }, a = 1 })
end)

test("eq fails on differing tables", function()
	raises(function() eq({ 1, 2 }, { 1, 3 }) end, "expected")
end)

test("eq fails on extra keys", function()
	raises(function() eq({ a = 1, b = 2 }, { a = 1 }) end, "expected")
end)

test("eq failure message names the calling file and line", function()
	raises(function() eq(1, 2) end, "framework_test%.lua:%d+")
end)

test("ok fails on false and nil", function()
	raises(function() ok(false) end, "expected truthy")
	raises(function() ok(nil) end, "expected truthy")
end)

test("raises fails when nothing is raised", function()
	local inner_ok = pcall(raises, function() end)
	ok(not inner_ok)
end)

test("raises checks the message pattern", function()
	raises(function() error("boom 42") end, "boom %d+")
	local inner_ok = pcall(raises, function() error("boom") end, "bang")
	ok(not inner_ok)
end)

test("raises without a pattern does not accept an assertion failure", function()
	local inner_ok = pcall(raises, function() eq(1, 2) end)
	ok(not inner_ok)
end)

test("deep_eq ignores keys inherited through __index", function()
	local obj = setmetatable({}, { __index = { name = "x" } })
	ok(not T.deep_eq({ name = "x" }, obj))
	ok(not T.deep_eq(obj, { name = "x" }))
end)

test("deep_eq handles cyclic tables", function()
	local a, b = {}, {}
	a.self, b.self = a, b
	ok(T.deep_eq(a, b))
end)

test("deep_eq handles cycles of different lengths", function()
	local a = {}
	a.k = a
	local b1, b2 = {}, {}
	b1.k, b2.k = b2, b1
	ok(T.deep_eq(a, b1))
end)

test("serialize is order-independent for keys", function()
	eq(T.serialize({ b = 1, a = 2 }), T.serialize({ a = 2, b = 1 }))
end)

test("serialize orders boolean keys deterministically", function()
	eq(T.serialize({ [true] = 1, [false] = 2 }), "{\n  [false] = 2,\n  [true] = 1\n}")
end)

test("serialize distinguishes floats that %.14g would merge", function()
	ok(T.serialize(0.1 + 0.2) ~= T.serialize(0.3))
	eq(T.serialize(3), "3")
end)

test("a file that registers no tests fails the run", function()
	local passed, out = quiet_run("tests/fixtures/no_tests.lua")
	ok(not passed, out)
	ok(out:find("no tests"), out)
end)

test("a file that fails to load fails the run", function()
	local passed, out = quiet_run("tests/fixtures/load_error.lua")
	ok(not passed, out)
end)

test("a failing pending test is reported with its story and does not fail the run", function()
	local passed, out = quiet_run("tests/fixtures/pending_failing.lua")
	ok(passed, out)
	ok(out:find("PEND a known divergence (until S-999)", 1, true), out)
	ok(out:find("1 passed, 0 failed, 1 pending", 1, true), out)
end)

test("a pending test that passes fails the run", function()
	local passed, out = quiet_run("tests/fixtures/pending_passing.lua")
	ok(not passed, out)
	ok(out:find("make it a test() again", 1, true), out)
end)

test("an empty run fails", function()
	ok(not T.new().run(function() end))
end)

test("globals set by a test file do not leak into _G", function()
	local passed, out = quiet_run("tests/fixtures/leaks_global.lua")
	ok(passed, out)
	eq(rawget(_G, "LEAKED_FROM_FIXTURE"), nil)
end)

test("eq_log passes on identical logs", function()
	T.eq_log({ { "a", 1 }, { "b", 2 } }, { { "a", 1 }, { "b", 2 } })
end)

test("eq_log reports the first differing index", function()
	raises(function() T.eq_log({ { "a", 1 }, { "b", 2 } }, { { "a", 1 }, { "b", 3 } }) end, "differ at entry 2")
end)

test("eq_log reports a length difference", function()
	raises(function() T.eq_log({ { "a" } }, { { "a" }, { "b" } }) end, "lengths differ: 1 vs 2")
end)

test("require with dot or slash returns the same module", function()
	ok(require("lib.t") == T)
end)
