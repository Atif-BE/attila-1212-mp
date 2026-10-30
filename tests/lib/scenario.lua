-- Loads 1212 campaign scripts into a fresh, sandboxed environment bound to one mock world.
-- Paths are relative to campaigns/main_attila/; src/ wins over original/.
-- Globals the scripts define stay in the returned env, never in _G. The env only sees a
-- whitelist of the standard library, never the real globals, os, io, package or debug.
--
-- Options:
--   math_seed  seeds this scenario's own math.random stream
--   registry   { KEY = bool } for the machine-local ScriptedValueRegistry
--   files      { path = contents } readable through io.open; every other read returns nil
--   written    table that receives { path = contents } for files the scripts write
--   readonly_fs  true makes io.open for writing return nil (unwritable game folder)
--   dirs       existing subfolders; writing into any other subfolder fails (Lua cannot create folders)
--   modules    { "lua_scripts/x" = function(env) ... end } stubs for requires; a stub's return value is
--              what require returns (true if it returns nothing)
--   original   true loads 1212's original/ scripts only (no src/ or test packs): the SP regression baseline

local Scenario = {}

local CAMPAIGN = "campaigns/main_attila/"

function Scenario.exists(path)
	local f = io.open(path, "r")
	if f then f:close() return true end
	return false
end

-- Fixes pack (src/) wins, then the optional test packs (src-tracer/, src-testtrigger/), then the 1212 baseline.
-- With original = true, only the 1212 baseline.
function Scenario.resolve(rel, original)
	if original then return "original/" .. CAMPAIGN .. rel end
	for _, root in ipairs({ "src/", "src-tracer/", "src-testtrigger/" }) do
		if Scenario.exists(root .. CAMPAIGN .. rel) then return root .. CAMPAIGN .. rel end
	end
	return "original/" .. CAMPAIGN .. rel
end

-- Independent math.random stream per scenario (Park-Miller), so tests can vary it.
local function math_with_seed(seed)
	local state = (seed or 1) % 2147483647
	if state <= 0 then state = state + 2147483646 end
	local function next_float()
		state = (state * 16807) % 2147483647
		return (state - 1) / 2147483646
	end
	local m = setmetatable({}, { __index = math })
	m.random = function(a, b)
		local r = next_float()
		if a == nil then return r end
		if b == nil then a, b = 1, a end
		return a + math.floor(r * (b - a + 1))
	end
	m.randomseed = function() error("scenario: math.randomseed is not allowed in campaign scripts", 2) end
	return m
end

-- Stand-in for the machine-local ScriptedValueRegistry (frontend options): opts.registry = { KEY = bool }.
local function registry(values)
	local r = {}
	function r:LoadBool(key) return values[key] == true end
	function r:SaveBool(key, value) values[key] = value end
	return r
end

-- Campaign scripts never touch the real OS in tests: process and file calls are logged instead.
local function sandbox_os(log)
	return setmetatable({
		execute = function(cmd) table.insert(log, { "os.execute", cmd }) return 0 end,
		time = function() return 0 end,
		clock = function() return 0 end,
		-- UTC at the epoch, so results never depend on the machine's timezone.
		date = function(fmt)
			fmt = fmt or "%c"
			if fmt:sub(1, 1) ~= "!" then fmt = "!" .. fmt end
			return os.date(fmt, 0)
		end,
	}, { __index = function(_, k) error("scenario: os." .. tostring(k) .. " is not available to campaign scripts", 2) end })
end

local function sandbox_io(log, files, written, readonly, dir_list)
	local dirs = {}
	for _, d in ipairs(dir_list or {}) do dirs[d] = true end
	local function new_file(contents, path)
		local f = { pos = 1 }
		function f:write(...)
			if path then
				for i = 1, select("#", ...) do
					written[path] = (written[path] or "") .. tostring((select(i, ...)))
				end
			end
			return self
		end
		function f:read(fmt)
			if contents == nil or self.pos > #contents then return nil end
			local out = contents:sub(self.pos)
			self.pos = #contents + 1
			return out
		end
		function f:lines()
			local text = contents or ""
			return text:gmatch("[^\n]+")
		end
		function f:close() return true end
		return f
	end
	return setmetatable({
		open = function(path, mode)
			mode = mode or "r"
			table.insert(log, { "io.open", path, mode })
			if mode:find("[wa]") and readonly then return nil end
			local dir = path:match("^(.*)[/\\][^/\\]*$")
			if mode:find("[wa]") and dir and not dirs[dir] then return nil end
			if mode:find("w") then written[path] = "" end
			if mode:find("[wa]") then return new_file(nil, path) end
			if files[path] == nil then return nil end
			return new_file(files[path])
		end,
	}, { __index = function(_, k) error("scenario: io." .. tostring(k) .. " is not available to campaign scripts", 2) end })
