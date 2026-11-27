-- MP desync tracer (src-tracer/campaigns/main_attila/mk1212_mp_tracer.lua).
-- It must be strictly passive (never change game state or draw RNG) and must never raise.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local USED_MODS = 'mod "!!1212ad_mp_desync_fixes.pack";\nmod "1-1212scripts.pack";\n'

local WORLD = {
	turn = 47, multiplayer = true, difficulty = 1, local_faction = "mk_fact_latinempire", seed = 9,
	factions = {
		{ name = "mk_fact_latinempire", human = true, treasury = 2000, characters = 4,
			regions = { "att_reg_thracia_constantinopolis" }, forces = { { cqi = 101, x = 10, y = 20, units = 12 } } },
		{ name = "mk_fact_seljuks", human = true, treasury = 3000, characters = 5, regions = { "att_reg_cappadocia_mazaca" } },
		{ name = "mk_fact_vassal", treasury = 500, characters = 2,
			regions = { "att_reg_asia_ephesus" }, forces = { { cqi = 202, x = 30, y = 40, units = 8 } } },
	},
}

local function copy(t)
	if type(t) ~= "table" then return t end
	local out = {}
	for k, v in pairs(t) do out[k] = copy(v) end
	return out
end

-- One machine running the tracer. Returns mock, env, written files.
local function machine(overrides)
	local opts = copy(WORLD)
	for k, v in pairs(overrides or {}) do opts[k] = v end
	opts.session = false -- real boot order: the tracer loads before NewSession
	local m = Mock.new(opts)
	local written = {}
	local env = Scenario.load(m, { "mk1212_mp_tracer.lua" }, {
		files = { ["used_mods.txt"] = USED_MODS },
		written = written,
		registry = { SBOOL_Hardcoded_Limits_Modified = true },
	})
	m.new_session()
	m.first_tick()
	return m, env, written
end

local function trace_text(written)
	for path, text in pairs(written) do
		if path:find("MK1212_mptrace_[^/]*%.log$") then return text, path end
	end
	return nil
end

local function lines_of(text, kind)
	local out = {}
	for line in (text or ""):gmatch("[^\n]+") do
		local fields = {}
		for f in (line .. "\t"):gmatch("([^\t]*)\t") do table.insert(fields, f) end
		if kind == nil or fields[3] == kind then table.insert(out, fields) end
	end
	return out
end

local function fire_turn(m, faction_key)
	local faction = m.cm:model():world():faction_by_key(faction_key)
	local ctx = { faction = function() return faction end }
	m.fire("FactionTurnStart", ctx)
	m.fire("FactionTurnEnd", ctx)
end

local function non_io(log)
	local out = {}
	for _, e in ipairs(log) do
		if e[1] ~= "io.open" then table.insert(out, e) end
	end
	return out
end

test("writes the trace to a file named after the local faction", function()
	local m, env, written = machine()
	fire_turn(m, "mk_fact_vassal")
	local text, path = trace_text(written)
	ok(text, "no trace file written")
	ok(path:find("mk_fact_latinempire", 1, true), path)
end)

