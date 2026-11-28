-- S-013: the College of Cardinals panel in MP. Each player opens their own College (UI only); its actions (gifts, pressure and
-- unseating a cardinal, bribing or threatening the Pope, assassinating him, Call a Crusade) go through MP_Send, and synced handlers
-- apply them for the sending faction on every machine. A successful assassination's succession waits for the next human turn start (K1).

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")
local Net = require("lib/twase_net")

local CATHOLIC, SUNNI = "att_rel_chr_catholic", "att_rel_semitic_paganism"
local FRANCE, ENGLAND, PAPACY, SICILY, TARGET = "mk_fact_france", "mk_fact_england", "mk_fact_papacy", "mk_fact_sicily", "mk_fact_ayyubids"
local CAIRO, JERUSALEM = "att_reg_aegyptus_oxyrhynchus", "att_reg_palaestinea_aelia_capitolina"

-- Cardinals' homes and crusade cities no faction in the test world holds.
local MISSING_REGIONS = { "att_reg_gallaecia_bracara", "att_reg_italia_fiorentia", "att_reg_liguria_segusio", "att_reg_liguria_genua",
	"att_reg_liguria_mediolanum", "att_reg_venetia_ravenna", "att_reg_venetia_verona",
	"att_reg_aquitania_elusa", "att_reg_britannia_superior_londinium", "att_reg_germania_uburzis", "att_reg_carthaginensis_toletum",
	"att_reg_lugdunensis_turonum", "att_reg_tarraconensis_tarraco", "att_reg_thracia_constantinopolis", "att_reg_macedonia_thessalonica",
	"att_reg_baetica_corduba", "att_reg_africa_carthago" }

local function world()
	return {
		{ name = FRANCE, human = true, religion = CATHOLIC, leader_cqi = 1, treasury = 60000, regions = { "att_reg_gallia_lutetia" } },
		{ name = ENGLAND, human = true, religion = CATHOLIC, leader_cqi = 2, treasury = 60000, regions = { "att_reg_britannia_inferior_lindum" } },
		{ name = PAPACY, religion = CATHOLIC, leader_cqi = 3, regions = { "att_reg_italia_roma" } },
		{ name = SICILY, religion = CATHOLIC, leader_cqi = 4, treasury = 100000, regions = { "att_reg_italia_neapolis" } },
		{ name = TARGET, religion = SUNNI, leader_cqi = 5, regions = { "att_reg_aegyptus_alexandria", CAIRO, JERUSALEM } },
		{ name = "mk_fact_jerusalem", religion = CATHOLIC, leader_cqi = 6, regions = { "att_reg_syria_antiochia" } },
	}
end

-- A UI that keeps what the scripts show: every component by id (one flat namespace), its text, visibility and tooltip, and the
-- rows created in the College's list in order.
local function new_ui()
	local ui = { nodes = {}, rows = {} }
	local function node(id)
		if ui.nodes[id] then return ui.nodes[id] end
		-- Fields set (false until shown), so that reading one never reaches the method lookup below.
		local n = { id = id, text = false, visible = false, tooltip = false, state = false, parent = false }
		ui.nodes[id] = n
		setmetatable(n, { __index = function(_, method)
			return function(self, a, b)
				if method == "Find" then return node(a) end
				if method == "CreateComponent" then
					if a:find("^college_row_") or a == "dy_cardinals" then table.insert(ui.rows, a) end
					return node(a)
				end
				if method == "SetStateText" then self.text = a end
				if method == "GetStateText" then return self.text or "" end
				if method == "SetVisible" then self.visible = a end
				if method == "Visible" then return self.visible == true end
				if method == "SetTooltipText" then self.tooltip = a end
				if method == "SetState" then self.state = a end
				if method == "CurrentState" then return self.state or "active" end
				if method == "DestroyChildren" then
					if self.id == "list_box" then ui.rows = {} end
					return
				end
				if method == "Id" then return self.id end
				if method == "Parent" then
					if self.id == "root" then return nil end
					return node(self.parent or "root")
				end
				if method == "ChildCount" then return 0 end
				if method == "Position" or method == "Bounds" or method == "Dimensions" then return 0, 0 end
				return self
			end
		end })
		return n
	end
	ui.root = node("root")
	ui.node = node
	return ui