end

-- Standard library the scripts may use. Everything else is nil, except BLOCKED names, which error.
local SAFE = {
	"assert", "error", "ipairs", "next", "pairs", "pcall", "xpcall", "print", "rawequal", "rawget", "rawset",
	"select", "setmetatable", "getmetatable", "tonumber", "tostring", "type", "unpack", "string", "table",
	"coroutine",
}
local BLOCKED = { getfenv = true, setfenv = true, package = true, debug = true, module = true, collectgarbage = true, newproxy = true }

-- Inert UI: every method returns the component itself; never logged, since UI is not game state.
local ui_component = setmetatable({}, { __index = function(self) return function() return self end end })

function Scenario.load(mock, paths, opts)
	opts = opts or {}
	local reg = registry(opts.registry or {})
	local modules = opts.modules or {}
	local env = {
		os = sandbox_os(mock.log),
		io = sandbox_io(mock.log, opts.files or {}, opts.written or {}, opts.readonly_fs, opts.dirs),
		UIComponent = function() return ui_component end,
		svr = reg,
		ScriptedValueRegistry = { new = function() return reg end },
		cm = mock.cm,
		math = math_with_seed(opts.math_seed or 1),
		output = function() end,
		script_error = function(msg) error("script_error: " .. tostring(msg), 2) end,
	}
	for _, name in ipairs(SAFE) do env[name] = _G[name] end
	setmetatable(env, { __index = function(_, k)
		if BLOCKED[k] then error("scenario: " .. tostring(k) .. " is not available to campaign scripts", 2) end
		return nil
	end })
	env._G = env

	-- Chunks compiled at runtime run in the scenario env too.
	env.loadstring = function(s, name)
		local chunk, err = loadstring(s, name)
		if chunk then setfenv(chunk, env) end
		return chunk, err
	end
	env.loadfile = function() error("scenario: loadfile is not available to campaign scripts", 2) end
	env.dofile = function() error("scenario: dofile is not available to campaign scripts", 2) end

	local loaded = {}
	env.require = function(name)
		local key = name:gsub("%.", "/")
		if loaded[key] ~= nil then return loaded[key] end
		local result = true
		if modules[key] then
			-- A stub may return the module value, like a real require.
			result = modules[key](env)
			if result == nil then result = true end
		elseif key:find("^lua_scripts/") then
			error("scenario: no stub for module " .. key .. " (pass opts.modules)", 2)
		else
			Scenario.run(env, key .. ".lua", opts.original)
		end
		loaded[key] = result
		return result
	end

	for _, rel in ipairs(paths) do
		env.require(rel:gsub("%.lua$", ""))
	end
	return env
end

-- Files outside campaigns/main_attila/ (e.g. "script/_lib/lib_event_handler.lua"), by pack path.
function Scenario.resolve_pack_path(pack_path)
	for _, root in ipairs({ "src/", "src-tracer/", "src-testtrigger/" }) do
		if Scenario.exists(root .. pack_path) then return root .. pack_path end
	end
	return "original/" .. pack_path
end

function Scenario.run_pack_file(env, pack_path)
	local path = Scenario.resolve_pack_path(pack_path)
	local chunk, err = loadfile(path)
	if not chunk then error("scenario: cannot load " .. path .. ": " .. tostring(err), 2) end
	setfenv(chunk, env)
	chunk()
end

function Scenario.run(env, rel, original)
	local path = Scenario.resolve(rel, original)
	local chunk, err = loadfile(path)
	if not chunk then error("scenario: cannot load " .. path .. ": " .. tostring(err), 2) end
	setfenv(chunk, env)
	chunk()
end

return Scenario
