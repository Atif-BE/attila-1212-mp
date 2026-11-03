-- Population slice A (notes/mechanics/population/MP_PLAN.md): an old MP save sets Population up at load (POP-1), and
-- the pairs loops that change state run in the same order on every machine (O1: POP-5 and the raiding cleanup).

local P = require("lib/population_machine")

local function faction_context(env, key)
	local faction = env.cm:model():world():faction_by_key(key)
	return { faction = function() return faction end }
end

local function has_entry(log, name, arg, arg2)
	for _, e in ipairs(log) do
		if e[1] == name and (arg == nil or e[2] == arg) and (arg2 == nil or e[3] == arg2) then return true end
	end
	return false
end

local function same_order(a, b)
	if #a ~= #b then return false end
	for i = 1, #a do
		if a[i] ~= b[i] then return false end
	end
	return true
end

test("POP-1: an MP save with empty population tables is set up at load, as a new game is", function()
	local nm, nenv = P.machine({ new_game = true })
	nenv.Add_Population_Listeners()

	local m, env = P.machine({ new_game = false })
	m.load()
	local ran, err = pcall(env.Add_Population_Listeners)
	ok(ran, tostring(err))
	eq(P.state(env), P.state(nenv))
	for _, region in ipairs(P.REGIONS) do
		ok(has_entry(m.log, "apply_effect_bundle_to_region", "mk_bundle_population_bundle_region", region), region)
	end
	eq(env.POPULATION_REGIONS_POPULATIONS[P.REGIONS[1]], { 850, 15300, 13500, 0, 850 })
end)

test("POP-1: the setup at load also applies the size bundles a new game gets", function()
	local nm, nenv = P.machine({ new_game = true })
	nenv.Add_Population_Listeners()
	local m, env = P.machine({ new_game = false })
	m.load()
	env.Add_Population_Listeners()
	local function sizes(log)
		local out = {}
		for _, e in ipairs(log) do
			if e[1] == "apply_effect_bundle_to_region" and e[2] ~= "mk_bundle_population_bundle_region" then table.insert(out, e) end
		end
		return out
	end
	ok(#sizes(nm.log) > 0, "a new game applies size bundles")
	eq(sizes(m.log), sizes(nm.log))
end)

test("POP-1: an MP save that has population keeps it at load", function()
	local am, aenv = P.machine({ new_game = true })
	aenv.Add_Population_Listeners()
	aenv.Change_Manpower_Region(P.REGIONS[1], 3, -500)
	am.save()

	local m, env = P.machine({ new_game = false })
	m.saved = am.saved
	m.load()
	env.Add_Population_Listeners()
	eq(env.POPULATION_REGIONS_MANPOWER[P.REGIONS[1]], aenv.POPULATION_REGIONS_MANPOWER[P.REGIONS[1]])
	eq(env.POPULATION_REGIONS_POPULATIONS[P.REGIONS[1]], aenv.POPULATION_REGIONS_POPULATIONS[P.REGIONS[1]])
end)

test("POP-1: the setup at load is the same on host and client", function()
	local hm, henv = P.machine({ new_game = false, local_faction = P.HOST })
	local cm_, cenv = P.machine({ new_game = false, local_faction = P.CLIENT })
	hm.load()
	cm_.load()
	henv.Add_Population_Listeners()
	cenv.Add_Population_Listeners()
	eq_log(cm_.log, hm.log)
	eq(P.state(cenv), P.state(henv))
end)

test("SP: a new game sets Population up exactly as 1212 does", function()
	local om, oenv = P.machine({ multiplayer = false, original = true })
	local m, env = P.machine({ multiplayer = false })
	oenv.Add_Population_Listeners()
	env.Add_Population_Listeners()
	eq_log(m.log, om.log)
	eq(P.state(env), P.state(oenv))
end)

test("SP: a loaded save is never set up again, as in 1212", function()
	local om, oenv = P.machine({ multiplayer = false, new_game = false, original = true })
	local m, env = P.machine({ multiplayer = false, new_game = false })
	om.load()
	m.load()
	local oran = pcall(oenv.Add_Population_Listeners)
	local ran = pcall(env.Add_Population_Listeners)
	eq(ran, oran)
	eq_log(m.log, om.log)
end)

test("O1: the raiding cleanup at a human's turn start runs in the same order on every machine", function()
	local function run(reorder)
		local m, env = P.machine({ new_game = true })
		env.Add_Population_Listeners()
		local raiding = { [tostring(P.HOST_GENERAL)] = P.REGIONS[1], [tostring(P.CLIENT_GENERAL)] = P.REGIONS[2],
			["99"] = P.REGIONS[3], ["98"] = P.REGIONS[1] }
		env.POPULATION_REGIONS_CHARACTERS_RAIDING = reorder and P.reordered(raiding) or raiding
		local order = P.order(env.POPULATION_REGIONS_CHARACTERS_RAIDING)
		m.log = {}
		m.fire("FactionTurnStart", faction_context(env, P.HOST))
		return m, env, order
	end
	local am, aenv, aorder = run(false)
	local bm, benv, border = run(true)
	ok(not same_order(aorder, border), "the two tables really iterate in different orders")
	eq_log(bm.log, am.log)
	eq(P.state(benv), P.state(aenv))
end)

test("O1 (POP-5): technology bonuses are added in the same order on every machine", function()
	local function run(reorder)
		local m, env = P.machine({ new_game = true, techs = { P.TECH_A, P.TECH_B, "mk_barb_civil_professional_judicial_officials" } })
		local order
		if reorder then
			env.POPULATION_TECHNOLOGIES_TO_GROWTH = P.reordered(env.POPULATION_TECHNOLOGIES_TO_GROWTH)
		end
		order = P.order(env.POPULATION_TECHNOLOGIES_TO_GROWTH)
		env.Add_Population_Listeners()
		return m, env, order
	end
	local am, aenv, aorder = run(false)
	local bm, benv, border = run(true)
	ok(not same_order(aorder, border), "the two tables really iterate in different orders")
	eq_log(bm.log, am.log)
	eq(P.state(benv), P.state(aenv))
end)
