-- SLOT-1 (C1): the slots button writes and runs MK1212_10slots.exe, patching the game's
-- hard-coded slot limits on the clicking machine only. It must be unavailable in MP.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local function slots(mp)
	local m = Mock.new({ multiplayer = mp, local_faction = "mk_fact_england" })
	local env = Scenario.load(m, { "mk1212_slots.lua" }, { modules = {
		["lua_scripts/slots_binaries"] = function(e) e.slots_binaries = {} end,
	} })
	local patched = 0
	local original_patch = env.ModifyHardcodedLimits
	env.ModifyHardcodedLimits = function(...)
		patched = patched + 1
		return original_patch(...)
	end
	env.RefreshProvinceSelection = function() end
	env.SETTLEMENT_PANEL_OPEN = true
	env.Add_MK1212_Slots_Listeners()
	return m, env, function() return patched end
end

local function slot_click_listeners(m)
	local n = 0
	for _, l in ipairs(m.listeners["ComponentLClickUp"] or {}) do
		if l.name:find("Slots") then n = n + 1 end
	end
	return n
end

local function process_or_file_calls(m)
	local out = {}
	for _, e in ipairs(m.log) do
		if e[1] == "os.execute" or e[1] == "io.open" then table.insert(out, e) end
	end
	return out
end

test("MP: no slots click handler is registered", function()
	local m = slots(true)
	eq(slot_click_listeners(m), 0)
end)

test("MP: clicking the patch button does not write or run the exe", function()
	local m, env, patched = slots(true)
	m.fire("ComponentLClickUp", { string = "button_exe_ok" })
	eq(patched(), 0)
	eq_log(process_or_file_calls(m), {})
end)

test("MP: calling the patch function directly still does nothing", function()
	local m, env = slots(true)
	env.ModifyHardcodedLimits()
	eq_log(process_or_file_calls(m), {})
end)

test("SP: the patch button still patches (behaviour unchanged)", function()
	local m, env, patched = slots(false)
	eq(slot_click_listeners(m), 1)
	m.fire("ComponentLClickUp", { string = "button_exe_ok" })
	eq(patched(), 1)
	eq_log(process_or_file_calls(m), { { "io.open", "MK1212_10slots.exe", "wb" }, { "os.execute", "MK1212_10slots.exe" } })
end)
