-- S-015: the priests' Papal Favour skill and the spies' Undermine Papal Favour in MP (mechanics_pope_favour.lua, 1212 25.11.26).
-- The favour itself is given at the realm's synced turn start. A skill purchase and a spy's result come from engine events that are
-- not known to be synced (Q12 class), so in MP only the owner's PC sends them through MP_Send and every PC acts on the message.
-- Without the path: a priest's first level still counts (has_skill is model state), his second level and the spy action do nothing.
-- SP follows the new original/.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")
local Net = require("lib/twase_net")

local CATHOLIC = "att_rel_chr_catholic"
local FRANCE, ENGLAND, PAPACY, SICILY, AYYUBIDS = "mk_fact_france", "mk_fact_england", "mk_fact_papacy", "mk_fact_sicily", "mk_fact_ayyubids"
local ROUND = { FRANCE, PAPACY, ENGLAND, SICILY, AYYUBIDS }
local SKILL_W, SKILL_E = "mk_skill_w_priest_papal_favour", "mk_skill_e_priest_papal_favour"
local FRENCH_PRIEST, ENGLISH_PRIEST, SICILIAN_PRIEST, FRENCH_SPY, SICILIAN_SPY = 501, 601, 701, 502, 702

local MISSING_REGIONS = { "att_reg_gallaecia_bracara", "att_reg_italia_fiorentia", "att_reg_liguria_segusio", "att_reg_liguria_genua",
	"att_reg_liguria_mediolanum", "att_reg_venetia_ravenna", "att_reg_venetia_verona" }

-- The humans' priests have not bought the skill yet; Sicily's (AI) has it from the start.
local function world()
	return {
		{ name = FRANCE, human = true, religion = CATHOLIC, leader_cqi = 1, treasury = 60000, regions = { "att_reg_gallia_lutetia" },
			character_details = { { cqi = FRENCH_PRIEST, type = "dignitary", rank = 5, age = 48, forename = "names_name_fr_priest" },
				{ cqi = FRENCH_SPY, type = "spy", rank = 3, age = 30 } } },
		{ name = ENGLAND, human = true, religion = CATHOLIC, leader_cqi = 2, treasury = 60000, regions = { "att_reg_britannia_inferior_lindum" },
			character_details = { { cqi = ENGLISH_PRIEST, type = "dignitary", rank = 6, age = 52, forename = "names_name_en_priest" } } },
		{ name = PAPACY, religion = CATHOLIC, leader_cqi = 3, regions = { "att_reg_italia_roma" } },
		{ name = SICILY, religion = CATHOLIC, leader_cqi = 4, treasury = 100000, regions = { "att_reg_italia_neapolis" },
			character_details = { { cqi = SICILIAN_PRIEST, type = "dignitary", rank = 4, age = 40, skills = { [SKILL_W] = true } },
				{ cqi = SICILIAN_SPY, type = "spy", rank = 3, age = 30 } } },
		{ name = AYYUBIDS, religion = "att_rel_semitic_paganism", leader_cqi = 5, regions = { "att_reg_aegyptus_alexandria" } },
	}
end

-- One machine with mechanics_pope.lua, the College, the favour file and MP_Send; crusades and the pope UI are not loaded.
-- opts.original: 1212's files only. opts.upstream_favour: upstream's favour file over our others. opts.no_twase: this PC has no TWASE.
local function machine(net, opts)
	local factions = world()
	local m = Mock.new({ multiplayer = opts.multiplayer, local_faction = opts.local_faction, turn = 2, seed = opts.seed,
		factions = factions, missing_regions = MISSING_REGIONS })
	m.world = factions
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
	local paths = { "common/mk1212_common.lua", "mechanics/pope/mechanics_pope.lua" }
	if not opts.original then
		paths = { "common/mk1212_common.lua", "common/mk1212_mp_choice.lua", "common/mk1212_mp_send.lua", "mechanics/pope/mechanics_pope.lua" }
	end
	local env = Scenario.load(m, paths, { modules = modules, original = opts.original })
	env.script_error = function(msg) table.insert(m.log, { "script_error", msg }) end
	env.Decision_MP_Offer = function() return false end -- mechanics_decisions.lua (not loaded)
	for _, name in ipairs({ "Enable_Decision", "Disable_Decision", "Remove_Decision", "Add_Decision", "Register_Decision" }) do
		env[name] = function() end
	end
	env.FACTIONS_DFN_LEVEL = {}
	if net and not opts.no_twase then net.attach(m, env, opts.local_faction) end
	env.Add_Crusade_Event_Listeners = function() end
	env.Add_Pope_UI_Listeners = function() end
	env.Add_Pope_UI_MP_Listeners = function() end
	env.Add_Pope_Listeners()
	if env.Add_MP_Send_Listeners then env.Add_MP_Send_Listeners() end
	env.FACTION_POPE_FAVOUR[FRANCE] = 6
	env.FACTION_POPE_FAVOUR[ENGLAND] = 7
	env.FACTION_POPE_FAVOUR[SICILY] = 5
	m.env = env
	return m, env
