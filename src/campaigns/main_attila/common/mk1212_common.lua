-------------------------------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------------------------------
--
-- 	MEDIEVAL KINGDOMS 1212 - COMMON FUNCTIONS & STUFF
-- 	By: DETrooper
--
-------------------------------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------------------------------

FACTION_TURN = "nil";
SACKED_SETTLEMENTS = {};
SACKED_SETTLEMENTS2 = {};
SACKED_SETTLEMENTS_TOTAL = {};
FACTIONS_TO_RELIGIONS = {};
HUMAN_FACTIONS = {};
ARMY_SELECTED_REGION = nil;
ARMY_SELECTED_TABLE = {};
ARMY_SELECTED_STRENGTHS_TABLE = {};
REGION_SELECTED = "";
REGION_TO_TRANSFER = nil;
REGIONS_RAZED = {};
LAST_CHARACTER_SELECTED = nil;
LAST_SACKED_SETTLEMENT = "";
TEMP_IMMORTAL_CHARACTERS = {}; -- CQIs of governors made immortal for a region transfer, still waiting to have it removed. Saved with the game.

-- Test logging for immortality and old age. Writes MK1212_immortality_log.txt in the Attila folder. Set to false before release.
IMMORTALITY_LOG_ENABLED = false;

function Log_Immortality(text)
	if not IMMORTALITY_LOG_ENABLED then
		return;
	end

	local logfile = io.open("MK1212_immortality_log.txt", "a");

	if logfile then
		logfile:write("[turn "..tostring(cm:model():turn_number()).."] "..text.."\n");
		logfile:close();
	end
end

function Add_MK1212_Common_Listeners()
	cm:add_listener(
		"FactionTurnStart_Global",
		"FactionTurnStart",
		true,
		function(context) FactionTurnStart_Global(context) end,
		true
	);
	cm:add_listener(
		"FactionTurnEnd_Global",
		"FactionTurnEnd",
		true,
		function(context) FactionTurnEnd_Global(context) end,
		true
	);
	cm:add_listener(
		"TimeTrigger_Global",
		"TimeTrigger",
		true,
		function(context) TimeTrigger_Global(context) end,
		true
	);
	cm:add_listener(
		"CharacterEntersGarrison_Global",
		"CharacterEntersGarrison",
		true,
		function(context) CharacterEntersGarrison_Global(context) end,
		true
	);
	cm:add_listener(
		"CharacterSelected_Global",
		"CharacterSelected",
		true,
		function(context) CharacterSelected_Global(context) end,
		true
	);
	cm:add_listener(
		"CharacterPerformsOccupationDecisionLoot_Global",
		"CharacterPerformsOccupationDecisionLoot",
		true,
		function(context) CharacterPerformsOccupationDecisionLootSack_Global(context) end,
		true
	);
	cm:add_listener(
		"CharacterPerformsOccupationDecisionSack_Global",
		"CharacterPerformsOccupationDecisionSack",
		true,
		function(context) CharacterPerformsOccupationDecisionLootSack_Global(context) end,
		true
	);
	cm:add_listener(
		"CharacterPerformsOccupationDecisionRaze_Global",
		"CharacterPerformsOccupationDecisionRaze",
		true,
		function(context) CharacterPerformsOccupationDecisionRaze_Global(context) end,
		true
	);
	cm:add_listener(
		"RegionRebels_Global",
		"RegionRebels",
		true,
		function(context) RegionRebels_Global(context) end,
		true
	);
	cm:add_listener(
		"SettlementSelected_Global",
		"SettlementSelected",
		true,
		function(context) OnSettlementSelected_Global(context) end,
		true
	);

	local faction_list = cm:model():world():faction_list();

	if cm:is_new_game() then
		FACTION_TURN = cm:model():world():faction_list():item_at(0):name();

		Check_Razed_Regions();

		for i = 0, faction_list:num_items() - 1 do
			local faction = faction_list:item_at(i);
			local faction_characters = faction:character_list();

			FACTIONS_TO_RELIGIONS[faction:name()] = faction:state_religion();

			if faction_characters:num_items() > 0 then
				for j = 0, faction_characters:num_items() - 1 do
					-- Apply old age traits to induce death in older characters. Otherwise they can live to like 140+ for some reason.
					Check_Character_Age(faction_characters:item_at(j), false);
				end
			end
		end
	end

	for i = 0, faction_list:num_items() - 1 do
		if faction_list:item_at(i):is_human() then
			table.insert(HUMAN_FACTIONS, faction_list:item_at(i):command_queue_index()); 
		end
	end
end

MP_ROUND_CHECKS = {};

