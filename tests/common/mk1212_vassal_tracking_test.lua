-- VAS-1 (T1): vassal tracking must not depend on when each machine's real-time timers fire
-- relative to model events.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local SCRIPTS = { "common/mk1212_common.lua", "common/mk1212_vassal_tracking.lua" }

-- lib: a human that liberates two factions on its turn (vas stays a vassal, ally is liberated).
-- sub: an AI that subjugates tgt through diplomacy; p and q sign an ordinary treaty right after.
local FACTIONS = {
	{ name = "lib", human = true, regions = { "r_lib" } },
	{ name = "vas", regions = { "r_vas" } },
	{ name = "ally", regions = { "r_ally" } },
	{ name = "sub", regions = { "r_sub" } },
	{ name = "tgt", regions = { "r_tgt" } },
	{ name = "p", regions = { "r_p" } },
	{ name = "q", regions = { "r_q" } },
}

local function machine(opts)
	local m = Mock.new({ multiplayer = opts.multiplayer, new_game = true, factions = FACTIONS })
	local env = Scenario.load(m, SCRIPTS)
	env.FACTIONS_TO_FACTIONS_VASSALIZED_START = {}
	env.FACTIONS_VASSALIZED_DELAYS = {}
	env.Get_Vassal_Currently_Annexing = function() return nil end
	env.Add_MK1212_Vassal_Tracking_Listeners()
	return m, env
end

local function faction(m, key) return m.cm:model():world():faction_by_key(key) end

local function liberate(m, liberator, liberated, allied)
	-- The engine sets the alliance (liberation) or not (vassal) as part of the same action.
	m.set_allied(liberator, liberated, allied)
	m.fire("FactionBecomesLiberationVassal", {
		liberating_character = function() return { faction = function() return faction(m, liberator) end } end,
		faction = function() return faction(m, liberated) end,
	})
end

local function diplomacy(m, proposer, recipient)
	m.fire("PositiveDiplomaticEvent", {
		proposer = function() return faction(m, proposer) end,
		recipient = function() return faction(m, recipient) end,
	})
end

local function subjugate(m, master, target)
	m.fire("FactionSubjugatesOtherFaction", {
		faction = function() return faction(m, master) end,
		other_faction = function() return faction(m, target) end,
	})
end

local function turn_end(m, key)
	m.fire("FactionTurnEnd", { faction = function() return faction(m, key) end })
end

local function turn_start(m, key)
	m.fire("FactionTurnStart", { faction = function() return faction(m, key) end })
end

local function declare_war(m, attacker, target)
	m.set_war(attacker, target, true)
	m.set_allied(attacker, target, false)
	m.fire("FactionLeaderDeclaresWar", {
		character = function() return { faction = function() return faction(m, attacker) end } end,
	})
end

-- The vassal table, as sorted log entries (names only).
local function snapshot(m, env)
	local masters = {}
	for k, v in pairs(env.FACTIONS_TO_FACTIONS_VASSALIZED) do
		if #v > 0 then table.insert(masters, k) end
	end
	table.sort(masters)
	for _, k in ipairs(masters) do
		table.insert(m.log, { "vassals", k, table.concat(env.FACTIONS_TO_FACTIONS_VASSALIZED[k], ",") })
	end
end

-- One turn of events. fast = this machine's timers fire right after each action;
-- otherwise they fire only after the whole burst (a slower machine).
local function play_turn(opts, fast)
	local m, env = machine(opts)
	local function tick() if fast then m.run_timers() end end
	liberate(m, "lib", "vas", false) tick()
	liberate(m, "lib", "ally", true) tick()
	turn_end(m, "lib")
	m.run_timers()
	diplomacy(m, "sub", "tgt") subjugate(m, "sub", "tgt") tick()
	diplomacy(m, "p", "q") tick()
	turn_end(m, "sub")
	m.run_timers()
	snapshot(m, env)
	return m, env
end

