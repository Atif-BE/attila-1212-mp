-----------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------
--
-- 	MEDIEVAL KINGDOMS 1212 - COMMON: MP SEND (MP fixes submod)
--
-----------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------
-- A synced path from a click to game state, at once (blocker 1, notes/TWASE_PLAN.md phase 5).
-- A click only runs on the clicking machine. With TWASE (our fork) installed, the click can send a script
-- message instead: it runs on every machine at the same point of the model, sender included.
--
-- Usage, in a feature script:
--   MP_Send_Register("accept_decision", function(sender_faction, data) ... end); -- at load
--   if not MP_Send("accept_decision", {decision = key}) then ... end;          -- in the click handler
-- MP_Send returns false (and sends nothing) when the path is off; the feature then keeps its other path
-- (a turn-start dilemma through MP_Choice, or SP only). Never act locally after a false.
--
-- The path is on (MP_Send_Available) only when every human faction has announced itself with the same
-- protocol and TWASE version. Announcements are messages, so they run on every machine in the same order:
--   - at the first tick of each load (after setting its handler) a machine with TWASE sends a request hello;
--   - a request resets the table to its sender, on every machine, and every other machine with TWASE replies
--     with its own hello (only the machine whose local faction it is sends, a local send);
--   - a reply adds its sender.
-- The last request to run comes after every machine has set its handler, so every machine ends with the same
-- table, even if an earlier request ran where no handler was set yet. A machine without TWASE sees no messages
-- and keeps it off; the others never get its hello and keep it off too. Nothing is saved.
--
-- Handlers run on every machine that has the handler set, from the message and the model only; receivers don't
-- check whether the path is on (a machine rebuilding its table must still run a click sent just before). The
-- sender is self-reported by the sending machine (TWASE), so it is checked to be a human faction. Never send
-- from a handler or a model event: every machine would send its own copy. Action names and data (keys and
-- values) must be non-empty strings without any of the characters ; | , =

-- The message format and the handlers: change it whenever a handler's behaviour changes. 1: the handshake only;
-- 2: accept_decision (DEC-UI-5).
MP_SEND_PROTOCOL = "2";
MP_SEND_PREFIX = "mpfix1|";

local mp_send_handlers = {};
local mp_send_ready = {}; -- faction key -> "<protocol>|<twase version>" from its hello (not saved)
local mp_send_hello_failed = false; -- reported once per session
local MP_SEND_RESERVED = "[;|,=]";
local MP_SEND_HELLO = "hello";

local function mp_send_valid_key(value)
	return type(value) == "string" and value ~= "" and not string.find(value, MP_SEND_RESERVED);
end

local function mp_send_twase()
	if type(twase) == "table" and type(twase.send) == "function" and type(twase.set_message_handler) == "function" then
		return twase;
	end
end

-- k=v,k=v with sorted keys, so the text never depends on pairs() order
local function mp_send_encode(data)
	local keys = {};

	for k, v in pairs(data) do
		if not mp_send_valid_key(k) or type(v) ~= "string" or v == "" or string.find(v, MP_SEND_RESERVED) then
			error("MP_Send: data must map non-empty string keys to non-empty string values without ; | , = (" .. tostring(k) .. ")", 3);
		end

		table.insert(keys, k);
	end

	table.sort(keys);

	local parts = {};

	for i = 1, #keys do
		table.insert(parts, keys[i] .. "=" .. data[keys[i]]);
	end

	return table.concat(parts, ",");
end

local function mp_send_decode(text)
	local data = {};

	for k, v in string.gmatch(text, "([^,=]+)=([^,]*)") do
		data[k] = v;
	end

	return data;
end

local function mp_send_is_human(faction_name)
	local faction = cm:model():world():faction_by_key(faction_name);

	return not faction:is_null_interface() and faction:is_human();
end

-- request: true resets every machine's table (and asks the others to reply), false only adds this machine
local function mp_send_hello(request)
	local api = mp_send_twase();

	if not api then
		return;
	end

	local text = MP_SEND_PREFIX .. MP_SEND_HELLO .. "|" .. mp_send_encode({p = MP_SEND_PROTOCOL, r = request and "1" or "0", t = tostring(api.version)});
	local ok, err = pcall(api.send, text);

	if not ok and not mp_send_hello_failed then
		mp_send_hello_failed = true;
		script_error("MP_Send: the announcement could not be sent (" .. tostring(err) .. "); retried at this faction's turn starts");
	end
