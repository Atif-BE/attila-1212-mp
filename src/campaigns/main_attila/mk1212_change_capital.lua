------------------------------------------------------------------------------
------------------------------------------------------------------------------
--
-- 	MEDIEVAL KINGDOMS 1212 - CHANGE CAPITAL
-- 	By: DETrooper
--  .exe Created By: Mr. Jox
--
------------------------------------------------------------------------------
------------------------------------------------------------------------------

local debug = false;
local regions_to_arrays = {
	[1] = "att_reg_germano_sarmatia_oium",
	[2] = "att_reg_osroene_nisibis",
	[3] = "att_reg_gallaecia_brigantium",
	[4] = "att_reg_hercynia_budorgis",
	[5] = "att_reg_transcaspia_dahistan",
	[6] = "att_reg_spahan_issatis",
	[7] = "att_reg_italia_roma",
	[8] = "att_reg_scandza_hrefnesholt",
	[9] = "att_reg_baetica_malaca",
	[10] = "att_reg_macedonia_dyrrhachium",
	[11] = "att_reg_sarmatia_asiatica_tanais",
	[12] = "att_reg_armenia_duin",
	[13] = "att_reg_asia_cyzicus",
	[14] = "att_reg_germania_aregelia",
	[15] = "att_reg_khwarasan_abarshahr",
	[16] = "att_reg_belgica_colonia_agrippina",
	[17] = "att_reg_dacia_petrodava",
	[18] = "att_reg_hyperborea_sylis",
	[19] = "att_reg_baetica_corduba",
	[20] = "att_reg_cappadocia_trapezus",
	[21] = "att_reg_transcaspia_siahkuh",
	[22] = "att_reg_transcaspia_kath",
	[23] = "att_reg_aquitania_avaricum",
	[24] = "att_reg_italia_neapolis",
	[25] = "att_reg_mediterraneus_orientalis_rhodes",
	[26] = "att_reg_asorstan_meshan",
	[27] = "att_reg_liguria_mediolanum",
	[28] = "att_reg_sarmatia_europaea_olbia",
	[29] = "att_reg_transcarpathia_arheimar",
	[30] = "att_reg_bithynia_nicomedia",
	[31] = "att_reg_khwarasan_merv",
	[32] = "att_reg_sarmatia_asiatica_samandar",
	[33] = "att_reg_britannia_superior_corinium",
	[34] = "att_reg_dalmatia_siscia",
	[35] = "att_reg_mauretania_tingis",
	[36] = "att_reg_spahan_spahan",
	[37] = "att_reg_asorstan_arbela",
	[38] = "att_reg_arabia_magna_hira",
	[39] = "att_reg_macedonia_thessalonica",
	[40] = "att_reg_narbonensis_narbo",
	[41] = "att_reg_gothiscandza_ascaucalis",
	[42] = "att_reg_lugdunensis_lugdunum",
	[43] = "att_reg_arabia_felix_eudaemon",
	[44] = "att_reg_aegyptus_alexandria",
	[45] = "att_reg_pannonia_sopianae",
	[46] = "att_reg_caledonia_et_hibernia_tuesis",
	[47] = "att_reg_sarmatia_europaea_chersonessus",
	[48] = "att_reg_italia_fiorentia",
	[49] = "att_reg_hercynia_casurgis",
	[50] = "att_reg_mauretania_tamousiga",
	[51] = "att_reg_transcarpathia_leopolis",
	[52] = "att_reg_armenia_tosp",
	[53] = "att_reg_venetia_verona",
	[54] = "att_reg_tripolitana_macomades",
	[55] = "att_reg_media_atropatene_ganzaga",
	[56] = "att_reg_aethiopia_adulis",
	[57] = "att_reg_cilicia_iconium",
	[58] = "att_reg_asorstan_ctesiphon",
	[59] = "att_reg_cilicia_myra",
	[60] = "att_reg_tripolitana_sabrata",
	[61] = "att_reg_carthaginensis_toletum",
	[62] = "att_reg_raetia_et_noricum_virunum",
	[63] = "att_reg_media_atropatene_ecbatana",
	[64] = "att_reg_tarraconensis_pompaelo",
	[65] = "att_reg_armenia_payttakaran",
	[66] = "att_reg_hyperborea_kariskos",
	[67] = "att_reg_maxima_sequanorum_argentoratum",
	[68] = "att_reg_palaestinea_aelia_capitolina",
	[69] = "att_reg_macedonia_corinthus",
	[70] = "att_reg_caucasia_mtskheta",
	[71] = "att_reg_scythia_sarai",
	[72] = "att_reg_dalmatia_domavia",
	[73] = "att_reg_palaestinea_nova_trajana_bostra",
	[74] = "att_reg_dardania_scupi",
	[75] = "att_reg_bithynia_ancyra",
	[76] = "att_reg_pannonia_savaria",
	[77] = "att_reg_frisia_angulus",
	[78] = "att_reg_maxima_sequanorum_vesontio",
	[79] = "att_reg_phazania_garama",
	[80] = "att_reg_liguria_segusio",
	[81] = "att_reg_hercynia_nitrahwa",
	[82] = "att_reg_hyperborea_moramar",
	[83] = "att_reg_pannonia_sirmium",
	[84] = "att_reg_britannia_inferior_lindum",
	[85] = "att_reg_tarraconensis_caesaraugusta",
	[86] = "att_reg_mediterraneus_occidentalis_caralis",
	[87] = "att_reg_media_atropatene_rhaga",
	[88] = "att_reg_phazania_dimmidi",
	[89] = "att_reg_syria_tyrus",
	[90] = "att_reg_aegyptus_oxyrhynchus",
	[91] = "att_reg_magna_graecia_tarentum",
	[92] = "att_reg_scandza_alabu",
	[93] = "att_reg_lusitania_pax_augusta",
	[94] = "att_reg_osroene_edessa",
	[95] = "att_reg_persis_behdeshir",
	[96] = "att_reg_lusitania_olisipo",
	[97] = "att_reg_palaestinea_aila",
	[98] = "att_reg_persis_stakhr",
	[99] = "att_reg_venetia_ravenna",
	[100] = "att_reg_scythia_ra",
	[101] = "att_reg_britannia_superior_londinium",
	[102] = "att_reg_asia_ephesus",
	[103] = "att_reg_belgica_augusta_treverorum",
	[104] = "att_reg_aquitania_elusa",
	[105] = "att_reg_baetica_hispalis",
	[106] = "att_reg_britannia_inferior_eboracum",
	[107] = "att_reg_mediterraneus_occidentalis_ajax",
	[108] = "att_reg_africa_hadrumentum",
	[109] = "att_reg_caledonia_et_hibernia_eblana",
	[110] = "att_reg_spahan_susa",
	[111] = "att_reg_aethiopia_aksum",
	[112] = "att_reg_lugdunensis_rotomagus",
	[113] = "att_reg_maxima_sequanorum_octodurus",
	[114] = "att_reg_magna_graecia_syracusae",
	[115] = "att_reg_britannia_inferior_segontium",
	[116] = "att_reg_libya_paraetonium",
	[117] = "att_reg_gothiscandza_gothiscandza",
	[118] = "att_reg_caledonia_et_hibernia_eildon",
	[119] = "att_reg_bithynia_amasea",
	[120] = "att_reg_libya_ptolemais",
	[121] = "att_reg_caucasia_kotais",
	[122] = "att_reg_frisia_tulifurdum",
	[123] = "att_reg_osroene_amida",
	[124] = "att_reg_sarmatia_europaea_gelonus",
	[125] = "att_reg_asia_synnada",
	[126] = "att_reg_arabia_felix_omana",
	[127] = "att_reg_lugdunensis_turonum",
	[128] = "att_reg_sarmatia_asiatica_anacopia",
	[129] = "att_reg_aquitania_burdigala",
	[130] = "att_reg_thracia_marcianopolis",
	[131] = "att_reg_syria_emesa",
	[132] = "att_reg_carthaginensis_carthago_nova",
	[133] = "att_reg_dalmatia_salona",
	[134] = "att_reg_gallaecia_asturica",
	[135] = "att_reg_makran_phra",
	[136] = "att_reg_mauretania_caesarea",
	[137] = "att_reg_venetia_aquileia",
	[138] = "att_reg_arabia_magna_yathrib",
	[139] = "att_reg_liguria_genua",
	[140] = "att_reg_cappadocia_caesarea_eusebia",
	[141] = "att_reg_phazania_cydamus",
	[142] = "att_reg_mediterraneus_orientalis_constantia",
	[143] = "att_reg_arabia_magna_dumatha",
	[144] = "att_reg_arabia_felix_zafar",
	[145] = "att_reg_dardania_serdica",
	[146] = "att_reg_scythia_bolghar",
	[147] = "att_reg_frisia_flevum",
	[148] = "att_reg_carthaginensis_segobriga",
	[149] = "att_reg_tripolitana_leptis_magna",
	[150] = "att_reg_syria_antiochia",
	[151] = "att_reg_belgica_durocorterum",
	[152] = "att_reg_caucasia_gabala",
	[153] = "att_reg_libya_augila",
	[154] = "att_reg_africa_carthago",
	[155] = "att_reg_dacia_apulum",
	[156] = "att_reg_mediterraneus_orientalis_gortyna",
	[157] = "att_reg_gallaecia_bracara",
	[158] = "att_reg_lusitania_emerita_augusta",
	[159] = "att_reg_mediterraneus_occidentalis_palma",
	[160] = "att_reg_dardania_viminacium",
	[161] = "att_reg_aegyptus_berenice",
	[162] = "att_reg_tarraconensis_tarraco",
	[163] = "att_reg_thracia_constantinopolis",
	[164] = "att_reg_makran_harmosia",
	[165] = "att_reg_cilicia_tarsus",
	[166] = "att_reg_thracia_trimontium",
	[167] = "att_reg_germano_sarmatia_palteskja",
	[168] = "att_reg_africa_constantina",
	[169] = "att_reg_magna_graecia_rhegium",
	[170] = "att_reg_cappadocia_melitene",
	[171] = "att_reg_germano_sarmatia_duna",
	[172] = "att_reg_raetia_et_noricum_iuvavum",
	[173] = "att_reg_gothiscandza_rugion",
	[174] = "att_reg_scandza_hafn",
	[175] = "att_reg_khwarasan_harey",
	[176] = "att_reg_makran_pura",
	[177] = "att_reg_transcarpathia_belz",
	[178] = "att_reg_narbonensis_aquae_sextiae",
	[179] = "att_reg_raetia_et_noricum_augusta_vindelicorum",
	[180] = "att_reg_dacia_romula",
	[181] = "att_reg_persis_siraf",
	[182] = "att_reg_britannia_superior_camulodunon",
	[183] = "att_reg_aethiopia_pachoras",
	[184] = "att_reg_germania_lupfurdum",
	[185] = "att_reg_narbonensis_vienna",
	[186] = "att_reg_germania_uburzis"
};

