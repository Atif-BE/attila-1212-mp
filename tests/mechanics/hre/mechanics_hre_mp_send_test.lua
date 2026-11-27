-- HREU-4 (HRE slice C, notes/mechanics/hre/MP_PLAN.md): with TWASE on every machine, the HRE panel's vote, back-candidate,
-- decree and reform buttons act at once through MP_Send, on every machine, after a model re-check. Without the path the
-- panel stays view only. HRER-6: reform 9 leaves human members independent in MP.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")
local Net = require("lib/twase_net")

local SCRIPTS = { "common/mk1212_common.lua", "common/mk1212_vassal_tracking.lua", "common/mk1212_mp_choice.lua",
	"common/mk1212_mp_send.lua", "mechanics/hre/mechanics_hre.lua" }
local SCRIPTS_SP = { "common/mk1212_common.lua", "common/mk1212_vassal_tracking.lua", "common/mk1212_mp_choice.lua",
	"mechanics/hre/mechanics_hre.lua" }
local MEMBERS = { "mk_fact_hre", "mk_fact_bavaria", "mk_fact_saxony", "mk_fact_bohemia", "mk_fact_trier", "mk_fact_austria",
	"mk_fact_milan", "mk_fact_genoa", "mk_fact_pisa", "mk_fact_verona", "mk_fact_savoy" }
local HOST, CLIENT = "mk_fact_bavaria", "mk_fact_saxony"
local REFORM_BUTTON = "hre_reform_kufursten_Reform_Button"
local NO_TWASE_TOOLTIP = "In multiplayer this needs TWASE on every player's PC."

local button_state = "active"

local function ui_stub(record)
	local stub = {}
	return setmetatable(stub, { __index = function(_, method)
		if method == "Position" or method == "Bounds" then return function() return 0, 0 end end
		if method == "ChildCount" then return function() return 0 end end
		if method == "Id" then return function() return "HRE_Panel" end end
		if method == "CurrentState" then return function() return button_state end end
		if method == "GetStateText" or method == "GetTooltipText" then return function() return "" end end
		return function(_, ...)
			if method == "SetStateText" or method == "SetTooltipText" or method == "SetState" then
				table.insert(record, { method, (...) })
			end
			return stub
		end
	end })
end

local function machine(net, local_faction, opts)
	local humans = opts.humans or { [HOST] = true, [CLIENT] = true }
	local factions = {}
	for i, key in ipairs(MEMBERS) do
		local region = "att_reg_" .. i
		if opts.dead and opts.dead[key] then region = nil end
		table.insert(factions, { name = key, human = humans[key], regions = { region }, treasury = 5000 - i * 100,
			leader_cqi = 100 + i })
	end
	table.insert(factions, { name = "mk_fact_sicily", human = humans.mk_fact_sicily, regions = { "r_sicily" }, leader_cqi = 900 })
	local m = Mock.new({ multiplayer = opts.multiplayer ~= false, local_faction = local_faction, new_game = true, seed = 7,
		factions = factions, missing_factions = { "nil" } })
	local env = Scenario.load(m, opts.multiplayer == false and SCRIPTS_SP or SCRIPTS)
	env.script_error = function(msg) table.insert(m.log, { "script_error", msg }) end
	env.FACTIONS_DFN_LEVEL = setmetatable({}, { __index = function() return 1 end })
	env.FACTIONS_TO_FACTIONS_VASSALIZED = {}
	env.FACTION_EXCOMMUNICATED = {}
	env.mkHRE.factions_start = env.DeepCopy(MEMBERS)
	env.mkHRE.factions_to_states_start = { mk_fact_hre = "emperor", mk_fact_bavaria = "neutral", mk_fact_saxony = "loyal", mk_fact_bohemia = "discontent" }
	env.mkHRE.elector_votes_start = {}
	env.mkHRE.historical_electors = { "mk_fact_bohemia", "mk_fact_trier" }
	env.mkHRE.regions = { "att_reg_1", "att_reg_2", "att_reg_3", "att_reg_4", "att_reg_5", "att_reg_6" }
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
	env.POPULATION_REGIONS_POPULATIONS = {}
	env.POPULATION_FACTION_TOTAL_POPULATIONS = {}
	env.Round_Number_Text = tostring
	env.Get_DFN_Localisation = function(key) return key end
	env.Does_Faction_Border_Faction = function() return true end
	env.DFN_Enable_Forming_Kingdoms = function() end
	env.DFN_Disable_Forming_Kingdoms = function() end
	env.DFN_Refresh_Faction_Name = function() end
	env.Refresh_Region_Growths_Population = function() end
	env.Apply_Region_Economy_Factionwide = function() end
	if net and not opts.no_twase then net.attach(m, env, local_faction) end
	env.Add_HRE_Listeners()
	if net then env.Add_MP_Send_Listeners() end
	return m, env
