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

function Add_HRE_Listeners()
	local faction_name = cm:get_local_faction();

	if not mkHRE.destroyed then
		if mkHRE.current_reform < 9 then
			mkHRE:Add_Faction_Listeners();
			mkHRE:Add_Decree_Listeners();
			mkHRE:Add_Election_Listeners();
			mkHRE:Add_Event_Listeners();
			mkHRE:Add_Reform_Listeners();
		end

		-- Also after the final reform: its turn-start check clears any expansionism penalty left on a save.
		mkHRE:Add_Region_Listeners();
	end

	mkHRE:Add_UI_Listeners();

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

	mkHRE:Button_Check();
end

function mkHRE:Button_Check()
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
	end
);

cm:register_loading_game_callback(
	function(context)
		mkHRE.destroyed = cm:load_value("mkHRE.destroyed", false, context);
	end
);
