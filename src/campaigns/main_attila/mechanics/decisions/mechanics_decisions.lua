-------------------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------------------
--
-- 	MEDIEVAL KINGDOMS 1212 - MECHANICS: DECISIONS
-- 	By: DETrooper
--
-------------------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------------------

require("mechanics/decisions/mechanics_decisions_ui");

AVAILABLE_DECISIONS = {};
PRIORITY_DECISIONS = {}; -- For important ones. Same as AVAILABLE_DECISIONS but these are always at the top of the list.
REGISTRY_DECISIONS = {}; -- Stored decision data such as functions.

-- MP fixes submod (DEC-1): in MP every human can hold its own copy of a decision. An entry matches a key and,
-- in MP when a faction is given, that faction too. Without a faction, or in SP (one human), keys alone match.
local function Decision_Matches(decision, decision_key, faction_name)
	if decision[1] ~= decision_key then
		return false;
	end

	return faction_name == nil or cm:is_multiplayer() == false or decision[2] == faction_name;
end

-- UI only: highlight the Decisions button when the decision is the local player's.
local function Highlight_Decision_For(decision)
	if cm:is_multiplayer() == false or decision[2] == cm:get_local_faction() then
		Highlight_Decisions_Button();
	end
end

-- MP fixes submod (DEC-UI-4): decisions that MP keeps automatic (their effect is a rename; user, 2026-10-30). The
-- panel shows them, and they are never taken by a click.
MP_AUTOMATIC_DECISIONS = {["found_a_kingdom"] = true, ["found_an_empire"] = true};

function Add_Decisions_Listeners()
	Add_Decisions_UI_Listeners();

	-- MP fixes submod (DEC-UI-5): the panel's Accept, sent by the clicking machine and run on every machine.
	if cm:is_multiplayer() == true and MP_Send_Register then
		MP_Send_Register("accept_decision", Decision_MP_Accept);
	end
end

-- MP fixes submod (DEC-UI-5): the sender's own enabled entry of this decision, nil if it has none.
local function Decision_MP_Entry(decision_key, faction_name)
	for _, list in ipairs({PRIORITY_DECISIONS, AVAILABLE_DECISIONS}) do
		for i = 1, #list do
			if list[i][1] == decision_key and list[i][2] == faction_name then
				return list[i];
			end
		end
	end
end

-- MP fixes submod (DEC-UI-5): an Accept clicked in the MP panel, run on every machine (MP_Send). Only from model
-- state: the sender's turn, its own enabled entry, not an automatic decision. The decision's own synced handler
-- (the one its turn-start dilemma mpfix_<key> uses) then re-checks the conditions and applies it, as choice 0.
function Decision_MP_Accept(sender, data)
	local decision_key = data.decision;
	local entry = decision_key and Decision_MP_Entry(decision_key, sender);

	if not entry or entry[3] ~= true or FACTION_TURN ~= sender or MP_AUTOMATIC_DECISIONS[decision_key] or not REGISTRY_DECISIONS[decision_key] then
		return; -- the click was made on a panel a moment out of date
	end

	local handler = MP_Choice_Handler("mpfix_"..decision_key);

	if not handler then
		script_error("Decision_MP_Accept: "..decision_key.." has no synced handler (mpfix_"..decision_key.."); not taken");
		return;
	end

	handler(sender, 0, {});

	-- UI only: the local player's open panel shows the new lists, as SP refreshes it after the callback
	if DECISION_PANEL_OPEN == true then
		RefreshDecisionsPanel();
	end
end

-- MP fixes submod (DEC-UI-6): a decision's turn-start offer. While the panel can take it (MP_Send_Available, the same
-- on every machine), it waits in the panel as in SP, so no pop-up; otherwise the synced dilemma as before.
function Decision_MP_Offer(faction_name, dilemma_key, data)
	if MP_Send_Available and MP_Send_Available() then
		return false;
	end

	return MP_Choice_Offer(faction_name, dilemma_key, data);
end

function Add_Decision(decision_key, faction_name, enabled, priority)
	-- Check first if the decision already exists!
	if #PRIORITY_DECISIONS > 0 then
		for i = 1, #PRIORITY_DECISIONS do
			if Decision_Matches(PRIORITY_DECISIONS[i], decision_key, faction_name) then
				return;
			end	
		end
	end

	if #AVAILABLE_DECISIONS > 0 then
		for i = 1, #AVAILABLE_DECISIONS do
			if Decision_Matches(AVAILABLE_DECISIONS[i], decision_key, faction_name) then
				return;
			end	
		end
	end

	-- Decision does not already exist, so add it.
	local decision = {decision_key, faction_name, enabled};

	if priority == true then
		table.insert(PRIORITY_DECISIONS, decision);
	else
		table.insert(AVAILABLE_DECISIONS, decision);
	end
