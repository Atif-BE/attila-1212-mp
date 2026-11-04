-- HRE slice B (notes/mechanics/hre/MP_PLAN.md): the panel is view only in MP, old MP saves set HRE up once,
-- and a whole campaign stretch with HRE on gives the same result on every machine.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local SCRIPTS = { "common/mk1212_common.lua", "common/mk1212_vassal_tracking.lua", "common/mk1212_mp_choice.lua", "mechanics/hre/mechanics_hre.lua" }
local MEMBERS = { "mk_fact_hre", "mk_fact_bavaria", "mk_fact_saxony", "mk_fact_bohemia", "mk_fact_trier", "mk_fact_austria",
	"mk_fact_milan", "mk_fact_genoa", "mk_fact_pisa", "mk_fact_verona", "mk_fact_savoy" }

-- UI component that records text and state, and answers Position and friends with numbers as the game does.
local function ui_stub(record)
	local stub = {}
	return setmetatable(stub, { __index = function(_, method)
		if method == "Position" or method == "Bounds" then return function() return 0, 0 end end
		if method == "ChildCount" then return function() return 0 end end
		if method == "Id" then return function() return "HRE_Panel" end end
		if method == "CurrentState" then return function() return "active" end end
		if method == "GetStateText" or method == "GetTooltipText" then return function() return "" end end
		return function(_, ...)
			if method == "SetStateText" or method == "SetTooltipText" or method == "SetState" then
				table.insert(record, { method, (...) })
			end
			return stub
		end
	end })
end

local function machine(opts)
	opts = opts or {}
	local humans = opts.humans or { mk_fact_bavaria = true, mk_fact_saxony = true }
	local factions = {}
	for i, key in ipairs(MEMBERS) do
		local region = "att_reg_" .. i
		if opts.dead and opts.dead[key] then region = nil end
		table.insert(factions, { name = key, human = humans[key], regions = { region }, treasury = humans[key] and 1 or 5000 - i * 100,
			leader_cqi = not (opts.no_leader and opts.no_leader[key]) and 100 + i or nil })
	end
	table.insert(factions, { name = "mk_fact_sicily", human = humans.mk_fact_sicily, regions = { "r_sicily" }, religion = "att_rel_chr_catholic", leader_cqi = 900 })
	table.insert(factions, { name = "mk_fact_france", human = humans.mk_fact_france, regions = { "r_france" }, leader_cqi = 901 })
	local m = Mock.new({ multiplayer = opts.multiplayer ~= false, local_faction = opts.local_faction or "mk_fact_bavaria",
		new_game = opts.new_game == true, seed = opts.seed or 7, turn = opts.turn, factions = factions, stances = opts.stances,
		abandoned = opts.abandoned, missing_factions = { "nil" } })
	local env = Scenario.load(m, SCRIPTS)
	env.FACTIONS_DFN_LEVEL = setmetatable({}, { __index = function() return 1 end })
	env.FACTIONS_TO_FACTIONS_VASSALIZED = {}
	env.FACTION_EXCOMMUNICATED = {}
	env.mkHRE.factions_start = env.DeepCopy(MEMBERS)
	env.mkHRE.factions_to_states_start = { mk_fact_hre = "emperor", mk_fact_bavaria = "neutral", mk_fact_saxony = "loyal", mk_fact_bohemia = "discontent" }
	env.mkHRE.elector_votes_start = {}
	env.mkHRE.historical_electors = { "mk_fact_bohemia", "mk_fact_trier" }
	env.mkHRE.regions = opts.regions or { "att_reg_1", "att_reg_2", "att_reg_3", "att_reg_4", "att_reg_5", "att_reg_6" }
	env.mkHRE.frankfurt_region_key = "att_reg_4"
	env.mkHRE.regions_to_images = setmetatable({}, { __index = function(_, k) return k end })
	env.mkHRE.region_image_faction_pip_locations = setmetatable({}, { __index = function() return { 0, 0 } end })
	env.errors = {}
	env.DebugLog = function(msg)
		if msg:find("Error") or msg:find("failed") then table.insert(env.errors, msg) end
	end
	env.ui = {}
	env.UIComponent = function() return ui_stub(env.ui) end
	env.UI_LOCALISATION = setmetatable({}, { __index = function(_, k) return k end })
	env.REGIONS_NAMES_LOCALISATION = setmetatable({}, { __index = function(_, k) return k end })
	env.NAMES_TO_LOCALISATION = {}
	env.FACTIONS_WITH_IMAGES = {}
	env.FACTIONS_WITH_LEADER_IMAGES = {}
	env.POPULATION_REGIONS_POPULATIONS = {} -- always set at require time in game
	env.POPULATION_FACTION_TOTAL_POPULATIONS = {}
	env.Round_Number_Text = tostring
	env.Get_DFN_Localisation = function(key) return key end
	env.Does_Faction_Border_Faction = function() return true end
	env.DFN_Enable_Forming_Kingdoms = function() end
	env.DFN_Disable_Forming_Kingdoms = function() end
	env.DFN_Refresh_Faction_Name = function() end
	env.Refresh_Region_Growths_Population = function() table.insert(m.log, { "Refresh_Region_Growths_Population" }) end
	env.Apply_Region_Economy_Factionwide = function(f) table.insert(m.log, { "Apply_Region_Economy_Factionwide", f:name() }) end
	return m, env
