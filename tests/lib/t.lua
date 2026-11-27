-- Tiny test framework: test(name, fn), eq(actual, expected, msg), ok(cond, msg), raises(fn, pattern).
-- Each test file runs in its own environment (globals it sets do not leak) and gets these helpers.
-- Compare logs with eq (exact), never by comparing serialize() output.

local T = {}

local function key_rank(k)
	local t = type(k)
	if t == "number" then return 1 elseif t == "string" then return 2 elseif t == "boolean" then return 3 end
	return 4
end

local serialize

local function key_less(a, b)
	local ra, rb = key_rank(a), key_rank(b)
	if ra ~= rb then return ra < rb end
	if ra <= 2 then return a < b end
	if ra == 3 then return (not a) and b end
	return serialize(a) < serialize(b)
end

serialize = function(v, indent, seen)
	indent = indent or ""
	seen = seen or {}
	if type(v) == "string" then return string.format("%q", v) end
	if type(v) == "number" then
		if v == math.floor(v) and math.abs(v) < 2^53 then return string.format("%.0f", v) end
		return string.format("%.17g", v)
	end
	if type(v) ~= "table" then return tostring(v) end
	if seen[v] then return "<cycle>" end
	seen[v] = true
	local keys = {}
	for k in pairs(v) do table.insert(keys, k) end
	table.sort(keys, key_less)
	local parts = {}
	for _, k in ipairs(keys) do
		table.insert(parts, indent .. "  [" .. serialize(k) .. "] = " .. serialize(rawget(v, k), indent .. "  ", seen))
	end
	seen[v] = nil
	if #parts == 0 then return "{}" end
	return "{\n" .. table.concat(parts, ",\n") .. "\n" .. indent .. "}"
end
T.serialize = serialize

local function deep_eq(a, b, seen)
	if a == b then return true end
	if type(a) ~= "table" or type(b) ~= "table" then return false end
	seen = seen or {}
	seen[a] = seen[a] or {}
	if seen[a][b] then return true end
	seen[a][b] = true
	for k, v in pairs(a) do
		if not deep_eq(v, rawget(b, k), seen) then return false end
	end
	for k in pairs(b) do
		if rawget(a, k) == nil then return false end
	end
	return true
end
T.deep_eq = function(a, b) return deep_eq(a, b) end

-- level = stack level of the assertion's caller, counted from the assertion function.
local function fail(msg, level)
	local info = debug.getinfo(level + 2, "Sl")
	local where = info and (info.short_src .. ":" .. tostring(info.currentline) .. ": ") or ""
	error({ t_failure = true, msg = where .. msg }, 0)
end

function T.eq(actual, expected, msg)
	if not deep_eq(actual, expected) then
		fail((msg and (msg .. "\n") or "") ..
			"expected: " .. serialize(expected) .. "\n  actual: " .. serialize(actual), 1)
	end
end

function T.ok(cond, msg)
	if not cond then fail((msg and (msg .. ": ") or "") .. "expected truthy value, got " .. tostring(cond), 1) end
end

-- Compares two ordered logs entry by entry and reports the first difference with context.
function T.eq_log(actual, expected, msg)
	local prefix = msg and (msg .. "\n") or ""
	local n = math.min(#actual, #expected)
	for i = 1, n do
		if not deep_eq(actual[i], expected[i]) then
			local lines = { prefix .. "logs differ at entry " .. i }
			for j = math.max(1, i - 2), i - 1 do
				table.insert(lines, "  same [" .. j .. "] " .. serialize(actual[j]):gsub("\n%s*", " "))
			end
			table.insert(lines, "  expected [" .. i .. "] " .. serialize(expected[i]):gsub("\n%s*", " "))
			table.insert(lines, "    actual [" .. i .. "] " .. serialize(actual[i]):gsub("\n%s*", " "))
			fail(table.concat(lines, "\n"), 1)
		end
	end
	if #actual ~= #expected then
		local i = n + 1
		local extra = actual[i] ~= nil and ("actual has extra [" .. i .. "] " .. serialize(actual[i]))
			or ("expected has extra [" .. i .. "] " .. serialize(expected[i]))
		fail(prefix .. "log lengths differ: " .. #actual .. " vs " .. #expected .. "\n  " .. extra:gsub("\n%s*", " "), 1)
	end
end

-- Without a pattern, any error except an assertion failure counts. Prefer passing a pattern.
function T.raises(fn, pattern)
	local ok, err = pcall(fn)
	if ok then fail("expected an error, none raised", 1) end
	local is_assertion = type(err) == "table" and err.t_failure
	local text = is_assertion and tostring(err.msg) or tostring(err)
	if pattern then
		if not text:find(pattern) then fail("error '" .. text .. "' does not match '" .. pattern .. "'", 1) end
	elseif is_assertion then
		fail("expected an error, got an assertion failure: " .. text, 1)
	end
end

function T.new()
	local R = {}
	local tests = {}

	local function add_failure(file, name, msg)
		table.insert(tests, { file = file, name = name, fn = function() error(msg, 0) end })
	end

	function R.load_file(path)
		local chunk, err = loadfile(path)
		if not chunk then return add_failure(path, "<load>", err) end
		local count = 0
		local env = setmetatable({
			test = function(name, fn)
				count = count + 1
				table.insert(tests, { file = path, name = name, fn = fn })
			end,
			-- A test that is known to fail until the named story lands. It still runs: failing is reported as PEND,
			-- passing fails the run so the story turns it back into test().
			pending = function(story, name, fn)
				count = count + 1
				table.insert(tests, { file = path, name = name, fn = fn, story = story })
			end,
			eq = T.eq, ok = T.ok, raises = T.raises, eq_log = T.eq_log,
		}, { __index = _G })
		setfenv(chunk, env)
		local ok, run_err = pcall(chunk)
		if not ok then
			add_failure(path, "<load>", tostring(run_err))
		elseif count == 0 then
			add_failure(path, "<load>", "file registers no tests")
		end
	end

	-- out: print-like function (defaults to print). Returns true only if at least one test ran and none failed.
	function R.run(out)
		out = out or print
		local passed, failed, pending = 0, 0, 0
		local last_file
		for _, t in ipairs(tests) do
			if t.file ~= last_file then
				out(t.file)
				last_file = t.file
			end
			local ok, err = xpcall(t.fn, function(e)
				if type(e) == "table" and e.t_failure then return e.msg end
				if type(e) == "table" then return debug.traceback(serialize(e), 2) end
				return debug.traceback(tostring(e), 2)
			end)
			if t.story and ok then
				failed = failed + 1
				out("  FAIL " .. t.name)
				out("       pending on " .. t.story .. " but passes now: make it a test() again")
			elseif t.story then
				pending = pending + 1
				out("  PEND " .. t.name .. " (until " .. t.story .. ")")
				out("       " .. (tostring(err):match("^[^\n]*")))
			elseif ok then
				passed = passed + 1
				out("  ok   " .. t.name)
			else
				failed = failed + 1
				out("  FAIL " .. t.name)
				out("       " .. (tostring(err):gsub("\n", "\n       ")))
			end
		end
		out(string.format("\n%d passed, %d failed", passed, failed) .. (pending > 0 and string.format(", %d pending", pending) or ""))
		return failed == 0 and passed > 0
	end

	return R
end

package.loaded["lib/t"] = T
package.loaded["lib.t"] = T
return T
