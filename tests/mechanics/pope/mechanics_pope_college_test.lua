-- S-012: the College of Cardinals (1212 25.11.26's mechanics_pope_college.lua) in MP, per faction. Each human's cardinals, pensions and
-- approaches are keyed by that faction, never the local one; the College's yearly business runs once per round, on the Papal States' turn;
-- every value survives a save; and the loops that draw or change state don't depend on pairs() order. SP follows the new original/.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local FRANCE, ENGLAND, PAPACY, SICILY = "mk_fact_france", "mk_fact_england", "mk_fact_papacy", "mk_fact_sicily"
local ROUND = { FRANCE, PAPACY, ENGLAND, SICILY }

-- Cardinals' homes no faction in the test world holds.
local MISSING_REGIONS = { "att_reg_gallaecia_bracara", "att_reg_italia_fiorentia", "att_reg_liguria_segusio", "att_reg_liguria_genua",
	"att_reg_liguria_mediolanum", "att_reg_venetia_ravenna", "att_reg_venetia_verona" }

-- A fresh world per machine (the mock reads these tables live). England is human only with two_humans.
local function world(two_humans)
	return {
		{ name = FRANCE, human = true, religion = "att_rel_chr_catholic", leader_cqi = 1, treasury = 60000, regions = { "att_reg_gallia_lutetia" },
			character_details = { { cqi = 501, type = "dignitary", rank = 5, age = 48, forename = "names_name_fr_priest" } } },
		{ name = ENGLAND, human = two_humans, religion = "att_rel_chr_catholic", leader_cqi = 2, treasury = 60000,
			regions = { "att_reg_britannia_inferior_lindum" },
			character_details = { { cqi = 601, type = "dignitary", rank = 6, age = 52, forename = "names_name_en_priest" } } },
		{ name = PAPACY, religion = "att_rel_chr_catholic", leader_cqi = 3, regions = { "att_reg_italia_roma" } },
		{ name = SICILY, religion = "att_rel_chr_catholic", leader_cqi = 4, treasury = 100000, regions = { "att_reg_italia_neapolis" } },
	}
end

-- pairs() in a fixed order for the whole scenario: ascending keys, or descending (reverse). Stands in for a table rebuilt in another
-- order on another machine or after a load.
local function ordered_pairs(reverse)
	return function(t)
		local keys = {}
		for k in next, t do table.insert(keys, k) end
		table.sort(keys, function(a, b)
			if reverse then return tostring(a) > tostring(b) end
			return tostring(a) < tostring(b)
		end)
		local i = 0
		return function()
			i = i + 1
			if keys[i] ~= nil then return keys[i], t[keys[i]] end
		end, t, nil
	end
end

-- One machine with mechanics_pope.lua, the College and the favour file; crusades and the pope UI are not loaded (the conclave panel
-- calls are answered "no panel", as our UI copy does until S-010). original: 1212's files only, for SP, with upstream's favour file in
-- both runs then. pairs: "forward" or "reverse".
local function machine(opts)
	local m = Mock.new({ multiplayer = opts.multiplayer, local_faction = opts.local_faction, turn = opts.turn or 2, seed = opts.seed,
		factions = world(opts.two_humans), missing_regions = MISSING_REGIONS, rebels_object = opts.rebels_object })
	m.cm.make_region_visible_in_shroud = function() end
	m.cm.ui_root = function() return { Find = function() return nil end } end
	local modules = {
		["mechanics/pope/mechanics_pope_crusades"] = function() end,
		["mechanics/pope/mechanics_pope_ui"] = function(env)
			env.Open_Conclave_Panel_Pope_UI = function() return false end
			env.Remove_Conclave_Panel_Pope_UI = function() end
		end,
	}
	if opts.upstream_favour then
		modules["mechanics/pope/mechanics_pope_favour"] = function(env)
			Scenario.run(env, "mechanics/pope/mechanics_pope_favour.lua", true)
		end
	end
	local env = Scenario.load(m, { "common/mk1212_common.lua", "mechanics/pope/mechanics_pope.lua" },
		{ modules = modules, original = opts.original })
	if opts.pairs then env.pairs = ordered_pairs(opts.pairs == "reverse") end
	-- The decisions mechanic (not loaded here) that the favour file enables and disables "ask the Pope for money" through.
	for _, name in ipairs({ "Enable_Decision", "Disable_Decision", "Remove_Decision" }) do
		env[name] = function(key, faction_name) table.insert(m.log, { name, key, faction_name }) end
	end
	-- Dynamic faction names (not loaded here): every realm at its first level.
	env.FACTIONS_DFN_LEVEL = {}
	if opts.saved then
		for k, v in pairs(opts.saved) do m.saved[k] = v end
		m.load()
	end
	return m, env
end

-- The real registration, without the favour, crusade and UI files' own listeners (S-008, S-009, S-010); the log then holds what the
-- College and the succession do.
local function listen(m, env)
	env.Add_Pope_Favour_Listeners = function() end
	env.Add_Crusade_Event_Listeners = function() end
	env.Add_Pope_UI_Listeners = function() end
	env.Add_Pope_UI_MP_Listeners = function() end
	env.Add_Pope_Listeners()
	for i = #m.log, 1, -1 do m.log[i] = nil end
end

local function fire_turn_start(m, key)
	local f = m.cm:model():world():faction_by_key(key)
	table.insert(m.log, { "turn_start", key })
	m.fire("FactionTurnStart", { faction = function() return f end })
end

local function run(m, first, last)
	for turn = first, last do
		m.set_turn(turn)
		for _, key in ipairs(ROUND) do fire_turn_start(m, key) end
	end
end

-- Both humans have cardinals, two each won by pressure, and one each dies at turns 5 and 7 and may leave a protege: the College's draws
-- then depend on which cardinal and which realm it takes first. In SP only France's part.
local function setup(env, two_humans)
	env.FACTION_POPE_FAVOUR[FRANCE] = 7
	env.Set_Support_Pope_College("card_10", FRANCE)
	env.COLLEGE_OF_CARDINALS["card_10"].coerced = true
	env.COLLEGE_OF_CARDINALS["card_9"].death_turn = 5

	if two_humans then
		env.COLLEGE_OF_CARDINALS["card_14"].coerced = true
		env.COLLEGE_OF_CARDINALS["card_14"].death_turn = 7
		env.FACTION_POPE_FAVOUR[ENGLAND] = 9
		for _, id in ipairs({ "card_1", "card_8", "card_12" }) do env.Set_Support_Pope_College(id, ENGLAND) end
		env.COLLEGE_OF_CARDINALS["card_8"].coerced = true
		env.COLLEGE_OF_CARDINALS["card_8"].death_turn = 7
		env.COLLEGE_OF_CARDINALS["card_12"].coerced = true
		env.COLLEGE_OF_CARDINALS["card_1"].death_turn = 5
	end
end

local function copy(v)
	if type(v) ~= "table" then return v end
	local out = {}
	for k, x in next, v do out[k] = copy(x) end
	return out
end

-- Everything the College keeps, per cardinal and per faction.
local function snapshot(env)
	return copy({
		college = env.COLLEGE_OF_CARDINALS, next_id = env.COLLEGE_OF_CARDINALS_NEXT_ID, seeded = env.COLLEGE_OF_CARDINALS_ROSTER_SEEDED,
		appointment = env.COLLEGE_OF_CARDINALS_LAST_APPOINTMENT_TURN, reclaim = env.COLLEGE_OF_CARDINALS_LAST_RECLAIM_TURN,
		envoy = env.COLLEGE_OF_CARDINALS_ENVOY, envoy_count = env.COLLEGE_OF_CARDINALS_ENVOY_COUNT,
		pressure = env.COLLEGE_OF_CARDINALS_PRESSURE_TURN, unseated = env.COLLEGE_OF_CARDINALS_UNSEATED,
		intercession = env.COLLEGE_OF_CARDINALS_INTERCESSION, proteges = env.COLLEGE_OF_CARDINALS_PROTEGES,
		bribe = env.POPE_BRIBE_TRIED, threat = env.POPE_THREAT_TRIED, assassination = env.POPE_ASSASSINATION_TRIED,
		regnal = env.POPE_REGNAL_COUNT, favour = env.FACTION_POPE_FAVOUR, controller = env.POPE_CONTROLLING_FACTION,
		pope = env.CURRENT_POPE, vacancy = env.CONCLAVE_VACANCY_TURN,
	})
end

-- The names of the cardinals supporting a faction, sorted.
local function cardinals_of(env, faction_name)
	local names = {}
	for _, v in next, env.COLLEGE_OF_CARDINALS do
		if v.support == faction_name then table.insert(names, v.name) end
	end
	table.sort(names)
	return names
end

local function only(m, names)
	local wanted = {}
	for _, n in ipairs(names) do wanted[n] = true end
	local out = {}
	for _, e in ipairs(m.log) do
		if wanted[e[1]] then table.insert(out, e) end
	end
	return out
end

local function from_marker(list, index)
	local out = {}
	for i = index + 1, #list do table.insert(out, list[i]) end
	return out
end

-- Both humans send their envoy at turn 3, each to a cardinal of the Curia.
local function approach(env)
	return {
		env.Approach_Cardinal_Pope_College(FRANCE, "card_3", "gifts"),
		env.Approach_Cardinal_Pope_College(ENGLAND, "card_5", "gifts"),
	}
end

------------------------------------------------ Determinism (AC1)

local function mp_campaign(local_faction, order)
	local m, env = machine({ multiplayer = true, two_humans = true, local_faction = local_faction, pairs = order })
	listen(m, env)
	setup(env, true)
	run(m, 2, 2)
	m.set_turn(3)
	table.insert(m.log, { "approach", approach(env) })
	run(m, 3, 12)
	return m, env
end

test("S-012 MP: given two Catholic humans with cardinals, when the rounds run, then the College state and draws are equal on both machines", function()
	local a, env_a = mp_campaign(FRANCE, "forward")
	local b, env_b = mp_campaign(ENGLAND, "reverse")
	eq_log(a.log, b.log)
	eq_log(a.draws, b.draws)
	eq(snapshot(env_a), snapshot(env_b))
	-- The College did its business: pensions paid, a protege or priest seated, new men named.
	ok(#only(a, { "treasury_mod" }) > 0, "pensions paid")
	ok(env_a.COLLEGE_OF_CARDINALS_NEXT_ID > 20, "new cardinals named")
	ok(#cardinals_of(env_a, FRANCE) > 0 and #cardinals_of(env_a, ENGLAND) > 0, "both humans still have cardinals")
end)

-- S-008's favour file calls the College in MP: the cardinals' plea against excommunication (Intercede_Pope_College) and the release of
-- an excommunicated realm's cardinals (Revoke_Support_Pope_College). With the College running in MP they act on real cardinals.
local function plea_and_excommunication(local_faction, order)
	local m, env = machine({ multiplayer = true, two_humans = true, local_faction = local_faction, pairs = order })
	listen(m, env)
	setup(env, true)
	run(m, 2, 2)
	m.set_turn(3)
	local counts = { #cardinals_of(env, ENGLAND) }
	table.insert(m.log, { "favour_drop", ENGLAND })
	env.Subtract_Pope_Favour(ENGLAND, 10, "coercion")
	table.insert(counts, #cardinals_of(env, ENGLAND))
	table.insert(m.log, { "favour_drop", ENGLAND })
	env.Subtract_Pope_Favour(ENGLAND, 1, "coercion")
	table.insert(counts, #cardinals_of(env, ENGLAND))
	run(m, 3, 4)
	return m, env, counts
end

test("S-012 MP: the cardinals' plea and an excommunication (S-008) act on that human's own cardinals, the same on both machines", function()
	local a, env_a, counts = plea_and_excommunication(FRANCE, "forward")
	local b, env_b = plea_and_excommunication(ENGLAND, "reverse")
	-- Three cardinals plead once (the most junior spends his credit); the next fall excommunicates, and the rest go back to the Curia.
	eq(counts, { 3, 2, 0 })
	eq(env_a.FACTION_EXCOMMUNICATED[ENGLAND], true)
	eq(env_a.COLLEGE_OF_CARDINALS_INTERCESSION, { [ENGLAND] = env_a.CURRENT_POPE })
	eq(cardinals_of(env_a, FRANCE), { "Peter of Benevento", "Robert of Courson", "Stephen Langton" })
	eq_log(a.log, b.log)
	eq_log(a.draws, b.draws)
	eq(snapshot(env_a), snapshot(env_b))
end)

------------------------------------------------ Once per round, per faction (M1)

local function yearly_calls(two_humans)
	local m, env = machine({ multiplayer = true, two_humans = two_humans, local_faction = FRANCE })
	listen(m, env)
	local calls = {}
	for _, name in ipairs({ "AI_Influence_Pope_College", "Curia_Influence_Pope_College", "Elevate_Priests_Pope_College" }) do
		local real = env[name]
		env[name] = function(...)
			table.insert(calls, { name, env.cm:model():turn_number() })
			return real(...)
		end
	end
	run(m, 2, 9)
	return calls
end

test("S-012 MP: the College's yearly business runs once per round, on the Papal States' turn, with one human or two", function()
	local two = yearly_calls(true)
	eq(two, yearly_calls(false))
	eq(two, {
		{ "Elevate_Priests_Pope_College", 4 }, { "AI_Influence_Pope_College", 4 },
		{ "Curia_Influence_Pope_College", 5 },
		{ "Elevate_Priests_Pope_College", 6 }, { "AI_Influence_Pope_College", 6 },
		{ "Elevate_Priests_Pope_College", 8 }, { "AI_Influence_Pope_College", 8 },
		{ "Curia_Influence_Pope_College", 8 },
	})
end)

test("S-012 MP: each human pays its own cardinals' pensions at its own turn start, whoever the local faction is", function()
	local function charges(local_faction)
		local m, env = machine({ multiplayer = true, two_humans = true, local_faction = local_faction, turn = 2 })
		listen(m, env)
		setup(env, true)
		local out, acting = {}, nil
		local real = env.Charge_Treasury_Pope_College
		env.Charge_Treasury_Pope_College = function(faction_name, amount)
			table.insert(out, { acting, faction_name, amount })
			return real(faction_name, amount)
		end
		m.set_turn(3)
		for _, key in ipairs(ROUND) do
			acting = key
			fire_turn_start(m, key)
		end
		return out
	end
	-- 150 a turn for each cardinal who isn't the realm's own priest: Robert of Courson, Stephen Langton and Peter of Benevento for
	-- France; Nicola de Romanis, Gregorio and Leone Brancaleone for England. The AI pays none.
	eq(charges(FRANCE), { { FRANCE, FRANCE, 450 }, { ENGLAND, ENGLAND, 450 } })
	eq(charges(ENGLAND), charges(FRANCE))
end)

test("S-012 MP: each human's approaches are its own: both envoys go out in the same turn, and each has one", function()
	local m, env = machine({ multiplayer = true, two_humans = true, local_faction = ENGLAND, turn = 3 })
	listen(m, env)
	setup(env, true)
	local outcomes = approach(env)
	ok(outcomes[1] ~= nil and outcomes[2] ~= nil, "both approaches allowed")
	eq(env.COLLEGE_OF_CARDINALS_ENVOY, { [FRANCE] = 3, [ENGLAND] = 3 })
	eq(env.Get_Approach_Pope_College(FRANCE, "card_4", "gifts").reason, "approach_envoy")
	eq(env.Get_Approach_Pope_College(ENGLAND, "card_4", "gifts").reason, "approach_envoy")
	ok(env.Get_Approach_Pope_College(FRANCE, "card_4", "pressure").reason ~= "approach_pressure_used", "pressure has its own approach")
end)

------------------------------------------------ Save and load (AC2)

test("S-012 MP: given a save and load mid-campaign, when it is loaded, then the College state is restored for every human and the rounds go on as if never saved", function()
	local a, env_a = mp_campaign(FRANCE, nil)
	local marker_log

	local b, env_b = machine({ multiplayer = true, two_humans = true, local_faction = FRANCE })
	listen(b, env_b)
	setup(env_b, true)
	run(b, 2, 2)
	b.set_turn(3)
	table.insert(b.log, { "approach", approach(env_b) })
	run(b, 3, 5)
	local before = snapshot(env_b)
	ok(next(before.proteges) ~= nil, "a protege is waiting at the save")
	b.save()

	-- A fresh Lua state on the other machine, whose tables are rebuilt in another order; the model (and its RNG) carries on from the save.
	local c, env_c = machine({ multiplayer = true, two_humans = true, local_faction = ENGLAND, turn = 5, saved = b.saved,
		seed = b.rng_state(), pairs = "reverse" })
	listen(c, env_c)
	eq(snapshot(env_c), before)
	for _, faction_name in ipairs({ FRANCE, ENGLAND }) do
		ok(#cardinals_of(env_c, faction_name) > 0, faction_name .. " has cardinals")
		eq(cardinals_of(env_c, faction_name), cardinals_of(env_b, faction_name))
	end

	-- The continuous run's log from turn 6 on: after the four turn starts of turns 2-5.
	local starts = 0
	for i, e in ipairs(a.log) do
		if e[1] == "turn_start" then
			starts = starts + 1
			if starts == 4 * 4 + 1 then marker_log = i - 1 break end
		end
	end
	run(c, 6, 12)
	eq_log(c.log, from_marker(a.log, marker_log))
	eq_log(c.draws, from_marker(a.draws, #b.draws))
	eq(snapshot(env_c), snapshot(env_a))
end)

test("S-012 MP: an MP save from before the College ran in MP seeds the College of 1212 once at load, the same on both machines", function()
	-- Rebirth before S-007 saved no College; since S-007 it saved an empty, unseeded one.
	local older = { { CURRENT_POPE = 2, LAST_POPE = 10 },
		{ CURRENT_POPE = 2, LAST_POPE = 10, COLLEGE_OF_CARDINALS_ROSTER_SEEDED = false, COLLEGE_OF_CARDINALS = "" } }
	for _, saved in ipairs(older) do
		local function load(local_faction, order)
			local m, env = machine({ multiplayer = true, two_humans = true, local_faction = local_faction, turn = 20, saved = saved,
				pairs = order })
			listen(m, env)
			local seeded = { env.COLLEGE_OF_CARDINALS_ROSTER_SEEDED, env.COLLEGE_OF_CARDINALS_LAST_APPOINTMENT_TURN }
			run(m, 20, 23)
			return m, env, seeded
		end
		local a, env_a, seeded = load(FRANCE, "forward")
		local b, env_b = load(ENGLAND, "reverse")
		eq(seeded, { true, 20 })
		eq_log(a.log, b.log)
		eq_log(a.draws, b.draws)
		eq(snapshot(env_a), snapshot(env_b))
	end
end)

------------------------------------------------ The Pope and the College in MP

test("S-014 MP: the Curia's candidate leaves the College when the conclave elects him, as in SP", function()
	local m, env = machine({ multiplayer = true, two_humans = true, local_faction = FRANCE })
	listen(m, env)
	local function holds(pope_index)
		for _, v in next, env.COLLEGE_OF_CARDINALS do
			if v.pope == pope_index then return v.name end
		end
	end
	eq(holds(2), "Cencio Savelli")
	run(m, 2, 10)
	eq(env.CONCLAVE_VACANCY_TURN, 10)
	eq(holds(2), "Cencio Savelli")
	run(m, 11, 11)
	eq(env.CURRENT_POPE, 2)
	eq(env.CONCLAVE_VACANCY_TURN, 0)
	eq(holds(2), nil)
	eq(holds(3), "Ugolino dei Conti di Segni")
end)

test("S-014 MP: a vacant See holds its ballot at the first human's turn start, the same whichever the local faction (PCOL-5)", function()
	local function ballot(local_faction)
		local m, env = machine({ multiplayer = true, two_humans = true, local_faction = local_faction, turn = 6 })
		listen(m, env)
		env.CONCLAVE_VACANCY_TURN = 5
		env.CONCLAVE_VACANCY_NAME = "names_name_2147380346"
		env.CONCLAVE_VACANCY_AGE = 67
		env.CONCLAVE_LAST_BALLOT_TURN = 5
		fire_turn_start(m, FRANCE)
		fire_turn_start(m, PAPACY)
		fire_turn_start(m, ENGLAND)
		eq(env.CONCLAVE_PENDING_NAME, "")
		eq(env.CONCLAVE_LAST_BALLOT_TURN, 6)
		return m
	end
	local a, b = ballot(FRANCE), ballot(ENGLAND)
	ok(#a.draws > 0, "the ballot drew")
	eq_log(a.log, b.log)
	eq_log(a.draws, b.draws)
end)

------------------------------------------------ SP against the new original/ (AC3)

local function sp_campaign(original)
	local m, env = machine({ multiplayer = false, local_faction = FRANCE, original = original, upstream_favour = not original })
	listen(m, env)
	setup(env, false)
	run(m, 2, 12)
	return m, env
end

test("S-012 SP: given SP, when the College runs for ten turns with a Pope's death and a conclave, then it matches the new original", function()
	local base, env_base = sp_campaign(true)
	local ours, env = sp_campaign(false)
	eq_log(ours.log, base.log)
	eq_log(ours.draws, base.draws)
	eq(snapshot(env), snapshot(env_base))
	ok(env.CURRENT_POPE == 2 and env.CONCLAVE_VACANCY_TURN == 0, "the conclave elected Honorius' successor")
	ok(#only(ours, { "treasury_mod" }) > 0, "France paid pensions")
end)

-- E1 (rig 2026-11-28, 15 SERR, one per rebels turn start, identical on both PCs): Update_Friends_Bundle_Pope_College asked FactionIsAlive("rebels"),
-- whose faction object has no has_home_region, and the rest of the College's turn-start listener was skipped for the rebels.
test("E1: the rebels' turn start gives the College no error and no bundle, in MP and in SP", function()
	for _, multiplayer in ipairs({ true, false }) do
		local m, env = machine({ multiplayer = multiplayer, local_faction = FRANCE, rebels_object = true })
		listen(m, env)
		env.script_error = function(msg) table.insert(m.log, { "script_error", msg }) end
		fire_turn_start(m, "rebels")
		for _, e in ipairs(m.log) do
			ok(e[1] ~= "script_error" and e[1] ~= "apply_effect_bundle" and e[1] ~= "remove_effect_bundle", "rebels turn start logged " .. tostring(e[1]))
		end
	end
end)