function Add_MK1212_Change_Capital_Listeners()
	cm:add_listener(
		"OnComponentLClickUp_Change_Capital_UI",
		"ComponentLClickUp",
		true,
		function(context) OnComponentLClickUp_Change_Capital_UI(context) end,
		true
	);
	cm:add_listener(
		"OnSettlementSelected_Change_Capital_UI",
		"SettlementSelected",
		true,
		function(context) OnSettlementSelected_Change_Capital_UI(context) end,
		true
	);
	cm:add_listener(
		"OnPanelOpenedCampaign_Change_Capital_UI",
		"PanelOpenedCampaign",
		true,
		function(context) OnPanelOpenedCampaign_Change_Capital_UI(context) end,
		true
	);
	cm:add_listener(
		"TimeTrigger_Change_Capital_UI",
		"TimeTrigger",
		true,
		function(context) TimeTrigger_Change_Capital_UI(context) end,
		true
	);

	-- Create prompt and set it invisible.
	UIComponent(cm:ui_root():CreateComponent("change_capital_prompt", "ui/new/popup_change_capital_prompt")):SetVisible(false);

	if cm:is_multiplayer() == true and MP_Send_Register then
		MP_Send_Register("change_capital", Change_Capital_MP);
	end
end

MP_CHANGE_CAPITAL_PROMPT_HEADER = "Change Capital to dy_region?";
MP_CHANGE_CAPITAL_PROMPT_TEXT = "Your capital will move here at once, for every player in the campaign. The game is not saved or reloaded.";
MP_CHANGE_CAPITAL_ACCEPT_TOOLTIP = "Accept";

