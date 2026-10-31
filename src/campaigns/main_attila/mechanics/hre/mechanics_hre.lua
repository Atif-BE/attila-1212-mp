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
mkHRE.mp_started = false; -- MP fixes submod (HRE-3): HRE has been set up in this MP campaign (saved).
mkHRE.mp_setup = false; -- MP fixes submod (HRE-3): set-up is running, in a new campaign or an MP save from before HRE ran in MP.

function Add_HRE_Listeners()
	mkHRE.mp_setup = cm:is_multiplayer() and mkHRE.mp_started ~= true;

	if not mkHRE.destroyed then
		if mkHRE.current_reform < 9 then
			mkHRE:Add_Faction_Listeners();
			mkHRE:Add_Decree_Listeners();
			mkHRE:Add_Election_Listeners();
			mkHRE:Add_Event_Listeners();
			mkHRE:Add_Reform_Listeners();
			mkHRE:Add_Region_Listeners();
		end
	end

	mkHRE.mp_setup = false;
	mkHRE.mp_started = cm:is_multiplayer();

	mkHRE:Protected_UI("Add_UI_Listeners");
	mkHRE:Intro_Message();
	mkHRE:Button_Check();
end

-- MP fixes submod (HRE-3): a UI error on one machine must not stop the state changes or mechanics that follow it
-- there. It is reported, so a panel missing on one PC can be traced. SP runs it as 1212 does.
function mkHRE:Protected_UI(method, ...)
	if cm:is_multiplayer() == false then
		return self[method](self, ...);
	end

	local success, error_msg = pcall(self[method], self, ...);

	if not success then
		script_error("HRE UI: "..method.." failed: "..tostring(error_msg));
	end
end

-- 1212's set-up runs on a new game. MP fixes submod (HRE-3): cm:is_new_game() can differ between machines once a
-- game has saved, and an MP save from before HRE ran in MP has no HRE state, so MP goes by its own saved flag.
function mkHRE:Is_First_Run()
	if cm:is_multiplayer() then
		return self.mp_setup;
	end

	return cm:is_new_game();
end

-- MP fixes submod (HREG-5): the owner's key, nil for an abandoned region (the stopgap makes them).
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

-- MP fixes submod (HRE-1): who 1212's "tell the player" messages go to. In MP, every human on every machine,
-- so each machine issues the same calls; never the local faction.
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
	self:Protected_UI("Button_Check_UI"); -- Runs inside state changes.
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

function DebugLog(message)
    local logFilePath = "C:\\Users\\mitch\\AppData\\Roaming\\The Creative Assembly\\Attila\\logs\\mitch_debug_log.txt"
    local file = io.open(logFilePath, "a")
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
