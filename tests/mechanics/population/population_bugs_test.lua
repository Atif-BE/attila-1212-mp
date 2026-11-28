-- 1212's own Population bugs, the same on every machine (notes/mechanics/population/mechanics_population.md):
-- POP-6 (rebellion loss, raiders at turn end, replenishment per class, disband at sea) and POP-10 (characters at sea).

local P = require("lib/population_machine")
local Net = require("lib/twase_net")

local function character_context(env, cqi)
	local character = env.cm:model():character_for_command_queue_index(cqi)
	return { character = function() return character end }
end

local function errors(m)
	local out = {}
	for _, e in ipairs(m.log) do
		if e[1] == "script_error" then table.insert(out, e) end
	end
	return out
end

local function has(log, name, arg)
	for _, e in ipairs(log) do
		if e[1] == name and (arg == nil or e[2] == arg) then return true end
	end
	return false
end

local function at_sea_forces(units)
	return { { cqi = P.HOST_GENERAL, x = 1, y = 1, at_sea = true, unit_details = units or {
		{ key = "mk_general", strength = 100, commander = true }, { key = P.UNIT, strength = 50 }, { key = P.UNIT, strength = 100 } } } }
end

local function started(opts)
	local m, env = P.machine(opts)
	env.Add_Population_Listeners()
	m.log = {}
	return m, env
end

-- POP-10: a character at sea has no region.

for _, event in ipairs({ "CharacterTurnStart", "CharacterTurnEnd" }) do
	test("POP-10: " .. event .. " for a general at sea runs to the end: his recruitment and raid entries are cleared", function()
		for _, mp in ipairs({ false, true }) do
			local m, env = started({ multiplayer = mp, host_forces = at_sea_forces() })
			local key = tostring(P.HOST_GENERAL)
			env.POPULATION_UNITS_IN_RECRUITMENT[key] = { P.UNIT }
			env.POPULATION_REGIONS_CHARACTERS_RAIDING[key] = P.REGIONS[1]
			m.fire(event, character_context(env, P.HOST_GENERAL))
			eq(env.POPULATION_UNITS_IN_RECRUITMENT[key], nil)
			eq(env.POPULATION_REGIONS_CHARACTERS_RAIDING[key], nil)
			ok(has(m.log, "apply_effect_bundle_to_characters_force", "mk_bundle_population_no_replenishment_sea"), "no sea bundle")
			eq(errors(m), {})
		end
	end)
end

test("POP-10: a force at sea changing stance records no raid and errors nowhere", function()
	local m, env = started({ host_forces = at_sea_forces() })
	local key = tostring(P.HOST_GENERAL)
	env.POPULATION_REGIONS_CHARACTERS_RAIDING[key] = P.REGIONS[1]
	local force = env.cm:model():character_for_command_queue_index(P.HOST_GENERAL):military_force()
	m.fire("ForceAdoptsStance", { military_force = function() return force end, stance_adopted = function() return 3 end })
	eq(env.POPULATION_REGIONS_CHARACTERS_RAIDING[key], nil)
	eq(errors(m), {})
end)

-- POPUI-6: SplitString keeps only pieces followed by the delimiter, so a tooltip without one gave nil.

local function tooltip_ui(text, set)
	local stub = {}
	return setmetatable(stub, { __index = function(_, method)
		if method == "GetTooltipText" then return function() return text end end
		if method == "GetStateText" or method == "Id" then return function() return "" end end
		if method == "Visible" then return function() return false end end
		if method == "SetTooltipText" then return function(_, t) table.insert(set, t) end end
		return function() return stub end
	end })
end

for _, case in ipairs({ { "hover", "ComponentMouseOn" }, { "click", "ComponentLClickUp" } }) do
	test("POPUI-6: a unit card " .. case[1] .. " keeps a tooltip that has no || and adds the manpower line", function()
		local m, env = started({ multiplayer = false })
		local set = {}
		env.UIComponent = function() return tooltip_ui("Spearmen", set) end
		env.LAST_CHARACTER_SELECTED = env.cm:model():character_for_command_queue_index(P.HOST_GENERAL)
		m.fire(case[2], { string = "LandUnit 1", component = {} })
		eq(set, { "Spearmen\n\nUsed Manpower: \n\nLeft-click to select." })
		eq(errors(m), {})
	end)
end

test("POPUI-6: hovering a card again whose tooltip the engine did not rebuild gives the same text, not a longer one", function()
	local m, env = started({ multiplayer = false })
	local set = {}
	local text = "Spearmen||A unit of spearmen."
	local stub = tooltip_ui("", set)
	env.UIComponent = function() return setmetatable({}, { __index = function(_, method)
		if method == "GetTooltipText" then return function() return text end end
		if method == "SetTooltipText" then return function(_, t) text = t; table.insert(set, t) end end
		return stub[method]
	end }) end
	env.LAST_CHARACTER_SELECTED = env.cm:model():character_for_command_queue_index(P.HOST_GENERAL)
	for _ = 1, 3 do m.fire("ComponentMouseOn", { string = "LandUnit 1", component = {} }) end
	m.fire("ComponentLClickUp", { string = "LandUnit 1", component = {} })
	eq(set, { "Spearmen\n\nUsed Manpower: \n\nLeft-click to select.", "Spearmen\n\nUsed Manpower: \n\nLeft-click to select.",
		"Spearmen\n\nUsed Manpower: \n\nLeft-click to select.", "Spearmen\n\nUsed Manpower: \n\nLeft-click to select." })
	eq(errors(m), {})
end)

