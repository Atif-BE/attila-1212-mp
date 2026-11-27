-----------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------
--
-- 	MEDIEVAL KINGDOMS 1212 - COMMON: MP CHOICE (MP fixes submod)
--
-----------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------

MP_CHOICE_PENDING = {};
MP_CHOICE_SNOOZED = {};
MP_CHOICE_NEVER = -1;
MP_CHOICE_SNOOZE_TURNS = {[1] = 1, [2] = 15, [3] = MP_CHOICE_NEVER};
MP_CHOICE_LOST_TURNS = 10;

local mp_choice_handlers = {};
local mp_choice_snoozable = {};
local MP_CHOICE_RESERVED = "[;|,=]";

local function mp_choice_valid_key(value)
	return type(value) == "string" and value ~= "" and not string.find(value, MP_CHOICE_RESERVED);
end

local function mp_choice_expire(faction_name)
	local turn_number = cm:model():turn_number();

	for i = #MP_CHOICE_PENDING, 1, -1 do
		local pending = MP_CHOICE_PENDING[i];

		if pending.faction == faction_name and pending.turn + MP_CHOICE_LOST_TURNS <= turn_number then
			table.remove(MP_CHOICE_PENDING, i);
			script_error("MP_Choice: "..pending.dilemma.." for "..pending.faction.." offered on turn "..pending.turn.." still has no answer; dropped as lost");
		end
	end
end

function MP_Choice_Register(dilemma_key, handler, snoozable)
	if not mp_choice_valid_key(dilemma_key) or string.sub(dilemma_key, 1, 6) ~= "mpfix_" then
		error("MP_Choice_Register: dilemma keys must be mpfix_ keys (" .. tostring(dilemma_key) .. ")", 2);
	end

	mp_choice_handlers[dilemma_key] = handler;
	mp_choice_snoozable[dilemma_key] = snoozable == true and MP_CHOICE_SNOOZE_TURNS or snoozable or nil;
end

function MP_Choice_Register_1212(dilemma_key, handler)
	if not mp_choice_valid_key(dilemma_key) or string.sub(dilemma_key, 1, 3) ~= "mk_" then
		error("MP_Choice_Register_1212: dilemma keys must be 1212's mk_ keys (" .. tostring(dilemma_key) .. ")", 2);
	end

	mp_choice_handlers[dilemma_key] = handler;
	mp_choice_snoozable[dilemma_key] = nil;
end

function MP_Choice_Handler(dilemma_key)
	return mp_choice_handlers[dilemma_key];
end

local function mp_choice_snooze_index(faction_name, dilemma_key)
	for i = 1, #MP_CHOICE_SNOOZED do
		if MP_CHOICE_SNOOZED[i].faction == faction_name and MP_CHOICE_SNOOZED[i].dilemma == dilemma_key then
			return i;
		end
	end
end

function MP_Choice_Snoozed_Until(faction_name, dilemma_key)
	local i = mp_choice_snooze_index(faction_name, dilemma_key);

	if i and (MP_CHOICE_SNOOZED[i].turn == MP_CHOICE_NEVER or MP_CHOICE_SNOOZED[i].turn > cm:model():turn_number()) then
		return MP_CHOICE_SNOOZED[i].turn;
	end
end

function MP_Choice_Clear_Snooze(faction_name, dilemma_key)
	local i = mp_choice_snooze_index(faction_name, dilemma_key);

	if i and MP_CHOICE_SNOOZED[i].turn ~= MP_CHOICE_NEVER then
		table.remove(MP_CHOICE_SNOOZED, i);
	end
end

function MP_Choice_Is_Pending(faction_name, dilemma_key)
	for i = 1, #MP_CHOICE_PENDING do
		if MP_CHOICE_PENDING[i].faction == faction_name and MP_CHOICE_PENDING[i].dilemma == dilemma_key then
			return true;
		end
	end

	return false;
end

function MP_Choice_Offer(faction_name, dilemma_key, data)
	local copy = {};

	if not mp_choice_valid_key(faction_name) then
		error("MP_Choice_Offer: faction must be a faction key (" .. tostring(faction_name) .. ")", 2);
	end

	if not mp_choice_handlers[dilemma_key] then
		error("MP_Choice_Offer: dilemma " .. tostring(dilemma_key) .. " is not registered", 2);
	end

	for k, v in pairs(data or {}) do
		if not mp_choice_valid_key(k) or type(v) ~= "string" or string.find(v, MP_CHOICE_RESERVED) then
			error("MP_Choice_Offer: data must map non-empty string keys to string values without ; | , = (" .. tostring(k) .. ")", 2);
		end

		copy[k] = v;
	end

	local faction = cm:model():world():faction_by_key(faction_name);

	if faction:is_null_interface() or not faction:is_human() or FACTION_TURN ~= faction_name then
		return false;
	end

	mp_choice_expire(faction_name);

	if MP_Choice_Is_Pending(faction_name, dilemma_key) or MP_Choice_Snoozed_Until(faction_name, dilemma_key) then
		return false;
	end

	MP_Choice_Clear_Snooze(faction_name, dilemma_key);

	table.insert(MP_CHOICE_PENDING, {faction = faction_name, dilemma = dilemma_key, turn = cm:model():turn_number(), data = copy});
	cm:trigger_dilemma(faction_name, dilemma_key);

	return true;
