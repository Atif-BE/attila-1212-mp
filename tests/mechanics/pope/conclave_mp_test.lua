-- S-014: the College's conclave (1212 25.11.26's mechanics_pope_college.lua) in MP. A Pope's death opens the See in MP as in SP. Every
-- Catholic human gets its own offer of votes at its own turn start, and directs its own cardinals through MP_Send ("conclave_vote") during
-- its own turn; a human who doesn't vote has its cardinals vote for its own candidate, as SP's Decline. The ballot is held at the next
-- round's first human turn start, so the old Pope's and an elected priest's kills are queued at a human turn start. SP follows the new
-- original/.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")
local Net = require("lib/twase_net")

local FRANCE, ENGLAND, PAPACY, SICILY, HUNGARY = "mk_fact_france", "mk_fact_england", "mk_fact_papacy", "mk_fact_sicily", "mk_fact_hungary"
local CATHOLIC = "att_rel_chr_catholic"

local MISSING_REGIONS = { "att_reg_gallaecia_bracara", "att_reg_italia_fiorentia", "att_reg_liguria_segusio", "att_reg_liguria_genua",
	"att_reg_liguria_mediolanum", "att_reg_venetia_ravenna", "att_reg_venetia_verona" }

-- England is human unless sp. Hungary (AI) only with opts.hungary. Each realm has a priest who can sit as its cardinal.
local function world(opts)
	local factions = {
		{ name = FRANCE, human = true, religion = CATHOLIC, leader_cqi = 1, treasury = 60000, regions = { "att_reg_gallia_lutetia" },
			character_details = { { cqi = 501, type = "dignitary", rank = 5, age = 48, forename = "names_name_fr_priest" } } },
		{ name = ENGLAND, human = not opts.sp, religion = CATHOLIC, leader_cqi = 2, treasury = 60000,
			regions = { "att_reg_britannia_inferior_lindum" },
			character_details = { { cqi = 601, type = "dignitary", rank = 6, age = 52, forename = "names_name_en_priest" } } },
		{ name = PAPACY, religion = CATHOLIC, leader_cqi = 3, regions = { "att_reg_italia_roma" } },
		{ name = SICILY, religion = CATHOLIC, leader_cqi = 4, treasury = 100000, regions = { "att_reg_italia_neapolis" },
			character_details = { { cqi = 701, type = "dignitary", rank = 6, age = 50, forename = "names_name_si_priest" } } },
	}
	if opts.hungary then
		table.insert(factions, { name = HUNGARY, religion = CATHOLIC, leader_cqi = 5, treasury = 50000, regions = { "att_reg_pannonia_aquincum" } })
	end
	return factions
end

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

-- A UI tree that takes every call: components are found and made, SetStateText is recorded in ui.texts. A clicked component given
-- as {id, parent} answers Id and Parent, so Is_In_Election_Panel_Pope_UI can walk up to the panel.
local function fake_ui(m, env)
	local ui = { texts = {} }
	local component
	local function generic(method, value)
		if method == "SetStateText" then table.insert(ui.texts, value) end
		if method == "CurrentState" then return "active" end
		if method == "Visible" then return false end
		if method == "ChildCount" then return 0 end
		if method == "Id" then return "x" end
		if method == "Parent" then return nil end
		if method == "Position" or method == "Bounds" or method == "Dimensions" then return 0, 0 end
		return component
	end
	component = setmetatable({}, { __index = function(_, method) return function(_, value) return generic(method, value) end end })
	local function node(n)
		return setmetatable({}, { __index = function(_, method)
			return function(_, value)
				if method == "Id" then return n.id end
				if method == "Parent" then return n.parent end
				return generic(method, value)
			end
		end })
	end
	env.UIComponent = function(address)
		if type(address) == "table" and address.id then return node(address) end
		return component
	end
	m.cm.ui_root = function() return component end
	return ui
end

-- One machine with mechanics_pope.lua, the College, the favour file and (in MP) MP_Send. The conclave panel is answered as our UI copy
-- does until S-010 ("no panel"), or as shown (opts.panel) so an SP test can vote the way the panel would; opts.ui loads our UI copy
-- itself on a fake UI tree. original: 1212's files.
local function machine(opts)
	local m = Mock.new({ multiplayer = not opts.sp, local_faction = opts.local_faction, turn = opts.turn or 10, seed = opts.seed,
		factions = world(opts), missing_regions = MISSING_REGIONS })
	m.cm.make_region_visible_in_shroud = function() end
	m.cm.ui_root = function() return { Find = function() return nil end } end
	local modules = {
		["mechanics/pope/mechanics_pope_crusades"] = function() end,
	}
	if not opts.ui then
		modules["mechanics/pope/mechanics_pope_ui"] = function(env)
			env.Open_Conclave_Panel_Pope_UI = function() return opts.panel == true end
			env.Remove_Conclave_Panel_Pope_UI = function() end
		end
	end
	if opts.sp and not opts.original then
		modules["mechanics/pope/mechanics_pope_favour"] = function(env)
			Scenario.run(env, "mechanics/pope/mechanics_pope_favour.lua", true)
		end
	end
	local files = { "common/mk1212_common.lua", "mechanics/pope/mechanics_pope.lua" }
	if not opts.sp then files = { "common/mk1212_common.lua", "common/mk1212_mp_send.lua", "mechanics/pope/mechanics_pope.lua" } end
	local env = Scenario.load(m, files, { modules = modules, original = opts.original })
	if opts.pairs then env.pairs = ordered_pairs(opts.pairs == "reverse") end
	env.script_error = function(msg) table.insert(m.log, { "script_error", msg }) end
	for _, name in ipairs({ "Enable_Decision", "Disable_Decision", "Remove_Decision" }) do
		env[name] = function(key, faction_name) table.insert(m.log, { name, key, faction_name }) end
	end
	env.FACTIONS_DFN_LEVEL = {}
	if opts.ui then
		m.ui = fake_ui(m, env)
		env.UI_LOCALISATION = setmetatable({}, { __index = function(_, k) return k end })
		env.Get_DFN_Localisation = function(key) return key end
		env.Crusade_Join_MP_Click_Path = function() return false end
		-- SP's vote path; the MP panel must never take it.
		m.sp_vote_calls = {}
		for _, name in ipairs({ "Cast_Conclave_Vote_Pope_UI", "Resolve_Pending_Conclave_Pope_College" }) do
			local real = env[name]
			env[name] = function(...)
				table.insert(m.sp_vote_calls, name)
				return real(...)
			end
		end
	end
	if opts.saved then
		for k, v in pairs(opts.saved) do m.saved[k] = v end
		m.load()
	end
	m.env = env
	return m, env
