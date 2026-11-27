-- S-011: the Rome dilemmas in MP (mechanics_pope_favour.lua, 1212 25.11.26). A human Catholic who wins a siege at Rome is asked at its next
-- turn start, as in SP: depose the Pope or raise its own (conquest), or, with no Pope, leave the See empty or restore the Papacy. 1212's
-- MP dilemma (spare or depose) is still answered from older saves. In MP the hand-over (Return_Rome_Pope -> Rome_Returned_Pope) runs at the
-- next human turn start from saved state, not on the 0.5 s timer (T1/S1); a destroyed Papal States come back with militia first and the
-- hand-over runs in the create_force callback; the kill is queued (K1). SP follows the new original/.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local CATHOLIC = "att_rel_chr_catholic"
local FRANCE, ENGLAND, SICILY, PAPACY = "mk_fact_france", "mk_fact_england", "mk_fact_sicily", "mk_fact_papacy"
local ROME = "att_reg_italia_roma"
local ROUND = { FRANCE, ENGLAND, SICILY, PAPACY }
local CONQUEST = "mk_dilemma_rome_conquered_catholic"
local RESTORE = "mk_dilemma_rome_restore_papacy"
local MP_DILEMMA = "mk_dilemma_rome_attacked_christian"
local RETURN_TRIGGER = "mk1212_rome_returned"
local POPE_NAME = "names_name_honorius"

-- Cardinals' homes no faction in the test world holds.
local MISSING_REGIONS = { "att_reg_gallaecia_bracara", "att_reg_italia_fiorentia", "att_reg_liguria_segusio", "att_reg_liguria_genua",
	"att_reg_liguria_mediolanum", "att_reg_venetia_ravenna", "att_reg_venetia_verona" }

-- A fresh world per machine (the mock reads it live). France's army stands outside Rome; England is human unless one_human.
local function world(opts)
	return {
		{ name = FRANCE, human = true, religion = CATHOLIC, leader_cqi = 1, regions = { "att_reg_gallia_lutetia" }, wars = { PAPACY },
			positions = { att_reg_gallia_lutetia = { 10, 10 } }, character_details = { { cqi = 11, x = 101, y = 100, army = true } } },
		{ name = ENGLAND, human = opts.one_human ~= true, religion = CATHOLIC, leader_cqi = 2, regions = { "att_reg_britannia_inferior_lindum" },
			positions = { att_reg_britannia_inferior_lindum = { 5, 40 } } },
		{ name = SICILY, religion = CATHOLIC, leader_cqi = 4, regions = { "att_reg_italia_neapolis" },
			positions = { att_reg_italia_neapolis = { 110, 90 } } },
		{ name = PAPACY, religion = CATHOLIC, leader_cqi = 3, leader_forename = POPE_NAME, regions = { ROME },
			positions = { [ROME] = { 100, 100 } } },
	}
end

local function papacy(s) return s.world[4] end

-- Rome passes to France (an occupation) and the Papal States fall with their Pope.
local function fall(s)
	s.m.set_region_owner(ROME, FRANCE)
	papacy(s).leader_cqi = nil
end

