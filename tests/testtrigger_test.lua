-- Test-trigger pack (src-testtrigger): the Buffer States test campaign (notes/TEST_CAMPAIGN.md). Host plays the HRE,
-- client Bohemia. On turn 2 each human gets one AI region next to its land, and that region's liberation faction is
-- pointed at a faction that exists but is dead, so the human's release button shows there (BUFF-4).

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local HOST, CLIENT = "mk_fact_hre", "mk_fact_bohemia"
local SCRIPTS = { "mk1212_mp_testtrigger.lua", "common/mk1212_common.lua", "common/mk1212_mp_choice.lua",
	"common/mk1212_mp_send.lua", "common/mk1212_vassal_tracking.lua", "mechanics/mechanics_buffer_states.lua" }

-- opts.owners = { [region] = faction } moves a region, as after the scenario's transfer.
local function world(opts)
	opts = opts or {}
	local factions = {
		{ name = HOST, human = true, regions = { "r_hre_cap" } },
		{ name = CLIENT, human = true, regions = { "r_boh_cap" } },
		{ name = "mk_fact_bavaria", regions = { "r_bav_cap", "r_bav_2", "r_bav_3" }, sieges = opts.sieges },
		{ name = "mk_fact_saxony", regions = { "r_sax_cap", "r_sax_2" } },
		{ name = "mk_fact_trier", regions = { "r_trier" } },
		{ name = "mk_fact_france", regions = { "r_fra_cap", "r_fra_2" } },
		{ name = "mk_fact_bosnia" },
		{ name = "mk_fact_granada" },
		{ name = "mk_fact_leon" },
	}
	for region, owner in pairs(opts.owners or {}) do
		for _, f in ipairs(factions) do
			for i = #(f.regions or {}), 1, -1 do
				if f.regions[i] == region then table.remove(f.regions, i) end
			end
			if f.name == owner then table.insert(f.regions, region) end
		end
	end
	return factions
end

local ADJACENCY = {
	r_hre_cap = { "r_trier", "r_bav_cap", "r_bav_3" },
	r_boh_cap = { "r_sax_2", "r_bav_2" },
}

local function machine(opts)
	opts = opts or {}
	local m = Mock.new({ multiplayer = true, local_faction = opts.local_faction or HOST, new_game = opts.active ~= false,
		seed = 7, turn = 1, queue_forces = true, factions = opts.factions or world(opts), adjacency = opts.adjacency or ADJACENCY,
		missing_factions = { "nil", "mk_fact_florence" } })
	local env = Scenario.load(m, SCRIPTS)
	env.script_error = function(msg) table.insert(m.log, { "script_error", msg }) end
	if opts.tracer ~= false then
		env.MK1212_MP_TRACER_NOTE = function(...) table.insert(m.log, { "MK1212_MP_TRACER_NOTE", ... }) end
	end
	local stub
	stub = setmetatable({}, { __index = function(_, method)
		if method == "Position" then return function() return 0, 0 end end
		if method == "Visible" then return function() return true end end
		if method == "SetVisible" and opts.shown then return function(_, value) table.insert(opts.shown, value) return stub end end
		return function() return stub end
	end })
	env.UIComponent = function() return stub end
	m.cm.ui_root = function() return stub end
	env.UI_LOCALISATION = setmetatable({}, { __index = function(_, k) return k end })
	env.Get_DFN_Localisation = function(key) return key end
	env.FACTIONS_DFN_LEVEL = {}
	env.FACTIONS_TO_FACTIONS_VASSALIZED = {}
	env.REGIONS_LIBERATION_FACTIONS = opts.liberation or { r_bav_2 = "mk_fact_bavaria", r_bav_3 = "mk_fact_bavaria",
		r_sax_2 = "mk_fact_saxony", r_fra_2 = "mk_fact_france" }
	env.BUFFER_STATE_SPEAR_UNITS = { mk_fact_bosnia = "spear_bos", mk_fact_granada = "spear_gra", mk_fact_leon = "spear_leo" }
	if opts.hre then env.mkHRE = opts.hre end
	if opts.active ~= false then env.MK1212_TESTTRIGGER_ACTIVE = true end
	if opts.saved then m.saved = opts.saved m.load() end
	return m, env
end

local function faction(m, key) return m.cm:model():world():faction_by_key(key) end

