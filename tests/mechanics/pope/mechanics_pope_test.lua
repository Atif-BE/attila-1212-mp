-- S-007: mechanics_pope.lua on 1212 25.11.26's succession (Pope_Succession, Pope_Changeover_Automatic, Seat_Pope_Character), with the
-- College required in SP and MP. POPE-2: the succession runs once per round in MP. POPE-6: in MP the old Pope's kill is queued, at a human
-- turn start, and the trait comes from the leader event, never from a re-read of faction_leader(). SP follows the new original/.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local FACTIONS = {
	{ name = "mk_fact_france", human = true, religion = "att_rel_chr_catholic", leader_cqi = 1 },
	{ name = "mk_fact_england", human = true, religion = "att_rel_chr_catholic", leader_cqi = 2 },
	{ name = "mk_fact_papacy", religion = "att_rel_chr_catholic", leader_cqi = 3, regions = { "r_rome" } },
	{ name = "mk_fact_sicily", religion = "att_rel_chr_catholic", leader_cqi = 4 },
}

local SP_FACTIONS = {
	FACTIONS[1],
	{ name = "mk_fact_england", religion = "att_rel_chr_catholic", leader_cqi = 2 },
	FACTIONS[3],
	FACTIONS[4],
}

local BOTH = { "mk_fact_france", "mk_fact_england" }

-- One machine with mechanics_pope.lua and the College. real_ui: the pope UI file is loaded, not stubbed.
local function machine(opts)
	opts = opts or {}
	local m = Mock.new({ multiplayer = opts.multiplayer, local_faction = opts.local_faction, turn = opts.turn or 10,
		factions = opts.factions or FACTIONS })
	m.cm.make_region_visible_in_shroud = function() end
	-- No bottom bar: the pope button layout reads real UI positions.
	m.cm.ui_root = function() return { Find = function() return nil end } end
	local modules = {
		["mechanics/pope/mechanics_pope_crusades"] = function() end,
	}
	if not opts.real_ui then
		modules["mechanics/pope/mechanics_pope_ui"] = function() end
	end
	local env = Scenario.load(m, { "common/mk1212_common.lua", "mechanics/pope/mechanics_pope.lua" },
		{ modules = modules, original = opts.original })
	env.FactionIsAlive = function() return true end
	if opts.saved then m.saved = opts.saved m.load() end
	return m, env
end

local function turn_starts(m, env, keys)
	for _, key in ipairs(keys) do
		local f = m.cm:model():world():faction_by_key(key)
		env.FactionTurnStart_Pope({ faction = function() return f end })
	end
end

-- The real registration, without the favour, crusade and UI files' own listeners; the log then holds only what the test causes.
local function listen(m, env)
	env.Add_Pope_Favour_Listeners = function() end
	env.Add_Crusade_Event_Listeners = function() end
	env.Add_Pope_UI_Listeners = function() end
	env.Add_Pope_UI_MP_Listeners = function() end
	env.Add_Pope_Listeners()
	for i = #m.log, 1, -1 do m.log[i] = nil end
end

-- Fires each faction's FactionTurnStart through the listeners, with a marker in the log before each.
local function round(m, keys)
	for _, key in ipairs(keys) do
		local f = m.cm:model():world():faction_by_key(key)
		table.insert(m.log, { "turn_start", key })
		m.fire("FactionTurnStart", { faction = function() return f end })
	end
end

local function leader_event(m, faction_key, cqi)
	local character = {
		faction = function() return { name = function() return faction_key end } end,
		command_queue_index = function() return cqi end,
	}
	m.fire("CharacterBecomesFactionLeader", { character = function() return character end })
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

local KILL_AND_TRAIT = { "kill_character", "force_add_trait", "hide_character", "set_character_immortality" }

local function kill_and_trait(m)
	return only(m, KILL_AND_TRAIT)
end

local function spawned_name(m)
	local spawns = only(m, { "spawn_character_into_family_tree" })
	return spawns[1] and spawns[1][3]
end

------------------------------------------------ Schedule (POPE-2)

local function schedule(opts)
	local m, env = machine(opts)
	if opts.no_next_pope then
		env.NextPope = function() return nil end
		env.MAX_YEARS_YEARS_IN_OFFICE = 1000
	end
	local successions = {}
	env.Pope_Succession = function() table.insert(successions, env.CURRENT_POPE) end
	turn_starts(m, env, opts.humans)
	return successions, env.CURRENT_POPE, #m.draws
end

test("POPE-2 MP: Honorius III's succession at turn 10 runs once per round with two humans", function()
	local successions, current = schedule({ multiplayer = true, turn = 10, humans = BOTH })
	eq(successions, { 2 })
	eq(current, 2)
end)