-- One machine with mechanics_pope.lua (the College, the favour file and the succession); crusades and the pope UI are not loaded.
-- fast: this machine's timers fire after every event; otherwise only at the very end. original: 1212's files only.
-- rome: "sicily" gives Rome to Sicily and leaves the Papal States destroyed first; fallen: Rome is France's already.
-- setup(env): before the listeners, as a save's values would be. saved: a save's values, loaded first.
local function machine(opts)
	local factions = world(opts)
	local m = Mock.new({ multiplayer = opts.multiplayer, local_faction = opts.local_faction, turn = opts.turn or 5, seed = opts.seed,
		factions = factions, missing_regions = MISSING_REGIONS, queue_forces = true, live_transfers = true })
	m.cm.make_region_visible_in_shroud = function() end
	m.cm.ui_root = function() return { Find = function() return nil end } end
	-- Peace ends the war, so the favour turn start no longer excommunicates France for it.
	m.cm.force_make_peace = function(_, a, b)
		table.insert(m.log, { "force_make_peace", a, b })
		m.set_war(a, b, false)
	end
	local modules = {
		["mechanics/pope/mechanics_pope_crusades"] = function() end,
		["mechanics/pope/mechanics_pope_ui"] = function(env)
			env.Open_Conclave_Panel_Pope_UI = function() return false end
			env.Remove_Conclave_Panel_Pope_UI = function() end
		end,
	}
	local paths = { "common/mk1212_common.lua", "mechanics/decisions/mechanics_decisions.lua", "mechanics/pope/mechanics_pope.lua" }
	if not opts.original then table.insert(paths, 2, "common/mk1212_mp_choice.lua") end
	local env = Scenario.load(m, paths, { modules = modules, original = opts.original })
	env.highlight_component = function() end
	env.Increase_Character_Nickname_Stat = function() end
	env.FACTIONS_DFN_LEVEL = {}
	local s = { m = m, env = env, world = factions, fast = opts.fast }
	if opts.rome == "sicily" then
		m.set_region_owner(ROME, SICILY)
		papacy(s).leader_cqi = nil
	end
	if opts.fallen then fall(s) end
	if opts.saved then
		for k, v in pairs(opts.saved) do m.saved[k] = v end
		m.load()
	end
	if opts.setup then opts.setup(env) end
	env.Add_Crusade_Event_Listeners = function() end
	env.Add_Pope_UI_Listeners = function() end
	env.Add_Pope_UI_MP_Listeners = function() end
	env.Add_Pope_Listeners()
	for i = #m.log, 1, -1 do m.log[i] = nil end
	s.draws_start = #m.draws
	return s
end

local function tick(s)
	if s.fast then s.m.run_timers() end
end

-- The militia the script asked for appear (ScriptedForceCreated): the Papal States live again, led by the militia's general.
local function militia(s)
	if #s.m.queued_forces == 0 then return end
	papacy(s).forces = { { cqi = 900, x = 100, y = 100 } }
	papacy(s).leader_cqi = 900
	papacy(s).leader_forename = "names_name_militia"
	table.insert(s.m.log, { "militia_lands" })
	s.m.create_queued_forces()
	tick(s)
end

-- A force the turn start asked for appears in that turn, unless s.hold_militia.
local function turn_start(s, key)
	local f = s.m.cm:model():world():faction_by_key(key)
	table.insert(s.m.log, { "turn_start", key })
	s.m.fire("FactionTurnStart", { faction = function() return f end })
	tick(s)
	if not s.hold_militia then militia(s) end
end

local function round(s, turn, from)
	s.m.set_turn(turn)
	local started = from == nil
	for _, key in ipairs(ROUND) do
		if started or key == from then
			started = true
			turn_start(s, key)
		end
	end
end

-- France's army at Rome wins the siege and takes the decision (Occupy, Loot or Sack).
local function siege(s, decision)
	local general = s.m.cm:model():character_for_command_queue_index(11)
	table.insert(s.m.log, { "siege", decision })
	s.m.fire("CharacterPerformsOccupationDecision" .. decision, { character = function() return general end })
	tick(s)
end

local function answer(s, dilemma, choice)
	local france = s.m.cm:model():world():faction_by_key(FRANCE)
	table.insert(s.m.log, { "answer", dilemma, choice })
	s.m.fire("DilemmaChoiceMadeEvent", {
		dilemma = function() return dilemma end,
		faction = function() return france end,
		choice = function() return choice end,
	})
	if not s.hold_militia then militia(s) end
	tick(s)
end

local function finish(s)
	s.m.run_timers()
	return s
end

-- Turn 5: France takes Rome (it falls) and the round goes on. Turn 6: France is asked at its turn start and answers, and the round goes
-- on. Turn 7: a full round.
local function conquest(opts, choice)
	local s = machine(opts)
	turn_start(s, FRANCE)
	siege(s, "Occupy")
	fall(s)
	round(s, 5, ENGLAND)
	s.m.set_turn(6)
	turn_start(s, FRANCE)
	answer(s, CONQUEST, choice)
	round(s, 6, ENGLAND)
	round(s, 7)
	return finish(s)
end

-- A save from before S-011: 1212's MP dilemma was put to France when it took Rome, which has fallen; France is excommunicated. France
-- answers it in turn 5 (0: spare him).
local function old_save_setup(env)
	env.ROME_POPE_NAME = POPE_NAME
	env.ROME_POPE_AGE = 60
	env.FACTION_EXCOMMUNICATED[FRANCE] = true
	env.FACTION_POPE_FAVOUR[FRANCE] = 0