end

local function faction(m, key) return m.cm:model():world():faction_by_key(key) end

local function turn_start(m, env, key)
	local f = faction(m, key)
	env.FACTION_TURN = key
	m.fire("FactionTurnStart", { faction = function() return f end })
end

local function turn_end(m, key)
	local f = faction(m, key)
	m.fire("FactionTurnEnd", { faction = function() return f end })
end

local function click(m, name) m.fire("ComponentLClickUp", { string = name, component = {} }) end
local function hover(m, name) m.fire("ComponentMouseOn", { string = name, component = {} }) end

local function has(record, method, value)
	for _, e in ipairs(record) do
		if e[1] == method and (value == nil or e[2] == value) then return true end
	end
	return false
end

local function count(log, name)
	local n = 0
	for _, e in ipairs(log) do
		if e[1] == name then n = n + 1 end
	end
	return n
end

local function ui_machine(opts)
	opts = opts or {}
	opts.new_game = true
	local m, env = machine(opts)
	env.Add_HRE_Listeners()
	click(m, "button_hre")
	return m, env
end

local MP_TOOLTIP = "In multiplayer this needs TWASE on every player's PC."
local REFORM_BUTTON = "hre_reform_kufursten_Reform_Button"

-- HREU-1, HREL-3, HRED-1, HRER-1, HRER-2: clicks.