function MP_Once_Per_Round(check_name)
	if cm:is_multiplayer() == false then
		return true;
	end

	local turn_number = cm:model():turn_number();

	if MP_ROUND_CHECKS[check_name] == turn_number then
		return false;
	end

	MP_ROUND_CHECKS[check_name] = turn_number;

	return true;
end

function FactionTurnStart_Global(context)
	FACTION_TURN = context:faction():name();
	SACKED_SETTLEMENTS = {}; -- Array is reset every faction turn.

	-- Safety net: if the timer after a region transfer never fired (or the game was saved and loaded first), remove the immortality now.
	if #TEMP_IMMORTAL_CHARACTERS > 0 then
		Clear_Temp_Immortality("turn start safety net");
	end

	-- Crash fix by postponing AI region transfers by 1 turn.
	if REGION_TO_TRANSFER then
		local faction_name = REGION_TO_TRANSFER[1];
		local region_name = REGION_TO_TRANSFER[2];

		if context:faction():name() ~= faction_name then
			Transfer_Region_To_Faction(region_name, faction_name);

			REGION_TO_TRANSFER = nil;
		end
	end

	-- Old age check for every character, once per turn (on the first human faction's turn, so multiplayer doesn't check twice).
	if context:faction():is_human() and MP_Once_Per_Round("faction_leader_age") then
		local ok, err = pcall(Check_All_Character_Ages);

		if not ok then
			Log_Immortality("ERROR in old age check: "..tostring(err));
		end
	end

	Religion_Check(context:faction());
end

function FactionTurnEnd_Global(context)
	if cm:is_multiplayer() and #TEMP_IMMORTAL_CHARACTERS > 0 then
		Clear_Temp_Immortality("turn end");
	end

	Religion_Check(context:faction());

	-- Separatist rebels take attrition, so we need to make sure they don't.
	local faction_list = cm:model():world():faction_list();

	for i = 0, faction_list:num_items() - 1 do
		local faction = faction_list:item_at(i);
		local faction_name = faction:name();

		if string.find(faction_name, "separatist") then
			if faction:region_list():num_items() == 0 then
				local forces = faction:military_force_list();

				for j = 0, forces:num_items() - 1 do
					local military_force = forces:item_at(j);

					if military_force:unit_list():num_items() == 4 then
						cm:apply_effect_bundle_to_force("mk_bundle_army_no_desertion", military_force:command_queue_index(), 5);
					end
				end
			end
		end
	end
end

function TimeTrigger_Global(context)
	if context.string == "mk1212_clear_temp_immortality" then
		Clear_Temp_Immortality("timer after transfer");
	end
end

function CharacterEntersGarrison_Global(context)
	-- This is really inefficient but since CharacterPerformsOccupationDecisionResettle only works for hordes it's the only good way I can think of to check if a region is resettled.
	Check_Razed_Regions();
end

function CharacterSelected_Global(context)
	LAST_CHARACTER_SELECTED = context:character();

	Check_Last_Character_Force();
end

function CharacterPerformsOccupationDecisionLootSack_Global(context)
	local faction_name = context:character():faction():name();
	local region = FindClosestRegion(context:character():logical_position_x(), context:character():logical_position_y(), "none"); -- Taking the character's region may be inaccurate if they're at sea or across a strait.

	if not SACKED_SETTLEMENTS_TOTAL[faction_name] then
		SACKED_SETTLEMENTS_TOTAL[faction_name] = {};
	end

	if region then
		if not HasValue(SACKED_SETTLEMENTS_TOTAL[faction_name], region:name()) then
			table.insert(SACKED_SETTLEMENTS_TOTAL[faction_name], region:name());
		end
	end
end

function CharacterPerformsOccupationDecisionRaze_Global(context)
	local region = FindClosestRegion(context:character():logical_position_x(), context:character():logical_position_y(), "none"); -- Taking the character's region may be inaccurate if they're at sea or across a strait.

	if region then
		--dev.log("Razed "..region:name().."!");

		table.insert(REGIONS_RAZED, region:name());
	end
end

function OnSettlementSelected_Global(context)
	local region_name = context:garrison_residence():region():name();

	REGION_SELECTED = region_name;
end

function Check_All_Character_Ages()
	local faction_list = cm:model():world():faction_list();
	local checked = 0;

	for i = 0, faction_list:num_items() - 1 do
		local faction_characters = faction_list:item_at(i):character_list();

		for j = 0, faction_characters:num_items() - 1 do
			Check_Character_Age(faction_characters:item_at(j), true);
			checked = checked + 1;
		end
	end

	Log_Immortality("Old age check ran on "..checked.." characters");
