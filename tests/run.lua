-- Minimal test runner (Lua 5.1). Run from repo root:
--   tools/lua51/lua5.1.exe tests/run.lua [filter]
-- Discovers tests/**/*_test.lua; a filter limits to paths containing that substring.

package.path = "tests/?.lua;" .. package.path

local T = require("lib/t")

local filter = arg[1] and arg[1]:gsub("\\", "/")

local cwd_pipe = io.popen("cd")
local cwd = cwd_pipe:read("*l"):gsub("\\", "/")
cwd_pipe:close()
local prefix = cwd:gsub("/$", "") .. "/"

local files = {}
local p = io.popen('dir /b /s /on "tests\\*_test.lua" 2>nul')
for line in p:lines() do
	local abs = line:gsub("\\", "/")
	if abs:sub(1, #prefix):lower() == prefix:lower() then
		local rel = abs:sub(#prefix + 1)
		if not filter or rel:find(filter, 1, true) then
			table.insert(files, rel)
		end
	end
end
p:close()
table.sort(files)

if #files == 0 then
	print("no test files found" .. (filter and (" matching '" .. filter .. "'") or "") .. " (run from the repo root)")
	os.exit(1)
end

local runner = T.new()
for _, file in ipairs(files) do
	runner.load_file(file)
end

os.exit(runner.run() and 0 or 1)