end

function Add_MP_Choice_Listeners()
	cm:add_listener(
		"FactionTurnStart_MP_Choice",
		"FactionTurnStart",
		true,
		function(context) FactionTurnStart_MP_Choice(context) end,
		true
	);
	cm:add_listener(
		"DilemmaChoiceMadeEvent_MP_Choice",
		"DilemmaChoiceMadeEvent",
		true,
		function(context) DilemmaChoiceMadeEvent_MP_Choice(context) end,
		true
	);
end

function FactionTurnStart_MP_Choice(context)
	mp_choice_expire(context:faction():name());
end

function DilemmaChoiceMadeEvent_MP_Choice(context)
	local dilemma_key = context:dilemma();
	local faction_name = context:faction():name();

	for i = 1, #MP_CHOICE_PENDING do
		local pending = MP_CHOICE_PENDING[i];

		if pending.faction == faction_name and pending.dilemma == dilemma_key then
			table.remove(MP_CHOICE_PENDING, i);

			local snooze_turns = mp_choice_snoozable[dilemma_key] and mp_choice_snoozable[dilemma_key][context:choice()];

			if snooze_turns then
				local until_turn = MP_CHOICE_NEVER;

				if snooze_turns ~= MP_CHOICE_NEVER then
					until_turn = cm:model():turn_number() + snooze_turns;
				end

				MP_Choice_Clear_Snooze(faction_name, dilemma_key);
				table.insert(MP_CHOICE_SNOOZED, {faction = faction_name, dilemma = dilemma_key, turn = until_turn});
			end

			if mp_choice_handlers[dilemma_key] then
				mp_choice_handlers[dilemma_key](faction_name, context:choice(), pending.data);
			else
				script_error("MP_Choice: no handler registered for " .. dilemma_key .. "; answer dropped");
			end

			return;
		end
	end

	if string.sub(dilemma_key, 1, 6) == "mpfix_" then
		script_error("MP_Choice: answer to " .. dilemma_key .. " from " .. faction_name .. " with no pending offer; dropped");
	end
end

cm:register_saving_game_callback(
	function(context)
		local savestring = "";

		for i = 1, #MP_CHOICE_PENDING do
			local pending = MP_CHOICE_PENDING[i];
			local keys = {};
			local pairs_string = "";

			for k, _ in pairs(pending.data) do
				table.insert(keys, k);
			end

			table.sort(keys);

			for j = 1, #keys do
				pairs_string = pairs_string..keys[j].."="..pending.data[keys[j]]..",";
			end

			savestring = savestring..pending.faction.."|"..pending.dilemma.."|"..pending.turn.."|"..pairs_string..";";
		end

		cm:save_value("MP_CHOICE_PENDING", savestring, context);

		local snoozestring = "";

		for i = 1, #MP_CHOICE_SNOOZED do
			local snooze = MP_CHOICE_SNOOZED[i];
			snoozestring = snoozestring..snooze.faction.."|"..snooze.dilemma.."|"..snooze.turn..";";
		end

		cm:save_value("MP_CHOICE_SNOOZED", snoozestring, context);
	end
);

cm:register_loading_game_callback(
	function(context)
		MP_CHOICE_PENDING = {};

		for entry in string.gmatch(cm:load_value("MP_CHOICE_PENDING", "", context), "[^;]+") do
			local faction_name, dilemma_key, turn_string, pairs_string = string.match(entry, "^([^|]*)|([^|]*)|([^|]*)|(.*)$");

			if faction_name and tonumber(turn_string) then
				local data = {};

				for k, v in string.gmatch(pairs_string, "([^,=]+)=([^,]*)") do
					data[k] = v;
				end

				table.insert(MP_CHOICE_PENDING, {faction = faction_name, dilemma = dilemma_key, turn = tonumber(turn_string), data = data});
			end
		end

		MP_CHOICE_SNOOZED = {};

		for entry in string.gmatch(cm:load_value("MP_CHOICE_SNOOZED", "", context), "[^;]+") do
			local faction_name, dilemma_key, turn_string = string.match(entry, "^([^|]*)|([^|]*)|([^|]*)$");

			if faction_name and tonumber(turn_string) then
				table.insert(MP_CHOICE_SNOOZED, {faction = faction_name, dilemma = dilemma_key, turn = tonumber(turn_string)});
			end
		end
	end
);