end

-- Host (Bavaria) and client (Saxony) loaded, the handshake run, at the host's turn, both panels open.
local function session(opts)
	opts = opts or {}
	button_state = "active"
	local net = Net.new()
	local hm, henv = machine(net, opts.host_faction or HOST, opts.host or opts)
	local cm_, cenv = machine(net, opts.client_faction or CLIENT, opts.client or opts)
	net.deliver()
	for _, env in ipairs({ henv, cenv }) do
		env.FACTION_TURN = opts.turn or opts.host_faction or HOST
		if opts.setup then opts.setup(env) end
	end
	if not opts.no_panel then
		hm.fire("ComponentLClickUp", { string = "button_hre", component = {} })
		cm_.fire("ComponentLClickUp", { string = "button_hre", component = {} })
	end
	hm.log, cm_.log = {}, {}
	return net, hm, henv, cm_, cenv
end

local function click(m, name) m.fire("ComponentLClickUp", { string = name, component = {} }) end
local function hover(m, name) m.fire("ComponentMouseOn", { string = name, component = {} }) end

local function has(record, method, value)
	for _, e in ipairs(record) do
		if e[1] == method and (value == nil or e[2] == value) then return true end
	end
	return false
end

local function state(env)
	local h = env.mkHRE
	return { votes = env.DeepCopy(h.elector_votes), reform_votes = env.DeepCopy(h.reforms_votes), decree = h.active_decree,
		decree_turns = h.active_decree_turns_left, reform = h.current_reform, authority = h.imperial_authority,
		electors = env.DeepCopy(h.elector_factions), factions = env.DeepCopy(h.factions) }
end

local function same_everywhere(hm, henv, cm_, cenv)
	eq_log(cm_.log, hm.log)
	eq(cm_.draws, hm.draws)
	eq(state(cenv), state(henv))
	eq(henv.errors, {})
	eq(cenv.errors, {})
end

local function emperor(key)
	return function(env)
		env.mkHRE.emperor_key = key
		env.mkHRE.factions_to_states[key] = "emperor"
		env.mkHRE.factions_to_states.mk_fact_hre = "neutral"
		env.mkHRE.imperial_authority = 100
	end
end

-- Elections (HREL-3).

