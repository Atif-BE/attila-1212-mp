-----------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------
--
-- 	MEDIEVAL KINGDOMS 1212 - COMMON: VASSAL TRACKING
-- 	By: DETrooper
--
-----------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------
-- Sadly, Attila does not have built-in functions for checking if a faction is a vassal.
-- As such, a tracking system is necessary if annexing vassals is going to be a thing.

local liberator = nil;
local proposer = nil;
local recipient = nil;
local vassal = nil;

-- MP (VAS-1): real-time timers fire at a different model point on each machine, so in MP these
-- events are queued in model order with explicit faction keys and resolved at the next
-- FactionTurnStart/FactionTurnEnd. Entries: { "liberation", liberator, vassal },
-- { "diplomacy", proposer, recipient }, { "subjugation", master, vassal }. Saved with the game.
local pending_vassal_events = {};

FACTIONS_TO_FACTIONS_VASSALIZED = {};

function Add_MK1212_Vassal_Tracking_Listeners()
	cm:add_listener(
		"FactionTurnStart_Vassal_Tracking",
		"FactionTurnStart",
		true,
		function(context) FactionTurnStartEnd_Vassal_Tracking(context) end,
		true
	);
	cm:add_listener(
		"FactionTurnEnd_Vassal_Tracking",
		"FactionTurnEnd",
		true,
		function(context) FactionTurnStartEnd_Vassal_Tracking(context) end,
		true
	);
	cm:add_listener(
		"FactionBecomesLiberationVassal_Vassal_Tracking",
		"FactionBecomesLiberationVassal",
		true,
		function(context) FactionBecomesLiberationVassal_Vassal_Tracking(context) end,
		true
	);
	cm:add_listener(
		"FactionSubjugatesOtherFaction_Vassal_Tracking",
		"FactionSubjugatesOtherFaction",
		true,
		function(context) FactionSubjugatesOtherFaction_Vassal_Tracking(context) end,
		true
	);
	cm:add_listener(
		"PositiveDiplomaticEvent_Vassal_Tracking",
		"PositiveDiplomaticEvent",
		true,
		function(context) PositiveDiplomaticEvent_Vassal_Tracking(context) end,
		true
	);
	cm:add_listener(
		"FactionLeaderDeclaresWar_Vassal_Tracking",
		"FactionLeaderDeclaresWar",
		true,
		function(context) FactionLeaderDeclaresWar_Vassal_Tracking(context) end,
		true
	)
	cm:add_listener(
		"TimeTrigger_Vassal_Tracking",
		"TimeTrigger",
		true,
		function(context) TimeTrigger_Vassal_Tracking(context) end,
		true
	);

	if cm:is_new_game() then
		local faction_list = cm:model():world():faction_list();

		for i = 0, faction_list:num_items() - 1 do
			local faction = faction_list:item_at(i);
			local faction_name = faction:name();
	
			FACTIONS_TO_FACTIONS_VASSALIZED[faction_name] = {};
	
			if FACTIONS_TO_FACTIONS_VASSALIZED_START[faction_name] then
				for j = 1, #FACTIONS_TO_FACTIONS_VASSALIZED_START[faction_name] do
					local vassal_faction_name = FACTIONS_TO_FACTIONS_VASSALIZED_START[faction_name][j];
	
					table.insert(FACTIONS_TO_FACTIONS_VASSALIZED[faction_name], vassal_faction_name);
				end
			end
		end
	end
end

function FactionTurnStartEnd_Vassal_Tracking(context)
	local faction = context:faction();
	local faction_name = faction:name();
	local faction_is_human = faction:is_human();

	Resolve_Pending_Vassal_Events();

	if not FACTIONS_TO_FACTIONS_VASSALIZED[faction_name] then
		FACTIONS_TO_FACTIONS_VASSALIZED[faction_name] = {};
	end

	for i = 1, #FACTIONS_TO_FACTIONS_VASSALIZED[faction_name] do
		local vassal_faction_name = FACTIONS_TO_FACTIONS_VASSALIZED[faction_name][i];
		local vassal_faction = cm:model():world():faction_by_key(vassal_faction_name);

		if vassal_faction:region_list():num_items() < 1 or vassal_faction:at_war_with(faction) then
			Faction_Unvassalized(faction_name, vassal_faction_name);
			break;
		end
	end
end