function Change_Capital_TWASE()
	return type(twase) == "table" and type(twase.set_faction_capital) == "function";
end

function Change_Capital_MP_Path()
	return MP_Send_Available ~= nil and MP_Send_Available() and Change_Capital_TWASE();
end

function Change_Capital_MP_Allowed(faction_name, region_name)
	if type(region_name) ~= "string" or FACTION_TURN ~= faction_name then
		return false;
	end

	local region = cm:model():world():region_manager():region_by_key(region_name);

	if not region or region:is_null_interface() or region:owning_faction():name() ~= faction_name then
		return false;
	end

	local faction = region:owning_faction();

	return faction:has_home_region() and faction:home_region():name() ~= region_name;
end

function Change_Capital_MP(sender, data)
	if not Change_Capital_TWASE() or not Change_Capital_MP_Allowed(sender, data.region) then
		return;
	end

	local world = cm:model():world();
	local ok, reason = twase.set_faction_capital(world:faction_by_key(sender), world:region_manager():region_by_key(data.region));

	if not ok then
		script_error("Change_Capital_MP: " .. sender .. " to " .. data.region .. " refused (" .. tostring(reason) .. ")");
	elseif sender == cm:get_local_faction() then
		local button_change_capital_uic = find_uicomponent_by_table(cm:ui_root(), {"settlement_panel", "main_settlement_panel", "capital", "button_change_capital"});

		if button_change_capital_uic then
			button_change_capital_uic:SetVisible(false);
		end
	end