local function turn_start(m, env, key)
	local f = faction(m, key)
	env.FACTION_TURN = key
	m.fire("FactionTurnStart", { faction = function() return f end })
end

local function play(m, env, turn, order)
	m.set_turn(turn)
	for _, key in ipairs(order or { HOST, CLIENT, "mk_fact_bavaria", "mk_fact_france" }) do
		turn_start(m, env, key)
		local f = faction(m, key)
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
	eq(entries(m.log, "transfer_region_to_faction"), {})
	eq(env.REGIONS_LIBERATION_FACTIONS.r_bav_2, "mk_fact_bavaria")
end)

test("the HRE scenarios are gone: no authority, puppet, election or pretender change on turns 1-8", function()
	local hre = { factions = { HOST, CLIENT }, factions_start = { HOST, CLIENT }, current_reform = 0, imperial_authority = 40,
		emperor_key = HOST, emperor_pretender_key = "nil", Set_Faction_State = function() error("puppet") end }
	local m, env = machine({ hre = hre })
	for turn = 1, 8 do play(m, env, turn) end
	eq({ hre.imperial_authority, hre.current_reform, hre.emperor_key }, { 40, 0, HOST })
	for _, name in ipairs({ "hre_state", "hre_reform_ready", "hre_decree_ready", "hre_election", "hre_new_emperor_decree_ready",
		"hre_pretender", "hre_last_reform_ready" }) do
		eq(notes(m, name), {}, name)
	end
end)