function FactionBecomesLiberationVassal_Vassal_Tracking(context)
	local liberating_faction_name = context:liberating_character():faction():name();
	local vassal_faction_name = context:faction():name();

	-- Factions with no vassals are not saved, so their entry is nil after a load (VAS-2).
	if not FACTIONS_TO_FACTIONS_VASSALIZED[liberating_faction_name] then
		FACTIONS_TO_FACTIONS_VASSALIZED[liberating_faction_name] = {};
	end

	if not HasValue(FACTIONS_TO_FACTIONS_VASSALIZED[liberating_faction_name], vassal_faction_name) then
		table.insert(FACTIONS_TO_FACTIONS_VASSALIZED[liberating_faction_name], vassal_faction_name);

		if cm:is_multiplayer() then
			table.insert(pending_vassal_events, {"liberation", liberating_faction_name, vassal_faction_name});
		else
			liberator = liberating_faction_name;
			cm:add_time_trigger("vassal_check", 0.1);
		end
	else
		-- Something has gone horribly wrong!!!!!!
	end
end

function FactionSubjugatesOtherFaction_Vassal_Tracking(context)
	if cm:is_multiplayer() then
		table.insert(pending_vassal_events, {"subjugation", context:faction():name(), context:other_faction():name()});
		return;
	end

	vassal = context:other_faction():name();
end

function PositiveDiplomaticEvent_Vassal_Tracking(context)
	if cm:is_multiplayer() then
		table.insert(pending_vassal_events, {"diplomacy", context:proposer():name(), context:recipient():name()});
		return;
	end

	proposer = context:proposer():name();
	recipient = context:recipient():name();
	cm:add_time_trigger("diplo_vassal_check", 0.5);
end

function FactionLeaderDeclaresWar_Vassal_Tracking(context)
	local faction_name = context:character():faction():name();

	-- Factions with no vassals are not saved, so their entry is nil after a load (VAS-2).
	if not FACTIONS_TO_FACTIONS_VASSALIZED[faction_name] then
		FACTIONS_TO_FACTIONS_VASSALIZED[faction_name] = {};
	end

	if #FACTIONS_TO_FACTIONS_VASSALIZED[faction_name] > 0 then
		for i = 1, #FACTIONS_TO_FACTIONS_VASSALIZED[faction_name] do
			local vassal_faction_name = FACTIONS_TO_FACTIONS_VASSALIZED[faction_name][i];
			local vassal_faction = cm:model():world():faction_by_key(vassal_faction_name);

			if vassal_faction:at_war_with(context:character():faction()) then
				FACTIONS_VASSALIZED_DELAYS[vassal_faction_name] = nil;

				if Get_Vassal_Currently_Annexing(faction_name) == vassal_faction_name then
					Stop_Annexing_Vassal(faction_name, vassal_faction_name);
				end

				table.remove(FACTIONS_TO_FACTIONS_VASSALIZED[faction_name], i);
				return;
			end
		end
	else
		-- Faction has no vassals or is a vassal.
		local master_faction_name = Get_Vassal_Overlord(faction_name);

		if master_faction_name  then
			if cm:model():world():faction_by_key(master_faction_name):at_war_with(context:character():faction()) then
				for i = 1, #FACTIONS_TO_FACTIONS_VASSALIZED[master_faction_name] do
					if FACTIONS_TO_FACTIONS_VASSALIZED[master_faction_name][i] == faction_name then
						FACTIONS_VASSALIZED_DELAYS[faction_name] = nil;

						if Get_Vassal_Currently_Annexing(master_faction_name) == faction_name then
							Stop_Annexing_Vassal(master_faction_name, faction_name);
						end

						table.remove(FACTIONS_TO_FACTIONS_VASSALIZED[master_faction_name], i);
						return;
					end
				end
			end
		end
	end
end