test("MP: vassal tracking is identical whether timers fire early or late", function()
	local fast = play_turn({ multiplayer = true }, true)
	local slow = play_turn({ multiplayer = true }, false)
	eq_log(slow.log, fast.log)
	eq_log(slow.draws, fast.draws)
end)

test("MP: vassal tracking changes no state from real-time timers", function()
	local m = play_turn({ multiplayer = true }, false)
	for _, e in ipairs(m.log) do
		ok(e[1] ~= "add_time_trigger", "time trigger queued: " .. tostring(e[2]))
	end
end)

test("MP: liberation and diplomatic vassalage are recorded at the next turn boundary", function()
	local m = play_turn({ multiplayer = true }, false)
	eq_log(m.log, {
		{ "trigger_event", "FactionVassalized", "lib", "vas" },
		{ "trigger_event", "FactionVassalized", "sub", "tgt" },
		{ "vassals", "lib", "vas" },
		{ "vassals", "sub", "tgt" },
	})
end)

test("SP: timers still decide vassalage as in the original", function()
	local m = play_turn({ multiplayer = false }, true)
	eq_log(m.log, {
		{ "add_time_trigger", "vassal_check", 0.1 },
		{ "trigger_event", "FactionVassalized", "lib", "vas" },
		{ "add_time_trigger", "vassal_check", 0.1 },
		{ "add_time_trigger", "diplo_vassal_check", 0.5 },
		{ "trigger_event", "FactionVassalized", "sub", "tgt" },
		{ "add_time_trigger", "diplo_vassal_check", 0.5 },
		{ "vassals", "lib", "vas" },
		{ "vassals", "sub", "tgt" },
	})
end)

-- Pending events must survive a save taken mid-turn (S1): a reloaded or rejoining machine
-- resolves the same events as one that kept running.
test("MP: pending vassal events survive a mid-turn save and load", function()
	local function run(reload)
		local m, env = machine({ multiplayer = true })
		liberate(m, "lib", "vas", false)
		diplomacy(m, "sub", "tgt") subjugate(m, "sub", "tgt")
		if reload then
			m.save()
			local saved = m.saved
			m, env = machine({ multiplayer = true })
			m.set_allied("lib", "vas", false)
			m.saved = saved
			m.load()
		end
		turn_end(m, "lib")
		snapshot(m, env)
		return m
	end
	eq_log(run(true).log, run(false).log)
end)

test("MP: a save from before this fix (no pending key) loads with nothing pending", function()
	local m, env = machine({ multiplayer = true })
	m.saved = { FACTIONS_TO_FACTIONS_VASSALIZED = "lib,vas,;" }
	m.load()
	turn_end(m, "lib")
	eq_log(m.log, {})
	eq(env.FACTIONS_TO_FACTIONS_VASSALIZED.lib, { "vas" })
end)

test("MP: an unrelated treaty with the vassal earlier in the turn does not become its master", function()
	local m, env = machine({ multiplayer = true })
	diplomacy(m, "p", "tgt")
	diplomacy(m, "sub", "tgt") subjugate(m, "sub", "tgt")
	diplomacy(m, "q", "tgt")
	turn_end(m, "sub")
	snapshot(m, env)
	eq_log(m.log, {
		{ "trigger_event", "FactionVassalized", "sub", "tgt" },
		{ "vassals", "sub", "tgt" },
	})
end)

test("MP: a subjugation that fires before its diplomatic event still matches", function()
	local m, env = machine({ multiplayer = true })
	subjugate(m, "sub", "tgt") diplomacy(m, "sub", "tgt")
	turn_end(m, "sub")
	snapshot(m, env)
	eq_log(m.log, {
		{ "trigger_event", "FactionVassalized", "sub", "tgt" },
		{ "vassals", "sub", "tgt" },
	})
end)

test("MP: without a treaty from the subjugator, the latest treaty to the vassal decides (as the original)", function()
	local m, env = machine({ multiplayer = true })
	diplomacy(m, "p", "tgt") diplomacy(m, "q", "tgt") subjugate(m, "sub", "tgt")
	turn_end(m, "sub")
	snapshot(m, env)
	eq_log(m.log, {
		{ "trigger_event", "FactionVassalized", "q", "tgt" },
		{ "vassals", "q", "tgt" },
	})
end)