test("scenarios do not raise when the tracer is not installed", function()
	local m, env = machine({ tracer = false })
	for turn = 1, 4 do play(m, env, turn) end
	eq(#entries(m.log, "transfer_region_to_faction"), 2)
end)

-- Turn 2, buffer_ready

test("turn 2: each human gets an AI region next to its land, never an AI capital, and its liberation faction is a dead one", function()
	local m, env = machine()
	play(m, env, 1)
	eq(entries(m.log, "transfer_region_to_faction"), {})
	play(m, env, 2)
	eq(entries(m.log, "transfer_region_to_faction"), {
		{ "transfer_region_to_faction", "r_bav_2", CLIENT },
		{ "transfer_region_to_faction", "r_bav_3", HOST },
	})
	eq(env.REGIONS_LIBERATION_FACTIONS.r_bav_2, "mk_fact_bosnia")
	eq(env.REGIONS_LIBERATION_FACTIONS.r_bav_3, "mk_fact_granada")
	eq(notes(m, "buffer_ready"), {
		{ "buffer_ready", "begin" },
		{ "buffer_ready", "human=" .. CLIENT, "region=r_bav_2", "from=mk_fact_bavaria", "liberation=mk_fact_bosnia", "adjacent=true" },
		{ "buffer_ready", "human=" .. HOST, "region=r_bav_3", "from=mk_fact_bavaria", "liberation=mk_fact_granada", "adjacent=true" },
		{ "buffer_ready", "done" },
	})
	play(m, env, 3)
	eq(#entries(m.log, "transfer_region_to_faction"), 2)
end)

test("turn 2: a region under siege is skipped; with no AI region next to a human, the first one anywhere is used", function()
	local m, env = machine({ sieges = { r_bav_2 = true }, adjacency = { r_boh_cap = { "r_bav_2" } } })
	play(m, env, 2)
	eq(entries(m.log, "transfer_region_to_faction"), {
		{ "transfer_region_to_faction", "r_bav_3", CLIENT },
		{ "transfer_region_to_faction", "r_fra_2", HOST },
	})
	eq(notes(m, "buffer_ready")[3], { "buffer_ready", "human=" .. HOST, "region=r_fra_2", "from=mk_fact_france",
		"liberation=mk_fact_granada", "adjacent=false" })
end)

test("turn 2: a liberation faction that is missing, alive or an HRE starting member before reform 9 is not used", function()
	local hre = { factions = { HOST, CLIENT, "mk_fact_bosnia" }, factions_start = { HOST, CLIENT, "mk_fact_bosnia" }, current_reform = 0 }
	local factions = world()
	factions[9] = { name = "mk_fact_leon", regions = { "r_leon" } }
	local m, env = machine({ hre = hre, factions = factions })
	play(m, env, 2)
	eq(entries(m.log, "transfer_region_to_faction"), { { "transfer_region_to_faction", "r_bav_2", CLIENT } })
	eq(env.REGIONS_LIBERATION_FACTIONS.r_bav_2, "mk_fact_granada")
	eq(notes(m, "buffer_ready")[3], { "buffer_ready", "skipped", "human=" .. HOST, "no_dead_faction" })
end)

test("the release then passes BUFF-4's own check: a spawned army of the dead faction, made the human's vassal", function()
	local m, env = machine()
	play(m, env, 2)
	m.save()
	local m2, env2 = machine({ saved = m.saved, owners = { r_bav_2 = CLIENT } })
	eq(env2.REGIONS_LIBERATION_FACTIONS.r_bav_2, "mk_fact_bosnia")
	env2.FACTION_TURN = CLIENT
	env2.Buffer_State_MP_Release(CLIENT, { region = "r_bav_2" })
	local spawned = entries(m2.log, "create_force")
	eq(#spawned, 1)
	eq({ spawned[1][2], spawned[1][3], spawned[1][4] }, { "mk_fact_bosnia", "spear_bos,spear_bos,spear_bos,spear_bos", "r_bav_2" })
	eq(entries(m2.log, "force_make_vassal"), { { "force_make_vassal", CLIENT, "mk_fact_bosnia" } })
end)

test("the release button then shows on that settlement for its owner on its turn, with TWASE, and only then", function()
	local m, env = machine()
	play(m, env, 2)
	m.save()
	local function shown(local_faction, twase)
		local seen = {}
		local m2, env2 = machine({ saved = m.saved, owners = { r_bav_2 = CLIENT }, local_faction = local_faction, shown = seen })
		env2.MP_Send_Available = function() return twase end
		env2.FACTION_TURN = CLIENT
		local region = m2.cm:model():world():region_manager():region_by_key("r_bav_2")
		env2.OnSettlementSelected_Buffer({ garrison_residence = function() return { region = function() return region end } end })
		for _, v in ipairs(seen) do
			if v == true then return true end
		end
		return false
	end
	eq(shown(CLIENT, true), true)
	eq(shown(HOST, true), false)
	eq(shown(CLIENT, false), false)
end)

test("an unowned region is never picked, and a human with no region still gets one", function()
	local factions = world()
	factions[1].regions = {}
	local m = Mock.new({ multiplayer = true, local_faction = CLIENT, new_game = true, seed = 7, turn = 1, factions = factions,
		adjacency = ADJACENCY, abandoned = { "r_aaa_empty" }, missing_factions = { "nil" } })
	local env = Scenario.load(m, SCRIPTS)
	env.MK1212_MP_TRACER_NOTE = function(...) table.insert(m.log, { "MK1212_MP_TRACER_NOTE", ... }) end
	env.REGIONS_LIBERATION_FACTIONS = {}
	env.MK1212_TESTTRIGGER_ACTIVE = true
	play(m, env, 2, { CLIENT, "mk_fact_bavaria" })
	eq(entries(m.log, "transfer_region_to_faction"), {
		{ "transfer_region_to_faction", "r_bav_2", CLIENT },
		{ "transfer_region_to_faction", "r_bav_3", HOST },
	})
	eq(notes(m, "buffer_ready")[3][6], "adjacent=false")
end)

test("a save and load keeps the pack active, the scenario done and the liberation factions it set", function()
	local m, env = machine({ active = false })
	env.MK1212_TESTTRIGGER_ACTIVE = false
	play(m, env, 1)
	play(m, env, 2)
	m.save()
	local m2, env2 = machine({ active = false, saved = m.saved })
	eq(env2.MK1212_TESTTRIGGER_ACTIVE, true)
	eq(env2.MK1212_TESTTRIGGER_DONE.buffer_ready, true)
	eq({ env2.REGIONS_LIBERATION_FACTIONS.r_bav_2, env2.REGIONS_LIBERATION_FACTIONS.r_bav_3 }, { "mk_fact_bosnia", "mk_fact_granada" })
	play(m2, env2, 2)
	eq(notes(m2, "buffer_ready"), {})
	eq(entries(m2.log, "transfer_region_to_faction"), {})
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
	eq(entries(c.log, "transfer_region_to_faction"), entries(a.log, "transfer_region_to_faction"))
end)