end

function OnComponentLClickUp_Change_Capital_UI(context)
	if SETTLEMENT_PANEL_OPEN == true then
		local root = cm:ui_root();

		if context.string == "button_change_capital_ok" then
			local change_capital_prompt_uic = UIComponent(root:Find("change_capital_prompt"));

			change_capital_prompt_uic:SetVisible(false);

			if cm:is_multiplayer() then
				change_capital_prompt_uic:UnLockPriority();

				if Change_Capital_MP_Path() and Change_Capital_MP_Allowed(cm:get_local_faction(), REGION_SELECTED) then
					MP_Send("change_capital", {region = REGION_SELECTED});
				end

				return;
			end

			if IRONMAN_ENABLED then
				Save_Game_Ironman(0.1);
			else
				cm:autosave_at_next_opportunity();
			end

			cm:add_time_trigger("Run_Change_Capital_Executable", 0.5);

			if not debug then
				cm:add_time_trigger("Reload_Game", 3);
			end
		elseif context.string == "button_change_capital" then
			local change_capital_prompt_uic = UIComponent(root:Find("change_capital_prompt"));

			if change_capital_prompt_uic:Visible() == true then
				change_capital_prompt_uic:SetVisible(false);
				change_capital_prompt_uic:UnLockPriority();
			else
				change_capital_prompt_uic:SetVisible(true);
				change_capital_prompt_uic:LockPriority(500);

				if REGION_SELECTED and REGION_SELECTED ~= "" then
					local header = cm:is_multiplayer() and MP_CHANGE_CAPITAL_PROMPT_HEADER or UI_LOCALISATION["change_capital_prompt_header"];
					local heading_text = string.gsub(header, "dy_region", REGIONS_NAMES_LOCALISATION[REGION_SELECTED] or "Unknown Region");

					UIComponent(change_capital_prompt_uic:Find("heading_txt")):SetStateText(heading_text);
				end

				if cm:is_multiplayer() then
					UIComponent(change_capital_prompt_uic:Find("text_tx")):SetStateText(MP_CHANGE_CAPITAL_PROMPT_TEXT);
					UIComponent(change_capital_prompt_uic:Find("button_change_capital_ok")):SetTooltipText(MP_CHANGE_CAPITAL_ACCEPT_TOOLTIP);
				end
			end
		elseif context.string == "root" or context.string == "button_change_capital_cancel" then
			local change_capital_prompt_uic = UIComponent(root:Find("change_capital_prompt"));

			if change_capital_prompt_uic:Visible() == true then
				change_capital_prompt_uic:SetVisible(false);
				change_capital_prompt_uic:UnLockPriority();
			end
		else
			cm:add_time_trigger("Show_Change_Capital_Button", 0.1);
		end
	end
end

function OnSettlementSelected_Change_Capital_UI(context)
	if SETTLEMENT_PANEL_OPEN == true then
		cm:add_time_trigger("Show_Change_Capital_Button", 0);
	end
end

function OnPanelOpenedCampaign_Change_Capital_UI(context)
	if context.string == "settlement_panel" then
		cm:add_time_trigger("Show_Change_Capital_Button", 0);
	end
end