end

local function spare(opts)
	opts.fallen = true
	opts.setup = old_save_setup
	local s = machine(opts)
	turn_start(s, FRANCE)
	answer(s, MP_DILEMMA, 0)
	round(s, 5, ENGLAND)
	round(s, 6)
	return finish(s)
end

-- The Pope was deposed and Rome went to Sicily; the Papal States are gone. France takes Rome in turn 5 and, asked in turn 6, restores
-- the Papacy (1) or leaves the See empty (0).
local function restore(opts, choice)
	opts.rome = "sicily"
	opts.setup = function(env)
		env.POPE_DEPOSED = true
		env.PAPAL_FAVOUR_SYSTEM_ACTIVE = false
		env.PAPAL_STATES_DEAD = true
	end
	local s = machine(opts)
	turn_start(s, FRANCE)
	siege(s, "Occupy")
	s.m.set_region_owner(ROME, FRANCE)
	round(s, 5, ENGLAND)
	s.m.set_turn(6)
	turn_start(s, FRANCE)
	answer(s, RESTORE, choice == nil and 1 or choice)
	round(s, 6, ENGLAND)
	round(s, 7)
	return finish(s)
end

local function index_of(log, pred, from)
	for i = from or 1, #log do
		if pred(log[i]) then return i end
	end
end

local function marker(log, kind, key, nth)
	local seen = 0
	return index_of(log, function(e)
		if e[1] == kind and e[2] == key then
			seen = seen + 1
			return seen == nth
		end
	end)
end

local function count(log, pred)
	local n = 0
	for _, e in ipairs(log) do
		if pred(e) then n = n + 1 end
	end
	return n
end

local function is_transfer(e) return e[1] == "transfer_region_to_faction" and e[2] == ROME and e[3] == PAPACY end
local function is_peace(e) return e[1] == "force_make_peace" and e[2] == FRANCE and e[3] == PAPACY end
local function is_lift(e) return e[1] == "remove_effect_bundle" and e[2] == "mk_bundle_pope_excommunication" and e[3] == FRANCE end
local function is_kill(e) return e[1] == "kill_character" end
local function is_militia_call(e) return e[1] == "create_force" and e[2] == PAPACY end
local function is_rome_timer(e) return e[1] == "add_time_trigger" and e[2] == RETURN_TRIGGER end

