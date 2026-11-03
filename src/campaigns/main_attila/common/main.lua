----------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------
--
-- 	MEDIEVAL KINGDOMS 1212 - COMMON: MAIN
-- 	By: DETrooper
--
----------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------

require("common/mk1212_common");
require("common/mk1212_common_lists");

require("common/mk1212_campaign_cutscenes");
require("common/mk1212_localisation_lists");
require("common/mk1212_update_region_loc");
require("common/mk1212_vassal_tracking");
require("common/mk1212_mp_choice"); -- MP fixes submod: synced player choices (blocker 1)
require("common/mk1212_mp_send"); -- MP fixes submod: synced clicks through TWASE (blocker 1)

require("common/ui/mk1212_global_ui");
require("common/ui/mk1212_unit_information");

if not cm:is_multiplayer() then
	require("common/ui/mk1212_occupation_decisions");
end

function Common_Initializer()
	Add_MK1212_Common_Listeners();

	Add_MK1212_Campaign_Cutscene_Listeners();
	Add_MK1212_Global_UI_Listeners();
	Add_MK1212_Update_Region_Name_Listeners();
	Add_MK1212_Unit_Information_Listeners();
	Add_MK1212_Vassal_Tracking_Listeners();
	Add_MP_Choice_Listeners();
	Add_MP_Send_Listeners();

	if not cm:is_multiplayer() then
		Add_MK1212_Occupation_Decision_Listeners();
	end
end