test("HREU-4: the vote button sends the selected candidate, and the vote lands on every machine", function()
	local net, hm, henv, cm_, cenv = session()
	ok(henv.MP_Send_Available(), "path off")
	click(hm, "mk_fact_trier_logo")
	click(hm, "button_vote")
	eq(#net.queue, 1)
	eq(net.queue[1].text, "mpfix1|hre_vote|candidate=mk_fact_trier")
	ok(has(henv.ui, "SetState", "inactive"), "clicked button not made inactive, as in SP")
	net.deliver()
	eq(henv.mkHRE.elector_votes[HOST], "mk_fact_trier")
	same_everywhere(hm, henv, cm_, cenv)
end)

test("HREU-4: a vote for the pretender lands on every machine", function()
	local net, hm, henv, cm_, cenv = session({ setup = function(env) env.mkHRE.emperor_pretender_key = "mk_fact_sicily" end })
	click(hm, "mk_fact_sicily_logo")
	click(hm, "button_vote")
	net.deliver()
	eq(henv.mkHRE.elector_votes[HOST], "mk_fact_sicily")
	same_everywhere(hm, henv, cm_, cenv)
end)

test("HREU-4: backing a member's candidate takes that candidate on every machine", function()
	local net, hm, henv, cm_, cenv = session({ setup = function(env)
		env.mkHRE.elector_votes.mk_fact_trier = "mk_fact_bohemia"
		env.mkHRE.elector_votes.mk_fact_bohemia = "mk_fact_hre"
		env.mkHRE.elector_votes[HOST] = "mk_fact_hre"
	end })
	click(hm, "mk_fact_trier_logo")
	click(hm, "button_back_candidate")
	eq(net.queue[1].text, "mpfix1|hre_back|faction=mk_fact_trier")
	net.deliver()
	eq(henv.mkHRE.elector_votes[HOST], "mk_fact_bohemia")
	same_everywhere(hm, henv, cm_, cenv)
end)

local function turn_start(m, env, key)
	local f = m.cm:model():world():faction_by_key(key)
	env.FACTION_TURN = key
	m.fire("FactionTurnStart", { faction = function() return f end })
end

test("S-005: a human's vote cast through MP_Send isn't overwritten when that human's turn starts, on both machines", function()
	for _, reform in ipairs({ 0, 1 }) do
		local net, hm, henv, cm_, cenv = session({ setup = function(env)
			env.mkHRE.current_reform = reform
			env.mkHRE.elector_factions = { HOST, CLIENT, "mk_fact_bohemia", "mk_fact_trier", "mk_fact_austria", "mk_fact_milan", "mk_fact_genoa" }
			env.mkHRE.elector_votes[HOST] = "mk_fact_hre"
		end })
		click(hm, "mk_fact_trier_logo")
		click(hm, "button_vote")
		net.deliver()
		eq(henv.mkHRE.elector_votes[HOST], "mk_fact_trier", "reform " .. reform)
		for _, pair in ipairs({ { hm, henv }, { cm_, cenv } }) do
			pair[1].set_turn(2)
			turn_start(pair[1], pair[2], HOST)
		end
		eq(henv.mkHRE.elector_votes[HOST], "mk_fact_trier", "reform " .. reform)
		eq(cenv.mkHRE.elector_votes[HOST], "mk_fact_trier", "reform " .. reform)
		same_everywhere(hm, henv, cm_, cenv)
	end
end)

-- Decrees (HRED-1).

test("HREU-4: a human emperor's decree is issued on every machine", function()
	local net, hm, henv, cm_, cenv = session({ host_faction = "mk_fact_hre", humans = { mk_fact_hre = true, [CLIENT] = true },
		setup = function(env) env.mkHRE.imperial_authority = 100 end })
	click(hm, "button_decree_1")
	eq(net.queue[1].text, "mpfix1|hre_decree|decree=hre_decree_imperial_levies")
	net.deliver()
	eq(henv.mkHRE.active_decree, "hre_decree_imperial_levies")
	eq(henv.mkHRE.imperial_authority, 85)
	ok(#hm.log > 0, "no bundles applied")
	same_everywhere(hm, henv, cm_, cenv)
end)

-- Reforms (HRER-1, HRER-2).

test("HREU-4: a member's reform vote is cast, then retracted, on every machine", function()
	local net, hm, henv, cm_, cenv = session({ setup = function(env) env.mkHRE.reforms_votes = { "mk_fact_trier" } end })
	click(hm, REFORM_BUTTON)
	eq(net.queue[1].text, "mpfix1|hre_reform_vote|reform=1,support=yes")
	net.deliver()
	eq(henv.mkHRE.reforms_votes, { "mk_fact_trier", HOST })
	same_everywhere(hm, henv, cm_, cenv)
	click(hm, REFORM_BUTTON)
	eq(net.queue[1].text, "mpfix1|hre_reform_vote|reform=1,support=no")
	net.deliver()
	eq(henv.mkHRE.reforms_votes, { "mk_fact_trier" })
	same_everywhere(hm, henv, cm_, cenv)
end)

test("HREU-4: a repeated reform vote counts once", function()
	local net, hm, henv, cm_, cenv = session({ setup = function(env) env.mkHRE.reforms_votes = {} end })
	click(hm, REFORM_BUTTON)
	click(hm, REFORM_BUTTON)
	net.deliver()
	eq(henv.mkHRE.reforms_votes, { HOST })
	same_everywhere(hm, henv, cm_, cenv)
end)

test("HREU-4: a human emperor passes a reform on every machine", function()
	local net, hm, henv, cm_, cenv = session({ host_faction = "mk_fact_hre", humans = { mk_fact_hre = true, [CLIENT] = true },
		setup = function(env)
			env.mkHRE.imperial_authority = 100
			env.mkHRE.reforms_votes = { "mk_fact_saxony", "mk_fact_trier", "mk_fact_genoa", "mk_fact_pisa", "mk_fact_milan" }
		end })
	click(hm, REFORM_BUTTON)
	eq(net.queue[1].text, "mpfix1|hre_reform|reform=1")
	net.deliver()
	eq(henv.mkHRE.current_reform, 1)
	eq(henv.mkHRE.imperial_authority, 0)
	same_everywhere(hm, henv, cm_, cenv)
end)

test("HREU-4: a pass click sent twice passes one reform", function()
	local net, hm, henv, cm_, cenv = session({ host_faction = "mk_fact_hre", humans = { mk_fact_hre = true, [CLIENT] = true },
		setup = function(env)
			env.mkHRE.imperial_authority = 100
			env.mkHRE.reforms_votes = { "mk_fact_saxony", "mk_fact_trier", "mk_fact_genoa", "mk_fact_pisa", "mk_fact_milan" }
		end })
	click(hm, REFORM_BUTTON)
	click(hm, REFORM_BUTTON)
	net.deliver()
	eq(henv.mkHRE.current_reform, 1)
	same_everywhere(hm, henv, cm_, cenv)
end)

test("HREU-5: the reform button greys out at the click; when the vote lands it offers to retract, and after a withdrawal to vote", function()
	local net, hm, henv = session({ setup = function(env) env.mkHRE.reforms_votes = {} end })
	henv.ui = {}
	click(hm, REFORM_BUTTON)
	eq(henv.ui, { { "SetState", "inactive" } })
	henv.ui = {}
	net.deliver()
	ok(has(henv.ui, "SetTooltipText", "hre_reform_tooltip_retract_vote"), "no retract tooltip once the vote landed")
	ok(not has(henv.ui, "SetTooltipText", "hre_reform_tooltip_vote"), "vote tooltip while the vote stands")
	henv.ui = {}
	click(hm, REFORM_BUTTON)
	net.deliver()
	ok(has(henv.ui, "SetTooltipText", "hre_reform_tooltip_vote"), "no vote tooltip after the withdrawal")
	eq(henv.mkHRE.reforms_votes, {})
end)

test("HREU-5: the other machine's reform button tooltip follows its own player, not the sender", function()
	local net, hm, henv, cm_, cenv = session({ setup = function(env) env.mkHRE.reforms_votes = {} end })
	click(hm, REFORM_BUTTON)
	cenv.ui = {}
	net.deliver()
	ok(not has(cenv.ui, "SetTooltipText", "hre_reform_tooltip_retract_vote"), "the client was offered to retract the host's vote")
	ok(has(cenv.ui, "SetTooltipText", "hre_reform_tooltip_vote"), "the client's own tooltip was not refreshed")
end)

-- The model re-check.

test("HREU-4: a message the model doesn't allow is dropped the same way on every machine", function()
	local cases = {
		{ "vote off the sender's turn", {}, CLIENT, "hre_vote|candidate=mk_fact_trier" },
		{ "vote for a non-member", { setup = function(env) env.mkHRE.emperor_pretender_key = "nil" end }, HOST, "hre_vote|candidate=mk_fact_sicily" },
		{ "vote for a dead faction", { setup = function(env) env.mkHRE.factions[#env.mkHRE.factions + 1] = "nil" end }, HOST, "hre_vote|candidate=nil" },
		{ "vote with no candidate", {}, HOST, "hre_vote|x=y" },
		{ "vote after reform 8", { setup = function(env) env.mkHRE.current_reform = 8 end }, HOST, "hre_vote|candidate=mk_fact_trier" },
		{ "vote by a non-elector after reform 1", { setup = function(env) env.mkHRE.current_reform = 1; env.mkHRE.elector_factions = { "mk_fact_trier" } end }, HOST, "hre_vote|candidate=mk_fact_trier" },
		{ "back a faction with no vote", { setup = function(env) env.mkHRE.elector_votes.mk_fact_trier = nil end }, HOST, "hre_back|faction=mk_fact_trier" },
		{ "back the pretender", { setup = function(env) env.mkHRE.emperor_pretender_key = "mk_fact_trier"; env.mkHRE.elector_votes.mk_fact_trier = "mk_fact_trier" end }, HOST, "hre_back|faction=mk_fact_trier" },
		{ "vote for a dead member", { dead = { mk_fact_genoa = true } }, HOST, "hre_vote|candidate=mk_fact_genoa" },
		{ "vote after reform 9", { no_panel = true, setup = function(env) env.mkHRE.current_reform = 9 end }, HOST, "hre_vote|candidate=mk_fact_trier" },
		{ "back yourself", { setup = function(env) env.mkHRE.elector_votes[HOST] = "mk_fact_trier" end }, HOST, "hre_back|faction=" .. HOST },
		{ "back a non-member", { setup = function(env) env.mkHRE.emperor_pretender_key = "nil"; env.mkHRE.elector_votes.mk_fact_sicily = "mk_fact_trier" end }, HOST, "hre_back|faction=mk_fact_sicily" },
		{ "back a candidate you already vote for", { setup = function(env) env.mkHRE.elector_votes.mk_fact_trier = "mk_fact_bohemia"; env.mkHRE.elector_votes[HOST] = "mk_fact_bohemia" end }, HOST, "hre_back|faction=mk_fact_trier" },
		{ "back a candidate who votes for the backed faction", { setup = function(env) env.mkHRE.elector_votes.mk_fact_trier = "mk_fact_bohemia"; env.mkHRE.elector_votes.mk_fact_bohemia = "mk_fact_trier" end }, HOST, "hre_back|faction=mk_fact_trier" },
		{ "back a dead candidate", { dead = { mk_fact_pisa = true }, setup = function(env) env.mkHRE.elector_votes.mk_fact_trier = "mk_fact_pisa" end }, HOST, "hre_back|faction=mk_fact_trier" },
		{ "back after reform 8", { setup = function(env) env.mkHRE.current_reform = 8; env.mkHRE.elector_votes.mk_fact_trier = "mk_fact_bohemia" end }, HOST, "hre_back|faction=mk_fact_trier" },
		{ "back by a non-elector after reform 1", { setup = function(env) env.mkHRE.current_reform = 1; env.mkHRE.elector_factions = { "mk_fact_trier" }; env.mkHRE.elector_votes.mk_fact_trier = "mk_fact_bohemia" end }, HOST, "hre_back|faction=mk_fact_trier" },
		{ "decree off the sender's turn", { turn = CLIENT, setup = emperor(HOST) }, HOST, "hre_decree|decree=hre_decree_imperial_levies" },
		{ "decree after reform 9", { no_panel = true, setup = function(env) emperor(HOST)(env); env.mkHRE.current_reform = 9 end }, HOST, "hre_decree|decree=hre_decree_imperial_levies" },
		{ "pass off the sender's turn", { turn = CLIENT, setup = function(env) emperor(HOST)(env); env.mkHRE.reforms_votes = { "a", "b", "c", "d", "e" } end }, HOST, "hre_reform|reform=1" },
		{ "reform vote off the sender's turn", { turn = CLIENT }, HOST, "hre_reform_vote|reform=1,support=yes" },
		{ "decree by a member", {}, HOST, "hre_decree|decree=hre_decree_imperial_levies" },
		{ "decree while one is active", { setup = function(env) emperor(HOST)(env); env.mkHRE.active_decree = "hre_decree_promote_commerce"; env.mkHRE.active_decree_turns_left = 3 end }, HOST, "hre_decree|decree=hre_decree_imperial_levies" },
		{ "decree without the authority", { setup = function(env) emperor(HOST)(env); env.mkHRE.imperial_authority = 10 end }, HOST, "hre_decree|decree=hre_decree_imperial_levies" },
		{ "unknown decree", { setup = emperor(HOST) }, HOST, "hre_decree|decree=hre_decree_none" },
		{ "pass by a member", { setup = function(env) env.mkHRE.imperial_authority = 100; env.mkHRE.reforms_votes = { "a", "b", "c", "d", "e" } end }, HOST, "hre_reform|reform=1" },
		{ "pass without the votes", { setup = function(env) emperor(HOST)(env); env.mkHRE.reforms_votes = { "a" } end }, HOST, "hre_reform|reform=1" },
		{ "pass without the authority", { setup = function(env) emperor(HOST)(env); env.mkHRE.imperial_authority = 99; env.mkHRE.reforms_votes = { "a", "b", "c", "d", "e" } end }, HOST, "hre_reform|reform=1" },
		{ "pass of a stale reform", { setup = function(env) emperor(HOST)(env); env.mkHRE.reforms_votes = { "a", "b", "c", "d", "e" } end }, HOST, "hre_reform|reform=2" },
		{ "reform vote by the emperor", { setup = emperor(HOST) }, HOST, "hre_reform_vote|reform=1,support=yes" },
		{ "reform vote by a non-member", { humans = { [HOST] = true, mk_fact_sicily = true }, client_faction = "mk_fact_sicily", turn = "mk_fact_sicily" }, "mk_fact_sicily", "hre_reform_vote|reform=1,support=yes" },
		{ "reform vote on a stale reform", {}, HOST, "hre_reform_vote|reform=2,support=yes" },
		{ "reform vote with no side", {}, HOST, "hre_reform_vote|reform=1" },
		{ "anything after reform 9", { no_panel = true, setup = function(env) env.mkHRE.current_reform = 9 end }, HOST, "hre_reform_vote|reform=10,support=yes" },
	}
	for _, case in ipairs(cases) do
		local name, opts, sender, text = case[1], case[2], case[3], case[4]
		local net, hm, henv, cm_, cenv = session(opts)
		local before = state(henv)
		net.inject(sender, "mpfix1|" .. text)
		net.deliver()
		eq(state(henv), before, name)
		eq(hm.log, {}, name)
		same_everywhere(hm, henv, cm_, cenv)
	end
end)

test("HREU-4: a vote for the sender's current candidate changes nothing, as SP's inactive button", function()
	local net, hm, henv, cm_, cenv = session({ setup = function(env)
		env.FACTIONS_TO_FACTIONS_VASSALIZED[HOST] = { "mk_fact_trier" }
		env.mkHRE.elector_votes[HOST] = "mk_fact_bohemia"
		env.mkHRE.elector_votes.mk_fact_trier = "mk_fact_genoa"
	end })
	local before = state(henv)
	net.inject(HOST, "mpfix1|hre_vote|candidate=mk_fact_bohemia")
	net.deliver()
	eq(state(henv), before)
	same_everywhere(hm, henv, cm_, cenv)
end)

test("HREU-4: the client votes on its own turn, and the vote lands on every machine", function()
	local net, hm, henv, cm_, cenv = session({ turn = CLIENT })
	click(cm_, "mk_fact_trier_logo")
	click(cm_, "button_vote")
	eq(net.queue[1].sender, CLIENT)
	net.deliver()
	eq(henv.mkHRE.elector_votes[CLIENT], "mk_fact_trier")
	same_everywhere(hm, henv, cm_, cenv)
end)

test("HREU-4: an inactive button sends nothing", function()
	local net, hm, henv = session({ host_faction = "mk_fact_hre", humans = { mk_fact_hre = true, [CLIENT] = true } })
	button_state = "inactive"
	click(hm, "mk_fact_trier_logo")
	for _, name in ipairs({ "button_vote", "button_back_candidate", "button_decree_1", REFORM_BUTTON }) do click(hm, name) end
	eq(#net.queue, 0)
end)

test("HREU-4: the machine that only watches changes nothing", function()
	local net, hm, henv, cm_, cenv = session()
	local before = state(cenv)
	click(cm_, "mk_fact_trier_logo")
	hover(cm_, "button_vote")
	click(cm_, "root")
	net.deliver()
	eq(state(cenv), before)
	eq(cm_.log, {})
	eq(hm.log, {})
end)

-- Without the path.

test("HREU-4: without TWASE on every machine the buttons send nothing and change nothing", function()
	local net, hm, henv, cm_, cenv = session({ client = { no_twase = true } })
	ok(not henv.MP_Send_Available(), "path on")
	local before = state(henv)
	click(hm, "mk_fact_trier_logo")
	for _, name in ipairs({ "button_vote", "button_back_candidate", "button_decree_1", REFORM_BUTTON }) do click(hm, name) end
	eq(#net.queue, 0)
	net.deliver()
	eq(state(henv), before)
	eq(hm.log, {})
	eq(cm_.log, {})
end)

test("HREU-4: without the path the buttons say TWASE is needed; with it they show SP's tooltips", function()
	local _, hm, henv = session({ client = { no_twase = true } })
	for _, name in ipairs({ "button_vote", "button_back_candidate", REFORM_BUTTON }) do
		henv.ui = {}
		hover(hm, name)
		ok(has(henv.ui, "SetTooltipText", NO_TWASE_TOOLTIP), name)
	end
	henv.ui = {}
	hover(hm, "button_decree_1")
	ok(henv.ui[1][2]:find("Muster Imperial Levies", 1, true) and henv.ui[1][2]:find(NO_TWASE_TOOLTIP, 1, true), henv.ui[1][2])

	local _, hm2, henv2 = session({ setup = function(env) env.mkHRE.reforms_votes = {} end })
	for name, text in pairs({ button_vote = "hre_button_vote_tooltip", button_back_candidate = "hre_button_back_candidate_tooltip",
		[REFORM_BUTTON] = "hre_reform_tooltip_vote" }) do
		henv2.ui = {}
		hover(hm2, name)
		ok(has(henv2.ui, "SetTooltipText", text), name)
	end
	henv2.ui = {}
	hover(hm2, "button_decree_1")
	ok(not henv2.ui[1][2]:find(NO_TWASE_TOOLTIP, 1, true), henv2.ui[1][2])
end)

-- HRER-6: reform 9.

test("HRER-6: in MP reform 9 annexes only AI members; human members stay independent", function()
	local net, hm, henv, cm_, cenv = session({ setup = function(env) env.mkHRE.current_reform = 8 end })
	for _, env in ipairs({ henv, cenv }) do env.mkHRE:Pass_Reform(9) end
	local given = {}
	for _, e in ipairs(hm.log) do
		if e[1] == "grant_faction_handover" then table.insert(given, e[3]) end
	end
	local expected = {}
	for _, f in ipairs(MEMBERS) do
		if f ~= "mk_fact_hre" and f ~= HOST and f ~= CLIENT then table.insert(expected, f) end
	end
	eq(given, expected)
	same_everywhere(hm, henv, cm_, cenv)
end)

test("HRER-6: in MP reform 9 lifts reform 5's war ban between the human ex-members, and only between them", function()
	local net, hm, henv, cm_, cenv = session({ setup = function(env) env.mkHRE.current_reform = 8 end })
	for _, env in ipairs({ henv, cenv }) do env.mkHRE:Pass_Reform(9) end
	local allowed = {}
	for _, e in ipairs(hm.log) do
		if e[1] == "force_diplomacy" and e[4] == "war" and e[5] == true then table.insert(allowed, { e[2], e[3] }) end
	end
	eq(allowed, { { HOST, CLIENT }, { CLIENT, HOST } })
	same_everywhere(hm, henv, cm_, cenv)
end)

local EXPANSIONISM = "mk_effect_bundle_hre_imperial_expansionism_"

local function cleared(log)
	local out = {}
	for _, e in ipairs(log) do
		if e[1] == "remove_effect_bundle" and e[2]:sub(1, #EXPANSIONISM) == EXPANSIONISM then out[e[3]] = true end
	end
	return out
end

test("S-005: reform 9 in MP clears the expansionism bundles and annexes no human member (HRER-6)", function()
	local net, hm, henv, cm_, cenv = session({ setup = function(env) env.mkHRE.current_reform = 8 end })
	for _, env in ipairs({ henv, cenv }) do env.mkHRE:Pass_Reform(9) end
	local gone = cleared(hm.log)
	for _, f in ipairs(MEMBERS) do ok(gone[f], f .. " keeps its expansionism bundles") end
	for _, e in ipairs(hm.log) do
		if e[1] == "grant_faction_handover" then ok(e[3] ~= HOST and e[3] ~= CLIENT, e[3] .. " annexed") end
	end
	eq(henv.mkHRE.current_reform, 9)
	same_everywhere(hm, henv, cm_, cenv)
end)

test("S-005: after reform 9 a human's turn start clears its expansionism bundles, the same on both machines", function()
	local net, hm, henv, cm_, cenv = session({ setup = function(env) env.mkHRE.current_reform = 8 end })
	for _, env in ipairs({ henv, cenv }) do env.mkHRE:Pass_Reform(9) end
	hm.log, cm_.log = {}, {}
	for _, pair in ipairs({ { hm, henv }, { cm_, cenv } }) do
		pair[1].set_turn(2)
		turn_start(pair[1], pair[2], CLIENT)
	end
	ok(cleared(hm.log)[CLIENT], "the client's bundles not cleared")
	same_everywhere(hm, henv, cm_, cenv)
end)

test("HRER-6: SP's reform 9 still annexes the human member", function()
	local m, env = machine(nil, HOST, { multiplayer = false, humans = { [HOST] = true } })
	env.mkHRE.current_reform = 8
	m.log = {}
	env.mkHRE:Pass_Reform(9)
	local given = {}
	for _, e in ipairs(m.log) do
		if e[1] == "grant_faction_handover" then given[e[3]] = true end
	end
	ok(given[HOST], "SP no longer annexes the human member")
end)