end

local function machine(net, local_faction, opts)
	opts = opts or {}
	local m = Mock.new({ multiplayer = opts.sp ~= true, local_faction = local_faction, turn = opts.turn or 30, new_game = true,
		factions = world(), missing_regions = MISSING_REGIONS })
	m.cm.make_region_visible_in_shroud = function() end
	local ui = new_ui()
	m.cm.ui_root = function() return ui.root end
	local scripts = { "common/mk1212_common.lua", "mechanics/pope/mechanics_pope.lua" }
	if not opts.sp and not opts.original then
		table.insert(scripts, 2, "common/mk1212_mp_send.lua")
		table.insert(scripts, 2, "common/mk1212_mp_choice.lua")
	end
	local env = Scenario.load(m, scripts, { original = opts.original })
	env.script_error = function(msg) table.insert(m.log, { "script_error", msg }) end
	env.UIComponent = function(address) return address end
	-- The decisions mechanic (not loaded here), through which the favour file offers "ask the Pope for money".
	env.Register_Decision = function() end
	env.Decision_MP_Offer = function() end
	for _, name in ipairs({ "Add_Decision", "Enable_Decision", "Disable_Decision", "Remove_Decision" }) do
		env[name] = function(key, faction_name) table.insert(m.log, { name, key, faction_name }) end
	end
	env.FACTIONS_DFN_LEVEL = {}
	env.Get_DFN_Localisation = function(key) return key end
	env.SpawnValidSettlement = function() return false end
	env.Cutscene_Play = function() end
	env.Transfer_Region_To_Faction = function() end
	env.UpdateUnitInformationPanel = function() end
	env.SetUnitInformationPanelVisible = function() end
	env.UI_LOCALISATION = setmetatable({}, { __index = function(_, k) return k end })
	env.UNIT_NAMES_LOCALISATION = {}
	env.Increase_Character_Nickname_Stat = function() end -- the nicknames script (not loaded here), called by an excommunication
	if net and not opts.no_twase and not opts.sp then net.attach(m, env, local_faction) end
	if env.Add_MP_Choice_Listeners then env.Add_MP_Choice_Listeners() end
	env.Add_Pope_Listeners()
	m.env, m.ui = env, ui
	return m, env, ui
end

local function faction(m, key) return m.cm:model():world():faction_by_key(key) end

local function turn_start(m, key)
	local f = faction(m, key)
	m.env.FACTION_TURN = key
	table.insert(m.log, { "turn_start", key })
	m.fire("FactionTurnStart", { faction = function() return f end })
end

-- France hosts, England joins; it is France's turn, then England's. Each human has cardinals of their own.
local function session(opts)
	opts = opts or {}
	local net = Net.new()
	local hm, henv = machine(net, FRANCE, opts.host)
	local cm_, cenv = machine(net, ENGLAND, opts.client)
	for _, env in ipairs({ henv, cenv }) do
		env.Add_MP_Send_Listeners()
		env.Set_Support_Pope_College("card_10", FRANCE)
		env.Set_Support_Pope_College("card_12", FRANCE)
		env.Set_Support_Pope_College("card_1", ENGLAND)
		env.FACTION_POPE_FAVOUR[FRANCE] = 9
		env.FACTION_POPE_FAVOUR[ENGLAND] = 6
		-- Nobody approached for years: a realm's own man can be leaned on.
		for i = 1, 40 do
			local c = env.COLLEGE_OF_CARDINALS["card_" .. i]
			if c then c.approached = -100 end
		end
		-- The Fifth Crusade is long over and the next one not yet due: only a crusade asked for starts.
		env.LAST_POPE = 1000000 -- no natural succession: the tests below start the succession themselves
		env.NextPope = function() return nil end
		env.CURRENT_CRUSADE = 5
		env.NEXT_CRUSADE_START_TURN = 999
		env.LAST_CRUSADE_END_TURN = 1
		env.CRUSADE_INTRO_CUTSCENE_PLAYED = true
		if opts.setup then opts.setup(env) end
	end
	net.deliver()
	for _, m in ipairs({ hm, cm_ }) do turn_start(m, FRANCE) end
	return net, hm, henv, cm_, cenv