function TimeTrigger_Change_Capital_UI(context)
	if context.string == "Reload_Game" then
		local root = cm:ui_root();
		local change_capital_prompt_uic = UIComponent(root:Find("change_capital_prompt"));

		change_capital_prompt_uic:UnLockPriority();
		root:TriggerShortcut("quick_load");
	elseif context.string == "Run_Change_Capital_Executable" then
		local region_array;

		for i = 1, #regions_to_arrays do
			if regions_to_arrays[i] == REGION_SELECTED then
				region_array = i;
			end
		end

		if not region_array then
			return;
		end

		local exe_exists = util.fileExists("faction_capital_change.exe");
		local exe_config_exists = util.fileExists("faction_capital_change.exe.config");
		local dll_exists = util.fileExists("faction_capital_change.dll");
		local json_exists = util.fileExists("faction_capital_change.deps.json");
		local json_config_exists = util.fileExists("faction_capital_change.runtimeconfig.json");

		-- delete old files if they exist
		if dll_exists or json_exists or json_config_exists then
			if exe_exists then
				os.remove("faction_capital_change.exe");
			end

			if dll_exists then
				os.remove("faction_capital_change.dll");
			end

			if json_exists then
				os.remove("faction_capital_change.deps.json");
			end

			if json_config_exists then
				os.remove("faction_capital_change.runtimeconfig.json");
			end

			exe_exists = false;
			dll_exists = false;
			json_exists = false;
			json_config_exists = false;
		end

		if not exe_exists or not exe_config_exists then
			require("lua_scripts/change_capital_binaries");
			
			if not exe_exists then
				local changeCapitalExe = io.open("faction_capital_change.exe", "wb");
				local binary = "";
					
				for i = 1, #change_capital_exe_binaries do
					local number = tonumber("0x"..change_capital_exe_binaries[i]);
					local char = string.char(number);
		
					binary = binary..char;
				end
		
				changeCapitalExe:write(binary);
				changeCapitalExe:close();
			end

			if not exe_config_exists then
				local changeCapitalExeConfig = io.open("faction_capital_change.exe.config", "wb");
				local binary = "";
					
				for i = 1, #change_capital_exe_config_binaries do
					local number = tonumber("0x"..change_capital_exe_config_binaries[i]);
					local char = string.char(number);
		
					binary = binary..char;
				end
		
				changeCapitalExeConfig:write(binary);
				changeCapitalExeConfig:close();
			end

			--[[if not dll_exists then
				local changeCapitalDll = io.open("faction_capital_change.dll", "wb");
				local binary = "";
					
				for i = 1, #change_capital_dll_binaries do
					local number = tonumber("0x"..change_capital_dll_binaries[i]);
					local char = string.char(number);
		
					binary = binary..char;
				end
		
				changeCapitalDll:write(binary);
				changeCapitalDll:close();
			end

			if not json_exists then
				local changeCapitalJson = io.open("faction_capital_change.deps.json", "wb");
				local binary = "";
					
				for i = 1, #change_capital_json_binaries do
					local number = tonumber("0x"..change_capital_json_binaries[i]);
					local char = string.char(number);
		
					binary = binary..char;
				end
		
				changeCapitalJson:write(binary);
				changeCapitalJson:close();
			end

			if not json_config_exists then
				local changeCapitalJsonConfig = io.open("faction_capital_change.runtimeconfig.json", "wb");
				local binary = "";
					
				for i = 1, #change_capital_json_config_binaries do
					local number = tonumber("0x"..change_capital_json_config_binaries[i]);
					local char = string.char(number);
		
					binary = binary..char;
				end
		
				changeCapitalJsonConfig:write(binary);
				changeCapitalJsonConfig:close();
			end]]--
		end

		local command;
	
		if debug then
			--Print out list of regions and region array numbers for the table above.
			command = "faction_capital_change.exe debug attila";
		else
			command = "faction_capital_change.exe "..tostring(region_array).." attila";
		end
	
		os.execute(command);
	elseif context.string == "Show_Change_Capital_Button" then
		if cm:is_multiplayer() and not (Change_Capital_MP_Path() and Change_Capital_MP_Allowed(cm:get_local_faction(), REGION_SELECTED)) then
			local button_change_capital_uic = find_uicomponent_by_table(cm:ui_root(), {"settlement_panel", "main_settlement_panel", "capital", "button_change_capital"});

			if button_change_capital_uic then
				button_change_capital_uic:SetVisible(false);
			end

			return;
		end

		if REGION_SELECTED ~= "" then
			local region = cm:model():world():region_manager():region_by_key(REGION_SELECTED);
			local region_owning_faction = region:owning_faction();
	
			if region_owning_faction:name() == cm:get_local_faction() then
				if region_owning_faction:has_home_region() and region_owning_faction:home_region():name() ~= region:name() then
					local root = cm:ui_root();
					local change_capital_prompt_uic = UIComponent(root:Find("change_capital_prompt"));

					if change_capital_prompt_uic:Visible() == true then
						change_capital_prompt_uic:SetVisible(false);
						change_capital_prompt_uic:UnLockPriority();
					end

					local button_change_capital_uic = find_uicomponent_by_table(root, {"settlement_panel", "main_settlement_panel", "capital", "button_change_capital"});

					if button_change_capital_uic then
						button_change_capital_uic:SetVisible(true);
					end
				end
			end
		end
	end
end