test("POPE-2 MP: a missed Pope is caught up once, e.g. in a save from when the succession was off", function()
	local successions, current = schedule({ multiplayer = true, turn = 40, humans = BOTH })
	eq(#successions, 1)
	eq(successions[1], current)
end)

test("POPE-2 MP: one replacement roll per round once the fixed Popes run out", function()
	local _, _, draws = schedule({ multiplayer = true, turn = 30, humans = BOTH, no_next_pope = true })
	eq(draws, 1)
end)

test("POPE-2 MP: no succession while a Rome dilemma is pending, and the round's turn is not used up by it", function()
	local m, env = machine({ multiplayer = true, turn = 10 })
	local successions = {}
	env.Pope_Succession = function() table.insert(successions, env.CURRENT_POPE) end
	env.ROME_PENDING_FACTION = "mk_fact_france"
	turn_starts(m, env, { "mk_fact_france" })
	eq(successions, {})
	env.ROME_PENDING_FACTION = ""
	turn_starts(m, env, { "mk_fact_england" })
	eq(successions, { 2 })
end)

test("POPE-2 SP: Honorius III's succession still comes at turn 10", function()
	local successions, current = schedule({ multiplayer = false, turn = 10, humans = { "mk_fact_france" } })
	eq(successions, { 2 })
	eq(current, 2)
end)

test("POPE-2 SP: a missed Pope is still caught up", function()
	local successions, current = schedule({ multiplayer = false, turn = 40, humans = { "mk_fact_france" } })
	eq(#successions, 1)
	eq(successions[1], current)
end)

test("POPE-2 SP: the random replacement roll still happens", function()
	local _, _, draws = schedule({ multiplayer = false, turn = 30, humans = { "mk_fact_france" }, no_next_pope = true })
	eq(draws, 1)
end)

------------------------------------------------ Registration

local REGISTERED = { "Add_Pope_Favour_Listeners", "Add_Player_Priest_Listeners_Pope_College", "Add_Crusade_Event_Listeners",
	"Add_Pope_College_Listeners", "Add_Pope_UI_Listeners", "Add_Pope_UI_MP_Listeners" }

local function registered(multiplayer, original)
	local _, env = machine({ multiplayer = multiplayer, local_faction = "mk_fact_france", original = original })
	local called = {}
	for _, name in ipairs(REGISTERED) do
		env[name] = function() table.insert(called, name) end
	end
	env.Add_Pope_Listeners()
	return called, env
end

test("S-007: the College is required in SP and MP", function()
	for _, multiplayer in ipairs({ false, true }) do
		local _, env = machine({ multiplayer = multiplayer })
		eq(type(env.Open_Sede_Vacante_Pope_College), "function")
		eq(type(env.Seat_Pope_Character), "function")
	end
end)

test("S-007 SP: the listeners are the new original's, the College's included", function()
	local ours = registered(false, false)
	eq(ours, registered(false, true))
	eq(ours, { "Add_Pope_Favour_Listeners", "Add_Player_Priest_Listeners_Pope_College", "Add_Crusade_Event_Listeners",
		"Add_Pope_College_Listeners", "Add_Pope_UI_Listeners" })
end)

test("S-012 MP: favour, priest bundles, crusades, the College and the MP pope UI are registered; the SP pope UI is not", function()
	local called, env = registered(true, false)
	eq(called, { "Add_Pope_Favour_Listeners", "Add_Player_Priest_Listeners_Pope_College", "Add_Crusade_Event_Listeners",
		"Add_Pope_College_Listeners", "Add_Pope_UI_MP_Listeners" })
	-- S-014: upstream's MP-only AUTOMATIC_POPE_SELECTION = true is gone; the conclave runs in MP whatever it holds.
	eq(env.AUTOMATIC_POPE_SELECTION, false)
end)

------------------------------------------------ Succession in MP (POPE-6)

-- S-014: in MP as in SP the Pope's death at turn 10 opens the See, and the College elects his successor at the next round's first
-- human turn start, where the old Pope is killed.
local function succession(m, keys)
	round(m, keys or BOTH)
	m.set_turn(11)
	round(m, keys or BOTH)
end

local function mp_round(local_faction)
	local m, env = machine({ multiplayer = true, local_faction = local_faction })
	listen(m, env)
	succession(m, { "mk_fact_france", "mk_fact_papacy", "mk_fact_england" })
	leader_event(m, "mk_fact_papacy", 737)
	return m, env
end

test("S-007 MP: a Pope's death with two humans gives one succession, one queued kill at a human turn start, and equal logs on two machines", function()
	local a, env = mp_round("mk_fact_france")
	local b = mp_round("mk_fact_england")
	eq_log(only(a, { "turn_start", "spawn_character_into_family_tree", "kill_character" }), {
		{ "turn_start", "mk_fact_france" },
		{ "turn_start", "mk_fact_papacy" },
		{ "turn_start", "mk_fact_england" },
		{ "turn_start", "mk_fact_france" },
		{ "spawn_character_into_family_tree", "mk_fact_papacy", "names_name_2147380346", "", "", "", 67, true, "", "", true,
			"mk_pap_t1_pope", true, false },
		{ "kill_character", "character_cqi:3", false, true },
		{ "turn_start", "mk_fact_papacy" },
		{ "turn_start", "mk_fact_england" },
	})
	eq(env.CURRENT_POPE, 2)
	eq(env.CONCLAVE_VACANCY_TURN, 0)
	local new_pope = {}
	for _, e in ipairs(only(a, { "show_message_event" })) do
		if e[3] == "message_event_text_text_mk_event_pope_new_pope_title" then table.insert(new_pope, e[2]) end
	end
	eq(new_pope, BOTH)
	eq_log(a.log, b.log)
	eq_log(a.draws, b.draws)
end)

test("POPE-6 MP: the old Pope's kill is queued, and the trait waits for the leader event", function()
	local m, env = machine({ multiplayer = true })
	listen(m, env)
	succession(m)
	eq_log(kill_and_trait(m), {
		{ "set_character_immortality", "character_cqi:3", false },
		{ "kill_character", "character_cqi:3", false, true },
	})
	eq(env.POPE_TRAIT_PENDING, true)
end)

test("POPE-6 MP: the trait and hide go to the Papal States' leader event's character, once", function()
	local m, env = machine({ multiplayer = true })
	listen(m, env)
	succession(m)
	local before = #kill_and_trait(m)
	leader_event(m, "mk_fact_portugal", 500)
	leader_event(m, "mk_fact_papacy", 737)
	leader_event(m, "mk_fact_papacy", 738)
	local calls = kill_and_trait(m)
	eq_log({ calls[before + 1], calls[before + 2] }, {
		{ "force_add_trait", "character_cqi:737", "cha_trait_pope", false },
		{ "hide_character", "character_cqi:737", true },
	})
	eq(#calls, before + 2)
end)

test("POPE-6 MP: a leader change of the Papal States with no succession pending gives no trait", function()
	local m, env = machine({ multiplayer = true })
	listen(m, env)
	leader_event(m, "mk_fact_papacy", 737)
	eq_log(kill_and_trait(m), {})
end)

test("S-007: a save with POPE_TRAIT_PENDING, once loaded, gives the trait on the Papal States' leader event", function()
	local m, env = machine({ multiplayer = true, saved = { CURRENT_POPE = 2, LAST_POPE = 10, POPE_TRAIT_PENDING = true } })
	eq(env.POPE_TRAIT_PENDING, true)
	listen(m, env)
	leader_event(m, "mk_fact_papacy", 737)
	eq_log(kill_and_trait(m), {
		{ "force_add_trait", "character_cqi:737", "cha_trait_pope", false },
		{ "hide_character", "character_cqi:737", true },
	})
	eq(env.POPE_TRAIT_PENDING, false)
end)

test("POPE-6 MP: the pending trait survives a save and load", function()
	local m, env = machine({ multiplayer = true })
	listen(m, env)
	succession(m)
	m.save()
	local m2, env2 = machine({ multiplayer = true, saved = m.saved })
	listen(m2, env2)
	leader_event(m2, "mk_fact_papacy", 737)
	eq_log(kill_and_trait(m2), {
		{ "force_add_trait", "character_cqi:737", "cha_trait_pope", false },
		{ "hide_character", "character_cqi:737", true },
	})
end)

test("POPE-6 MP: the trait listener survives the favour system removing the listeners named _Pope (POPE-4)", function()
	local m, env = machine({ multiplayer = true })
	listen(m, env)
	succession(m)
	m.cm:remove_listener("CharacterBecomesFactionLeader_Pope")
	local before = #kill_and_trait(m)
	leader_event(m, "mk_fact_papacy", 737)
	eq(#kill_and_trait(m), before + 2)
end)

test("POPE-6 MP: with no Pope to kill nothing is pending, so a revived Papacy's leader gets no trait", function()
	local world = {
		FACTIONS[1], FACTIONS[2],
		{ name = "mk_fact_papacy", religion = "att_rel_chr_catholic", regions = { "r_rome" } },
		FACTIONS[4],
	}
	local m, env = machine({ multiplayer = true, factions = world })
	listen(m, env)
	succession(m)
	eq(env.POPE_TRAIT_PENDING, false)
	leader_event(m, "mk_fact_papacy", 737)
	eq_log(kill_and_trait(m), {})
end)

test("POPE-6 MP: a save from before this fix loads with nothing pending", function()
	local _, env = machine({ multiplayer = true, saved = { CURRENT_POPE = 1, LAST_POPE = 0 } })
	eq(env.POPE_TRAIT_PENDING, false)
end)

test("S-007 MP: the Curia's candidate takes his regnal number as in SP, also in a save from before regnal numbers", function()
	local function name(multiplayer)
		local m, env = machine({ multiplayer = multiplayer, local_faction = "mk_fact_france",
			factions = multiplayer and FACTIONS or SP_FACTIONS, saved = { CURRENT_POPE = 8, LAST_POPE = 0 } })
		listen(m, env)
		env.CURRENT_POPE = 9
		env.Pope_Changeover_Automatic()
		return spawned_name(m)
	end
	eq(name(true), "names_name_2147380386")
	eq(name(true), name(false))
end)

------------------------------------------------ SP against the new original/

local function sp_death(original)
	local m, env = machine({ multiplayer = false, local_faction = "mk_fact_france", factions = SP_FACTIONS,
		original = original })
	listen(m, env)
	round(m, { "mk_fact_france", "mk_fact_papacy", "mk_fact_england" })
	return m, env
end

test("S-007 SP: a Pope's death opens the conclave as in the new original", function()
	local base = sp_death(true)
	local ours, env = sp_death(false)
	eq(env.CONCLAVE_VACANCY_TURN, 10)
	eq(env.CURRENT_POPE, 2)
	eq_log(only(ours, { "spawn_character_into_family_tree", "kill_character" }), {})
	eq_log(ours.log, base.log)
	eq_log(ours.draws, base.draws)
end)

local function sp_seat(original)
	local m, env = machine({ multiplayer = false, local_faction = "mk_fact_france", factions = SP_FACTIONS,
		original = original })
	listen(m, env)
	env.Pope_Changeover("names_name_2147380346", 67, "mk_fact_papacy")
	leader_event(m, "mk_fact_papacy", 737)
	return m, env
end

test("S-007 SP: the elected Pope is seated as in the new original: the kill is unqueued and the trait goes to the leader read back", function()
	local base = sp_seat(true)
	local ours, env = sp_seat(false)
	eq_log(kill_and_trait(ours), {
		{ "set_character_immortality", "character_cqi:3", false },
		{ "kill_character", "character_cqi:3", false, false },
		{ "force_add_trait", "character_cqi:3", "cha_trait_pope", false },
		{ "hide_character", "character_cqi:3", true },
	})
	eq(env.POPE_TRAIT_PENDING, false)
	eq_log(ours.log, base.log)
	eq_log(ours.draws, base.draws)
end)

-- With our pope UI file (rebased in S-010) the College's conclave panel calls must not fail.
local function sp_conclave()
	local m, env = machine({ multiplayer = false, local_faction = "mk_fact_france", factions = SP_FACTIONS, real_ui = true })
	listen(m, env)
	round(m, { "mk_fact_france", "mk_fact_papacy", "mk_fact_england" })
	local vacancy = env.CONCLAVE_VACANCY_TURN
	m.set_turn(11)
	round(m, { "mk_fact_france", "mk_fact_papacy", "mk_fact_england" })
	return m, env, vacancy
end

test("S-007 SP: with our pope UI file, the round after a Pope's death elects and seats his successor, and the See is filled", function()
	local m, env, vacancy = sp_conclave()
	eq(vacancy, 10)
	eq(env.CONCLAVE_VACANCY_TURN, 0)
	eq(env.Is_Sede_Vacante_Pope_College(), false)
	eq(#only(m, { "spawn_character_into_family_tree" }), 1)
	eq_log(kill_and_trait(m), {
		{ "set_character_immortality", "character_cqi:3", false },
		{ "kill_character", "character_cqi:3", false, false },
		{ "force_add_trait", "character_cqi:3", "cha_trait_pope", false },
		{ "hide_character", "character_cqi:3", true },
	})
end)

test("S-010: the Pope button shows for a Catholic player in SP, as in the new original/, and since S-013 in MP too", function()
	local function shown_with(opts)
		local _, env = machine(opts)
		local shown = {}
		local button = { SetVisible = function(_, v) table.insert(shown, v) end, Visible = function() return false end }
		env.PAPAL_FAVOUR_SYSTEM_ACTIVE = true
		env.UIComponent = function() return button end
		env.cm.ui_root = function() return { Find = function(_, name) if name == "button_pope" then return {} end end } end
		env.Pope_Button_Check()
		return shown
	end
	local sp = { multiplayer = false, local_faction = "mk_fact_france", factions = SP_FACTIONS, real_ui = true }
	eq(shown_with(sp), { true })
	sp.original = true
	eq(shown_with(sp), { true })
	eq(shown_with({ multiplayer = true, local_faction = "mk_fact_france", real_ui = true }), { true })
end)
