-- MP send library (blocker 1, TWASE_PLAN phase 5): a click sent as a TWASE script message, run on every machine
-- through the engine's command stream (tests/lib/twase_net.lua fakes that), with a check every machine agrees on
-- whether the path is on.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")
local Net = require("lib/twase_net")

local SCRIPTS = { "common/mk1212_common.lua", "common/mk1212_mp_send.lua" }
local HOST, CLIENT, AI = "mk_fact_hungary", "mk_fact_france", "mk_fact_ai"
local FACTIONS = { { name = HOST, human = true }, { name = CLIENT, human = true }, { name = AI } }

-- One machine: its local faction, attached to the network unless opts.no_twase. Script errors are recorded in the
-- log (as the tracer's SERR lines), not raised.
local function machine(net, local_faction, opts)
	opts = opts or {}
	local m = Mock.new({ multiplayer = opts.sp ~= true, local_faction = local_faction, factions = opts.factions or FACTIONS,
		missing_factions = { "mk_fact_nonexistent" } })
	local env = Scenario.load(m, SCRIPTS)
	env.script_error = function(msg) table.insert(m.log, { "script_error", msg }) end
	if not opts.no_twase then net.attach(m, env, local_faction, { version = opts.version }) end
	-- A feature: record what the handler is given, as a state change would be.
	env.MP_Send_Register("test_accept", function(sender, data)
		table.insert(m.log, { "handled", sender, data.decision, data.region })
	end)
	return m, env
end

-- Host and client, both loaded (Common_Initializer at the first tick) and their announcements run.
local function session(opts)
	opts = opts or {}
	local net = Net.new()
	local hm, henv = machine(net, HOST, opts.host)
	local cm_, cenv = machine(net, CLIENT, opts.client)
	henv.Add_MP_Send_Listeners()
	cenv.Add_MP_Send_Listeners()
	if opts.deliver ~= false then net.deliver() end
	return net, hm, henv, cm_, cenv
end

local function errors_of(m)
	local out = {}
	for _, e in ipairs(m.log) do
		if e[1] == "script_error" or e[1] == "twase_handler_error" then table.insert(out, e) end
	end
	return out
end

test("with TWASE on every machine the path turns on, on every machine, once the announcements have run", function()
	local net, hm, henv, cm_, cenv = session({ deliver = false })
	ok(not henv.MP_Send_Available() and not cenv.MP_Send_Available(), "on before the announcements ran")
	eq(#net.queue, 2) -- one hello per machine
	net.deliver()
	ok(henv.MP_Send_Available(), "off on the host")
	ok(cenv.MP_Send_Available(), "off on the client")
	eq(errors_of(hm), {})
	eq(errors_of(cm_), {})
end)

test("a click's message runs on every machine with the sender and the data, the host's and the client's alike", function()
	local net, hm, henv, cm_, cenv = session()
	ok(henv.MP_Send("test_accept", { decision = "kingdom_poland" }), "host send refused")
	ok(cenv.MP_Send("test_accept", { decision = "kingdom_italy", region = "mk_reg_roma" }), "client send refused")
	eq(#hm.log, 0) -- nothing happens before the message runs
	net.deliver()
	local expected = {
		{ "handled", HOST, "kingdom_poland", nil },
		{ "handled", CLIENT, "kingdom_italy", "mk_reg_roma" },
	}
	eq_log(hm.log, expected)
	eq_log(cm_.log, expected)
end)

test("machines that differ only in their local faction apply the same messages in the same order", function()
	local net, hm, henv, cm_, cenv = session()
	for i = 1, 3 do
		henv.MP_Send("test_accept", { decision = "h" .. i })
		cenv.MP_Send("test_accept", { decision = "c" .. i })
	end
	net.deliver()
	eq(#hm.log, 6)
	eq_log(hm.log, cm_.log)
	eq_log(hm.draws, cm_.draws)
end)

test("a machine without TWASE keeps the path off everywhere, and nothing is sent", function()
	local net, hm, henv, cm_, cenv = session({ client = { no_twase = true } })
	ok(not henv.MP_Send_Available(), "on for the host although the client has no TWASE")
	ok(not cenv.MP_Send_Available(), "on for the client without TWASE")
	ok(not henv.MP_Send("test_accept", { decision = "x" }), "host send accepted")
	ok(not cenv.MP_Send("test_accept", { decision = "x" }), "client send accepted")
	eq(#net.queue, 0)
	eq(errors_of(hm), {})
	eq(errors_of(cm_), {})
end)

test("different TWASE versions keep the path off on every machine", function()
	local _, _, henv, _, cenv = session({ client = { version = "1.4.1" } })
	ok(not henv.MP_Send_Available(), "on for the host")
	ok(not cenv.MP_Send_Available(), "on for the client")
end)

test("a different protocol (another version of the pack) keeps the path off on every machine", function()
	local net = Net.new()
	local hm, henv = machine(net, HOST)
	local cm_, cenv = machine(net, CLIENT)
	cenv.MP_SEND_PROTOCOL = "999"
	henv.Add_MP_Send_Listeners()
	cenv.Add_MP_Send_Listeners()
	net.deliver()
	ok(not henv.MP_Send_Available() and not cenv.MP_Send_Available(), "on with mixed protocols")
end)

test("single player: the library does nothing and sends nothing", function()
	local net = Net.new()
	local m, env = machine(net, HOST, { sp = true })
	env.Add_MP_Send_Listeners()
	eq(#net.queue, 0)
	ok(not env.MP_Send_Available(), "on in SP")
	ok(not env.MP_Send("test_accept", { decision = "x" }), "SP send accepted")
	eq(#net.queue, 0)
	eq(#m.log, 0)
end)

test("a message from a faction that isn't a human player is dropped and reported on every machine", function()
	local net, hm, henv, cm_, cenv = session()
	net.inject(AI, "mpfix1|test_accept|decision=x")
	net.inject("mk_fact_nonexistent", "mpfix1|test_accept|decision=x")
	net.deliver()
	eq(#hm.log, 2)
	eq(hm.log[1][1], "script_error")
	eq(hm.log[2][1], "script_error")
	eq_log(hm.log, cm_.log)
end)

test("an announcement from a faction that isn't a human player is dropped and reported, and changes nothing", function()
	local net, hm, henv, cm_, cenv = session()
	net.inject(AI, "mpfix1|hello|p=1,r=1,t=1.4.0") -- a request would reset the table
	net.deliver()
	eq(#errors_of(hm), 1)
	eq(#errors_of(cm_), 1)
	eq(#net.queue, 0) -- nobody replied
	ok(henv.MP_Send_Available() and cenv.MP_Send_Available(), "the AI's request reset the table")
end)

test("a machine that sets its handler after another's announcement ran still ends up agreeing", function()
	local net = Net.new()
	local hm, henv = machine(net, HOST)
	local cm_, cenv = machine(net, CLIENT)
	henv.Add_MP_Send_Listeners() -- the host's first tick comes first
	net.deliver()                -- its announcement runs before the client has a handler: the client misses it
	ok(not henv.MP_Send_Available() and not cenv.MP_Send_Available(), "on with only one announcement")
	cenv.Add_MP_Send_Listeners() -- the client's first tick
	net.deliver()
	ok(henv.MP_Send_Available(), "off on the host")
	ok(cenv.MP_Send_Available(), "off on the client")
	ok(henv.MP_Send("test_accept", { decision = "d" }), "send refused")
	net.deliver()
	eq(errors_of(hm), {})
	eq(errors_of(cm_), {})
	eq_log(hm.log, cm_.log)
	eq(#hm.log, 1)
end)

test("one machine's script state rebuilt (the other keeps its own): both agree again after its announcement", function()
	local net, hm, henv, cm_, cenv = session()
	-- the client's state is rebuilt: a fresh script state on that PC only
	net.detach(cm_)
	local cm2, cenv2 = machine(net, CLIENT)
	cenv2.Add_MP_Send_Listeners()
	-- until its announcement runs, the host still has the old table: the host is on, the client off. A click sent
	-- in that window must still run on both: receivers don't check whether the path is on.
	ok(henv.MP_Send_Available() and not cenv2.MP_Send_Available(), "unexpected state before the announcement ran")
	table.insert(net.queue, 1, { sender = HOST, text = "mpfix1|test_accept|decision=window" }) -- sent just before
	net.deliver()
	eq_log(hm.log, cm2.log)
	eq(hm.log[1], { "handled", HOST, "window", nil })
	ok(henv.MP_Send_Available(), "off on the host")
	ok(cenv2.MP_Send_Available(), "off on the rebuilt client")
	henv.MP_Send("test_accept", { decision = "after" })
	net.deliver()
	eq(errors_of(hm), {})
	eq(errors_of(cm2), {})
	eq_log(hm.log, cm2.log)
	eq(#hm.log, 2)
end)

test("three humans loading one after another: the same availability on all three after every message, then on", function()
	local net = Net.new()
	local THIRD = "mk_fact_castile"
	local factions = { { name = HOST, human = true }, { name = CLIENT, human = true }, { name = THIRD, human = true }, { name = AI } }
	local machines = {}
	for _, key in ipairs({ HOST, CLIENT, THIRD }) do
		local m, env = machine(net, key, { factions = factions })
		table.insert(machines, { m = m, env = env })
	end
	local function same_everywhere(what)
		local first = machines[1].env.MP_Send_Available()
		for i = 2, #machines do eq(machines[i].env.MP_Send_Available(), first, what) end
		return first
	end
	-- first ticks interleaved with messages: deliver one message at a time
	local function step()
		local message = table.remove(net.queue, 1)
		for _, entry in ipairs(net.machines) do
			if entry.handler then entry.handler(message.sender, message.text) end
		end
		same_everywhere("after " .. message.sender .. ": " .. message.text)
	end
	machines[1].env.Add_MP_Send_Listeners()
	step()
	machines[2].env.Add_MP_Send_Listeners()
	machines[3].env.Add_MP_Send_Listeners()
	step()
	machines[1].env.Add_MP_Send_Listeners() -- a retry while replies are in flight
	while #net.queue > 0 do step() end
	ok(same_everywhere("at the end"), "off at the end")
	ok(machines[3].env.MP_Send("test_accept", { decision = "third" }), "third send refused")
	net.deliver()
	for i = 1, 3 do
		eq(errors_of(machines[i].m), {})
		eq(machines[i].m.log, { { "handled", THIRD, "third", nil } })
	end
end)

test("while an announcement is answered, every machine sees the path off at the same points", function()
	local net, hm, henv, cm_, cenv = session()
	henv.Add_MP_Send_Listeners() -- the host announces again (a retry or a rebuild)
	local seen = {}
	-- record availability on both machines after each message runs
	for _, entry in ipairs(net.machines) do
		local handler = entry.handler
		local env = entry.m == hm and henv or cenv
		entry.handler = function(sender, text)
			handler(sender, text)
			table.insert(seen, { entry.m == hm and "host" or "client", text:match("r=(%d)"), env.MP_Send_Available() })
		end
	end
	net.deliver()
	eq(seen, {
		{ "host", "1", false }, { "client", "1", false }, -- the request resets the table to the host on both
		{ "host", "0", true }, { "client", "0", true },   -- the client's reply completes it on both
	})
end)

test("texts of other mods are ignored without a report", function()
	local net, hm, _, cm_ = session()
	net.inject(HOST, "accept_decision:x")
	net.inject(HOST, "mpfix2|test_accept|decision=x")
	net.deliver()
	eq(hm.log, {})
	eq(cm_.log, {})
end)

test("an unknown action is dropped and reported on every machine", function()
	local net, hm, henv, cm_ = session()
	ok(henv.MP_Send("no_such_action", {}), "send refused")
	net.deliver()
	eq(#hm.log, 1)
	eq(hm.log[1][1], "script_error")
	eq_log(hm.log, cm_.log)
end)

test("a failing handler is reported and later messages still run", function()
	local net, hm, henv, cm_, cenv = session()
	henv.MP_Send_Register("test_fail", function() error("boom") end)
	cenv.MP_Send_Register("test_fail", function() error("boom") end)
	henv.MP_Send("test_fail", {})
	henv.MP_Send("test_accept", { decision = "after" })
	net.deliver()
	eq(#hm.log, 2)
	eq(hm.log[1][1], "script_error")
	eq(hm.log[2], { "handled", HOST, "after", nil })
	eq(#cm_.log, 2)
end)

test("the data reaches the handler as a copy, whatever order it was built in", function()
	local net, hm, henv = session()
	local a = {}
	a.decision = "d"; a.region = "r"
	local b = {}
	b.region = "r"; b.decision = "d"
	henv.MP_Send("test_accept", a)
	henv.MP_Send("test_accept", b)
	eq(net.queue[1].text, net.queue[2].text)
	eq(net.queue[1].text, "mpfix1|test_accept|decision=d,region=r")
	a.decision = "changed"
	net.deliver()
	eq(hm.log[1], { "handled", HOST, "d", "r" })
end)

test("bad actions and data raise in MP_Send, before anything is sent", function()
	local net, _, henv = session()
	raises(function() henv.MP_Send("", {}) end, "action")
	raises(function() henv.MP_Send("a|b", {}) end, "action")
	raises(function() henv.MP_Send("hello", {}) end, "action")
	raises(function() henv.MP_Send("test_accept", { decision = "a,b" }) end, "data")
	raises(function() henv.MP_Send("test_accept", { [1] = "x" }) end, "data")
	raises(function() henv.MP_Send("test_accept", { decision = 5 }) end, "data")
	raises(function() henv.MP_Send_Register("bad;name", function() end) end, "action")
	raises(function() henv.MP_Send_Register("hello", function() end) end, "action")
	eq(#net.queue, 0)
end)

test("a message TWASE refuses (too long) returns false with a report, and nothing is sent", function()
	local net, hm, henv = session()
	ok(not henv.MP_Send("test_accept", { decision = string.rep("x", 300) }), "too long accepted")
	eq(#net.queue, 0)
	eq(#hm.log, 1)
	eq(hm.log[1][1], "script_error")
end)

test("MP_Send_Fits says exactly whether TWASE takes the message from this machine", function()
	local net, hm, henv = session()
	-- "twase1|" .. HOST .. "|" .. "mpfix1|test_accept|decision=" .. x: 255 units at most
	local room = 255 - #"twase1|" - #HOST - #"|" - #"mpfix1|test_accept|decision="
	ok(henv.MP_Send_Fits("test_accept", { decision = string.rep("x", room) }), "a message at the limit does not fit")
	ok(not henv.MP_Send_Fits("test_accept", { decision = string.rep("x", room + 1) }), "a message over the limit fits")
	ok(henv.MP_Send("test_accept", { decision = string.rep("x", room) }), "TWASE refused a message that fits")
	ok(not henv.MP_Send_Fits("test_accept", { decision = "a;b" }), "bad data fits")
	eq(#net.queue, 1)
end)

test("nothing is saved: after a reload the path is off until the announcements run again", function()
	local net, hm, henv, cm_, cenv = session()
	hm.save()
	for key in pairs(hm.saved) do
		ok(not key:find("MP_SEND"), "saved " .. key)
	end
	-- a reload: fresh script states, both machines load and announce again
	local net2 = Net.new()
	local hm2, henv2 = machine(net2, HOST)
	local cm2, cenv2 = machine(net2, CLIENT)
	henv2.Add_MP_Send_Listeners()
	cenv2.Add_MP_Send_Listeners()
	ok(not henv2.MP_Send_Available(), "on before the new announcements")
	net2.deliver()
	ok(henv2.MP_Send_Available() and cenv2.MP_Send_Available(), "off after the new announcements")
end)

test("an announcement made again (e.g. a retry) changes nothing", function()
	local net, hm, henv, cm_, cenv = session()
	henv.Add_MP_Send_Listeners()
	net.deliver()
	ok(henv.MP_Send_Available() and cenv.MP_Send_Available(), "off after a second hello")
	eq(errors_of(hm), {})
end)

test("a machine whose sends failed announces again at its own faction's turn start, and only then, reported once", function()
	local net = Net.new()
	local hm, henv = machine(net, HOST)
	local cm_, cenv = machine(net, CLIENT)
	-- the host's sends fail for a while (e.g. no campaign yet at the first tick)
	local send = henv.twase.send
	henv.twase.send = function() error("twase.send: no campaign") end
	henv.Add_MP_Send_Listeners()
	cenv.Add_MP_Send_Listeners()
	net.deliver() -- the client's request runs; the host's reply fails too
	ok(not henv.MP_Send_Available() and not cenv.MP_Send_Available(), "on without the host's hello")
	eq(#errors_of(hm), 1) -- two failed sends, one report
	henv.twase.send = send
	local function turn_start(m, key)
		local f = m.cm:model():world():faction_by_key(key)
		m.fire("FactionTurnStart", { faction = function() return f end })
	end
	-- every machine runs every turn start: only the host's own sends
	turn_start(hm, CLIENT)
	turn_start(cm_, CLIENT)
	eq(#net.queue, 0)
	turn_start(hm, HOST)
	turn_start(cm_, HOST)
	eq(#net.queue, 1)
	eq(net.queue[1].sender, HOST)
	net.deliver()
	ok(henv.MP_Send_Available() and cenv.MP_Send_Available(), "off after the retried hello")
	turn_start(hm, HOST)
	eq(#net.queue, 0) -- announced: no more retries
end)

test("common/main.lua loads the library and Common_Initializer sets it up", function()
	local net = Net.new()
	local m = Mock.new({ multiplayer = true, local_faction = HOST, factions = FACTIONS })
	local env = Scenario.load(m, { "common/main.lua" })
	ok(type(env.MP_Send) == "function", "library not loaded by common/main.lua")
	for _, name in ipairs({ "Add_MK1212_Common_Listeners", "Add_MK1212_Campaign_Cutscene_Listeners", "Add_MK1212_Global_UI_Listeners",
		"Add_MK1212_Update_Region_Name_Listeners", "Add_MK1212_Unit_Information_Listeners", "Add_MK1212_Vassal_Tracking_Listeners",
		"Add_MP_Choice_Listeners" }) do
		env[name] = function() end
	end
	net.attach(m, env, HOST)
	env.Common_Initializer()
	eq(#net.queue, 1)
	eq(net.queue[1].sender, HOST)
	ok(net.queue[1].text:find("^mpfix1|hello|") ~= nil, "no hello sent")
end)
