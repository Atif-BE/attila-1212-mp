-----------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------
--
-- 	MEDIEVAL KINGDOMS 1212 - IRONMAN: ACHIEVEMENTS
-- 	By: DETrooper
--
-----------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------

require("ironman/ironman_achievements_ui");

ACHIEVEMENTS = {};
ACHIEVEMENT_KEY_LIST = {
	"achievement_all_the_worlds_a_stage",
	"achievement_an_early_union",
	"achievement_basileia_rhomaion",
	"achievement_crusader_king",
	"achievement_dont_mind_if_i_do",
	"achievement_ibadi",
	"achievement_its_only_human_to_sin",
	"achievement_king_of_kings",
	"achievement_kingdom_of_david",
	"achievement_megalopolis",
	"achievement_north_sea_empire",
	"achievement_pays_cathare",
	"achievement_prester_john",
	"achievement_renovatio_imperii",
	"achievement_rise_of_the_republic",
	"achievement_sorry_we_forgot_something",
	"achievement_survivor",
	"achievement_the_caliphate_strikes_back",
	"achievement_the_lion_of_the_north",
	"achievement_the_price_revolution",
	"achievement_the_re-reconquista",
	"achievement_the_spice_must_flow",
	"achievement_there_can_only_be_one",
	"achievement_torah_torah_torah",
	"achievement_tri_moreta",
	"achievement_world_conquest"
};

function Add_Ironman_Achievement_Listeners()
	if IRONMAN_ENABLED then
		cm:add_listener(
			"FactionTurnStart_Achievement_Check",
			"FactionTurnStart",
			true,
			function(context) FactionTurnStart_Achievement_Check(context) end,
			true
		);
	end

	if util.fileExists("MK1212_achievements") ~= true then
		dev.writeAchievements("MK1212_achievements", ACHIEVEMENT_KEY_LIST);
	end

	local achievement_list = dev.readAchievements("MK1212_achievements");

	if achievement_list == nil then
		dev.writeAchievements("MK1212_achievements", ACHIEVEMENT_KEY_LIST);

		achievement_list = dev.readAchievements("MK1212_achievements");
	end

	for i = 1, #ACHIEVEMENT_KEY_LIST do
		local achievement_key = ACHIEVEMENT_KEY_LIST[i];

		ACHIEVEMENTS[achievement_key] = require("ironman/achievements/"..achievement_key);

		if achievement_list[achievement_key] then
			if achievement_list[achievement_key][1] == "1" then
				ACHIEVEMENTS[achievement_key].unlocked = true;
			else
				ACHIEVEMENTS[achievement_key].unlocked = false;
			end

			ACHIEVEMENTS[achievement_key].unlocktime = achievement_list[achievement_key][2];
		else
			-- Achievement not found in file!
			ACHIEVEMENTS[achievement_key].unlocked = false;
			dev.changeAchievement("MK1212_achievements", achievement_key, "0", "n.d.");
		end
	end

	Add_Ironman_Achievement_UI_Listeners();
end

-- Null-safe engine lookups for the checks below. A key the map doesn't have, or a region with no owner, counts as "not owned" instead
-- of raising a Lua error (calling a method of a null interface is an error, and it used to end the whole turn's check).
local function Achievement_Region(region_key)
	local region = cm:model():world():region_manager():region_by_key(region_key);

	if not region or region:is_null_interface() then
		return nil;
	end

	return region;
end

local function Achievement_Region_Owner_Name(region)
	local owner = region:owning_faction();

	if not owner or owner:is_null_interface() then
		return nil;
	end

	return owner:name();
end

local function Achievement_Owns_Regions(faction_name, region_list)
	for i = 1, #region_list do
		local region = Achievement_Region(region_list[i]);

		if not region or Achievement_Region_Owner_Name(region) ~= faction_name then
			return false;
		end
	end

	return true;
end

local function Achievement_Faction_Alive(faction_name)
	local faction = cm:model():world():faction_by_key(faction_name);

	if not faction or faction:is_null_interface() then
		return false;
	end

	return faction:has_home_region() or faction:military_force_list():num_items() > 0;
end

-- "Research all technologies": every technology of one tree's last row (MAX_TECHS holds each tree's last civil and military technology).
-- The old loop let the next tree overwrite the result, so only factions of the last tree in the list (western) could ever qualify.
local function Achievement_Has_All_Technologies(faction)
	for i = 1, #MAX_TECHS do
		local has_tree = true;

		for j = 1, #MAX_TECHS[i] do
			if faction:has_technology(MAX_TECHS[i][j]) ~= true then
				has_tree = false;
				break;
			end
		end

		if has_tree then
			return true;
		end
	end

	return false;
end