end

local function click(m, id, component)
	m.fire("ComponentLClickUp", { string = id, component = component or m.ui.node(id) })
end

local function open_panel(m) click(m, "button_pope") end

local function select_pope(m) click(m, "portrait_frame") end

local function status_text(m) return m.ui.node("college_status").text or "" end

local function copy(v)
	if type(v) ~= "table" then return v end
	local out = {}
	for k, x in next, v do out[k] = copy(x) end
	return out
end

-- Everything the College and the Pope's state keep.
local function snapshot(env)
	return copy({
		college = env.COLLEGE_OF_CARDINALS, envoy = env.COLLEGE_OF_CARDINALS_ENVOY, envoy_count = env.COLLEGE_OF_CARDINALS_ENVOY_COUNT,
		pressure = env.COLLEGE_OF_CARDINALS_PRESSURE_TURN, unseated = env.COLLEGE_OF_CARDINALS_UNSEATED,
		bribe = env.POPE_BRIBE_TRIED, threat = env.POPE_THREAT_TRIED, assassination = env.POPE_ASSASSINATION_TRIED,
		favour = env.FACTION_POPE_FAVOUR, excommunicated = env.FACTION_EXCOMMUNICATED, controller = env.POPE_CONTROLLING_FACTION,
		pope = env.CURRENT_POPE, last_pope = env.LAST_POPE, succession = env.POPE_ASSASSINATION_SUCCESSION,
		crusade = { env.CRUSADE_ACTIVE, env.CURRENT_CRUSADE, env.CURRENT_CRUSADE_TARGET, env.CURRENT_CRUSADE_TARGET_OWNER,
			env.CURRENT_CRUSADE_FACTIONS_JOINED, env.POPE_CRUSADE_REQUESTED, env.CRUSADE_START_PRESENTATION_PENDING },
	})
end

-- Log entries that change game state (UI timers and messages to the script log are not state).
local function state_log(m)
	local out = {}
	for _, e in ipairs(m.log) do
		if e[1] ~= "add_time_trigger" and e[1] ~= "turn_start" then table.insert(out, e) end
	end
	return out
end

-- The log entries of those names, from entry `from` on (the whole log by default).
local function only(m, names, from)
	local wanted = {}
	for _, n in ipairs(names) do wanted[n] = true end
	local out = {}
	for i = from or 1, #m.log do
		local e = m.log[i]
		if wanted[e[1]] then table.insert(out, e) end
	end
	return out
end

