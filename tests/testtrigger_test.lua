-- Test-trigger pack (src-testtrigger): the occupation-gift test campaign (notes/TEST_CAMPAIGN.md). Host plays the HRE,
-- client Bohemia. On turn 3 a target is picked for each human (the weakest AI owning a non-capital settlement next to its
-- land), and each human goes to war with its target at its own turn start, so only one call to arms is open at a time
-- (two at once left one unanswered on the rig, 2026-11-04). The human can then capture and gift (OCC-3).

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local HOST, CLIENT = "mk_fact_hre", "mk_fact_bohemia"
local SCRIPTS = { "mk1212_mp_testtrigger.lua", "common/mk1212_common.lua", "common/mk1212_mp_choice.lua",
	"common/mk1212_mp_send.lua", "common/mk1212_vassal_tracking.lua" }

local function world(opts)
	opts = opts or {}
	return {
		{ name = HOST, human = true, regions = { "r_hre_cap", "r_hre_2" }, allies = { CLIENT, "mk_fact_france" }, wars = opts.host_wars },
		{ name = CLIENT, human = true, regions = { "r_boh_cap" }, allies = { HOST } },
		{ name = "mk_fact_bavaria", regions = { "r_bav_cap", "r_bav_2", "r_bav_3" } },
		{ name = "mk_fact_saxony", regions = opts.saxony or { "r_sax_cap", "r_sax_2" } },
		{ name = "mk_fact_trier", regions = { "r_trier" } },
		{ name = "mk_fact_france", regions = { "r_fra_cap", "r_fra_2" } },
		{ name = "mk_fact_croatia", regions = { "r_cro_cap", "r_cro_2" } },
	}
end

local ADJACENCY = {
	r_hre_cap = { "r_trier", "r_bav_3", "r_fra_2" },
	r_hre_2 = { "r_sax_2" },
	r_boh_cap = { "r_bav_2", "r_cro_2", "r_sax_2" },
}

local function machine(opts)
	opts = opts or {}
	local m = Mock.new({ multiplayer = true, local_faction = opts.local_faction or HOST, new_game = opts.active ~= false,
		seed = 7, turn = 1, factions = opts.factions or world(opts), adjacency = opts.adjacency or ADJACENCY, missing_factions = { "nil" } })
	local env = Scenario.load(m, SCRIPTS)
	env.script_error = function(msg) table.insert(m.log, { "script_error", msg }) end
	if opts.tracer ~= false then
		env.MK1212_MP_TRACER_NOTE = function(...) table.insert(m.log, { "MK1212_MP_TRACER_NOTE", ... }) end
	end
	env.FACTIONS_TO_FACTIONS_VASSALIZED = { [CLIENT] = { "mk_fact_croatia" } }
	env.REGIONS_LIBERATION_FACTIONS = { r_bav_2 = "mk_fact_bavaria" }
	if opts.hre then env.mkHRE = opts.hre end
	if opts.active ~= false then env.MK1212_TESTTRIGGER_ACTIVE = true end
	if opts.saved then m.saved = opts.saved m.load() end
	return m, env
end

local function faction(m, key) return m.cm:model():world():faction_by_key(key) end

local function play(m, env, turn, order)
	m.set_turn(turn)
	for _, key in ipairs(order or { HOST, CLIENT, "mk_fact_bavaria", "mk_fact_france" }) do
		local f = faction(m, key)
		env.FACTION_TURN = key
		m.fire("FactionTurnStart", { faction = function() return f end })
		m.fire("FactionTurnEnd", { faction = function() return f end })
	end
end

local function notes(m, name)
	local out = {}
	for _, e in ipairs(m.log) do
		if e[1] == "MK1212_MP_TRACER_NOTE" and e[2] == "scenario" and (name == nil or e[3] == name) then
			table.insert(out, { select(3, unpack(e)) })
		end
	end
	return out
end

local function entries(log, name)
	local out = {}
	for _, e in ipairs(log) do
		if e[1] == name then table.insert(out, e) end
	end
	return out
end

-- Safety

test("added to an existing campaign (no turn 1 with the pack), it does nothing", function()
	local m, env = machine({ active = false })
	env.MK1212_TESTTRIGGER_ACTIVE = false
	play(m, env, 2)
	play(m, env, 3)
	eq(notes(m), {})
	eq(entries(m.log, "force_declare_war"), {})
end)

