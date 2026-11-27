-----------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------
--
-- 	MEDIEVAL KINGDOMS 1212 - COMMON: MP SEND (MP fixes submod)
--
-----------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------

MP_SEND_PROTOCOL = "15"; -- bump whenever a handler or the message format changes
MP_SEND_PREFIX = "mpfix1|";

local mp_send_handlers = {};
local mp_send_ready = {};
local mp_send_hello_failed = false;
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

local function mp_send_capabilities(api)
	if type(api.set_faction_capital) == "function" then
		return "capital";
	end

	return "none";
end

local function mp_send_hello(request)
	local api = mp_send_twase();

	if not api then
		return;
	end

	local text = MP_SEND_PREFIX .. MP_SEND_HELLO .. "|" .. mp_send_encode({c = mp_send_capabilities(api), p = MP_SEND_PROTOCOL, r = request and "1" or "0", t = tostring(api.version)});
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

function MP_Send_Fits(action, data)
	local ok, encoded = pcall(mp_send_encode, data or {});

	if not ok or not mp_send_valid_key(action) then
		return false;
	end

	return #(MP_SEND_PREFIX .. action .. "|" .. encoded) <= 255 - #"twase1|" - #"|" - #cm:get_local_faction();
end

function MP_Send_Receive(sender, text)
	if type(text) ~= "string" or string.sub(text, 1, #MP_SEND_PREFIX) ~= MP_SEND_PREFIX then
		return;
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

			if sender ~= cm:get_local_faction() then
				mp_send_hello(false);
			end
		end

		mp_send_ready[sender] = tostring(data.p) .. "|" .. tostring(data.t) .. "|" .. tostring(data.c);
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

function Add_MP_Send_Listeners()
	if not cm:is_multiplayer() or not mp_send_twase() then
		return;
	end

	twase.set_message_handler(MP_Send_Receive);
	mp_send_hello(true);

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