-- Whether one automatic achievement's conditions hold for this faction. The faction and religion are checked first, so the region,
-- building and technology checks only run for a faction that can earn the achievement.
function Achievement_Conditions_Met(achievement, faction)
	local faction_name = faction:name();

	if achievement.requiredfactions and not HasValue(achievement.requiredfactions, faction_name) then
		return false;
	end

	if achievement.requiredreligions and not HasValue(achievement.requiredreligions, faction:state_religion()) then
		return false;
	end

	if achievement.requiredbuildings then
		if achievement.requirednumbuildings then
			local faction_region_list = faction:region_list();
			local num_buildings = 0;

			for i = 0, faction_region_list:num_items() - 1 do
				local buildings_list = faction_region_list:item_at(i):garrison_residence():buildings();

				for j = 0, buildings_list:num_items() - 1 do
					if HasValue(achievement.requiredbuildings, buildings_list:item_at(j):name()) then
						num_buildings = num_buildings + 1;
					end
				end
			end

			if num_buildings < achievement.requirednumbuildings then
				return false;
			end
		elseif achievement.requiredregionsforbuildings then
			for i = 1, #achievement.requiredregionsforbuildings do
				local region = Achievement_Region(achievement.requiredregionsforbuildings[i]);
				local found = false;

				if region and Achievement_Region_Owner_Name(region) == faction_name then
					local buildings_list = region:garrison_residence():buildings();

					for j = 0, buildings_list:num_items() - 1 do
						if HasValue(achievement.requiredbuildings, buildings_list:item_at(j):name()) then
							found = true;
							break;
						end
					end
				end

				if not found then
					return false;
				end
			end
		end
	end

	if achievement.requiredtechnologies then
		if achievement.requiredtechnologies == "all" then
			if not Achievement_Has_All_Technologies(faction) then
				return false;
			end
		else
			for i = 1, #achievement.requiredtechnologies do
				if faction:has_technology(achievement.requiredtechnologies[i]) ~= true then
					return false;
				end
			end
		end
	end

	if achievement.requiredregions and not Achievement_Owns_Regions(faction_name, achievement.requiredregions) then
		return false;
	end

	if achievement.sacksettlements then
		for i = 1, #achievement.sacksettlements do
			if not HasValue(SACKED_SETTLEMENTS_TOTAL[faction_name], achievement.sacksettlements[i]) then
				return false;
			end
		end
	end

	if achievement.requireddeadfactions then
		for i = 1, #achievement.requireddeadfactions do
			local required_dead_faction_name = achievement.requireddeadfactions[i];

			if required_dead_faction_name ~= faction_name and Achievement_Faction_Alive(required_dead_faction_name) then
				return false;
			end
		end
	end

	if achievement.requiredvassals then
		local vassals = FACTIONS_TO_FACTIONS_VASSALIZED[faction_name];

		if not vassals then
			return false;
		end

		for i = 1, #achievement.requiredvassals do
			if not HasValue(vassals, achievement.requiredvassals[i]) then
				return false;
			end
		end
	end

	return true;
end

function FactionTurnStart_Achievement_Check(context)
	local faction = context:faction();

	if faction:is_human() and cm:is_multiplayer() == false then
		for i = 1, #ACHIEVEMENT_KEY_LIST do
			local achievement_key = ACHIEVEMENT_KEY_LIST[i];
			local achievement = ACHIEVEMENTS[achievement_key];

			-- Some achievements are manually triggered, such as when a decision is made, so we should disqualify them from automatically triggering.
			if achievement and achievement.unlocked ~= true and achievement.manual ~= true then
				-- Each achievement is checked on its own: an error in one no longer skips every achievement after it in the list.
				local ok, met = pcall(Achievement_Conditions_Met, achievement, faction);

				if ok and met == true then
					Unlock_Achievement(achievement_key, faction:name());
				end
			end
		end
	end
end

function Check_Achievement_Unlocked(achievement_key)
	return ACHIEVEMENTS[achievement_key].unlocked;
end

-- Unlocks an achievement for the player. Only in an Ironman single-player campaign. When faction_name is given (the realm that did the
-- deed), that realm must be the player's: an AI realm forming an empire, holding a huge city or the spice ports unlocks nothing.
function Unlock_Achievement(achievement_key, faction_name)
	if not IRONMAN_ENABLED or cm:is_multiplayer() then
		return;
	end

	if faction_name then
		local faction = cm:model():world():faction_by_key(faction_name);

		if not faction or faction:is_null_interface() or not faction:is_human() then
			return;
		end
	end

	if ACHIEVEMENTS[achievement_key] then
		if ACHIEVEMENTS[achievement_key].unlocked ~= true then
			local unlock_time = os.date("%c");

			if not util.fileExists("MK1212_achievements") then
				dev.writeAchievements("MK1212_achievements", ACHIEVEMENT_KEY_LIST);
			end

			dev.changeAchievement("MK1212_achievements", achievement_key, 1, unlock_time);

			ACHIEVEMENTS[achievement_key].unlocked = true;
			ACHIEVEMENTS[achievement_key].unlocktime = unlock_time;

			Display_Achievement_Unlocked_UI(achievement_key);
		end
	end
end