end

function Check_Character_Age(character, random)
	-- Old age trait (adds chance of death by natural causes): level 1 at 45, level 2 at 60, level 3 at 75.
	-- If random is true, a character who is due a higher level only gets it on a 1 in 6 roll, so it doesn't land on the exact birthday.
	local character_age = character:age();
	local target_level = 0;

	if character_age >= 75 then
		target_level = 3;
	elseif character_age >= 60 then
		target_level = 2;
	elseif character_age >= 45 then
		target_level = 1;
	end

	local old_trait_level = character:trait_level("mk_trait_old");

	if old_trait_level < 0 then
		old_trait_level = 0; -- -1 means no trait yet.
	end

	if old_trait_level < target_level and ((not random) or cm:random_number(6) == 1) then
		-- Each trait point is one level (thresholds 1/2/3 in character_trait_levels), so add one point per missing level.
		for i = 1, target_level - old_trait_level do
			cm:force_add_trait("character_cqi:"..character:command_queue_index(), "mk_trait_old", false);
		end

		Log_Immortality("Old age: character "..character:command_queue_index().." ("..character:faction():name()..", age "..character_age..") mk_trait_old "..old_trait_level.." -> "..target_level);
	end
end

function Check_Last_Character_Force()
	ARMY_SELECTED_TABLE = {};
	ARMY_SELECTED_STRENGTHS_TABLE = {};

	if LAST_CHARACTER_SELECTED:has_region() then
		ARMY_SELECTED_REGION = LAST_CHARACTER_SELECTED:region():name();
	else
		local region = FindClosestRegion(LAST_CHARACTER_SELECTED:logical_position_x(), LAST_CHARACTER_SELECTED:logical_position_y(), "none");
		ARMY_SELECTED_REGION = region:name();
	end

	if LAST_CHARACTER_SELECTED:has_military_force() then
		for i = 0, LAST_CHARACTER_SELECTED:military_force():unit_list():num_items() - 1 do
			table.insert(ARMY_SELECTED_TABLE, LAST_CHARACTER_SELECTED:military_force():unit_list():item_at(i):unit_key());
			table.insert(ARMY_SELECTED_STRENGTHS_TABLE, LAST_CHARACTER_SELECTED:military_force():unit_list():item_at(i):percentage_proportion_of_full_strength());
		end
	end
end

function Check_Razed_Regions()
	local region_list = cm:model():world():region_manager():region_list();

	for i = 0, region_list:num_items() - 1 do
		local region = region_list:item_at(i);
		local region_name = region:name();

		if region:owning_faction():name() == "rebels" then
			if not HasValue(REGIONS_RAZED, region_name) then
				table.insert(REGIONS_RAZED, region_name);
			end
		elseif HasValue(REGIONS_RAZED, region_name) then
			for j = 1, #REGIONS_RAZED do
				if REGIONS_RAZED[j] == region_name then
					table.remove(REGIONS_RAZED, j);
					cm:trigger_event("RegionResettled", region);
					break;
				end
			end
		end
	end
end