end

local function listen(m, env)
	env.Add_Pope_Favour_Listeners = function() end
	env.Add_Crusade_Event_Listeners = function() end
	env.Add_Pope_UI_Listeners = function() end
	if not m.ui then env.Add_Pope_UI_MP_Listeners = function() end end
	env.Add_Pope_Listeners()
	for i = #m.log, 1, -1 do m.log[i] = nil end
end

local function faction(m, key) return m.cm:model():world():faction_by_key(key) end

local function turn_start(m, key)
	local f = faction(m, key)
	m.env.FACTION_TURN = key
	table.insert(m.log, { "turn_start", key })
	m.fire("FactionTurnStart", { faction = function() return f end })
end

local function turn_end(m, key)
	local f = faction(m, key)
	m.fire("FactionTurnEnd", { faction = function() return f end })
end

local function answer(m, key, dilemma, choice)
	local f = faction(m, key)
	table.insert(m.log, { "answer", key, dilemma, choice })
	m.fire("DilemmaChoiceMadeEvent", { faction = function() return f end, dilemma = function() return dilemma end,
		choice = function() return choice end })
end

-- Every cardinal lives through the test; supports as given (cardinal number -> faction); cqi: cardinal number -> priest cqi.
local function seat(env, supports, cqis)
	for _, v in next, env.COLLEGE_OF_CARDINALS do v.death_turn = 200 end
	for _, n in ipairs(supports.order) do env.Set_Support_Pope_College("card_" .. n, supports[n]) end
	for n, cqi in next, cqis or {} do env.COLLEGE_OF_CARDINALS["card_" .. n].cqi = tostring(cqi) end
end

local function support_list(list)
	local supports = { order = {} }
	for _, pair in ipairs(list) do
		supports[pair[1]] = pair[2]
		table.insert(supports.order, pair[1])
	end
	return supports
end

local function copy(v)
	if type(v) ~= "table" then return v end
	local out = {}
	for k, x in next, v do out[k] = copy(x) end
	return out
end

local function snapshot(env)
	return copy({
		college = env.COLLEGE_OF_CARDINALS, next_id = env.COLLEGE_OF_CARDINALS_NEXT_ID, regnal = env.POPE_REGNAL_COUNT,
		favour = env.FACTION_POPE_FAVOUR, controller = env.POPE_CONTROLLING_FACTION, pope = env.CURRENT_POPE,
		vacancy = env.CONCLAVE_VACANCY_TURN, ballots = env.CONCLAVE_BALLOTS, last_ballot = env.CONCLAVE_LAST_BALLOT_TURN,
		accession = env.CONCLAVE_ACCESSION, stray = env.CONCLAVE_STRAY, tie = env.CONCLAVE_TIE_ROLL, pledge = env.COLLEGE_VOTE_PLEDGE,
		pledge_buyer = env.COLLEGE_VOTE_PLEDGE_BUYER, offers = env.COLLEGE_VOTE_OFFER_MP, offered = env.COLLEGE_VOTE_OFFERED_MP,
		votes = env.CONCLAVE_MP_VOTES, goodwill = env.COLLEGE_GOODWILL, late_pope = env.CONCLAVE_PENDING_LATE_POPE,
		trait = env.POPE_TRAIT_PENDING,
	})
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

-- Payments to the given realms (not the humans' pensions).
local function paid(m, realms)
	local wanted = {}
	for _, r in ipairs(realms) do wanted[r] = true end
	local out = {}
	for _, e in ipairs(m.log) do
		if e[1] == "treasury_mod" and wanted[e[2]] then table.insert(out, e) end
	end
	return out
end

-- The turn start each matching entry came in: {turn_start faction, entry}.
local function at_turn_starts(m, names)
	local wanted = {}
	for _, n in ipairs(names) do wanted[n] = true end
	local out, current = {}, nil
	for _, e in ipairs(m.log) do
		if e[1] == "turn_start" then current = e[2] end
		if wanted[e[1]] then table.insert(out, { current, e }) end
	end
	return out
end

------------------------------------------------ An MP session: France the host, England the client, Sicily an AI realm

local MP_ROUND = { FRANCE, PAPACY, ENGLAND, SICILY }

-- France has 3 cardinals (its own priest, 501, first), England 4, Sicily 3, the Curia 9: 19, so 13 elect.
local MP_SUPPORTS = support_list({ { 1, FRANCE }, { 3, ENGLAND }, { 4, ENGLAND }, { 5, ENGLAND }, { 7, ENGLAND }, { 8, SICILY }, { 10, SICILY } })

local function session(opts)
	opts = opts or {}
	local net = Net.new()
	local machines = {}
	for i, spec in ipairs({ { FRANCE, "forward" }, { ENGLAND, "reverse" } }) do
		local m, env = machine({ local_faction = spec[1], pairs = spec[2], hungary = opts.hungary, ui = opts.ui })
		listen(m, env)
		if not (opts.no_twase and i == 2) then net.attach(m, env, spec[1]) end
		if opts.client_protocol and i == 2 then env.MP_SEND_PROTOCOL = opts.client_protocol end
		env.Add_MP_Send_Listeners()
		env.FACTION_POPE_FAVOUR[FRANCE] = 7
		env.FACTION_POPE_FAVOUR[ENGLAND] = 6
		seat(env, opts.supports or MP_SUPPORTS, opts.cqis or { [1] = 501 })
		machines[i] = m
	end
	net.deliver()
	local s = { net = net, machines = machines, host = machines[1], client = machines[2] }
	function s.each(fn) for _, m in ipairs(machines) do fn(m, m.env) end end
	function s.turn_start(key) s.each(function(m) turn_start(m, key) end) end
	function s.answer(key, dilemma, choice) s.each(function(m) answer(m, key, dilemma, choice) end) end
	function s.set_turn(n) s.each(function(m) m.set_turn(n) end) end
	-- A human's vote, sent from its own PC only and run on both.
	function s.vote(key, candidate)
		local m = (key == FRANCE) and s.host or s.client
		local sent = m.env.Send_Conclave_Vote_Pope_College(candidate)
		net.deliver()
		return sent
	end
	function s.pc(key) return (key == FRANCE) and s.host or s.client end
	-- A click in the conclave panel on the human's own PC (opts.ui): a candidate's tick, Confirm or Decline.
	function s.click(key, id)
		s.pc(key).fire("ComponentLClickUp", { string = id,
			component = { id = id, parent = { id = "accept_decline", parent = { id = "pope_election_panel" } } } })
	end
	-- The panel's row for a candidate (a cardinal id, or "curia" for the Curia's man): row 1 is the Curia's, then the realms' men.
	function s.row(key, candidate)
		if candidate == "curia" then return 1 end
		for i, party in ipairs(s.pc(key).env.CONCLAVE_PANEL_PARTIES) do
			if party.candidate.key == candidate then return i + 1 end
		end
	end
	-- The human ticks the candidate in its open panel and confirms; the message goes out, and that PC's timers close the panel.
	function s.panel_vote(key, candidate)
		local row = s.row(key, candidate)
		s.click(key, "button_vote_" .. tostring(row))
		s.click(key, "button_accept")
		net.deliver()
		s.pc(key).run_timers()
		return row
	end
	-- One round; during each human's turn its hook runs (answers, votes).
	function s.round(turn, hooks)
		s.set_turn(turn)
		for _, key in ipairs(opts.round or MP_ROUND) do
			s.turn_start(key)
			if hooks and hooks[key] then hooks[key](turn) end
		end
	end
	return s
