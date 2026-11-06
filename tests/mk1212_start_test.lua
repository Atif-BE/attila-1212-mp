-- START-1 / BOOT-3 (E1): one area's initializer failing (or missing because its file failed to
-- load on this machine) must not stop the other areas' initializers.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local INITIALIZERS = {
	"start_general_ability_trait_system", "Add_Stopgap_Listeners", "Add_MK1212_Discord_Listeners",
	"Add_MK1212_Slots_Listeners", "Common_Initializer", "Challenge_Initializer", "Byzantium_Initializer",
	"Ironman_Initializer", "Kingdom_Initializer", "Lucky_Nations_Initializer", "Mechanic_Initializer",
	"Mongol_Initializer", "Nicknames_Initializer", "Starting_Battles_Initializer", "Story_Initializer",
	"Timurid_Initializer", "Add_MK1212_Change_Capital_Listeners",
}

-- broken: initializer names that raise; missing: names whose area failed to load (nil).
local function start(multiplayer, broken, missing)
	local m = Mock.new({ multiplayer = multiplayer, factions = { { name = "mk_fact_france", human = true } } })
	local env = Scenario.load(m, { "mk1212_start.lua" })
	local ran, errors = {}, {}
	env.script_error = function(msg) table.insert(errors, msg) end
	for _, name in ipairs(INITIALIZERS) do
		env[name] = function()
			if (broken or {})[name] then error("attempt to call a nil value") end
			table.insert(ran, name)
		end
	end
	for name in pairs(missing or {}) do env[name] = nil end
	local ok_start = pcall(env.start_game_all_factions)
	return ran, errors, ok_start
end

-- CAP-3: Change Capital starts in MP too (its MP path needs TWASE, checked by the script itself)
local function all_but(skip)
	local out = {}
	for _, name in ipairs(INITIALIZERS) do
		if not skip[name] then
			table.insert(out, name)
		end
	end
	return out
end

test("an initializer that errors does not stop the later ones", function()
	local ran, errors, ok_start = start(true, { Common_Initializer = true })
	ok(ok_start, "the error escaped start_game_all_factions")
	eq(ran, all_but({ Common_Initializer = true }))
	eq(#errors, 1)
	ok(errors[1]:find("Common_Initializer", 1, true), "error does not name the initializer: " .. tostring(errors[1]))
end)

test("an area whose file failed to load is skipped and reported; the rest still start", function()
	local ran, errors, ok_start = start(true, nil, { Mechanic_Initializer = true })
	ok(ok_start, "the missing initializer escaped start_game_all_factions")
	eq(ran, all_but({ Mechanic_Initializer = true }))
	eq(#errors, 1)
end)

test("SP: with no errors every initializer runs in the original order, Change Capital last", function()
	local ran, errors = start(false)
	eq(ran, all_but({}))
	eq(#errors, 0)
end)

test("CAP-3 MP: with no errors every initializer runs, Change Capital last", function()
	local ran, errors = start(true)
	eq(ran, all_but({}))
	eq(#errors, 0)
end)