function CreateCivilWarArmy(region, culture, rebel_faction_name, army_id, x, y)
	local difficulty = cm:model():difficulty_level();

	if cm:is_multiplayer() then
		difficulty = 0;
	end
	local effect_bundle = "";
	local force = "";
	
	if culture == "english" then
		if difficulty == 1 then
			force = "mk_eng_t1_spear_militia,mk_eng_t1_spear_militia,mk_eng_t1_spear_militia,mk_eng_t1_serjeants,mk_eng_t1_serjeants,mk_eng_t1_longbowmen,mk_eng_t1_longbowmen,mk_eng_t1_longbowmen,mk_eng_t1_mounted_serjeants";
		elseif difficulty == 0 or difficulty == -1 then
			force = "mk_eng_t1_spear_militia,mk_eng_t1_spear_militia,mk_eng_t1_spear_militia,mk_eng_t1_spear_militia,mk_eng_t1_serjeants,mk_eng_t1_serjeants,mk_eng_t1_serjeants,mk_eng_t1_longbowmen,mk_eng_t1_longbowmen,mk_eng_t1_longbowmen,mk_eng_t1_mounted_serjeants,mk_eng_t1_mounted_serjeants";
		elseif difficulty == -2 or difficulty == -3 then
			force = "mk_eng_t1_spear_militia,mk_eng_t1_spear_militia,mk_eng_t1_spear_militia,mk_eng_t1_spear_militia,mk_eng_t1_serjeants,mk_eng_t1_serjeants,mk_eng_t1_serjeants,mk_eng_t1_serjeants,mk_eng_t1_axe_sergeant,mk_eng_t1_longbowmen,mk_eng_t1_longbowmen,mk_eng_t1_longbowmen,mk_eng_t1_mounted_serjeants,mk_eng_t1_mounted_serjeants";
		end

		effect_bundle = "mk_bundle_army_english_rebellion";
	elseif culture == "cathar" then
		if difficulty == 1 then
			force = "mk_tou_t1_spearmen,mk_tou_t1_spearmen,mk_tou_t1_dismounted_chevaliers,mk_tou_t1_voulge_militia,mk_tou_t1_sergeants,mk_tou_t1_sergeants,mk_tou_t1_archers,mk_tou_t1_archers,mk_tou_t1_crossbowmen,mk_tou_t1_mounted_sergeants,mk_tou_t1_chevaliers";
		elseif difficulty == 0 or difficulty == -1 then
			force = "mk_tou_t1_spearmen,mk_tou_t1_spearmen,mk_tou_t1_dismounted_chevaliers,mk_tou_t1_voulge_militia,mk_tou_t1_sergeants,mk_tou_t1_sergeants,mk_tou_t1_sergeants,mk_tou_t1_archers,mk_tou_t1_archers,mk_tou_t1_crossbowmen,mk_tou_t1_crossbowmen,mk_merc_fre_t1_routiers_lancer,mk_tou_t1_chevaliers,mk_tou_t1_mounted_sergeants";
		elseif difficulty == -2 or difficulty == -3 then
			force = "mk_tou_t1_spearmen,mk_tou_t1_spearmen,mk_tou_t1_dismounted_chevaliers,mk_tou_t1_dismounted_chevaliers,mk_tou_t1_voulge_militia,mk_tou_t1_voulge_militia,mk_tou_t1_sergeants,mk_tou_t1_sergeants,mk_tou_t1_sergeants,mk_tou_t1_sergeants,mk_tou_t1_archers,mk_tou_t1_archers,mk_tou_t1_crossbowmen,mk_tou_t1_crossbowmen,mk_tou_t1_crossbowmen,mk_merc_fre_t1_routiers_lancer,mk_tou_t1_chevaliers,mk_tou_t1_mounted_sergeants,mk_tou_t1_mounted_sergeants";			
		end

		effect_bundle = "mk_bundle_army_cathar_rebellion";
	else
		return;
	end

	cm:create_force(
		rebel_faction_name,
		force,
		region,
		x,
 		y,
		army_id,
		true,
		function(cqi)
			cm:apply_effect_bundle_to_characters_force(effect_bundle, cqi, -1, true);
		end
	);
end

function FactionIsAlive(faction_name)
	if faction_name and faction_name ~= "nil" then
		local faction = cm:model():world():faction_by_key(faction_name);

		if faction:has_home_region() or faction:military_force_list():num_items() > 0 then
			return true;
		end

		return false;
	end
end

function FindClosestRegion(x, y, faction)
	local region_name = "";
	local distance = 10000; 

	if faction == "none" then
		local region_list = cm:model():world():region_manager():region_list();

		for i = 0, region_list:num_items() - 1 do
			local region = region_list:item_at(i);
			local regionX = region:settlement():logical_position_x();
			local regionY = region:settlement():logical_position_y();
			local newDistance = ((x - regionX) ^ 2 + (y - regionY) ^ 2) ^ 0.5;

			if newDistance ~= 0 and newDistance < distance then
				distance = newDistance;
				region_name = region:name();
			end
		end
	else
		for i = 0, faction:region_list():num_items() - 1 do
			local region = faction:region_list():item_at(i);
			local regionX = region:settlement():logical_position_x();
			local regionY = region:settlement():logical_position_y();
			local newDistance = ((x - regionX) ^ 2 + (y - regionY) ^ 2) ^ 0.5;

			if newDistance ~= 0 and newDistance < distance then
				distance = newDistance;
				region_name = region:name();
			end
		end
	end

	if region_name == "" then 
		region_name = faction:home_region():name();
	end

	local region = cm:model():world():region_manager():region_by_key(region_name);
	return region;
end