-- After the answer (or from the start, for a reloaded machine), each effect happens once: after the resolving human's turn start and
-- before the next turn start.
local function resolved_in(log, resolving, effects)
	local since = index_of(log, function(e) return e[1] == "answer" end) or 0
	local from = resolving
	local to = index_of(log, function(e) return e[1] == "turn_start" end, from + 1) or (#log + 1)
	for name, pred in pairs(effects) do
		local n, at = 0, nil
		for i = since + 1, #log do
			if pred(log[i]) then
				n = n + 1
				at = at or i
			end
		end
		eq(n, 1, name .. " happens once")
		ok(at and at > from and at < to, name .. " happens at the resolving human turn start (at " .. tostring(at) .. ", turn start at "
			.. tostring(from) .. ", next at " .. tostring(to) .. ")")
	end
end

local function two_machines(play)
	local host = play({ multiplayer = true, local_faction = FRANCE, fast = true })
	local client = play({ multiplayer = true, local_faction = ENGLAND, fast = false })
	eq_log(client.m.log, host.m.log)
	eq_log(client.m.draws, host.m.draws)
	return host, client
end

------------------------------------------------------------------------ The siege and the dilemma

test("MP: a siege won at Rome asks the conquest dilemma at the winner's next turn start, as in SP, on both machines", function()
	local host = two_machines(function(opts) return conquest(opts, 1) end)
	local log = host.m.log
	eq(count(log, function(e) return e[1] == "trigger_dilemma" end), 1)
	local asked = index_of(log, function(e) return e[1] == "trigger_dilemma" end)
	eq(log[asked], { "trigger_dilemma", FRANCE, CONQUEST })
	ok(asked > marker(log, "turn_start", FRANCE, 2) and asked < marker(log, "answer", CONQUEST, 1), "asked at France's turn 6 start")
	eq(count(log, function(e) return e[1] == "trigger_dilemma" and e[3] == MP_DILEMMA end), 0)
end)

test("MP: subjugating Rome's owner after the siege notes the dilemma for the human whose army is at Rome, not the local faction", function()
	local function play(opts)
		local s = machine(opts)
		s.m.set_turn(5)
		turn_start(s, FRANCE)
		local france = s.m.cm:model():world():faction_by_key(FRANCE)
		local papal = s.m.cm:model():world():faction_by_key(PAPACY)
		s.m.fire("FactionSubjugatesOtherFaction", { faction = function() return france end, other_faction = function() return papal end })
		round(s, 5, ENGLAND)
		round(s, 6)
		s.pending = s.env.ROME_PENDING_FACTION
		return finish(s)
	end
	local host, client = two_machines(play)
	eq(host.pending, FRANCE)
	eq(count(host.m.log, function(e) return e[1] == "trigger_dilemma" and e[2] == FRANCE and e[3] == CONQUEST end), 1)
end)

------------------------------------------------------------------------ The four choices

test("MP: install: militia, peace, the lifted excommunication, Rome's transfer and the old Pope's queued kill at England's turn start", function()
	local host = two_machines(function(opts) return conquest(opts, 1) end)
	local log = host.m.log
	resolved_in(log, marker(log, "turn_start", ENGLAND, 2), {
		militia = is_militia_call, peace = is_peace, lift = is_lift, transfer = is_transfer, kill = is_kill })
	eq(log[index_of(log, is_kill)], { "kill_character", "character_cqi:900", false, true })
	eq(count(log, is_rome_timer), 0)
	eq(host.env.POPE_CONTROLLING_FACTION, FRANCE)
	eq(host.env.FACTION_EXCOMMUNICATED[FRANCE], false)
	eq(host.env.ROME_RETURN_FACTION, "")
end)

test("MP: spare (1212's MP dilemma from an older save): the same hand-over at the next human turn start, and the spared Pope seated", function()
	local host = two_machines(spare)
	local log = host.m.log
	resolved_in(log, marker(log, "turn_start", ENGLAND, 1), {
		militia = is_militia_call, peace = is_peace, lift = is_lift, transfer = is_transfer, kill = is_kill })
	local seat = index_of(log, function(e) return e[1] == "spawn_character_into_family_tree" end)
	eq(log[seat][3], POPE_NAME)
	eq(host.env.FACTION_POPE_FAVOUR[FRANCE], 10)
	eq(count(log, is_rome_timer), 0)
end)

-- S-014: as in SP, the restored Papacy's See falls vacant at the hand-over, and the College elects its Pope at the next round's first
-- human turn start, where the queued kill comes.
test("MP: restore: the Papacy comes back and Rome goes to it at the next human turn start, and the College elects its Pope the round after", function()
	local host = two_machines(function(opts) return restore(opts) end)
	local log = host.m.log
	eq(count(log, function(e) return e[1] == "trigger_dilemma" and e[2] == FRANCE and e[3] == RESTORE end), 1)
	resolved_in(log, marker(log, "turn_start", ENGLAND, 2), {
		militia = is_militia_call, peace = is_peace, transfer = is_transfer })
	resolved_in(log, marker(log, "turn_start", FRANCE, 3), { kill = is_kill })
	eq(count(log, function(e) return e[1] == "kill_character" and e[4] == true end), 1)
	eq(host.env.CONCLAVE_VACANCY_TURN, 0)
	eq(host.env.PAPAL_FAVOUR_SYSTEM_ACTIVE, true)
	eq(host.env.POPE_DEPOSED, false)
	eq(count(log, is_rome_timer), 0)
end)

test("MP: depose: the papal system ends at the answer, alike on both machines, and nothing is handed over", function()
	local host = two_machines(function(opts) return conquest(opts, 0) end)
	local log = host.m.log
	eq(host.env.POPE_DEPOSED, true)
	eq(host.env.PAPAL_FAVOUR_SYSTEM_ACTIVE, false)
	for name, pred in pairs({ militia = is_militia_call, transfer = is_transfer, kill = is_kill, timer = is_rome_timer }) do
		eq(count(log, pred), 0, name)
	end
end)

test("MP: leave the See empty: nothing is handed over", function()
	local host = two_machines(function(opts) return restore(opts, 0) end)
	for name, pred in pairs({ militia = is_militia_call, transfer = is_transfer, kill = is_kill }) do
		eq(count(host.m.log, pred), 0, name)
	end
	eq(host.env.POPE_DEPOSED, true)
end)

test("MP: with one human the hand-over waits for that human's next turn start", function()
	local host = two_machines(function(opts) opts.one_human = true return conquest(opts, 1) end)
	local log = host.m.log
	resolved_in(log, marker(log, "turn_start", FRANCE, 3), {
		militia = is_militia_call, peace = is_peace, lift = is_lift, transfer = is_transfer, kill = is_kill })
end)

test("MP: while the hand-over waits, the Pope's succession and the College hold off", function()
	local s = machine({ multiplayer = true, local_faction = FRANCE })
	turn_start(s, FRANCE)
	siege(s, "Occupy")
	fall(s)
	round(s, 5, ENGLAND)
	s.m.set_turn(6)
	turn_start(s, FRANCE)
	answer(s, CONQUEST, 1)
	eq(s.env.Rome_Dilemma_Pending_Pope(), true)
	eq(s.env.ROME_RETURN_FACTION, FRANCE)
	s.hold_militia = true
	turn_start(s, ENGLAND)
	eq(s.env.Rome_Dilemma_Pending_Pope(), true, "still waiting for the militia")
	militia(s)
	eq(s.env.Rome_Dilemma_Pending_Pope(), false)
end)

test("MP: if the militia never appear, the hand-over runs once at the following human turn start, as SP's timer would run it", function()
	local function play(opts)
		local s = machine(opts)
		turn_start(s, FRANCE)
		siege(s, "Occupy")
		fall(s)
		round(s, 5, ENGLAND)
		s.m.set_turn(6)
		turn_start(s, FRANCE)
		answer(s, CONQUEST, 1)
		s.hold_militia = true
		round(s, 6, ENGLAND)
		round(s, 7)
		s.waiting = s.env.Rome_Dilemma_Pending_Pope()
		s.hold_militia = false
		militia(s)
		round(s, 8)
		return finish(s)
	end
	local host = two_machines(play)
	local log = host.m.log
	resolved_in(log, marker(log, "turn_start", FRANCE, 3), { lift = is_lift, transfer = is_transfer })
	eq(count(log, is_militia_call), 1, "the militia are called once")
	eq(host.waiting, false)
end)

test("MP: a Papal States that survived (Rome looted) get the hand-over straight away at the next human turn start, with no militia", function()
	local function play(opts)
		local s = machine(opts)
		turn_start(s, FRANCE)
		s.m.set_turn(5)
		siege(s, "Loot")
		round(s, 5, ENGLAND)
		s.m.set_turn(6)
		turn_start(s, FRANCE)
		answer(s, CONQUEST, 1)
		round(s, 6, ENGLAND)
		round(s, 7)
		return finish(s)
	end
	local host = two_machines(play)
	local log = host.m.log
	resolved_in(log, marker(log, "turn_start", ENGLAND, 2), { peace = is_peace, lift = is_lift, kill = is_kill })
	eq(log[index_of(log, is_kill)], { "kill_character", "character_cqi:3", false, true })
	eq(count(log, is_militia_call), 0)
	eq(count(log, is_transfer), 0, "Rome stayed the Papal States'")
end)

------------------------------------------------------------------------ Save and load (S1)

local function effects_count(log)
	return {
		militia = count(log, is_militia_call), peace = count(log, is_peace), lift = count(log, is_lift),
		transfer = count(log, is_transfer), kill = count(log, is_kill),
	}
end

-- The continuous machine runs conquest(); the other saves at cut (after the answer, or after England's turn start) and a fresh machine
-- loads it, in the same world, with the model RNG where it was, and plays on.
local function reload_at(cut)
	local function head(s)
		turn_start(s, FRANCE)
		s.m.set_turn(5)
		siege(s, "Occupy")
		fall(s)
		round(s, 5, ENGLAND)
		s.m.set_turn(6)
		turn_start(s, FRANCE)
		answer(s, CONQUEST, 1)
		if cut == "militia" then turn_start(s, ENGLAND) end
	end
	local function tail(s)
		round(s, 6, cut == "militia" and SICILY or ENGLAND)
		round(s, 7)
		round(s, 8)
		return finish(s)
	end

	local continuous = machine({ multiplayer = true, local_faction = FRANCE })
	head(continuous)
	local log_cut, draws_cut = #continuous.m.log, #continuous.m.draws
	tail(continuous)

	-- Saved before the militia's ScriptedForceCreated reached the script.
	local first = machine({ multiplayer = true, local_faction = ENGLAND })
	first.hold_militia = true
	head(first)
	first.m.save()
	local saved = {}
	for k, v in pairs(first.m.saved) do saved[k] = v end
	local loaded = machine({ multiplayer = true, local_faction = ENGLAND, turn = 6, fallen = true, saved = saved, seed = first.m.rng_state() })
	if cut == "militia" then
		-- The militia appeared before the save; the create_force callback is not part of a save.
		papacy(loaded).forces = { { cqi = 900, x = 100, y = 100 } }
		papacy(loaded).leader_cqi = 900
		papacy(loaded).leader_forename = "names_name_militia"
	end
	tail(loaded)
	return continuous, log_cut, draws_cut, loaded
end

test("MP: a save between the choice and the resolution resolves once after loading, as on a machine that kept running", function()
	local continuous, log_cut, draws_cut, loaded = reload_at("answer")
	local after = {}
	for i = log_cut + 1, #continuous.m.log do table.insert(after, continuous.m.log[i]) end
	eq_log(loaded.m.log, after)
	local draws_after = {}
	for i = draws_cut + 1, #continuous.m.draws do table.insert(draws_after, continuous.m.draws[i]) end
	local loaded_draws = {}
	for i = loaded.draws_start + 1, #loaded.m.draws do table.insert(loaded_draws, loaded.m.draws[i]) end
	eq_log(loaded_draws, draws_after)
	eq(effects_count(loaded.m.log), { militia = 1, peace = 1, lift = 1, transfer = 1, kill = 1 })
end)

test("MP: a save after the militia were called, loaded once they stand in Rome, resolves once at the next human turn start", function()
	local _, _, _, loaded = reload_at("militia")
	local log = loaded.m.log
	eq(effects_count(log), { militia = 0, peace = 1, lift = 1, transfer = 1, kill = 1 })
	resolved_in(log, marker(log, "turn_start", FRANCE, 1), { peace = is_peace, lift = is_lift, transfer = is_transfer, kill = is_kill })
end)

------------------------------------------------------------------------ 1212's own code in MP, and SP

test("original/ in MP: the hand-over lands wherever each machine's 0.5 s timer fires (T1, what S-011 removes)", function()
	local host = spare({ multiplayer = true, local_faction = FRANCE, fast = true, original = true })
	local client = spare({ multiplayer = true, local_faction = ENGLAND, fast = false, original = true })
	ok(not pcall(eq_log, client.m.log, host.m.log), "original/ no longer differs between early and late timers")
	ok(count(host.m.log, is_rome_timer) > 0, "original/ no longer uses the timer")
end)

local function sp_equal(play)
	local ours = play({ multiplayer = false, local_faction = FRANCE, fast = true, one_human = true })
	local theirs = play({ multiplayer = false, local_faction = FRANCE, fast = true, one_human = true, original = true })
	eq_log(ours.m.log, theirs.m.log)
	eq_log(ours.m.draws, theirs.m.draws)
	return ours
end

test("SP: installing our own Pope follows the new original/, on the timer", function()
	local ours = sp_equal(function(opts) return conquest(opts, 1) end)
	ok(count(ours.m.log, is_rome_timer) == 1, "SP keeps the timer")
	eq(count(ours.m.log, is_transfer), 1)
end)

test("SP: deposing the Pope follows the new original/", function()
	sp_equal(function(opts) return conquest(opts, 0) end)
end)

test("SP: restoring the Papacy follows the new original/", function()
	local ours = sp_equal(function(opts) return restore(opts) end)
	eq(count(ours.m.log, is_transfer), 1)
end)