end

function MP_Send_Register(action, handler)
	if not mp_send_valid_key(action) or action == MP_SEND_HELLO then
		error("MP_Send_Register: action names must be non-empty strings without ; | , = and not " .. MP_SEND_HELLO .. " (" .. tostring(action) .. ")", 2);
	end

	mp_send_handlers[action] = handler;
end

-- Whether every human faction has announced the same protocol and TWASE version: the same on every machine.
function MP_Send_Available()
	if not cm:is_multiplayer() then
		return false;
	end

	local faction_list = cm:model():world():faction_list();
	local announced = nil;

	for i = 0, faction_list:num_items() - 1 do
		local faction = faction_list:item_at(i);

		if faction:is_human() then
			local hello = mp_send_ready[faction:name()];

			if not hello or (announced and hello ~= announced) then
				return false;
			end

			announced = hello;
		end
	end

	return announced ~= nil;
end

-- From a click, on the clicking machine. true if sent: the handler will run on every machine.
function MP_Send(action, data)
	if not mp_send_valid_key(action) or action == MP_SEND_HELLO then
		error("MP_Send: action names must be non-empty strings without ; | , = and not " .. MP_SEND_HELLO .. " (" .. tostring(action) .. ")", 2);
	end

	local text = MP_SEND_PREFIX .. action .. "|" .. mp_send_encode(data or {});

	if not MP_Send_Available() then
		return false;
	end

	local ok, err = pcall(mp_send_twase().send, text);

	if not ok then
		script_error("MP_Send: " .. action .. " was not sent (" .. tostring(err) .. ")");
		return false;
	end

	return true;
end

-- A message ran on this machine (TWASE's handler): the same calls on every machine
function MP_Send_Receive(sender, text)
	if type(text) ~= "string" or string.sub(text, 1, #MP_SEND_PREFIX) ~= MP_SEND_PREFIX then
		return; -- another mod's message
	end

	local action, data_string = string.match(string.sub(text, #MP_SEND_PREFIX + 1), "^([^|]*)|(.*)$");

	if not mp_send_valid_key(action) or not mp_send_valid_key(sender) or not mp_send_is_human(sender) then
		script_error("MP_Send: message " .. tostring(text) .. " from " .. tostring(sender) .. ", not a human faction; dropped");
		return;
	end

	local data = mp_send_decode(data_string);

	if action == MP_SEND_HELLO then
		if data.r == "1" then
			mp_send_ready = {};

			-- every other machine answers with its own hello (a local send by that machine only)
			if sender ~= cm:get_local_faction() then
				mp_send_hello(false);
			end
		end

		mp_send_ready[sender] = tostring(data.p) .. "|" .. tostring(data.t);
		return;
	end

	local handler = mp_send_handlers[action];

	if not handler then
		script_error("MP_Send: no handler registered for " .. action .. " from " .. sender .. "; dropped");
		return;
	end

	local ok, err = pcall(handler, sender, data);

	if not ok then
		script_error("MP_Send: the handler of " .. action .. " from " .. sender .. " failed: " .. tostring(err));
	end
end

-- Common_Initializer, at the first tick of every load (TWASE adds the twase table after the startup script)
function Add_MP_Send_Listeners()
	if not cm:is_multiplayer() or not mp_send_twase() then
		return;
	end

	-- the handler first, so this machine runs its own request and everything after it
	twase.set_message_handler(MP_Send_Receive);
	mp_send_hello(true);

	-- A local send only, if this machine's hello isn't in the table (it failed, or a later request reset the
	-- table before this machine could reply): the hello's effect is what's synced
	cm:add_listener(
		"FactionTurnStart_MP_Send",
		"FactionTurnStart",
		true,
		function(context)
			local faction_name = context:faction():name();

			if faction_name == cm:get_local_faction() and not mp_send_ready[faction_name] then
				mp_send_hello(true);
			end
		end,
		true
	);
end