test("POPUI-6: a recruitable card's tooltip with no line break keeps its text", function()
	local m, env = started({ multiplayer = false })
	local set = {}
	env.UIComponent = function() return tooltip_ui("Spearmen", set) end
	env.LAST_CHARACTER_SELECTED = env.cm:model():character_for_command_queue_index(P.HOST_GENERAL)
	m.fire("ComponentMouseOn", { string = P.UNIT .. "_recruitable", component = {} })
	eq(#set, 1)
	ok(set[1]:find("^Spearmen\n\nAvailable "), set[1])
	eq(errors(m), {})
end)

-- POP-6.

test("POP-6: a rebellion costs the region 5% of each class's population and manpower, rounded down", function()
	local m, env = started({ multiplayer = false })
	local region_key = P.REGIONS[1]
	local pops, mps = env.DeepCopy(env.POPULATION_REGIONS_POPULATIONS[region_key]), env.DeepCopy(env.POPULATION_REGIONS_MANPOWER[region_key])
	local region = env.cm:model():world():region_manager():region_by_key(region_key)
	m.fire("RegionRebels", { region = function() return region end })
	for i = 1, 5 do
		eq(env.POPULATION_REGIONS_POPULATIONS[region_key][i], math.floor(pops[i] - pops[i] * 0.05))
		eq(env.POPULATION_REGIONS_MANPOWER[region_key][i], math.floor(mps[i] - mps[i] * 0.05))
	end
	ok(env.POPULATION_REGIONS_POPULATIONS[region_key][3] < pops[3], "nothing lost")
	eq(errors(m), {})
end)

test("POP-6: a raider who left the raided region is cleared at his turn end; one still there is kept", function()
	local m, env = started({ multiplayer = false })
	local host, client = tostring(P.HOST_GENERAL), tostring(P.CLIENT_GENERAL)
	env.POPULATION_REGIONS_CHARACTERS_RAIDING[host] = P.REGIONS[3] -- he is in REGIONS[1]
	env.POPULATION_REGIONS_CHARACTERS_RAIDING[client] = P.REGIONS[2] -- still there
	m.fire("CharacterTurnEnd", character_context(env, P.HOST_GENERAL))
	m.fire("CharacterTurnEnd", character_context(env, P.CLIENT_GENERAL))
	eq(env.POPULATION_REGIONS_CHARACTERS_RAIDING[host], nil)
	eq(env.POPULATION_REGIONS_CHARACTERS_RAIDING[client], P.REGIONS[2])
end)

test("POP-6: replenishment needs the sum of the army's missing manpower per class, not only the last unit's", function()
	local units = { { key = "mk_general", strength = 100, commander = true }, { key = P.UNIT, strength = 50 }, { key = P.UNIT, strength = 50 } }
	local function blocked(manpower)
		local m, env = started({ multiplayer = false, host_units = units })
		env.POPULATION_REGIONS_MANPOWER[P.REGIONS[1]][3] = manpower
		env.CheckArmyReplenishment(env.cm:model():character_for_command_queue_index(P.HOST_GENERAL))
		return has(m.log, "apply_effect_bundle_to_characters_force", "mk_bundle_population_no_replenishment")
	end
	eq(blocked(100), true) -- two half-strength units of 130: 65 + 65 missing
	eq(blocked(130), false)
end)

test("POP-6: in SP a disband at sea refunds the unit to the faction's closest port", function()
	-- stable_interfaces: SP's disband only diffs the army when its general compares equal to the selected one
	local m, env = P.machine({ multiplayer = false, host_forces = at_sea_forces(), stable_interfaces = true,
		host_ports = { [P.REGIONS[1]] = true } })
	local tip = { text = "" }
	local stub = {}
	setmetatable(stub, { __index = function(_, method)
		if method == "CurrentState" then return function() return "active" end end
		if method == "GetTooltipText" then return function() return tip.text end end
		if method == "GetStateText" or method == "Id" then return function() return "" end end
		if method == "ChildCount" then return function() return 0 end end
		return function() return stub end
	end })
	env.UIComponent = function() return stub end
	env.Add_Population_Listeners()
	env.LAST_CHARACTER_SELECTED = env.cm:model():character_for_command_queue_index(P.HOST_GENERAL)
	env.Check_Last_Character_Force()
	local before = env.POPULATION_REGIONS_MANPOWER[P.REGIONS[1]][3]
	m.fire("ComponentLClickUp", { string = "button_disband", component = {} })
	tip.text = "Accept"
	m.fire("ComponentLClickUp", { string = "button_tick", component = {} })
	tip.text = ""
	table.remove(m.factions[1].forces[1].unit_details, 3)
	m.run_timers()
	eq(env.POPULATION_REGIONS_MANPOWER[P.REGIONS[1]][3], before + 130)
	eq(errors(m), {})
end)

-- POP-12: the loot and sack decisions take the sack-exploit key from the character's own region, which a character with no region lacks.

for _, event in ipairs({ "CharacterPerformsOccupationDecisionLoot", "CharacterPerformsOccupationDecisionSack" }) do
	for _, original in ipairs({ true, false }) do
		test("POP-12: " .. event .. " by a general with no region " .. (original and "raises in 1212's file" or "reduces the closest region once and errors nowhere"), function()
			local m, env = started({ original = original, host_forces = at_sea_forces() })
			local closest = env.FindClosestRegion(1, 1, "none"):name()
			local before = env.POPULATION_REGIONS_POPULATIONS[closest][1]
			if original then
				raises(function() m.fire(event, character_context(env, P.HOST_GENERAL)) end, "method name called on a null interface")
			else
				m.fire(event, character_context(env, P.HOST_GENERAL))
				eq(errors(m), {})
				local after = env.POPULATION_REGIONS_POPULATIONS[closest][1]
				eq(after, math.floor(before * 0.80))
				m.fire(event, character_context(env, P.HOST_GENERAL))
				eq(env.POPULATION_REGIONS_POPULATIONS[closest][1], after)
			end
		end)
	end
end