function FindClosestPort(x, y, faction)
	local region_name = "";
	local distance = 10000;
 
	if faction == "none" then
		local region_list = cm:model():world():region_manager():region_list();

		for i = 0, region_list:num_items() - 1 do
			local region = region_list:item_at(i);

			if region:slot_type_exists("port") then
				local portX = region:settlement():logical_position_x();
				local portY = region:settlement():logical_position_y();
				local newDistance = ((x - portX) ^ 2 + (y - portY) ^ 2) ^ 0.5;

				if newDistance ~= 0 and newDistance < distance then
					distance = newDistance;
					region_name = region:name();
				end
			end
		end
	else
		for i = 0, faction:region_list():num_items() - 1 do
			local region = faction:region_list():item_at(i);

			if region:slot_type_exists("port") then
				local portX = region:settlement():logical_position_x();
				local portY = region:settlement():logical_position_y();
				local newDistance = ((x - portX) ^ 2 + (y - portY) ^ 2) ^ 0.5;

				if newDistance ~= 0 and newDistance < distance then
					distance = newDistance;
					region_name = region:name();
				end
			end
		end
	end

	if region_name == "" then 
		region_name = faction:home_region():name();
	end

	local region = cm:model():world():region_manager():region_by_key(region_name);
	return region;
end

function SpawnValidSettlement(region_name)
	local region = cm:model():world():region_manager():region_by_key(region_name);
	local owner = region:owning_faction();
	local military_force_list = owner:military_force_list();

	for i = 0, military_force_list:num_items() - 1 do
		local current_military_force = military_force_list:item_at(i);
		
		if current_military_force:upkeep() > 0 and current_military_force:has_garrison_residence() and current_military_force:garrison_residence():region():name() == region_name then
			return false;
		end
	end

	return true;
end