end

local function eq_machines(s)
	eq_log(s.host.log, s.client.log)
	eq_log(s.host.draws, s.client.draws)
	eq(snapshot(s.host.env), snapshot(s.client.env))
end

-- The model's log without the UI's own timers (the panel closes by time trigger, on its own PC only).
local function model_log(m)
	local out = {}
	for _, e in ipairs(m.log) do
		if e[1] ~= "add_time_trigger" then table.insert(out, e) end
	end
	return out
end

local function eq_model(s)
	eq_log(model_log(s.host), model_log(s.client))
	eq_log(s.host.draws, s.client.draws)
	eq(snapshot(s.host.env), snapshot(s.client.env))
end

------------------------------------------------ The See falls vacant in MP

test("S-014 MP: a Pope's death opens the See in MP as in SP, at the first human's turn start, with no Pope seated yet", function()
	local s = session()
	s.round(10)
	for _, m in ipairs(s.machines) do
		eq(m.env.CONCLAVE_VACANCY_TURN, 10)
		eq(m.env.CURRENT_POPE, 2)
		eq(m.env.Is_Sede_Vacante_Pope_College(), true)
		eq_log(only(m, { "spawn_character_into_family_tree", "kill_character" }), {})
	end
	local told = {}
	for _, e in ipairs(only(s.host, { "show_message_event" })) do
		if e[3] == "message_event_text_text_mk_event_pope_sede_vacante_title" then table.insert(told, e[2]) end
	end
	eq(told, { FRANCE, ENGLAND })
	eq_machines(s)
end)

------------------------------------------------ AC1: two humans and AI cardinals

-- France accepts Sicily's offer of votes; England directs its cardinals to France's candidate at each of its turns. France never votes.
local function ac1(opts)
	local s = session(opts)
	local hooks = {
		[FRANCE] = function(turn)
			if turn == 10 then s.answer(FRANCE, "mk_dilemma_college_vote_offer_3", 0) end
		end,
		[ENGLAND] = function() if s.host.env.CONCLAVE_VACANCY_TURN > 0 then s.vote(ENGLAND, "card_1") end end,
	}
	for turn = 10, 17 do s.round(turn, hooks) end
	return s
end

