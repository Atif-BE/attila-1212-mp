--------------------------------------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------------------------------
--
-- 	MEDIEVAL KINGDOMS 1212 - MECHANICS: HOLY ROMAN EMPIRE
-- 	By: DETrooper
--
--------------------------------------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------------------------------

mkHRE = {};

require("mechanics/hre/mechanics_hre_factions");
require("mechanics/hre/mechanics_hre_lists");
require("mechanics/hre/mechanics_hre_decrees");
require("mechanics/hre/mechanics_hre_elections");
require("mechanics/hre/mechanics_hre_events");
require("mechanics/hre/mechanics_hre_reforms");
require("mechanics/hre/mechanics_hre_regions");
require("mechanics/hre/mechanics_hre_ui");

mkHRE.destroyed = false;
mkHRE.mp_started = false;
mkHRE.mp_setup = false;

function Add_HRE_Listeners()
	mkHRE.mp_setup = cm:is_multiplayer() and mkHRE.mp_started ~= true;

	if not mkHRE.destroyed then
		if mkHRE.current_reform < 9 then
			mkHRE:Add_Faction_Listeners();
			mkHRE:Add_Decree_Listeners();
			mkHRE:Add_Election_Listeners();
			mkHRE:Add_Event_Listeners();
			mkHRE:Add_Reform_Listeners();

			if cm:is_multiplayer() and MP_Send_Register then
				mkHRE:Add_MP_Send_Handlers();
			end
		end

		-- Also after the final reform: its turn-start check clears any expansionism penalty left on a save.
		mkHRE:Add_Region_Listeners();
	end

	mkHRE.mp_setup = false;
	mkHRE.mp_started = cm:is_multiplayer();

	mkHRE:Protected_UI("Add_UI_Listeners");
	mkHRE:Intro_Message();
	mkHRE:Button_Check();
end

function mkHRE:Add_MP_Send_Handlers()
	MP_Send_Register("hre_vote", HRE_MP_Vote);
	MP_Send_Register("hre_back", HRE_MP_Back);
	MP_Send_Register("hre_decree", HRE_MP_Decree);
	MP_Send_Register("hre_reform", HRE_MP_Reform);
	MP_Send_Register("hre_reform_vote", HRE_MP_Reform_Vote);
end

function HRE_MP_Click_Path()
	return MP_Send_Available ~= nil and MP_Send_Available();
end

function mkHRE:MP_Can_Act(sender)
	return not self.destroyed and self.current_reform < 9 and FACTION_TURN == sender;
end

function mkHRE:MP_Can_Vote(sender)
	return self.current_reform < 8 and HasValue(self.factions, sender) and (self.current_reform == 0 or HasValue(self.elector_factions, sender));
end

function mkHRE:MP_Next_Reform(data)
	return data.reform == tostring(self.current_reform + 1) and self.reforms[self.current_reform + 1] ~= nil;
end

function HRE_MP_Vote(sender, data)
	local candidate = data.candidate;

	if mkHRE:MP_Can_Act(sender) and mkHRE:MP_Can_Vote(sender) and candidate and mkHRE.elector_votes[sender] ~= candidate
		and (HasValue(mkHRE.factions, candidate) or candidate == mkHRE.emperor_pretender_key) and FactionIsAlive(candidate) then
		mkHRE:Cast_Vote_For_Faction(sender, candidate);
	end

	mkHRE:Protected_UI("Refresh_Panel_UI");
end

function HRE_MP_Back(sender, data)
	local supported = data.faction;
	local candidate = supported and mkHRE.elector_votes[supported];

	if mkHRE:MP_Can_Act(sender) and mkHRE:MP_Can_Vote(sender) and candidate and FactionIsAlive(candidate)
		and supported ~= sender and supported ~= mkHRE.emperor_pretender_key and HasValue(mkHRE.factions, supported)
		and mkHRE.elector_votes[candidate] ~= supported and mkHRE.elector_votes[sender] ~= candidate then
		mkHRE:Cast_Vote_For_Factions_Candidate_HRE(sender, supported);
	end

	mkHRE:Protected_UI("Refresh_Panel_UI");
end

function HRE_MP_Decree(sender, data)
	if mkHRE:MP_Can_Act(sender) and sender == mkHRE.emperor_key and mkHRE.active_decree == "nil" and mkHRE.active_decree_turns_left == 0 then
		for i = 1, #mkHRE.decrees do
			if mkHRE.decrees[i]["key"] == data.decree then
				if mkHRE.decrees[i]["cost"] <= mkHRE.imperial_authority then
					mkHRE:Activate_Decree(data.decree);
				end

				break;
			end
		end
	end

	mkHRE:Protected_UI("Refresh_Panel_UI");