function TimeTrigger_Vassal_Tracking(context)
	if context.string == "vassal_check" then
		local liberator_faction = cm:model():world():faction_by_key(liberator);
		local vassalized_faction_name = FACTIONS_TO_FACTIONS_VASSALIZED[liberator][#FACTIONS_TO_FACTIONS_VASSALIZED[liberator]];
		local vassalized_faction = cm:model():world():faction_by_key(vassalized_faction_name);
		local is_ally = liberator_faction:allied_with(vassalized_faction);
		
		--dev.log("VASSAL CHECK: "..vassalized_faction_name.." - Is Ally: "..tostring(is_ally));
		
		if is_ally == true then
			-- They were liberated instead of vassalized, so remove them.
			table.remove(FACTIONS_TO_FACTIONS_VASSALIZED[liberator], #FACTIONS_TO_FACTIONS_VASSALIZED[liberator]);
		else
			Faction_Vassalized(liberator, vassalized_faction_name, false, true, true);
		end
		
		--dev.log("\tFACTIONS_TO_FACTIONS_VASSALIZED["..liberator.."]: "..table.concat(FACTIONS_TO_FACTIONS_VASSALIZED[liberator], ","));

		liberator = nil;
		proposer = nil;
		recipient = nil;
		vassal = nil;
	elseif context.string == "diplo_vassal_check" then
		if proposer and recipient  and vassal  then
			if recipient == vassal then
				--dev.log("RECIPIENT == VASSAL");

				if not HasValue(FACTIONS_TO_FACTIONS_VASSALIZED[proposer], recipient) then
					Faction_Vassalized(proposer, recipient, true, true, true);
				else
					-- Something has gone horribly wrong!!!!!!
				end
			end

			--dev.log("\tFACTIONS_TO_FACTIONS_VASSALIZED["..proposer.."]: "..table.concat(FACTIONS_TO_FACTIONS_VASSALIZED[proposer], ","));

			liberator = nil;
			proposer = nil;
			recipient = nil;
			vassal = nil;
		end
	end
end

-- Same checks as TimeTrigger_Vassal_Tracking, but in model order and with explicit keys (VAS-1).
-- Liberations are checked first. Then each subjugation is matched to a positive diplomatic event
-- from the same window: the one from the subjugating faction if there is one, otherwise the
-- latest one to the subjugated faction (as the original's overwritten proposer). Each diplomatic
-- event is matched once.
function Resolve_Pending_Vassal_Events()
	if #pending_vassal_events == 0 then
		return;
	end

	local events = pending_vassal_events;
	local diplomacy_used = {};

	pending_vassal_events = {};

	for i = 1, #events do
		local event = events[i];

		if event[1] == "liberation" then
			local liberator_name = event[2];
			local vassalized_faction_name = event[3];

			if HasValue(FACTIONS_TO_FACTIONS_VASSALIZED[liberator_name], vassalized_faction_name) then
				local liberator_faction = cm:model():world():faction_by_key(liberator_name);
				local vassalized_faction = cm:model():world():faction_by_key(vassalized_faction_name);

				if liberator_faction:allied_with(vassalized_faction) then
					-- They were liberated instead of vassalized, so remove them.
					for j = 1, #FACTIONS_TO_FACTIONS_VASSALIZED[liberator_name] do
						if FACTIONS_TO_FACTIONS_VASSALIZED[liberator_name][j] == vassalized_faction_name then
							table.remove(FACTIONS_TO_FACTIONS_VASSALIZED[liberator_name], j);
							break;
						end
					end
				else
					Faction_Vassalized(liberator_name, vassalized_faction_name, false, true, true);
				end
			end
		end
	end

	for i = 1, #events do
		local event = events[i];

		if event[1] == "subjugation" then
			local master_name = event[2];
			local vassalized_faction_name = event[3];
			local match = nil;

			for j = 1, #events do
				local other = events[j];

				if other[1] == "diplomacy" and not diplomacy_used[j] and other[3] == vassalized_faction_name then
					if other[2] == master_name then
						match = j;
						break;
					end

					match = j;
				end
			end

			if match then
				local proposer_name = events[match][2];

				diplomacy_used[match] = true;

				if not HasValue(FACTIONS_TO_FACTIONS_VASSALIZED[proposer_name], vassalized_faction_name) then
					Faction_Vassalized(proposer_name, vassalized_faction_name, true, true, true);
				end
			end
		end
	end
end

function Faction_Vassalized(master_faction_name, vassalized_faction_name, add_to_table, transfer_vassals, make_peace)
	local master_faction = cm:model():world():faction_by_key(master_faction_name);
	local vassalized_faction = cm:model():world():faction_by_key(vassalized_faction_name);

	if add_to_table == true then
		if FACTIONS_TO_FACTIONS_VASSALIZED[master_faction_name] == nil then
			FACTIONS_TO_FACTIONS_VASSALIZED[master_faction_name] = {};
		end
		
		table.insert(FACTIONS_TO_FACTIONS_VASSALIZED[master_faction_name], vassalized_faction_name);
	end

	if transfer_vassals == true then
		Vassal_Transfer_Vassals_To_New_Master(master_faction_name, vassalized_faction_name);
	end

	if make_peace == true then
		Vassal_Make_Peace_With_Other_Vassals(vassalized_faction);
	end

	cm:trigger_event("FactionVassalized", master_faction, vassalized_faction);
end

function Faction_Unvassalized(master_faction_name, vassalized_faction_name)
	local master_faction = cm:model():world():faction_by_key(master_faction_name);
	local vassalized_faction = cm:model():world():faction_by_key(vassalized_faction_name);

	if not FACTIONS_TO_FACTIONS_VASSALIZED[master_faction_name] then
		FACTIONS_TO_FACTIONS_VASSALIZED[master_faction_name] = {};
	else
		for i = 1, #FACTIONS_TO_FACTIONS_VASSALIZED[master_faction_name] do
			local current_vassal_name = FACTIONS_TO_FACTIONS_VASSALIZED[master_faction_name][i];

			if current_vassal_name == vassalized_faction_name then
				table.remove(FACTIONS_TO_FACTIONS_VASSALIZED[master_faction_name], i);
				break;
			end
		end
	end

	cm:trigger_event("FactionUnvassalized", master_faction, vassalized_faction);
end

function Get_Vassal_Overlord(vassal_faction_name)
	-- Sorted keys, so a vassal listed under two masters gives the same master on every machine (VAS-4).
	local master_faction_names = {};

	for k, v in pairs(FACTIONS_TO_FACTIONS_VASSALIZED) do
		table.insert(master_faction_names, k);
	end

	table.sort(master_faction_names);

	for j = 1, #master_faction_names do
		local k = master_faction_names[j];
		local v = FACTIONS_TO_FACTIONS_VASSALIZED[k];

		if #v > 0 then
			for i = 1, #v do
				if v[i] == vassal_faction_name then
					return k;
				end
			end
		end
	end
end

function Vassal_Transfer_Vassals_To_New_Master(master_faction_name, vassalized_faction_name)
	if FACTIONS_TO_FACTIONS_VASSALIZED[vassalized_faction_name] then
		if #FACTIONS_TO_FACTIONS_VASSALIZED[vassalized_faction_name] > 0 then
			for i = 1, #FACTIONS_TO_FACTIONS_VASSALIZED[vassalized_faction_name] do
				Faction_Vassalized(master_faction_name, FACTIONS_TO_FACTIONS_VASSALIZED[vassalized_faction_name][i], false, false, true);
			end
		end
	end

	FACTIONS_TO_FACTIONS_VASSALIZED[vassalized_faction_name] = {};
end

function Vassal_Make_Peace_With_Other_Vassals(faction)
	local faction_list = cm:model():world():faction_list();

	for i = 0, faction_list:num_items() - 1 do
		local current_faction = faction_list:item_at(i);
		local current_faction_name = current_faction:name();

		if current_faction:at_war_with(faction) then
			if HasValue(FACTIONS_TO_FACTIONS_VASSALIZED[faction:name()], current_faction) then
				cm:force_make_peace(current_faction_name, faction:name());
			end
		end
	end
end

------------------------------------------------
---------------- Saving/Loading ----------------
------------------------------------------------
cm:register_loading_game_callback(
	function(context)
		FACTIONS_TO_FACTIONS_VASSALIZED = LoadKeyPairTables(context, "FACTIONS_TO_FACTIONS_VASSALIZED");

		-- Missing in saves from before VAS-1: nothing pending.
		local pending_string = cm:load_value("VASSAL_TRACKING_PENDING_EVENTS", "", context);

		pending_vassal_events = {};

		for entry in string.gmatch(pending_string, "[^;]+") do
			local event = {};

			for part in string.gmatch(entry, "[^,]+") do
				table.insert(event, part);
			end

			table.insert(pending_vassal_events, event);
		end
	end
);

cm:register_saving_game_callback(
	function(context)
		SaveKeyPairTables(context, FACTIONS_TO_FACTIONS_VASSALIZED, "FACTIONS_TO_FACTIONS_VASSALIZED");

		local pending_string = "";

		for i = 1, #pending_vassal_events do
			pending_string = pending_string..table.concat(pending_vassal_events[i], ",")..";";
		end

		cm:save_value("VASSAL_TRACKING_PENDING_EVENTS", pending_string, context);
	end
);