end

-- France's PC and England's PC, joined by one TWASE network. opts.host / opts.client go to each machine.
local function session(opts)
	opts = opts or {}
	local net = Net.new()
	local a = machine(net, setmetatable({ multiplayer = true, local_faction = FRANCE }, { __index = opts.host or {} }))
	local b = machine(net, setmetatable({ multiplayer = true, local_faction = ENGLAND }, { __index = opts.client or {} }))
	net.deliver()
	for _, m in ipairs({ a, b }) do
		for i = #m.log, 1, -1 do m.log[i] = nil end
		for i = #m.draws, 1, -1 do m.draws[i] = nil end -- the College's seeding at load
	end
	return net, a, b
end

local function faction(m, key) return m.cm:model():world():faction_by_key(key) end
local function character(m, cqi) return m.cm:model():character_for_command_queue_index(cqi) end

local function detail(m, faction_name, cqi)
	for _, f in ipairs(m.world) do
		if f.name == faction_name then
			for _, c in ipairs(f.character_details) do
				if c.cqi == cqi then return c end
			end
		end
	end
end

local function run(m, first, last)
	for turn = first, last do
		m.set_turn(turn)
		for _, key in ipairs(ROUND) do
			local f = faction(m, key)
			table.insert(m.log, { "turn_start", key })
			m.fire("FactionTurnStart", { faction = function() return f end })
		end
	end
end

-- A committed skill purchase: the skill is owned from now on, and the engine raises CharacterSkillPointAllocated.
local function buy(m, faction_name, cqi, skill)
	local c = detail(m, faction_name, cqi)
	c.skills = c.skills or {}
	c.skills[skill] = true
	m.fire("CharacterSkillPointAllocated", {
		character = function() return character(m, cqi) end,
		skill_point_spent_on = function() return skill end,
	})
end

-- A spy's finished Undermine Papal Favour (hinder_settlement with authority) against a settlement of target.
local function spy_action(m, cqi, target, succeeded, ability, attribute)
	m.fire("CharacterGarrisonTargetAction", {
		ability = function() return ability or "hinder_settlement" end,
		attribute = function() return attribute or "authority" end,
		character = function() return character(m, cqi) end,
		garrison_residence = function()
			return { is_null_interface = function() return false end, faction = function() return faction(m, target) end }
		end,
		mission_result_success = function() return succeeded end,
		mission_result_critial_success = function() return false end,
	})
end

local function copy(v)
	if type(v) ~= "table" then return v end
	local out = {}
	for k, x in next, v do out[k] = copy(x) end
	return out
end

local function state(env)
	return copy({ favour = env.FACTION_POPE_FAVOUR, levels = env.PRIEST_PAPAL_FAVOUR_LEVELS, awarded = env.PRIEST_PAPAL_FAVOUR_AWARDED,
		cardinal = env.PRIEST_CARDINAL_SUPPORT_AWARDED, college = env.COLLEGE_OF_CARDINALS })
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

local function messages(m, title)
	local out = {}
	for _, e in ipairs(m.log) do
		if e[1] == "show_message_event" and e[3] == title then table.insert(out, e) end
	end
	return out
end

------------------------------------------------ Priests (AC1)

-- France buys both levels, England the first; Sicily's AI priest has the skill from the start. events: "owner" (the purchase event
-- fires on the buyer's PC only) or "all" (on every PC).
local function priest_campaign(events, opts)
	local net, a, b = session(opts)
	local fire_on = function(owner) if events == "all" then return { a, b } end return { owner } end
	for _, m in ipairs(fire_on(a)) do buy(m, FRANCE, FRENCH_PRIEST, SKILL_W) end
	for _, m in ipairs(fire_on(a)) do buy(m, FRANCE, FRENCH_PRIEST, SKILL_W) end
	for _, m in ipairs(fire_on(b)) do buy(m, ENGLAND, ENGLISH_PRIEST, SKILL_E) end
	-- The skills are model state: they show on every PC whether or not the event did.
	for _, m in ipairs({ a, b }) do
		detail(m, FRANCE, FRENCH_PRIEST).skills = { [SKILL_W] = true }
		detail(m, ENGLAND, ENGLISH_PRIEST).skills = { [SKILL_E] = true }
	end
	net.deliver()
	for _, m in ipairs({ a, b }) do run(m, 2, 4) end
	return a, b
end

