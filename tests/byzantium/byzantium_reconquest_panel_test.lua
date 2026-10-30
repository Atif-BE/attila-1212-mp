-- BYZR-3 (DEC-UI-4): in MP restoring the Roman Empire stays automatic (its effect is a rename and a nickname; user,
-- 2026-10-30), but the Decisions panel shows "Restore the Roman Empire" to a human Byzantine Empire with 1212's own
-- conditions, view only. SP unchanged.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local SCRIPTS = { "common/mk1212_common.lua", "mechanics/decisions/mechanics_decisions.lua", "byzantium/byzantium_regions.lua",
	"byzantium/byzantium_reconquest.lua" }

local function machine(opts)
	opts = opts or {}
	local m = Mock.new({ multiplayer = opts.multiplayer ~= false, local_faction = opts.local_faction,
		factions = {
			{ name = "mk_fact_nicaea", human = opts.nicaea_human ~= false, regions = { "att_reg_thracia_constantinopolis" }, leader_cqi = 5 },
			{ name = "mk_fact_epirus", human = true },
		} })
	local env = Scenario.load(m, SCRIPTS)
	env.highlight_component = function() end -- UI
	env.FACTIONS_DFN_LEVEL = {}
	env.BYZANTINE_EMPIRE_FACTION = "mk_fact_nicaea"
	env.ROMAN_EMPIRE_RESTORED = opts.restored or false
	env.Add_Byzantium_Reconquest_Listeners()
	return m, env
end

local function decisions(env)
	local out = {}
	for _, d in ipairs(env.PRIORITY_DECISIONS) do table.insert(out, { d[1], d[2], d[3] }) end
	for _, d in ipairs(env.AVAILABLE_DECISIONS) do table.insert(out, { "available", d[1], d[2], d[3] }) end
	return out
end

local ENTRY = { "restore_roman_empire", "mk_fact_nicaea", false }

test("MP panel: a human Byzantine Empire holds 'Restore the Roman Empire' (same list on every machine), registered", function()
	local function run(local_faction)
		local m, env = machine({ local_faction = local_faction })
		m.save()
		return decisions(env), m.saved.PRIORITY_DECISIONS, env.REGISTRY_DECISIONS["restore_roman_empire"] ~= nil
	end
	local list1, saved1, registered = run("mk_fact_nicaea")
	local list2, saved2 = run("mk_fact_epirus")
	eq(list1, { ENTRY })
	ok(registered, "not registered in MP")
	eq({ list2, saved2 }, { list1, saved1 })
end)

test("MP panel: no entry for an AI Byzantine Empire, or once the Roman Empire is restored", function()
	local _, env = machine({ nicaea_human = false })
	eq(decisions(env), {})
	local _, env2 = machine({ restored = true })
	eq(decisions(env2), {})
end)

test("MP: the Roman Empire is still restored on its own, and the entry goes with it", function()
	local m, env = machine()
	eq(decisions(env), { ENTRY })
	env.Roman_Empire_Restored("mk_fact_nicaea")
	eq(env.ROMAN_EMPIRE_RESTORED, true)
	eq(decisions(env), {})
	local renamed = false
	for _, e in ipairs(m.log) do
		if e[1] == "set_faction_name_override" and e[2] == "mk_fact_nicaea" then renamed = true end
	end
	ok(renamed, "not renamed")
end)

test("SP: unchanged, the reconquest listeners add no entry (SP adds it on the Byzantine restoration)", function()
	local _, env = machine({ multiplayer = false, local_faction = "mk_fact_nicaea" })
	eq(decisions(env), {})
	ok(env.REGISTRY_DECISIONS["restore_roman_empire"] ~= nil, "SP registration lost")
end)