test("MP: pending events also resolve at the next FactionTurnStart", function()
	local m, env = machine({ multiplayer = true })
	liberate(m, "lib", "vas", false)
	turn_start(m, "sub")
	snapshot(m, env)
	eq_log(m.log, {
		{ "trigger_event", "FactionVassalized", "lib", "vas" },
		{ "vassals", "lib", "vas" },
	})
end)

test("MP: a liberated faction removed by a war declaration before the turn boundary is not vassalized", function()
	local m, env = machine({ multiplayer = true })
	liberate(m, "lib", "vas", false)
	declare_war(m, "lib", "vas")
	turn_end(m, "lib")
	snapshot(m, env)
	eq_log(m.log, {})
end)

test("MP: two subjugations in one turn each match their own treaty; one without a treaty changes nothing", function()
	local m, env = machine({ multiplayer = true })
	diplomacy(m, "sub", "tgt") subjugate(m, "sub", "tgt")
	diplomacy(m, "p", "q") subjugate(m, "p", "q")
	subjugate(m, "lib", "vas")
	turn_end(m, "sub")
	snapshot(m, env)
	eq_log(m.log, {
		{ "trigger_event", "FactionVassalized", "sub", "tgt" },
		{ "trigger_event", "FactionVassalized", "p", "q" },
		{ "vassals", "p", "q" },
		{ "vassals", "sub", "tgt" },
	})
end)

-- VAS-2 (S1): factions with no vassals are dropped from the save, so after a load their entry is
-- nil. A machine that reloaded must behave like one that kept running.
local function after_reload(reload, multiplayer, actions)
	local m, env = machine({ multiplayer = multiplayer })
	env.FACTIONS_TO_FACTIONS_VASSALIZED.sub = { "tgt" }
	if reload then
		m.save()
		local saved = m.saved
		m, env = machine({ multiplayer = multiplayer })
		m.saved = saved
		m.load()
	end
	local ok_run = pcall(actions, m)
	if not ok_run then table.insert(m.log, { "listener_error" }) end
	m.run_timers()
	turn_end(m, "lib")
	snapshot(m, env)
	return m
end

for _, mode in ipairs({ { "MP", true }, { "SP", false } }) do
	test(mode[1] .. ": liberating after a reload records the vassal as on a machine that kept running", function()
		local function act(m) liberate(m, "lib", "vas", false) end
		eq_log(after_reload(true, mode[2], act).log, after_reload(false, mode[2], act).log)
	end)

	test(mode[1] .. ": a vassal declaring war on its master after a reload is released as on a machine that kept running", function()
		local function act(m) declare_war(m, "tgt", "sub") end
		local kept = after_reload(false, mode[2], act)
		eq_log(after_reload(true, mode[2], act).log, kept.log)
		eq_log(kept.log, {})
	end)
end

-- VAS-4 (O1): a vassal listed under two masters must give the same overlord whatever order
-- pairs() visits the table in.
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

local function overlord_with_order(reverse)
	local m, env = machine({ multiplayer = true })
	env.pairs = ordered_pairs(reverse)
	env.FACTIONS_TO_FACTIONS_VASSALIZED = { lib = { "tgt" }, sub = { "tgt" }, tgt = {} }
	m.set_war("lib", "tgt", true)
	m.set_war("sub", "tgt", true)
	table.insert(m.log, { "overlord", env.Get_Vassal_Overlord("tgt") })
	m.fire("FactionLeaderDeclaresWar", {
		character = function() return { faction = function() return faction(m, "tgt") end } end,
	})
	snapshot(m, env)
	return m
end

test("MP: the overlord of a vassal listed twice does not depend on pairs() order", function()
	eq_log(overlord_with_order(true).log, overlord_with_order(false).log)
end)