test("HREU-1: in MP the panel's vote, decree and reform buttons change nothing", function()
	local function state(m, env)
		return { votes = env.DeepCopy(env.mkHRE.elector_votes), reform_votes = env.DeepCopy(env.mkHRE.reforms_votes),
			decree = env.mkHRE.active_decree, reform = env.mkHRE.current_reform, authority = env.mkHRE.imperial_authority }
	end
	for _, local_faction in ipairs({ "mk_fact_bavaria", "mk_fact_hre" }) do
		local m, env = ui_machine({ local_faction = local_faction })
		env.mkHRE.imperial_authority = 100
		env.mkHRE.emperor_key = local_faction
		env.mkHRE.reforms_votes = { "mk_fact_saxony", "mk_fact_trier", "mk_fact_genoa", "mk_fact_pisa", "mk_fact_milan" }
		local log, draws, before = #m.log, #m.draws, state(m, env)
		-- Another faction is selected, so the vote buttons have someone to act on.
		click(m, "mk_fact_saxony_logo")
		env.mkHRE.elector_votes.mk_fact_saxony = "mk_fact_trier"
		before = state(m, env)
		for _, name in ipairs({ "button_vote", "button_back_candidate", "button_decree_1", REFORM_BUTTON }) do click(m, name) end
		eq(state(m, env), before)
		eq(#m.log, log)
		eq(#m.draws, draws)
		eq(env.errors, {})
	end
end)

test("HREU-1: SP's buttons still act", function()
	local m, env = ui_machine({ multiplayer = false, humans = { mk_fact_hre = true }, local_faction = "mk_fact_hre" })
	click(m, "button_decree_1")
	eq(env.mkHRE.active_decree, "hre_decree_imperial_levies")
	env.mkHRE.imperial_authority = 100
	click(m, REFORM_BUTTON)
	eq(env.mkHRE.current_reform, 1)
end)

test("HREU-1, HREU-4: in MP without TWASE the buttons say TWASE is needed, and decrees keep their effects text", function()
	local m, env = ui_machine()
	for _, name in ipairs({ "button_vote", "button_back_candidate", REFORM_BUTTON }) do
		env.ui = {}
		hover(m, name)
		ok(has(env.ui, "SetTooltipText", MP_TOOLTIP), name)
	end
	env.ui = {}
	hover(m, "button_decree_1")
	eq(#env.ui, 1)
	ok(env.ui[1][2]:find("Muster Imperial Levies", 1, true) and env.ui[1][2]:find(MP_TOOLTIP, 1, true), env.ui[1][2])
end)

test("HREU-1: SP's tooltips are unchanged", function()
	local m, env = ui_machine({ multiplayer = false, humans = { mk_fact_bavaria = true } })
	hover(m, "button_vote")
	ok(has(env.ui, "SetTooltipText", "hre_button_vote_tooltip"), "vote tooltip")
	ok(not has(env.ui, "SetTooltipText", MP_TOOLTIP), "MP tooltip in SP")
end)

test("In MP the panel opens, moves between factions and closes with no state change", function()
	local m, env = ui_machine()
	local log, draws = #m.log, #m.draws
	click(m, "mk_fact_saxony_logo")
	click(m, "att_reg_1_logo")
	hover(m, "mk_fact_saxony_logo")
	click(m, "button_close")
	eq(#m.log, log)
	eq(#m.draws, draws)
end)

-- HREU-2: another human's turn end.

test("HREU-2: in MP another human ending their turn leaves this player's panel alone", function()
	local m, env = ui_machine({ local_faction = "mk_fact_bavaria" })
	env.ui = {}
	turn_end(m, "mk_fact_saxony")
	ok(not has(env.ui, "SetState", "inactive"), "button disabled by the other player's turn end")
	turn_end(m, "mk_fact_bavaria")
	ok(has(env.ui, "SetState", "inactive"), "own turn end no longer closes the panel")
end)

-- HREU-3: the panel writing display state.

test("HREU-3: opening the panel in MP does not write the regnal numbers", function()
	local m, env = machine()
	env.mkHRE.emperors_names_numbers = {}
	env.Add_HRE_Listeners()
	click(m, "button_hre")
	eq(env.mkHRE.emperors_names_numbers, {})
	local sp, sp_env = machine({ multiplayer = false, humans = { mk_fact_bavaria = true } })
	sp_env.mkHRE.emperors_names_numbers = {}
	sp_env.Add_HRE_Listeners()
	click(sp, "button_hre")
	eq(sp_env.mkHRE.emperors_names_numbers, { names_name_mock = 1 })
end)

-- The panel's Population fields: Population is off in MP.

test("In MP the panel shows no population, as Population is off", function()
	local m, env = ui_machine()
	ok(not has(env.ui, "SetStateText", "nil"), "shows 'nil' as a population")
	ok(not has(env.ui, "SetStateText", "population_prefix_no_space"), "population label shown")
	env.ui = {}
	hover(m, "att_reg_1_logo")
	eq(#env.ui, 1)
	ok(not env.ui[1][2]:find("hre_region_tooltip_pt2", 1, true), env.ui[1][2])
end)

test("SP's panel still shows population", function()
	local m, env = ui_machine({ multiplayer = false, humans = { mk_fact_bavaria = true } })
	ok(has(env.ui, "SetStateText", "population_prefix_no_space"), "population label missing")
	env.ui = {}
	hover(m, "att_reg_1_logo")
	ok(env.ui[1][2]:find("hre_region_tooltip_pt2", 1, true), env.ui[1][2])
end)

-- Old MP saves.

local function old_save(opts)
	opts = opts or {}
	opts.turn = opts.turn or 30
	local m, env = machine(opts)
	return m, env
end

test("An old MP save with no HRE state sets HRE up once, the same on every machine", function()
	local function run(local_faction)
		local m, env = old_save({ local_faction = local_faction })
		env.mkHRE.elector_votes_start = { mk_fact_saxony = "mk_fact_hre" }
		env.Add_HRE_Listeners()
		return m, env
	end
	local a, env_a = run("mk_fact_bavaria")
	local b, env_b = run("mk_fact_saxony")
	eq(env_a.mkHRE.factions, MEMBERS)
	eq(env_a.mkHRE.factions_to_states.mk_fact_hre, "emperor")
	eq(#env_a.mkHRE.regions_in_empire, 6)
	eq(env_a.mkHRE.regions_in_empire, env_b.mkHRE.regions_in_empire)
	eq(env_a.mkHRE.reforms_votes, { "mk_fact_bavaria", "mk_fact_saxony", "mk_fact_trier", "mk_fact_austria", "mk_fact_milan",
		"mk_fact_genoa", "mk_fact_pisa", "mk_fact_verona", "mk_fact_savoy" }) -- as a new campaign: humans count, the emperor and Bohemia (discontent) do not
	eq(env_b.mkHRE.reforms_votes, env_a.mkHRE.reforms_votes)
	eq(env_a.mkHRE.elector_votes.mk_fact_saxony, "mk_fact_hre")
	eq(a.log, b.log)
	eq(a.draws, b.draws)
end)

test("An old MP save gets the event timer, so a human emperor's events start", function()
	local m, env = old_save({ humans = { mk_fact_hre = true, mk_fact_saxony = true }, local_faction = "mk_fact_hre" })
	env.Add_HRE_Listeners()
	for turn = 31, 40 do
		m.set_turn(turn)
		turn_start(m, env, "mk_fact_hre")
	end
	ok(count(m.log, "trigger_dilemma") >= 1, "no event in ten turns")
end)

test("An old MP save's setup does not run again on the next load", function()
	local m, env = old_save()
	env.Add_HRE_Listeners()
	env.mkHRE.factions = { "mk_fact_hre", "mk_fact_bavaria" }
	m.save()
	local m2, env2 = old_save()
	m2.saved = m.saved
	m2.load()
	env2.Add_HRE_Listeners()
	eq(env2.mkHRE.factions, { "mk_fact_hre", "mk_fact_bavaria" })
end)

test("A new MP campaign counts as set up, so its first reload does not set it up again", function()
	local m, env = machine({ new_game = true })
	env.Add_HRE_Listeners()
	env.mkHRE.factions = { "mk_fact_hre", "mk_fact_bavaria" }
	m.save()
	local m2, env2 = old_save()
	m2.saved = m.saved
	m2.load()
	env2.Add_HRE_Listeners()
	eq(env2.mkHRE.factions, { "mk_fact_hre", "mk_fact_bavaria" })
end)

test("An old MP save with an abandoned HRE region still sets up", function()
	local m, env = old_save({ abandoned = { "r_abandoned" }, regions = { "att_reg_1", "r_abandoned", "att_reg_2" } })
	env.Add_HRE_Listeners()
	eq(env.mkHRE.regions_in_empire, { "att_reg_1", "att_reg_2" })
end)

test("An old MP save whose emperor is dead plays on, the same on every machine", function()
	local function run(local_faction)
		local m, env = old_save({ local_faction = local_faction, dead = { mk_fact_hre = true }, regions = { "att_reg_2", "att_reg_3" } })
		env.Add_HRE_Listeners()
		env.mkHRE.emperor_pretender_key = "nil"
		turn_start(m, env, "mk_fact_bavaria")
		return m, env
	end
	local a, env_a = run("mk_fact_bavaria")
	local b, env_b = run("mk_fact_saxony")
	eq(env_a.mkHRE.emperor_key, env_b.mkHRE.emperor_key)
	ok(env_a.mkHRE.emperor_key ~= "mk_fact_hre", "the dead emperor stayed (HREF-8)")
	eq(a.log, b.log)
	eq(env_a.errors, {})
end)

-- HREF-8, HREL-5: a dead emperor with no pretender is replaced by election.

local function dead_emperor(opts)
	opts = opts or {}
	opts.new_game = true
	opts.dead = { mk_fact_hre = true }
	opts.regions = { "att_reg_2", "att_reg_3", "att_reg_4" }
	local m, env = machine(opts)
	env.mkHRE.factions_to_states_start.mk_fact_trier = "loyal" -- an AI loyalist votes while the emperor is dead (HREL-5)
	env.Add_HRE_Listeners()
	env.mkHRE.emperor_replacement_cooldown = 0
	env.mkHRE.emperor_pretender_key = "nil"
	return m, env
end

test("HREF-8: a dead emperor with no pretender is replaced at a human's turn start, the same on every machine", function()
	local function run(local_faction)
		local m, env = dead_emperor({ local_faction = local_faction })
		turn_start(m, env, "mk_fact_bavaria")
		return m, env
	end
	local a, env_a = run("mk_fact_bavaria")
	local b, env_b = run("mk_fact_saxony")
	ok(env_a.mkHRE.emperor_key ~= "mk_fact_hre", "the dead emperor stayed")
	ok(env_a.HasValue(env_a.mkHRE.factions, env_a.mkHRE.emperor_key), "the new emperor is not a member: " .. tostring(env_a.mkHRE.emperor_key))
	eq(env_a.mkHRE.election_in_progress, false)
	eq(env_a.mkHRE.emperor_key, env_b.mkHRE.emperor_key)
	eq_log(a.log, b.log)
	eq_log(a.draws, b.draws)
	eq(env_a.errors, {})
end)

test("HREF-8: in SP a dead emperor is replaced too, and the next election is not blocked", function()
	local m, env = dead_emperor({ multiplayer = false, humans = { mk_fact_bavaria = true } })
	turn_start(m, env, "mk_fact_bavaria")
	ok(env.mkHRE.emperor_key ~= "mk_fact_hre", "the dead emperor stayed")
	eq(env.mkHRE.election_in_progress, false)
	eq(env.errors, {})
end)

test("HREL-5: a loyal elector votes for the strongest loyalist while the emperor is dead", function()
	local m, env = dead_emperor()
	env.mkHRE.elector_votes.mk_fact_trier = nil
	env.mkHRE:Check_Faction_Votes_HRE_Elections("mk_fact_trier")
	ok(env.mkHRE.elector_votes.mk_fact_trier ~= nil, "no vote cast")
	eq(env.errors, {})
end)

test("HREF-8: the panel opens while the emperor's faction has no leader, and records no name for him", function()
	for _, mp in ipairs({ false, true }) do
		local m, env = machine({ new_game = true, multiplayer = mp, humans = { mk_fact_bavaria = true }, no_leader = { mk_fact_hre = true } })
		env.Add_HRE_Listeners()
		env.mkHRE:OpenHREPanel()
		eq(env.mkHRE.emperors_names_numbers[""], nil)
	end
end)

test("HRE-3: reform votes do not depend on cm:is_new_game(), which can differ between machines after a save", function()
	local function run(saved_here)
		local stances = { ["mk_fact_bavaria|mk_fact_hre"] = -2 }
		local m, env = machine({ new_game = true, stances = stances })
		env.Add_HRE_Listeners()
		if saved_here then m.cm.is_new_game = function() return false end end
		m.set_turn(3)
		for _, key in ipairs({ "mk_fact_hre", "mk_fact_bavaria", "mk_fact_saxony" }) do turn_start(m, env, key) end
		return env.mkHRE.reforms_votes
	end
	eq(run(true), run(false))
end)

test("HRE-3: a UI error on one machine at boot leaves the HRE state, and later mechanics, as on the others", function()
	local m, env = machine({ new_game = true })
	local reported = {}
	env.script_error = function(msg) table.insert(reported, msg) end
	env.CreateHREPanel = function() error("no panel on this machine") end
	env.Add_HRE_Listeners() -- would raise out of Mechanic_Initializer
	eq(env.mkHRE.mp_started, true)
	eq(env.mkHRE.factions, MEMBERS)
	eq(#reported, 1)
	ok(reported[1]:find("no panel on this machine", 1, true), reported[1])
end)

test("HREF-9: a human pretender is asked once, at their own turn start, whatever the emperor's turns do", function()
	local m, env = machine({ new_game = true, humans = { mk_fact_sicily = true, mk_fact_saxony = true }, local_faction = "mk_fact_saxony" })
	env.FACTION_EXCOMMUNICATED.mk_fact_hre = true
	env.Add_HRE_Listeners()
	env.mkHRE.emperor_pretender_key = "nil"
	turn_start(m, env, "mk_fact_hre")
	eq(env.mkHRE.mp_pretender_offer, "mk_fact_sicily")
	eq(count(m.log, "trigger_dilemma"), 0)
	turn_start(m, env, "mk_fact_sicily")
	eq(count(m.log, "trigger_dilemma"), 1)
	for turn = 2, 5 do
		m.set_turn(turn)
		turn_start(m, env, "mk_fact_hre")
		turn_start(m, env, "mk_fact_sicily")
	end
	eq(count(m.log, "trigger_dilemma"), 1)
	eq(env.errors, {})
end)

test("HREF-9: an offer answered late, after counting as lost, changes nothing; a new offer can then be made", function()
	local m, env = machine({ new_game = true, humans = { mk_fact_sicily = true, mk_fact_saxony = true }, local_faction = "mk_fact_saxony" })
	env.Add_HRE_Listeners()
	env.mkHRE.emperor_pretender_key = "nil"
	env.mkHRE.mp_pretender_offer = "mk_fact_sicily"
	env.mkHRE.mp_pretender_offer_turn = 1
	m.set_turn(1 + env.MP_CHOICE_LOST_TURNS)
	turn_start(m, env, "mk_fact_sicily")
	eq(env.mkHRE.mp_pretender_offer, "nil")
	local f = faction(m, "mk_fact_sicily")
	m.fire("DilemmaChoiceMadeEvent", { faction = function() return f end, dilemma = function() return "mk_dilemma_hre_pretender_nomination" end, choice = function() return 0 end })
	eq(env.mkHRE.emperor_pretender_key, "nil")
end)

test("HREF-9: a pending offer survives a save and load", function()
	local m, env = machine({ new_game = true })
	env.Add_HRE_Listeners()
	env.mkHRE.mp_pretender_offer = "mk_fact_sicily"
	env.mkHRE.mp_pretender_offer_turn = 4
	m.save()
	local m2, env2 = machine()
	m2.saved = m.saved
	m2.load()
	eq(env2.mkHRE.mp_pretender_offer, "mk_fact_sicily")
	eq(env2.mkHRE.mp_pretender_offer_turn, 4)
end)

local function offered(opts)
	opts = opts or {}
	opts.new_game = true
	opts.humans = { mk_fact_france = true, mk_fact_bavaria = true }
	local m, env = machine(opts)
	env.Add_HRE_Listeners()
	env.mkHRE.emperor_pretender_key = "nil"
	env.mkHRE.mp_pretender_offer = "mk_fact_france"
	env.mkHRE.mp_pretender_offer_turn = 1
	return m, env
end

local function answer_offer(m, choice)
	local f = faction(m, "mk_fact_france")
	m.fire("DilemmaChoiceMadeEvent", { faction = function() return f end, dilemma = function() return "mk_dilemma_hre_pretender_nomination" end, choice = function() return choice end })
end

test("HREF-9: an offer still good is accepted", function()
	local m, env = offered()
	answer_offer(m, 0)
	eq(env.mkHRE.emperor_pretender_key, "mk_fact_france")
	eq(env.mkHRE.mp_pretender_offer, "nil")
end)

test("HREF-9: an acceptance is re-checked: no war on a co-op partner who became emperor, nor after the empire moved on", function()
	local cases = {
		function(m, env) m.set_allied("mk_fact_france", "mk_fact_bavaria", true); env.mkHRE.emperor_key = "mk_fact_bavaria" end,
		function(m, env) env.mkHRE.emperor_pretender_cooldown = 10 end,
		function(m, env) env.mkHRE.destroyed = true end,
		function(m, env) env.mkHRE.current_reform = 9 end,
		function(m, env) env.FACTION_EXCOMMUNICATED.mk_fact_france = true end,
		function(m, env) table.insert(env.mkHRE.factions, "mk_fact_france") end,
		function(m, env) env.mkHRE.emperor_pretender_key = "mk_fact_sicily" end,
	}
	for i, change in ipairs(cases) do
		local m, env = offered()
		local pretender = nil
		change(m, env)
		pretender = env.mkHRE.emperor_pretender_key
		answer_offer(m, 0)
		eq(env.mkHRE.emperor_pretender_key, pretender, "case " .. i)
		eq(count(m.log, "force_declare_war"), 0, "case " .. i)
		eq(env.mkHRE.mp_pretender_offer, "nil", "case " .. i)
	end
end)

test("HREF-9: an offer no longer good is dropped at turn start, not shown", function()
	local m, env = offered()
	env.mkHRE.mp_pretender_offer_turn = 0
	env.mkHRE.emperor_pretender_cooldown = 10
	turn_start(m, env, "mk_fact_france")
	eq(count(m.log, "trigger_dilemma"), 0)
	eq(env.mkHRE.mp_pretender_offer, "nil")
end)

test("HREF-9: a dead candidate does not block new pretenders", function()
	local m, env = offered({ dead = { mk_fact_nobody = true } })
	env.mkHRE.mp_pretender_offer = "mk_fact_trier"
	env.FactionIsAlive = function(key) return key ~= "mk_fact_trier" end
	env.mkHRE:Assign_New_Pretender(true)
	ok(env.mkHRE.mp_pretender_offer ~= "mk_fact_trier", "the dead candidate still holds the offer")
	eq(env.mkHRE.emperor_pretender_key, "mk_fact_sicily")
end)

test("HRE-3: a UI error inside a state change is reported, stops nothing, and leaves state as on other machines", function()
	local function run(broken)
		local m, env = machine({ new_game = true })
		env.Add_HRE_Listeners()
		local reported = {}
		env.script_error = function(msg) table.insert(reported, msg) end
		if broken then
			env.mkHRE.Button_Check_UI = function() error("no button here") end
			env.mkHRE.CloseHREPanel = function() error("no panel here") end
		end
		env.mkHRE.emperor_pretender_key = "nil"
		env.mkHRE:HRE_Vanquish_Pretender()
		env.mkHRE:Pass_Reform(9)
		return m, env, reported
	end
	local a, env_a, reported = run(true)
	local b, env_b = run(false)
	eq(#reported >= 2, true)
	ok(reported[1]:find("no button here", 1, true), reported[1])
	eq_log(a.log, b.log)
	eq(env_a.mkHRE.factions, env_b.mkHRE.factions)
end)

test("HREF-9: SP still asks in the emperor's turn", function()
	local m, env = machine({ new_game = true, multiplayer = false, humans = { mk_fact_sicily = true }, local_faction = "mk_fact_sicily" })
	env.mkHRE.emperor_pretender_key = "nil"
	env.mkHRE:Assign_New_Pretender(false)
	eq(count(m.log, "trigger_dilemma"), 1)
end)

test("HREG-5: an abandoned HRE region does not stop the region checks", function()
	local m, env = old_save({ abandoned = { "r_abandoned" }, regions = { "att_reg_1", "r_abandoned" } })
	env.Add_HRE_Listeners()
	env.mkHRE:Check_Regions_In_Empire()
	eq(env.mkHRE.regions_in_empire, { "att_reg_1" })
end)

test("SP loads of a save never run the MP setup", function()
	local m, env = old_save({ multiplayer = false, humans = { mk_fact_bavaria = true } })
	env.Add_HRE_Listeners()
	eq(env.mkHRE.factions, {})
end)

-- Enabled: a stretch of campaign with AI and human turns.

local ORDER = { "mk_fact_hre", "mk_fact_bavaria", "mk_fact_saxony", "mk_fact_bohemia", "mk_fact_trier", "mk_fact_austria",
	"mk_fact_milan", "mk_fact_genoa", "mk_fact_pisa", "mk_fact_verona", "mk_fact_savoy", "mk_fact_sicily", "mk_fact_france" }

-- Every other model event HRE listens to, once: a battle, a region taken, a mission, and the emperor's death with an election.
local function world_events(m, env)
	m.fire("BattleCompleted", {})
	local f = faction(m, "mk_fact_trier")
	local region = { name = function() return "att_reg_1" end, owning_faction = function() return f end }
	local garrison = { region = function() return region end }
	local emperor = faction(m, env.mkHRE.emperor_key)
	m.fire("GarrisonAttackedEvent", { garrison_residence = function() return garrison end,
		character = function() return { faction = function() return emperor end } end })
	m.fire("GarrisonOccupiedEvent", { garrison_residence = function() return garrison end })
	m.fire("MissionIssued", { faction = function() return emperor end,
		mission = function() return { mission_record_key = function() return "mk_mission_story_hre_survive_pretender" end } end })
	env.mkHRE.emperor_pretender_key = "nil"
	m.fire("CharacterBecomesFactionLeader", { character = function() return { faction = function() return emperor end } end })
end

local function campaign(local_faction, opts)
	opts = opts or {}
	local stances = { ["mk_fact_bohemia|mk_fact_hre"] = -2, ["mk_fact_trier|mk_fact_hre"] = 3 }
	local m, env = machine({ local_faction = local_faction, new_game = true, stances = stances, humans = opts.humans })
	env.Add_HRE_Listeners()
	for turn = 1, 12 do
		m.set_turn(turn)
		for _, key in ipairs(ORDER) do
			turn_start(m, env, key)
			if turn == 5 and key == "mk_fact_hre" then world_events(m, env) end
			turn_end(m, key)
		end
		m.run_timers()
	end
	m.save()
	return m, env
end

test("HRE on in MP: twelve rounds give the same calls, draws and saved state on every machine", function()
	local a, env_a = campaign("mk_fact_bavaria")
	local b, env_b = campaign("mk_fact_saxony")
	eq(env_a.errors, {})
	eq(env_b.errors, {})
	eq_log(a.log, b.log)
	eq_log(a.draws, b.draws)
	ok(#a.draws > 12, "the campaign drew almost nothing")
	ok(count(a.log, "apply_effect_bundle") > 0, "no decree or bundle ran")
	local elections = 0
	for _, e in ipairs(a.log) do
		if e[1] == "show_message_event" and e[3] == "message_event_text_text_mk_event_hre_election_title" then elections = elections + 1 end
	end
	ok(elections > 0, "no election ran")
	for key, value in pairs(a.saved) do
		if (key:find("^mkHRE") or key:find("^hre_")) and not key:find("states") and not key:find("cooldowns")
			and not key:find("elector_votes") and not key:find("owners") then
			eq(b.saved[key], value, key)
		end
	end
	eq(env_a.mkHRE.reforms_votes, env_b.mkHRE.reforms_votes)
	eq(env_a.mkHRE.factions_to_states, env_b.mkHRE.factions_to_states)
	eq(env_a.mkHRE.elector_votes, env_b.mkHRE.elector_votes)
	eq(env_a.mkHRE.faction_state_change_cooldowns, env_b.mkHRE.faction_state_change_cooldowns)
end)

test("HRE on in MP: a machine whose player is not in the empire matches too", function()
	local humans = { mk_fact_bavaria = true, mk_fact_france = true }
	local a = campaign("mk_fact_bavaria", { humans = humans })
	local b = campaign("mk_fact_france", { humans = humans })
	eq_log(a.log, b.log)
	eq_log(a.draws, b.draws)
end)

test("HRE on in MP: a human emperor gets events from a new game on", function()
	local m, env = machine({ new_game = true, humans = { mk_fact_hre = true, mk_fact_saxony = true }, local_faction = "mk_fact_hre" })
	env.Add_HRE_Listeners()
	for turn = 2, 12 do
		m.set_turn(turn)
		turn_start(m, env, "mk_fact_hre")
		turn_start(m, env, "mk_fact_saxony")
	end
	ok(count(m.log, "trigger_dilemma") >= 1, "a human emperor never got an HRE event")
	eq(env.errors, {})
end)