-- The Pope backs France (the turn start's succession may have given him a new man, who backs the Curia).
local function backs_france(...)
	for _, env in ipairs({ ... }) do env.POPE_CONTROLLING_FACTION = FRANCE end
end

------------------------------------------------ AC1: every action, the same on both machines

test("S-013 AC1: given a human performs each College action on their machine, when the message is handled, then the state changes identically on both machines", function()
	local net, hm, henv, cm_, cenv = session()
	ok(henv.MP_Send_Available() and cenv.MP_Send_Available(), "the path is on")
	local pope = henv.CURRENT_POPE
	local before = { #hm.log, #hm.draws, snapshot(henv) }

	-- France (host), on its turn: gifts to a cardinal of the Curia, then a bribe for the Pope.
	open_panel(hm)
	click(hm, "college_row_card_3")
	click(hm, "button_cardinal_gifts")
	select_pope(hm)
	click(hm, "button_pope_gifts")
	-- The clicks themselves change nothing.
	eq({ #hm.log, #hm.draws, snapshot(henv) }, before)
	eq(#net.queue, 2)
	net.deliver()

	-- England (client), on its turn: pressure on a French cardinal whose home it holds, unseating another, and a threat to the Pope.
	for _, m in ipairs({ hm, cm_ }) do turn_start(m, ENGLAND) end
	open_panel(cm_)
	click(cm_, "college_row_card_14")
	click(cm_, "button_cardinal_pressure")
	click(cm_, "college_row_card_10")
	click(cm_, "button_cardinal_unseat")
	select_pope(cm_)
	click(cm_, "button_pope_pressure")
	eq(#net.queue, 3)
	net.deliver()

	eq_log(hm.log, cm_.log)
	eq_log(hm.draws, cm_.draws)
	eq(snapshot(henv), snapshot(cenv))
	hm.save()
	cm_.save()
	eq(hm.saved, cm_.saved)

	-- Each action was made, for the faction that sent it.
	local turn = henv.cm:model():turn_number()
	eq(henv.COLLEGE_OF_CARDINALS_ENVOY, { [FRANCE] = turn, [ENGLAND] = turn })
	eq(henv.COLLEGE_OF_CARDINALS_PRESSURE_TURN, { [ENGLAND] = turn })
	eq(henv.COLLEGE_OF_CARDINALS["card_3"].approached, turn)
	eq(henv.COLLEGE_OF_CARDINALS["card_14"].approached, turn)
	ok(henv.COLLEGE_OF_CARDINALS["card_10"] == nil or henv.COLLEGE_OF_CARDINALS["card_10"].approached == turn, "card_10 approached")
	eq(henv.POPE_BRIBE_TRIED, { [FRANCE] = pope })
	eq(henv.POPE_THREAT_TRIED, { [ENGLAND] = pope })
	-- Pressure always costs favour; it is England's, not the local faction's.
	ok(henv.FACTION_POPE_FAVOUR[ENGLAND] < 6, "England paid favour for its pressure")

	-- Each sender's own panel shows its last outcome; the other machine's panel is untouched.
	local name3 = henv.COLLEGE_OF_CARDINALS["card_3"].name
	ok(status_text(hm):find("Pope ", 1, true) or status_text(hm):find(name3, 1, true), "host status: " .. status_text(hm))
	ok(status_text(cm_):find("Pope ", 1, true), "client status: " .. status_text(cm_))
end)

test("S-013 AC1: a failed attempt on the Pope's life is paid for at once, the same on both machines", function()
	local setup = function(env) env.POPE_ASSASSINATION_MAX_CHANCE = 0 end
	local net, hm, henv, cm_, cenv = session({ setup = setup })
	local from = #hm.log + 1
	open_panel(hm)
	select_pope(hm)
	click(hm, "button_cardinal_assassinate")
	eq(#net.queue, 1)
	net.deliver()
	eq(henv.POPE_ASSASSINATION_TRIED, { [FRANCE] = henv.CURRENT_POPE })
	ok(#only(hm, { "apply_effect_bundle" }, from) > 0, "the failure's bundle")
	eq(only(hm, { "kill_character", "spawn_character_into_family_tree" }, from), {})
	eq_log(hm.log, cm_.log)
	eq_log(hm.draws, cm_.draws)
	eq(snapshot(henv), snapshot(cenv))
	ok(status_text(hm):find("failed", 1, true) or status_text(hm):find("excommunicated", 1, true), status_text(hm))
end)

------------------------------------------------ The assassination's succession (K1)

local function assassinated(opts)
	opts = opts or {}
	local setup = function(env)
		env.POPE_ASSASSINATION_MAX_CHANCE = 100
		env.POPE_ASSASSINATION_CHANCE_PER_REGION = 100
	end
	local net, hm, henv, cm_, cenv = session({ setup = setup })
	local from = #hm.log + 1
	open_panel(hm)
	select_pope(hm)
	click(hm, "button_cardinal_assassinate")
	net.deliver()
	return net, hm, henv, cm_, cenv, from
end

test("S-013: a successful assassination leaves the See empty until the next human turn start, where the queued kill and the new Pope come, on both machines", function()
	local _, hm, henv, cm_, cenv, from = assassinated()
	local pope = henv.CURRENT_POPE
	-- At once: his death is known and the See is vacant, but no kill and no new Pope inside the message.
	eq(henv.POPE_ASSASSINATION_SUCCESSION, FRANCE)
	eq(henv.Is_Sede_Vacante_Pope_College(), true)
	eq(only(hm, { "kill_character", "spawn_character_into_family_tree" }, from), {})
	ok(status_text(hm):find("is dead", 1, true), status_text(hm))
	eq(henv.Get_Pope_Approach_Pope_College(ENGLAND, "gifts").reason, "pope_vacant")
	eq(henv.Get_Pope_Assassination_Pope_College(ENGLAND).reason, "pope_vacant")
	eq(snapshot(henv), snapshot(cenv))

	for _, m in ipairs({ hm, cm_ }) do turn_start(m, ENGLAND) end
	eq(henv.POPE_ASSASSINATION_SUCCESSION, "")
	eq(henv.Is_Sede_Vacante_Pope_College(), true) -- the conclave (S-014) elects the successor
	eq(snapshot(henv), snapshot(cenv))
	for r = 1, 15 do
		if not henv.Is_Sede_Vacante_Pope_College() then break end
		for _, m in ipairs({ hm, cm_ }) do m.set_turn(30 + r) end
		for _, m in ipairs({ hm, cm_ }) do turn_start(m, FRANCE) end
		for _, m in ipairs({ hm, cm_ }) do turn_start(m, ENGLAND) end
	end
	local kills = only(hm, { "kill_character" }, from)
	eq(#kills, 1)
	eq(kills[1][4], true) -- queued
	eq(#only(hm, { "spawn_character_into_family_tree" }, from), 1)
	eq(henv.Is_Sede_Vacante_Pope_College(), false)
	eq(henv.CURRENT_POPE, pope)
	eq_log(hm.log, cm_.log)
	eq_log(hm.draws, cm_.draws)
	eq(snapshot(henv), snapshot(cenv))

	-- Only once.
	for _, m in ipairs({ hm, cm_ }) do turn_start(m, FRANCE) end
	eq(#only(hm, { "kill_character" }, from), 1)
end)

test("S-013: an assassination's pending succession survives a save and load, and still comes once", function()
	local _, hm, henv = assassinated()
	hm.save()
	local _, m2, env2 = session()
	for k, v in pairs(hm.saved) do m2.saved[k] = v end
	m2.load()
	eq(env2.POPE_ASSASSINATION_SUCCESSION, FRANCE)
	local from = #m2.log + 1
	turn_start(m2, ENGLAND)
	for r = 1, 15 do
		if not env2.Is_Sede_Vacante_Pope_College() then break end
		m2.set_turn(30 + r)
		turn_start(m2, FRANCE)
		turn_start(m2, ENGLAND)
	end
	eq(#only(m2, { "kill_character" }, from), 1)
	eq(env2.POPE_ASSASSINATION_SUCCESSION, "")
	local _, m3, env3 = session()
	m3.saved = {}
	m3.load()
	eq(env3.POPE_ASSASSINATION_SUCCESSION, "") -- an older save has none
end)

------------------------------------------------ AC2: each player's own College

test("S-013 AC2: given two humans, when each opens the panel, then each sees their own cardinals and options", function()
	local _, hm, henv, cm_, cenv = session()
	-- England's second man (its first stands as its candidate).
	for _, env in ipairs({ henv, cenv }) do env.Set_Support_Pope_College("card_5", ENGLAND) end
	local before = { #hm.log, #cm_.log }
	for _, m in ipairs({ hm, cm_ }) do
		m.env.Pope_Button_Check()
		eq(m.ui.node("button_pope").visible, true)
		open_panel(m)
		eq(m.env.COLLEGE_OF_CARDINALS_PANEL_OPEN, true)
		eq(m.ui.node("college_of_cardinals_panel").visible, true)
	end
	-- The status line counts their own cardinals.
	local function count(env, key)
		local n = 0
		for _, v in next, env.COLLEGE_OF_CARDINALS do if v.support == key then n = n + 1 end end
		return n
	end
	ok(status_text(hm):find("Our cardinals: " .. count(henv, FRANCE), 1, true), status_text(hm))
	ok(status_text(cm_):find("Our cardinals: " .. count(cenv, ENGLAND), 1, true), status_text(cm_))
	-- Under the Pope and the candidates, their own men come first.
	local function first_other(m, env)
		local listed = false
		for _, row in ipairs(m.ui.rows) do
			listed = listed or row == "dy_cardinals"
			local c = listed and env.COLLEGE_OF_CARDINALS[row:match("^college_row_(.+)$") or ""]
			if c and c.support ~= PAPACY then return c.support end
		end
	end
	eq(first_other(hm, henv), FRANCE)
	eq(first_other(cm_, cenv), ENGLAND)
	-- The same French cardinal: France can't approach its own man; England can lean on him through its own region.
	for _, m in ipairs({ hm, cm_ }) do click(m, "college_row_card_14") end
	eq(hm.ui.node("button_cardinal_pressure_off").visible, true)
	eq(hm.ui.node("button_cardinal_pressure").visible, false)
	ok(hm.ui.node("button_cardinal_pressure_off").tooltip:find("He already supports us.", 1, true), "France's reason")
	eq(cm_.ui.node("button_cardinal_pressure").visible, true)
	eq(cm_.ui.node("button_cardinal_pressure_off").visible, false)
	-- Opening and selecting are UI only.
	eq({ #hm.log, #cm_.log }, before)
end)

test("S-013: the Pope button shows for a Catholic player in MP, as in SP, and not for a realm outside the Church", function()
	local _, hm = session()
	hm.env.Pope_Button_Check()
	eq(hm.ui.node("button_pope").visible, true)
	local net = Net.new()
	local m = machine(net, TARGET)
	m.env.Pope_Button_Check()
	eq(m.ui.node("button_pope").visible, false)
end)

------------------------------------------------ AC3: Call a Crusade

local function call_crusade(m)
	open_panel(m)
	select_pope(m)
	click(m, "button_cardinal_crusade")
	m.run_timers()
	ok(m.env.CRUSADE_PANEL_OPEN, "the crusade panel is open")
	m.ui.node("button_crusade_1").state = "selected_down"
	click(m, "button_crusade_1")
	m.ui.node("button_accept").parent = "pope_election_panel"
	click(m, "button_accept")
	m.run_timers()
end

test("S-013 AC3: given Call a Crusade is sent, when it is accepted, then the crusade starts through S-009's deterministic path", function()
	local net, hm, henv, cm_, cenv = session()
	backs_france(henv, cenv)
	local from = #hm.log + 1
	local before = snapshot(henv)
	call_crusade(hm)
	-- The clicks only set UI timers.
	eq(#only(hm, { "add_time_trigger" }, from), #hm.log - from + 1)
	eq(snapshot(henv), before)
	eq(#net.queue, 1)
	net.deliver()
	for _, env in ipairs({ henv, cenv }) do
		eq(env.CRUSADE_ACTIVE, true)
		eq(env.CURRENT_CRUSADE, 6)
		eq(env.CURRENT_CRUSADE_TARGET_OWNER, TARGET)
		eq(env.CURRENT_CRUSADE_FACTIONS_JOINED, { FRANCE }) -- the realm that asked is on it from the start
		eq(env.POPE_CRUSADE_REQUESTED, env.CURRENT_POPE)
		eq(env.CRUSADE_START_PRESENTATION_PENDING, false) -- started at once, with no panel or loading screen waited for
	end
	eq((hm.listeners.PanelClosedCampaign or {})[1] and hm.listeners.PanelClosedCampaign[#hm.listeners.PanelClosedCampaign].name ~= "PanelClosedCampaign_Crusade_Start", true)
	ok(#only(hm, { "trigger_mission" }, from) > 0, "France's crusade mission")
	eq(henv.CRUSADE_PANEL_OPEN, false)
	eq_log(state_log(hm), state_log(cm_)) -- the host also set its UI timers
	eq_log(hm.draws, cm_.draws)
	eq(snapshot(henv), snapshot(cenv))
	-- England is asked to join with 1212's dilemma at its own turn start, through MP_Choice (S-009).
	for _, m in ipairs({ hm, cm_ }) do turn_start(m, ENGLAND) end
	local asked = {}
	for _, e in ipairs(only(hm, { "trigger_dilemma" }, from)) do table.insert(asked, e[2]) end
	eq(asked, { ENGLAND })
	eq_log(state_log(hm), state_log(cm_))
end)

test("S-013 AC3: a crusade confirmed once the turn has passed sends nothing; the crusade panel stays open and says why", function()
	local net, hm, henv, cm_, cenv = session()
	backs_france(henv, cenv)
	open_panel(hm)
	select_pope(hm)
	click(hm, "button_cardinal_crusade")
	hm.run_timers()
	ok(henv.CRUSADE_PANEL_OPEN, "the crusade panel is open")
	local before = snapshot(henv)
	henv.FACTION_TURN = ENGLAND
	hm.ui.node("button_crusade_1").state = "selected_down"
	click(hm, "button_crusade_1")
	hm.ui.node("button_accept").parent = "pope_election_panel"
	click(hm, "button_accept")
	hm.run_timers()
	eq(#net.queue, 0)
	eq(henv.CRUSADE_PANEL_OPEN, true)
	eq(hm.ui.node("textpanel").text, henv.COLLEGE_UI_TEXT["mp_not_our_turn"])
	eq(snapshot(henv), before)
end)

test("S-013 AC3: only the realm the Pope backs can ask, once per Pope; a refused request changes nothing anywhere", function()
	local net, hm, henv, cm_ = session()
	-- England can't ask (the Pope backs France): the button says why and sends nothing.
	backs_france(henv, cm_.env)
	for _, m in ipairs({ hm, cm_ }) do turn_start(m, ENGLAND) end
	open_panel(cm_)
	select_pope(cm_)
	click(cm_, "button_cardinal_crusade")
	cm_.run_timers()
	eq(cm_.env.CRUSADE_PANEL_OPEN, false)
	eq(#net.queue, 0)
	ok(status_text(cm_):find("backs our cause", 1, true), status_text(cm_))
	-- A request as a modified client could send it, from a realm the Pope doesn't back.
	local before = { #hm.log, snapshot(henv) }
	net.inject(ENGLAND, "mpfix1|college_crusade|pope=" .. henv.CURRENT_POPE .. ",target=" .. TARGET)
	net.deliver()
	eq({ #hm.log, snapshot(henv) }, before)
	eq_log(hm.log, cm_.log)
end)

------------------------------------------------ Dropped alike on every machine

test("S-013: a stale or invalid College message is dropped the same way on every machine", function()
	local cases = {
		{ "not the sender's turn", ENGLAND, "college_approach|cardinal=card_3,kind=gifts" },
		{ "an unknown kind", FRANCE, "college_approach|cardinal=card_3,kind=poison" },
		{ "an unknown cardinal", FRANCE, "college_approach|cardinal=card_99,kind=gifts" },
		{ "its own cardinal", FRANCE, "college_approach|cardinal=card_10,kind=gifts" },
		{ "another Pope's bribe", FRANCE, "college_pope|kind=gifts,pope=99" },
		{ "an unknown Pope approach", FRANCE, "college_pope|kind=unseat,pope=%d" },
		{ "another Pope's assassination", FRANCE, "college_assassinate|pope=99" },
		{ "a crusade asked by a realm the Pope doesn't back", FRANCE, "college_crusade|pope=%d,target=" .. TARGET },
	}
	for _, case in ipairs(cases) do
		local net, hm, henv, cm_, cenv = session()
		local before = { #hm.log, #hm.draws, snapshot(henv) }
		net.inject(case[2], "mpfix1|" .. case[3]:format(henv.CURRENT_POPE))
		net.deliver()
		eq({ #hm.log, #hm.draws, snapshot(henv) }, before, case[1])
		eq_log(hm.log, cm_.log)
		eq(snapshot(henv), snapshot(cenv), case[1])
	end
	-- A crusade against a realm that is no target.
	local net, hm, henv, _, cenv = session()
	backs_france(henv, cenv)
	local before = snapshot(henv)
	net.inject(FRANCE, "mpfix1|college_crusade|pope=" .. henv.CURRENT_POPE .. ",target=" .. SICILY)
	net.deliver()
	eq(snapshot(henv), before, "not a target")
end)

------------------------------------------------ Path off

test("S-013: with the path off the panel still opens, an action sends nothing and says why", function()
	local net, hm, henv = session({ client = { no_twase = true } })
	ok(not henv.MP_Send_Available(), "the path is off")
	local before = { #hm.log, snapshot(henv) }
	open_panel(hm)
	eq(henv.COLLEGE_OF_CARDINALS_PANEL_OPEN, true)
	click(hm, "college_row_card_3")
	click(hm, "button_cardinal_gifts")
	eq(#net.queue, 0)
	eq({ #hm.log, snapshot(henv) }, before)
	ok(status_text(hm):find("TWASE", 1, true), status_text(hm))
end)

test("S-013: MP_SEND_PROTOCOL is at least 16: the College actions are new handlers", function()
	local _, _, henv = session()
	ok(tonumber(henv.MP_SEND_PROTOCOL) >= 16, henv.MP_SEND_PROTOCOL)
end)

------------------------------------------------ SP

local function sp_actions(original)
	local setup_env = function(env)
		env.Set_Support_Pope_College("card_10", FRANCE)
		env.FACTION_POPE_FAVOUR[FRANCE] = 9
		env.POPE_ASSASSINATION_MAX_CHANCE = 100
		env.POPE_ASSASSINATION_CHANCE_PER_REGION = 100
	end
	local m, env = machine(nil, FRANCE, { sp = true, original = original })
	setup_env(env)
	env.FACTION_TURN = FRANCE
	open_panel(m)
	click(m, "college_row_card_3")
	click(m, "button_cardinal_gifts")
	select_pope(m)
	click(m, "button_pope_gifts")
	click(m, "button_cardinal_assassinate")
	return m, env
end

test("S-013 SP: the College's actions act at once, as in the new original/", function()
	local m, env = sp_actions(false)
	local o, oenv = sp_actions(true)
	eq_log(m.log, o.log)
	eq_log(m.draws, o.draws)
	eq(env.COLLEGE_OF_CARDINALS, oenv.COLLEGE_OF_CARDINALS)
	eq({ env.POPE_BRIBE_TRIED, env.POPE_ASSASSINATION_TRIED, env.CURRENT_POPE }, { oenv.POPE_BRIBE_TRIED, oenv.POPE_ASSASSINATION_TRIED, oenv.CURRENT_POPE })
	eq(env.POPE_ASSASSINATION_SUCCESSION, "")
	eq(env.Is_Sede_Vacante_Pope_College(), true) -- the conclave, as in SP
end)