test("header records local faction, MP flag, difficulty, slots patch and the pack list", function()
	local m, env, written = machine()
	fire_turn(m, "mk_fact_vassal")
	local text = trace_text(written)
	local header = {}
	for _, f in ipairs(lines_of(text, "H")) do header[f[4]] = f[5] end
	eq(header.local_faction, "mk_fact_latinempire")
	eq(header.multiplayer, "true")
	eq(header.difficulty, "1")
	eq(header.slots_patch, "true")
	local mods = lines_of(text, "MOD")
	eq(#mods, 2)
	eq(mods[1][4], 'mod "!!1212ad_mp_desync_fixes.pack";')
end)

test("is passive: game commands and RNG draws are the same with or without the tracer", function()
	local function run(with_tracer)
		local world = copy(WORLD)
		table.insert(world.factions, { name = "mk_fact_goldenhorde" })
		local m = Mock.new(world)
		m.session_started = false
		local paths = { "mongols/mongol_lists.lua", "mongols/mongol_invasion.lua" }
		if with_tracer then table.insert(paths, 1, "mk1212_mp_tracer.lua") end
		local env = Scenario.load(m, paths, { files = { ["used_mods.txt"] = USED_MODS } })
		env.ApplyMongolInvasionBundle = function() end
		m.new_session()
		m.first_tick()
		for i = 1, 3 do
			env.SpawnMongolArmyInZone(env.JOCHI_KEY, "u", "reg", env.GOLDEN_HORDE_SPAWN_ZONE)
		end
		fire_turn(m, "mk_fact_vassal")
		return m
	end
	local plain, traced = run(false), run(true)
	eq_log(non_io(traced.log), non_io(plain.log))
	eq_log(traced.draws, plain.draws)
end)

test("logs wrapped state commands and still forwards them to the game", function()
	local m, env, written = machine()
	m.cm:treasury_mod("mk_fact_vassal", 250)
	fire_turn(m, "mk_fact_vassal")
	eq_log(non_io(m.log), { { "treasury_mod", "mk_fact_vassal", 250 } })
	local cmds = lines_of(trace_text(written), "C")
	eq(cmds[1][4], "treasury_mod")
	eq(cmds[1][5], "mk_fact_vassal,250")
end)

test("logs random_number calls with their result", function()
	local m, env, written = machine()
	local v = m.cm:random_number(10, 1)
	fire_turn(m, "mk_fact_vassal")
	local r = lines_of(trace_text(written), "R")
	eq(r[1][4], "10,1")
	eq(r[1][5], tostring(v))
end)

test("logs model events with the acting faction and turn", function()
	local m, env, written = machine()
	fire_turn(m, "mk_fact_vassal")
	local events = lines_of(trace_text(written), "E")
	eq(events[1][1], "47")
	eq(events[1][4], "FactionTurnStart")
	ok(events[1][5]:find("faction=mk_fact_vassal", 1, true), events[1][5])
end)

test("tags UI events as local-only", function()
	local m, env, written = machine()
	m.fire("ComponentLClickUp", { string = "button_end_turn" })
	fire_turn(m, "mk_fact_vassal")
	local locals = lines_of(trace_text(written), "L")
	eq(locals[1][4], "ComponentLClickUp")
	ok(locals[1][5]:find("string=button_end_turn", 1, true))
end)

test("snapshot hashes match across machines with different local factions", function()
	local function hashes(local_faction)
		local m, env, written = machine({ local_faction = local_faction })
		fire_turn(m, "mk_fact_vassal")
		local out = {}
		for _, f in ipairs(lines_of(trace_text(written), "X")) do table.insert(out, { f[4], f[5], f[6] }) end
		return out
	end
	local host, client = hashes("mk_fact_latinempire"), hashes("mk_fact_seljuks")
	ok(#host > 0, "no snapshot hashes")
	eq_log(client, host)
end)

test("snapshot hashes change when game state differs", function()
	local function first_hash(treasury)
		local w = copy(WORLD)
		w.factions[3].treasury = treasury
		local m = Mock.new(w)
		m.session_started = false
		local written = {}
		Scenario.load(m, { "mk1212_mp_tracer.lua" }, { files = { ["used_mods.txt"] = USED_MODS }, written = written })
		m.new_session()
		m.first_tick()
		fire_turn(m, "mk_fact_vassal")
		return lines_of(trace_text(written), "X")[1][6]
	end
	ok(first_hash(500) ~= first_hash(501), "hash ignores treasury")
end)

test("writes a full world snapshot once per turn", function()
	local m, env, written = machine()
	fire_turn(m, "mk_fact_latinempire")
	fire_turn(m, "mk_fact_vassal")
	local snaps = lines_of(trace_text(written), "S")
	local factions = {}
	for _, f in ipairs(snaps) do if f[4] == "faction" then table.insert(factions, f[5]) end end
	eq(factions, { "mk_fact_latinempire", "mk_fact_seljuks", "mk_fact_vassal" })
end)

test("tracer errors never reach the game", function()
	local m, env, written = machine()
	m.fire("FactionTurnStart", { faction = function() error("broken context") end })
	fire_turn(m, "mk_fact_vassal")
	ok(#lines_of(trace_text(written), "ERR") > 0, "error not recorded")
end)

test("does nothing when disabled", function()
	local m = Mock.new(copy(WORLD))
	local written = {}
	local env = Scenario.load(m, {}, { files = { ["used_mods.txt"] = USED_MODS }, written = written })
	env.MK1212_MP_TRACER_DISABLED = true
	Scenario.run(env, "mk1212_mp_tracer.lua")
	m.new_session()
	m.first_tick()
	fire_turn(m, "mk_fact_vassal")
	eq(trace_text(written), nil)
end)

-- Review follow-ups -------------------------------------------------------------------------

-- Real boot order: the tracer loads before NewSession, other scripts load after it.
local function booted_machine(world, opts)
	local m = Mock.new(world or copy(WORLD))
	m.session_started = false
	local written = {}
	local load_opts = { files = { ["used_mods.txt"] = USED_MODS }, written = written, registry = { SBOOL_Hardcoded_Limits_Modified = false } }
	for k, v in pairs(opts or {}) do load_opts[k] = v end
	local env = Scenario.load(m, { "mk1212_mp_tracer.lua" }, load_opts)
	m.new_session()
	m.first_tick()
	return m, env, written
end

test("engine commands are wrapped once the session exists (real boot order)", function()
	local m, env, written = booted_machine()
	m.cm:treasury_mod("mk_fact_vassal", 250)
	fire_turn(m, "mk_fact_vassal")
	local cmds = lines_of(trace_text(written), "C")
	ok(#cmds == 1 and cmds[1][4] == "treasury_mod", "engine command not traced")
end)

test("logs an unpatched slots state as false, not unknown", function()
	local m, env, written = booted_machine()
	fire_turn(m, "mk_fact_vassal")
	local header = {}
	for _, f in ipairs(lines_of(trace_text(written), "H")) do header[f[4]] = f[5] end
	eq(header.slots_patch, "false")
end)

test("a failing header field does not lose the rest of the header", function()
	local m = Mock.new(copy(WORLD))
	m.session_started = false
	local written = {}
	Scenario.load(m, { "mk1212_mp_tracer.lua" }, { files = { ["used_mods.txt"] = USED_MODS }, written = written })
	m.new_session()
	m.model.difficulty_level = function() error("no difficulty") end
	m.first_tick()
	fire_turn(m, "mk_fact_vassal")
	eq(#lines_of(trace_text(written), "MOD"), 2)
end)

test("a failing campaign_type is logged as unknown and the header goes on", function()
	local m = Mock.new(copy(WORLD))
	m.session_started = false
	local written = {}
	Scenario.load(m, { "mk1212_mp_tracer.lua" }, { files = { ["used_mods.txt"] = USED_MODS }, written = written })
	m.new_session()
	m.model.campaign_type = function() error("no campaign type") end
	m.first_tick()
	fire_turn(m, "mk_fact_vassal")
	local text = trace_text(written)
	local header = {}
	for _, f in ipairs(lines_of(text, "H")) do header[f[4]] = f[5] end
	eq(header.campaign_type, "unknown")
	ok(header.slots_patch ~= nil, "slots_patch line lost after the failing field")
	eq(#lines_of(text, "MOD"), 2)
end)

test("abandoned regions do not break snapshots", function()
	local w = copy(WORLD)
	w.abandoned = { "att_reg_razed" }
	local m, env, written = booted_machine(w)
	fire_turn(m, "mk_fact_vassal")
	local text = trace_text(written)
	eq(#lines_of(text, "ERR"), 0)
	ok(#lines_of(text, "X") >= 3, "snapshots missing")
end)

test("math.random calls are logged with their result and returned unchanged", function()
	local m, env, written = booted_machine()
	local reference = Scenario.load(Mock.new(), {}, {}).math.random
	local got = env.math.random(1, 1000)
	fire_turn(m, "mk_fact_vassal")
	eq(got, reference(1, 1000))
	local mr = lines_of(trace_text(written), "M")
	eq(mr[1][4], "1,1000")
	eq(mr[1][5], tostring(got))
end)

test("is passive alongside another script's stateful listener", function()
	local function run(with_tracer)
		local m = Mock.new(copy(WORLD))
		m.session_started = false
		if with_tracer then
			Scenario.load(m, { "mk1212_mp_tracer.lua" }, { files = { ["used_mods.txt"] = USED_MODS } })
		end
		m.new_session()
		m.cm:add_listener("other", "FactionTurnStart", true, function(ctx)
			local roll = m.cm:random_number(100)
			m.cm:treasury_mod(ctx:faction():name(), roll)
		end, true)
		m.first_tick()
		fire_turn(m, "mk_fact_vassal")
		fire_turn(m, "mk_fact_seljuks")
		return m
	end
	local plain, traced = run(false), run(true)
	eq_log(non_io(traced.log), non_io(plain.log))
	eq_log(traced.draws, plain.draws)
end)

test("an unwritable game folder never raises into the game", function()
	local m, env, written = booted_machine(nil, { readonly_fs = true })
	fire_turn(m, "mk_fact_vassal")
	eq(trace_text(written), nil)
end)

test("the first world snapshot after loading a save is marked", function()
	local m = Mock.new(copy(WORLD))
	m.session_started = false
	local written = {}
	Scenario.load(m, { "mk1212_mp_tracer.lua" }, { files = { ["used_mods.txt"] = USED_MODS }, written = written })
	m.new_session()
	m.load()
	m.first_tick()
	fire_turn(m, "mk_fact_vassal")
	local scopes = {}
	for _, f in ipairs(lines_of(trace_text(written), "X")) do table.insert(scopes, f[4]) end
	eq(scopes[1], "world_after_load")
end)

test("a new campaign is not marked as loaded from a save", function()
	local w = copy(WORLD)
	w.new_game = true
	local m = Mock.new(w)
	m.session_started = false
	local written = {}
	Scenario.load(m, { "mk1212_mp_tracer.lua" }, { files = { ["used_mods.txt"] = USED_MODS }, written = written })
	m.new_session()
	m.load() -- vanilla fires LoadingGame for new campaigns too
	m.first_tick()
	fire_turn(m, "mk_fact_vassal")
	eq(lines_of(trace_text(written), "X")[1][4], "world")
end)

test("long command arguments are truncated with a hash of the full value", function()
	local m, env, written = booted_machine()
	m.cm:trigger_incident("mk_fact_vassal", string.rep("x", 5000))
	fire_turn(m, "mk_fact_vassal")
	local c = lines_of(trace_text(written), "C")[1]
	ok(#c[5] < 400, "argument text not truncated: " .. #c[5])
	ok(c[5]:find("#[0-9a-f]+"), c[5])
end)

-- In-game findings (first real log, 2026-10-29) -----------------------------------------------

test("hash helper keeps every intermediate below 2^24 (exact in single-precision Lua)", function()
	local m, env = booted_machine()
	local h = env.MK1212_MP_TRACER_HASH
	ok(type(h) == "function", "hash helper not exposed")
	local max_seen = 0
	local text = string.rep("faction|t=13000|f24@327,363#18|", 300)
	local out = h(text, function(v) if v > max_seen then max_seen = v end end)
	ok(max_seen < 2 ^ 24, "intermediate reached " .. max_seen)
	ok(out:match("^%x%x%x%x%x%x%x%x$"), out)
end)

test("hashes of similar states stay distinct", function()
	local m, env = booted_machine()
	local seen, count = {}, 0
	for t = 1, 200 do
		local v = env.MK1212_MP_TRACER_HASH("faction|t=" .. t .. string.rep("|f1@1,2#3", 200))
		if not seen[v] then seen[v] = true; count = count + 1 end
	end
	eq(count, 200)
end)

test("a new campaign whose first turn starts before first tick is not marked as loaded", function()
	local w = copy(WORLD)
	w.new_game = true
	local m = Mock.new(w)
	m.session_started = false
	local written = {}
	Scenario.load(m, { "mk1212_mp_tracer.lua" }, { files = { ["used_mods.txt"] = USED_MODS }, written = written })
	m.new_session()
	m.load()
	fire_turn(m, "mk_fact_vassal") -- in game the player's FactionTurnStart fires before first tick
	m.first_tick()
	fire_turn(m, "mk_fact_seljuks")
	eq(lines_of(trace_text(written), "X")[1][4], "world")
end)

test("writes into the MK1212_mptrace folder when it exists", function()
	local m, env, written = booted_machine(nil, { dirs = { "MK1212_mptrace" } })
	fire_turn(m, "mk_fact_vassal")
	local text, path = trace_text(written)
	ok(path and path:find("^MK1212_mptrace/MK1212_mptrace_"), tostring(path))
end)

test("falls back to the game folder when MK1212_mptrace does not exist", function()
	local m, env, written = booted_machine()
	fire_turn(m, "mk_fact_vassal")
	local text, path = trace_text(written)
	ok(path and path:find("^MK1212_mptrace_"), tostring(path))
end)

-- Q9: is the liberated faction already allied with the liberator when FactionBecomesLiberationVassal
-- fires, or only later? The tracer logs allied_with at the event and at the next faction turn end.
test("logs the liberation alliance state at the event and at the next turn end", function()
	local m, env, written = machine()
	local w = m.cm:model():world()
	local function liberate(liberator, liberated)
		m.fire("FactionBecomesLiberationVassal", {
			liberating_character = function() return { faction = function() return w:faction_by_key(liberator) end } end,
			faction = function() return w:faction_by_key(liberated) end,
		})
	end
	liberate("mk_fact_latinempire", "mk_fact_vassal")
	m.set_allied("mk_fact_latinempire", "mk_fact_vassal", true) -- the engine sets it after the event
	m.fire("FactionTurnEnd", { faction = function() return w:faction_by_key("mk_fact_latinempire") end })
	m.fire("FactionTurnEnd", { faction = function() return w:faction_by_key("mk_fact_seljuks") end })
	local probes = {}
	for _, f in ipairs(lines_of(trace_text(written), "A")) do
		table.insert(probes, { f[4], f[5], f[6], f[7], f[8] })
	end
	eq(probes, {
		{ "liberation", "mk_fact_latinempire", "mk_fact_vassal", "allied=false", "at=event" },
		{ "liberation", "mk_fact_latinempire", "mk_fact_vassal", "allied=true", "at=turn_end:mk_fact_latinempire" },
	})
end)

test("the liberation probe changes no game state", function()
	local function run(with_tracer)
		local m = Mock.new({ factions = WORLD.factions, multiplayer = true })
		if with_tracer then Scenario.load(m, { "mk1212_mp_tracer.lua" }, { files = { ["used_mods.txt"] = USED_MODS } }) end
		local w = m.cm:model():world()
		m.fire("FactionBecomesLiberationVassal", {
			liberating_character = function() return { faction = function() return w:faction_by_key("mk_fact_latinempire") end } end,
			faction = function() return w:faction_by_key("mk_fact_vassal") end,
		})
		m.fire("FactionTurnEnd", { faction = function() return w:faction_by_key("mk_fact_latinempire") end })
		return m
	end
	local with, without = run(true), run(false)
	eq_log(non_io(with.log), non_io(without.log))
	eq_log(with.draws, without.draws)
end)

test("MK1212_MP_TRACER_NOTE writes A lines for other test packs and never raises", function()
	local m, env, written = machine()
	env.MK1212_MP_TRACER_NOTE("scenario", "com6", "begin")
	env.MK1212_MP_TRACER_NOTE(nil, {}, function() end)
	fire_turn(m, "mk_fact_vassal")
	local notes = {}
	for _, f in ipairs(lines_of(trace_text(written), "A")) do
		if f[4] == "scenario" then table.insert(notes, { f[5], f[6] }) end
	end
	eq(notes, { { "com6", "begin" } })
end)

-- Q10: in MP, are the human co-op partners allied_with each other? Logged once at the first world snapshot.
test("logs allied_with between human factions once, at the first world snapshot", function()
	local m, env, written = machine()
	m.set_allied("mk_fact_latinempire", "mk_fact_seljuks", true)
	fire_turn(m, "mk_fact_vassal")
	fire_turn(m, "mk_fact_latinempire")
	local probes = {}
	for _, f in ipairs(lines_of(trace_text(written), "A")) do
		if f[4] == "humans_allied" then table.insert(probes, { f[5], f[6], f[7] }) end
	end
	eq(probes, { { "mk_fact_latinempire", "mk_fact_seljuks", "allied=true" } })
end)

test("Q13: logs each HRE member's stance towards the emperor at the emperor's turn start, and only then", function()
	local m, env, written = machine({ stances = { ["mk_fact_vassal|mk_fact_latinempire"] = -2 } })
	env.mkHRE = { emperor_key = "mk_fact_latinempire", factions = { "mk_fact_latinempire", "mk_fact_vassal" } }
	fire_turn(m, "mk_fact_seljuks")
	fire_turn(m, "mk_fact_latinempire")
	local probes = {}
	for _, f in ipairs(lines_of(trace_text(written), "A")) do
		if f[4] == "hre_stance" then table.insert(probes, { f[5], f[6], f[7] }) end
	end
	eq(probes, { { "mk_fact_vassal", "mk_fact_latinempire", "stance=-2" } })
end)

test("Q13: the stance probe changes no game state", function()
	local m, env, written = machine()
	env.mkHRE = { emperor_key = "mk_fact_latinempire", factions = { "mk_fact_latinempire", "mk_fact_vassal" } }
	local log = #non_io(m.log)
	fire_turn(m, "mk_fact_latinempire")
	eq(#non_io(m.log), log)
	eq(#m.draws, 0)
end)

-- Q7: post-battle captive events are logged as model events, so the battle event order is visible.
test("logs post-battle captive and secondary-general events", function()
	local m, env, written = machine()
	for _, event in ipairs({ "CharacterParticipatedAsSecondaryGeneralInBattle", "CharacterPostBattleRelease",
		"CharacterPostBattleSlaughter", "CharacterPostBattleEnslave" }) do
		m.fire(event, {})
	end
	fire_turn(m, "mk_fact_vassal")
	local seen = {}
	for _, f in ipairs(lines_of(trace_text(written), "E")) do seen[f[4]] = true end
	ok(seen.CharacterPostBattleRelease and seen.CharacterPostBattleSlaughter and seen.CharacterPostBattleEnslave
		and seen.CharacterParticipatedAsSecondaryGeneralInBattle, "post-battle events not traced")
end)

-- v6: script errors (including the ones the EH-1/START-1 guards report) are logged as SERR lines,
-- and still reach the game's own script_error.
test("script_error calls are logged as SERR and forwarded unchanged", function()
	local opts = copy(WORLD)
	opts.session = false -- real boot order, as machine()
	local m = Mock.new(opts)
	local written = {}
	local env = Scenario.load(m, {}, { files = { ["used_mods.txt"] = USED_MODS }, written = written })
	local forwarded = {}
	env.script_error = function(msg) table.insert(forwarded, msg) end
	Scenario.run(env, "mk1212_mp_tracer.lua")
	m.new_session()
	m.first_tick()
	env.script_error("event_handler: listener [x] failed: boom")
	fire_turn(m, "mk_fact_vassal")
	eq(forwarded, { "event_handler: listener [x] failed: boom" })
	local serr = lines_of(trace_text(written), "SERR")
	eq(#serr, 1)
	eq(serr[1][4], "event_handler: listener [x] failed: boom")
end)

test("show_message_event calls are logged", function()
	local m, env, written = machine()
	m.cm:show_message_event("mk_fact_seljuks", "title", "primary", "secondary", true, 701)
	fire_turn(m, "mk_fact_vassal")
	local found = false
	for _, f in ipairs(lines_of(trace_text(written), "C")) do
		if f[4] == "show_message_event" then found = true end
	end
	ok(found, "show_message_event not traced")
end)

-- v7: a test-pack note starts a crash watch. Every line is written straight away until the next round's first
-- turn start, so a crash right after a scenario, or later in that round (e.g. when the host applies a leader
-- change at an AI turn), still leaves its lines on disk (session 2026-10-29: the host log lost its last
-- buffered lines in a crash after a scenario).
test("after a test note, lines reach the file at once for the rest of that round", function()
	local m, env, written = machine()
	local human = m.cm:model():world():faction_by_key("mk_fact_latinempire")
	local ai = m.cm:model():world():faction_by_key("mk_fact_vassal")
	local function ctx(f) return { faction = function() return f end } end
	m.fire("FactionTurnStart", ctx(human))
	env.MK1212_MP_TRACER_NOTE("scenario", "pope_changeover", "begin")
	m.cm:show_message_event("mk_fact_seljuks", "during_watch", "p", "s", true, 701)
	ok((trace_text(written) or ""):find("during_watch", 1, true), "watched line not written at once")
	m.fire("FactionTurnEnd", ctx(human))
	m.fire("FactionTurnStart", ctx(ai))
	m.cm:show_message_event("mk_fact_seljuks", "later_in_round", "p", "s", true, 701)
	ok((trace_text(written) or ""):find("later_in_round", 1, true), "watch ended before the round did")
	m.fire("FactionTurnEnd", ctx(ai))
	m.set_turn(48)
	m.fire("FactionTurnStart", ctx(human))
	m.cm:show_message_event("mk_fact_seljuks", "next_round", "p", "s", true, 701)
	ok(not (trace_text(written) or ""):find("next_round", 1, true), "lines in the next round were not buffered again")
end)

test("hide_character and force_make_vassal calls are logged", function()
	local m, env, written = machine()
	m.cm:hide_character("character_cqi:5", true)
	m.cm:force_make_vassal("mk_fact_latinempire", "mk_fact_vassal")
	fire_turn(m, "mk_fact_vassal")
	local found = {}
	for _, f in ipairs(lines_of(trace_text(written), "C")) do found[f[4]] = true end
	ok(found.hide_character and found.force_make_vassal, "hide_character or force_make_vassal not traced")
end)

test("the header reports tracer version 17", function()
	local m, env, written = machine()
	fire_turn(m, "mk_fact_vassal")
	local version
	for _, f in ipairs(lines_of(trace_text(written), "H")) do
		if f[4] == "tracer_version" then version = f[5] end
	end
	eq(version, "17")
end)

test("DillemaOrIncidentStarted is logged as a local (L) line, DilemmaChoiceMadeEvent as a model (E) line", function()
	local m, env, written = machine()
	m.fire("DillemaOrIncidentStarted", { string = "some_dilemma" })
	m.fire("DilemmaChoiceMadeEvent", {})
	fire_turn(m, "mk_fact_vassal")
	local kinds = {}
	for _, f in ipairs(lines_of((trace_text(written)))) do
		if f[4] == "DillemaOrIncidentStarted" or f[4] == "DilemmaChoiceMadeEvent" then kinds[f[4]] = f[3] end
	end
	eq(kinds, { DillemaOrIncidentStarted = "L", DilemmaChoiceMadeEvent = "E" })
end)

-- Session 2026-10-30: 1212's own FactionUnvassalized (cm:trigger_event) has a context whose character()
-- returns nil. The whole E line was lost to an ERR; the other fields must still be logged.
test("an event whose context accessor returns nil is still logged with its other fields", function()
	local m, env, written = machine()
	local f = m.cm:model():world():faction_by_key("mk_fact_vassal")
	m.fire("FactionUnvassalized", { faction = function() return f end, character = function() return nil end })
	fire_turn(m, "mk_fact_vassal")
	local seen, errs = nil, 0
	for _, l in ipairs(lines_of((trace_text(written)))) do
		if l[3] == "E" and l[4] == "FactionUnvassalized" then seen = l[5] end
		if l[3] == "ERR" then errs = errs + 1 end
	end
	eq({ seen, errs }, { "faction=mk_fact_vassal", 0 })
end)

-- TWASE_PLAN phase 5: every MP player must run the same TWASE build, so each machine logs its own.
test("the header records the TWASE version, or none", function()
	local function header_of(twase)
		local opts = copy(WORLD)
		opts.session = false
		local m = Mock.new(opts)
		local written = {}
		local env = Scenario.load(m, { "mk1212_mp_tracer.lua" }, { files = { ["used_mods.txt"] = USED_MODS }, written = written })
		env.twase = twase -- TWASE adds it after the startup script, before the first tick
		m.new_session()
		m.first_tick()
		fire_turn(m, "mk_fact_vassal")
		local header = {}
		for _, f in ipairs(lines_of(trace_text(written), "H")) do header[f[4]] = f[5] end
		return header
	end
	local with = header_of({ version = "1.4.0", send = function() end, set_message_handler = function() end })
	eq({ with.twase, with.twase_send }, { "1.4.0", "true" })
	local old = header_of({ version = "1.3.0" })
	eq({ old.twase, old.twase_send }, { "1.3.0", "false" })
	local without = header_of(nil)
	eq({ without.twase, without.twase_send }, { "none", "false" })
end)

-- From TDD (notes/external/tdd/README.md): campaign_type() tells SP from co-op and head-to-head (TDD's reading:
-- 0, 4, 2; unconfirmed). Logged per machine to confirm the values.
test("the header records the campaign type", function()
	local m, env, written = machine({ campaign_type = 4 })
	fire_turn(m, "mk_fact_vassal")
	local header = {}
	for _, f in ipairs(lines_of(trace_text(written), "H")) do header[f[4]] = f[5] end
	eq(header.campaign_type, "4")
end)

-- TDD drives state from IncidentOccuredEvent and DilemmaIssuedEvent; whether they reach every PC is unknown (Q12).
-- Logged as model (E) lines, so a diff of two MP logs shows it.
test("IncidentOccuredEvent and DilemmaIssuedEvent are logged as model (E) lines", function()
	local m, env, written = machine()
	m.fire("IncidentOccuredEvent", {})
	m.fire("DilemmaIssuedEvent", {})
	fire_turn(m, "mk_fact_vassal")
	local kinds = {}
	for _, f in ipairs(lines_of((trace_text(written)))) do
		if f[4] == "IncidentOccuredEvent" or f[4] == "DilemmaIssuedEvent" then kinds[f[4]] = f[3] end
	end
	eq(kinds, { IncidentOccuredEvent = "E", DilemmaIssuedEvent = "E" })
end)

test("STOP-1: set_region_abandoned is logged, so the stopgap's abandon can be compared between PCs", function()
	local m, env, written = machine()
	m.cm:set_region_abandoned("r_x")
	fire_turn(m, "mk_fact_vassal")
	eq_log(non_io(m.log), { { "set_region_abandoned", "r_x" } })
	local cmds = lines_of(trace_text(written), "C")
	eq(cmds[1][4], "set_region_abandoned")
	eq(cmds[1][5], "r_x")
end)

-- TRC-1 (v11). No session ever logged a SERR, not even 1212's own script_error for a faction with no faction script, at
-- every start. Why is not known, so each candidate is covered: _G is another table, the function is reached through
-- _G, it is defined only after the tracer loads, or something replaces it.
local function env_with_own_G()
	local opts = copy(WORLD)
	opts.session = false
	local m = Mock.new(opts)
	local written = {}
	local env = Scenario.load(m, {}, { files = { ["used_mods.txt"] = USED_MODS }, written = written })
	local forwarded = {}
	env.script_error = function(msg) table.insert(forwarded, msg) end
	env._G = {} -- as when the scripts run in their own environment
	Scenario.run(env, "mk1212_mp_tracer.lua")
	m.new_session()
	return m, env, written, forwarded
end

test("TRC-1: script_error is wrapped where scripts see it, even when _G is another table", function()
	local m, env, written, forwarded = env_with_own_G()
	env.script_error("ERROR: Tried to load faction script mk_fact_hungary")
	m.first_tick()
	fire_turn(m, "mk_fact_vassal")
	eq(forwarded, { "ERROR: Tried to load faction script mk_fact_hungary" })
	eq(lines_of(trace_text(written), "SERR")[1][4], "ERROR: Tried to load faction script mk_fact_hungary")
end)

test("TRC-1: the header says whether script_error is traced", function()
	local m, env, written = env_with_own_G()
	m.first_tick()
	fire_turn(m, "mk_fact_vassal")
	local header = {}
	for _, f in ipairs(lines_of(trace_text(written), "H")) do header[f[4]] = f[5] end
	eq(header.script_error_wrapped, "true")
end)

test("TRC-1: a script_error reached through _G is traced too, once", function()
	local opts = copy(WORLD)
	opts.session = false
	local m = Mock.new(opts)
	local written = {}
	local env = Scenario.load(m, {}, { files = { ["used_mods.txt"] = USED_MODS }, written = written })
	local forwarded = {}
	env.script_error = nil
	env._G = { script_error = function(msg) table.insert(forwarded, msg) end, cm = m.cm }
	getmetatable(env).__index = env._G -- as package.seeall: a plain read falls through to _G
	Scenario.run(env, "mk1212_mp_tracer.lua")
	m.new_session()
	env._G.script_error("through _G")
	env.script_error("through the plain global")
	m.first_tick()
	fire_turn(m, "mk_fact_vassal")
	eq(forwarded, { "through _G", "through the plain global" })
	local serr = lines_of(trace_text(written), "SERR")
	eq({ serr[1][4], serr[2][4], #serr }, { "through _G", "through the plain global", 2 })
end)

test("TRC-1: a script_error defined after the tracer loads is traced from the UI-created moment on, and that is logged", function()
	local opts = copy(WORLD)
	opts.session = false
	local m = Mock.new(opts)
	local written = {}
	local env = Scenario.load(m, {}, { files = { ["used_mods.txt"] = USED_MODS }, written = written })
	env.script_error = nil
	Scenario.run(env, "mk1212_mp_tracer.lua")
	m.new_session()
	env.script_error = function() end
	m.ui_created() -- before 1212's load_faction_script, whose callback registers after the tracer's
	env.script_error("ERROR: Tried to load faction script mk_fact_hungary")
	m.first_tick()
	fire_turn(m, "mk_fact_vassal")
	local text = trace_text(written)
	eq(lines_of(text, "SERR")[1][4], "ERROR: Tried to load faction script mk_fact_hungary")
	local found
	for _, f in ipairs(lines_of(text, "A")) do
		if f[4] == "script_error_rewrapped" then found = f[5] end
	end
	eq(found, "ui_created")
end)

test("TRC-1: an environment with no _G at all still gets a log, a traced script_error and a header", function()
	local opts = copy(WORLD)
	opts.session = false
	local m = Mock.new(opts)
	local written = {}
	local env = Scenario.load(m, {}, { files = { ["used_mods.txt"] = USED_MODS }, written = written })
	env._G = nil
	Scenario.run(env, "mk1212_mp_tracer.lua")
	m.new_session()
	env.script_error = function() end -- replaced, so a recheck has something to wrap
	m.ui_created()
	env.script_error("no _G here")
	m.first_tick()
	fire_turn(m, "mk_fact_vassal")
	local text = trace_text(written)
	eq(lines_of(text, "SERR")[1][4], "no _G here")
	eq(#lines_of(text, "ERR"), 0)
	local header = {}
	for _, f in ipairs(lines_of(text, "H")) do header[f[4]] = f[5] end
	eq({ header.load_script_error, header.load_script_error_in_G }, { "function", "unknown" })
end)

test("TRC-1: the header records what the tracer found at load, so the next log can tell the causes apart", function()
	local function header_of(env_setup)
		local opts = copy(WORLD)
		opts.session = false
		local m = Mock.new(opts)
		local written = {}
		local env = Scenario.load(m, {}, { files = { ["used_mods.txt"] = USED_MODS }, written = written })
		env_setup(env)
		Scenario.run(env, "mk1212_mp_tracer.lua")
		m.new_session()
		m.first_tick()
		fire_turn(m, "mk_fact_vassal")
		local header = {}
		for _, f in ipairs(lines_of(trace_text(written), "H")) do header[f[4]] = f[5] end
		return header
	end
	local same = header_of(function(env) end)
	eq({ same.load_script_error, same.load_script_error_in_G, same.cm_in_G }, { "function", "function", "true" })
	local own_g = header_of(function(env) env._G = {} end)
	eq({ own_g.load_script_error, own_g.load_script_error_in_G, own_g.cm_in_G }, { "function", "nil", "false" })
	local late = header_of(function(env) env.script_error = nil end)
	eq({ late.load_script_error, late.load_script_error_in_G }, { "nil", "nil" })
end)

test("TRC-1: a script_error replaced after the tracer loaded is wrapped again at the next round, and that is logged", function()
	local m, env, written = env_with_own_G()
	m.first_tick()
	fire_turn(m, "mk_fact_vassal")
	local seen = {}
	env.script_error = function(msg) table.insert(seen, msg) end -- e.g. a library reloaded
	m.set_turn(48)
	fire_turn(m, "mk_fact_vassal")
	env.script_error("after the replacement")
	fire_turn(m, "mk_fact_seljuks")
	local text = trace_text(written)
	eq(seen, { "after the replacement" })
	eq(lines_of(text, "SERR")[1][4], "after the replacement")
	local rewrapped = 0
	for _, f in ipairs(lines_of(text, "A")) do
		if f[4] == "script_error_rewrapped" then rewrapped = rewrapped + 1 end
	end
	eq(rewrapped, 1)
end)

-- v11: Q11's open point. Each faction's leader per turn, and whose leader a new one is.
local function leader_world()
	local w = copy(WORLD)
	w.factions[3].leader_cqi = 77
	return w
end

test("the world snapshot logs each faction's leader, and none for a faction without one", function()
	local m, env, written = booted_machine(leader_world())
	fire_turn(m, "mk_fact_vassal")
	local leaders = {}
	for _, f in ipairs(lines_of(trace_text(written), "S")) do
		if f[4] == "faction" then leaders[f[5]] = f[6]:match("|l=([^|]*)") end
	end
	eq(leaders, { mk_fact_latinempire = "none", mk_fact_seljuks = "none", mk_fact_vassal = "77" })
end)

test("a different leader changes the faction's hash, so a leader split shows in the X lines", function()
	local function faction_hash(leader_cqi)
		local w = leader_world()
		w.factions[3].leader_cqi = leader_cqi
		local m, env, written = booted_machine(w)
		fire_turn(m, "mk_fact_vassal")
		for _, f in ipairs(lines_of(trace_text(written), "X")) do
			if f[4] == "start" then return f[6] end
		end
	end
	ok(faction_hash(77) ~= faction_hash(78), "hash ignores the leader")
end)

test("CharacterBecomesFactionLeader logs the character's faction", function()
	local m, env, written = machine()
	local vassal = m.cm:model():world():faction_by_key("mk_fact_vassal")
	m.fire("CharacterBecomesFactionLeader", { character = function()
		return { command_queue_index = function() return 908 end, faction = function() return vassal end }
	end })
	fire_turn(m, "mk_fact_vassal")
	local details
	for _, f in ipairs(lines_of(trace_text(written), "E")) do
		if f[4] == "CharacterBecomesFactionLeader" then details = f[5] end
	end
	eq(details, "character=908;character_faction=mk_fact_vassal")
end)

test("a character whose faction cannot be read still logs the rest of the line", function()
	local m, env, written = machine()
	m.fire("CharacterBecomesFactionLeader", { character = function()
		return { command_queue_index = function() return 908 end, faction = function() error("no faction") end }
	end })
	fire_turn(m, "mk_fact_vassal")
	local text = trace_text(written)
	local details
	for _, f in ipairs(lines_of(text, "E")) do
		if f[4] == "CharacterBecomesFactionLeader" then details = f[5] end
	end
	eq(details, "character=908")
	eq(#lines_of(text, "ERR"), 0)
end)

-- v11: what differs in a desync. At each faction's turn end, one D line per entity that changed since the last one.
local function detail_world()
	local w = copy(WORLD)
	w.factions[1].leader_cqi = 5
	w.factions[1].tax_level = 2
	w.factions[1].public_order = { att_reg_thracia_constantinopolis = 3 }
	w.factions[1].governors = { att_reg_thracia_constantinopolis = 6 }
	w.factions[1].wars = { "mk_fact_vassal" }
	w.factions[1].allies = { "mk_fact_seljuks" }
	w.factions[1].characters = 0
	w.factions[1].character_details = {
		{ cqi = 5, x = 10, y = 20, rank = 3, age = 40, loyalty = 7, gravitas = 8, leader = true, army = true },
	}
	w.factions[1].forces = { { cqi = 101, x = 10, y = 20, unit_details = { { key = "unit_a", strength = 100 }, { key = "unit_b", strength = 40 } } } }
	return w
end

local function details_of(text)
	local out = {}
	for _, f in ipairs(lines_of(text, "D")) do out[f[4]] = f[5] end
	return out
end

test("D lines: the first turn end logs every faction, character, force and region", function()
	local m, env, written = booted_machine(detail_world())
	fire_turn(m, "mk_fact_vassal")
	local d = details_of(trace_text(written))
	eq(d["faction:mk_fact_latinempire"], "t=2000|tax=2|l=5|cap=att_reg_thracia_constantinopolis|religion=att_rel_pag_pagan|wars=mk_fact_vassal|allies=mk_fact_seljuks")
	eq(d["char:5"], "f=mk_fact_latinempire|@10,20|rank=3|age=40|loyalty=7|gravitas=8|leader=true|army=true")
	eq(d["force:101"], "f=mk_fact_latinempire|general=101|@10,20|units=unit_a:100,unit_b:40")
	eq(d["region:att_reg_thracia_constantinopolis"], "owner=mk_fact_latinempire|governor=6|order=3")
	eq(#lines_of(trace_text(written), "ERR"), 0)
end)

test("D lines: only what changed is logged again, and it names the field", function()
	local w = detail_world()
	local m, env, written = booted_machine(w)
	fire_turn(m, "mk_fact_vassal")
	local before = #lines_of(trace_text(written), "D")
	fire_turn(m, "mk_fact_seljuks")
	eq(#lines_of(trace_text(written), "D"), before)
	w.factions[1].forces[1].unit_details[2].strength = 25
	fire_turn(m, "mk_fact_latinempire")
	local lines = lines_of(trace_text(written), "D")
	eq(#lines, before + 1)
	eq(lines[#lines][2], "mk_fact_latinempire")
	eq(lines[#lines][4], "force:101")
	eq(lines[#lines][5], "f=mk_fact_latinempire|general=101|@10,20|units=unit_a:100,unit_b:25")
end)

test("D lines: an entity that is gone is logged once, in sorted order", function()
	local w = detail_world()
	for cqi = 11, 30 do table.insert(w.factions[1].character_details, { cqi = cqi, x = 1, y = 1 }) end
	local m, env, written = booted_machine(w)
	fire_turn(m, "mk_fact_vassal")
	w.factions[1].forces = {}
	w.factions[1].character_details = {}
	fire_turn(m, "mk_fact_vassal")
	fire_turn(m, "mk_fact_vassal")
	local gone = {}
	for _, f in ipairs(lines_of(trace_text(written), "D")) do
		if f[5] == "gone" then table.insert(gone, f[4]) end
	end
	local sorted = {}
	for i, key in ipairs(gone) do sorted[i] = key end
	table.sort(sorted)
	eq(#gone, 22)
	eq(gone, sorted)
end)

test("D lines: two machines with the same world log the same lines, and the first split is what differs", function()
	local function run(local_faction, treasury)
		local w = detail_world()
		w.local_faction = local_faction
		local m, env, written = booted_machine(w)
		fire_turn(m, "mk_fact_vassal")
		w.factions[3].treasury = treasury
		fire_turn(m, "mk_fact_seljuks")
		return lines_of(trace_text(written), "D")
	end
	local a, b = run("mk_fact_latinempire", 900), run("mk_fact_seljuks", 900)
	eq_log(a, b)
	local c = run("mk_fact_seljuks", 901)
	eq(#a, #c)
	eq(a[#a][4], c[#c][4])
	ok(a[#a][5] ~= c[#c][5], "the differing treasury does not show")
end)

test("D lines: an accessor the engine does not have costs that field only", function()
	local w = detail_world()
	local m, env, written = booted_machine(w)
	m.cm:model():world():faction_by_key("mk_fact_latinempire").tax_level = nil
	fire_turn(m, "mk_fact_vassal")
	local text = trace_text(written)
	ok(details_of(text)["faction:mk_fact_latinempire"]:find("|tax=?|", 1, true), "field not marked")
	eq(#lines_of(text, "ERR"), 0)
end)

test("D lines: is passive, with the same game commands and draws with or without them", function()
	local function run(with_tracer)
		local m = Mock.new(detail_world())
		m.session_started = false
		if with_tracer then
			Scenario.load(m, { "mk1212_mp_tracer.lua" }, { files = { ["used_mods.txt"] = USED_MODS } })
		end
		m.new_session()
		m.first_tick()
		fire_turn(m, "mk_fact_vassal")
		fire_turn(m, "mk_fact_seljuks")
		return m
	end
	local plain, traced = run(false), run(true)
	eq_log(non_io(traced.log), non_io(plain.log))
	eq_log(traced.draws, plain.draws)
end)

test("D lines: relations are asked once per pair, and never of a faction with no regions or forces", function()
	local w = detail_world()
	table.insert(w.factions, { name = "mk_fact_dead" })
	local asked = {}
	local m, env, written = booted_machine(w)
	local world = m.cm:model():world()
	for _, key in ipairs({ "mk_fact_latinempire", "mk_fact_seljuks", "mk_fact_vassal", "mk_fact_dead" }) do
		local faction = world:faction_by_key(key)
		local at_war_with = faction.at_war_with
		faction.at_war_with = function(self, other)
			table.insert(asked, key .. "|" .. other:name())
			return at_war_with(self, other)
		end
	end
	fire_turn(m, "mk_fact_vassal")
	eq(asked, { "mk_fact_latinempire|mk_fact_seljuks", "mk_fact_latinempire|mk_fact_vassal", "mk_fact_seljuks|mk_fact_vassal" })
	local d = details_of(trace_text(written))
	ok(d["faction:mk_fact_vassal"]:find("|wars=mk_fact_latinempire|", 1, true), d["faction:mk_fact_vassal"])
	ok(d["faction:mk_fact_latinempire"]:find("|wars=mk_fact_vassal|", 1, true), d["faction:mk_fact_latinempire"])
	ok(d["faction:mk_fact_dead"]:find("|wars=|allies=", 1, true), d["faction:mk_fact_dead"])
end)

test("D lines: an error on one entity costs that entity only", function()
	local m, env, written = booted_machine(detail_world())
	local region = m.cm:model():world():region_manager():region_by_key("att_reg_thracia_constantinopolis")
	region.governor = function() error("no governor") end
	fire_turn(m, "mk_fact_vassal")
	local text = trace_text(written)
	local d = details_of(text)
	eq(d["region:att_reg_thracia_constantinopolis"], nil)
	eq(d["region:att_reg_asia_ephesus"], "owner=mk_fact_vassal|governor=-|order=0")
	eq(#lines_of(text, "ERR"), 1)
end)

-- v14: Population (MP_PLAN slice D). A region Population tracks carries its population and manpower totals.
test("D lines (v14): a region with Population logs its population and manpower totals, and logs again when they change", function()
	local w = detail_world()
	local m, env, written = booted_machine(w)
	env.POPULATION_REGIONS_POPULATIONS = { att_reg_thracia_constantinopolis = { 1, 2, 3, 4, 5 } }
	env.POPULATION_REGIONS_MANPOWER = { att_reg_thracia_constantinopolis = { 1, 1, 1, 1, 1 } }
	fire_turn(m, "mk_fact_vassal")
	local d = details_of(trace_text(written))
	eq(d["region:att_reg_thracia_constantinopolis"], "owner=mk_fact_latinempire|governor=6|order=3|pop=15|mp=5")
	eq(d["region:att_reg_asia_ephesus"], "owner=mk_fact_vassal|governor=-|order=0")
	env.POPULATION_REGIONS_MANPOWER.att_reg_thracia_constantinopolis[3] = 0
	fire_turn(m, "mk_fact_vassal")
	d = details_of(trace_text(written))
	eq(d["region:att_reg_thracia_constantinopolis"], "owner=mk_fact_latinempire|governor=6|order=3|pop=15|mp=4")
	eq(#lines_of(trace_text(written), "ERR"), 0)
end)

test("D lines (v14): a broken population entry logs ? and the tracer carries on", function()
	local m, env, written = booted_machine(detail_world())
	env.POPULATION_REGIONS_POPULATIONS = { att_reg_thracia_constantinopolis = { "x" } }
	env.POPULATION_REGIONS_MANPOWER = {}
	fire_turn(m, "mk_fact_vassal")
	local d = details_of(trace_text(written))
	eq(d["region:att_reg_thracia_constantinopolis"], "owner=mk_fact_latinempire|governor=6|order=3|pop=?|mp=?")
	ok(d["char:5"] ~= nil)
end)

test("D lines (v14): populations without a manpower table log mp=?", function()
	local m, env, written = booted_machine(detail_world())
	env.POPULATION_REGIONS_POPULATIONS = { att_reg_thracia_constantinopolis = { 1, 2, 3, 4, 5 } }
	fire_turn(m, "mk_fact_vassal")
	local d = details_of(trace_text(written))
	eq(d["region:att_reg_thracia_constantinopolis"], "owner=mk_fact_latinempire|governor=6|order=3|pop=15|mp=?")
	eq(#lines_of(trace_text(written), "ERR"), 0)
end)

test("AGS-1: add_agent_experience calls and CharacterCreated events are logged, so agent skills can be compared between PCs", function()
	local m, env, written = machine()
	local vassal = m.cm:model():world():faction_by_key("mk_fact_vassal")
	m.fire("CharacterCreated", { character = function()
		return { command_queue_index = function() return 1201 end, faction = function() return vassal end }
	end })
	m.cm:add_agent_experience("character_cqi:1201", 8)
	fire_turn(m, "mk_fact_vassal")
	local event, command
	for _, f in ipairs(lines_of(trace_text(written), "E")) do
		if f[4] == "CharacterCreated" then event = f[5] end
	end
	for _, f in ipairs(lines_of(trace_text(written), "C")) do
		if f[4] == "add_agent_experience" then command = f[5] end
	end
	eq(event, "character=1201;character_faction=mk_fact_vassal")
	eq(command, "character_cqi:1201,8")
end)

test("PFAV-8: CharacterSkillPointAllocated and CharacterGarrisonTargetAction are logged as model events, so the rig shows on which PCs they fire", function()
	local m, env, written = machine()
	local vassal = m.cm:model():world():faction_by_key("mk_fact_vassal")
	local agent = function() return { command_queue_index = function() return 1301 end, faction = function() return vassal end } end
	m.fire("CharacterSkillPointAllocated", { character = agent })
	m.fire("CharacterGarrisonTargetAction", { character = agent })
	fire_turn(m, "mk_fact_vassal")
	local events = {}
	for _, f in ipairs(lines_of(trace_text(written), "E")) do
		if f[4] == "CharacterSkillPointAllocated" or f[4] == "CharacterGarrisonTargetAction" then events[f[4]] = f[5] end
	end
	eq(events, { CharacterSkillPointAllocated = "character=1301;character_faction=mk_fact_vassal",
		CharacterGarrisonTargetAction = "character=1301;character_faction=mk_fact_vassal" })
end)