end

function HRE_MP_Reform(sender, data)
	if mkHRE:MP_Can_Act(sender) and mkHRE:MP_Next_Reform(data) and sender == mkHRE.emperor_key
		and mkHRE.imperial_authority == mkHRE.reform_cost and #mkHRE.reforms_votes >= math.ceil((#mkHRE.factions - 1) / 2) then
		mkHRE:Pass_Reform(mkHRE.current_reform + 1);
	end

	mkHRE:Protected_UI("Refresh_Panel_UI");
end

function HRE_MP_Reform_Vote(sender, data)
	if mkHRE:MP_Can_Act(sender) and mkHRE:MP_Next_Reform(data) and sender ~= mkHRE.emperor_key and HasValue(mkHRE.factions, sender) then
		if data.support == "yes" and not HasValue(mkHRE.reforms_votes, sender) then
			mkHRE:Cast_Vote_Reform(sender);
		elseif data.support == "no" then
			mkHRE:Remove_Vote_Reform(sender);
		end
	end

	mkHRE:Protected_UI("Refresh_Panel_UI");
end

function mkHRE:Protected_UI(method, ...)
	if cm:is_multiplayer() == false then
		return self[method](self, ...);
	end

	local success, error_msg = pcall(self[method], self, ...);

	if not success then
		script_error("HRE UI: "..method.." failed: "..tostring(error_msg));
	end
end

function mkHRE:Is_First_Run()
	if cm:is_multiplayer() then
		return self.mp_setup;
	end

	return cm:is_new_game();
end

function mkHRE:Region_Owner_Name(region_name)
	local owning_faction = cm:model():world():region_manager():region_by_key(region_name):owning_faction();

	if owning_faction:is_null_interface() then
		return nil;
	end

	return owning_faction:name();
end

function mkHRE:Intro_Message()
	local message_factions = self:Message_Factions();

	for i = 1, #message_factions do
		local faction_name = message_factions[i];

		if cm:is_new_game() and (HasValue(mkHRE.factions, faction_name) or mkHRE.emperor_pretender_key == faction_name) then
			cm:show_message_event(
				faction_name,
				"message_event_text_text_mk_event_mk1212_hreintro_title",
				"message_event_text_text_mk_event_mk1212_hreintro_primary",
				"message_event_text_text_mk_event_mk1212_hreintro_secondary",
				true,
				713
			);
		end
	end
end

function mkHRE:Message_Factions()
	if cm:is_multiplayer() == false then
		return {cm:get_local_faction()};
	end

	local human_factions = {};
	local faction_list = cm:model():world():faction_list();

	for i = 0, faction_list:num_items() - 1 do
		if faction_list:item_at(i):is_human() then
			table.insert(human_factions, faction_list:item_at(i):name());
		end
	end

	return human_factions;
end

function mkHRE:Button_Check()
	self:Protected_UI("Button_Check_UI");
end

function mkHRE:Button_Check_UI()
	local root = cm:ui_root();
	local btnHRE = UIComponent(root:Find("button_hre"));
	local faction_name = cm:get_local_faction();

	if (HasValue(self.factions, faction_name) or faction_name == self.emperor_pretender_key) and self.current_reform < 9 then
		btnHRE:SetVisible(true);
	else
		btnHRE:SetVisible(false);
	end
end

-- The HRE scripts' debug log: MK1212_hre_debug_log.txt in the Attila folder, written only when HRE_DEBUG_LOG_ENABLED (build.py turns it
-- on in the LOG and TEST packs; the release pack writes nothing). 2026-11-13: it used to write to a fixed path in the developer's user folder.
HRE_DEBUG_LOG_ENABLED = false;

function DebugLog(message)
    if not HRE_DEBUG_LOG_ENABLED then
        return
    end
    local file = io.open("MK1212_hre_debug_log.txt", "a")
    if file then
        file:write(message .. "\n")
        file:close()
    end
end

--------------------------------------------------------------
----------------------- SAVING / LOADING ---------------------
--------------------------------------------------------------
cm:register_saving_game_callback(
	function(context)
		cm:save_value("mkHRE.destroyed", mkHRE.destroyed, context);
		cm:save_value("mkHRE.mp_started", mkHRE.mp_started, context);
	end
);

cm:register_loading_game_callback(
	function(context)
		mkHRE.destroyed = cm:load_value("mkHRE.destroyed", false, context);
		mkHRE.mp_started = cm:load_value("mkHRE.mp_started", false, context);
	end
);