function Generate_Unit_List(faction_name, number_of_units)
	if SEPARATIST_FACTION_REBELLION_UNITS[faction_name] then
		local available_units = SEPARATIST_FACTION_REBELLION_UNITS[faction_name];
		local unit_list = {};

		for i = 1, number_of_units do
			table.insert(unit_list, available_units[cm:random_number(#available_units)]);
		end

		return unit_list;
	end
end

function Get_Strongest_Faction(factions)
	if #factions == 1 then
		return factions[1];
	else
		local strongest_faction;
		local strongest_faction_strength = 0;
		local valid_factions = {};

		for i = 1, #factions do
			local faction_name = factions[i];
			local faction = cm:model():world():faction_by_key(faction_name);
			local faction_strength = (faction:region_list():num_items() * 10) + (faction:num_allies() * 15);
			local forces = faction:military_force_list();

			for j = 0, forces:num_items() - 1 do
				local force = forces:item_at(j);
				local unit_list = forces:item_at(j):unit_list();

				faction_strength = faction_strength + unit_list:num_items();
			end

			table.insert(valid_factions, {faction_name, faction_strength});
		end

		for i = 1, #valid_factions do
			if valid_factions[i][2] > strongest_faction_strength then
				strongest_faction = valid_factions[i][1];
				strongest_faction_strength = valid_factions[i][2];
			end
		end

		return strongest_faction;
	end
end

function GetTurnFromYear(year)
	-- 2TPY, so turn 2 of the year should have .5 added to it.
	local turn_number = (year - 1212) * 2 + 1;

	return turn_number;
end

function Religion_Check(faction)
	local faction_name = faction:name();
	local state_religion = faction:state_religion();

	if FACTIONS_TO_RELIGIONS[faction_name] then
		if FACTIONS_TO_RELIGIONS[faction_name] ~= state_religion then
			cm:trigger_event("FactionReligionConverted", faction);
		end
	end

	FACTIONS_TO_RELIGIONS[faction_name] = state_religion;
end

function Transfer_Region_To_Faction(region_name, faction_name)
	local region = cm:model():world():region_manager():region_by_key(region_name);
	local owning_faction = region:owning_faction();

	-- Transferring on AI's own turn can crash → defer if needed
	if not owning_faction:is_human() and owning_faction:name() == FACTION_TURN then
		REGION_TO_TRANSFER = {faction_name, region_name};
		return;
	end

	if region:has_governor() then
		-- The governor would die when the region is transferred, so make him immortal until the transfer has gone through.
		local governor_cqi = region:governor():command_queue_index();

		cm:set_character_immortality("character_cqi:"..governor_cqi, true);
		table.insert(TEMP_IMMORTAL_CHARACTERS, governor_cqi);
		Log_Immortality("Immortality ON for governor "..governor_cqi.." of "..region_name.." ("..owning_faction:name().." -> "..faction_name..")");

		cm:transfer_region_to_faction(region_name, faction_name);

		-- Removed half a second later. Attila has no cm:callback, so this uses a time trigger (see TimeTrigger_Global).
		-- FactionTurnStart_Global also clears the list in case the timer never fires.
		if cm:is_multiplayer() == false then
			cm:add_time_trigger("mk1212_clear_temp_immortality", 0.5);
		end
	else
		cm:transfer_region_to_faction(region_name, faction_name);
	end
end

function Clear_Temp_Immortality(reason)
	for i = 1, #TEMP_IMMORTAL_CHARACTERS do
		local governor_cqi = TEMP_IMMORTAL_CHARACTERS[i];

		cm:set_character_immortality("character_cqi:"..governor_cqi, false);
		Log_Immortality("Immortality OFF for governor "..governor_cqi.." ("..reason..")");
	end

	TEMP_IMMORTAL_CHARACTERS = {};
end

-- From AoC Kingdoms.

function Rename_Faction(faction_name, rename_key)
	cm:set_faction_name_override(faction_name, "campaign_localised_strings_string_"..rename_key);
end

function Are_Regions_Religion(religion_key, region_list)
	for i = 1, #region_list do
		local region = cm:model():world():region_manager():region_by_key(region_list[i]);

		if region:owning_faction():state_religion() ~= religion_key then
			return false;
		end
	end

	return true;
end

function Has_Required_Regions(faction_name, region_list)
	for i = 1, #region_list do
		local region = cm:model():world():region_manager():region_by_key(region_list[i]);
		
		if region:owning_faction():name() ~= faction_name then
			return false;
		end
	end
	
	return true;
end

-- From War Weariness.

function Does_Faction_Border_Faction(faction_name, query_faction_name)
	local faction = cm:model():world():faction_by_key(faction_name);	
	local regions = faction:region_list();
	
	for i = 0, regions:num_items() - 1 do
		local region = regions:item_at(i);
		local border_regions = region:adjacent_region_list();
		
		for j = 0, border_regions:num_items() - 1 do
			local border_region = border_regions:item_at(j);
			
			if border_region:owning_faction():is_null_interface() == false then
				if border_region:owning_faction():name() == query_faction_name then
					return true;
				end
			end
		end
	end
	return false;
end

-- Some cool functions from Thrones of Britannia.

----------------------
-- SackExploitCheck --
----------------------

-- Checks to see if a player is sacking the same settlement over and over.

function SackExploitCheck_Pope(region_key)
	if SACKED_SETTLEMENTS[region_key] == "sacked" then
		return false
	else
		LAST_SACKED_SETTLEMENT = region_key;
		SACKED_SETTLEMENTS[LAST_SACKED_SETTLEMENT] = "sacked";
		LAST_SACKED_SETTLEMENT = "";
		return true
	end
end

function SackExploitCheck_Population(region_key)
	if SACKED_SETTLEMENTS2[region_key] == "sacked" then
		return false
	else
		LAST_SACKED_SETTLEMENT = region_key;
		SACKED_SETTLEMENTS2[LAST_SACKED_SETTLEMENT] = "sacked";
		LAST_SACKED_SETTLEMENT = "";
		return true
	end
end


------------------------
-- SetFactionsHostile --
------------------------

-- Sets the CAI strategic stances between two factions to be hostile. Also clears previous promoted/blocked stances.

function SetFactionsHostile(faction1, faction2)
	cm:cai_strategic_stance_manager_clear_all_promotions_between_factions(faction1, faction2);
	cm:cai_strategic_stance_manager_clear_all_blocking_between_factions(faction1, faction2);
	cm:cai_strategic_stance_manager_clear_all_promotions_between_factions(faction2, faction1);
	cm:cai_strategic_stance_manager_clear_all_blocking_between_factions(faction2, faction1);
	cm:cai_strategic_stance_manager_promote_specified_stance_towards_target_faction(faction1, faction2, "CAI_STRATEGIC_STANCE_BITTER_ENEMIES");
	cm:cai_strategic_stance_manager_block_all_stances_but_that_specified_towards_target_faction(faction1, faction2, "CAI_STRATEGIC_STANCE_BITTER_ENEMIES"); 
	cm:cai_strategic_stance_manager_promote_specified_stance_towards_target_faction(faction2, faction1, "CAI_STRATEGIC_STANCE_BITTER_ENEMIES");
	cm:cai_strategic_stance_manager_block_all_stances_but_that_specified_towards_target_faction(faction2, faction1, "CAI_STRATEGIC_STANCE_BITTER_ENEMIES"); 
end

------------------------
-- SetFactionsNeutral --
------------------------

-- Clears any CAI strategic stance settings between the two specified factions

function SetFactionsNeutral(faction1, faction2)
	cm:cai_strategic_stance_manager_clear_all_promotions_between_factions(faction1, faction2);
	cm:cai_strategic_stance_manager_clear_all_blocking_between_factions(faction1, faction2);
	cm:cai_strategic_stance_manager_clear_all_promotions_between_factions(faction2, faction1);
	cm:cai_strategic_stance_manager_clear_all_blocking_between_factions(faction2, faction1);
end

-------------------------
-- SetFactionsFriendly --
-------------------------

-- Sets the CAI strategic stances between two factions to be friendly. Also clears previous promoted/blocked stances.

function SetFactionsFriendly(faction1, faction2)
	cm:cai_strategic_stance_manager_clear_all_promotions_between_factions(faction1, faction2);
	cm:cai_strategic_stance_manager_clear_all_blocking_between_factions(faction1, faction2);
	cm:cai_strategic_stance_manager_clear_all_promotions_between_factions(faction2, faction1);
	cm:cai_strategic_stance_manager_clear_all_blocking_between_factions(faction2, faction1);
	cm:cai_strategic_stance_manager_promote_specified_stance_towards_target_faction(faction1, faction2, "CAI_STRATEGIC_STANCE_BEST_FRIENDS");
	cm:cai_strategic_stance_manager_block_all_stances_but_that_specified_towards_target_faction(faction1, faction2, "CAI_STRATEGIC_STANCE_BEST_FRIENDS"); 
	cm:cai_strategic_stance_manager_promote_specified_stance_towards_target_faction(faction2, faction1, "CAI_STRATEGIC_STANCE_BEST_FRIENDS");
	cm:cai_strategic_stance_manager_block_all_stances_but_that_specified_towards_target_faction(faction2, faction1, "CAI_STRATEGIC_STANCE_BEST_FRIENDS");
end

------------------------------------------------
---------------- Saving/Loading ----------------
------------------------------------------------

cm:register_loading_game_callback(
	function(context)
		FACTION_TURN = cm:load_value("FACTION_TURN", "nil", context);
		FACTIONS_TO_RELIGIONS = LoadKeyPairTable(context, "FACTIONS_TO_RELIGIONS");
		REGIONS_RAZED = LoadTable(context, "REGIONS_RAZED");
		SACKED_SETTLEMENTS = LoadTable(context, "SACKED_SETTLEMENTS");
		SACKED_SETTLEMENTS2 = LoadTable(context, "SACKED_SETTLEMENTS2");
		SACKED_SETTLEMENTS_TOTAL = LoadKeyPairTables(context, "SACKED_SETTLEMENTS_TOTAL");

		local transfer_string = cm:load_value("REGION_TO_TRANSFER", "", context);

		REGION_TO_TRANSFER = nil;

		if transfer_string ~= "" then
			local transfer = SplitString(transfer_string, ",");

			REGION_TO_TRANSFER = {transfer[1], transfer[2]};
		end

		MP_ROUND_CHECKS = LoadKeyPairTableNumbers(context, "MP_ROUND_CHECKS");

		local last_age_check_turn = cm:load_value("LAST_AGE_CHECK_TURN", -1, context);

		if MP_ROUND_CHECKS["faction_leader_age"] == nil and last_age_check_turn >= 0 then
			MP_ROUND_CHECKS["faction_leader_age"] = last_age_check_turn;
		end

		TEMP_IMMORTAL_CHARACTERS = LoadTableNumbers(context, "TEMP_IMMORTAL_CHARACTERS");

		local immortality_string = cm:load_value("PENDING_IMMORTALITY_CLEAR", "", context);

		if immortality_string ~= "" then
			local cqis = SplitString(immortality_string, ",");

			for i = 1, #cqis do
				local cqi = tonumber(cqis[i]);

				if cqi and not HasValue(TEMP_IMMORTAL_CHARACTERS, cqi) then
					table.insert(TEMP_IMMORTAL_CHARACTERS, cqi);
				end
			end
		end
	end
);

cm:register_saving_game_callback(
	function(context)
		cm:save_value("FACTION_TURN", FACTION_TURN, context);
		SaveKeyPairTable(context, FACTIONS_TO_RELIGIONS, "FACTIONS_TO_RELIGIONS");
		SaveTable(context, REGIONS_RAZED, "REGIONS_RAZED");
		SaveTable(context, SACKED_SETTLEMENTS, "SACKED_SETTLEMENTS");
		SaveTable(context, SACKED_SETTLEMENTS2, "SACKED_SETTLEMENTS2");
		SaveKeyPairTables(context, SACKED_SETTLEMENTS_TOTAL, "SACKED_SETTLEMENTS_TOTAL");

		local transfer_string = "";

		if REGION_TO_TRANSFER then
			transfer_string = REGION_TO_TRANSFER[1]..","..REGION_TO_TRANSFER[2]..",";
		end

		cm:save_value("REGION_TO_TRANSFER", transfer_string, context);
		SaveTable(context, TEMP_IMMORTAL_CHARACTERS, "TEMP_IMMORTAL_CHARACTERS");
		SaveKeyPairTable(context, MP_ROUND_CHECKS, "MP_ROUND_CHECKS");
	end
);

------------------------------------------------
---------------- Table Stuff ----------------
------------------------------------------------

function SaveTable(context, tab, savename)
	local savestring = "";
	
	for i = 1, #tab do
		savestring = savestring..tab[i]..",";
	end
		
	cm:save_value(savename, savestring, context);
end

function LoadTable(context, savename)
	local savestring = cm:load_value(savename, "", context);
	local tab = {};
	
	if savestring ~= "" then
		local first_split = SplitString(savestring, ",");
		for i = 1, #first_split do
			table.insert(tab, first_split[i]);
		end
	end

	return tab;
end

function LoadTableNumbers(context, savename)
	local savestring = cm:load_value(savename, "", context);
	local tab = {};
	
	if savestring ~= "" then
		local first_split = SplitString(savestring, ",");
		for i = 1, #first_split do
			table.insert(tab, tonumber(first_split[i]));
		end
	end

	return tab;
end

function SaveKeyPairTable(context, tab, savename)
	local savestring = "";
	
	for key,value in pairs(tab) do
		savestring = savestring..key..","..value..",;";
	end

	cm:save_value(savename, savestring, context);
end

function SaveBooleanPairTable(context, tab, savename)
	local savestring = "";
	
	for key,value in pairs(tab) do
		savestring = savestring..key..","..tostring(value)..",;";
	end

	cm:save_value(savename, savestring, context);
end

function SaveKeyPairTables(context, tab, savename)
	local savestring = "";
	
	for key, value in pairs(tab) do
		savestring = savestring..key..",";

		for i = 1, #value do
			savestring = savestring..value[i]..",";
		end

		savestring = savestring..";";
	end

	cm:save_value(savename, savestring, context);
end

function LoadKeyPairTable(context, savename)
	local savestring = cm:load_value(savename, "", context);
	local tab = {};
	
	if savestring ~= "" then
		local first_split = SplitString(savestring, ";");
		
		for i = 1, #first_split do
			local second_split = SplitString(first_split[i], ",");

			tab[second_split[1]] = second_split[2];
		end
	end

	return tab;
end

function LoadKeyPairTableNumbers(context, savename)
	local savestring = cm:load_value(savename, "", context);
	local tab = {};
	
	if savestring ~= "" then
		local first_split = SplitString(savestring, ";");

		for i = 1, #first_split do
			local second_split = SplitString(first_split[i], ",");

			tab[second_split[1]] = tonumber(second_split[2]);
		end
	end

	return tab;
end

function LoadBooleanPairTable(context, savename)
	local savestring = cm:load_value(savename, "", context);
	local tab = {};
	
	if savestring ~= "" then
		local first_split = SplitString(savestring, ";");
		
		for i = 1, #first_split do
			local second_split = SplitString(first_split[i], ",");

			if second_split[2] == "true" then
				tab[second_split[1]] = true;
			else
				tab[second_split[1]] = false;				
			end
		end
	end

	return tab;
end

function LoadKeyPairTables(context, savename)
	local savestring = cm:load_value(savename, "", context);
	local tab = {};
	
	if savestring ~= "" then
		local first_split = SplitString(savestring, ";");

		for i = 1, #first_split do
			local tab2 = {};
			local second_split = SplitString(first_split[i], ",");

			if #second_split > 1 then
				for j = 2, #second_split do
					table.insert(tab2, second_split[j]);
				end
			end

			if #tab2 > 0 then
				tab[second_split[1]] = DeepCopy(tab2);
			end
		end
	end

	return tab;
end

function SplitString(str, delim)
  local res = {}
  local pattern = string.format("([^%s]+)%s()", delim, delim)
  local pos = 1
  while true do
    local line, nextpos = str:match(pattern, pos)
    if not line then break end
    table.insert(res, line)
    pos = nextpos
  end
  return res
end

function HasValue(tab, val)
	if tab  then
		for index, value in ipairs(tab) do
			if value == val then
				return true;
			end
		end
	end

	return false;
end

function DeepCopy(tab)
	local tab_type = type(tab);
	local copy;

	if tab_type == 'table' then
		copy = {};

		for tab_key, tab_value in next, tab, nil do
			copy[DeepCopy(tab_key)] = DeepCopy(tab_value);
		end

		setmetatable(copy, DeepCopy(getmetatable(tab)));
	else
		copy = tab;
	end

	return copy;
end