for _, events in ipairs({ "owner", "all" }) do
	test("S-015 MP: given a priest with favour skills, when the round runs, then the favour changes are equal on both machines (purchase event on " .. events .. " PCs)", function()
		local a, b = priest_campaign(events)
		eq_log(a.log, b.log)
		eq_log(a.draws, b.draws)
		eq(state(a.env), state(b.env))
		eq(a.env.PRIEST_PAPAL_FAVOUR_LEVELS[FRENCH_PRIEST .. "|" .. SKILL_W], 2)
		eq(a.env.PRIEST_PAPAL_FAVOUR_LEVELS[ENGLISH_PRIEST .. "|" .. SKILL_E], 1)
		eq(a.env.PRIEST_PAPAL_FAVOUR_AWARDED, { [tostring(FRENCH_PRIEST)] = 1, [tostring(ENGLISH_PRIEST)] = 1, [tostring(SICILIAN_PRIEST)] = 1 })
		eq(a.env.PRIEST_CARDINAL_SUPPORT_AWARDED, { [tostring(FRENCH_PRIEST)] = 1 }) -- level two, a human's only
		local won = messages(a, "message_event_text_text_mk_event_priest_cardinal_support_title")
		eq(#won, 1)
		eq(won[1][2], FRANCE)
	end)
end

test("S-015 MP: each priest's reward comes once, at his realm's own turn start", function()
	local a = priest_campaign("owner")
	local gains, turn = {}, nil
	for _, e in ipairs(a.log) do
		if e[1] == "turn_start" then turn = e[2] end
		if e[1] == "show_message_event" and e[4] == "message_event_text_text_mk_event_pope_favour_increase_primary_priest_papal_favour" then
			table.insert(gains, { turn, e[2] })
		end
	end
	eq(gains, { { FRANCE, FRANCE }, { ENGLAND, ENGLAND }, { SICILY, SICILY } })
end)

test("S-015 MP: without the path, a priest's first level still counts on both machines; the second waits", function()
	local a, b = priest_campaign("owner", { client = { no_twase = true } })
	ok(not a.env.MP_Send_Available(), "path on")
	eq_log(a.log, b.log)
	eq_log(a.draws, b.draws)
	eq(state(a.env), state(b.env))
	eq(a.env.PRIEST_PAPAL_FAVOUR_AWARDED[tostring(FRENCH_PRIEST)], 1)
	eq(a.env.PRIEST_CARDINAL_SUPPORT_AWARDED, {})
	eq(#messages(a, "message_event_text_text_mk_event_priest_cardinal_support_title"), 0)
end)

test("S-015 MP: a purchase message for another realm's priest, or a skill he doesn't own, is dropped on every machine", function()
	local net, a, b = session()
	for _, m in ipairs({ a, b }) do detail(m, FRANCE, FRENCH_PRIEST).skills = { [SKILL_W] = true } end
	net.inject(ENGLAND, "mpfix1|priest_favour_skill|character=" .. FRENCH_PRIEST .. ",skill=" .. SKILL_W)
	net.inject(FRANCE, "mpfix1|priest_favour_skill|character=" .. FRENCH_PRIEST .. ",skill=" .. SKILL_E)
	net.inject(FRANCE, "mpfix1|priest_favour_skill|character=" .. FRENCH_PRIEST .. ",skill=mk_skill_w_spy_papal_intrigue")
	net.deliver()
	eq(a.env.PRIEST_PAPAL_FAVOUR_LEVELS[FRENCH_PRIEST .. "|" .. SKILL_W], nil)
	eq(state(a.env), state(b.env))
end)

test("S-015 MP: purchase levels survive a save and load", function()
	local net, a = session()
	buy(a, FRANCE, FRENCH_PRIEST, SKILL_W)
	buy(a, FRANCE, FRENCH_PRIEST, SKILL_W)
	net.deliver()
	a.save()
	local c = machine(nil, { multiplayer = true, local_faction = ENGLAND })
	detail(c, FRANCE, FRENCH_PRIEST).skills = { [SKILL_W] = true }
	for k, v in pairs(a.saved) do c.saved[k] = v end
	c.load()
	eq(c.env.PRIEST_PAPAL_FAVOUR_LEVELS[FRENCH_PRIEST .. "|" .. SKILL_W], 2)
end)

test("original/ in MP: a priest's favour skill gives nothing (the gate S-015 lifts)", function()
	local m = machine(nil, { multiplayer = true, local_faction = FRANCE, upstream_favour = true })
	detail(m, FRANCE, FRENCH_PRIEST).skills = { [SKILL_W] = true }
	run(m, 2, 3)
	eq(m.env.PRIEST_PAPAL_FAVOUR_AWARDED, {})
end)

------------------------------------------------ Spies (AC2)

local function spy_campaign(events, succeeded, target, opts)
	local net, a, b = session(opts)
	for _, m in ipairs(events == "all" and { a, b } or { a }) do spy_action(m, FRENCH_SPY, target or ENGLAND, succeeded) end
	net.deliver()
	return a, b
end

for _, events in ipairs({ "owner", "all" }) do
	test("S-015 MP: given a spy uses Undermine Papal Favour, when it resolves, then the outcome and draws are equal on both machines (event on " .. events .. " PCs)", function()
		local a, b = spy_campaign(events, true)
		eq_log(a.log, b.log)
		eq_log(a.draws, b.draws)
		ok(#a.draws > 0, "no draw for the loss")
		eq(state(a.env), state(b.env))
		local loss = 7 - a.env.FACTION_POPE_FAVOUR[ENGLAND]
		ok(loss >= 1 and loss <= 3, "England lost " .. tostring(loss))
		local told = messages(a, "message_event_text_text_mk_event_spy_papal_intrigue_title")
		eq(#told, 1)
		eq(told[1][2], FRANCE)
		eq(told[1][5], "message_event_text_text_mk_event_spy_papal_intrigue_secondary_success_" .. loss)
	end)
end

test("S-015 MP: a failed Undermine Papal Favour takes nothing and draws nothing, on both machines", function()
	local a, b = spy_campaign("owner", false)
	eq_log(a.log, b.log)
	eq(#a.draws, 0)
	eq(#b.draws, 0)
	eq(a.env.FACTION_POPE_FAVOUR[ENGLAND], 7)
	eq(messages(a, "message_event_text_text_mk_event_spy_papal_intrigue_title")[1][5],
		"message_event_text_text_mk_event_spy_papal_intrigue_secondary_failure")
end)

test("S-015 MP: against a realm whose favour can't fall, the spy's success does nothing, on both machines", function()
	local a, b = spy_campaign("owner", true, AYYUBIDS)
	eq_log(a.log, b.log)
	eq(#a.draws, 0)
	eq(messages(b, "message_event_text_text_mk_event_spy_papal_intrigue_title")[1][5],
		"message_event_text_text_mk_event_spy_papal_intrigue_secondary_not_catholic")
end)

test("S-015 MP: an AI spy, and other spy actions, send and change nothing", function()
	local net, a, b = session()
	for _, m in ipairs({ a, b }) do
		spy_action(m, SICILIAN_SPY, ENGLAND, true)
		spy_action(m, FRENCH_SPY, ENGLAND, true, "hinder_settlement", "subterfuge")
	end
	eq(#net.queue, 0)
	net.deliver()
	eq(#a.draws, 0)
	eq(a.env.FACTION_POPE_FAVOUR[ENGLAND], 7)
	eq_log(a.log, b.log)
end)

test("S-015 MP: without the path, the spy action does nothing on any machine", function()
	local a, b = spy_campaign("owner", true, ENGLAND, { client = { no_twase = true } })
	eq_log(a.log, b.log)
	eq(#a.draws, 0)
	eq(a.env.FACTION_POPE_FAVOUR[ENGLAND], 7)
end)

test("S-015 MP: a spy message with a bad result is dropped on every machine", function()
	local net, a, b = session()
	net.inject(FRANCE, "mpfix1|spy_papal_intrigue|result=critical,target=" .. ENGLAND)
	net.inject(FRANCE, "mpfix1|spy_papal_intrigue|result=success,target=" .. FRANCE)
	net.deliver()
	eq(#a.draws, 0)
	eq(a.env.FACTION_POPE_FAVOUR[ENGLAND], 7)
	eq(a.env.FACTION_POPE_FAVOUR[FRANCE], 6)
	eq_log(a.log, b.log)
end)

------------------------------------------------ SP

local function sp_campaign(original)
	local m = machine(nil, { multiplayer = false, local_faction = FRANCE, original = original, seed = 7 })
	buy(m, FRANCE, FRENCH_PRIEST, SKILL_W)
	buy(m, FRANCE, FRENCH_PRIEST, SKILL_W)
	run(m, 2, 3)
	spy_action(m, FRENCH_SPY, ENGLAND, true)
	spy_action(m, FRENCH_SPY, ENGLAND, false)
	spy_action(m, SICILIAN_SPY, FRANCE, true)
	return m
end

test("S-015 SP: priests and spies follow the new original/", function()
	local ours = sp_campaign(false)
	local theirs = sp_campaign(true)
	eq_log(only(ours, { "show_message_event", "apply_effect_bundle", "remove_effect_bundle", "turn_start" }),
		only(theirs, { "show_message_event", "apply_effect_bundle", "remove_effect_bundle", "turn_start" }))
	eq_log(ours.draws, theirs.draws)
	eq(state(ours.env), state(theirs.env))
	eq(ours.env.PRIEST_CARDINAL_SUPPORT_AWARDED, { [tostring(FRENCH_PRIEST)] = 1 })
end)