test("the HRE and Buffer States scenarios are gone: no HRE change, region transfer or liberation change on turns 1-8", function()
	local hre = { factions = { HOST, CLIENT }, factions_start = { HOST, CLIENT }, current_reform = 0, imperial_authority = 40,
		emperor_key = HOST, emperor_pretender_key = "nil", Set_Faction_State = function() error("puppet") end }
	local m, env = machine({ hre = hre })
	for turn = 1, 8 do play(m, env, turn) end
	eq({ hre.imperial_authority, hre.current_reform, hre.emperor_key }, { 40, 0, HOST })
	eq(entries(m.log, "transfer_region_to_faction"), {})
	eq(env.REGIONS_LIBERATION_FACTIONS, { r_bav_2 = "mk_fact_bavaria" })
	for _, name in ipairs({ "hre_state", "hre_reform_ready", "hre_election", "hre_last_reform_ready", "buffer_ready" }) do
		eq(notes(m, name), {}, name)
	end
end)

test("scenarios do not raise when the tracer is not installed", function()
	local m, env = machine({ tracer = false })
	for turn = 1, 4 do play(m, env, turn) end
	eq(#entries(m.log, "force_declare_war"), 2)
end)

-- Turn 3, occupation_ready

test("turn 3: each human goes to war with the weakest AI owning a non-capital settlement next to it, never an ally or vassal", function()
	local m, env = machine()
	play(m, env, 1)
	play(m, env, 2)
	eq(entries(m.log, "force_declare_war"), {})
	play(m, env, 3)
	eq(entries(m.log, "force_declare_war"), {
		{ "force_declare_war", HOST, "mk_fact_bavaria" },
		{ "force_declare_war", CLIENT, "mk_fact_saxony" },
	})
	eq(notes(m, "occupation_ready"), {
		{ "occupation_ready", "begin" },
		{ "occupation_ready", "human=" .. CLIENT, "region=r_sax_2", "owner=mk_fact_saxony", "owner_regions=2" },
		{ "occupation_ready", "human=" .. HOST, "region=r_bav_3", "owner=mk_fact_bavaria", "owner_regions=3" },
		{ "occupation_ready", "done" },
	})
	eq(notes(m, "occupation_war"), {
		{ "occupation_war", "human=" .. HOST, "owner=mk_fact_bavaria" },
		{ "occupation_war", "human=" .. CLIENT, "owner=mk_fact_saxony" },
	})
	play(m, env, 4)
	eq(#entries(m.log, "force_declare_war"), 2)
end)

test("turn 3: owners with as many regions are taken in region key order; an existing war is kept, not declared again", function()
	local m, env = machine({ saxony = { "r_sax_cap", "r_sax_2", "r_sax_3" }, host_wars = { "mk_fact_saxony" } })
	play(m, env, 3)
	eq(entries(m.log, "force_declare_war"), { { "force_declare_war", CLIENT, "mk_fact_bavaria" } })
	eq(notes(m, "occupation_ready")[2], { "occupation_ready", "human=" .. CLIENT, "region=r_bav_2", "owner=mk_fact_bavaria",
		"owner_regions=3" })
	eq(notes(m, "occupation_ready")[3], { "occupation_ready", "human=" .. HOST, "region=r_sax_2", "owner=mk_fact_saxony",
		"owner_regions=3" })
end)

test("turn 3: a human with no AI settlement next to it that qualifies is skipped and says so", function()
	local m, env = machine({ adjacency = { r_hre_cap = { "r_trier", "r_fra_2" }, r_boh_cap = { "r_bav_2" } } })
	play(m, env, 3)
	eq(entries(m.log, "force_declare_war"), { { "force_declare_war", CLIENT, "mk_fact_bavaria" } })
	eq(notes(m, "occupation_ready")[3], { "occupation_ready", "skipped", "human=" .. HOST, "no_target" })
end)

test("turn 3: an HRE member is a target only when no other owner qualifies", function()
	local m, env = machine({ hre = { factions = { HOST, CLIENT, "mk_fact_saxony" }, emperor_key = HOST } })
	play(m, env, 3)
	eq(entries(m.log, "force_declare_war"), {
		{ "force_declare_war", HOST, "mk_fact_saxony" },
		{ "force_declare_war", CLIENT, "mk_fact_bavaria" },
	})
end)

test("turn 3: never an owner allied with an ally of either human, a horde or an unowned region; a human with no region is skipped", function()
	local factions = world()
	factions[1].regions = {}
	table.insert(factions, { name = "mk_fact_poland", regions = { "r_pol_cap", "r_pol_2" }, allies = { "mk_fact_france" } })
	table.insert(factions, { name = "mk_fact_cumans", horde = true, regions = { "r_cum_cap", "r_cum_2" } })
	local m = Mock.new({ multiplayer = true, local_faction = HOST, new_game = true, seed = 7, turn = 1, factions = factions,
		adjacency = { r_boh_cap = { "r_pol_2", "r_cum_2", "r_empty", "r_bav_2" } }, abandoned = { "r_empty" }, missing_factions = { "nil" } })
	local env = Scenario.load(m, SCRIPTS)
	env.MK1212_MP_TRACER_NOTE = function(...) table.insert(m.log, { "MK1212_MP_TRACER_NOTE", ... }) end
	env.FACTIONS_TO_FACTIONS_VASSALIZED = {}
	env.MK1212_TESTTRIGGER_ACTIVE = true
	play(m, env, 3, { CLIENT, HOST })
	eq(entries(m.log, "force_declare_war"), { { "force_declare_war", CLIENT, "mk_fact_bavaria" } })
	eq(notes(m, "occupation_ready")[3], { "occupation_ready", "skipped", "human=" .. HOST, "no_target" })
end)

test("turn 3: each war comes at that human's own turn start, not before, so one call to arms is open at a time", function()
	local m, env = machine()
	m.set_turn(3)
	local function start(key)
		local f = faction(m, key)
		env.FACTION_TURN = key
		m.fire("FactionTurnStart", { faction = function() return f end })
	end
	start(HOST)
	eq(entries(m.log, "force_declare_war"), { { "force_declare_war", HOST, "mk_fact_bavaria" } })
	start("mk_fact_bavaria")
	eq(#entries(m.log, "force_declare_war"), 1)
	m.save()
	local m2, env2 = machine({ saved = m.saved }) -- a reload between the two turn starts keeps the pending war
	m2.set_turn(3)
	local f = faction(m2, CLIENT)
	env2.FACTION_TURN = CLIENT
	m2.fire("FactionTurnStart", { faction = function() return f end })
	eq(entries(m2.log, "force_declare_war"), { { "force_declare_war", CLIENT, "mk_fact_saxony" } })
	m2.fire("FactionTurnStart", { faction = function() return f end })
	eq(#entries(m2.log, "force_declare_war"), 1)
end)

test("turn 3: a target that became an ally, or is already at war with the human, gets no war at that human's turn start", function()
	for _, case in ipairs({ "allied", "war" }) do
		local m, env = machine()
		m.set_turn(3)
		local function start(key)
			local f = faction(m, key)
			env.FACTION_TURN = key
			m.fire("FactionTurnStart", { faction = function() return f end })
		end
		start(HOST)
		if case == "allied" then m.set_allied(CLIENT, "mk_fact_saxony", true) else m.set_war(CLIENT, "mk_fact_saxony", true) end
		start(CLIENT)
		eq(entries(m.log, "force_declare_war"), { { "force_declare_war", HOST, "mk_fact_bavaria" } }, case)
		eq(notes(m, "occupation_war")[2], { "occupation_war", "skipped", "human=" .. CLIENT, "owner=mk_fact_saxony" }, case)
	end
end)

test("a save and load keeps the pack active and the scenario done", function()
	local m, env = machine({ active = false })
	env.MK1212_TESTTRIGGER_ACTIVE = false
	play(m, env, 1)
	play(m, env, 3)
	m.save()
	local m2, env2 = machine({ active = false, saved = m.saved })
	eq(env2.MK1212_TESTTRIGGER_ACTIVE, true)
	eq(env2.MK1212_TESTTRIGGER_DONE.occupation_ready, true)
	play(m2, env2, 3)
	eq(notes(m2, "occupation_ready"), {})
	eq(entries(m2.log, "force_declare_war"), {})
end)

test("both machines give the same log and draws, with either local faction and either human moving first", function()
	local function run(local_faction, order)
		local m, env = machine({ local_faction = local_faction })
		for turn = 1, 4 do play(m, env, turn, order) end
		return m
	end
	local a = run(HOST, { HOST, CLIENT, "mk_fact_bavaria" })
	local b = run(CLIENT, { HOST, CLIENT, "mk_fact_bavaria" })
	eq(a.log, b.log)
	eq(a.draws, b.draws)
	local c = run(HOST, { CLIENT, HOST, "mk_fact_bavaria" })
	local d = run(CLIENT, { CLIENT, HOST, "mk_fact_bavaria" })
	eq(c.log, d.log)
	local function wars(log)
		local out = {}
		for _, e in ipairs(entries(log, "force_declare_war")) do table.insert(out, e[2] .. ">" .. e[3]) end
		table.sort(out)
		return out
	end
	eq(wars(c.log), wars(a.log)) -- the same wars, each at its own human's turn start
end)