test("S-014 MP AC1: given a conclave with two humans and AI cardinals, when it resolves, then the same Pope is elected and seated on both machines", function()
	local s = ac1()
	eq_machines(s)
	local env = s.host.env
	eq(env.CONCLAVE_VACANCY_TURN, 0)
	eq(env.POPE_CONTROLLING_FACTION, FRANCE)
	-- France's own priest became Pope: the old Pope and the priest are killed through the queue, at a human turn start.
	local kills = at_turn_starts(s.host, { "kill_character" })
	eq(#kills, 2)
	eq(kills[1][1], FRANCE)
	eq_log({ kills[1][2], kills[2][2] }, { { "kill_character", "character_cqi:3", false, true }, { "kill_character", "character_cqi:501", false, true } })
	eq(kills[2][1], FRANCE)
	eq(#only(s.host, { "spawn_character_into_family_tree" }), 1)
	eq(env.POPE_TRAIT_PENDING, true)
	-- Sicily was paid for its votes, and England, whose cardinals helped elect France's man, has France's goodwill.
	eq_log(paid(s.host, { SICILY }), { { "treasury_mod", SICILY, 9000 } })
	ok(env.COLLEGE_GOODWILL[FRANCE .. "|" .. ENGLAND] ~= nil, "England's goodwill from France")
	eq(#at_turn_starts(s.host, { "cai_strategic_stance_manager_promote_specified_stance_towards_target_faction" }), 1)
end)

test("S-014 MP AC1: the ballot is held once a round, at the first human's turn start, with each human's vote of that round", function()
	local s = session()
	local held = {}
	s.each(function(m, env)
		local real = env.Hold_Conclave_Pope_College
		env.Hold_Conclave_Pope_College = function(name, age, debug, choice, votes)
			if m == s.host then table.insert(held, { env.FACTION_TURN, env.cm:model():turn_number(), copy(votes) }) end
			return real(name, age, debug, choice, votes)
		end
	end)
	local hooks = {
		[FRANCE] = function(turn) if turn == 10 then s.answer(FRANCE, "mk_dilemma_college_vote_offer_3", 0) end end,
		[ENGLAND] = function() if s.host.env.CONCLAVE_VACANCY_TURN > 0 then s.vote(ENGLAND, "card_1") end end,
	}
	for turn = 10, 17 do s.round(turn, hooks) end
	ok(#held >= 2, "the first ballot was deadlocked")
	for i, h in ipairs(held) do
		eq(h, { FRANCE, 10 + i, { [ENGLAND] = "card_1" } })
	end
	eq(s.host.env.CONCLAVE_VACANCY_TURN, 0)
	eq_machines(s)
end)

------------------------------------------------ AC2: a human who doesn't vote

local function quiet(votes)
	local s = session()
	local hooks = {}
	for key, candidate in next, votes or {} do
		hooks[key] = function() if s.host.env.CONCLAVE_VACANCY_TURN > 0 then s.vote(key, candidate) end end
	end
	for turn = 10, 17 do s.round(turn, hooks) end
	return s
end

test("S-014 MP AC2: given a human doesn't vote, when the conclave closes, then the result is decided the same way on both machines", function()
	local s = quiet()
	eq_machines(s)
	eq(s.host.env.CONCLAVE_VACANCY_TURN, 0)
	ok(#only(s.host, { "spawn_character_into_family_tree" }) == 1, "a Pope was elected")
	-- Nobody voted: as SP's Decline, each human's cardinals vote for its own candidate, which is what an explicit vote for him does.
	local explicit = quiet({ [FRANCE] = "card_1", [ENGLAND] = "card_3" })
	eq_log(only(explicit.host, { "spawn_character_into_family_tree", "kill_character", "apply_effect_bundle", "remove_effect_bundle" }),
		only(s.host, { "spawn_character_into_family_tree", "kill_character", "apply_effect_bundle", "remove_effect_bundle" }))
	eq_log(explicit.host.draws, s.host.draws)
end)

test("S-014 MP AC2: a vote for a man who no longer stands at the ballot counts as no vote", function()
	local s = quiet({ [ENGLAND] = "card_11" })
	local none = quiet()
	eq_machines(s)
	eq_log(s.host.draws, none.host.draws)
	eq(snapshot(s.host.env).controller, snapshot(none.host.env).controller)
end)

test("S-014 MP AC2: without MP_Send on every PC nobody can send a vote, and the ballot goes ahead the same on both machines", function()
	local s = session({ no_twase = true })
	s.round(10)
	eq(s.host.env.Send_Conclave_Vote_Pope_College("card_1"), false)
	eq(#s.net.queue, 0)
	for turn = 11, 17 do s.round(turn) end
	eq_machines(s)
	eq(s.host.env.CONCLAVE_VACANCY_TURN, 0)
end)

test("S-014 MP: a peer on protocol 15, from before conclave_vote, keeps the path off: no vote is sent, and the ballot goes ahead alike", function()
	local s = session({ client_protocol = "15" })
	eq(s.host.env.MP_SEND_PROTOCOL, "17")
	s.round(10)
	ok(not s.host.env.MP_Send_Available() and not s.client.env.MP_Send_Available(), "the path is on with an older peer")
	s.turn_start(ENGLAND)
	eq(s.vote(ENGLAND, "card_1"), false)
	eq(s.client.env.CONCLAVE_MP_VOTES, {})
	for turn = 11, 17 do s.round(turn) end
	eq_machines(s)
	eq(s.host.env.CONCLAVE_VACANCY_TURN, 0)
end)

------------------------------------------------ The vote message

test("S-014 MP: a vote that isn't valid in the model is dropped the same way on both machines", function()
	local cases = {
		{ "an older ballot's vote", "mpfix1|conclave_vote|ballot=5,candidate=card_1,vacancy=10" },
		{ "another vacancy's vote", "mpfix1|conclave_vote|ballot=0,candidate=card_1,vacancy=4" },
		{ "an unknown candidate", "mpfix1|conclave_vote|ballot=0,candidate=card_99,vacancy=10" },
		{ "no candidate", "mpfix1|conclave_vote|ballot=0,vacancy=10" },
		{ "not the sender's turn", "mpfix1|conclave_vote|ballot=0,candidate=card_1,vacancy=10", FRANCE },
	}
	for _, case in ipairs(cases) do
		local s = session()
		s.round(10)
		if case[3] then s.turn_start(case[3]) end
		s.net.inject(ENGLAND, case[2])
		s.net.deliver()
		s.each(function(m, env) eq(env.CONCLAVE_MP_VOTES, {}, case[1]) end)
	end
	-- A human with no cardinals has no votes to direct; and no vote is taken while the See is filled.
	local s = session({ supports = support_list({ { 1, FRANCE } }) })
	s.round(10)
	s.vote(ENGLAND, "card_1")
	s.each(function(m, env) eq(env.CONCLAVE_MP_VOTES, {}, "no cardinals") end)
	local filled = session()
	filled.round(9)
	filled.net.inject(ENGLAND, "mpfix1|conclave_vote|ballot=0,candidate=card_1,vacancy=0")
	filled.net.deliver()
	filled.each(function(m, env) eq(env.CONCLAVE_MP_VOTES, {}, "the See is filled") end)
end)

test("S-014 MP: a valid vote is the sender's own, can be changed until the ballot, and is the same on both machines", function()
	local s = session()
	local sent, after_first, after_second
	s.round(10, { [ENGLAND] = function()
		sent = s.vote(ENGLAND, "card_1")
		after_first = { copy(s.host.env.CONCLAVE_MP_VOTES), copy(s.client.env.CONCLAVE_MP_VOTES) }
		s.vote(ENGLAND, "curia")
		after_second = { copy(s.host.env.CONCLAVE_MP_VOTES), copy(s.client.env.CONCLAVE_MP_VOTES) }
	end })
	eq(sent, true)
	eq(after_first, { { [ENGLAND] = "card_1" }, { [ENGLAND] = "card_1" } })
	eq(after_second, { { [ENGLAND] = "curia" }, { [ENGLAND] = "curia" } })
	eq_machines(s)
end)

------------------------------------------------ The conclave panel in MP (mechanics_pope_ui.lua)

test("S-014 MP: a vote confirmed in the conclave panel on one machine is recorded the same on both, and both elect the same Pope", function()
	local s = session({ ui = true })
	local first, rows = nil, {}
	local hooks = {
		[FRANCE] = function(turn)
			if turn == 10 then s.answer(FRANCE, "mk_dilemma_college_vote_offer_3", 0) end
		end,
		[ENGLAND] = function()
			if s.client.env.POPE_ELECTION_PANEL_OPEN then
				table.insert(rows, s.panel_vote(ENGLAND, "card_1"))
				if not first then first = { copy(s.host.env.CONCLAVE_MP_VOTES), copy(s.client.env.CONCLAVE_MP_VOTES) } end
			end
		end,
	}
	for turn = 10, 17 do s.round(turn, hooks) end
	eq(first, { { [ENGLAND] = "card_1" }, { [ENGLAND] = "card_1" } })
	ok(#rows >= 2, "England voted through the panel at each ballot of the vacancy")
	eq_model(s)
	eq(s.host.env.CONCLAVE_VACANCY_TURN, 0)
	eq(s.host.env.POPE_CONTROLLING_FACTION, FRANCE)
	-- The same conclave as England's vote sent straight through MP_Send (AC1): the panel adds nothing of its own to the model.
	local direct = ac1()
	eq_log(model_log(s.host), direct.host.log)
	eq_log(s.host.draws, direct.host.draws)
	eq(snapshot(s.host.env), snapshot(direct.host.env))
	-- The panel never takes SP's vote path.
	eq({ s.host.sp_vote_calls, s.client.sp_vote_calls }, { {}, {} })
end)

test("S-014 MP: the panel opens on the human's own PC at its own turn start while the See is vacant, and Decline sends nothing", function()
	local s = session({ ui = true })
	s.set_turn(9)
	s.turn_start(FRANCE)
	eq({ s.host.env.POPE_ELECTION_PANEL_OPEN, s.client.env.POPE_ELECTION_PANEL_OPEN }, { false, false })
	s.set_turn(10)
	s.turn_start(FRANCE)
	-- The Pope died at France's turn start: France's panel opens on France's PC only, with the Curia's man from the vacancy.
	eq({ s.host.env.POPE_ELECTION_PANEL_OPEN, s.host.env.CONCLAVE_PANEL_MP_VOTE, s.client.env.POPE_ELECTION_PANEL_OPEN }, { true, true, false })
	eq(s.host.env.CONCLAVE_PENDING_NAME, "")
	ok(s.row(FRANCE, "card_1") and s.row(FRANCE, "card_3"), "France's and England's men are listed")
	s.each(function(m) turn_end(m, FRANCE) end)
	eq(s.host.env.POPE_ELECTION_PANEL_OPEN, false)
	s.turn_start(PAPACY)
	eq({ s.host.env.POPE_ELECTION_PANEL_OPEN, s.client.env.POPE_ELECTION_PANEL_OPEN }, { false, false })
	s.turn_start(ENGLAND)
	eq({ s.host.env.POPE_ELECTION_PANEL_OPEN, s.client.env.POPE_ELECTION_PANEL_OPEN }, { false, true })
	s.click(ENGLAND, "button_vote_" .. tostring(s.row(ENGLAND, "card_1")))
	s.click(ENGLAND, "button_decline")
	eq(#s.net.queue, 0)
	s.net.deliver()
	s.client.run_timers()
	eq(s.client.env.POPE_ELECTION_PANEL_OPEN, false)
	s.each(function(m, env) eq(env.CONCLAVE_MP_VOTES, {}) end)
	eq_model(s)
	eq({ s.host.sp_vote_calls, s.client.sp_vote_calls }, { {}, {} })
end)

test("S-014 MP: the panel's Curia row votes for the Curia's man", function()
	local s = session({ ui = true })
	s.round(10, { [ENGLAND] = function() eq(s.panel_vote(ENGLAND, "curia"), 1) end })
	s.each(function(m, env) eq(env.CONCLAVE_MP_VOTES, { [ENGLAND] = "curia" }) end)
	eq_model(s)
end)

test("S-014 MP: no panel for a human with no cardinals, or with no MP_Send on every PC", function()
	local s = session({ ui = true, supports = support_list({ { 1, FRANCE } }) })
	s.round(10)
	eq({ s.host.env.POPE_ELECTION_PANEL_OPEN, s.client.env.POPE_ELECTION_PANEL_OPEN }, { true, false })
	local off = session({ ui = true, no_twase = true })
	off.round(10)
	eq({ off.host.env.POPE_ELECTION_PANEL_OPEN, off.client.env.POPE_ELECTION_PANEL_OPEN }, { false, false })
end)

test("S-014 MP: opening the panel on one PC prunes, draws and changes nothing, and lists the men the next ballot will see", function()
	-- France and England tie (2 cardinals, the same favour, one region each), so their order needs a draw; one of England's men has died.
	local s = session({ ui = true, supports = support_list({ { 1, FRANCE }, { 15, FRANCE }, { 3, ENGLAND }, { 4, ENGLAND }, { 5, ENGLAND } }) })
	s.round(10)
	s.each(function(m, env)
		env.FACTION_POPE_FAVOUR[ENGLAND] = 7
		env.COLLEGE_OF_CARDINALS.card_5.death_turn = 10
		env.CONCLAVE_TIE_ROLL = {}
		m.env.FACTION_TURN = ENGLAND
	end)
	s.client.env.Conclave_Turn_Start_Pope_UI_MP()
	eq(s.client.env.POPE_ELECTION_PANEL_OPEN, true)
	eq_model(s)
	ok(s.client.env.COLLEGE_OF_CARDINALS.card_5 ~= nil, "the dead man is still in the College until a synced prune")
	eq(s.client.env.CONCLAVE_TIE_ROLL, {})
	local listed = {}
	for _, party in ipairs(s.client.env.CONCLAVE_PANEL_PARTIES) do listed[party.candidate.key] = true end
	local _, parties = s.host.env.Get_Conclave_Candidates_Pope_College()
	local ballot = {}
	for _, party in ipairs(parties) do ballot[party.candidate.key] = true end
	eq(listed, ballot)
	ok(s.host.env.COLLEGE_OF_CARDINALS.card_5 == nil, "the synced list prunes him")
end)

------------------------------------------------ The College panel in MP (A1, rig 2026-11-28: Pisa's button_pope drew R 1000 on one PC)

local TIED_SUPPORTS = support_list({ { 1, FRANCE }, { 15, FRANCE }, { 3, ENGLAND }, { 4, ENGLAND }, { 5, ENGLAND }, { 7, ENGLAND } })

local function tied_session(clicks, until_turn, before)
	local s = session({ ui = true, supports = TIED_SUPPORTS })
	s.each(function(m, env) env.FACTION_POPE_FAVOUR[ENGLAND] = 7 end)
	if before then
		s.set_turn(9)
	end
	local function click_panel()
		if not clicks then return end
		for _ = 1, 2 do
			s.client.fire("ComponentLClickUp", { string = "button_pope", component = { id = "button_pope" } })
			s.client.env.Populate_College_Panel_Pope_UI(s.client.env.UIComponent("college_of_cardinals_panel"))
		end
	end
	click_panel()
	if until_turn then
		for turn = 10, until_turn do
			s.round(turn, { [ENGLAND] = click_panel })
		end
	end
	return s
end

local function same_as_unclicked(until_turn, before)
	local clicked = tied_session(true, until_turn, before)
	local plain = tied_session(false, until_turn, before)
	eq_log(model_log(clicked.client), model_log(plain.client))
	eq_log(clicked.client.draws, plain.client.draws)
	eq(snapshot(clicked.client.env), snapshot(plain.client.env))
	eq_log(model_log(clicked.host), model_log(plain.host))
	eq(snapshot(clicked.host.env), snapshot(plain.host.env))
	return clicked, plain
end

test("A1 MP: opening the College panel with the Pope seated, on one PC only, draws nothing and changes no saved state", function()
	local clicked = same_as_unclicked(nil, true)
	eq(clicked.client.env.CONCLAVE_TIE_ROLL, {})
end)

test("A1 MP: opening the College panel during the vacancy and after the election, on one PC only, changes nothing", function()
	same_as_unclicked(10)
	local clicked = same_as_unclicked(17)
	eq(clicked.host.env.CONCLAVE_VACANCY_TURN, 0)
	eq(clicked.client.env.CONCLAVE_TIE_ROLL, {})
end)

test("A1 MP: the College panel's candidates are the ones the ballot will see, and the draws exist before the ballot", function()
	local s = tied_session(false)
	s.round(10)
	s.each(function(m, env)
		local rolls = {}
		for k in next, env.CONCLAVE_TIE_ROLL do table.insert(rolls, k) end
		table.sort(rolls)
		eq(rolls, { ENGLAND, FRANCE })
	end)
	s.client.fire("ComponentLClickUp", { string = "button_pope", component = { id = "button_pope" } })
	local _, peeked = s.client.env.Peek_Conclave_Candidates_Pope_College()
	local _, ballot = s.host.env.Get_Conclave_Candidates_Pope_College()
	local function keys(parties)
		local out = {}
		for _, p in ipairs(parties) do table.insert(out, p.faction) end
		return out
	end
	eq(keys(peeked), keys(ballot))
	eq_model(s)
end)

test("A1 MP: a tie made during a human's turn is drawn at the next human's turn start, before that human's panel lists the candidates", function()
	local s = session({ ui = true, supports = support_list({ { 1, FRANCE }, { 15, FRANCE }, { 3, ENGLAND }, { 4, ENGLAND }, { 5, ENGLAND }, { 7, ENGLAND }, { 8, SICILY } }) })
	s.each(function(m, env) env.FACTION_POPE_FAVOUR[ENGLAND] = 7 end)
	s.round(10)
	s.each(function(m, env) eq(env.CONCLAVE_TIE_ROLL[SICILY], nil) end)
	s.set_turn(11)
	s.turn_start(FRANCE)
	s.each(function(m, env)
		env.Set_Support_Pope_College("card_10", SICILY)
		env.Set_Support_Pope_College("card_12", SICILY)
		env.FACTION_POPE_FAVOUR[SICILY] = 7
	end)
	s.turn_start(PAPACY)
	s.turn_start(ENGLAND)
	s.each(function(m, env) ok(env.CONCLAVE_TIE_ROLL[SICILY] ~= nil, "Sicily's draw exists before England's panel lists it") end)
	eq_model(s)
end)

test("A1 SP: the College panel still draws its places among the candidates as 1212's file does", function()
	local m, env = machine({ sp = true, local_faction = FRANCE, ui = true })
	listen(m, env)
	seat(env, TIED_SUPPORTS, { [1] = 501 })
	env.FACTION_POPE_FAVOUR[ENGLAND] = 7
	env.FACTION_POPE_FAVOUR[FRANCE] = 7
	m.fire("ComponentLClickUp", { string = "button_pope", component = { id = "button_pope" } })
	ok(#m.draws > 0, "SP rolls the ties when the panel opens")
end)

test("S-014 MP: an MP save from before S-014, with upstream's AUTOMATIC_POPE_SELECTION = true, still opens the See at the Pope's death", function()
	local m, env = machine({ local_faction = FRANCE, saved = { AUTOMATIC_POPE_SELECTION = true } })
	listen(m, env)
	seat(env, MP_SUPPORTS, { [1] = 501 })
	eq(env.AUTOMATIC_POPE_SELECTION, true)
	turn_start(m, FRANCE)
	eq(env.CONCLAVE_VACANCY_TURN, 10)
	eq(#only(m, { "spawn_character_into_family_tree" }), 0)
end)

------------------------------------------------ Offers of votes, per human

-- France 4 and England 4 cardinals both stand; Sicily (3) and Hungary (2) are AI realms that can sell their votes.
local OFFER_SUPPORTS = support_list({ { 1, FRANCE }, { 15, FRANCE }, { 3, ENGLAND }, { 4, ENGLAND }, { 5, ENGLAND }, { 7, ENGLAND },
	{ 8, SICILY }, { 10, SICILY }, { 12, HUNGARY }, { 13, HUNGARY } })

local function offers(england_choice)
	local s = session({ hungary = true, supports = OFFER_SUPPORTS, round = { FRANCE, PAPACY, ENGLAND, SICILY, HUNGARY } })
	s.round(10, {
		[FRANCE] = function() s.answer(FRANCE, "mk_dilemma_college_vote_offer_3", 0) end,
		[ENGLAND] = function() s.answer(ENGLAND, "mk_dilemma_college_vote_offer_2", england_choice) end,
	})
	return s
end

test("S-014 MP: each Catholic human gets its own offer of votes at its own turn start, and pays for its own", function()
	local s = offers(0)
	eq_machines(s)
	eq(at_turn_starts(s.host, { "trigger_dilemma" }), {
		{ FRANCE, { "trigger_dilemma", FRANCE, "mk_dilemma_college_vote_offer_3" } },
		{ ENGLAND, { "trigger_dilemma", ENGLAND, "mk_dilemma_college_vote_offer_2" } },
	})
	local env = s.host.env
	eq(env.COLLEGE_VOTE_PLEDGE, { [SICILY] = 10, [HUNGARY] = 10 })
	eq(env.COLLEGE_VOTE_PLEDGE_BUYER, { [SICILY] = FRANCE, [HUNGARY] = ENGLAND })
	eq_log(paid(s.host, { SICILY, HUNGARY }), { { "treasury_mod", SICILY, 9000 }, { "treasury_mod", HUNGARY, 6000 } })
	-- At the ballot each realm's cardinals vote for its buyer's candidate.
	local result
	s.each(function(m, env)
		local real = env.Hold_Conclave_Pope_College
		env.Hold_Conclave_Pope_College = function(...)
			local r = real(...)
			if m == s.host then result = r end
			return r
		end
	end)
	s.round(11)
	eq(result.pledged, 5)
	local by_party = {}
	for i = 1, #result.parties do by_party[result.parties[i].faction] = result.votes[i] end
	eq(by_party, { [FRANCE] = 4 + 3, [ENGLAND] = 4 + 2 })
	eq_machines(s)
end)

test("S-014 MP: an offer refused is no pledge, and each human is offered once per vacancy", function()
	local s = offers(1)
	eq(s.host.env.COLLEGE_VOTE_PLEDGE, { [SICILY] = 10 })
	eq(s.host.env.COLLEGE_VOTE_OFFER_MP, {})
	s.round(11)
	eq(#only(s.host, { "trigger_dilemma" }), 2)
	eq_machines(s)
end)

test("S-014 MP: an answer to an earlier vacancy's offer pays the realm but leaves this vacancy's pledge to the other human alone", function()
	local s = session()
	s.round(10)
	s.each(function(m, env)
		eq(env.COLLEGE_VOTE_OFFER_MP[FRANCE], { SICILY, "10", "3" })
		env.CONCLAVE_VACANCY_TURN = 14
		env.COLLEGE_VOTE_PLEDGE[SICILY] = 14
		env.COLLEGE_VOTE_PLEDGE_BUYER[SICILY] = ENGLAND
	end)
	s.turn_start(FRANCE)
	s.answer(FRANCE, "mk_dilemma_college_vote_offer_3", 0)
	s.each(function(m, env)
		eq({ env.COLLEGE_VOTE_PLEDGE, env.COLLEGE_VOTE_PLEDGE_BUYER }, { { [SICILY] = 14 }, { [SICILY] = ENGLAND } })
		eq_log(paid(m, { SICILY }), { { "treasury_mod", SICILY, 9000 } })
	end)
	eq_machines(s)
end)

------------------------------------------------ Goodwill per human (COLLEGE_GOODWILL, M1)

test("S-014 MP: two humans who helped elect the same realm's man each have its goodwill, and each one's ends at its own turn start", function()
	local s = session()
	s.each(function(m, env)
		env.CURRENT_POPE = 2
		env.LAST_POPE = 10
		m.set_turn(12)
		env.Reward_Backing_Winner_Pope_College(FRANCE, SICILY)
		env.Reward_Backing_Winner_Pope_College(ENGLAND, SICILY)
	end)
	eq(s.host.env.COLLEGE_GOODWILL, { [SICILY .. "|" .. FRANCE] = 22, [SICILY .. "|" .. ENGLAND] = 22 })
	s.round(21)
	eq(#only(s.host, { "cai_strategic_stance_manager_clear_all_promotions_between_factions" }), 0)
	s.round(22)
	eq(at_turn_starts(s.host, { "cai_strategic_stance_manager_clear_all_promotions_between_factions" }), {
		{ FRANCE, { "cai_strategic_stance_manager_clear_all_promotions_between_factions", SICILY, FRANCE } },
		{ ENGLAND, { "cai_strategic_stance_manager_clear_all_promotions_between_factions", SICILY, ENGLAND } },
	})
	eq(s.host.env.COLLEGE_GOODWILL, {})
	eq_machines(s)
end)

------------------------------------------------ Save and load

test("S-014 MP: a save between a vote and the ballot, loaded on a fresh machine, holds the ballot with that vote", function()
	local continuous = ac1()
	-- The same session saved after England's vote at turn 10, then loaded on fresh machines with other local factions.
	local s = session()
	s.round(10, {
		[FRANCE] = function() s.answer(FRANCE, "mk_dilemma_college_vote_offer_3", 0) end,
		[ENGLAND] = function() s.vote(ENGLAND, "card_1") end,
	})
	s.host.save()
	local saved_draws = #s.host.draws
	local saved_log = #s.host.log
	eq(s.host.env.CONCLAVE_MP_VOTES, { [ENGLAND] = "card_1" })
	local net = Net.new()
	local loaded = {}
	for i, spec in ipairs({ { ENGLAND, "reverse" }, { FRANCE, "forward" } }) do
		local m, env = machine({ local_faction = spec[1], pairs = spec[2], turn = 10, saved = s.host.saved, seed = s.host.rng_state() })
		listen(m, env)
		net.attach(m, env, spec[1])
		env.Add_MP_Send_Listeners()
		loaded[i] = m
	end
	net.deliver()
	for _, m in ipairs(loaded) do
		eq(snapshot(m.env), snapshot(s.host.env))
	end
	local r = { net = net, machines = loaded, host = loaded[2], client = loaded[1] }
	local function round(turn, hooks)
		for _, key in ipairs(MP_ROUND) do
			for _, m in ipairs(loaded) do m.set_turn(turn) turn_start(m, key) end
			if hooks and hooks[key] then hooks[key]() end
		end
	end
	local hooks = { [ENGLAND] = function()
		if r.host.env.CONCLAVE_VACANCY_TURN > 0 then
			r.client.env.Send_Conclave_Vote_Pope_College("card_1")
			net.deliver()
		end
	end }
	for turn = 11, 17 do round(turn, hooks) end
	local tail = {}
	for i = saved_log + 1, #continuous.host.log do table.insert(tail, continuous.host.log[i]) end
	eq_log(loaded[2].log, tail)
	local draws = {}
	for i = saved_draws + 1, #continuous.host.draws do table.insert(draws, continuous.host.draws[i]) end
	eq_log(loaded[2].draws, draws)
	eq_log(loaded[1].log, loaded[2].log)
	eq(snapshot(loaded[1].env), snapshot(continuous.host.env))
end)

test("S-014 MP: an MP save from before the conclave ran in MP loads with no votes, offers or pledges", function()
	local m, env = machine({ local_faction = FRANCE, turn = 20, saved = { CURRENT_POPE = 2, LAST_POPE = 10 } })
	listen(m, env)
	eq({ env.CONCLAVE_MP_VOTES, env.COLLEGE_VOTE_OFFER_MP, env.COLLEGE_VOTE_OFFERED_MP, env.COLLEGE_VOTE_PLEDGE_BUYER }, { {}, {}, {}, {} })
end)

------------------------------------------------ SP against the new original/ (AC3)

local SP_ROUND = { FRANCE, PAPACY, ENGLAND, SICILY }

-- SP-A: France (3 cardinals, its priest first) accepts England's offer of votes (AI here, 4 cardinals) and declines to direct its
-- cardinals at each ballot (the panel's Decline). The ballots go on until someone is elected.
local function sp_offer(original)
	local m, env = machine({ sp = true, local_faction = FRANCE, original = original, panel = true })
	listen(m, env)
	env.FACTION_POPE_FAVOUR[FRANCE] = 7
	seat(env, MP_SUPPORTS, { [1] = 501 })
	for turn = 10, 17 do
		m.set_turn(turn)
		for _, key in ipairs(SP_ROUND) do
			turn_start(m, key)
			if key == FRANCE then
				if turn == 10 then answer(m, FRANCE, "mk_dilemma_college_vote_offer_4", 0) end
				if env.CONCLAVE_PENDING_NAME ~= "" then env.Resolve_Pending_Conclave_Pope_College(nil) end
				turn_end(m, FRANCE)
			end
		end
	end
	return m, env
end

test("S-014 SP AC3: given SP, when a conclave runs with an offer of votes accepted, then it matches the new original", function()
	local base, env_base = sp_offer(true)
	local ours, env = sp_offer(false)
	eq_log(ours.log, base.log)
	eq_log(ours.draws, base.draws)
	eq(snapshot(env).college, snapshot(env_base).college)
	eq({ env.POPE_CONTROLLING_FACTION, env.CONCLAVE_VACANCY_TURN, env.CONCLAVE_BALLOTS, env.COLLEGE_VOTE_PLEDGE },
		{ env_base.POPE_CONTROLLING_FACTION, env_base.CONCLAVE_VACANCY_TURN, env_base.CONCLAVE_BALLOTS, env_base.COLLEGE_VOTE_PLEDGE })
	eq_log(paid(ours, { ENGLAND }), { { "treasury_mod", ENGLAND, 12000 } })
	ok(#only(ours, { "spawn_character_into_family_tree" }) == 1, "a Pope was elected")
end)

-- SP-B: Sicily (AI) has 10 cardinals, its priest (701) first; France (3) refuses Sicily's offer and votes for Sicily's man, who wins; the
-- goodwill France earns ends ten turns later.
local SP_SICILY = support_list({ { 1, SICILY }, { 3, SICILY }, { 4, SICILY }, { 5, SICILY }, { 7, SICILY }, { 8, SICILY }, { 10, SICILY },
	{ 12, SICILY }, { 13, SICILY }, { 15, FRANCE } })

local function sp_backed(original)
	local m, env = machine({ sp = true, local_faction = FRANCE, original = original, panel = true })
	listen(m, env)
	env.FACTION_POPE_FAVOUR[FRANCE] = 7
	seat(env, SP_SICILY, { [1] = 701 })
	local result
	for turn = 10, 22 do
		m.set_turn(turn)
		for _, key in ipairs(SP_ROUND) do
			turn_start(m, key)
			if key == FRANCE then
				if turn == 10 then answer(m, FRANCE, "mk_dilemma_college_vote_offer_10", 1) end
				if env.CONCLAVE_PENDING_NAME ~= "" then result = env.Resolve_Pending_Conclave_Pope_College(1) end
			end
		end
	end
	return m, env, result
end

test("S-014 SP AC3: given SP, when the player helps elect another realm's priest, then the kill, the reward and the goodwill match the new original", function()
	local base, env_base = sp_backed(true)
	local ours, env, result = sp_backed(false)
	eq_log(ours.log, base.log)
	eq_log(ours.draws, base.draws)
	eq(snapshot(env).college, snapshot(env_base).college)
	eq(env.POPE_CONTROLLING_FACTION, SICILY)
	eq(result.backed_winner, true)
	eq_log(only(ours, { "kill_character" }), { { "kill_character", "character_cqi:3", false, false }, { "kill_character", "character_cqi:701", false, false } })
	eq(#only(ours, { "cai_strategic_stance_manager_clear_all_promotions_between_factions" }), 1)
	eq(env.COLLEGE_GOODWILL, {})
end)