end

function Remove_Decision(decision_key, faction_name)
	if #PRIORITY_DECISIONS > 0 then
		for i = 1, #PRIORITY_DECISIONS do
			if Decision_Matches(PRIORITY_DECISIONS[i], decision_key, faction_name) then
				--dev.log("Removing decision: "..PRIORITY_DECISIONS[i][1]);
				table.remove(PRIORITY_DECISIONS, i);
				--dev.log("Decision removed.");
				return;
			end	
		end
	end

	if #AVAILABLE_DECISIONS > 0 then
		for i = 1, #AVAILABLE_DECISIONS do
			if Decision_Matches(AVAILABLE_DECISIONS[i], decision_key, faction_name) then
				--dev.log("Removing decision: "..AVAILABLE_DECISIONS[i][1]);
				table.remove(AVAILABLE_DECISIONS, i);
				--dev.log("Decision removed.");
				return;
			end	
		end
	end
end

function Register_Decision(decision_key, tooltip, required_regions, map_information, callback)
	REGISTRY_DECISIONS[decision_key] = {};

	REGISTRY_DECISIONS[decision_key].tooltip = tooltip;
	REGISTRY_DECISIONS[decision_key].required_regions = required_regions;
	REGISTRY_DECISIONS[decision_key].map_information = map_information;
	REGISTRY_DECISIONS[decision_key].callback = callback;
end

function Enable_Decision(decision_key, faction_name)
	if #PRIORITY_DECISIONS > 0 then
		for i = 1, #PRIORITY_DECISIONS do
			if Decision_Matches(PRIORITY_DECISIONS[i], decision_key, faction_name) and PRIORITY_DECISIONS[i][3] == false then
				PRIORITY_DECISIONS[i][3] = true;
				Highlight_Decision_For(PRIORITY_DECISIONS[i]);
				--dev.log("Enabled decision: "..PRIORITY_DECISIONS[i][1]);
				return;
			end	
		end
	end

	if #AVAILABLE_DECISIONS > 0 then
		for i = 1, #AVAILABLE_DECISIONS do
			if Decision_Matches(AVAILABLE_DECISIONS[i], decision_key, faction_name) and AVAILABLE_DECISIONS[i][3] == false then
				AVAILABLE_DECISIONS[i][3] = true;
				Highlight_Decision_For(AVAILABLE_DECISIONS[i]);
				--dev.log("Enabled decision: "..AVAILABLE_DECISIONS[i][1]);
				return;
			end	
		end
	end
end

function Disable_Decision(decision_key, faction_name)
	if #PRIORITY_DECISIONS > 0 then
		for i = 1, #PRIORITY_DECISIONS do
			if Decision_Matches(PRIORITY_DECISIONS[i], decision_key, faction_name) then
				PRIORITY_DECISIONS[i][3] = false;
				--dev.log("Disabled decision: "..PRIORITY_DECISIONS[i][1]);
				return;
			end	
		end
	end

	if #AVAILABLE_DECISIONS > 0 then
		for i = 1, #AVAILABLE_DECISIONS do
			if Decision_Matches(AVAILABLE_DECISIONS[i], decision_key, faction_name) then
				AVAILABLE_DECISIONS[i][3] = false;
				--dev.log("Disabled decision: "..AVAILABLE_DECISIONS[i][1]);
				return;
			end	
		end
	end
end

------------------------------------------------
---------------- Saving/Loading ----------------
------------------------------------------------
cm:register_saving_game_callback(
	function(context)
		SaveDecisionsTable(context, AVAILABLE_DECISIONS, "AVAILABLE_DECISIONS");
		SaveDecisionsTable(context, PRIORITY_DECISIONS, "PRIORITY_DECISIONS");
	end
);

cm:register_loading_game_callback(
	function(context)
		AVAILABLE_DECISIONS = LoadDecisionsTable(context, "AVAILABLE_DECISIONS");
		PRIORITY_DECISIONS = LoadDecisionsTable(context, "PRIORITY_DECISIONS");
	end
);

function SaveDecisionsTable(context, tab, savename)
	local savestring = "";
	
	for i = 1, #tab do
		savestring = savestring..tab[i][1]..","..tab[i][2]..","..tostring(tab[i][3])..",;";
	end

	cm:save_value(savename, savestring, context);
end

function LoadDecisionsTable(context, savename)
	local savestring = cm:load_value(savename, "", context);
	local tab = {};
	
	if savestring ~= "" then
		local first_split = SplitString(savestring, ";");

		for i = 1, #first_split do
			local second_split = SplitString(first_split[i], ",");
			local trueorfalse = false;

			if second_split[3] == "true" then
				trueorfalse = true;
			end

			local decision = {second_split[1], second_split[2], trueorfalse};
			table.insert(tab, decision);
		end
	end

	return tab;
end
