-- SLOT-2: the slots button writes and runs MK1212_10slots.exe, patching the game's hard-coded slot
-- limits on the clicking machine only. Back on in MP as in SP (user); every player patches or none (SLOT-1 rule).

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

local PATCH = { { "io.open", "MK1212_10slots.exe", "wb" }, { "os.execute", "MK1212_10slots.exe" } }

for _, mp in ipairs({ false, true }) do
	local mode = mp and "MP" or "SP"

	test(mode .. ": the patch button patches (1212's behaviour)", function()
		local m, env, patched = slots(mp)
		eq(slot_click_listeners(m), 1)
		m.fire("ComponentLClickUp", { string = "button_exe_ok" })
		eq(patched(), 1)
		eq_log(process_or_file_calls(m), PATCH)
		eq(env.DISCLAIMER_ACCEPTED, true)
	end)
end
