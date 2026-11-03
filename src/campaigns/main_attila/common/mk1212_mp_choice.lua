-----------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------
--
-- 	MEDIEVAL KINGDOMS 1212 - COMMON: MP CHOICE (MP fixes submod)
--
-----------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------
-- A synced path from a player's choice to game state (blocker 1, notes/BLOCKER1.md).
-- A button click only runs on the clicking machine, so in MP a choice must instead be:
--   1. offered as a dilemma from a model event (e.g. that faction's FactionTurnStart), never a click;
--   2. remembered with explicit keys (faction/region keys, never UI selections), saved with the game;
--   3. applied when DilemmaChoiceMadeEvent arrives, which the engine delivers on every machine (Q6).
--
-- Usage, in a feature script:
--   MP_Choice_Register("mpfix_dilemma_key", function(faction_name, choice, data) ... end); -- at load
--   MP_Choice_Offer(faction_name, "mpfix_dilemma_key", {vassal = "mk_fact_croatia"});     -- in a model event
-- choice is the engine's 0-based index (0 = FIRST). Dilemma keys must start with mpfix_ (our own DB
-- records), so 1212's and vanilla's dilemmas are never taken over. Faction keys, dilemma keys and data
-- (keys and values) must be non-empty strings without any of the characters ; | , =
--
-- Offers are only made during the target faction's own turn (1212's FACTION_TURN, set and saved by
-- common), normally from its FactionTurnStart; otherwise MP_Choice_Offer returns false: a dilemma
-- triggered in another faction's turn could reach that player outside their own turn.
-- Offers go to human factions only; AI factions keep 1212's automatic paths. A faction has at
-- most one pending offer per dilemma: a second offer returns false and keeps the first offer's data.
--
-- The engine does not always show a dilemma at once: in game it held them per faction and delivered them
-- late, in order, and every copy it was given (MPC-2). So an offer stays pending until answered and is
-- not triggered twice; handlers must re-check their conditions, as the answer can come turns after the
-- offer. An offer unanswered for MP_CHOICE_LOST_TURNS turns counts as lost: it is reported and dropped, so
-- the feature can offer it again.
--
-- Snoozing (MPC-1): a dilemma registered with snoozable = true has four choices: FIRST is the feature's
-- own, SECOND/THIRD ask again in 1/15 turns, FOURTH never asks again. The library keeps that snooze (saved)
-- and refuses offers until then; MP_Choice_Clear_Snooze lifts a timed snooze early (e.g. the requirements
-- were met again), never a "never". The handler still gets every answer. A feature can pass its own
-- {[choice index] = turns or MP_CHOICE_NEVER} as snoozable instead of true.

MP_CHOICE_PENDING = {}; -- array of {faction, dilemma, turn, data = {k = v}}, in offer order (saved)
MP_CHOICE_SNOOZED = {}; -- array of {faction, dilemma, turn}: not offered before turn, or ever if MP_CHOICE_NEVER (saved)
MP_CHOICE_NEVER = -1;
MP_CHOICE_SNOOZE_TURNS = {[1] = 1, [2] = 15, [3] = MP_CHOICE_NEVER}; -- choice index -> turns until asked again
MP_CHOICE_LOST_TURNS = 10; -- the longest wait seen is 4 turns, with several copies queued (MPC-2)

local mp_choice_handlers = {};
local mp_choice_snoozable = {};
local MP_CHOICE_RESERVED = "[;|,=]";

local function mp_choice_valid_key(value)
	return type(value) == "string" and value ~= "" and not string.find(value, MP_CHOICE_RESERVED);
end

-- Drop this faction's offers that the engine has held for too long to still be coming.
-- Also run on each offer, so a feature listener that runs before FactionTurnStart_MP_Choice is not blocked.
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

-- The handler registered for a dilemma, e.g. for a decision's Accept clicked in the MP panel (DEC-UI-5), nil if none.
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

-- The turn before which this dilemma is not offered to this faction, MP_CHOICE_NEVER, or nil.
function MP_Choice_Snoozed_Until(faction_name, dilemma_key)
	local i = mp_choice_snooze_index(faction_name, dilemma_key);

	if i and (MP_CHOICE_SNOOZED[i].turn == MP_CHOICE_NEVER or MP_CHOICE_SNOOZED[i].turn > cm:model():turn_number()) then
		return MP_CHOICE_SNOOZED[i].turn;
	end
end

-- Lifts a timed snooze; "never" stays.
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

-- Returns false (and shows nothing) if this faction already has this dilemma pending, or it is snoozed.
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
			-- Removed before the handler runs, so a failing handler cannot leave it pending forever.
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

------------------------------------------------
---------------- Saving/Loading ----------------
------------------------------------------------
-- Format: faction|dilemma|turn|k=v,k=v;   (data keys sorted, so every machine writes the same string)
-- Snoozes (MPC-1): faction|dilemma|turn;   in the order they were made, turn -1 = never. Older saves have none.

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
