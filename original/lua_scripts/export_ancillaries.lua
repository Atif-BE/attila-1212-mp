--[[
Automatically generated via export from C:/Users/Stelios.Avramidis\DaVE_local\branches/attila/slavs/rome2/raw_data/db
Edit manually at your own risk
--]]

module(..., package.seeall)

events = get_events()
-- Ancillary Declarations

--[[ att_bel_companion_ostrogoth_latin_tutor ]]--

function att_bel_companion_ostrogoth_latin_tutor_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():faction():name() == "bel_fact_ostrogothi" and context:character():faction():has_technology("bel_other_civil_local_nobility") and context:character():model():campaign_name("bel_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_bel_companion_ostrogoth_latin_tutor_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_bel_companion_ostrogoth_latin_tutor", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_bel_companion_ostrogoth_roman_admin ]]--

function att_bel_companion_ostrogoth_roman_admin_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():faction():name() == "bel_fact_ostrogothi" and context:character():faction():has_technology("bel_other_civil_tolls_and_customs") and context:character():model():campaign_name("bel_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_bel_companion_ostrogoth_roman_admin_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_bel_companion_ostrogoth_roman_admin", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_bel_companion_roman_chief_of_staff ]]--

function att_bel_companion_roman_chief_of_staff_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():faction():name() == "bel_fact_byzantine_expedition" and context:character():faction():has_technology("bel_roman_civil_hereditary_offices") and context:character():model():campaign_name("bel_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_bel_companion_roman_chief_of_staff_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_bel_companion_roman_chief_of_staff", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_bel_companion_roman_guards_hq ]]--

function att_bel_companion_roman_guards_hq_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():faction():name() == "bel_fact_byzantine_expedition" and context:character():faction():has_technology("bel_roman_military_order_and_discipline") and context:character():model():campaign_name("bel_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_bel_companion_roman_guards_hq_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_bel_companion_roman_guards_hq", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_bel_companion_roman_herul_cavalry_captain ]]--

function att_bel_companion_roman_herul_cavalry_captain_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():faction():name() == "bel_fact_byzantine_expedition" and context:character():faction():has_technology("bel_roman_military_federate_forces") and context:character():model():campaign_name("bel_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_bel_companion_roman_herul_cavalry_captain_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_bel_companion_roman_herul_cavalry_captain", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_bel_companion_roman_hunnic_cavalry_captain ]]--

function att_bel_companion_roman_hunnic_cavalry_captain_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():faction():name() == "bel_fact_byzantine_expedition" and context:character():faction():has_technology("bel_roman_military_eastern_heavy_cavalry_tactics") and context:character():model():campaign_name("bel_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_bel_companion_roman_hunnic_cavalry_captain_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_bel_companion_roman_hunnic_cavalry_captain", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_bel_companion_roman_moorish_guide ]]--

function att_bel_companion_roman_moorish_guide_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():faction():name() == "bel_fact_byzantine_expedition" and context:character():faction():has_technology("bel_roman_civil_local_support") and context:character():model():campaign_name("bel_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_bel_companion_roman_moorish_guide_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_bel_companion_roman_moorish_guide", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_bel_companion_roman_policeman ]]--

function att_bel_companion_roman_policeman_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():faction():name() == "bel_fact_byzantine_expedition" and context:character():faction():has_technology("bel_roman_civil_revived_roman_law") and context:character():model():campaign_name("bel_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_bel_companion_roman_policeman_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_bel_companion_roman_policeman", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_bel_companion_roman_quartermaster ]]--

function att_bel_companion_roman_quartermaster_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():faction():name() == "bel_fact_byzantine_expedition" and (context:character():faction():has_technology("bel_roman_military_military_provisions") or context:character():faction():has_technology("bel_roman_military_emergency_supplies")) and context:character():model():campaign_name("bel_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_bel_companion_roman_quartermaster_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_bel_companion_roman_quartermaster", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_bel_companion_roman_second_in_command ]]--

function att_bel_companion_roman_second_in_command_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():faction():name() == "bel_fact_byzantine_expedition" and context:character():faction():has_technology("bel_roman_military_order_and_discipline") and context:character():model():campaign_name("bel_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_bel_companion_roman_second_in_command_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_bel_companion_roman_second_in_command", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_bel_companion_roman_traitor_barbarian ]]--

function att_bel_companion_roman_traitor_barbarian_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general_with_army(context:character()) and context:character():faction():name() == "bel_fact_byzantine_expedition" and context:character():won_battle() and (context:pending_battle():defender():faction():subculture() == "att_sub_cult_barbarian_germanic_north" or context:pending_battle():defender():faction():subculture() == "att_sub_cult_barbarian_germanic_west") and context:character():model():campaign_name("bel_attila"))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_bel_companion_roman_traitor_barbarian_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_civilised_companion_traitor_barbarian", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_bel_companion_roman_traitor_german ]]--

function att_bel_companion_roman_traitor_german_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general_with_army(context:character()) and context:character():faction():name() == "bel_fact_byzantine_expedition" and context:character():won_battle() and (context:pending_battle():defender():faction():subculture() == "att_sub_cult_barbarian_germanic_north" or context:pending_battle():defender():faction():subculture() == "att_sub_cult_barbarian_germanic_west") and context:character():model():campaign_name("bel_attila"))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_bel_companion_roman_traitor_german_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_civilised_companion_traitor_german", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_bel_companion_roman_watchman ]]--

function att_bel_companion_roman_watchman_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():faction():name() == "bel_fact_byzantine_expedition" and context:character():faction():has_technology("bel_roman_military_improved_garrisoning") and context:character():model():campaign_name("bel_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_bel_companion_roman_watchman_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_bel_companion_roman_watchman", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_bel_companion_vandal_arian_priest ]]--

function att_bel_companion_vandal_arian_priest_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():faction():name() == "bel_fact_vandali" and context:character():faction():has_technology("bel_other_civil_kings_court") and context:character():model():campaign_name("bel_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_bel_companion_vandal_arian_priest_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_bel_companion_vandal_arian_priest", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_bel_companion_vandal_pirate_captain ]]--

function att_bel_companion_vandal_pirate_captain_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():faction():name() == "bel_fact_vandali" and (context:character():faction():has_technology("bel_other_military_improved_incendiary_warfare") or context:character():faction():has_technology("bel_roman_civil_gloria_romanorium")) and context:character():model():campaign_name("bel_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_bel_companion_vandal_pirate_captain_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_bel_companion_vandal_pirate_captain", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_bel_item_roman_barbarian_breeches ]]--

function att_bel_item_roman_barbarian_breeches_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general_with_army(context:character()) and context:character():faction():name() == "bel_fact_byzantine_expedition" and context:character():won_battle() and (context:pending_battle():defender():faction():subculture() == "att_sub_cult_barbarian_germanic_north" or context:pending_battle():defender():faction():subculture() == "att_sub_cult_barbarian_germanic_west") and context:character():model():campaign_name("bel_attila"))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_bel_item_roman_barbarian_breeches_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_roman_item_barbarian_breeches", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_bel_item_roman_barbarian_cloak ]]--

function att_bel_item_roman_barbarian_cloak_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general_with_army(context:character()) and context:character():faction():name() == "bel_fact_byzantine_expedition" and context:character():won_battle() and (context:pending_battle():defender():faction():subculture() == "att_sub_cult_barbarian_germanic_north" or context:pending_battle():defender():faction():subculture() == "att_sub_cult_barbarian_germanic_west") and context:character():model():campaign_name("bel_attila"))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_bel_item_roman_barbarian_cloak_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_roman_item_barbarian_cloak", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_bel_item_roman_barbarian_cloak_hooded ]]--

function att_bel_item_roman_barbarian_cloak_hooded_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general_with_army(context:character()) and context:character():faction():name() == "bel_fact_byzantine_expedition" and context:character():won_battle() and (context:pending_battle():defender():faction():subculture() == "att_sub_cult_barbarian_germanic_north" or context:pending_battle():defender():faction():subculture() == "att_sub_cult_barbarian_germanic_west") and context:character():model():campaign_name("bel_attila"))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_bel_item_roman_barbarian_cloak_hooded_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_roman_item_barbarian_cloak_hooded", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_bel_item_roman_practice_posts ]]--

function att_bel_item_roman_practice_posts_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():faction():name() == "bel_fact_byzantine_expedition" and context:character():faction():has_technology("bel_roman_military_militarised_society") and context:character():model():campaign_name("bel_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_bel_item_roman_practice_posts_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_bel_item_roman_practice_posts", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_bel_item_roman_soldiers_cloak ]]--

function att_bel_item_roman_soldiers_cloak_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():faction():name() == "bel_fact_byzantine_expedition" and context:character():faction():has_technology("bel_roman_military_military_provisions") and context:character():model():campaign_name("bel_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_bel_item_roman_soldiers_cloak_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_bel_item_roman_soldiers_cloak", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_companion_ambassador ]]--

function att_cel_anc_barbarian_companion_ambassador_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and ((context:character():faction():subculture() == "att_sub_cult_barbarian_celtic" or context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_west") and not context:faction():model():campaign_name("pro_attila"))
end 

events.DiplomacyNegotiationStarted[#events.DiplomacyNegotiationStarted+1] =
function (context)
	if att_cel_anc_barbarian_companion_ambassador_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_companion_ambassador", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_companion_astrologer ]]--

function att_cel_anc_barbarian_companion_astrologer_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and (context:character():faction():subculture() == "att_sub_cult_barbarian_celtic" or context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_west") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_cel_anc_barbarian_companion_astrologer_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_companion_astrologer", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_companion_astronomer ]]--

function att_cel_anc_barbarian_companion_astronomer_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and (context:character():faction():subculture() == "att_sub_cult_barbarian_celtic" or context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_west") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_cel_anc_barbarian_companion_astronomer_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_companion_astronomer", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_companion_bard ]]--

function att_cel_anc_barbarian_companion_bard_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general_with_army(context:character()) and context:character():faction():subculture() == "att_sub_cult_barbarian_celtic" and context:character():fought_in_battle() and context:character():won_battle() and context:character():battles_fought() <= 5 and context:character():has_region() and context:character():region():building_exists("att_bld_barbarian_civic_tavern_5_legendary_celts") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_cel_anc_barbarian_companion_bard_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_companion_bard", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_companion_bard_biographer_1 ]]--

function att_cel_anc_barbarian_companion_bard_biographer_1_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:character():faction():subculture() == "att_sub_cult_barbarian_celtic" and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_agent" or context:ability() == "hinder_army" or context:ability() == "hinder_character" or context:ability() == "passive_ability" or context:ability() == "assist_army") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_cel_anc_barbarian_companion_bard_biographer_1_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_companion_bard_biographer", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_companion_bard_biographer_2 ]]--

function att_cel_anc_barbarian_companion_bard_biographer_2_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:character():faction():subculture() == "att_sub_cult_barbarian_celtic" and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_agent" or context:ability() == "hinder_army" or context:ability() == "hinder_character" or context:ability() == "passive_ability" or context:ability() == "assist_army") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if att_cel_anc_barbarian_companion_bard_biographer_2_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_companion_bard_biographer", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_companion_bard_epic ]]--

function att_cel_anc_barbarian_companion_bard_epic_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general_with_army(context:character()) and context:character():faction():subculture() == "att_sub_cult_barbarian_celtic" and context:character():fought_in_battle() and context:character():won_battle() and context:character():battles_fought() >= 10 and context:character():has_region() and context:character():region():building_exists("att_bld_barbarian_civic_tavern_5_legendary_celts") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_cel_anc_barbarian_companion_bard_epic_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_companion_bard_epic", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_companion_childhood_friend ]]--

function att_cel_anc_barbarian_companion_childhood_friend_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():is_faction_leader() and (context:character():faction():subculture() == "att_sub_cult_barbarian_celtic" or context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_west") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterAttacksAlly[#events.CharacterAttacksAlly+1] =
function (context)
	if att_cel_anc_barbarian_companion_childhood_friend_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_companion_childhood_friend", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_companion_famous_warrior ]]--

function att_cel_anc_barbarian_companion_famous_warrior_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general_with_army(context:character()) and context:character():faction():culture() == "att_cult_barbarian" and context:character():fought_in_battle() and context:character():won_battle() and context:character():battles_fought() >= 20 and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_cel_anc_barbarian_companion_famous_warrior_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_companion_famous_warrior", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_companion_guard ]]--

function att_cel_anc_barbarian_companion_guard_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general_with_army(context:character()) and (context:character():faction():subculture() == "att_sub_cult_barbarian_celtic" or context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_west") and context:character():won_battle() and context:character():fought_in_battle() and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_cel_anc_barbarian_companion_guard_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_companion_guard", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_companion_harpist ]]--

function att_cel_anc_barbarian_companion_harpist_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general_with_army(context:character()) and context:character():faction():name() == "att_fact_ebdani" and not context:character():won_battle() and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_cel_anc_barbarian_companion_harpist_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_companion_harpist", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_companion_harpist_epic ]]--

function att_cel_anc_barbarian_companion_harpist_epic_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general_with_army(context:character()) and context:character():faction():name() == "att_fact_ebdani" and context:character():won_battle() and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_cel_anc_barbarian_companion_harpist_epic_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_companion_harpist_epic", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_companion_hero_celt ]]--

function att_cel_anc_barbarian_companion_hero_celt_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general_with_army(context:character()) and context:character():faction():subculture() == "att_sub_cult_barbarian_celtic" and context:character():won_battle() and context:character():fought_in_battle() and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_cel_anc_barbarian_companion_hero_celt_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_companion_hero_celt", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_companion_hero_gian ]]--

function att_cel_anc_barbarian_companion_hero_gian_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general_with_army(context:character()) and context:character():won_battle() and context:character():fought_in_battle() and (context:character():faction():subculture() == "att_sub_cult_barbarian_celtic" or context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_north" or context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_west") and context:character():model():turn_number() >= 45 and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_cel_anc_barbarian_companion_hero_gian_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_companion_hero_gian", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_companion_hero_old ]]--

function att_cel_anc_barbarian_companion_hero_old_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general_with_army(context:character()) and (context:character():faction():name() == "att_fact_picti" or context:character():faction():name() == "att_fact_votadini") and context:character():model():turn_number() >= 15 and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_cel_anc_barbarian_companion_hero_old_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_companion_hero_old", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_companion_hero_pict_1 ]]--

function att_cel_anc_barbarian_companion_hero_pict_1_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general_with_army(context:character()) and context:character():faction():subculture() == "att_sub_cult_barbarian_celtic" and not context:character():faction():name() == "att_fact_picti" and context:character():model():turn_number() >= 10 and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_cel_anc_barbarian_companion_hero_pict_1_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_companion_hero_pict_1", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_companion_hero_pict_2 ]]--

function att_cel_anc_barbarian_companion_hero_pict_2_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general_with_army(context:character()) and context:character():faction():subculture() == "att_sub_cult_barbarian_celtic" and not context:character():faction():name() == "att_fact_picti" and context:character():model():turn_number() >= 30 and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_cel_anc_barbarian_companion_hero_pict_2_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_companion_hero_pict_2", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_companion_historian ]]--

function att_cel_anc_barbarian_companion_historian_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general_with_army(context:character()) and context:character():faction():culture() == "att_cult_barbarian" and context:character():faction():has_technology("att_barbarian_civil_diversified_production_initiative") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_cel_anc_barbarian_companion_historian_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_companion_historian", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_companion_jeweller ]]--

function att_cel_anc_barbarian_companion_jeweller_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():faction():subculture() == "att_sub_cult_barbarian_celtic" and context:character():faction():has_technology("att_barbarian_civil_craft_specialisation") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_cel_anc_barbarian_companion_jeweller_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_companion_jeweller", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_companion_menhir_carver ]]--

function att_cel_anc_barbarian_companion_menhir_carver_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():subculture() == "att_sub_cult_barbarian_celtic" and context:character():has_region() and (context:character():region():name() == "att_reg_caledonia_et_hibernia_eblana" or context:character():region():name() == "att_reg_caledonia_et_hibernia_eildon" or context:character():region():name() == "att_reg_caledonia_et_hibernia_tuesis") and (context:character():region():building_exists("att_bld_religion_celtic_major_2") or context:character():region():building_exists("att_bld_religion_celtic_major_3")) and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_cel_anc_barbarian_companion_menhir_carver_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_companion_menhir_carver", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_companion_metalworker ]]--

function att_cel_anc_barbarian_companion_metalworker_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():faction():culture() == "att_cult_barbarian" and context:character():faction():has_technology("att_barbarian_military_standardised_military_equipment") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_cel_anc_barbarian_companion_metalworker_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_companion_metalworker", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_companion_midwife ]]--

function att_cel_anc_barbarian_companion_midwife_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():faction():culture() == "att_cult_barbarian" and context:character():faction():has_technology("att_barbarian_civil_distribution_of_precious_gifts") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_cel_anc_barbarian_companion_midwife_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_companion_midwife", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_companion_playwright_1 ]]--

function att_cel_anc_barbarian_companion_playwright_1_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("dignitary") and context:character():faction():culture() == "att_cult_barbarian" and context:character():faction():has_technology("att_barbarian_civil_royal_judgement") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_cel_anc_barbarian_companion_playwright_1_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_companion_playwright_1", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_companion_playwright_2 ]]--

function att_cel_anc_barbarian_companion_playwright_2_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("dignitary") and context:character():faction():culture() == "att_cult_barbarian" and context:character():faction():has_technology("att_barbarian_civil_royal_judgement") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_cel_anc_barbarian_companion_playwright_2_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_companion_playwright_2", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_companion_poet ]]--

function att_cel_anc_barbarian_companion_poet_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("dignitary") and context:character():faction():culture() == "att_cult_barbarian" and context:character():faction():has_technology("att_barbarian_civil_royal_judgement") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_cel_anc_barbarian_companion_poet_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_companion_poet", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_companion_priest_belenus ]]--

function att_cel_anc_barbarian_companion_priest_belenus_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():subculture() == "att_sub_cult_barbarian_celtic" and context:character():has_region() and (context:character():region():name() == "att_reg_caledonia_et_hibernia_eblana" or context:character():region():name() == "att_reg_caledonia_et_hibernia_eildon" or context:character():region():name() == "att_reg_caledonia_et_hibernia_tuesis") and context:character():region():building_exists("att_bld_religion_celtic_major_5") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_cel_anc_barbarian_companion_priest_belenus_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_companion_priest_belenus", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_companion_priest_camulos ]]--

function att_cel_anc_barbarian_companion_priest_camulos_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():subculture() == "att_sub_cult_barbarian_celtic" and context:character():has_region() and (context:character():region():name() == "att_reg_caledonia_et_hibernia_eblana" or context:character():region():name() == "att_reg_caledonia_et_hibernia_eildon" or context:character():region():name() == "att_reg_caledonia_et_hibernia_tuesis") and context:character():region():building_exists("att_bld_religion_celtic_major_4") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_cel_anc_barbarian_companion_priest_camulos_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_companion_priest_camulos", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_companion_priest_taranis ]]--

function att_cel_anc_barbarian_companion_priest_taranis_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():subculture() == "att_sub_cult_barbarian_celtic" and context:character():has_region() and (context:character():region():name() == "att_reg_caledonia_et_hibernia_eblana" or context:character():region():name() == "att_reg_caledonia_et_hibernia_eildon" or context:character():region():name() == "att_reg_caledonia_et_hibernia_tuesis") and (context:character():region():building_exists("att_bld_religion_celtic_major_2") or context:character():region():building_exists("att_bld_religion_celtic_major_3")) and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_cel_anc_barbarian_companion_priest_taranis_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_companion_priest_taranis", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_companion_road_builder ]]--

function att_cel_anc_barbarian_companion_road_builder_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():subculture() == "att_sub_cult_barbarian_celtic" and context:character():faction():has_technology("att_barbarian_civil_diversified_production_initiative") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_cel_anc_barbarian_companion_road_builder_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_companion_road_builder", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_companion_scribe ]]--

function att_cel_anc_barbarian_companion_scribe_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():subculture() == "att_sub_cult_barbarian_celtic" and context:character():has_region() and (context:character():region():name() == "att_reg_caledonia_et_hibernia_eblana" or context:character():region():name() == "att_reg_caledonia_et_hibernia_eildon" or context:character():region():name() == "att_reg_caledonia_et_hibernia_tuesis") and context:character():region():building_exists("att_bld_religion_celtic_major_4") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_cel_anc_barbarian_companion_scribe_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_companion_scribe", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_companion_shaman ]]--

function att_cel_anc_barbarian_companion_shaman_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("dignitary") and context:character():faction():subculture() == "att_sub_cult_barbarian_celtic" and context:character():faction():has_technology("att_barbarian_civil_organised_foreign_policy") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_cel_anc_barbarian_companion_shaman_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_companion_shaman", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_companion_storyteller ]]--

function att_cel_anc_barbarian_companion_storyteller_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():subculture() == "att_sub_cult_barbarian_celtic" and context:character():has_region() and (context:character():region():name() == "att_reg_caledonia_et_hibernia_eblana" or context:character():region():name() == "att_reg_caledonia_et_hibernia_eildon" or context:character():region():name() == "att_reg_caledonia_et_hibernia_tuesis") and context:character():region():building_exists("att_bld_barbarian_civic_tavern_3") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_cel_anc_barbarian_companion_storyteller_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_companion_storyteller", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_companion_swordbearer ]]--

function att_cel_anc_barbarian_companion_swordbearer_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general_with_army(context:character()) and context:character():faction():culture() == "att_cult_barbarian" and context:character():fought_in_battle() and context:character():won_battle() and context:character():battles_fought() >= 10 and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_cel_anc_barbarian_companion_swordbearer_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_companion_swordbearer", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_companion_thinker ]]--

function att_cel_anc_barbarian_companion_thinker_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():subculture() == "att_sub_cult_barbarian_celtic" and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_cel_anc_barbarian_companion_thinker_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_companion_thinker", 20,  context)
		end
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_companion_thinker", 5,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_companion_translator ]]--

function att_cel_anc_barbarian_companion_translator_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("dignitary") and context:character():faction():subculture() == "att_sub_cult_barbarian_celtic" and context:character():faction():has_technology("att_barbarian_civil_royal_judgement") and context:character():has_region() and context:character():region():building_exists("att_bld_barbarian_civic_tavern_5_legendary_celts") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_cel_anc_barbarian_companion_translator_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_companion_translator", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_companion_wheelwright ]]--

function att_cel_anc_barbarian_companion_wheelwright_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():faction():subculture() == "att_sub_cult_barbarian_celtic" and (context:character():faction():has_technology("att_barbarian_civil_diversified_production_initiative") or context:character():faction():has_technology("att_barbarian_civil_craft_specialisation")) and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_cel_anc_barbarian_companion_wheelwright_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_companion_wheelwright", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_companion_witch_doctor ]]--

function att_cel_anc_barbarian_companion_witch_doctor_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():subculture() == "att_sub_cult_barbarian_celtic" and context:character():has_region() and (context:character():region():name() == "att_reg_caledonia_et_hibernia_eblana" or context:character():region():name() == "att_reg_caledonia_et_hibernia_eildon" or context:character():region():name() == "att_reg_caledonia_et_hibernia_tuesis") and context:character():region():building_exists("att_bld_religion_celtic_minor_1") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_cel_anc_barbarian_companion_witch_doctor_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_companion_witch_doctor", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_companion_woodworker ]]--

function att_cel_anc_barbarian_companion_woodworker_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():faction():subculture() == "att_sub_cult_barbarian_celtic" and (context:character():faction():has_technology("att_barbarian_civil_diversified_production_initiative") or context:character():faction():has_technology("att_barbarian_civil_craft_specialisation")) and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_cel_anc_barbarian_companion_woodworker_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_companion_woodworker", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_item_bracelet ]]--

function att_cel_anc_barbarian_item_bracelet_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:character():faction():culture() == "att_cult_barbarian" and context:character():is_deployed() and char_in_owned_region(context:character()) and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterSkillPointAllocated[#events.CharacterSkillPointAllocated+1] =
function (context)
	if att_cel_anc_barbarian_item_bracelet_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_item_bracelet", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_item_chainmail_shirt ]]--

function att_cel_anc_barbarian_item_chainmail_shirt_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general_with_army(context:character()) and context:character():faction():culture() == "att_cult_barbarian" and (context:character():faction():has_technology("att_barbarian_military_organised_armour_production") or context:character():faction():has_technology("bel_other_military_organised_armour_production")) and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_cel_anc_barbarian_item_chainmail_shirt_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_item_chainmail_shirt", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_item_excalibur ]]--

function att_cel_anc_barbarian_item_excalibur_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general_with_army(context:character()) and context:character():faction():subculture() == "att_sub_cult_barbarian_celtic" and context:character():won_battle() and context:character():battles_won() >= 20 and context:character():has_region() and context:character():region():name() == "att_reg_britannia_superior_corinium" and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_cel_anc_barbarian_item_excalibur_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_item_excalibur", 1,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_item_fish_sauce ]]--

function att_cel_anc_barbarian_item_fish_sauce_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general_with_army(context:character()) and context:character():faction():culture() == "att_cult_barbarian" and context:character():won_battle() and (context:pending_battle():attacker():faction():subculture() == "att_fact_western_roman_empire" or context:pending_battle():defender():faction():subculture() == "att_fact_eastern_roman_empire" or context:pending_battle():defender():faction():subculture() == "bel_sub_cult_roman") and context:character():has_region() and (context:character():region():name() == "att_reg_britannia_inferior_eboracum" or context:character():region():name() == "att_reg_britannia_inferior_lindum" or context:character():region():name() == "att_reg_britannia_inferior_segontium" or context:character():region():name() == "att_reg_britannia_superior_camulodunon" or context:character():region():name() == "att_reg_britannia_superior_corinium" or context:character():region():name() == "att_reg_britannia_superior_londinium" or context:character():region():name() == "att_reg_caledonia_et_hibernia_eblana"or context:character():region():name() == "att_reg_caledonia_et_hibernia_eildon" or context:character():region():name() == "att_reg_caledonia_et_hibernia_tuesis" or context:character():region():name() == "att_reg_germania_aregelia" or context:character():region():name() == "att_reg_germania_lupfurdum" or context:character():region():name() == "att_reg_germania_uburzis") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_cel_anc_barbarian_item_fish_sauce_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_item_fish_sauce", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_item_hazel_shells ]]--

function att_cel_anc_barbarian_item_hazel_shells_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():subculture() == "att_sub_cult_barbarian_celtic" and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_cel_anc_barbarian_item_hazel_shells_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_item_hazel_shells", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_item_heart ]]--

function att_cel_anc_barbarian_item_heart_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general_with_army(context:character()) and (context:character():faction():subculture() == "att_sub_cult_barbarian_celtic" or context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_west") and context:character():won_battle() and context:character():fought_in_battle() and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterPostBattleSlaughter[#events.CharacterPostBattleSlaughter+1] =
function (context)
	if att_cel_anc_barbarian_item_heart_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_item_heart", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_item_limed_head ]]--

function att_cel_anc_barbarian_item_limed_head_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general_with_army(context:character()) and context:character():faction():subculture() == "att_sub_cult_barbarian_celtic" and context:character():won_battle() and context:character():fought_in_battle() and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterPostBattleSlaughter[#events.CharacterPostBattleSlaughter+1] =
function (context)
	if att_cel_anc_barbarian_item_limed_head_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_item_limed_head", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_item_mead ]]--

function att_cel_anc_barbarian_item_mead_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general_with_army(context:character()) and context:character():faction():culture() == "att_cult_barbarian" and context:character():won_battle() and context:character():fought_in_battle() and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterPostBattleSlaughter[#events.CharacterPostBattleSlaughter+1] =
function (context)
	if att_cel_anc_barbarian_item_mead_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_item_mead", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_item_potion_fighting ]]--

function att_cel_anc_barbarian_item_potion_fighting_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:character():faction():culture() == "att_cult_barbarian" and context:character():has_region() and (context:character():region():building_exists("att_bld_barbarian_civic_chieftain_3") or context:character():region():building_exists("att_bld_barbarian_civic_minor_chieftain_1_legendary")) and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if att_cel_anc_barbarian_item_potion_fighting_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_item_potion_fighting", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_item_potion_sleeping_1 ]]--

function att_cel_anc_barbarian_item_potion_sleeping_1_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and (context:character():faction():subculture() == "att_sub_cult_barbarian_celtic" or context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_west") and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_agent" or context:ability() == "hinder_army" or context:ability() == "hinder_character" or context:ability() == "passive_ability" or context:ability() == "assist_army") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_cel_anc_barbarian_item_potion_sleeping_1_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_item_potion_sleeping", 25,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_item_potion_sleeping_2 ]]--

function att_cel_anc_barbarian_item_potion_sleeping_2_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and (context:character():faction():subculture() == "att_sub_cult_barbarian_celtic" or context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_west") and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_agent" or context:ability() == "hinder_army" or context:ability() == "hinder_character" or context:ability() == "passive_ability" or context:ability() == "assist_army") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if att_cel_anc_barbarian_item_potion_sleeping_2_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_item_potion_sleeping", 25,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_item_solar_wheel_amulet_1 ]]--

function att_cel_anc_barbarian_item_solar_wheel_amulet_1_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:character():faction():subculture() == "att_sub_cult_barbarian_celtic" and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_agent" or context:ability() == "hinder_army" or context:ability() == "hinder_character" or context:ability() == "passive_ability" or context:ability() == "assist_army") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_cel_anc_barbarian_item_solar_wheel_amulet_1_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_item_solar_wheel_amulet", 25,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_item_solar_wheel_amulet_2 ]]--

function att_cel_anc_barbarian_item_solar_wheel_amulet_2_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:character():faction():subculture() == "att_sub_cult_barbarian_celtic" and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_agent" or context:ability() == "hinder_army" or context:ability() == "hinder_character" or context:ability() == "passive_ability" or context:ability() == "assist_army") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterGarrisonTargetAction[#events.CharacterGarrisonTargetAction+1] =
function (context)
	if att_cel_anc_barbarian_item_solar_wheel_amulet_2_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_item_solar_wheel_amulet", 25,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_item_spear_wotan ]]--

function att_cel_anc_barbarian_item_spear_wotan_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general_with_army(context:character()) and (context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_north" or context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_west") and context:character():won_battle() and context:character():fought_in_battle() and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_cel_anc_barbarian_item_spear_wotan_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_item_spear_wotan", 1,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_item_statuette_goddess_hearth ]]--

function att_cel_anc_barbarian_item_statuette_goddess_hearth_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and ((context:character():character_type("champion") or context:character():character_type("general") or context:character():character_type("spy")) and context:character():faction():name() == "att_fact_ebdani" and context:character():is_besieging() and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterTurnStart[#events.CharacterTurnStart+1] =
function (context)
	if att_cel_anc_barbarian_item_statuette_goddess_hearth_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_item_statuette_goddess_hearth", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_item_sword ]]--

function att_cel_anc_barbarian_item_sword_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general_with_army(context:character()) and context:character():faction():culture() == "att_cult_barbarian" and context:character():won_battle() and context:character():fought_in_battle() and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_cel_anc_barbarian_item_sword_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_item_sword", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_item_torc ]]--

function att_cel_anc_barbarian_item_torc_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():faction():subculture() == "att_sub_cult_barbarian_celtic" and context:character():faction():has_technology("att_barbarian_civil_craft_specialisation") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_cel_anc_barbarian_item_torc_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_item_torc", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_item_war_helmet ]]--

function att_cel_anc_barbarian_item_war_helmet_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general_with_army(context:character()) and context:character():faction():culture() == "att_cult_barbarian" and (context:character():faction():has_technology("att_barbarian_military_organised_armour_production") or context:character():faction():has_technology("bel_other_military_organised_armour_production")) and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_cel_anc_barbarian_item_war_helmet_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_item_war_helmet", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_barbarian_item_wise_salmon ]]--

function att_cel_anc_barbarian_item_wise_salmon_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():subculture() == "att_sub_cult_barbarian_celtic" and context:character():has_region() and context:character():region():name() == "att_reg_caledonia_et_hibernia_eblana" and context:character():region():building_exists("att_bld_religion_celtic_major_5") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_cel_anc_barbarian_item_wise_salmon_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_barbarian_item_wise_salmon", 1,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_civilised_companion_traitor_barbarian ]]--

function att_cel_anc_civilised_companion_traitor_barbarian_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general_with_army(context:character()) and not context:character():faction():subculture() == "att_sub_cult_barbarian_celtic" and not context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_north" and not context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_west" and context:character():won_battle() and fought_culture(context:character(), context:pending_battle(), "att_cult_barbarian") and char_rank_between(context:character(), 2, 4) and context:character():has_region() and (context:character():region():name() == "att_reg_britannia_inferior_eboracum" or context:character():region():name() == "att_reg_britannia_inferior_lindum" or context:character():region():name() == "att_reg_britannia_inferior_segontium" or context:character():region():name() == "att_reg_britannia_superior_camulodunon" or context:character():region():name() == "att_reg_britannia_superior_corinium" or context:character():region():name() == "att_reg_britannia_superior_londinium" or context:character():region():name() == "att_reg_caledonia_et_hibernia_eblana"or context:character():region():name() == "att_reg_caledonia_et_hibernia_eildon" or context:character():region():name() == "att_reg_caledonia_et_hibernia_tuesis" or context:character():region():name() == "att_reg_germania_aregelia" or context:character():region():name() == "att_reg_germania_lupfurdum" or context:character():region():name() == "att_reg_germania_uburzis") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_cel_anc_civilised_companion_traitor_barbarian_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_civilised_companion_traitor_barbarian", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_civilised_companion_traitor_celt ]]--

function att_cel_anc_civilised_companion_traitor_celt_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general_with_army(context:character()) and not context:character():faction():subculture() == "att_sub_cult_barbarian_celtic" and context:character():won_battle() and fought_culture(context:character(), context:pending_battle(), "att_cult_barbarian") and char_rank_between(context:character(), 2, 4) and context:character():has_region() and (context:character():region():name() == "att_reg_britannia_inferior_eboracum" or context:character():region():name() == "att_reg_britannia_inferior_lindum" or context:character():region():name() == "att_reg_britannia_inferior_segontium" or context:character():region():name() == "att_reg_britannia_superior_camulodunon" or context:character():region():name() == "att_reg_britannia_superior_corinium" or context:character():region():name() == "att_reg_britannia_superior_londinium" or context:character():region():name() == "att_reg_caledonia_et_hibernia_eblana"or context:character():region():name() == "att_reg_caledonia_et_hibernia_eildon" or context:character():region():name() == "att_reg_caledonia_et_hibernia_tuesis") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_cel_anc_civilised_companion_traitor_celt_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_civilised_companion_traitor_celt", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_civilised_companion_traitor_german ]]--

function att_cel_anc_civilised_companion_traitor_german_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general_with_army(context:character()) and not context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_north" and not context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_west" and context:character():won_battle() and fought_culture(context:character(), context:pending_battle(), "att_cult_barbarian") and char_rank_between(context:character(), 2, 4) and context:character():has_region() and (context:character():region():name() == "att_reg_germania_aregelia" or context:character():region():name() == "att_reg_germania_lupfurdum" or context:character():region():name() == "att_reg_germania_uburzis") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_cel_anc_civilised_companion_traitor_german_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_civilised_companion_traitor_german", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_roman_item_barbarian_breeches ]]--

function att_cel_anc_roman_item_barbarian_breeches_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general_with_army(context:character()) and (context:character():faction():name() == "att_fact_western_roman_empire" or context:character():faction():name() == "att_fact_eastern_roman_empire") and context:character():won_battle() and (context:pending_battle():attacker():faction():subculture() == "att_sub_cult_barbarian_celtic" or context:pending_battle():defender():faction():subculture() == "att_sub_cult_barbarian_germanic_north" or context:pending_battle():defender():faction():subculture() == "att_sub_cult_barbarian_germanic_west") and context:character():has_region() and (context:character():region():name() == "att_reg_britannia_inferior_eboracum" or context:character():region():name() == "att_reg_britannia_inferior_lindum" or context:character():region():name() == "att_reg_britannia_inferior_segontium" or context:character():region():name() == "att_reg_britannia_superior_camulodunon" or context:character():region():name() == "att_reg_britannia_superior_corinium" or context:character():region():name() == "att_reg_britannia_superior_londinium" or context:character():region():name() == "att_reg_caledonia_et_hibernia_eblana"or context:character():region():name() == "att_reg_caledonia_et_hibernia_eildon" or context:character():region():name() == "att_reg_caledonia_et_hibernia_tuesis" or context:character():region():name() == "att_reg_germania_aregelia" or context:character():region():name() == "att_reg_germania_lupfurdum" or context:character():region():name() == "att_reg_germania_uburzis") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_cel_anc_roman_item_barbarian_breeches_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_roman_item_barbarian_breeches", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_roman_item_barbarian_cloak ]]--

function att_cel_anc_roman_item_barbarian_cloak_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general_with_army(context:character()) and (context:character():faction():name() == "att_fact_western_roman_empire" or context:character():faction():name() == "att_fact_eastern_roman_empire") and context:character():won_battle() and (context:pending_battle():attacker():faction():subculture() == "att_sub_cult_barbarian_celtic" or context:pending_battle():defender():faction():subculture() == "att_sub_cult_barbarian_germanic_north" or context:pending_battle():defender():faction():subculture() == "att_sub_cult_barbarian_germanic_west") and context:character():has_region() and (context:character():region():name() == "att_reg_britannia_inferior_eboracum" or context:character():region():name() == "att_reg_britannia_inferior_lindum" or context:character():region():name() == "att_reg_britannia_inferior_segontium" or context:character():region():name() == "att_reg_britannia_superior_camulodunon" or context:character():region():name() == "att_reg_britannia_superior_corinium" or context:character():region():name() == "att_reg_britannia_superior_londinium" or context:character():region():name() == "att_reg_caledonia_et_hibernia_eblana"or context:character():region():name() == "att_reg_caledonia_et_hibernia_eildon" or context:character():region():name() == "att_reg_caledonia_et_hibernia_tuesis" or context:character():region():name() == "att_reg_germania_aregelia" or context:character():region():name() == "att_reg_germania_lupfurdum" or context:character():region():name() == "att_reg_germania_uburzis") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_cel_anc_roman_item_barbarian_cloak_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_roman_item_barbarian_cloak", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_cel_anc_roman_item_barbarian_cloak_hooded ]]--

function att_cel_anc_roman_item_barbarian_cloak_hooded_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general_with_army(context:character()) and (context:character():faction():name() == "att_fact_western_roman_empire" or context:character():faction():name() == "att_fact_eastern_roman_empire") and context:character():won_battle() and (context:pending_battle():attacker():faction():subculture() == "att_sub_cult_barbarian_celtic" or context:pending_battle():defender():faction():subculture() == "att_sub_cult_barbarian_germanic_north" or context:pending_battle():defender():faction():subculture() == "att_sub_cult_barbarian_germanic_west") and context:character():has_region() and (context:character():region():name() == "att_reg_britannia_inferior_eboracum" or context:character():region():name() == "att_reg_britannia_inferior_lindum" or context:character():region():name() == "att_reg_britannia_inferior_segontium" or context:character():region():name() == "att_reg_britannia_superior_camulodunon" or context:character():region():name() == "att_reg_britannia_superior_corinium" or context:character():region():name() == "att_reg_britannia_superior_londinium" or context:character():region():name() == "att_reg_caledonia_et_hibernia_eblana"or context:character():region():name() == "att_reg_caledonia_et_hibernia_eildon" or context:character():region():name() == "att_reg_caledonia_et_hibernia_tuesis" or context:character():region():name() == "att_reg_germania_aregelia" or context:character():region():name() == "att_reg_germania_lupfurdum" or context:character():region():name() == "att_reg_germania_uburzis") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_cel_anc_roman_item_barbarian_cloak_hooded_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_cel_anc_roman_item_barbarian_cloak_hooded", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_african_christian_monk ]]--

function att_eos_anc_companion_african_christian_monk_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("dignitary") and context:character():faction():name() == "att_fact_axum" and context:character():faction():state_religion() == "att_rel_church_east" and context:character():faction():has_technology("att_sands_tier_1_eastern_church_axum") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_eos_anc_companion_african_christian_monk_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_african_christian_monk", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_african_christian_scholar ]]--

function att_eos_anc_companion_african_christian_scholar_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("dignitary") and context:character():faction():name() == "att_fact_axum" and context:character():faction():state_religion() == "att_rel_church_east" and context:character():faction():has_technology("att_sands_tier_2_eastern_church_axum") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_eos_anc_companion_african_christian_scholar_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_african_christian_scholar", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_african_ivory_trader ]]--

function att_eos_anc_companion_african_ivory_trader_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():faction():name() == "att_fact_axum" and context:character():faction():has_technology("att_eastern_sands_civil_trade_customs") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_eos_anc_companion_african_ivory_trader_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_african_ivory_trader", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_african_scribe ]]--

function att_eos_anc_companion_african_scribe_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():faction():name() == "att_fact_axum" and context:character():faction():has_technology("att_eastern_sands_military_warrior_kings") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_eos_anc_companion_african_scribe_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_african_scribe", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_byzantine_merchant ]]--

function att_eos_anc_companion_byzantine_merchant_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():subculture() == "att_sub_cult_eastern_desert" and context:character():has_region() and context:character():region():building_exists("att_bld_all_resources_port_trade_3") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_eos_anc_companion_byzantine_merchant_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_byzantine_merchant", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_christian_hermit ]]--

function att_eos_anc_companion_christian_hermit_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("dignitary") and context:character():faction():subculture() == "att_sub_cult_eastern_desert" and context:character():faction():state_religion() == "att_rel_church_east" and (context:character():faction():has_technology("att_sands_tier_4_eastern_church") or context:character():faction():has_technology("att_sands_tier_4_eastern_church_lakhmid") or context:character():faction():has_technology("att_sands_tier_4_eastern_church_axum")) and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_eos_anc_companion_christian_hermit_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_christian_hermit", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_christian_monastery_head_african ]]--

function att_eos_anc_companion_christian_monastery_head_african_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():faction():name() == "att_fact_axum" and context:character():faction():state_religion() == "att_rel_church_east" and context:character():faction():has_technology("att_sands_tier_3_eastern_church_axum") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_eos_anc_companion_christian_monastery_head_african_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_christian_monastery_head_african", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_christian_monastery_head_eastern ]]--

function att_eos_anc_companion_christian_monastery_head_eastern_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():faction():subculture() == "att_sub_cult_eastern_desert" and context:character():faction():state_religion() == "att_rel_church_east" and (context:character():faction():has_technology("att_sands_tier_3_eastern_church_lakhmid") or context:character():faction():has_technology("att_sands_tier_3_eastern_church")) and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_eos_anc_companion_christian_monastery_head_eastern_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_christian_monastery_head_eastern", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_christian_tanukhid_fanatic_1 ]]--

function att_eos_anc_companion_christian_tanukhid_fanatic_1_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:character():faction():name() == "att_fact_tanukhids" and context:character():faction():state_religion() == "att_rel_church_east" and context:character():faction():has_technology("att_eastern_sands_civil_religious_intolerance") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_eos_anc_companion_christian_tanukhid_fanatic_1_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_christian_tanukhid_fanatic_1", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_christian_tanukhid_fanatic_2 ]]--

function att_eos_anc_companion_christian_tanukhid_fanatic_2_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:character():faction():name() == "att_fact_tanukhids" and context:character():faction():state_religion() == "att_rel_church_east" and context:character():has_region() and context:character():region():building_exists("att_bld_eastmig_leadership_nobles_2") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_eos_anc_companion_christian_tanukhid_fanatic_2_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_christian_tanukhid_fanatic_2", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_eastern_chief_eunuch ]]--

function att_eos_anc_companion_eastern_chief_eunuch_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():subculture() == "att_sub_cult_eastern_desert" and context:character():has_region() and context:character():region():building_exists("att_bld_eos_pleasure_major_3") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_eos_anc_companion_eastern_chief_eunuch_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_eastern_chief_eunuch", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_eastern_eunuch_guard ]]--

function att_eos_anc_companion_eastern_eunuch_guard_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():subculture() == "att_sub_cult_eastern_desert" and context:character():has_region() and context:character():region():building_exists("att_bld_eos_pleasure_major_4") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_eos_anc_companion_eastern_eunuch_guard_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_eastern_eunuch_guard", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_eastern_geomancer ]]--

function att_eos_anc_companion_eastern_geomancer_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():subculture() == "att_sub_cult_eastern_desert" and context:character():faction():state_religion() == "att_rel_semitic_paganism" and context:character():has_region() and context:character():region():building_exists("att_bld_all_industry_minor_quarry_2") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_eos_anc_companion_eastern_geomancer_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_eastern_geomancer", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_eastern_govt_bodyguard ]]--

function att_eos_anc_companion_eastern_govt_bodyguard_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():faction():subculture() == "att_sub_cult_eastern_desert" and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterBecomesFactionLeader[#events.CharacterBecomesFactionLeader+1] =
function (context)
	if att_eos_anc_companion_eastern_govt_bodyguard_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_eastern_govt_bodyguard", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_eastern_govt_herald ]]--

function att_eos_anc_companion_eastern_govt_herald_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():is_faction_leader() and context:character():faction():subculture() == "att_sub_cult_eastern_desert" and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterBecomesFactionLeader[#events.CharacterBecomesFactionLeader+1] =
function (context)
	if att_eos_anc_companion_eastern_govt_herald_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_eastern_govt_herald", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_eastern_govt_office_agriculture ]]--

function att_eos_anc_companion_eastern_govt_office_agriculture_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():is_faction_leader() and (context:character():faction():name() == "att_fact_lakhmids" or context:character():faction():name() == "att_fact_sassanid_empire") and context:character():faction():has_technology("att_eastern_sands_civil_agricultural_diversity") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_eos_anc_companion_eastern_govt_office_agriculture_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_eastern_govt_office_agriculture", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_eastern_govt_office_commander_in_chief ]]--

function att_eos_anc_companion_eastern_govt_office_commander_in_chief_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():is_faction_leader() and (context:character():faction():name() == "att_fact_lakhmids" or context:character():faction():name() == "att_fact_sassanid_empire") and not context:character():model():campaign_name("pro_attila"))
end 

events.FactionLeaderDeclaresWar[#events.FactionLeaderDeclaresWar+1] =
function (context)
	if att_eos_anc_companion_eastern_govt_office_commander_in_chief_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_eastern_govt_office_commander_in_chief", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_eastern_govt_office_magi ]]--

function att_eos_anc_companion_eastern_govt_office_magi_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():is_faction_leader() and (context:character():faction():name() == "att_fact_lakhmids" or context:character():faction():name() == "att_fact_sassanid_empire") and (context:character():faction():has_technology("att_eastern_sands_civil_duty_of_conquest") or context:character():faction():has_technology("att_eastern_civil_state_level_religious_organisation")) and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_eos_anc_companion_eastern_govt_office_magi_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_eastern_govt_office_magi", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_eastern_govt_office_prime_minister ]]--

function att_eos_anc_companion_eastern_govt_office_prime_minister_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():is_faction_leader() and (context:character():faction():name() == "att_fact_lakhmids" or context:character():faction():name() == "att_fact_sassanid_empire") and (context:character():faction():has_technology("att_eastern_sands_civil_officials_of_central_authority") or context:character():faction():has_technology("att_eastern_civil_officials_of_central_authority")) and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_eos_anc_companion_eastern_govt_office_prime_minister_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_eastern_govt_office_prime_minister", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_eastern_govt_office_province_head ]]--

function att_eos_anc_companion_eastern_govt_office_province_head_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():is_faction_leader() and (context:character():faction():name() == "att_fact_lakhmids" or context:character():faction():name() == "att_fact_sassanid_empire") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterPerformsOccupationDecisionOccupy[#events.CharacterPerformsOccupationDecisionOccupy+1] =
function (context)
	if att_eos_anc_companion_eastern_govt_office_province_head_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_eastern_govt_office_province_head", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_eastern_govt_office_province_noble ]]--

function att_eos_anc_companion_eastern_govt_office_province_noble_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and (context:character():faction():name() == "att_fact_lakhmids" or context:character():faction():name() == "att_fact_sassanid_empire") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterBecomesFactionLeader[#events.CharacterBecomesFactionLeader+1] =
function (context)
	if att_eos_anc_companion_eastern_govt_office_province_noble_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_eastern_govt_office_province_noble", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_eastern_govt_office_province_priest ]]--

function att_eos_anc_companion_eastern_govt_office_province_priest_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and (context:character():faction():name() == "att_fact_lakhmids" or context:character():faction():name() == "att_fact_sassanid_empire") and context:character():faction():state_religion() == "att_rel_east_zoroastrian" and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterBecomesFactionLeader[#events.CharacterBecomesFactionLeader+1] =
function (context)
	if att_eos_anc_companion_eastern_govt_office_province_priest_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_eastern_govt_office_province_priest", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_eastern_govt_office_trade ]]--

function att_eos_anc_companion_eastern_govt_office_trade_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():is_faction_leader() and (context:character():faction():name() == "att_fact_lakhmids" or context:character():faction():name() == "att_fact_sassanid_empire") and (context:character():faction():has_technology("att_eastern_sands_civil_trade_customs") or context:character():faction():has_technology("att_eastern_civil_trade_route_security_maintenance")) and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_eos_anc_companion_eastern_govt_office_trade_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_eastern_govt_office_trade", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_eastern_govt_office_treasurer ]]--

function att_eos_anc_companion_eastern_govt_office_treasurer_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():is_faction_leader() and (context:character():faction():name() == "att_fact_lakhmids" or context:character():faction():name() == "att_fact_sassanid_empire") and (context:character():faction():has_technology("att_eastern_sands_civil_certificates_and_seals") or context:character():faction():has_technology("att_eastern_civil_certificates_and_seals")) and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_eos_anc_companion_eastern_govt_office_treasurer_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_eastern_govt_office_treasurer", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_eastern_govt_royal_bum ]]--

function att_eos_anc_companion_eastern_govt_royal_bum_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():is_faction_leader() and (context:character():faction():name() == "att_fact_lakhmids" or context:character():faction():name() == "att_fact_sassanid_empire") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterBecomesFactionLeader[#events.CharacterBecomesFactionLeader+1] =
function (context)
	if att_eos_anc_companion_eastern_govt_royal_bum_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_eastern_govt_royal_bum", 5,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_eastern_jewish_circumciser ]]--

function att_eos_anc_companion_eastern_jewish_circumciser_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():faction():subculture() == "att_sub_cult_eastern_desert" and context:character():faction():state_religion() == "att_rel_judaism" and (context:character():faction():has_technology("att_sands_tier_1_judaism") or context:character():faction():has_technology("att_sands_tier_1_judaism_himyar")) and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_eos_anc_companion_eastern_jewish_circumciser_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_eastern_jewish_circumciser", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_eastern_jewish_food_standards_officer ]]--

function att_eos_anc_companion_eastern_jewish_food_standards_officer_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():faction():subculture() == "att_sub_cult_eastern_desert" and context:character():faction():state_religion() == "att_rel_judaism" and (context:character():faction():has_technology("att_sands_tier_2_judaism") or context:character():faction():has_technology("att_sands_tier_2_judaism_himyar")) and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_eos_anc_companion_eastern_jewish_food_standards_officer_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_eastern_jewish_food_standards_officer", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_eastern_jewish_headmaster ]]--

function att_eos_anc_companion_eastern_jewish_headmaster_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():faction():subculture() == "att_sub_cult_eastern_desert" and context:character():faction():state_religion() == "att_rel_judaism" and (context:character():faction():has_technology("att_sands_tier_4_judaism") or context:character():faction():has_technology("att_sands_tier_4_judaism_himyar")) and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_eos_anc_companion_eastern_jewish_headmaster_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_eastern_jewish_headmaster", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_eastern_jewish_judge ]]--

function att_eos_anc_companion_eastern_jewish_judge_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():subculture() == "att_sub_cult_eastern_desert" and context:character():faction():state_religion() == "att_rel_judaism" and context:character():has_region() and context:character():region():building_exists("att_bld_eastern_sassanid_civic_court_2") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_eos_anc_companion_eastern_jewish_judge_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_eastern_jewish_judge", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_eastern_jewish_lawyer ]]--

function att_eos_anc_companion_eastern_jewish_lawyer_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():faction():subculture() == "att_sub_cult_eastern_desert" and context:character():faction():state_religion() == "att_rel_judaism" and context:character():faction():has_technology("att_eastern_sands_civil_duty_of_conquest")and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_eos_anc_companion_eastern_jewish_lawyer_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_eastern_jewish_lawyer", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_eastern_jewish_priest_1 ]]--

function att_eos_anc_companion_eastern_jewish_priest_1_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():subculture() == "att_sub_cult_eastern_desert" and context:character():faction():state_religion() == "att_rel_judaism" and context:character():has_region() and (context:character():region():building_exists("att_bld_eos_religion_judaism_major_faction_4") or context:character():region():building_exists("att_bld_eos_religion_judaism_major_4")) and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_eos_anc_companion_eastern_jewish_priest_1_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_eastern_jewish_priest_1", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_eastern_jewish_priest_2 ]]--

function att_eos_anc_companion_eastern_jewish_priest_2_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():subculture() == "att_sub_cult_eastern_desert" and context:character():faction():state_religion() == "att_rel_judaism" and context:character():has_region() and (context:character():region():building_exists("att_bld_eos_religion_judaism_major_faction_4") or context:character():region():building_exists("att_bld_eos_religion_judaism_major_4")) and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_eos_anc_companion_eastern_jewish_priest_2_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_eastern_jewish_priest_2", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_eastern_jewish_scribe ]]--

function att_eos_anc_companion_eastern_jewish_scribe_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():subculture() == "att_sub_cult_eastern_desert" and context:character():faction():state_religion() == "att_rel_judaism" and context:character():has_region() and context:character():region():building_exists("att_bld_eastern_sassanid_civic_court_2") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_eos_anc_companion_eastern_jewish_scribe_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_eastern_jewish_scribe", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_eastern_jewish_slaughterer ]]--

function att_eos_anc_companion_eastern_jewish_slaughterer_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():subculture() == "att_sub_cult_eastern_desert" and context:character():faction():state_religion() == "att_rel_judaism" and context:character():has_region() and (context:character():region():building_exists("att_bld_eos_religion_judaism_major_faction_4") or context:character():region():building_exists("att_bld_eos_religion_judaism_major_4")) and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_eos_anc_companion_eastern_jewish_slaughterer_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_eastern_jewish_slaughterer", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_eastern_leather_scribe ]]--

function att_eos_anc_companion_eastern_leather_scribe_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():subculture() == "att_sub_cult_eastern_desert" and context:character():has_region() and context:character():region():building_exists("att_bld_eastern_sassanid_civic_court_2") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_eos_anc_companion_eastern_leather_scribe_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_eastern_leather_scribe", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_eastern_lizard_god_cultist ]]--

function att_eos_anc_companion_eastern_lizard_god_cultist_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():subculture() == "att_sub_cult_eastern_desert" and context:character():faction():state_religion() == "att_rel_semitic_paganism" and context:character():has_region() and (context:character():region():building_exists("att_bld_eos_religion_semitic_major_faction_3") or context:character():region():building_exists("att_bld_eos_religion_semitic_major_3")) and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_eos_anc_companion_eastern_lizard_god_cultist_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_eastern_lizard_god_cultist", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_eastern_merchant_1 ]]--

function att_eos_anc_companion_eastern_merchant_1_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():subculture() == "att_sub_cult_eastern_desert" and context:character():has_region() and context:character():region():building_exists("att_bld_eastern_sassanid_civic_market_spice_3") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_eos_anc_companion_eastern_merchant_1_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_eastern_merchant_1", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_eastern_merchant_2 ]]--

function att_eos_anc_companion_eastern_merchant_2_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():subculture() == "att_sub_cult_eastern_desert" and context:character():has_region() and context:character():region():building_exists("att_bld_eastern_sassanid_civic_market_slave_4") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_eos_anc_companion_eastern_merchant_2_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_eastern_merchant_2", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_eastern_minstrel ]]--

function att_eos_anc_companion_eastern_minstrel_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():is_faction_leader() and context:character():faction():subculture() == "att_sub_cult_eastern_desert" and context:character():has_region() and context:character():region():building_exists("att_bld_eastern_sassanid_civic_court_palace_3") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_eos_anc_companion_eastern_minstrel_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_eastern_minstrel", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_eastern_poet ]]--

function att_eos_anc_companion_eastern_poet_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():is_faction_leader() and context:character():faction():name() == "att_fact_lakhmids" and context:character():has_region() and context:character():region():building_exists("att_bld_eastern_sassanid_civic_court_palace_4") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_eos_anc_companion_eastern_poet_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_eastern_poet", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_eastern_poisoner ]]--

function att_eos_anc_companion_eastern_poisoner_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and ((context:character():character_type("spy") or context:character():character_type("champion")) and context:character():faction():subculture() == "att_sub_cult_eastern_desert" and (context:attribute() == "zeal" or context:attribute() == "authority" or context:attribute() == "subterfuge") and (context:ability() == "hinder_agent" or context:ability() == "hinder_army" or context:ability() == "hinder_character" or context:ability() == "passive_ability" or context:ability() == "assist_army") and (context:mission_result_success() or context:mission_result_critial_success()) and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_eos_anc_companion_eastern_poisoner_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_eastern_poisoner", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_eastern_religion_anahit ]]--

function att_eos_anc_companion_eastern_religion_anahit_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("dignitary") and context:character():faction():subculture() == "att_sub_cult_eastern_desert" and context:character():faction():state_religion() == "att_rel_semitic_paganism" and context:character():has_region() and (context:character():region():building_exists("att_bld_eos_religion_semitic_major_1") or context:character():region():building_exists("att_bld_eos_religion_semitic_major_faction_1")) and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_eos_anc_companion_eastern_religion_anahit_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_eastern_religion_anahit", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_eastern_religion_armazd ]]--

function att_eos_anc_companion_eastern_religion_armazd_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("dignitary") and context:character():faction():subculture() == "att_sub_cult_eastern_desert" and context:character():faction():state_religion() == "att_rel_semitic_paganism" and context:character():has_region() and (context:character():region():building_exists("att_bld_eos_religion_semitic_major_2") or context:character():region():building_exists("att_bld_eos_religion_semitic_major_faction_2")) and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_eos_anc_companion_eastern_religion_armazd_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_eastern_religion_armazd", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_eastern_religion_bel ]]--

function att_eos_anc_companion_eastern_religion_bel_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("dignitary") and context:character():faction():subculture() == "att_sub_cult_eastern_desert" and context:character():faction():state_religion() == "att_rel_semitic_paganism" and context:character():has_region() and (context:character():region():building_exists("att_bld_eos_religion_semitic_major_4") or context:character():region():building_exists("att_bld_eos_religion_semitic_major_faction_4")) and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_eos_anc_companion_eastern_religion_bel_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_eastern_religion_bel", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_eastern_religion_christian ]]--

function att_eos_anc_companion_eastern_religion_christian_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and ((context:character():character_type("general") or context:character():character_type("dignitary")) and context:character():faction():subculture() == "att_sub_cult_eastern_desert" and context:character():faction():state_religion() == "att_rel_church_east" and context:character():has_region() and (context:character():region():building_exists("att_bld_eos_religion_east_church_major_4") or context:character():region():building_exists("att_bld_eos_religion_east_church_major_faction_4")) and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_eos_anc_companion_eastern_religion_christian_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_eastern_religion_christian", 20,  context)
		end
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_eastern_religion_christian", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_eastern_religion_zoroastra ]]--

function att_eos_anc_companion_eastern_religion_zoroastra_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and ((context:character():character_type("general") or context:character():character_type("dignitary")) and context:character():faction():subculture() == "att_sub_cult_eastern_desert" and context:character():faction():state_religion() == "att_rel_east_zoroastrian" and context:character():has_region() and (context:character():region():building_exists("att_bld_religion_zoroastrian_major_fire_4") or context:character():region():building_exists("att_bld_religion_zoroastrian_major_fire_4_faction")) and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_eos_anc_companion_eastern_religion_zoroastra_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_eastern_religion_zoroastra", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_eastern_spice_merchant ]]--

function att_eos_anc_companion_eastern_spice_merchant_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():subculture() == "att_sub_cult_eastern_desert" and context:character():has_region() and context:character():region():building_exists("att_bld_eastern_sassanid_civic_market_spice_3") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_eos_anc_companion_eastern_spice_merchant_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_eastern_spice_merchant", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_eastern_temple_guard ]]--

function att_eos_anc_companion_eastern_temple_guard_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():subculture() == "att_sub_cult_eastern_desert" and not context:character():faction():state_religion() == "att_rel_church_east" and context:character():has_region() and (context:character():region():building_exists("att_bld_religion_zoroastrian_major_fire_4") or context:character():region():building_exists("att_bld_religion_zoroastrian_major_fire_4_faction") or context:character():region():building_exists("att_bld_eos_religion_semitic_major_faction_4") or context:character():region():building_exists("att_bld_eos_religion_semitic_major_4")) and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_eos_anc_companion_eastern_temple_guard_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_eastern_temple_guard", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_eastern_torturer_1 ]]--

function att_eos_anc_companion_eastern_torturer_1_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():faction():subculture() == "att_sub_cult_eastern_desert" and context:character():won_battle() and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_eos_anc_companion_eastern_torturer_1_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_eastern_torturer_1", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_eastern_torturer_2 ]]--

function att_eos_anc_companion_eastern_torturer_2_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():faction():subculture() == "att_sub_cult_eastern_desert" and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterPerformsOccupationDecisionOccupy[#events.CharacterPerformsOccupationDecisionOccupy+1] =
function (context)
	if att_eos_anc_companion_eastern_torturer_2_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_eastern_torturer_2", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_traitor_african_generic ]]--

function att_eos_anc_companion_traitor_african_generic_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general_with_army(context:character()) and context:character():faction():subculture() == "att_sub_cult_eastern_desert" and not context:character():faction():name() == "att_fact_axum" and context:character():won_battle() and fought_culture(context:character(), context:pending_battle(), "att_cult_eastern") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_eos_anc_companion_traitor_african_generic_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_traitor_african_generic", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_traitor_eastern_generic ]]--

function att_eos_anc_companion_traitor_eastern_generic_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general_with_army(context:character()) and context:character():faction():name() == "att_fact_axum" and context:character():won_battle() and fought_culture(context:character(), context:pending_battle(), "att_cult_eastern") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_eos_anc_companion_traitor_eastern_generic_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_traitor_eastern_generic", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_companion_traitor_persian ]]--

function att_eos_anc_companion_traitor_persian_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general_with_army(context:character()) and context:character():faction():subculture() == "att_sub_cult_eastern_desert" and not context:character():faction():name() == "att_fact_sassanid_empire" and context:character():won_battle() and fought_culture(context:character(), context:pending_battle(), "att_cult_eastern") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_eos_anc_companion_traitor_persian_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_companion_traitor_persian", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_item_eastern_dead_guy ]]--

function att_eos_anc_item_eastern_dead_guy_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():faction():subculture() == "att_sub_cult_eastern_desert" and context:character():won_battle() and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_eos_anc_item_eastern_dead_guy_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_item_eastern_dead_guy", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_item_eastern_dead_guy_2 ]]--

function att_eos_anc_item_eastern_dead_guy_2_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():faction():subculture() == "att_sub_cult_eastern_desert" and context:character():won_battle() and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_eos_anc_item_eastern_dead_guy_2_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_item_eastern_dead_guy_2", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_item_eastern_genie_in_bottle ]]--

function att_eos_anc_item_eastern_genie_in_bottle_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():subculture() == "att_sub_cult_eastern_desert" and context:character():faction():state_religion() == "att_rel_semitic_paganism" and context:character():has_region() and context:character():region():building_exists("att_bld_eos_pleasure_major_4") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_eos_anc_item_eastern_genie_in_bottle_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_item_eastern_genie_in_bottle", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_item_eastern_incense_burner ]]--

function att_eos_anc_item_eastern_incense_burner_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("dignitary") and context:character():faction():subculture() == "att_sub_cult_eastern_desert" and context:character():has_region() and (context:character():region():building_exists("att_bld_eos_religion_semitic_major_1") or context:character():region():building_exists("att_bld_eos_religion_judaism_major_1") or context:character():region():building_exists("att_bld_eos_religion_east_church_major_1") or context:character():region():building_exists("att_bld_religion_zoroastrian_major_fire_1")) and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_eos_anc_item_eastern_incense_burner_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_item_eastern_incense_burner", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_item_eastern_inscribed_armlet ]]--

function att_eos_anc_item_eastern_inscribed_armlet_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and ((context:character():character_type("general") or context:character():character_type("champion")) and context:character():faction():subculture() == "att_sub_cult_eastern_desert" and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterRelativeKilled[#events.CharacterRelativeKilled+1] =
function (context)
	if att_eos_anc_item_eastern_inscribed_armlet_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_item_eastern_inscribed_armlet", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_item_eastern_jewish_torah ]]--

function att_eos_anc_item_eastern_jewish_torah_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("dignitary") and context:character():faction():name() == "att_fact_himyar" and context:character():faction():state_religion() == "att_rel_judaism" and context:character():has_region() and (context:character():region():building_exists("att_bld_eos_religion_judaism_major_1") or context:character():region():building_exists("att_bld_eos_religion_judaism_major_faction_1")) and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_eos_anc_item_eastern_jewish_torah_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_item_eastern_jewish_torah", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_item_eastern_poisons_book ]]--

function att_eos_anc_item_eastern_poisons_book_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and ((context:character():character_type("general") or context:character():character_type("spy") or context:character():character_type("champion")) and context:character():faction():subculture() == "att_sub_cult_eastern_desert" and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterSurvivesAssassinationAttempt[#events.CharacterSurvivesAssassinationAttempt+1] =
function (context)
	if att_eos_anc_item_eastern_poisons_book_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_item_eastern_poisons_book", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_item_eastern_royal_headband ]]--

function att_eos_anc_item_eastern_royal_headband_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():is_faction_leader() and (context:character():faction():name() == "att_fact_lakhmids" or context:character():faction():name() == "att_fact_sassanid_empire") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterBecomesFactionLeader[#events.CharacterBecomesFactionLeader+1] =
function (context)
	if att_eos_anc_item_eastern_royal_headband_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_item_eastern_royal_headband", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_item_eastern_royal_tiara ]]--

function att_eos_anc_item_eastern_royal_tiara_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():is_faction_leader() and (context:character():faction():name() == "att_fact_lakhmids" or context:character():faction():name() == "att_fact_sassanid_empire") and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterBecomesFactionLeader[#events.CharacterBecomesFactionLeader+1] =
function (context)
	if att_eos_anc_item_eastern_royal_tiara_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_item_eastern_royal_tiara", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_item_eastern_stool_prisoner ]]--

function att_eos_anc_item_eastern_stool_prisoner_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():faction():subculture() == "att_sub_cult_eastern_desert" and context:character():won_battle() and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_eos_anc_item_eastern_stool_prisoner_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_item_eastern_stool_prisoner", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_item_eastern_zoroastrian_bundle ]]--

function att_eos_anc_item_eastern_zoroastrian_bundle_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("dignitary") and context:character():faction():subculture() == "att_sub_cult_eastern_desert" and context:character():faction():state_religion() == "att_rel_east_zoroastrian" and context:character():has_region() and (context:character():region():building_exists("att_bld_religion_zoroastrian_major_fire_3") or context:character():region():building_exists("att_bld_religion_zoroastrian_major_fire_3_faction")) and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_eos_anc_item_eastern_zoroastrian_bundle_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_item_eastern_zoroastrian_bundle", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_eos_anc_item_eastern_zoroastrian_mace ]]--

function att_eos_anc_item_eastern_zoroastrian_mace_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("dignitary") and context:character():faction():subculture() == "att_sub_cult_eastern_desert" and context:character():faction():state_religion() == "att_rel_east_zoroastrian" and context:character():has_region() and (context:character():region():building_exists("att_bld_religion_zoroastrian_major_fire_2") or context:character():region():building_exists("att_bld_religion_zoroastrian_major_fire_2_faction")) and not context:character():model():campaign_name("pro_attila"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_eos_anc_item_eastern_zoroastrian_mace_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_eos_anc_item_eastern_zoroastrian_mace", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_sp_companion_slavs_disciple_mokosh ]]--

function att_sp_companion_slavs_disciple_mokosh_impl (context)
		return context:character():character_type("dignitary") and (context:character():faction():name() == "att_fact_sclaveni" or context:character():faction():name() == "att_fact_venedi" or context:character():faction():name() == "att_fact_antes") and context:character():has_region() and context:character():region():building_exists("att_slav_religion_minor_3")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_sp_companion_slavs_disciple_mokosh_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_sp_companion_slavs_disciple_mokosh", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_sp_companion_slavs_prophet_thunder ]]--

function att_sp_companion_slavs_prophet_thunder_impl (context)
		return context:character():character_type("general") and (context:character():faction():name() == "att_fact_sclaveni" or context:character():faction():name() == "att_fact_venedi" or context:character():faction():name() == "att_fact_antes") and context:character():has_region() and context:character():region():building_exists("att_slav_religion_major_2")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_sp_companion_slavs_prophet_thunder_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_sp_companion_slavs_prophet_thunder", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_sp_companion_slavs_servant_veles ]]--

function att_sp_companion_slavs_servant_veles_impl (context)
		return context:character():character_type("general") and (context:character():faction():name() == "att_fact_sclaveni" or context:character():faction():name() == "att_fact_venedi" or context:character():faction():name() == "att_fact_antes") and (context:character():faction():has_technology("att_slav_civil_advanced_agriculture_antes") or context:character():faction():has_technology("att_slav_civil_advanced_agriculture_sclaveni") or context:character():faction():has_technology("att_slav_civil_advanced_agriculture_venedi"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_sp_companion_slavs_servant_veles_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_sp_companion_slavs_servant_veles", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_sp_companion_slavs_wolf_whisperer ]]--

function att_sp_companion_slavs_wolf_whisperer_impl (context)
		return context:character():character_type("general") and (context:character():faction():name() == "att_fact_sclaveni" or context:character():faction():name() == "att_fact_venedi" or context:character():faction():name() == "att_fact_antes") and context:character():has_region() and context:character():region():building_exists("att_slav_wonder_1")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_sp_companion_slavs_wolf_whisperer_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_sp_companion_slavs_wolf_whisperer", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_sp_item_slavs_axe_perun ]]--

function att_sp_item_slavs_axe_perun_impl (context)
		return context:character():character_type("champion") and (context:character():faction():name() == "att_fact_sclaveni" or context:character():faction():name() == "att_fact_venedi" or context:character():faction():name() == "att_fact_antes") and (context:character():faction():has_technology("att_slav_civil_advanced_silverworks_venedi") or context:character():faction():has_technology("att_slav_civil_advanced_silverworks_antes") or context:character():faction():has_technology("att_slav_civil_advanced_silverworks_sclaveni"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_sp_item_slavs_axe_perun_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_sp_item_slavs_axe_perun", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_faction_leader_rank_up_in_rome_rank_8_10 ]]--

function att_trig_faction_leader_rank_up_in_rome_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():is_faction_leader() and context:character():faction():state_religion() == "att_rel_chr_catholic" and context:character():has_region() and context:character():region():name() == "att_reg_italia_roma" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_faction_leader_rank_up_in_rome_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_ark_of_the_covenant", 100,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_faction_leader_won_battle_is_called_attila_rank_2_5 ]]--

function att_trig_faction_leader_won_battle_is_called_attila_rank_2_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():is_faction_leader() and context:character():faction():name() == "att_fact_hunni" and context:character():forename("names_name_2147343873") and char_rank_between(context:character(), 2, 5))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_faction_leader_won_battle_is_called_attila_rank_2_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_attilas_helmet", 80,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_faction_leader_won_battle_is_called_attila_rank_5_10 ]]--

function att_trig_faction_leader_won_battle_is_called_attila_rank_5_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():is_faction_leader() and context:character():faction():name() == "att_fact_hunni" and context:character():forename("names_name_2147343873") and char_rank_between(context:character(), 5, 10))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_faction_leader_won_battle_is_called_attila_rank_5_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_sword_of_mars", 80,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_arian_won_battle_region_is_state_religion_not_horde_rank_2_4 ]]--

function att_trig_general_arian_won_battle_region_is_state_religion_not_horde_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_chr_arian" and context:character():has_region() and context:character():region():majority_religion() == "att_rel_chr_arian" and not context:character():faction():is_horde() and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_arian_won_battle_region_is_state_religion_not_horde_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_the_teachings_of_arius", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_arian_won_battle_region_is_state_religion_not_horde_rank_8_10 ]]--

function att_trig_general_arian_won_battle_region_is_state_religion_not_horde_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_chr_arian" and context:character():has_region() and context:character():region():majority_religion() == "att_rel_chr_arian" and not context:character():faction():is_horde() and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_arian_won_battle_region_is_state_religion_not_horde_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_alpha_and_omega_fibulae", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_arian_won_battle_region_is_state_religion_rank_3_5 ]]--

function att_trig_general_arian_won_battle_region_is_state_religion_rank_3_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_chr_arian" and context:character():has_region() and context:character():region():majority_religion() == "att_rel_chr_arian" and char_rank_between(context:character(), 3, 5))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_arian_won_battle_region_is_state_religion_rank_3_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_cruciform_fibula_", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_benevolent_swindler ]]--

function att_trig_general_benevolent_swindler_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general_with_army(context:character()) and context:character():faction():has_technology("att_barbarian_civil_surplus_food_trade") and not context:character():model():campaign_name("prologue_01"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_trig_general_benevolent_swindler_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_benevolent_swindler", 25,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_besieges_won_2_sieges_rank_2_3 ]]--

function att_trig_general_besieges_won_2_sieges_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():offensive_sieges_won() >= 2 and char_rank_between(context:character(), 2, 3))
end 

events.CharacterBesiegesSettlement[#events.CharacterBesiegesSettlement+1] =
function (context)
	if att_trig_general_besieges_won_2_sieges_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_artillerist", 15,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_besieges_won_2_sieges_rank_4_5 ]]--

function att_trig_general_besieges_won_2_sieges_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():offensive_sieges_won() >= 2 and char_rank_between(context:character(), 4, 5))
end 

events.CharacterBesiegesSettlement[#events.CharacterBesiegesSettlement+1] =
function (context)
	if att_trig_general_besieges_won_2_sieges_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_ladder", 15,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_besieges_won_3_sieges_rank_6_7 ]]--

function att_trig_general_besieges_won_3_sieges_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():offensive_sieges_won() >= 3 and char_rank_between(context:character(), 6, 7))
end 

events.CharacterBesiegesSettlement[#events.CharacterBesiegesSettlement+1] =
function (context)
	if att_trig_general_besieges_won_3_sieges_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_hip_flask", 15,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_besieges_won_5_sieges_rank_10 ]]--

function att_trig_general_besieges_won_5_sieges_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():offensive_sieges_won() >= 5 and context:character():rank() == 10)
end 

events.CharacterBesiegesSettlement[#events.CharacterBesiegesSettlement+1] =
function (context)
	if att_trig_general_besieges_won_5_sieges_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_face_covering", 15,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_besieges_won_5_sieges_rank_8 ]]--

function att_trig_general_besieges_won_5_sieges_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():offensive_sieges_won() >= 5 and context:character():rank() == 8)
end 

events.CharacterBesiegesSettlement[#events.CharacterBesiegesSettlement+1] =
function (context)
	if att_trig_general_besieges_won_5_sieges_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_siege_engineer", 15,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_besieges_won_5_sieges_rank_9 ]]--

function att_trig_general_besieges_won_5_sieges_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():offensive_sieges_won() >= 5 and context:character():rank() == 9)
end 

events.CharacterBesiegesSettlement[#events.CharacterBesiegesSettlement+1] =
function (context)
	if att_trig_general_besieges_won_5_sieges_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_military_engineer", 15,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_catholic_won_battle_region_is_state_religion_not_horde_rank_2_4 ]]--

function att_trig_general_catholic_won_battle_region_is_state_religion_not_horde_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():has_region() and context:character():faction():state_religion() == "att_rel_chr_catholic" and context:character():region():majority_religion() == "att_rel_chr_catholic" and not context:character():faction():is_horde() and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_catholic_won_battle_region_is_state_religion_not_horde_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_the_vulgate", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_catholic_won_battle_region_is_state_religion_not_horde_rank_8_10 ]]--

function att_trig_general_catholic_won_battle_region_is_state_religion_not_horde_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():has_region() and context:character():faction():state_religion() == "att_rel_chr_catholic" and context:character():region():majority_religion() == "att_rel_chr_catholic" and not context:character():faction():is_horde() and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_catholic_won_battle_region_is_state_religion_not_horde_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_crucifixion_nail", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_catholic_won_battle_region_is_state_religion_rank_3_5 ]]--

function att_trig_general_catholic_won_battle_region_is_state_religion_rank_3_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():has_region() and context:character():faction():state_religion() == "att_rel_chr_catholic" and context:character():region():majority_religion() == "att_rel_chr_catholic" and char_rank_between(context:character(), 3, 5))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_catholic_won_battle_region_is_state_religion_rank_3_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_box_of_ash", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_celtic_won_battle_region_is_state_religion_not_horde_rank_2_4 ]]--

function att_trig_general_celtic_won_battle_region_is_state_religion_not_horde_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():has_region() and context:character():faction():state_religion() == "att_rel_pag_celtic" and context:character():region():majority_religion() == "att_rel_pag_celtic" and not context:character():faction():is_horde() and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_celtic_won_battle_region_is_state_religion_not_horde_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_statuette_of_cernunnos", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_celtic_won_battle_region_is_state_religion_not_horde_rank_8_10 ]]--

function att_trig_general_celtic_won_battle_region_is_state_religion_not_horde_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():has_region() and context:character():faction():state_religion() == "att_rel_pag_celtic" and context:character():region():majority_religion() == "att_rel_pag_celtic" and not context:character():faction():is_horde() and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_celtic_won_battle_region_is_state_religion_not_horde_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_statuette_of_the_all_father", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_celtic_won_battle_region_is_state_religion_rank_3_5 ]]--

function att_trig_general_celtic_won_battle_region_is_state_religion_rank_3_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():has_region() and context:character():faction():state_religion() == "att_rel_pag_celtic" and context:character():region():majority_religion() == "att_rel_pag_celtic" and char_rank_between(context:character(), 3, 5))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_celtic_won_battle_region_is_state_religion_rank_3_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_hearth_god_statue", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_fought_night_battle_rank_2_4 ]]--

function att_trig_general_fought_night_battle_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:pending_battle():night_battle() and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_fought_night_battle_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_herbal_sleeping_potion", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_fought_night_battle_rank_5_7 ]]--

function att_trig_general_fought_night_battle_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:pending_battle():night_battle() and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_fought_night_battle_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_fax", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_fought_night_battle_rank_8_10 ]]--

function att_trig_general_fought_night_battle_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:pending_battle():night_battle() and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_fought_night_battle_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_lucerna", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_germanic_won_battle_region_is_state_religion_not_horde_rank_2_4 ]]--

function att_trig_general_germanic_won_battle_region_is_state_religion_not_horde_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():has_region() and context:character():faction():state_religion() == "att_rel_pag_germanic" and context:character():region():majority_religion() == "att_rel_pag_germanic" and not context:character():faction():is_horde() and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_germanic_won_battle_region_is_state_religion_not_horde_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_statuette_of_ziu", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_germanic_won_battle_region_is_state_religion_not_horde_rank_8_10 ]]--

function att_trig_general_germanic_won_battle_region_is_state_religion_not_horde_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():has_region() and context:character():faction():state_religion() == "att_rel_pag_germanic" and context:character():region():majority_religion() == "att_rel_pag_germanic" and not context:character():faction():is_horde() and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_germanic_won_battle_region_is_state_religion_not_horde_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_statuette_of_nerthus", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_germanic_won_battle_region_is_state_religion_rank_2_4 ]]--

function att_trig_general_germanic_won_battle_region_is_state_religion_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():has_region() and context:character():faction():state_religion() == "att_rel_pag_germanic" and context:character():region():majority_religion() == "att_rel_pag_germanic" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_germanic_won_battle_region_is_state_religion_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_lar_familiaris_statuettes", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_godans_inspirer ]]--

function att_trig_general_godans_inspirer_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general_with_army(context:character()) and context:character():faction():has_technology("att_barbarian_military_warrior_aristocracy") and not context:character():model():campaign_name("prologue_01"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_trig_general_godans_inspirer_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_godans_inspirer", 25,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_got_promoted_not_horde_rank_10 ]]--

function att_trig_general_got_promoted_not_horde_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and not context:character():faction():is_horde() and context:character():rank() == 10)
end 

events.CharacterPromoted[#events.CharacterPromoted+1] =
function (context)
	if att_trig_general_got_promoted_not_horde_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_golden_necklace", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_got_promoted_not_horde_rank_3 ]]--

function att_trig_general_got_promoted_not_horde_rank_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and not context:character():faction():is_horde() and context:character():rank() == 3)
end 

events.CharacterPromoted[#events.CharacterPromoted+1] =
function (context)
	if att_trig_general_got_promoted_not_horde_rank_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_bronze_studded_necklace", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_got_promoted_not_horde_rank_4 ]]--

function att_trig_general_got_promoted_not_horde_rank_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and not context:character():faction():is_horde() and context:character():rank() == 4)
end 

events.CharacterPromoted[#events.CharacterPromoted+1] =
function (context)
	if att_trig_general_got_promoted_not_horde_rank_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_silver_amethyst_necklace", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_got_promoted_rank_2 ]]--

function att_trig_general_got_promoted_rank_2_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():rank() == 2)
end 

events.CharacterPromoted[#events.CharacterPromoted+1] =
function (context)
	if att_trig_general_got_promoted_rank_2_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_gold_amulet", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_got_promoted_rank_5 ]]--

function att_trig_general_got_promoted_rank_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():rank() == 5)
end 

events.CharacterPromoted[#events.CharacterPromoted+1] =
function (context)
	if att_trig_general_got_promoted_rank_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_mattock", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_got_promoted_rank_6_7 ]]--

function att_trig_general_got_promoted_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and char_rank_between(context:character(), 6, 7))
end 

events.CharacterPromoted[#events.CharacterPromoted+1] =
function (context)
	if att_trig_general_got_promoted_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_gold_brooch", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_got_promoted_rank_8 ]]--

function att_trig_general_got_promoted_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():rank() == 8)
end 

events.CharacterPromoted[#events.CharacterPromoted+1] =
function (context)
	if att_trig_general_got_promoted_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_dolabra", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_got_promoted_rank_9 ]]--

function att_trig_general_got_promoted_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():rank() == 9)
end 

events.CharacterPromoted[#events.CharacterPromoted+1] =
function (context)
	if att_trig_general_got_promoted_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_garnet_studded_buckle", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_manichaeist_won_battle_region_is_state_religion_not_horde_rank_2_4 ]]--

function att_trig_general_manichaeist_won_battle_region_is_state_religion_not_horde_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():has_region() and context:character():faction():state_religion() == "att_rel_east_manichaeism" and context:character():region():majority_religion() == "att_rel_east_manichaeism" and not context:character():faction():is_horde() and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_manichaeist_won_battle_region_is_state_religion_not_horde_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_depiction_of_the_second_creation", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_manichaeist_won_battle_region_is_state_religion_not_horde_rank_8_10 ]]--

function att_trig_general_manichaeist_won_battle_region_is_state_religion_not_horde_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():has_region() and context:character():faction():state_religion() == "att_rel_east_manichaeism" and context:character():region():majority_religion() == "att_rel_east_manichaeism" and not context:character():faction():is_horde() and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_manichaeist_won_battle_region_is_state_religion_not_horde_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_depiction_of_the_third_creation", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_manichaeist_won_battle_region_is_state_religion_rank_2_4 ]]--

function att_trig_general_manichaeist_won_battle_region_is_state_religion_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():has_region() and context:character():faction():state_religion() == "att_rel_east_manichaeism" and context:character():region():majority_religion() == "att_rel_east_manichaeism" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_manichaeist_won_battle_region_is_state_religion_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_statuette_of_bellona", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_arian_rank_10 ]]--

function att_trig_general_marries_arian_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_chr_arian" and context:character():rank() == 10)
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_arian_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_calix", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_arian_rank_2_3 ]]--

function att_trig_general_marries_arian_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_chr_arian" and char_rank_between(context:character(), 2, 3))
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_arian_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_superpelliceum", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_arian_rank_4_5 ]]--

function att_trig_general_marries_arian_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_chr_arian" and char_rank_between(context:character(), 4, 5))
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_arian_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_ciborium_", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_arian_rank_6_7 ]]--

function att_trig_general_marries_arian_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_chr_arian" and char_rank_between(context:character(), 6, 7))
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_arian_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_cincture", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_arian_rank_8 ]]--

function att_trig_general_marries_arian_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_chr_arian" and context:character():rank() == 8)
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_arian_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_paten", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_arian_rank_9 ]]--

function att_trig_general_marries_arian_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_chr_arian" and context:character():rank() == 9)
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_arian_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_casula", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_catholic_rank_10 ]]--

function att_trig_general_marries_catholic_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_chr_catholic" and context:character():rank() == 10)
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_catholic_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_labarum", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_catholic_rank_2_3 ]]--

function att_trig_general_marries_catholic_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_chr_catholic" and char_rank_between(context:character(), 2, 3))
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_catholic_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_alb", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_catholic_rank_4_5 ]]--

function att_trig_general_marries_catholic_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_chr_catholic" and char_rank_between(context:character(), 4, 5))
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_catholic_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_crux_pectoralis", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_catholic_rank_6_7 ]]--

function att_trig_general_marries_catholic_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_chr_catholic" and char_rank_between(context:character(), 6, 7))
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_catholic_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_pluviale", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_catholic_rank_8 ]]--

function att_trig_general_marries_catholic_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_chr_catholic" and context:character():rank() == 8)
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_catholic_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_ostensorium", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_catholic_rank_9 ]]--

function att_trig_general_marries_catholic_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_chr_catholic" and context:character():rank() == 9)
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_catholic_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_camelaucum", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_celtic_rank_10 ]]--

function att_trig_general_marries_celtic_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_pag_celtic" and context:character():rank() == 10)
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_celtic_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_black_cauldron", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_celtic_rank_2_3 ]]--

function att_trig_general_marries_celtic_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_pag_celtic" and char_rank_between(context:character(), 2, 3))
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_celtic_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_druids_cloak", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_celtic_rank_4_5 ]]--

function att_trig_general_marries_celtic_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_pag_celtic" and char_rank_between(context:character(), 4, 5))
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_celtic_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_votive_offerings", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_celtic_rank_6_7 ]]--

function att_trig_general_marries_celtic_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_pag_celtic" and char_rank_between(context:character(), 6, 7))
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_celtic_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_silver_circlet", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_celtic_rank_8 ]]--

function att_trig_general_marries_celtic_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_pag_celtic" and context:character():rank() == 8)
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_celtic_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_mistletoe_of_the_valonia_oak", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_celtic_rank_9 ]]--

function att_trig_general_marries_celtic_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_pag_celtic" and context:character():rank() == 9)
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_celtic_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_solar_wheel_amulet", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_germanic_rank_10 ]]--

function att_trig_general_marries_germanic_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_pag_germanic" and context:character():rank() == 10)
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_germanic_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_hammer_amulet_of_donar", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_germanic_rank_2_3 ]]--

function att_trig_general_marries_germanic_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_pag_germanic" and char_rank_between(context:character(), 2, 3))
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_germanic_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_curse_tablet", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_germanic_rank_4_5 ]]--

function att_trig_general_marries_germanic_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_pag_germanic" and char_rank_between(context:character(), 4, 5))
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_germanic_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_white_stag_pelt", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_germanic_rank_6_7 ]]--

function att_trig_general_marries_germanic_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_pag_germanic" and char_rank_between(context:character(), 6, 7))
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_germanic_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_amulet_of_woden", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_germanic_rank_8 ]]--

function att_trig_general_marries_germanic_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_pag_germanic" and context:character():rank() == 8)
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_germanic_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_augurs_cloak", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_germanic_rank_9 ]]--

function att_trig_general_marries_germanic_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_pag_germanic" and context:character():rank() == 9)
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_germanic_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_drinking_horn", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_greco_roman_rank_10 ]]--

function att_trig_general_marries_greco_roman_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_pag_roman" and context:character():rank() == 10)
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_greco_roman_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_lionskin_cloak", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_greco_roman_rank_2_3 ]]--

function att_trig_general_marries_greco_roman_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_pag_roman" and char_rank_between(context:character(), 2, 3))
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_greco_roman_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_mithras_bull_model", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_greco_roman_rank_4_5 ]]--

function att_trig_general_marries_greco_roman_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_pag_roman" and char_rank_between(context:character(), 4, 5))
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_greco_roman_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_salian_apex", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_greco_roman_rank_6_7 ]]--

function att_trig_general_marries_greco_roman_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_pag_roman" and char_rank_between(context:character(), 6, 7))
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_greco_roman_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_amulet_of_jupiter", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_greco_roman_rank_8 ]]--

function att_trig_general_marries_greco_roman_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_pag_roman" and context:character():rank() == 8)
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_greco_roman_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_cinctus_gabinus", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_greco_roman_rank_9 ]]--

function att_trig_general_marries_greco_roman_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_pag_roman" and context:character():rank() == 9)
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_greco_roman_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_cup_of_bacchus", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_manichaeist_rank_10 ]]--

function att_trig_general_marries_manichaeist_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_east_manichaeism" and context:character():rank() == 10)
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_manichaeist_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_robe_of_glory", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_manichaeist_rank_2_3 ]]--

function att_trig_general_marries_manichaeist_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_east_manichaeism" and char_rank_between(context:character(), 2, 3))
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_manichaeist_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_arzhang", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_manichaeist_rank_4_5 ]]--

function att_trig_general_marries_manichaeist_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_east_manichaeism" and char_rank_between(context:character(), 4, 5))
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_manichaeist_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_mani_codex", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_manichaeist_rank_6_7 ]]--

function att_trig_general_marries_manichaeist_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_east_manichaeism" and char_rank_between(context:character(), 6, 7))
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_manichaeist_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_the_evangelion", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_manichaeist_rank_8 ]]--

function att_trig_general_marries_manichaeist_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_east_manichaeism" and context:character():rank() == 8)
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_manichaeist_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_white_robes", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_manichaeist_rank_9 ]]--

function att_trig_general_marries_manichaeist_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_east_manichaeism" and context:character():rank() == 9)
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_manichaeist_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_incantation_bowl", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_orthodox_rank_10 ]]--

function att_trig_general_marries_orthodox_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_chr_orthodox" and context:character():rank() == 10)
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_orthodox_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_epigonation", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_orthodox_rank_2_3 ]]--

function att_trig_general_marries_orthodox_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_chr_orthodox" and char_rank_between(context:character(), 2, 3))
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_orthodox_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_prosphora", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_orthodox_rank_4_5 ]]--

function att_trig_general_marries_orthodox_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_chr_orthodox" and char_rank_between(context:character(), 4, 5))
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_orthodox_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_sticharion", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_orthodox_rank_6_7 ]]--

function att_trig_general_marries_orthodox_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_chr_orthodox" and char_rank_between(context:character(), 6, 7))
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_orthodox_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_antimension", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_orthodox_rank_8 ]]--

function att_trig_general_marries_orthodox_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_chr_orthodox" and context:character():rank() == 8)
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_orthodox_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_epitrachelion", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_orthodox_rank_9 ]]--

function att_trig_general_marries_orthodox_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_chr_orthodox" and context:character():rank() == 9)
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_orthodox_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_diskos", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_tengri_rank_10 ]]--

function att_trig_general_marries_tengri_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_pag_tengri" and context:character():rank() == 10)
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_tengri_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_white_and_blue_ribbon", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_tengri_rank_2_3 ]]--

function att_trig_general_marries_tengri_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_pag_tengri" and char_rank_between(context:character(), 2, 3))
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_tengri_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_flint", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_tengri_rank_4_5 ]]--

function att_trig_general_marries_tengri_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_pag_tengri" and char_rank_between(context:character(), 4, 5))
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_tengri_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_felt_tunic", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_tengri_rank_6_7 ]]--

function att_trig_general_marries_tengri_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_pag_tengri" and char_rank_between(context:character(), 6, 7))
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_tengri_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_birch_branch", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_tengri_rank_8 ]]--

function att_trig_general_marries_tengri_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_pag_tengri" and context:character():rank() == 8)
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_tengri_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_red_robes_of_marriage", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_tengri_rank_9 ]]--

function att_trig_general_marries_tengri_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_pag_tengri" and context:character():rank() == 9)
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_tengri_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_fire_of_ut_ana", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_zoroastrian_rank_10 ]]--

function att_trig_general_marries_zoroastrian_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_east_zoroastrian" and context:character():rank() == 10)
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_zoroastrian_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_faravahar_pendant", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_zoroastrian_rank_2_3 ]]--

function att_trig_general_marries_zoroastrian_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_east_zoroastrian" and char_rank_between(context:character(), 2, 3))
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_zoroastrian_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_barsom", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_zoroastrian_rank_4_5 ]]--

function att_trig_general_marries_zoroastrian_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_east_zoroastrian" and char_rank_between(context:character(), 4, 5))
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_zoroastrian_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_varsa", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_zoroastrian_rank_6_7 ]]--

function att_trig_general_marries_zoroastrian_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_east_zoroastrian" and char_rank_between(context:character(), 6, 7))
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_zoroastrian_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_book_of_arda_viraf", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_zoroastrian_rank_8 ]]--

function att_trig_general_marries_zoroastrian_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_east_zoroastrian" and context:character():rank() == 8)
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_zoroastrian_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_sudreh", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_marries_zoroastrian_rank_9 ]]--

function att_trig_general_marries_zoroastrian_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():faction():state_religion() == "att_rel_east_zoroastrian" and context:character():rank() == 9)
end 

events.CharacterMarriage[#events.CharacterMarriage+1] =
function (context)
	if att_trig_general_marries_zoroastrian_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_the_avesta", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_orthodox_won_battle_region_is_state_religion_not_horde_rank_5_7 ]]--

function att_trig_general_orthodox_won_battle_region_is_state_religion_not_horde_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():has_region() and context:character():faction():state_religion() == "att_rel_chr_orthodox" and context:character():region():majority_religion() == "att_rel_chr_orthodox" and not context:character():faction():is_horde() and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_orthodox_won_battle_region_is_state_religion_not_horde_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_orthodox_bible", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_orthodox_won_battle_region_is_state_religion_rank_2_4 ]]--

function att_trig_general_orthodox_won_battle_region_is_state_religion_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():has_region() and context:character():faction():state_religion() == "att_rel_chr_orthodox" and context:character():region():majority_religion() == "att_rel_chr_orthodox" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_orthodox_won_battle_region_is_state_religion_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_depiction_of_the_first_creation", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_pforzen_buckle ]]--

function att_trig_general_pforzen_buckle_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general_with_army(context:character()) and context:character():faction():has_technology("att_barbarian_military_advanced_siegecraft_techniques") and not context:character():model():campaign_name("prologue_01"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_trig_general_pforzen_buckle_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_pforzen_buckle", 25,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_post_battle_enslave_not_horde_rank_2_4 ]]--

function att_trig_general_post_battle_enslave_not_horde_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and not context:character():faction():is_horde() and char_rank_between(context:character(), 2, 4))
end 

events.CharacterPostBattleEnslave[#events.CharacterPostBattleEnslave+1] =
function (context)
	if att_trig_general_post_battle_enslave_not_horde_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_enslaved_debtor", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_post_battle_enslave_not_horde_rank_5_7 ]]--

function att_trig_general_post_battle_enslave_not_horde_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and not context:character():faction():is_horde() and char_rank_between(context:character(), 5, 7))
end 

events.CharacterPostBattleEnslave[#events.CharacterPostBattleEnslave+1] =
function (context)
	if att_trig_general_post_battle_enslave_not_horde_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_chief_overseer", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_post_battle_enslave_not_horde_rank_8_10 ]]--

function att_trig_general_post_battle_enslave_not_horde_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and not context:character():faction():is_horde() and char_rank_between(context:character(), 8, 10))
end 

events.CharacterPostBattleEnslave[#events.CharacterPostBattleEnslave+1] =
function (context)
	if att_trig_general_post_battle_enslave_not_horde_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_neighbourhood_boss", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_post_battle_release_rank_2_4 ]]--

function att_trig_general_post_battle_release_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and char_rank_between(context:character(), 2, 4))
end 

events.CharacterPostBattleRelease[#events.CharacterPostBattleRelease+1] =
function (context)
	if att_trig_general_post_battle_release_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_scepter", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_post_battle_release_rank_5_7 ]]--

function att_trig_general_post_battle_release_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and char_rank_between(context:character(), 5, 7))
end 

events.CharacterPostBattleRelease[#events.CharacterPostBattleRelease+1] =
function (context)
	if att_trig_general_post_battle_release_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_fasces", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_post_battle_slaughter_rank_2_4 ]]--

function att_trig_general_post_battle_slaughter_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and char_rank_between(context:character(), 2, 4))
end 

events.CharacterPostBattleSlaughter[#events.CharacterPostBattleSlaughter+1] =
function (context)
	if att_trig_general_post_battle_slaughter_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_astronomer", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_post_battle_slaughter_rank_5_7 ]]--

function att_trig_general_post_battle_slaughter_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and char_rank_between(context:character(), 5, 7))
end 

events.CharacterPostBattleSlaughter[#events.CharacterPostBattleSlaughter+1] =
function (context)
	if att_trig_general_post_battle_slaughter_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_biographer", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_post_battle_slaughter_rank_8_10 ]]--

function att_trig_general_post_battle_slaughter_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and char_rank_between(context:character(), 8, 10))
end 

events.CharacterPostBattleSlaughter[#events.CharacterPostBattleSlaughter+1] =
function (context)
	if att_trig_general_post_battle_slaughter_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_astrologer", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_rank_up_in_province_bithynia_rank_8_10 ]]--

function att_trig_general_rank_up_in_province_bithynia_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():has_region() and (context:character():region():name() == "att_reg_bithynia_amasea" or context:character():region():name() == "att_reg_bithynia_ancyra" or context:character():region():name() == "att_reg_bithynia_nicomedia") and char_rank_between(context:character(), 8, 10))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_general_rank_up_in_province_bithynia_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_mithridatium", 100,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_rank_up_in_province_caledonia_et_hibernia_not_horde_rank_8_10 ]]--

function att_trig_general_rank_up_in_province_caledonia_et_hibernia_not_horde_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():has_region() and (context:character():region():name() == "att_reg_caledonia_et_hibernia_eblana" or context:character():region():name() == "att_reg_caledonia_et_hibernia_eildon" or context:character():region():name() == "att_reg_caledonia_et_hibernia_tuesis") and not context:character():faction():is_horde() and char_rank_between(context:character(), 8, 10))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_general_rank_up_in_province_caledonia_et_hibernia_not_horde_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_the_coat_of_padarn_beisrudd", 100,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_rank_up_in_province_cappadocia_rank_8_10 ]]--

function att_trig_general_rank_up_in_province_cappadocia_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():has_region() and (context:character():region():name() == "att_reg_cappadocia_caesarea_eusebia" or context:character():region():name() == "att_reg_cappadocia_melitene" or context:character():region():name() == "att_reg_cappadocia_trapezus") and char_rank_between(context:character(), 8, 10))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_general_rank_up_in_province_cappadocia_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_bow_of_arsaces", 100,  context)
		end
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_mithridatium", 100,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_rank_up_in_province_caucasia_rank_8_10 ]]--

function att_trig_general_rank_up_in_province_caucasia_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():has_region() and (context:character():region():name() == "att_reg_caucasia_gabala" or context:character():region():name() == "att_reg_caucasia_kotais" or context:character():region():name() == "att_reg_caucasia_mtskheta") and char_rank_between(context:character(), 8, 10))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_general_rank_up_in_province_caucasia_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_bow_of_arsaces", 100,  context)
		end
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_mithridatium", 100,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_rank_up_in_province_makran_rank_8_10 ]]--

function att_trig_general_rank_up_in_province_makran_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():has_region() and (context:character():region():name() == "att_reg_makran_harmosia" or context:character():region():name() == "att_reg_makran_phra" or context:character():region():name() == "att_reg_makran_pura") and char_rank_between(context:character(), 8, 10))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_general_rank_up_in_province_makran_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_babr_e_bayan", 100,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_rank_up_in_province_media_atropatene_rank_8_10 ]]--

function att_trig_general_rank_up_in_province_media_atropatene_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():has_region() and (context:character():region():name() == "att_reg_media_atropatene_ecbatana" or context:character():region():name() == "att_reg_media_atropatene_ganzaga" or context:character():region():name() == "att_reg_media_atropatene_rhaga") and char_rank_between(context:character(), 8, 10))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_general_rank_up_in_province_media_atropatene_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_parthian_captain_of_horse", 100,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_rank_up_in_province_osroene_rank_8_10 ]]--

function att_trig_general_rank_up_in_province_osroene_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():has_region() and (context:character():region():name() == "att_reg_osroene_amida" or context:character():region():name() == "att_reg_osroene_edessa" or context:character():region():name() == "att_reg_osroene_nisibis") and char_rank_between(context:character(), 8, 10))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_general_rank_up_in_province_osroene_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_parthian_captain_of_horse", 100,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_rank_up_in_province_persis_rank_8_10 ]]--

function att_trig_general_rank_up_in_province_persis_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():has_region() and (context:character():region():name() == "att_reg_persis_behdeshir" or context:character():region():name() == "att_reg_persis_siraf" or context:character():region():name() == "att_reg_persis_stakhr") and char_rank_between(context:character(), 8, 10))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_general_rank_up_in_province_persis_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_babr_e_bayan", 100,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_rank_up_in_province_scandza_rank_8_10 ]]--

function att_trig_general_rank_up_in_province_scandza_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():has_region() and (context:character():region():name() == "att_reg_scandza_alabu" or context:character():region():name() == "att_reg_scandza_hafn" or context:character():region():name() == "att_reg_scandza_hrefnesholt") and char_rank_between(context:character(), 8, 10))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_general_rank_up_in_province_scandza_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_odins_bow", 100,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_rank_up_in_province_spahan_rank_8_10 ]]--

function att_trig_general_rank_up_in_province_spahan_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():has_region() and (context:character():region():name() == "att_reg_spahan_issatis" or context:character():region():name() == "att_reg_spahan_spahan" or context:character():region():name() == "att_reg_spahan_susa") and char_rank_between(context:character(), 8, 10))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_general_rank_up_in_province_spahan_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_babr_e_bayan", 100,  context)
		end
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_parthian_captain_of_horse", 100,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_rank_up_is_governor_rank_5_7 ]]--

function att_trig_general_rank_up_is_governor_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and char_rank_between(context:character(), 5, 7))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_general_rank_up_is_governor_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_carrier_pigeons", 25,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_rank_up_rank_10 ]]--

function att_trig_general_rank_up_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():rank() == 10)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_general_rank_up_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_petasos", 25,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_rank_up_rank_2 ]]--

function att_trig_general_rank_up_rank_2_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():rank() == 2)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_general_rank_up_rank_2_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_artist", 25,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_rank_up_rank_3 ]]--

function att_trig_general_rank_up_rank_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():rank() == 3)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_general_rank_up_rank_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_epic_poet", 25,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_rank_up_rank_4 ]]--

function att_trig_general_rank_up_rank_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():rank() == 4)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_general_rank_up_rank_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_barbarian_map", 25,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_rank_up_rank_5 ]]--

function att_trig_general_rank_up_rank_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():rank() == 5)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_general_rank_up_rank_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_military_diploma", 25,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_rank_up_rank_6 ]]--

function att_trig_general_rank_up_rank_6_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():rank() == 6)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_general_rank_up_rank_6_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_endromides", 25,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_rank_up_rank_7 ]]--

function att_trig_general_rank_up_rank_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():rank() == 7)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_general_rank_up_rank_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_sandalons", 25,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_rank_up_rank_8 ]]--

function att_trig_general_rank_up_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():rank() == 8)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_general_rank_up_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_chirugeon", 25,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_rank_up_rank_9 ]]--

function att_trig_general_rank_up_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():rank() == 9)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_general_rank_up_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_doctor", 25,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_research_completed_not_horde_rank_10 ]]--

function att_trig_general_research_completed_not_horde_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and not context:character():faction():is_horde() and context:character():rank() == 10)
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_trig_general_research_completed_not_horde_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_librarian", 15,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_research_completed_not_horde_rank_2_3 ]]--

function att_trig_general_research_completed_not_horde_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and not context:character():faction():is_horde() and char_rank_between(context:character(), 2, 3))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_trig_general_research_completed_not_horde_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_weighted_practice_shield", 15,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_research_completed_not_horde_rank_4_5 ]]--

function att_trig_general_research_completed_not_horde_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and not context:character():faction():is_horde() and char_rank_between(context:character(), 4, 5))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_trig_general_research_completed_not_horde_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_chief_eunuch", 15,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_research_completed_not_horde_rank_6_7 ]]--

function att_trig_general_research_completed_not_horde_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and not context:character():faction():is_horde() and char_rank_between(context:character(), 6, 7))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_trig_general_research_completed_not_horde_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_ambitious_magistrate", 15,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_research_completed_not_horde_rank_8_9 ]]--

function att_trig_general_research_completed_not_horde_rank_8_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and not context:character():faction():is_horde() and char_rank_between(context:character(), 8, 9))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_trig_general_research_completed_not_horde_rank_8_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_practice_dummy", 15,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_research_completed_rank_2_3 ]]--

function att_trig_general_research_completed_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and char_rank_between(context:character(), 2, 3))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_trig_general_research_completed_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_wooden_sword", 15,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_research_completed_rank_4_7 ]]--

function att_trig_general_research_completed_rank_4_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and char_rank_between(context:character(), 4, 7))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_trig_general_research_completed_rank_4_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_bejewelled_mincer", 15,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_roman_won_battle_region_is_state_religion_not_horde_rank_2_4 ]]--

function att_trig_general_roman_won_battle_region_is_state_religion_not_horde_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():has_region() and context:character():faction():state_religion() == "att_rel_pag_roman" and context:character():region():majority_religion() == "att_rel_pag_roman" and not context:character():faction():is_horde() and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_roman_won_battle_region_is_state_religion_not_horde_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_statuette_of_mars", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_roman_won_battle_region_is_state_religion_not_horde_rank_5_7 ]]--

function att_trig_general_roman_won_battle_region_is_state_religion_not_horde_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():has_region() and context:character():faction():state_religion() == "att_rel_pag_roman" and context:character():region():majority_religion() == "att_rel_pag_roman" and not context:character():faction():is_horde() and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_roman_won_battle_region_is_state_religion_not_horde_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_christi_monogramma", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_roman_won_battle_region_is_state_religion_not_horde_rank_8_10 ]]--

function att_trig_general_roman_won_battle_region_is_state_religion_not_horde_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():has_region() and context:character():faction():state_religion() == "att_rel_pag_roman" and context:character():region():majority_religion() == "att_rel_pag_roman" and not context:character():faction():is_horde() and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_roman_won_battle_region_is_state_religion_not_horde_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_anvil_of_hephaestus", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_roman_won_battle_region_is_state_religion_rank_2_4 ]]--

function att_trig_general_roman_won_battle_region_is_state_religion_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():has_region() and context:character():faction():state_religion() == "att_rel_pag_roman" and context:character():region():majority_religion() == "att_rel_pag_roman" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_roman_won_battle_region_is_state_religion_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_ichthys_fibula", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_sacrificial_dagger ]]--

function att_trig_general_sacrificial_dagger_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general_with_army(context:character()) and context:character():faction():has_technology("att_barbarian_civil_supplant_government_officials") and not context:character():model():campaign_name("prologue_01"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if att_trig_general_sacrificial_dagger_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_sacrificial_dagger", 25,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_siege_looted_settlement_rank_10 ]]--

function att_trig_general_siege_looted_settlement_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():rank() == 10)
end 

events.CharacterLootedSettlement[#events.CharacterLootedSettlement+1] =
function (context)
	if att_trig_general_siege_looted_settlement_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_large_saddlebags", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_siege_looted_settlement_rank_2_3 ]]--

function att_trig_general_siege_looted_settlement_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and char_rank_between(context:character(), 2, 3))
end 

events.CharacterLootedSettlement[#events.CharacterLootedSettlement+1] =
function (context)
	if att_trig_general_siege_looted_settlement_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_swineherd", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_siege_looted_settlement_rank_4_5 ]]--

function att_trig_general_siege_looted_settlement_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and char_rank_between(context:character(), 4, 5))
end 

events.CharacterLootedSettlement[#events.CharacterLootedSettlement+1] =
function (context)
	if att_trig_general_siege_looted_settlement_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_barbarian_slave_girl", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_siege_looted_settlement_rank_6_7 ]]--

function att_trig_general_siege_looted_settlement_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and char_rank_between(context:character(), 6, 7))
end 

events.CharacterLootedSettlement[#events.CharacterLootedSettlement+1] =
function (context)
	if att_trig_general_siege_looted_settlement_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_satchel", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_siege_looted_settlement_rank_8 ]]--

function att_trig_general_siege_looted_settlement_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():rank() == 8)
end 

events.CharacterLootedSettlement[#events.CharacterLootedSettlement+1] =
function (context)
	if att_trig_general_siege_looted_settlement_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_berber_minx", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_siege_looted_settlement_rank_9 ]]--

function att_trig_general_siege_looted_settlement_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():rank() == 9)
end 

events.CharacterLootedSettlement[#events.CharacterLootedSettlement+1] =
function (context)
	if att_trig_general_siege_looted_settlement_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_zeira", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_tengri_won_battle_region_is_state_religion_not_horde_rank_2_4 ]]--

function att_trig_general_tengri_won_battle_region_is_state_religion_not_horde_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():has_region() and context:character():faction():state_religion() == "att_rel_pag_tengri" and context:character():region():majority_religion() == "att_rel_pag_tengri" and not context:character():faction():is_horde() and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_tengri_won_battle_region_is_state_religion_not_horde_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_statuette_of_kuar", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_tengri_won_battle_region_is_state_religion_not_horde_rank_8_10 ]]--

function att_trig_general_tengri_won_battle_region_is_state_religion_not_horde_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():has_region() and context:character():faction():state_religion() == "att_rel_pag_tengri" and context:character():region():majority_religion() == "att_rel_pag_tengri" and not context:character():faction():is_horde() and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_tengri_won_battle_region_is_state_religion_not_horde_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_statuette_of_tengri_han", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_tengri_won_battle_region_is_state_religion_rank_2_4 ]]--

function att_trig_general_tengri_won_battle_region_is_state_religion_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():has_region() and context:character():faction():state_religion() == "att_rel_pag_tengri" and context:character():region():majority_religion() == "att_rel_pag_tengri" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_tengri_won_battle_region_is_state_religion_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_statuette_of_eje", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_was_reinforcing_rank_2_4 ]]--

function att_trig_general_was_reinforcing_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and char_rank_between(context:character(), 2, 4))
end 

events.CharacterParticipatedAsSecondaryGeneralInBattle[#events.CharacterParticipatedAsSecondaryGeneralInBattle+1] =
function (context)
	if att_trig_general_was_reinforcing_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_chlamys", 30,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_was_reinforcing_rank_5_7 ]]--

function att_trig_general_was_reinforcing_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and char_rank_between(context:character(), 5, 7))
end 

events.CharacterParticipatedAsSecondaryGeneralInBattle[#events.CharacterParticipatedAsSecondaryGeneralInBattle+1] =
function (context)
	if att_trig_general_was_reinforcing_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_wolf_pelt", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_was_reinforcing_rank_8_10 ]]--

function att_trig_general_was_reinforcing_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and char_rank_between(context:character(), 8, 10))
end 

events.CharacterParticipatedAsSecondaryGeneralInBattle[#events.CharacterParticipatedAsSecondaryGeneralInBattle+1] =
function (context)
	if att_trig_general_was_reinforcing_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_altai_yurt", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_ambush_battle_rank_2_4 ]]--

function att_trig_general_won_ambush_battle_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:pending_battle():ambush_battle() and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_ambush_battle_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_sagum", 25,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_ambush_battle_rank_5_7 ]]--

function att_trig_general_won_ambush_battle_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:pending_battle():ambush_battle() and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_ambush_battle_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_paenula", 25,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_ambush_battle_rank_8_10 ]]--

function att_trig_general_won_ambush_battle_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:pending_battle():ambush_battle() and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_ambush_battle_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_pallium", 25,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_against_barbarians_rank_2_4 ]]--

function att_trig_general_won_battle_against_barbarians_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and fought_culture(context:character(), context:pending_battle(), "att_cult_barbarian") and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_against_barbarians_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_barbarian_turncoat", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_against_nomads_rank_2_4 ]]--

function att_trig_general_won_battle_against_nomads_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and fought_culture(context:character(), context:pending_battle(), "att_cult_nomadic") and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_against_nomads_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_hunnic_turncoat", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_against_romans_rank_2_4 ]]--

function att_trig_general_won_battle_against_romans_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and fought_culture(context:character(), context:pending_battle(), "att_cult_roman") and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_against_romans_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_roman_exile", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_against_sassanids_rank_2_4 ]]--

function att_trig_general_won_battle_against_sassanids_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and fought_culture(context:character(), context:pending_battle(), "att_cult_eastern") and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_against_sassanids_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_eastern_turncoat", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_at_sea_attacking_decisive_victory_rank_2_4 ]]--

function att_trig_general_won_battle_at_sea_attacking_decisive_victory_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and context:pending_battle():naval_battle() and context:pending_battle():attacker() == context:character() and context:pending_battle():attacker_battle_result() == "decisive_victory" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_at_sea_attacking_decisive_victory_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_seasoned_marine", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_at_sea_attacking_decisive_victory_rank_5_7 ]]--

function att_trig_general_won_battle_at_sea_attacking_decisive_victory_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and context:pending_battle():naval_battle() and context:pending_battle():attacker() == context:character() and context:pending_battle():attacker_battle_result() == "decisive_victory" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_at_sea_attacking_decisive_victory_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_garum", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_at_sea_attacking_decisive_victory_rank_8_10 ]]--

function att_trig_general_won_battle_at_sea_attacking_decisive_victory_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and context:pending_battle():naval_battle() and context:pending_battle():attacker() == context:character() and context:pending_battle():attacker_battle_result() == "decisive_victory" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_at_sea_attacking_decisive_victory_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_admirals_surgeon", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_at_sea_attacking_heroic_victory_rank_2_4 ]]--

function att_trig_general_won_battle_at_sea_attacking_heroic_victory_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and context:pending_battle():naval_battle() and context:pending_battle():attacker() == context:character() and context:pending_battle():attacker_battle_result() == "heroic_victory" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_at_sea_attacking_heroic_victory_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_big_sweaty_drummer", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_at_sea_attacking_heroic_victory_rank_8_10 ]]--

function att_trig_general_won_battle_at_sea_attacking_heroic_victory_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and context:pending_battle():naval_battle() and context:pending_battle():attacker() == context:character() and context:pending_battle():attacker_battle_result() == "heroic_victory" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_at_sea_attacking_heroic_victory_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_wine_amphora", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_at_sea_defending_close_victory_rank_8_10 ]]--

function att_trig_general_won_battle_at_sea_defending_close_victory_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and context:pending_battle():naval_battle() and not context:pending_battle():attacker() == context:character() and context:pending_battle():attacker_battle_result() == "close_victory" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_at_sea_defending_close_victory_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_olive_oil_amphora", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_at_sea_defending_decisive_victory_rank_5_7 ]]--

function att_trig_general_won_battle_at_sea_defending_decisive_victory_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and context:pending_battle():naval_battle() and not context:pending_battle():attacker() == context:character() and context:pending_battle():attacker_battle_result() == "decisive_victory" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_at_sea_defending_decisive_victory_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_master_of_archers", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_at_sea_defending_decisive_victory_rank_8_10 ]]--

function att_trig_general_won_battle_at_sea_defending_decisive_victory_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and context:pending_battle():naval_battle() and not context:pending_battle():attacker() == context:character() and context:pending_battle():attacker_battle_result() == "decisive_victory" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_at_sea_defending_decisive_victory_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_cilician_pirate", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_at_sea_defending_heroic_victory_rank_8_10 ]]--

function att_trig_general_won_battle_at_sea_defending_heroic_victory_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and context:pending_battle():naval_battle() and not context:pending_battle():attacker() == context:character() and context:pending_battle():attacker_battle_result() == "heroic_victory" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_at_sea_defending_heroic_victory_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_navigator", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_heavy_close_victory_rank_2_3 ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_heavy_close_victory_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "close_victory" and char_rank_between(context:character(), 2, 3))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_heavy_close_victory_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_perones", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_heavy_close_victory_rank_2_3_germanic_east ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_heavy_close_victory_rank_2_3_germanic_east_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "close_victory" and char_rank_between(context:character(), 2, 3)) and context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_heavy_close_victory_rank_2_3_germanic_east_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_aquilifer_slavs", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_heavy_close_victory_rank_4_6 ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_heavy_close_victory_rank_4_6_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "close_victory" and char_rank_between(context:character(), 4, 6))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_heavy_close_victory_rank_4_6_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_cornicularis", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_heavy_close_victory_rank_4_6_germanic_east ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_heavy_close_victory_rank_4_6_germanic_east_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "close_victory" and char_rank_between(context:character(), 4, 6)) and context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_heavy_close_victory_rank_4_6_germanic_east_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_heroic_companion_slavs", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_heavy_close_victory_rank_7_8 ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_heavy_close_victory_rank_7_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "close_victory" and char_rank_between(context:character(), 7, 8))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_heavy_close_victory_rank_7_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_stuffed_enemy", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_heavy_close_victory_rank_7_8_germanic_east ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_heavy_close_victory_rank_7_8_germanic_east_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "close_victory" and char_rank_between(context:character(), 7, 8)) and context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_heavy_close_victory_rank_7_8_germanic_east_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_sagittarius_slavs", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_heavy_close_victory_rank_9_10 ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_heavy_close_victory_rank_9_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "close_victory" and char_rank_between(context:character(), 9, 10))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_heavy_close_victory_rank_9_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_acinaces", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_heavy_close_victory_rank_9_10_germanic_east ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_heavy_close_victory_rank_9_10_germanic_east_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "close_victory" and char_rank_between(context:character(), 9, 10)) and context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_heavy_close_victory_rank_9_10_germanic_east_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_heroic_velite_slavs", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_heavy_decisive_victory_rank_10 ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_heavy_decisive_victory_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and context:character():rank() == 10)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_heavy_decisive_victory_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_crocea_mors", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_heavy_decisive_victory_rank_10_germanic_east ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_heavy_decisive_victory_rank_10_germanic_east_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and context:character():rank() == 10) and context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_heavy_decisive_victory_rank_10_germanic_east_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_military_engineer_slavs", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_heavy_decisive_victory_rank_2_3 ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_heavy_decisive_victory_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and char_rank_between(context:character(), 2, 3))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_heavy_decisive_victory_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_pugio", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_heavy_decisive_victory_rank_2_3_germanic_east ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_heavy_decisive_victory_rank_2_3_germanic_east_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and char_rank_between(context:character(), 2, 3)) and context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_heavy_decisive_victory_rank_2_3_germanic_east_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_master_of_archers_slavs", 10,  context)
		end
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_sp_item_slavs_axe_perun", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_heavy_decisive_victory_rank_4_5 ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_heavy_decisive_victory_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and char_rank_between(context:character(), 4, 5))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_heavy_decisive_victory_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_parma", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_heavy_decisive_victory_rank_4_5_germanic_east ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_heavy_decisive_victory_rank_4_5_germanic_east_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and char_rank_between(context:character(), 4, 5)) and context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_heavy_decisive_victory_rank_4_5_germanic_east_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_famous_warrior_slavs", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_heavy_decisive_victory_rank_6_7 ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_heavy_decisive_victory_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and char_rank_between(context:character(), 6, 7))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_heavy_decisive_victory_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_boar_skin_greaves", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_heavy_decisive_victory_rank_6_7_germanic_east ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_heavy_decisive_victory_rank_6_7_germanic_east_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and char_rank_between(context:character(), 6, 7)) and context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_heavy_decisive_victory_rank_6_7_germanic_east_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_sp_companion_slavs_servant_veles", 10,  context)
		end
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_heroic_principes_slavs", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_heavy_decisive_victory_rank_8 ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_heavy_decisive_victory_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and context:character():rank() == 8)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_heavy_decisive_victory_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_kontos", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_heavy_decisive_victory_rank_8_germanic_east ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_heavy_decisive_victory_rank_8_germanic_east_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and context:character():rank() == 8) and context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_heavy_decisive_victory_rank_8_germanic_east_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_bozkurt_slavs", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_heavy_decisive_victory_rank_9 ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_heavy_decisive_victory_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and context:character():rank() == 9)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_heavy_decisive_victory_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_heroic_principes", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_heavy_decisive_victory_rank_9_germanic_east ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_heavy_decisive_victory_rank_9_germanic_east_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and context:character():rank() == 9) and context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_heavy_decisive_victory_rank_9_germanic_east_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_ambitious_lanista_slavs", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_heavy_heroic_victory_rank_10 ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_heavy_heroic_victory_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and context:character():rank() == 10)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_heavy_heroic_victory_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_alexanders_sword", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_heavy_heroic_victory_rank_10_germanic_east ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_heavy_heroic_victory_rank_10_germanic_east_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and context:character():rank() == 10) and context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_heavy_heroic_victory_rank_10_germanic_east_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_rhodian_captain_of_slingers_slavs", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_heavy_heroic_victory_rank_2_3 ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_heavy_heroic_victory_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and char_rank_between(context:character(), 2, 3))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_heavy_heroic_victory_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_contubernalis", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_heavy_heroic_victory_rank_2_3_germanic_east ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_heavy_heroic_victory_rank_2_3_germanic_east_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and char_rank_between(context:character(), 2, 3)) and context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_heavy_heroic_victory_rank_2_3_germanic_east_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_hunnic_turncoat_slavs", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_heavy_heroic_victory_rank_4_5 ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_heavy_heroic_victory_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and char_rank_between(context:character(), 4, 5))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_heavy_heroic_victory_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_sica", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_heavy_heroic_victory_rank_4_5_germanic_east ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_heavy_heroic_victory_rank_4_5_germanic_east_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and char_rank_between(context:character(), 4, 5)) and context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_heavy_heroic_victory_rank_4_5_germanic_east_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_siege_engineer_slavs", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_heavy_heroic_victory_rank_6_7 ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_heavy_heroic_victory_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and char_rank_between(context:character(), 6, 7))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_heavy_heroic_victory_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_hasta", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_heavy_heroic_victory_rank_6_7_germanic_east ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_heavy_heroic_victory_rank_6_7_germanic_east_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and char_rank_between(context:character(), 6, 7)) and context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_heavy_heroic_victory_rank_6_7_germanic_east_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_mechanician_slavs", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_heavy_heroic_victory_rank_8_9 ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_heavy_heroic_victory_rank_8_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and char_rank_between(context:character(), 8, 9))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_heavy_heroic_victory_rank_8_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_heroic_warrior", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_heavy_heroic_victory_rank_8_9_germanic_east ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_heavy_heroic_victory_rank_8_9_germanic_east_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and char_rank_between(context:character(), 8, 9)) and context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_heavy_heroic_victory_rank_8_9_germanic_east_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_heroic_funditor_slavs", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_heavy_pyrrhic_victory_rank_10 ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_heavy_pyrrhic_victory_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "pyrrhic_victory" and context:character():rank() == 10)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_heavy_pyrrhic_victory_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_superior_lorica_hamata", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_heavy_pyrrhic_victory_rank_10_germanic_east ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_heavy_pyrrhic_victory_rank_10_germanic_east_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "pyrrhic_victory" and context:character():rank() == 10) and context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_heavy_pyrrhic_victory_rank_10_germanic_east_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_expert_tragularius_slavs", 10,  context)
		end
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_sp_companion_slavs_prophet_thunder", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_heavy_pyrrhic_victory_rank_2_3 ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_heavy_pyrrhic_victory_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "pyrrhic_victory" and char_rank_between(context:character(), 2, 3))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_heavy_pyrrhic_victory_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_ambitious_equestrian", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_heavy_pyrrhic_victory_rank_2_3_germanic_east ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_heavy_pyrrhic_victory_rank_2_3_germanic_east_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "pyrrhic_victory" and char_rank_between(context:character(), 2, 3)) and context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_heavy_pyrrhic_victory_rank_2_3_germanic_east_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_drillmaster_slavs", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_heavy_pyrrhic_victory_rank_4_5 ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_heavy_pyrrhic_victory_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "pyrrhic_victory" and char_rank_between(context:character(), 4, 5))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_heavy_pyrrhic_victory_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_superior_lorica_segmenta", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_heavy_pyrrhic_victory_rank_4_5_germanic_east ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_heavy_pyrrhic_victory_rank_4_5_germanic_east_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "pyrrhic_victory" and char_rank_between(context:character(), 4, 5)) and context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_heavy_pyrrhic_victory_rank_4_5_germanic_east_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_champion_slavs", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_heavy_pyrrhic_victory_rank_6_7 ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_heavy_pyrrhic_victory_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "pyrrhic_victory" and char_rank_between(context:character(), 6, 7))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_heavy_pyrrhic_victory_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_berber_horseman", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_heavy_pyrrhic_victory_rank_6_7_germanic_east ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_heavy_pyrrhic_victory_rank_6_7_germanic_east_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "pyrrhic_victory" and char_rank_between(context:character(), 6, 7)) and context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_heavy_pyrrhic_victory_rank_6_7_germanic_east_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_heroic_veteran_slavs", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_heavy_pyrrhic_victory_rank_8 ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_heavy_pyrrhic_victory_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "pyrrhic_victory" and context:character():rank() == 8)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_heavy_pyrrhic_victory_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_superior_lorica_squamata", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_heavy_pyrrhic_victory_rank_8_germanic_east ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_heavy_pyrrhic_victory_rank_8_germanic_east_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "pyrrhic_victory" and context:character():rank() == 8) and context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_heavy_pyrrhic_victory_rank_8_germanic_east_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_big_sweaty_drummer_slavs", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_heavy_pyrrhic_victory_rank_9 ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_heavy_pyrrhic_victory_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "pyrrhic_victory" and context:character():rank() == 9)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_heavy_pyrrhic_victory_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_berber_raider", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_heavy_pyrrhic_victory_rank_9_germanic_east ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_heavy_pyrrhic_victory_rank_9_germanic_east_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "pyrrhic_victory" and context:character():rank() == 9) and context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_heavy_pyrrhic_victory_rank_9_germanic_east_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_gallic_mercenary_captain_slavs", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_shock_close_victory_rank_10 ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_shock_close_victory_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_shk", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "close_victory" and context:character():rank() == 10)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_shock_close_victory_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_mercurys_talaria", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_shock_close_victory_rank_10_germanic_east ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_shock_close_victory_rank_10_germanic_east_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_shk", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "close_victory" and context:character():rank() == 10) and context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_shock_close_victory_rank_10_germanic_east_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_heroic_warrior_slavs", 10,  context)
		end
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_sp_companion_slavs_wolf_whisperer", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_shock_close_victory_rank_2_3 ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_shock_close_victory_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_shk", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "close_victory" and char_rank_between(context:character(), 2, 3))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_shock_close_victory_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_border_guardian", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_shock_close_victory_rank_2_3_germanic_east ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_shock_close_victory_rank_2_3_germanic_east_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_shk", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "close_victory" and char_rank_between(context:character(), 2, 3)) and context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_shock_close_victory_rank_2_3_germanic_east_impl(context) then
		if conditions.DateInRange(395, 900, context) then 
			effect.ancillary("att_sp_companion_slavs_disciple_mokosh", 10,  context)
		end
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_border_guardian_slavs", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_shock_close_victory_rank_4_5 ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_shock_close_victory_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_shk", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "close_victory" and char_rank_between(context:character(), 4, 5))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_shock_close_victory_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_dried_heart", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_shock_close_victory_rank_4_5_germanic_east ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_shock_close_victory_rank_4_5_germanic_east_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_shk", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "close_victory" and char_rank_between(context:character(), 4, 5)) and context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_shock_close_victory_rank_4_5_germanic_east_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_heroic_german_warrior_slavs", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_shock_close_victory_rank_6_7 ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_shock_close_victory_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_shk", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "close_victory" and char_rank_between(context:character(), 6, 7))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_shock_close_victory_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_draco", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_shock_close_victory_rank_6_7_germanic_east ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_shock_close_victory_rank_6_7_germanic_east_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_shk", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "close_victory" and char_rank_between(context:character(), 6, 7)) and context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_shock_close_victory_rank_6_7_germanic_east_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_cilician_pirate_slavs", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_shock_close_victory_rank_8 ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_shock_close_victory_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_shk", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "close_victory" and context:character():rank() == 8)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_shock_close_victory_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_calceus", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_shock_close_victory_rank_8_germanic_east ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_shock_close_victory_rank_8_germanic_east_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_shk", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "close_victory" and context:character():rank() == 8) and context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_shock_close_victory_rank_8_germanic_east_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_primipilares_slavs", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_shock_close_victory_rank_9 ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_shock_close_victory_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_shk", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "close_victory" and context:character():rank() == 9)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_shock_close_victory_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_pharmacopoeia", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_shock_close_victory_rank_9_germanic_east ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_shock_close_victory_rank_9_germanic_east_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_shk", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "close_victory" and context:character():rank() == 9) and context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_shock_close_victory_rank_9_germanic_east_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_mercenary_commander_slavs", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_shock_decisive_victory_rank_10 ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_shock_decisive_victory_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_shk", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and context:character():rank() == 10)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_shock_decisive_victory_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_dord", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_shock_decisive_victory_rank_10_germanic_east ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_shock_decisive_victory_rank_10_germanic_east_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_shk", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and context:character():rank() == 10) and context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_shock_decisive_victory_rank_10_germanic_east_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_campanian_mercenary_captain_slavs", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_shock_decisive_victory_rank_2_3 ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_shock_decisive_victory_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_shk", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and char_rank_between(context:character(), 2, 3))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_shock_decisive_victory_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_horseshoes", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_shock_decisive_victory_rank_2_3_germanic_east ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_shock_decisive_victory_rank_2_3_germanic_east_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_shk", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and char_rank_between(context:character(), 2, 3)) and context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_shock_decisive_victory_rank_2_3_germanic_east_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_seasoned_marine_slavs", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_shock_decisive_victory_rank_4_5 ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_shock_decisive_victory_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_shk", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and char_rank_between(context:character(), 4, 5))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_shock_decisive_victory_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_galloper", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_shock_decisive_victory_rank_4_5_germanic_east ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_shock_decisive_victory_rank_4_5_germanic_east_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_shk", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and char_rank_between(context:character(), 4, 5)) and context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_shock_decisive_victory_rank_4_5_germanic_east_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_military_tribune_slavs", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_shock_decisive_victory_rank_6_7 ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_shock_decisive_victory_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_shk", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and char_rank_between(context:character(), 6, 7))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_shock_decisive_victory_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_hunting_horn", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_shock_decisive_victory_rank_6_7_germanic_east ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_shock_decisive_victory_rank_6_7_germanic_east_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_shk", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and char_rank_between(context:character(), 6, 7)) and context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_shock_decisive_victory_rank_6_7_germanic_east_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_artillerist_slavs", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_shock_decisive_victory_rank_8 ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_shock_decisive_victory_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_shk", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and context:character():rank() == 8)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_shock_decisive_victory_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_steppe_saddle", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_shock_decisive_victory_rank_8_germanic_east ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_shock_decisive_victory_rank_8_germanic_east_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_shk", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and context:character():rank() == 8) and context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_shock_decisive_victory_rank_8_germanic_east_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_seasoned_marine_slavs", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_shock_decisive_victory_rank_9 ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_shock_decisive_victory_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_shk", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and context:character():rank() == 9)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_shock_decisive_victory_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_spangen_helmet", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_shock_decisive_victory_rank_9_germanic_east ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_shock_decisive_victory_rank_9_germanic_east_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_shk", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and context:character():rank() == 9) and context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_shock_decisive_victory_rank_9_germanic_east_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_seasoned_marine_slavs", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_shock_heroic_victory_rank_10 ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_shock_heroic_victory_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_shk", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and context:character():rank() == 10)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_shock_heroic_victory_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_scout", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_shock_heroic_victory_rank_10_germanic_east ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_shock_heroic_victory_rank_10_germanic_east_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_shk", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and context:character():rank() == 10) and context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_shock_heroic_victory_rank_10_germanic_east_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_seasoned_marine_slavs", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_shock_heroic_victory_rank_2_3 ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_shock_heroic_victory_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_shk", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and char_rank_between(context:character(), 2, 3))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_shock_heroic_victory_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_salpinx", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_shock_heroic_victory_rank_2_3_germanic_east ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_shock_heroic_victory_rank_2_3_germanic_east_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_shk", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and char_rank_between(context:character(), 2, 3)) and context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_shock_heroic_victory_rank_2_3_germanic_east_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_seasoned_marine_slavs", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_shock_heroic_victory_rank_4_5 ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_shock_heroic_victory_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_shk", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and char_rank_between(context:character(), 4, 5))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_shock_heroic_victory_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_onager_skin_greaves", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_shock_heroic_victory_rank_6_7 ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_shock_heroic_victory_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_shk", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and char_rank_between(context:character(), 6, 7))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_shock_heroic_victory_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_arabian_scout", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_shock_heroic_victory_rank_8 ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_shock_heroic_victory_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_shk", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and context:character():rank() == 8)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_shock_heroic_victory_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_shamshir", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_shock_heroic_victory_rank_9 ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_shock_heroic_victory_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_shk", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and context:character():rank() == 9)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_shock_heroic_victory_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_master_of_horse", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_shock_pyrrhic_victory_rank_10 ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_shock_pyrrhic_victory_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_shk", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "pyrrhic_victory" and context:character():rank() == 10)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_shock_pyrrhic_victory_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_toga_picta", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_shock_pyrrhic_victory_rank_2_3 ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_shock_pyrrhic_victory_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_shk", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "pyrrhic_victory" and char_rank_between(context:character(), 2, 3))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_shock_pyrrhic_victory_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_captain_of_horse", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_shock_pyrrhic_victory_rank_4_5 ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_shock_pyrrhic_victory_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_shk", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "pyrrhic_victory" and char_rank_between(context:character(), 4, 5))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_shock_pyrrhic_victory_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_champion", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_shock_pyrrhic_victory_rank_6_7 ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_shock_pyrrhic_victory_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_shk", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "pyrrhic_victory" and char_rank_between(context:character(), 6, 7))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_shock_pyrrhic_victory_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_cataphract_warrior", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_shock_pyrrhic_victory_rank_8 ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_shock_pyrrhic_victory_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_shk", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "pyrrhic_victory" and context:character():rank() == 8)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_shock_pyrrhic_victory_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_drillmaster", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_melee_shock_pyrrhic_victory_rank_9 ]]--

function att_trig_general_won_battle_with_army_cavalry_melee_shock_pyrrhic_victory_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_shk", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "pyrrhic_victory" and context:character():rank() == 9)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_melee_shock_pyrrhic_victory_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_wolf_skin_greaves", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_ranged_close_victory_rank_10 ]]--

function att_trig_general_won_battle_with_army_cavalry_ranged_close_victory_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mis", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "close_victory" and context:character():rank() == 10)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_ranged_close_victory_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_szarv_bow", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_ranged_close_victory_rank_2_3 ]]--

function att_trig_general_won_battle_with_army_cavalry_ranged_close_victory_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mis", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "close_victory" and char_rank_between(context:character(), 2, 3))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_ranged_close_victory_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_sarissa", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_ranged_close_victory_rank_4_5 ]]--

function att_trig_general_won_battle_with_army_cavalry_ranged_close_victory_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mis", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "close_victory" and char_rank_between(context:character(), 4, 5))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_ranged_close_victory_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_ibex_skin_hat", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_ranged_close_victory_rank_6_7 ]]--

function att_trig_general_won_battle_with_army_cavalry_ranged_close_victory_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mis", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "close_victory" and char_rank_between(context:character(), 6, 7))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_ranged_close_victory_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_british_scout", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_ranged_close_victory_rank_8 ]]--

function att_trig_general_won_battle_with_army_cavalry_ranged_close_victory_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mis", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "close_victory" and context:character():rank() == 8)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_ranged_close_victory_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_linen_tunic", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_ranged_close_victory_rank_9 ]]--

function att_trig_general_won_battle_with_army_cavalry_ranged_close_victory_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mis", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "close_victory" and context:character():rank() == 9)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_ranged_close_victory_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_local_guides", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_ranged_decisive_victory_rank_10 ]]--

function att_trig_general_won_battle_with_army_cavalry_ranged_decisive_victory_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mis", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and context:character():rank() == 10)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_ranged_decisive_victory_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_spear_of_woden", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_ranged_decisive_victory_rank_2_3 ]]--

function att_trig_general_won_battle_with_army_cavalry_ranged_decisive_victory_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mis", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and char_rank_between(context:character(), 2, 3))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_ranged_decisive_victory_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_recurve_bow", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_ranged_decisive_victory_rank_4_5 ]]--

function att_trig_general_won_battle_with_army_cavalry_ranged_decisive_victory_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mis", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and char_rank_between(context:character(), 4, 5))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_ranged_decisive_victory_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_silver_gilt_horse_harness", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_ranged_decisive_victory_rank_6_7 ]]--

function att_trig_general_won_battle_with_army_cavalry_ranged_decisive_victory_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mis", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and char_rank_between(context:character(), 6, 7))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_ranged_decisive_victory_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_pelte", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_ranged_decisive_victory_rank_8 ]]--

function att_trig_general_won_battle_with_army_cavalry_ranged_decisive_victory_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mis", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and context:character():rank() == 8)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_ranged_decisive_victory_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_helmet_plumes", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_ranged_decisive_victory_rank_9 ]]--

function att_trig_general_won_battle_with_army_cavalry_ranged_decisive_victory_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mis", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and context:character():rank() == 9)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_ranged_decisive_victory_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_paludamentum", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_ranged_heroic_victory_rank_10 ]]--

function att_trig_general_won_battle_with_army_cavalry_ranged_heroic_victory_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mis", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and context:character():rank() == 10)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_ranged_heroic_victory_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_ancile", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_ranged_heroic_victory_rank_2_3 ]]--

function att_trig_general_won_battle_with_army_cavalry_ranged_heroic_victory_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mis", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and char_rank_between(context:character(), 2, 3))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_ranged_heroic_victory_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_horse_trainer", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_ranged_heroic_victory_rank_4_5 ]]--

function att_trig_general_won_battle_with_army_cavalry_ranged_heroic_victory_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mis", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and char_rank_between(context:character(), 4, 5))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_ranged_heroic_victory_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_focale", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_ranged_heroic_victory_rank_6_7 ]]--

function att_trig_general_won_battle_with_army_cavalry_ranged_heroic_victory_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mis", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and char_rank_between(context:character(), 6, 7))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_ranged_heroic_victory_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_clavus_angustus", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_ranged_heroic_victory_rank_8 ]]--

function att_trig_general_won_battle_with_army_cavalry_ranged_heroic_victory_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mis", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and context:character():rank() == 8)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_ranged_heroic_victory_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_wooden_lathed_bow", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_ranged_heroic_victory_rank_9 ]]--

function att_trig_general_won_battle_with_army_cavalry_ranged_heroic_victory_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mis", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and context:character():rank() == 9)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_ranged_heroic_victory_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_dahae_tribesman", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_ranged_pyrrhic_victory_rank_10 ]]--

function att_trig_general_won_battle_with_army_cavalry_ranged_pyrrhic_victory_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mis", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "pyrrhic_victory" and context:character():rank() == 10)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_ranged_pyrrhic_victory_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_primipilares", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_ranged_pyrrhic_victory_rank_2_3 ]]--

function att_trig_general_won_battle_with_army_cavalry_ranged_pyrrhic_victory_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mis", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "pyrrhic_victory" and char_rank_between(context:character(), 2, 3))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_ranged_pyrrhic_victory_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_drinking_companion", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_ranged_pyrrhic_victory_rank_4_5 ]]--

function att_trig_general_won_battle_with_army_cavalry_ranged_pyrrhic_victory_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mis", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "pyrrhic_victory" and char_rank_between(context:character(), 4, 5))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_ranged_pyrrhic_victory_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_merchant_adventurer", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_ranged_pyrrhic_victory_rank_6_7 ]]--

function att_trig_general_won_battle_with_army_cavalry_ranged_pyrrhic_victory_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mis", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "pyrrhic_victory" and char_rank_between(context:character(), 6, 7))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_ranged_pyrrhic_victory_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_desert_scout", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_ranged_pyrrhic_victory_rank_8_9 ]]--

function att_trig_general_won_battle_with_army_cavalry_ranged_pyrrhic_victory_rank_8_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mis", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "pyrrhic_victory" and char_rank_between(context:character(), 8, 9))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_ranged_pyrrhic_victory_rank_8_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_intrepid_explorer", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_cavalry_ranged_roman_close_victory_rank_5_7 ]]--

function att_trig_general_won_battle_with_army_cavalry_ranged_roman_close_victory_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("cav_mis", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "close_victory" and char_rank_between(context:character(), 5, 7) and context:character():faction():culture() == "att_cult_roman")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_cavalry_ranged_roman_close_victory_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_aquilifer", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_elephants_close_victory_rank_2_4 ]]--

function att_trig_general_won_battle_with_army_elephants_close_victory_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("elph", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "close_victory" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_elephants_close_victory_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_elephant_plate_armour", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_elephants_close_victory_rank_5_7 ]]--

function att_trig_general_won_battle_with_army_elephants_close_victory_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("elph", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "close_victory" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_elephants_close_victory_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_chisel", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_elephants_close_victory_rank_8_10 ]]--

function att_trig_general_won_battle_with_army_elephants_close_victory_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("elph", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "close_victory" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_elephants_close_victory_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_howdah", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_elephants_decisive_victory_rank_2_4 ]]--

function att_trig_general_won_battle_with_army_elephants_decisive_victory_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("elph", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_elephants_decisive_victory_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_ankusha", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_elephants_decisive_victory_rank_5_7 ]]--

function att_trig_general_won_battle_with_army_elephants_decisive_victory_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("elph", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_elephants_decisive_victory_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_animal_dealer", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_elephants_decisive_victory_rank_8_10 ]]--

function att_trig_general_won_battle_with_army_elephants_decisive_victory_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("elph", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_elephants_decisive_victory_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_ivory_drinking_bowl", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_elephants_heroic_victory_rank_2_4 ]]--

function att_trig_general_won_battle_with_army_elephants_heroic_victory_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("elph", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_elephants_heroic_victory_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_elephant_driver", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_elephants_heroic_victory_rank_5_7 ]]--

function att_trig_general_won_battle_with_army_elephants_heroic_victory_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("elph", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_elephants_heroic_victory_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_silver_tusk_swords", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_elephants_heroic_victory_rank_8_10 ]]--

function att_trig_general_won_battle_with_army_elephants_heroic_victory_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("elph", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_elephants_heroic_victory_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_beastmaster", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_infantry_melee_close_victory_rank_2_4 ]]--

function att_trig_general_won_battle_with_army_infantry_melee_close_victory_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("inf_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "close_victory" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_infantry_melee_close_victory_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_heroic_german_warrior", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_infantry_melee_close_victory_rank_5_7 ]]--

function att_trig_general_won_battle_with_army_infantry_melee_close_victory_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("inf_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "close_victory" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_infantry_melee_close_victory_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_battlefield_runner", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_infantry_melee_close_victory_rank_8_10 ]]--

function att_trig_general_won_battle_with_army_infantry_melee_close_victory_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("inf_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "close_victory" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_infantry_melee_close_victory_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_noble_steed", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_infantry_melee_decisive_victory_rank_2_4 ]]--

function att_trig_general_won_battle_with_army_infantry_melee_decisive_victory_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("inf_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_infantry_melee_decisive_victory_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_cheires", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_infantry_melee_decisive_victory_rank_5_7 ]]--

function att_trig_general_won_battle_with_army_infantry_melee_decisive_victory_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("inf_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_infantry_melee_decisive_victory_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_chainmail_shirt", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_infantry_melee_decisive_victory_rank_8_10 ]]--

function att_trig_general_won_battle_with_army_infantry_melee_decisive_victory_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("inf_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_infantry_melee_decisive_victory_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_cuirass_of_the_moon_people", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_infantry_melee_heroic_victory_rank_2_4 ]]--

function att_trig_general_won_battle_with_army_infantry_melee_heroic_victory_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("inf_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_infantry_melee_heroic_victory_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_rhomphaia", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_infantry_melee_heroic_victory_rank_5_7 ]]--

function att_trig_general_won_battle_with_army_infantry_melee_heroic_victory_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("inf_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_infantry_melee_heroic_victory_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_advocate", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_infantry_melee_heroic_victory_rank_8_10 ]]--

function att_trig_general_won_battle_with_army_infantry_melee_heroic_victory_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("inf_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_infantry_melee_heroic_victory_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_heroic_companion", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_infantry_melee_pikes_close_victory_rank_2_4 ]]--

function att_trig_general_won_battle_with_army_infantry_melee_pikes_close_victory_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("inf_pik", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "close_victory" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_infantry_melee_pikes_close_victory_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_ancient_warrior", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_infantry_melee_pikes_close_victory_rank_5_7 ]]--

function att_trig_general_won_battle_with_army_infantry_melee_pikes_close_victory_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("inf_pik", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "close_victory" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_infantry_melee_pikes_close_victory_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_sampsera", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_infantry_melee_pikes_close_victory_rank_8_10 ]]--

function att_trig_general_won_battle_with_army_infantry_melee_pikes_close_victory_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("inf_pik", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "close_victory" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_infantry_melee_pikes_close_victory_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_caliburnus", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_infantry_melee_pikes_decisive_victory_rank_2_4 ]]--

function att_trig_general_won_battle_with_army_infantry_melee_pikes_decisive_victory_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("inf_pik", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_infantry_melee_pikes_decisive_victory_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_barley_rations", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_infantry_melee_pikes_decisive_victory_rank_5_7 ]]--

function att_trig_general_won_battle_with_army_infantry_melee_pikes_decisive_victory_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("inf_pik", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_infantry_melee_pikes_decisive_victory_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_famous_warrior", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_infantry_melee_pikes_decisive_victory_rank_8_10 ]]--

function att_trig_general_won_battle_with_army_infantry_melee_pikes_decisive_victory_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("inf_pik", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_infantry_melee_pikes_decisive_victory_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_legionary_capsa", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_infantry_melee_pikes_heroic_victory_rank_2_4 ]]--

function att_trig_general_won_battle_with_army_infantry_melee_pikes_heroic_victory_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("inf_pik", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_infantry_melee_pikes_heroic_victory_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_ambitious_lanista", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_infantry_melee_pikes_heroic_victory_rank_5_7 ]]--

function att_trig_general_won_battle_with_army_infantry_melee_pikes_heroic_victory_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("inf_pik", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_infantry_melee_pikes_heroic_victory_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_bashlyk", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_infantry_melee_pikes_heroic_victory_rank_8_10 ]]--

function att_trig_general_won_battle_with_army_infantry_melee_pikes_heroic_victory_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("inf_pik", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_infantry_melee_pikes_heroic_victory_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_heroic_veteran", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_infantry_melee_spear_decisive_victory_rank_2_4 ]]--

function att_trig_general_won_battle_with_army_infantry_melee_spear_decisive_victory_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("inf_spr", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_infantry_melee_spear_decisive_victory_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_pankration_gloves", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_infantry_melee_spear_decisive_victory_rank_5_7 ]]--

function att_trig_general_won_battle_with_army_infantry_melee_spear_decisive_victory_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("inf_spr", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_infantry_melee_spear_decisive_victory_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_legionary_patera", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_infantry_melee_spear_decisive_victory_rank_8_10 ]]--

function att_trig_general_won_battle_with_army_infantry_melee_spear_decisive_victory_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("inf_spr", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_infantry_melee_spear_decisive_victory_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_prosthetic_hand", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_infantry_melee_spear_heroic_victory_rank_2_4 ]]--

function att_trig_general_won_battle_with_army_infantry_melee_spear_heroic_victory_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("inf_spr", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_infantry_melee_spear_heroic_victory_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_diadem", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_infantry_melee_spear_heroic_victory_rank_5_7 ]]--

function att_trig_general_won_battle_with_army_infantry_melee_spear_heroic_victory_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("inf_spr", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_infantry_melee_spear_heroic_victory_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_tiara", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_infantry_melee_spear_heroic_victory_rank_8_10 ]]--

function att_trig_general_won_battle_with_army_infantry_melee_spear_heroic_victory_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("inf_spr", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_infantry_melee_spear_heroic_victory_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_farr", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_infantry_ranged_close_victory_rank_10 ]]--

function att_trig_general_won_battle_with_army_infantry_ranged_close_victory_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("inf_mis", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "close_victory" and context:character():rank() == 10)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_infantry_ranged_close_victory_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_fines_box", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_infantry_ranged_close_victory_rank_2_3 ]]--

function att_trig_general_won_battle_with_army_infantry_ranged_close_victory_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("inf_mis", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "close_victory" and char_rank_between(context:character(), 2, 3))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_infantry_ranged_close_victory_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_slave_trader", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_infantry_ranged_close_victory_rank_4_5 ]]--

function att_trig_general_won_battle_with_army_infantry_ranged_close_victory_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("inf_mis", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "close_victory" and char_rank_between(context:character(), 4, 5))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_infantry_ranged_close_victory_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_eran_anbaraghbad_uniform", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_infantry_ranged_close_victory_rank_6_7 ]]--

function att_trig_general_won_battle_with_army_infantry_ranged_close_victory_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("inf_mis", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "close_victory" and char_rank_between(context:character(), 6, 7))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_infantry_ranged_close_victory_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_flagrum", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_infantry_ranged_close_victory_rank_8_9 ]]--

function att_trig_general_won_battle_with_army_infantry_ranged_close_victory_rank_8_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("inf_mis", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "close_victory" and char_rank_between(context:character(), 8, 9))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_infantry_ranged_close_victory_rank_8_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_linen_breeches", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_infantry_ranged_decisive_victory_rank_10 ]]--

function att_trig_general_won_battle_with_army_infantry_ranged_decisive_victory_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("inf_mis", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and context:character():rank() == 10)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_infantry_ranged_decisive_victory_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_cross_gartered_leggings", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_infantry_ranged_decisive_victory_rank_2_3 ]]--

function att_trig_general_won_battle_with_army_infantry_ranged_decisive_victory_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("inf_mis", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and char_rank_between(context:character(), 2, 3))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_infantry_ranged_decisive_victory_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_fustis", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_infantry_ranged_decisive_victory_rank_4_5 ]]--

function att_trig_general_won_battle_with_army_infantry_ranged_decisive_victory_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("inf_mis", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and char_rank_between(context:character(), 4, 5))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_infantry_ranged_decisive_victory_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_sagittarius", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_infantry_ranged_decisive_victory_rank_6_7 ]]--

function att_trig_general_won_battle_with_army_infantry_ranged_decisive_victory_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("inf_mis", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and char_rank_between(context:character(), 6, 7))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_infantry_ranged_decisive_victory_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_rhodian_captain_of_slingers", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_infantry_ranged_decisive_victory_rank_8_9 ]]--

function att_trig_general_won_battle_with_army_infantry_ranged_decisive_victory_rank_8_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("inf_mis", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and char_rank_between(context:character(), 8, 9))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_infantry_ranged_decisive_victory_rank_8_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_kamandaran_shield", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_infantry_ranged_heroic_victory_rank_10 ]]--

function att_trig_general_won_battle_with_army_infantry_ranged_heroic_victory_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("inf_mis", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and context:character():rank() == 10)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_infantry_ranged_heroic_victory_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_heroic_funditor", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_infantry_ranged_heroic_victory_rank_2_3 ]]--

function att_trig_general_won_battle_with_army_infantry_ranged_heroic_victory_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("inf_mis", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and char_rank_between(context:character(), 2, 3))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_infantry_ranged_heroic_victory_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_bracae", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_infantry_ranged_heroic_victory_rank_4_5 ]]--

function att_trig_general_won_battle_with_army_infantry_ranged_heroic_victory_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("inf_mis", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and char_rank_between(context:character(), 4, 5))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_infantry_ranged_heroic_victory_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_back_quiver", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_infantry_ranged_heroic_victory_rank_6_7 ]]--

function att_trig_general_won_battle_with_army_infantry_ranged_heroic_victory_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("inf_mis", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and char_rank_between(context:character(), 6, 7))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_infantry_ranged_heroic_victory_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_military_tribune", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_infantry_ranged_heroic_victory_rank_8 ]]--

function att_trig_general_won_battle_with_army_infantry_ranged_heroic_victory_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("inf_mis", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and context:character():rank() == 8)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_infantry_ranged_heroic_victory_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_belt_quiver", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_infantry_ranged_heroic_victory_rank_9 ]]--

function att_trig_general_won_battle_with_army_infantry_ranged_heroic_victory_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("inf_mis", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and context:character():rank() == 9)
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_infantry_ranged_heroic_victory_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_heroic_velite", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_infantry_ranged_pyrrhic_victory_rank_2_4 ]]--

function att_trig_general_won_battle_with_army_infantry_ranged_pyrrhic_victory_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("inf_mis", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "pyrrhic_victory" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_infantry_ranged_pyrrhic_victory_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_composite_bow", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_infantry_ranged_pyrrhic_victory_rank_5_7 ]]--

function att_trig_general_won_battle_with_army_infantry_ranged_pyrrhic_victory_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("inf_mis", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "pyrrhic_victory" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_infantry_ranged_pyrrhic_victory_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_parthian_bow", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_infantry_ranged_pyrrhic_victory_rank_8_10 ]]--

function att_trig_general_won_battle_with_army_infantry_ranged_pyrrhic_victory_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("inf_mis", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "pyrrhic_victory" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_infantry_ranged_pyrrhic_victory_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_ground_quiver", 50,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_siege_artillery_close_victory_rank_2_4 ]]--

function att_trig_general_won_battle_with_army_siege_artillery_close_victory_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("art_fld", context:character():military_force():unit_list()) >= 0.1 and player_battle_result(context:character(), context:pending_battle()) == "close_victory" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_siege_artillery_close_victory_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_mantlets", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_siege_artillery_close_victory_rank_5_7 ]]--

function att_trig_general_won_battle_with_army_siege_artillery_close_victory_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("art_fld", context:character():military_force():unit_list()) >= 0.1 and player_battle_result(context:character(), context:pending_battle()) == "close_victory" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_siege_artillery_close_victory_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_sinew_springs", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_siege_artillery_close_victory_rank_8_10 ]]--

function att_trig_general_won_battle_with_army_siege_artillery_close_victory_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("art_fld", context:character():military_force():unit_list()) >= 0.1 and player_battle_result(context:character(), context:pending_battle()) == "close_victory" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_siege_artillery_close_victory_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_pulleys", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_siege_artillery_decisive_victory_rank_2_4 ]]--

function att_trig_general_won_battle_with_army_siege_artillery_decisive_victory_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("art_fld", context:character():military_force():unit_list()) >= 0.1 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_siege_artillery_decisive_victory_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_woodworker", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_siege_artillery_decisive_victory_rank_5_7 ]]--

function att_trig_general_won_battle_with_army_siege_artillery_decisive_victory_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("art_fld", context:character():military_force():unit_list()) >= 0.1 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_siege_artillery_decisive_victory_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_expert_tragularius", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_siege_artillery_decisive_victory_rank_8_10 ]]--

function att_trig_general_won_battle_with_army_siege_artillery_decisive_victory_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("art_fld", context:character():military_force():unit_list()) >= 0.1 and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_siege_artillery_decisive_victory_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_mechanician", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_siege_artillery_heroic_victory_rank_2_4 ]]--

function att_trig_general_won_battle_with_army_siege_artillery_heroic_victory_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("art_fld", context:character():military_force():unit_list()) >= 0.1 and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_siege_artillery_heroic_victory_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_ballistarii_iuniores_uniform", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_siege_artillery_heroic_victory_rank_5_7 ]]--

function att_trig_general_won_battle_with_army_siege_artillery_heroic_victory_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("art_fld", context:character():military_force():unit_list()) >= 0.1 and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_siege_artillery_heroic_victory_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_ballistarii_seniores_uniform", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_army_siege_artillery_heroic_victory_rank_8_10 ]]--

function att_trig_general_won_battle_with_army_siege_artillery_heroic_victory_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("art_fld", context:character():military_force():unit_list()) >= 0.1 and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_army_siege_artillery_heroic_victory_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_balistarii_theodosiasci_uniform", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_mercenaries_close_victory_rank_2_4 ]]--

function att_trig_general_won_battle_with_mercenaries_close_victory_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():military_force():contains_mercenaries() and player_battle_result(context:character(), context:pending_battle()) == "close_victory" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_mercenaries_close_victory_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_golden_arm_ring", 15,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_mercenaries_close_victory_rank_5_7 ]]--

function att_trig_general_won_battle_with_mercenaries_close_victory_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():military_force():contains_mercenaries() and player_battle_result(context:character(), context:pending_battle()) == "close_victory" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_mercenaries_close_victory_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_gold_buckle", 15,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_mercenaries_close_victory_rank_8_10 ]]--

function att_trig_general_won_battle_with_mercenaries_close_victory_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():military_force():contains_mercenaries() and player_battle_result(context:character(), context:pending_battle()) == "close_victory" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_mercenaries_close_victory_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_laeti", 15,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_mercenaries_decisive_victory_rank_2_4 ]]--

function att_trig_general_won_battle_with_mercenaries_decisive_victory_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():military_force():contains_mercenaries() and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_mercenaries_decisive_victory_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_equipment_contract", 15,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_mercenaries_decisive_victory_rank_5_7 ]]--

function att_trig_general_won_battle_with_mercenaries_decisive_victory_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():military_force():contains_mercenaries() and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_mercenaries_decisive_victory_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_foedus", 15,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_mercenaries_decisive_victory_rank_8_10 ]]--

function att_trig_general_won_battle_with_mercenaries_decisive_victory_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():military_force():contains_mercenaries() and player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_mercenaries_decisive_victory_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_drinking_goblet", 15,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_mercenaries_heroic_victory_rank_2_4 ]]--

function att_trig_general_won_battle_with_mercenaries_heroic_victory_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():military_force():contains_mercenaries() and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_mercenaries_heroic_victory_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_gallic_mercenary_captain", 15,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_mercenaries_heroic_victory_rank_5_7 ]]--

function att_trig_general_won_battle_with_mercenaries_heroic_victory_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():military_force():contains_mercenaries() and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_mercenaries_heroic_victory_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_campanian_mercenary_captain", 15,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_won_battle_with_mercenaries_heroic_victory_rank_8_10 ]]--

function att_trig_general_won_battle_with_mercenaries_heroic_victory_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():military_force():contains_mercenaries() and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_won_battle_with_mercenaries_heroic_victory_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_mercenary_commander", 15,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_wounded_rank_2_4 ]]--

function att_trig_general_wounded_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and char_rank_between(context:character(), 2, 4))
end 

events.CharacterWoundedInAssassinationAttempt[#events.CharacterWoundedInAssassinationAttempt+1] =
function (context)
	if att_trig_general_wounded_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_healer", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_zoroastrian_won_battle_region_is_state_religion_not_horde_rank_2_4 ]]--

function att_trig_general_zoroastrian_won_battle_region_is_state_religion_not_horde_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():has_region() and context:character():faction():state_religion() == "att_rel_east_zoroastrian" and context:character():region():majority_religion() == "att_rel_east_zoroastrian" and not context:character():faction():is_horde() and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_zoroastrian_won_battle_region_is_state_religion_not_horde_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_haoma_plant", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_zoroastrian_won_battle_region_is_state_religion_not_horde_rank_8_10 ]]--

function att_trig_general_zoroastrian_won_battle_region_is_state_religion_not_horde_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():has_region() and context:character():faction():state_religion() == "att_rel_east_zoroastrian" and context:character():region():majority_religion() == "att_rel_east_zoroastrian" and not context:character():faction():is_horde() and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_zoroastrian_won_battle_region_is_state_religion_not_horde_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_fire_vessel", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_general_zoroastrian_won_battle_region_is_state_religion_rank_2_4 ]]--

function att_trig_general_zoroastrian_won_battle_region_is_state_religion_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():has_region() and context:character():faction():state_religion() == "att_rel_east_zoroastrian" and context:character():region():majority_religion() == "att_rel_east_zoroastrian" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if att_trig_general_zoroastrian_won_battle_region_is_state_religion_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_burning_glass", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_arian_not_horde_rank_10 ]]--

function att_trig_governor_constructed_building_arian_not_horde_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_chr_arian" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 10)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_arian_not_horde_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_arian_disciple", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_arian_not_horde_rank_2 ]]--

function att_trig_governor_constructed_building_arian_not_horde_rank_2_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_chr_arian" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 2)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_arian_not_horde_rank_2_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_arian_zone", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_arian_not_horde_rank_3 ]]--

function att_trig_governor_constructed_building_arian_not_horde_rank_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_chr_arian" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 3)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_arian_not_horde_rank_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_arian_lector", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_arian_not_horde_rank_4 ]]--

function att_trig_governor_constructed_building_arian_not_horde_rank_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_chr_arian" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 4)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_arian_not_horde_rank_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_arian_convert", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_arian_not_horde_rank_5 ]]--

function att_trig_governor_constructed_building_arian_not_horde_rank_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_chr_arian" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 5)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_arian_not_horde_rank_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_arian_episcopal_gloves", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_arian_not_horde_rank_6 ]]--

function att_trig_governor_constructed_building_arian_not_horde_rank_6_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_chr_arian" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 6)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_arian_not_horde_rank_6_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_arian_follower", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_arian_not_horde_rank_7 ]]--

function att_trig_governor_constructed_building_arian_not_horde_rank_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_chr_arian" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 7)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_arian_not_horde_rank_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_arian_deacon", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_arian_not_horde_rank_8 ]]--

function att_trig_governor_constructed_building_arian_not_horde_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_chr_arian" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 8)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_arian_not_horde_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_arian_ecclesiastical_ring", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_arian_not_horde_rank_9 ]]--

function att_trig_governor_constructed_building_arian_not_horde_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_chr_arian" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 9)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_arian_not_horde_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_arian_presbyter", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_catholic_not_horde_rank_10 ]]--

function att_trig_governor_constructed_building_catholic_not_horde_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_chr_catholic" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 10)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_catholic_not_horde_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_catholic_disciple", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_catholic_not_horde_rank_2 ]]--

function att_trig_governor_constructed_building_catholic_not_horde_rank_2_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_chr_catholic" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 2)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_catholic_not_horde_rank_2_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_catholic_zone", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_catholic_not_horde_rank_3 ]]--

function att_trig_governor_constructed_building_catholic_not_horde_rank_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_chr_catholic" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 3)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_catholic_not_horde_rank_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_stylite", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_catholic_not_horde_rank_4 ]]--

function att_trig_governor_constructed_building_catholic_not_horde_rank_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_chr_catholic" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 4)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_catholic_not_horde_rank_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_catholic_convert", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_catholic_not_horde_rank_5 ]]--

function att_trig_governor_constructed_building_catholic_not_horde_rank_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_chr_catholic" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 5)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_catholic_not_horde_rank_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_catholic_episcopal_gloves", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_catholic_not_horde_rank_6 ]]--

function att_trig_governor_constructed_building_catholic_not_horde_rank_6_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_chr_catholic" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 6)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_catholic_not_horde_rank_6_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_parabalanus", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_catholic_not_horde_rank_7 ]]--

function att_trig_governor_constructed_building_catholic_not_horde_rank_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_chr_catholic" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 7)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_catholic_not_horde_rank_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_catholic_follower", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_catholic_not_horde_rank_8 ]]--

function att_trig_governor_constructed_building_catholic_not_horde_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_chr_catholic" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 8)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_catholic_not_horde_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_catholic_ecclesiastical_ring", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_catholic_not_horde_rank_9 ]]--

function att_trig_governor_constructed_building_catholic_not_horde_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_chr_catholic" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 9)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_catholic_not_horde_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_rabban", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_celtic_not_horde_rank_10 ]]--

function att_trig_governor_constructed_building_celtic_not_horde_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_pag_celtic" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 10)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_celtic_not_horde_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_celtic_disciple", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_celtic_not_horde_rank_2 ]]--

function att_trig_governor_constructed_building_celtic_not_horde_rank_2_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_pag_celtic" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 2)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_celtic_not_horde_rank_2_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_celtic_travellers_robes", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_celtic_not_horde_rank_3 ]]--

function att_trig_governor_constructed_building_celtic_not_horde_rank_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_pag_celtic" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 3)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_celtic_not_horde_rank_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_druid", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_celtic_not_horde_rank_4 ]]--

function att_trig_governor_constructed_building_celtic_not_horde_rank_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_pag_celtic" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 4)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_celtic_not_horde_rank_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_celtic_convert", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_celtic_not_horde_rank_5 ]]--

function att_trig_governor_constructed_building_celtic_not_horde_rank_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_pag_celtic" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 5)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_celtic_not_horde_rank_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_celtic_sacrificial_robes", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_celtic_not_horde_rank_6 ]]--

function att_trig_governor_constructed_building_celtic_not_horde_rank_6_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_pag_celtic" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 6)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_celtic_not_horde_rank_6_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_druidic_shaman", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_celtic_not_horde_rank_7 ]]--

function att_trig_governor_constructed_building_celtic_not_horde_rank_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_pag_celtic" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 7)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_celtic_not_horde_rank_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_celtic_follower", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_celtic_not_horde_rank_8 ]]--

function att_trig_governor_constructed_building_celtic_not_horde_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_pag_celtic" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 8)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_celtic_not_horde_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_celtic_festival_robes", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_celtic_not_horde_rank_9 ]]--

function att_trig_governor_constructed_building_celtic_not_horde_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_pag_celtic" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 9)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_celtic_not_horde_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_priest_of_teutatis", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_germanic_not_horde_rank_10 ]]--

function att_trig_governor_constructed_building_germanic_not_horde_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_pag_germanic" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 10)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_germanic_not_horde_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_pagan_disciple", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_germanic_not_horde_rank_2 ]]--

function att_trig_governor_constructed_building_germanic_not_horde_rank_2_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_pag_germanic" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 2)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_germanic_not_horde_rank_2_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_germanic_travellers_robes", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_germanic_not_horde_rank_3 ]]--

function att_trig_governor_constructed_building_germanic_not_horde_rank_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_pag_germanic" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 3)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_germanic_not_horde_rank_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_priest_of_donar", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_germanic_not_horde_rank_4 ]]--

function att_trig_governor_constructed_building_germanic_not_horde_rank_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_pag_germanic" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 4)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_germanic_not_horde_rank_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_pagan_convert", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_germanic_not_horde_rank_5 ]]--

function att_trig_governor_constructed_building_germanic_not_horde_rank_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_pag_germanic" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 5)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_germanic_not_horde_rank_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_germanic_sacrificial_robes", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_germanic_not_horde_rank_6 ]]--

function att_trig_governor_constructed_building_germanic_not_horde_rank_6_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_pag_germanic" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 6)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_germanic_not_horde_rank_6_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_priestess_of_freyja", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_germanic_not_horde_rank_7 ]]--

function att_trig_governor_constructed_building_germanic_not_horde_rank_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_pag_germanic" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 7)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_germanic_not_horde_rank_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_pagan_follower", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_germanic_not_horde_rank_8 ]]--

function att_trig_governor_constructed_building_germanic_not_horde_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_pag_germanic" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 8)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_germanic_not_horde_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_germanic_festival_robes", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_germanic_not_horde_rank_9 ]]--

function att_trig_governor_constructed_building_germanic_not_horde_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_pag_germanic" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 9)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_germanic_not_horde_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_priest_of_woden", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_greco_roman_not_horde_rank_10 ]]--

function att_trig_governor_constructed_building_greco_roman_not_horde_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_pag_roman" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 10)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_greco_roman_not_horde_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_greco_roman_festival_robes", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_greco_roman_not_horde_rank_2 ]]--

function att_trig_governor_constructed_building_greco_roman_not_horde_rank_2_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_pag_roman" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 2)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_greco_roman_not_horde_rank_2_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_priest_of_epona", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_greco_roman_not_horde_rank_3 ]]--

function att_trig_governor_constructed_building_greco_roman_not_horde_rank_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_pag_roman" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 3)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_greco_roman_not_horde_rank_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_greco_roman_convert", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_greco_roman_not_horde_rank_4 ]]--

function att_trig_governor_constructed_building_greco_roman_not_horde_rank_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_pag_roman" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 4)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_greco_roman_not_horde_rank_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_greco_roman_travellers_robes", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_greco_roman_not_horde_rank_5 ]]--

function att_trig_governor_constructed_building_greco_roman_not_horde_rank_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_pag_roman" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 5)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_greco_roman_not_horde_rank_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_priest_of_hercules", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_greco_roman_not_horde_rank_6 ]]--

function att_trig_governor_constructed_building_greco_roman_not_horde_rank_6_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_pag_roman" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 6)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_greco_roman_not_horde_rank_6_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_greco_roman_follower", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_greco_roman_not_horde_rank_7 ]]--

function att_trig_governor_constructed_building_greco_roman_not_horde_rank_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_pag_roman" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 7)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_greco_roman_not_horde_rank_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_greco_roman_sacrificial_robes", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_greco_roman_not_horde_rank_8 ]]--

function att_trig_governor_constructed_building_greco_roman_not_horde_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_pag_roman" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 8)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_greco_roman_not_horde_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_priest_of_jupiter_optimus_maximus", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_greco_roman_not_horde_rank_9 ]]--

function att_trig_governor_constructed_building_greco_roman_not_horde_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_pag_roman" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 9)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_greco_roman_not_horde_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_greco_roman_disciple", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_manichaeist_not_horde_rank_10 ]]--

function att_trig_governor_constructed_building_manichaeist_not_horde_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_east_manichaeism" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 10)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_manichaeist_not_horde_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_mahistan", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_manichaeist_not_horde_rank_2 ]]--

function att_trig_governor_constructed_building_manichaeist_not_horde_rank_2_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_east_manichaeism" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 2)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_manichaeist_not_horde_rank_2_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_white_cap", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_manichaeist_not_horde_rank_3 ]]--

function att_trig_governor_constructed_building_manichaeist_not_horde_rank_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_east_manichaeism" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 3)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_manichaeist_not_horde_rank_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_manichaean_convert", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_manichaeist_not_horde_rank_4 ]]--

function att_trig_governor_constructed_building_manichaeist_not_horde_rank_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_east_manichaeism" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 4)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_manichaeist_not_horde_rank_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_hearer", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_manichaeist_not_horde_rank_5 ]]--

function att_trig_governor_constructed_building_manichaeist_not_horde_rank_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_east_manichaeism" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 5)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_manichaeist_not_horde_rank_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_alms_clothing", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_manichaeist_not_horde_rank_6 ]]--

function att_trig_governor_constructed_building_manichaeist_not_horde_rank_6_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_east_manichaeism" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 6)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_manichaeist_not_horde_rank_6_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_manichaean_follower", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_manichaeist_not_horde_rank_7 ]]--

function att_trig_governor_constructed_building_manichaeist_not_horde_rank_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_east_manichaeism" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 7)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_manichaeist_not_horde_rank_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_elect", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_manichaeist_not_horde_rank_8 ]]--

function att_trig_governor_constructed_building_manichaeist_not_horde_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_east_manichaeism" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 8)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_manichaeist_not_horde_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_shield_of_light", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_manichaeist_not_horde_rank_9 ]]--

function att_trig_governor_constructed_building_manichaeist_not_horde_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_east_manichaeism" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 9)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_manichaeist_not_horde_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_manichaean_disciple", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_orthodox_not_horde_rank_10 ]]--

function att_trig_governor_constructed_building_orthodox_not_horde_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_chr_orthodox" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 10)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_orthodox_not_horde_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_orthodox_ecclesiastical_ring", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_orthodox_not_horde_rank_2 ]]--

function att_trig_governor_constructed_building_orthodox_not_horde_rank_2_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_chr_orthodox" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 2)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_orthodox_not_horde_rank_2_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_orthodox_convert", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_orthodox_not_horde_rank_3 ]]--

function att_trig_governor_constructed_building_orthodox_not_horde_rank_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_chr_orthodox" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 3)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_orthodox_not_horde_rank_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_orthodox_zone", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_orthodox_not_horde_rank_4 ]]--

function att_trig_governor_constructed_building_orthodox_not_horde_rank_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_chr_orthodox" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 4)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_orthodox_not_horde_rank_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_anchorite", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_orthodox_not_horde_rank_5 ]]--

function att_trig_governor_constructed_building_orthodox_not_horde_rank_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_chr_orthodox" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 5)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_orthodox_not_horde_rank_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_speaker_in_tongues", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_orthodox_not_horde_rank_6 ]]--

function att_trig_governor_constructed_building_orthodox_not_horde_rank_6_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_chr_orthodox" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 6)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_orthodox_not_horde_rank_6_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_orthodox_follower", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_orthodox_not_horde_rank_7 ]]--

function att_trig_governor_constructed_building_orthodox_not_horde_rank_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_chr_orthodox" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 7)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_orthodox_not_horde_rank_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_orthodox_episcopal_gloves", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_orthodox_not_horde_rank_8 ]]--

function att_trig_governor_constructed_building_orthodox_not_horde_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_chr_orthodox" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 8)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_orthodox_not_horde_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_orthodox_presbyter", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_orthodox_not_horde_rank_9 ]]--

function att_trig_governor_constructed_building_orthodox_not_horde_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_chr_orthodox" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 9)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_orthodox_not_horde_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_orthodox_disciple", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_sch_agriculture_not_horde_rank_10 ]]--

function att_trig_governor_constructed_building_sch_agriculture_not_horde_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and (context:building():superchain() == "att_sch_agriculture" or context:building():superchain() == "att_sch_agriculture_either") and not context:character():faction():is_horde() and context:character():rank() == 10)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_sch_agriculture_not_horde_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_skias", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_sch_agriculture_not_horde_rank_2 ]]--

function att_trig_governor_constructed_building_sch_agriculture_not_horde_rank_2_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and (context:building():superchain() == "att_sch_agriculture" or context:building():superchain() == "att_sch_agriculture_either") and not context:character():faction():is_horde() and context:character():rank() == 2)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_sch_agriculture_not_horde_rank_2_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_sacrificial_bread", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_sch_agriculture_not_horde_rank_3 ]]--

function att_trig_governor_constructed_building_sch_agriculture_not_horde_rank_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and (context:building():superchain() == "att_sch_agriculture" or context:building():superchain() == "att_sch_agriculture_either") and not context:character():faction():is_horde() and context:character():rank() == 3)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_sch_agriculture_not_horde_rank_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_acragan_olive_merchant", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_sch_agriculture_not_horde_rank_4 ]]--

function att_trig_governor_constructed_building_sch_agriculture_not_horde_rank_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and (context:building():superchain() == "att_sch_agriculture" or context:building():superchain() == "att_sch_agriculture_either") and not context:character():faction():is_horde() and context:character():rank() == 4)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_sch_agriculture_not_horde_rank_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_farmers_tunic", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_sch_agriculture_not_horde_rank_5 ]]--

function att_trig_governor_constructed_building_sch_agriculture_not_horde_rank_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and (context:building():superchain() == "att_sch_agriculture" or context:building():superchain() == "att_sch_agriculture_either") and not context:character():faction():is_horde() and context:character():rank() == 5)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_sch_agriculture_not_horde_rank_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_betyl", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_sch_agriculture_not_horde_rank_6 ]]--

function att_trig_governor_constructed_building_sch_agriculture_not_horde_rank_6_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and (context:building():superchain() == "att_sch_agriculture" or context:building():superchain() == "att_sch_agriculture_either") and not context:character():faction():is_horde() and context:character():rank() == 6)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_sch_agriculture_not_horde_rank_6_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_african_garlic_merchant", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_sch_agriculture_not_horde_rank_7 ]]--

function att_trig_governor_constructed_building_sch_agriculture_not_horde_rank_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and (context:building():superchain() == "att_sch_agriculture" or context:building():superchain() == "att_sch_agriculture_either") and not context:character():faction():is_horde() and context:character():rank() == 7)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_sch_agriculture_not_horde_rank_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_skiddeion", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_sch_agriculture_not_horde_rank_8 ]]--

function att_trig_governor_constructed_building_sch_agriculture_not_horde_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and (context:building():superchain() == "att_sch_agriculture" or context:building():superchain() == "att_sch_agriculture_either") and not context:character():faction():is_horde() and context:character():rank() == 8)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_sch_agriculture_not_horde_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_statuette_of_ceres", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_sch_agriculture_not_horde_rank_9 ]]--

function att_trig_governor_constructed_building_sch_agriculture_not_horde_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and (context:building():superchain() == "att_sch_agriculture" or context:building():superchain() == "att_sch_agriculture_either") and not context:character():faction():is_horde() and context:character():rank() == 9)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_sch_agriculture_not_horde_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_farming_expert", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_sch_civic_rank_3_5 ]]--

function att_trig_governor_constructed_building_sch_civic_rank_3_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and (context:building():superchain() == "att_sch_civic_minor" or context:building():superchain() == "att_sch_civic_major") and char_rank_between(context:character(), 3, 5))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_sch_civic_rank_3_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_loaded_dice", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_sch_industrial_not_horde_rank_2_4 ]]--

function att_trig_governor_constructed_building_sch_industrial_not_horde_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and (context:building():superchain() == "att_sch_industry_minor" or context:building():superchain() == "att_sch_industry_major") and not context:character():faction():is_horde() and char_rank_between(context:character(), 2, 4))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_sch_industrial_not_horde_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_architects_robes", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_sch_industrial_not_horde_rank_5_7 ]]--

function att_trig_governor_constructed_building_sch_industrial_not_horde_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and (OR or context:building():superchain() == "att_sch_industry_major") and not context:character():faction():is_horde() and char_rank_between(context:character(), 5, 7))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_sch_industrial_not_horde_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_shackles", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_sch_industrial_not_horde_rank_8_10 ]]--

function att_trig_governor_constructed_building_sch_industrial_not_horde_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and (OR or context:building():superchain() == "att_sch_industry_major") and not context:character():faction():is_horde() and char_rank_between(context:character(), 8, 10))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_sch_industrial_not_horde_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_andvaris_gift", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_sch_military_not_horde_rank_2_4 ]]--

function att_trig_governor_constructed_building_sch_military_not_horde_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and (context:building():superchain() == "att_sch_military_upgrades" or context:building():superchain() == "att_sch_military_either" or context:building():superchain() == "att_sch_military_major") and not context:character():faction():is_horde() and char_rank_between(context:character(), 2, 4))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_sch_military_not_horde_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_architect", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_sch_military_not_horde_rank_5_7 ]]--

function att_trig_governor_constructed_building_sch_military_not_horde_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and (context:building():superchain() == "att_sch_military_upgrades" or context:building():superchain() == "att_sch_military_either" or context:building():superchain() == "att_sch_military_major") and not context:character():faction():is_horde() and char_rank_between(context:character(), 5, 7))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_sch_military_not_horde_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_monumental_mason", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_sch_military_not_horde_rank_8_10 ]]--

function att_trig_governor_constructed_building_sch_military_not_horde_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and (context:building():superchain() == "att_sch_military_upgrades" or context:building():superchain() == "att_sch_military_either" or context:building():superchain() == "att_sch_military_major") and not context:character():faction():is_horde() and char_rank_between(context:character(), 8, 10))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_sch_military_not_horde_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_surveyor", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_sch_military_rank_2_4 ]]--

function att_trig_governor_constructed_building_sch_military_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and (context:building():superchain() == "att_sch_military_upgrades" or context:building():superchain() == "att_sch_military_either" or context:building():superchain() == "att_sch_military_major") and not context:character():faction():is_horde() and char_rank_between(context:character(), 2, 4))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_sch_military_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_pilum", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_sch_military_rank_5_7 ]]--

function att_trig_governor_constructed_building_sch_military_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and (context:building():superchain() == "att_sch_military_upgrades" or context:building():superchain() == "att_sch_military_either" or context:building():superchain() == "att_sch_military_major") and not context:character():faction():is_horde() and char_rank_between(context:character(), 5, 7))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_sch_military_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_training_butte", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_sch_military_rank_8_10 ]]--

function att_trig_governor_constructed_building_sch_military_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and (context:building():superchain() == "att_sch_military_upgrades" or context:building():superchain() == "att_sch_military_either" or context:building():superchain() == "att_sch_military_major") and not context:character():faction():is_horde() and char_rank_between(context:character(), 8, 10))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_sch_military_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_training_bow", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_sch_resource_furs_rank_2_4 ]]--

function att_trig_governor_constructed_building_sch_resource_furs_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:building():superchain() == "att_sch_resources_furs" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_sch_resource_furs_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_padded_armour", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_sch_resource_furs_rank_5_7 ]]--

function att_trig_governor_constructed_building_sch_resource_furs_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:building():superchain() == "att_sch_resources_furs" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_sch_resource_furs_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_barbed_armour", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_sch_resource_gems_rank_8_10 ]]--

function att_trig_governor_constructed_building_sch_resource_gems_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:building():superchain() == "att_sch_resources_gems" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_sch_resource_gems_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_emerald_lens", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_sch_resource_gold_rank_2_4 ]]--

function att_trig_governor_constructed_building_sch_resource_gold_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:building():superchain() == "att_sch_resources_gold" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_sch_resource_gold_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_coin_forger", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_sch_resource_gold_rank_5_7 ]]--

function att_trig_governor_constructed_building_sch_resource_gold_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:building():superchain() == "att_sch_resources_gold" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_sch_resource_gold_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_coiner", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_sch_resource_gold_rank_8_10 ]]--

function att_trig_governor_constructed_building_sch_resource_gold_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:building():superchain() == "att_sch_resources_gold" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_sch_resource_gold_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_discussor", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_sch_resource_iron_rank_2_4 ]]--

function att_trig_governor_constructed_building_sch_resource_iron_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:building():superchain() == "att_sch_resources_iron" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_sch_resource_iron_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_measuring_rod", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_sch_resource_iron_rank_5_7 ]]--

function att_trig_governor_constructed_building_sch_resource_iron_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:building():superchain() == "att_sch_resources_iron" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_sch_resource_iron_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_abacus", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_sch_resource_iron_rank_8_10 ]]--

function att_trig_governor_constructed_building_sch_resource_iron_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:building():superchain() == "att_sch_resources_iron" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_sch_resource_iron_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_weighing_scales", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_sch_resource_lead_rank_2_4 ]]--

function att_trig_governor_constructed_building_sch_resource_lead_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:building():superchain() == "att_sch_resources_lead" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_sch_resource_lead_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_measuring_rod", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_sch_resource_lead_rank_5_7 ]]--

function att_trig_governor_constructed_building_sch_resource_lead_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:building():superchain() == "att_sch_resources_lead" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_sch_resource_lead_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_abacus", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_sch_resource_lead_rank_8_10 ]]--

function att_trig_governor_constructed_building_sch_resource_lead_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:building():superchain() == "att_sch_resources_lead" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_sch_resource_lead_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_weighing_scales", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_sch_resource_olives_rank_2_4 ]]--

function att_trig_governor_constructed_building_sch_resource_olives_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:building():superchain() == "att_sch_resources_olives" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_sch_resource_olives_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_sardinian_oil_lamp", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_sch_resource_olives_rank_5_7 ]]--

function att_trig_governor_constructed_building_sch_resource_olives_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:building():superchain() == "att_sch_resources_olives" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_sch_resource_olives_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_perfume_burner", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_sch_resource_olives_rank_8_10 ]]--

function att_trig_governor_constructed_building_sch_resource_olives_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:building():superchain() == "att_sch_resources_olives" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_sch_resource_olives_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_kothon", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_sch_resource_silk_rank_2_4 ]]--

function att_trig_governor_constructed_building_sch_resource_silk_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:building():superchain() == "att_sch_resources_silk" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_sch_resource_silk_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_cera", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_sch_resource_silk_rank_5_7 ]]--

function att_trig_governor_constructed_building_sch_resource_silk_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:building():superchain() == "att_sch_resources_silk" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_sch_resource_silk_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_lead_scratch_pad", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_sch_resource_silk_rank_8_10 ]]--

function att_trig_governor_constructed_building_sch_resource_silk_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:building():superchain() == "att_sch_resources_silk" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_sch_resource_silk_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_ledger", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_sch_resource_spices_rank_5_7 ]]--

function att_trig_governor_constructed_building_sch_resource_spices_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:building():superchain() == "att_sch_resources_port_spices" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_sch_resource_spices_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_tincture_of_hemlock", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_sch_resource_wine_rank_2_4 ]]--

function att_trig_governor_constructed_building_sch_resource_wine_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:building():superchain() == "att_sch_resources_wine" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_sch_resource_wine_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_krater", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_sch_resource_wood_rank_2_4 ]]--

function att_trig_governor_constructed_building_sch_resource_wood_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:building():superchain() == "att_sch_resources_wood" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_sch_resource_wood_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_master_hunter", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_sch_water_not_horde_rank_10 ]]--

function att_trig_governor_constructed_building_sch_water_not_horde_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and (context:building():superchain() == "att_sch_water_minor" or context:building():superchain() == "att_sch_water_major") and not context:character():faction():is_horde() and context:character():rank() == 10)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_sch_water_not_horde_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_frontinus_ring", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_sch_water_not_horde_rank_2_3 ]]--

function att_trig_governor_constructed_building_sch_water_not_horde_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and (context:building():superchain() == "att_sch_water_minor" or context:building():superchain() == "att_sch_water_major") and not context:character():faction():is_horde() and char_rank_between(context:character(), 2, 3))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_sch_water_not_horde_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_beaded_trousers", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_sch_water_not_horde_rank_4_5 ]]--

function att_trig_governor_constructed_building_sch_water_not_horde_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and (context:building():superchain() == "att_sch_water_minor" or context:building():superchain() == "att_sch_water_major") and not context:character():faction():is_horde() and char_rank_between(context:character(), 4, 5))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_sch_water_not_horde_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_kulah", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_sch_water_not_horde_rank_6_7 ]]--

function att_trig_governor_constructed_building_sch_water_not_horde_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and (context:building():superchain() == "att_sch_water_minor" or context:building():superchain() == "att_sch_water_major") and not context:character():faction():is_horde() and char_rank_between(context:character(), 6, 7))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_sch_water_not_horde_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_adeiles_toga", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_sch_water_not_horde_rank_8 ]]--

function att_trig_governor_constructed_building_sch_water_not_horde_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and (context:building():superchain() == "att_sch_water_minor" or context:building():superchain() == "att_sch_water_major") and not context:character():faction():is_horde() and context:character():rank() == 8)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_sch_water_not_horde_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_aqueduct_builder", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_sch_water_not_horde_rank_9 ]]--

function att_trig_governor_constructed_building_sch_water_not_horde_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and (context:building():superchain() == "att_sch_water_minor" or context:building():superchain() == "att_sch_water_major") and not context:character():faction():is_horde() and context:character():rank() == 9)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_sch_water_not_horde_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_laticlavium", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_sch_water_rank_2_4 ]]--

function att_trig_governor_constructed_building_sch_water_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and (context:building():superchain() == "att_sch_water_minor" or context:building():superchain() == "att_sch_water_major") and not context:character():faction():is_horde() and char_rank_between(context:character(), 2, 4))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_sch_water_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_map_holder", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_tengri_not_horde_rank_10 ]]--

function att_trig_governor_constructed_building_tengri_not_horde_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_pag_tengri" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 10)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_tengri_not_horde_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_blue_robes_of_the_sky", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_tengri_not_horde_rank_10_hunnic ]]--

function att_trig_governor_constructed_building_tengri_not_horde_rank_10_hunnic_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_pag_tengri" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 10) and context:character():faction():subculture() == "att_sub_cult_nomadic_hunnic"
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_tengri_not_horde_rank_10_hunnic_impl(context) then
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_tengri_not_horde_rank_2 ]]--

function att_trig_governor_constructed_building_tengri_not_horde_rank_2_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_pag_tengri" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 2)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_tengri_not_horde_rank_2_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_green_robes_of_the_earth", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_tengri_not_horde_rank_2_hunnic ]]--

function att_trig_governor_constructed_building_tengri_not_horde_rank_2_hunnic_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_pag_tengri" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 2) and context:character():faction():subculture() == "att_sub_cult_nomadic_hunnic"
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_tengri_not_horde_rank_2_hunnic_impl(context) then
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_tengri_not_horde_rank_3 ]]--

function att_trig_governor_constructed_building_tengri_not_horde_rank_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_pag_tengri" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 3)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_tengri_not_horde_rank_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_tengri_convert", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_tengri_not_horde_rank_3_hunnic ]]--

function att_trig_governor_constructed_building_tengri_not_horde_rank_3_hunnic_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_pag_tengri" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 3) and context:character():faction():subculture() == "att_sub_cult_nomadic_hunnic"
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_tengri_not_horde_rank_3_hunnic_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_tengri_convert_hunnic", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_tengri_not_horde_rank_4 ]]--

function att_trig_governor_constructed_building_tengri_not_horde_rank_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_pag_tengri" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 4)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_tengri_not_horde_rank_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_tatar_ubyr", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_tengri_not_horde_rank_4_hunnic ]]--

function att_trig_governor_constructed_building_tengri_not_horde_rank_4_hunnic_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_pag_tengri" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 4) and context:character():faction():subculture() == "att_sub_cult_nomadic_hunnic"
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_tengri_not_horde_rank_4_hunnic_impl(context) then
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_tengri_not_horde_rank_5 ]]--

function att_trig_governor_constructed_building_tengri_not_horde_rank_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_pag_tengri" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 5)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_tengri_not_horde_rank_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_ul_durbe", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_tengri_not_horde_rank_5_hunnic ]]--

function att_trig_governor_constructed_building_tengri_not_horde_rank_5_hunnic_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_pag_tengri" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 5) and context:character():faction():subculture() == "att_sub_cult_nomadic_hunnic"
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_tengri_not_horde_rank_5_hunnic_impl(context) then
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_tengri_not_horde_rank_6 ]]--

function att_trig_governor_constructed_building_tengri_not_horde_rank_6_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_pag_tengri" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 6)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_tengri_not_horde_rank_6_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_tengri_follower", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_tengri_not_horde_rank_6_hunnic ]]--

function att_trig_governor_constructed_building_tengri_not_horde_rank_6_hunnic_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_pag_tengri" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 6) and context:character():faction():subculture() == "att_sub_cult_nomadic_hunnic"
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_tengri_not_horde_rank_6_hunnic_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_tengri_follower_hunnic", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_tengri_not_horde_rank_7 ]]--

function att_trig_governor_constructed_building_tengri_not_horde_rank_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_pag_tengri" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 7)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_tengri_not_horde_rank_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_kam", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_tengri_not_horde_rank_7_hunnic ]]--

function att_trig_governor_constructed_building_tengri_not_horde_rank_7_hunnic_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_pag_tengri" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 7) and context:character():faction():subculture() == "att_sub_cult_nomadic_hunnic"
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_tengri_not_horde_rank_7_hunnic_impl(context) then
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_tengri_not_horde_rank_8 ]]--

function att_trig_governor_constructed_building_tengri_not_horde_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_pag_tengri" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 8)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_tengri_not_horde_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_tengri_disciple", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_tengri_not_horde_rank_8_hunnic ]]--

function att_trig_governor_constructed_building_tengri_not_horde_rank_8_hunnic_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_pag_tengri" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 8) and context:character():faction():subculture() == "att_sub_cult_nomadic_hunnic"
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_tengri_not_horde_rank_8_hunnic_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_tengri_disciple_hunnic", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_tengri_not_horde_rank_9 ]]--

function att_trig_governor_constructed_building_tengri_not_horde_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_pag_tengri" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 9)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_tengri_not_horde_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_bozkurt", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_tengri_not_horde_rank_9_hunnic ]]--

function att_trig_governor_constructed_building_tengri_not_horde_rank_9_hunnic_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_pag_tengri" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 9) and context:character():faction():subculture() == "att_sub_cult_nomadic_hunnic"
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_tengri_not_horde_rank_9_hunnic_impl(context) then
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_zoroastrian_not_horde_rank_10 ]]--

function att_trig_governor_constructed_building_zoroastrian_not_horde_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_east_zoroastrian" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 10)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_zoroastrian_not_horde_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_mobed", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_zoroastrian_not_horde_rank_2 ]]--

function att_trig_governor_constructed_building_zoroastrian_not_horde_rank_2_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_east_zoroastrian" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 2)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_zoroastrian_not_horde_rank_2_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_zoroastrian_convert", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_zoroastrian_not_horde_rank_3 ]]--

function att_trig_governor_constructed_building_zoroastrian_not_horde_rank_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_east_zoroastrian" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 3)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_zoroastrian_not_horde_rank_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_herbad", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_zoroastrian_not_horde_rank_4 ]]--

function att_trig_governor_constructed_building_zoroastrian_not_horde_rank_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_east_zoroastrian" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 4)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_zoroastrian_not_horde_rank_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_hooded_cap", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_zoroastrian_not_horde_rank_5 ]]--

function att_trig_governor_constructed_building_zoroastrian_not_horde_rank_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_east_zoroastrian" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 5)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_zoroastrian_not_horde_rank_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_sleeved_mantle", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_zoroastrian_not_horde_rank_6 ]]--

function att_trig_governor_constructed_building_zoroastrian_not_horde_rank_6_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_east_zoroastrian" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 6)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_zoroastrian_not_horde_rank_6_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_zoroastrian_follower", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_zoroastrian_not_horde_rank_7 ]]--

function att_trig_governor_constructed_building_zoroastrian_not_horde_rank_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_east_zoroastrian" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 7)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_zoroastrian_not_horde_rank_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_pyraethi", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_zoroastrian_not_horde_rank_8 ]]--

function att_trig_governor_constructed_building_zoroastrian_not_horde_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_east_zoroastrian" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 8)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_zoroastrian_not_horde_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_general_kusti", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_governor_constructed_building_zoroastrian_not_horde_rank_9 ]]--

function att_trig_governor_constructed_building_zoroastrian_not_horde_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_east_zoroastrian" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major") and not context:character():faction():is_horde() and context:character():rank() == 9)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_governor_constructed_building_zoroastrian_not_horde_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_general_zoroastrian_disciple", 40,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_critical_failure_rank_10 ]]--

function att_trig_priest_action_critical_failure_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_critial_failure() and context:character():rank() == 10)
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_critical_failure_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_ceremonial_robes", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_critical_failure_rank_2 ]]--

function att_trig_priest_action_critical_failure_rank_2_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_critial_failure() and context:character():rank() == 2)
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_critical_failure_rank_2_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_tunic", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_critical_failure_rank_3 ]]--

function att_trig_priest_action_critical_failure_rank_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_critial_failure() and context:character():rank() == 3)
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_critical_failure_rank_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_hermits_clothes", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_critical_failure_rank_4 ]]--

function att_trig_priest_action_critical_failure_rank_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_critial_failure() and context:character():rank() == 4)
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_critical_failure_rank_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_bodyguard", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_critical_failure_rank_5 ]]--

function att_trig_priest_action_critical_failure_rank_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_critial_failure() and context:character():rank() == 5)
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_critical_failure_rank_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_multi_coloured_carpet", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_critical_failure_rank_6 ]]--

function att_trig_priest_action_critical_failure_rank_6_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_critial_failure() and context:character():rank() == 6)
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_critical_failure_rank_6_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_ritual_hat", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_critical_failure_rank_7 ]]--

function att_trig_priest_action_critical_failure_rank_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_critial_failure() and context:character():rank() == 7)
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_critical_failure_rank_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_jupiters_cock", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_critical_failure_rank_8 ]]--

function att_trig_priest_action_critical_failure_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_critial_failure() and context:character():rank() == 8)
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_critical_failure_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_foodtaster", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_critical_failure_rank_9 ]]--

function att_trig_priest_action_critical_failure_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_critial_failure() and context:character():rank() == 9)
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_critical_failure_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_fortune_teller", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_opportune_failure_rank_10 ]]--

function att_trig_priest_action_opportune_failure_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_opportune_failure() and context:character():rank() == 10)
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_opportune_failure_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_library_of_scriptures", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_opportune_failure_rank_2 ]]--

function att_trig_priest_action_opportune_failure_rank_2_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_opportune_failure() and context:character():rank() == 2)
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_opportune_failure_rank_2_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_monkey", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_opportune_failure_rank_3 ]]--

function att_trig_priest_action_opportune_failure_rank_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_opportune_failure() and context:character():rank() == 3)
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_opportune_failure_rank_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_mark_of_rank", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_opportune_failure_rank_4 ]]--

function att_trig_priest_action_opportune_failure_rank_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_opportune_failure() and context:character():rank() == 4)
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_opportune_failure_rank_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_fragment_of_scripture", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_opportune_failure_rank_5 ]]--

function att_trig_priest_action_opportune_failure_rank_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_opportune_failure() and context:character():rank() == 5)
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_opportune_failure_rank_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_knapsack", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_opportune_failure_rank_6 ]]--

function att_trig_priest_action_opportune_failure_rank_6_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_opportune_failure() and context:character():rank() == 6)
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_opportune_failure_rank_6_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_book_of_scripture", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_opportune_failure_rank_7 ]]--

function att_trig_priest_action_opportune_failure_rank_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_opportune_failure() and context:character():rank() == 7)
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_opportune_failure_rank_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_pet_idiot", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_opportune_failure_rank_8 ]]--

function att_trig_priest_action_opportune_failure_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_opportune_failure() and context:character():rank() == 8)
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_opportune_failure_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_habit", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_opportune_failure_rank_9 ]]--

function att_trig_priest_action_opportune_failure_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_opportune_failure() and context:character():rank() == 9)
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_opportune_failure_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_ritual_robes", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_success_betray_rank_2_4 ]]--

function att_trig_priest_action_success_betray_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_dignitary_hinder_character_betray" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_success_betray_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_delator", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_success_betray_rank_5_7 ]]--

function att_trig_priest_action_success_betray_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_dignitary_hinder_character_betray" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_success_betray_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_cultist", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_success_betray_rank_8_10 ]]--

function att_trig_priest_action_success_betray_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_dignitary_hinder_character_betray" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_success_betray_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_insane_cultist", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_success_compromise_command_rank_2_4 ]]--

function att_trig_priest_action_success_compromise_command_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_dignitary_hinder_army_undermine_command" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_success_compromise_command_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_cackling_crone", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_success_compromise_command_rank_5_7 ]]--

function att_trig_priest_action_success_compromise_command_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_dignitary_hinder_army_undermine_command" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_success_compromise_command_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_ode_poet", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_success_compromise_command_rank_8_10 ]]--

function att_trig_priest_action_success_compromise_command_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_dignitary_hinder_army_undermine_command" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_success_compromise_command_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_insult_monger", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_success_compromise_security_rank_2_4 ]]--

function att_trig_priest_action_success_compromise_security_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_dignitary_hinder_settlement_undermine_administration" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_success_compromise_security_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_evil_eye", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_success_compromise_security_rank_5_7 ]]--

function att_trig_priest_action_success_compromise_security_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_dignitary_hinder_settlement_undermine_administration" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_success_compromise_security_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_hand_of_mary", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_success_compromise_security_rank_8_10 ]]--

function att_trig_priest_action_success_compromise_security_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_dignitary_hinder_settlement_undermine_administration" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_success_compromise_security_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_khamsa", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_success_distract_rank_2_4 ]]--

function att_trig_priest_action_success_distract_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_dignitary_hinder_character_distract" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_success_distract_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_gaudy_cap", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_success_distract_rank_5_7 ]]--

function att_trig_priest_action_success_distract_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_dignitary_hinder_character_distract" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_success_distract_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_gaudy_robes", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_success_distract_rank_8_10 ]]--

function att_trig_priest_action_success_distract_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_dignitary_hinder_character_distract" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_success_distract_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_kolobathron", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_success_encourage_dissent_rank_2_4 ]]--

function att_trig_priest_action_success_encourage_dissent_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_dignitary_hinder_settlement_encourage_dissent" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_success_encourage_dissent_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_paint", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_success_encourage_dissent_rank_5_7 ]]--

function att_trig_priest_action_success_encourage_dissent_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_dignitary_hinder_settlement_encourage_dissent" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_success_encourage_dissent_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_ink", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_success_encourage_dissent_rank_8_10 ]]--

function att_trig_priest_action_success_encourage_dissent_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_dignitary_hinder_settlement_encourage_dissent" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_success_encourage_dissent_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_hammer_and_chisel", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_success_encourage_mutiny_rank_2_4 ]]--

function att_trig_priest_action_success_encourage_mutiny_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_dignitary_hinder_army_encourage_mutiny" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_success_encourage_mutiny_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_guttus", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_success_encourage_mutiny_rank_5_7 ]]--

function att_trig_priest_action_success_encourage_mutiny_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_dignitary_hinder_army_encourage_mutiny" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_success_encourage_mutiny_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_urceus", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_success_encourage_mutiny_rank_8_10 ]]--

function att_trig_priest_action_success_encourage_mutiny_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_dignitary_hinder_army_encourage_mutiny" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_success_encourage_mutiny_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_sagmina", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_success_inspire_populace_rank_2_4 ]]--

function att_trig_priest_action_success_inspire_populace_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_dignitary_assist_province_inspire_populace" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_success_inspire_populace_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_kohl", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_success_inspire_populace_rank_5_7 ]]--

function att_trig_priest_action_success_inspire_populace_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_dignitary_assist_province_inspire_populace" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_success_inspire_populace_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_hair_tonic", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_success_inspire_populace_rank_8_10 ]]--

function att_trig_priest_action_success_inspire_populace_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_dignitary_assist_province_inspire_populace" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_success_inspire_populace_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_gladiator_sweat", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_success_inspire_troops_rank_2_4 ]]--

function att_trig_priest_action_success_inspire_troops_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_dignitary_assist_army_inspire_troops" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_success_inspire_troops_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_salii_robes", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_success_inspire_troops_rank_5_7 ]]--

function att_trig_priest_action_success_inspire_troops_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_dignitary_assist_army_inspire_troops" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_success_inspire_troops_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_serta", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_success_inspire_troops_rank_8_10 ]]--

function att_trig_priest_action_success_inspire_troops_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_dignitary_assist_army_inspire_troops" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_success_inspire_troops_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_religious_standard", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_success_persuade_rank_2_4 ]]--

function att_trig_priest_action_success_persuade_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_dignitary_hinder_character_persuade" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_success_persuade_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_rhetorician", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_success_persuade_rank_5_7 ]]--

function att_trig_priest_action_success_persuade_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_dignitary_hinder_character_persuade" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_success_persuade_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_secutor", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_success_persuade_rank_8_10 ]]--

function att_trig_priest_action_success_persuade_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_dignitary_hinder_character_persuade" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_success_persuade_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_torturer", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_success_preach_doom_rank_2_4 ]]--

function att_trig_priest_action_success_preach_doom_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_dignitary_hinder_army_preach_doom" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_success_preach_doom_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_quicklimed_head", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_success_preach_doom_rank_5_7 ]]--

function att_trig_priest_action_success_preach_doom_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_dignitary_hinder_army_preach_doom" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_success_preach_doom_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_gryphon_bones", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_success_preach_doom_rank_8_10 ]]--

function att_trig_priest_action_success_preach_doom_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_dignitary_hinder_army_preach_doom" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_success_preach_doom_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_giants_thigh_bone", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_success_preach_intolerance_not_horde_rank_8_10 ]]--

function att_trig_priest_action_success_preach_intolerance_not_horde_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_dignitary_hinder_settlement_preach_intolerance" and not context:character():faction():is_horde() and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_success_preach_intolerance_not_horde_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_propagandist", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_success_preach_intolerance_rank_2_4 ]]--

function att_trig_priest_action_success_preach_intolerance_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_dignitary_hinder_settlement_preach_intolerance" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_success_preach_intolerance_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_desert_prophet", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_success_preach_intolerance_rank_5_7 ]]--

function att_trig_priest_action_success_preach_intolerance_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_dignitary_hinder_settlement_preach_intolerance" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_success_preach_intolerance_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_forum_orator", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_success_spread_religion_not_horde_rank_2_4 ]]--

function att_trig_priest_action_success_spread_religion_not_horde_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_dignitary_passive_ability_spread_religion" and not context:character():faction():is_horde() and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_success_spread_religion_not_horde_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_chain_censer", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_success_spread_religion_not_horde_rank_8_10 ]]--

function att_trig_priest_action_success_spread_religion_not_horde_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_dignitary_passive_ability_spread_religion" and not context:character():faction():is_horde() and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_success_spread_religion_not_horde_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_thurible", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_action_success_spread_religion_rank_2_4 ]]--

function att_trig_priest_action_success_spread_religion_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_dignitary_passive_ability_spread_religion" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_priest_action_success_spread_religion_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_hand_censer", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_arian_rank_up_deployed_rank_10 ]]--

function att_trig_priest_arian_rank_up_deployed_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_arian" and context:character():is_deployed() and context:character():rank() == 10)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_arian_rank_up_deployed_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_arian_presbyter", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_arian_rank_up_deployed_rank_2_3 ]]--

function att_trig_priest_arian_rank_up_deployed_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_arian" and context:character():is_deployed() and char_rank_between(context:character(), 2, 3))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_arian_rank_up_deployed_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_ciborium_", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_arian_rank_up_deployed_rank_4_5 ]]--

function att_trig_priest_arian_rank_up_deployed_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_arian" and context:character():is_deployed() and char_rank_between(context:character(), 4, 5))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_arian_rank_up_deployed_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_arian_lector", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_arian_rank_up_deployed_rank_6_7 ]]--

function att_trig_priest_arian_rank_up_deployed_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_arian" and context:character():is_deployed() and char_rank_between(context:character(), 6, 7))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_arian_rank_up_deployed_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_paten", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_arian_rank_up_deployed_rank_8 ]]--

function att_trig_priest_arian_rank_up_deployed_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_arian" and context:character():is_deployed() and context:character():rank() == 8)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_arian_rank_up_deployed_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_arian_deacon", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_arian_rank_up_deployed_rank_9 ]]--

function att_trig_priest_arian_rank_up_deployed_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_arian" and context:character():is_deployed() and context:character():rank() == 9)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_arian_rank_up_deployed_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_calix", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_arian_rank_up_embedded_rank_10 ]]--

function att_trig_priest_arian_rank_up_embedded_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_arian" and context:character():is_embedded_in_military_force() and context:character():rank() == 10)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_arian_rank_up_embedded_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_alpha_and_omega_fibulae", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_arian_rank_up_embedded_rank_2_3 ]]--

function att_trig_priest_arian_rank_up_embedded_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_arian" and context:character():is_embedded_in_military_force() and char_rank_between(context:character(), 2, 3))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_arian_rank_up_embedded_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_arian_zone", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_arian_rank_up_embedded_rank_4_5 ]]--

function att_trig_priest_arian_rank_up_embedded_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_arian" and context:character():is_embedded_in_military_force() and char_rank_between(context:character(), 4, 5))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_arian_rank_up_embedded_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_cruciform_fibula_", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_arian_rank_up_embedded_rank_6_7 ]]--

function att_trig_priest_arian_rank_up_embedded_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_arian" and context:character():is_embedded_in_military_force() and char_rank_between(context:character(), 6, 7))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_arian_rank_up_embedded_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_arian_episcopal_gloves", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_arian_rank_up_embedded_rank_8 ]]--

function att_trig_priest_arian_rank_up_embedded_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_arian" and context:character():is_embedded_in_military_force() and context:character():rank() == 8)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_arian_rank_up_embedded_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_the_teachings_of_arius", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_arian_rank_up_embedded_rank_9 ]]--

function att_trig_priest_arian_rank_up_embedded_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_arian" and context:character():is_embedded_in_military_force() and context:character():rank() == 9)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_arian_rank_up_embedded_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_arian_ecclesiastical_ring", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_arian_rank_up_not_embedded_not_deployed_rank_10 ]]--

function att_trig_priest_arian_rank_up_not_embedded_not_deployed_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_arian" and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and context:character():rank() == 10)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_arian_rank_up_not_embedded_not_deployed_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_casula", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_arian_rank_up_not_embedded_not_deployed_rank_2_3 ]]--

function att_trig_priest_arian_rank_up_not_embedded_not_deployed_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_arian" and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and char_rank_between(context:character(), 2, 3))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_arian_rank_up_not_embedded_not_deployed_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_arian_convert", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_arian_rank_up_not_embedded_not_deployed_rank_4_5 ]]--

function att_trig_priest_arian_rank_up_not_embedded_not_deployed_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_arian" and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and char_rank_between(context:character(), 4, 5))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_arian_rank_up_not_embedded_not_deployed_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_superpelliceum", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_arian_rank_up_not_embedded_not_deployed_rank_6_7 ]]--

function att_trig_priest_arian_rank_up_not_embedded_not_deployed_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_arian" and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and char_rank_between(context:character(), 6, 7))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_arian_rank_up_not_embedded_not_deployed_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_arian_follower", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_arian_rank_up_not_embedded_not_deployed_rank_8 ]]--

function att_trig_priest_arian_rank_up_not_embedded_not_deployed_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_arian" and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and context:character():rank() == 8)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_arian_rank_up_not_embedded_not_deployed_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_cincture", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_arian_rank_up_not_embedded_not_deployed_rank_9 ]]--

function att_trig_priest_arian_rank_up_not_embedded_not_deployed_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_arian" and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and context:character():rank() == 9)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_arian_rank_up_not_embedded_not_deployed_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_arian_disciple", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_catholic_rank_up_deployed_rank_10 ]]--

function att_trig_priest_catholic_rank_up_deployed_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_catholic" and context:character():is_deployed() and context:character():rank() == 10)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_catholic_rank_up_deployed_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_rabban", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_catholic_rank_up_deployed_rank_2_3 ]]--

function att_trig_priest_catholic_rank_up_deployed_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_catholic" and context:character():is_deployed() and char_rank_between(context:character(), 2, 3))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_catholic_rank_up_deployed_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_crux_pectoralis", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_catholic_rank_up_deployed_rank_4_5 ]]--

function att_trig_priest_catholic_rank_up_deployed_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_catholic" and context:character():is_deployed() and char_rank_between(context:character(), 4, 5))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_catholic_rank_up_deployed_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_stylite", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_catholic_rank_up_deployed_rank_6_7 ]]--

function att_trig_priest_catholic_rank_up_deployed_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_catholic" and context:character():is_deployed() and char_rank_between(context:character(), 6, 7))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_catholic_rank_up_deployed_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_ostensorium", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_catholic_rank_up_deployed_rank_8 ]]--

function att_trig_priest_catholic_rank_up_deployed_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_catholic" and context:character():is_deployed() and context:character():rank() == 8)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_catholic_rank_up_deployed_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_parabalanus", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_catholic_rank_up_deployed_rank_9 ]]--

function att_trig_priest_catholic_rank_up_deployed_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_catholic" and context:character():is_deployed() and context:character():rank() == 9)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_catholic_rank_up_deployed_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_labarum", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_catholic_rank_up_embedded_rank_10 ]]--

function att_trig_priest_catholic_rank_up_embedded_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_catholic" and context:character():is_embedded_in_military_force() and context:character():rank() == 10)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_catholic_rank_up_embedded_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_crucifixion_nail", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_catholic_rank_up_embedded_rank_2_3 ]]--

function att_trig_priest_catholic_rank_up_embedded_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_catholic" and context:character():is_embedded_in_military_force() and char_rank_between(context:character(), 2, 3))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_catholic_rank_up_embedded_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_catholic_zone", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_catholic_rank_up_embedded_rank_4_5 ]]--

function att_trig_priest_catholic_rank_up_embedded_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_catholic" and context:character():is_embedded_in_military_force() and char_rank_between(context:character(), 4, 5))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_catholic_rank_up_embedded_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_box_of_ash", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_catholic_rank_up_embedded_rank_6_7 ]]--

function att_trig_priest_catholic_rank_up_embedded_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_catholic" and context:character():is_embedded_in_military_force() and char_rank_between(context:character(), 6, 7))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_catholic_rank_up_embedded_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_catholic_episcopal_gloves", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_catholic_rank_up_embedded_rank_8 ]]--

function att_trig_priest_catholic_rank_up_embedded_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_catholic" and context:character():is_embedded_in_military_force() and context:character():rank() == 8)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_catholic_rank_up_embedded_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_the_vulgate", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_catholic_rank_up_embedded_rank_9 ]]--

function att_trig_priest_catholic_rank_up_embedded_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_catholic" and context:character():is_embedded_in_military_force() and context:character():rank() == 9)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_catholic_rank_up_embedded_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_catholic_ecclesiastical_ring", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_catholic_rank_up_not_embedded_not_deployed_rank_10 ]]--

function att_trig_priest_catholic_rank_up_not_embedded_not_deployed_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_catholic" and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and context:character():rank() == 10)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_catholic_rank_up_not_embedded_not_deployed_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_camelaucum", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_catholic_rank_up_not_embedded_not_deployed_rank_2_3 ]]--

function att_trig_priest_catholic_rank_up_not_embedded_not_deployed_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_catholic" and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and char_rank_between(context:character(), 2, 3))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_catholic_rank_up_not_embedded_not_deployed_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_catholic_convert", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_catholic_rank_up_not_embedded_not_deployed_rank_4_5 ]]--

function att_trig_priest_catholic_rank_up_not_embedded_not_deployed_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_catholic" and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and char_rank_between(context:character(), 4, 5))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_catholic_rank_up_not_embedded_not_deployed_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_alb", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_catholic_rank_up_not_embedded_not_deployed_rank_6_7 ]]--

function att_trig_priest_catholic_rank_up_not_embedded_not_deployed_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_catholic" and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and char_rank_between(context:character(), 6, 7))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_catholic_rank_up_not_embedded_not_deployed_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_catholic_follower", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_catholic_rank_up_not_embedded_not_deployed_rank_8 ]]--

function att_trig_priest_catholic_rank_up_not_embedded_not_deployed_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_catholic" and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and context:character():rank() == 8)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_catholic_rank_up_not_embedded_not_deployed_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_pluviale", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_catholic_rank_up_not_embedded_not_deployed_rank_9 ]]--

function att_trig_priest_catholic_rank_up_not_embedded_not_deployed_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_catholic" and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and context:character():rank() == 9)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_catholic_rank_up_not_embedded_not_deployed_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_catholic_disciple", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_celtic_rank_up_deployed_rank_10 ]]--

function att_trig_priest_celtic_rank_up_deployed_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_celtic" and context:character():is_deployed() and context:character():rank() == 10)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_celtic_rank_up_deployed_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_priest_of_teutatis", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_celtic_rank_up_deployed_rank_2_3 ]]--

function att_trig_priest_celtic_rank_up_deployed_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_celtic" and context:character():is_deployed() and char_rank_between(context:character(), 2, 3))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_celtic_rank_up_deployed_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_votive_offerings", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_celtic_rank_up_deployed_rank_4_5 ]]--

function att_trig_priest_celtic_rank_up_deployed_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_celtic" and context:character():is_deployed() and char_rank_between(context:character(), 4, 5))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_celtic_rank_up_deployed_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_druid", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_celtic_rank_up_deployed_rank_6_7 ]]--

function att_trig_priest_celtic_rank_up_deployed_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_celtic" and context:character():is_deployed() and char_rank_between(context:character(), 6, 7))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_celtic_rank_up_deployed_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_mistletoe_of_the_valonia_oak", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_celtic_rank_up_deployed_rank_8 ]]--

function att_trig_priest_celtic_rank_up_deployed_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_celtic" and context:character():is_deployed() and context:character():rank() == 8)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_celtic_rank_up_deployed_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_druidic_shaman", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_celtic_rank_up_deployed_rank_9 ]]--

function att_trig_priest_celtic_rank_up_deployed_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_celtic" and context:character():is_deployed() and context:character():rank() == 9)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_celtic_rank_up_deployed_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_black_cauldron", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_celtic_rank_up_embedded_rank_10 ]]--

function att_trig_priest_celtic_rank_up_embedded_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_celtic" and context:character():is_embedded_in_military_force() and context:character():rank() == 10)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_celtic_rank_up_embedded_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_statuette_of_the_all_father", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_celtic_rank_up_embedded_rank_2_3 ]]--

function att_trig_priest_celtic_rank_up_embedded_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_celtic" and context:character():is_embedded_in_military_force() and char_rank_between(context:character(), 2, 3))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_celtic_rank_up_embedded_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_celtic_travellers_robes", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_celtic_rank_up_embedded_rank_4_5 ]]--

function att_trig_priest_celtic_rank_up_embedded_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_celtic" and context:character():is_embedded_in_military_force() and char_rank_between(context:character(), 4, 5))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_celtic_rank_up_embedded_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_hearth_god_statue", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_celtic_rank_up_embedded_rank_6_7 ]]--

function att_trig_priest_celtic_rank_up_embedded_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_celtic" and context:character():is_embedded_in_military_force() and char_rank_between(context:character(), 6, 7))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_celtic_rank_up_embedded_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_celtic_sacrificial_robes", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_celtic_rank_up_embedded_rank_8 ]]--

function att_trig_priest_celtic_rank_up_embedded_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_celtic" and context:character():is_embedded_in_military_force() and context:character():rank() == 8)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_celtic_rank_up_embedded_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_statuette_of_cernunnos", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_celtic_rank_up_embedded_rank_9 ]]--

function att_trig_priest_celtic_rank_up_embedded_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_celtic" and context:character():is_embedded_in_military_force() and context:character():rank() == 9)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_celtic_rank_up_embedded_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_celtic_festival_robes", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_celtic_rank_up_not_embedded_not_deployed_rank_10 ]]--

function att_trig_priest_celtic_rank_up_not_embedded_not_deployed_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_celtic" and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and context:character():rank() == 10)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_celtic_rank_up_not_embedded_not_deployed_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_solar_wheel_amulet", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_celtic_rank_up_not_embedded_not_deployed_rank_2_3 ]]--

function att_trig_priest_celtic_rank_up_not_embedded_not_deployed_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_celtic" and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and char_rank_between(context:character(), 2, 3))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_celtic_rank_up_not_embedded_not_deployed_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_celtic_convert", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_celtic_rank_up_not_embedded_not_deployed_rank_4_5 ]]--

function att_trig_priest_celtic_rank_up_not_embedded_not_deployed_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_celtic" and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and char_rank_between(context:character(), 4, 5))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_celtic_rank_up_not_embedded_not_deployed_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_druids_cloak", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_celtic_rank_up_not_embedded_not_deployed_rank_6_7 ]]--

function att_trig_priest_celtic_rank_up_not_embedded_not_deployed_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_celtic" and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and char_rank_between(context:character(), 6, 7))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_celtic_rank_up_not_embedded_not_deployed_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_celtic_follower", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_celtic_rank_up_not_embedded_not_deployed_rank_8 ]]--

function att_trig_priest_celtic_rank_up_not_embedded_not_deployed_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_celtic" and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and context:character():rank() == 8)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_celtic_rank_up_not_embedded_not_deployed_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_silver_circlet", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_celtic_rank_up_not_embedded_not_deployed_rank_9 ]]--

function att_trig_priest_celtic_rank_up_not_embedded_not_deployed_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_celtic" and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and context:character():rank() == 9)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_celtic_rank_up_not_embedded_not_deployed_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_celtic_disciple", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_germanic_rank_up_deployed_rank_10 ]]--

function att_trig_priest_germanic_rank_up_deployed_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_germanic" and context:character():is_deployed() and context:character():rank() == 10)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_germanic_rank_up_deployed_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_priest_of_woden", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_germanic_rank_up_deployed_rank_2_3 ]]--

function att_trig_priest_germanic_rank_up_deployed_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_germanic" and context:character():is_deployed() and char_rank_between(context:character(), 2, 3))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_germanic_rank_up_deployed_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_curse_tablet", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_germanic_rank_up_deployed_rank_4_5 ]]--

function att_trig_priest_germanic_rank_up_deployed_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_germanic" and context:character():is_deployed() and char_rank_between(context:character(), 4, 5))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_germanic_rank_up_deployed_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_priest_of_donar", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_germanic_rank_up_deployed_rank_6_7 ]]--

function att_trig_priest_germanic_rank_up_deployed_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_germanic" and context:character():is_deployed() and char_rank_between(context:character(), 6, 7))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_germanic_rank_up_deployed_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_amulet_of_woden", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_germanic_rank_up_deployed_rank_8 ]]--

function att_trig_priest_germanic_rank_up_deployed_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_germanic" and context:character():is_deployed() and context:character():rank() == 8)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_germanic_rank_up_deployed_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_priestess_of_freyja", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_germanic_rank_up_deployed_rank_9 ]]--

function att_trig_priest_germanic_rank_up_deployed_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_germanic" and context:character():is_deployed() and context:character():rank() == 9)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_germanic_rank_up_deployed_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_drinking_horn", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_germanic_rank_up_embedded_rank_10 ]]--

function att_trig_priest_germanic_rank_up_embedded_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_germanic" and context:character():is_embedded_in_military_force() and context:character():rank() == 10)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_germanic_rank_up_embedded_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_statuette_of_nerthus", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_germanic_rank_up_embedded_rank_2_3 ]]--

function att_trig_priest_germanic_rank_up_embedded_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_germanic" and context:character():is_embedded_in_military_force() and char_rank_between(context:character(), 2, 3))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_germanic_rank_up_embedded_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_germanic_travellers_robes", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_germanic_rank_up_embedded_rank_4_5 ]]--

function att_trig_priest_germanic_rank_up_embedded_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_germanic" and context:character():is_embedded_in_military_force() and char_rank_between(context:character(), 4, 5))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_germanic_rank_up_embedded_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_lar_familiaris_statuettes", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_germanic_rank_up_embedded_rank_6_7 ]]--

function att_trig_priest_germanic_rank_up_embedded_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_germanic" and context:character():is_embedded_in_military_force() and char_rank_between(context:character(), 6, 7))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_germanic_rank_up_embedded_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_germanic_sacrificial_robes", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_germanic_rank_up_embedded_rank_8 ]]--

function att_trig_priest_germanic_rank_up_embedded_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_germanic" and context:character():is_embedded_in_military_force() and context:character():rank() == 8)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_germanic_rank_up_embedded_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_statuette_of_ziu", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_germanic_rank_up_embedded_rank_9 ]]--

function att_trig_priest_germanic_rank_up_embedded_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_germanic" and context:character():is_embedded_in_military_force() and context:character():rank() == 9)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_germanic_rank_up_embedded_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_germanic_festival_robes", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_germanic_rank_up_not_embedded_not_deployed_rank_10 ]]--

function att_trig_priest_germanic_rank_up_not_embedded_not_deployed_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_germanic" and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and context:character():rank() == 10)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_germanic_rank_up_not_embedded_not_deployed_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_hammer_amulet_of_donar", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_germanic_rank_up_not_embedded_not_deployed_rank_2_3 ]]--

function att_trig_priest_germanic_rank_up_not_embedded_not_deployed_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_germanic" and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and char_rank_between(context:character(), 2, 3))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_germanic_rank_up_not_embedded_not_deployed_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_pagan_convert", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_germanic_rank_up_not_embedded_not_deployed_rank_4_5 ]]--

function att_trig_priest_germanic_rank_up_not_embedded_not_deployed_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_germanic" and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and char_rank_between(context:character(), 4, 5))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_germanic_rank_up_not_embedded_not_deployed_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_white_stag_pelt", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_germanic_rank_up_not_embedded_not_deployed_rank_6_7 ]]--

function att_trig_priest_germanic_rank_up_not_embedded_not_deployed_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_germanic" and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and char_rank_between(context:character(), 6, 7))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_germanic_rank_up_not_embedded_not_deployed_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_pagan_follower", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_germanic_rank_up_not_embedded_not_deployed_rank_8 ]]--

function att_trig_priest_germanic_rank_up_not_embedded_not_deployed_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_germanic" and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and context:character():rank() == 8)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_germanic_rank_up_not_embedded_not_deployed_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_augurs_cloak", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_germanic_rank_up_not_embedded_not_deployed_rank_9 ]]--

function att_trig_priest_germanic_rank_up_not_embedded_not_deployed_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_germanic" and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and context:character():rank() == 9)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_germanic_rank_up_not_embedded_not_deployed_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_pagan_disciple", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_manichaeist_rank_up_deployed_rank_10 ]]--

function att_trig_priest_manichaeist_rank_up_deployed_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_east_manichaeism" and context:character():is_deployed() and context:character():rank() == 10)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_manichaeist_rank_up_deployed_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_mahistan", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_manichaeist_rank_up_deployed_rank_2_3 ]]--

function att_trig_priest_manichaeist_rank_up_deployed_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_east_manichaeism" and context:character():is_deployed() and char_rank_between(context:character(), 2, 3))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_manichaeist_rank_up_deployed_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_arzhang", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_manichaeist_rank_up_deployed_rank_4_5 ]]--

function att_trig_priest_manichaeist_rank_up_deployed_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_east_manichaeism" and context:character():is_deployed() and char_rank_between(context:character(), 4, 5))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_manichaeist_rank_up_deployed_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_hearer", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_manichaeist_rank_up_deployed_rank_6_7 ]]--

function att_trig_priest_manichaeist_rank_up_deployed_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_east_manichaeism" and context:character():is_deployed() and char_rank_between(context:character(), 6, 7))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_manichaeist_rank_up_deployed_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_the_evangelion", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_manichaeist_rank_up_deployed_rank_8 ]]--

function att_trig_priest_manichaeist_rank_up_deployed_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_east_manichaeism" and context:character():is_deployed() and context:character():rank() == 8)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_manichaeist_rank_up_deployed_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_elect", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_manichaeist_rank_up_deployed_rank_9 ]]--

function att_trig_priest_manichaeist_rank_up_deployed_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_east_manichaeism" and context:character():is_deployed() and context:character():rank() == 9)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_manichaeist_rank_up_deployed_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_incantation_bowl", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_manichaeist_rank_up_embedded_rank_10 ]]--

function att_trig_priest_manichaeist_rank_up_embedded_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_east_manichaeism" and context:character():is_embedded_in_military_force() and context:character():rank() == 10)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_manichaeist_rank_up_embedded_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_depiction_of_the_third_creation", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_manichaeist_rank_up_embedded_rank_2_3 ]]--

function att_trig_priest_manichaeist_rank_up_embedded_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_east_manichaeism" and context:character():is_embedded_in_military_force() and char_rank_between(context:character(), 2, 3))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_manichaeist_rank_up_embedded_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_mani_codex", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_manichaeist_rank_up_embedded_rank_4_5 ]]--

function att_trig_priest_manichaeist_rank_up_embedded_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_east_manichaeism" and context:character():is_embedded_in_military_force() and char_rank_between(context:character(), 4, 5))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_manichaeist_rank_up_embedded_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_statuette_of_bellona", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_manichaeist_rank_up_embedded_rank_6_7 ]]--

function att_trig_priest_manichaeist_rank_up_embedded_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_east_manichaeism" and context:character():is_embedded_in_military_force() and char_rank_between(context:character(), 6, 7))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_manichaeist_rank_up_embedded_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_depiction_of_the_second_creation", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_manichaeist_rank_up_embedded_rank_8 ]]--

function att_trig_priest_manichaeist_rank_up_embedded_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_east_manichaeism" and context:character():is_embedded_in_military_force() and context:character():rank() == 8)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_manichaeist_rank_up_embedded_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_alms_clothing", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_manichaeist_rank_up_embedded_rank_9 ]]--

function att_trig_priest_manichaeist_rank_up_embedded_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_east_manichaeism" and context:character():is_embedded_in_military_force() and context:character():rank() == 9)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_manichaeist_rank_up_embedded_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_robe_of_glory", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_manichaeist_rank_up_not_embedded_not_deployed_rank_10 ]]--

function att_trig_priest_manichaeist_rank_up_not_embedded_not_deployed_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_east_manichaeism" and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and context:character():rank() == 10)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_manichaeist_rank_up_not_embedded_not_deployed_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_shield_of_light", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_manichaeist_rank_up_not_embedded_not_deployed_rank_2_3 ]]--

function att_trig_priest_manichaeist_rank_up_not_embedded_not_deployed_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_east_manichaeism" and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and char_rank_between(context:character(), 2, 3))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_manichaeist_rank_up_not_embedded_not_deployed_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_manichaean_convert", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_manichaeist_rank_up_not_embedded_not_deployed_rank_4_5 ]]--

function att_trig_priest_manichaeist_rank_up_not_embedded_not_deployed_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_east_manichaeism" and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and char_rank_between(context:character(), 4, 5))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_manichaeist_rank_up_not_embedded_not_deployed_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_white_cap", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_manichaeist_rank_up_not_embedded_not_deployed_rank_6_7 ]]--

function att_trig_priest_manichaeist_rank_up_not_embedded_not_deployed_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_east_manichaeism" and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and char_rank_between(context:character(), 6, 7))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_manichaeist_rank_up_not_embedded_not_deployed_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_white_robes", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_manichaeist_rank_up_not_embedded_not_deployed_rank_8 ]]--

function att_trig_priest_manichaeist_rank_up_not_embedded_not_deployed_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_east_manichaeism" and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and context:character():rank() == 8)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_manichaeist_rank_up_not_embedded_not_deployed_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_manichaean_follower", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_manichaeist_rank_up_not_embedded_not_deployed_rank_9 ]]--

function att_trig_priest_manichaeist_rank_up_not_embedded_not_deployed_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_east_manichaeism" and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and context:character():rank() == 9)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_manichaeist_rank_up_not_embedded_not_deployed_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_manichaean_disciple", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_multi_turn_move_on_land_not_moved_rank_2_4 ]]--

function att_trig_priest_multi_turn_move_on_land_not_moved_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():action_points_remaining_percent() == 0 and char_rank_between(context:character(), 2, 4))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_priest_multi_turn_move_on_land_not_moved_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_camel_dealer", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_multi_turn_move_on_land_not_moved_rank_5_7 ]]--

function att_trig_priest_multi_turn_move_on_land_not_moved_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():action_points_remaining_percent() == 0 and char_rank_between(context:character(), 5, 7))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_priest_multi_turn_move_on_land_not_moved_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_honest_man", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_multi_turn_move_on_land_not_moved_rank_8_10 ]]--

function att_trig_priest_multi_turn_move_on_land_not_moved_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():action_points_remaining_percent() == 0 and char_rank_between(context:character(), 8, 10))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_priest_multi_turn_move_on_land_not_moved_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_emissary", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_orthodox_rank_up_deployed_rank_10 ]]--

function att_trig_priest_orthodox_rank_up_deployed_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_orthodox" and context:character():rank() == 10)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_orthodox_rank_up_deployed_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_orthodox_presbyter", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_orthodox_rank_up_deployed_rank_2_3 ]]--

function att_trig_priest_orthodox_rank_up_deployed_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_orthodox" and char_rank_between(context:character(), 2, 3))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_orthodox_rank_up_deployed_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_prosphora", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_orthodox_rank_up_deployed_rank_4_5 ]]--

function att_trig_priest_orthodox_rank_up_deployed_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_orthodox" and char_rank_between(context:character(), 4, 5))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_orthodox_rank_up_deployed_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_anchorite", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_orthodox_rank_up_deployed_rank_6_7 ]]--

function att_trig_priest_orthodox_rank_up_deployed_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_orthodox" and char_rank_between(context:character(), 6, 7))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_orthodox_rank_up_deployed_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_speaker_in_tongues", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_orthodox_rank_up_deployed_rank_8 ]]--

function att_trig_priest_orthodox_rank_up_deployed_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_orthodox" and context:character():rank() == 8)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_orthodox_rank_up_deployed_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_orthodox_episcopal_gloves", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_orthodox_rank_up_deployed_rank_9 ]]--

function att_trig_priest_orthodox_rank_up_deployed_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_orthodox" and context:character():rank() == 9)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_orthodox_rank_up_deployed_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_diskos", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_orthodox_rank_up_embedded_rank_10 ]]--

function att_trig_priest_orthodox_rank_up_embedded_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_orthodox" and context:character():rank() == 10)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_orthodox_rank_up_embedded_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_christi_monogramma", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_orthodox_rank_up_embedded_rank_2_3 ]]--

function att_trig_priest_orthodox_rank_up_embedded_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_orthodox" and char_rank_between(context:character(), 2, 3))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_orthodox_rank_up_embedded_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_orthodox_zone", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_orthodox_rank_up_embedded_rank_4_5 ]]--

function att_trig_priest_orthodox_rank_up_embedded_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_orthodox" and char_rank_between(context:character(), 4, 5))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_orthodox_rank_up_embedded_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_depiction_of_the_first_creation", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_orthodox_rank_up_embedded_rank_6_7 ]]--

function att_trig_priest_orthodox_rank_up_embedded_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_orthodox" and char_rank_between(context:character(), 6, 7))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_orthodox_rank_up_embedded_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_antimension", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_orthodox_rank_up_embedded_rank_8 ]]--

function att_trig_priest_orthodox_rank_up_embedded_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_orthodox" and context:character():rank() == 8)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_orthodox_rank_up_embedded_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_orthodox_bible", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_orthodox_rank_up_embedded_rank_9 ]]--

function att_trig_priest_orthodox_rank_up_embedded_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_orthodox" and context:character():rank() == 9)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_orthodox_rank_up_embedded_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_orthodox_ecclesiastical_ring", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_orthodox_rank_up_not_embedded_not_deployed_rank_10 ]]--

function att_trig_priest_orthodox_rank_up_not_embedded_not_deployed_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_orthodox" and context:character():rank() == 10)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_orthodox_rank_up_not_embedded_not_deployed_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_epigonation", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_orthodox_rank_up_not_embedded_not_deployed_rank_2_3 ]]--

function att_trig_priest_orthodox_rank_up_not_embedded_not_deployed_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_orthodox" and char_rank_between(context:character(), 2, 3))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_orthodox_rank_up_not_embedded_not_deployed_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_orthodox_convert", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_orthodox_rank_up_not_embedded_not_deployed_rank_4_5 ]]--

function att_trig_priest_orthodox_rank_up_not_embedded_not_deployed_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_orthodox" and char_rank_between(context:character(), 4, 5))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_orthodox_rank_up_not_embedded_not_deployed_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_sticharion", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_orthodox_rank_up_not_embedded_not_deployed_rank_6_7 ]]--

function att_trig_priest_orthodox_rank_up_not_embedded_not_deployed_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_orthodox" and char_rank_between(context:character(), 6, 7))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_orthodox_rank_up_not_embedded_not_deployed_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_orthodox_follower", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_orthodox_rank_up_not_embedded_not_deployed_rank_8 ]]--

function att_trig_priest_orthodox_rank_up_not_embedded_not_deployed_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_orthodox" and context:character():rank() == 8)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_orthodox_rank_up_not_embedded_not_deployed_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_epitrachelion", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_orthodox_rank_up_not_embedded_not_deployed_rank_9 ]]--

function att_trig_priest_orthodox_rank_up_not_embedded_not_deployed_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_chr_orthodox" and context:character():rank() == 9)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_orthodox_rank_up_not_embedded_not_deployed_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_orthodox_disciple", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_rank_up_deployed_rank_10 ]]--

function att_trig_priest_rank_up_deployed_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():rank() == 10)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_rank_up_deployed_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_saints_cloak", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_rank_up_deployed_rank_2_3 ]]--

function att_trig_priest_rank_up_deployed_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():is_deployed() and char_rank_between(context:character(), 2, 3))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_rank_up_deployed_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_bolt_of_cloth", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_rank_up_deployed_rank_4_5 ]]--

function att_trig_priest_rank_up_deployed_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():is_deployed() and char_rank_between(context:character(), 4, 5))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_rank_up_deployed_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_ritual_necklace", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_rank_up_deployed_rank_6_7 ]]--

function att_trig_priest_rank_up_deployed_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():is_deployed() and char_rank_between(context:character(), 6, 7))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_rank_up_deployed_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_martyrs_cloak", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_rank_up_deployed_rank_8 ]]--

function att_trig_priest_rank_up_deployed_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():is_deployed() and context:character():rank() == 8)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_rank_up_deployed_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_cingulum", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_rank_up_deployed_rank_9 ]]--

function att_trig_priest_rank_up_deployed_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():is_deployed() and context:character():rank() == 9)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_rank_up_deployed_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_flying_carpet", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_rank_up_not_embedded_not_deployed_rank_2_4 ]]--

function att_trig_priest_rank_up_not_embedded_not_deployed_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and char_rank_between(context:character(), 2, 4))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_rank_up_not_embedded_not_deployed_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_nebris", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_rank_up_not_embedded_not_deployed_rank_5_7 ]]--

function att_trig_priest_rank_up_not_embedded_not_deployed_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and char_rank_between(context:character(), 5, 7))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_rank_up_not_embedded_not_deployed_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_aegis", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_rank_up_not_embedded_not_deployed_rank_8_10 ]]--

function att_trig_priest_rank_up_not_embedded_not_deployed_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and char_rank_between(context:character(), 8, 10))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_rank_up_not_embedded_not_deployed_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_caracalla", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_roman_rank_up_deployed_rank_10 ]]--

function att_trig_priest_roman_rank_up_deployed_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_roman" and context:character():rank() == 10)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_roman_rank_up_deployed_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_priest_of_jupiter_optimus_maximus", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_roman_rank_up_deployed_rank_2_3 ]]--

function att_trig_priest_roman_rank_up_deployed_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_roman" and char_rank_between(context:character(), 2, 3))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_roman_rank_up_deployed_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_mithras_bull_model", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_roman_rank_up_deployed_rank_4_5 ]]--

function att_trig_priest_roman_rank_up_deployed_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_roman" and char_rank_between(context:character(), 4, 5))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_roman_rank_up_deployed_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_priest_of_epona", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_roman_rank_up_deployed_rank_6_7 ]]--

function att_trig_priest_roman_rank_up_deployed_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_roman" and char_rank_between(context:character(), 6, 7))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_roman_rank_up_deployed_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_amulet_of_jupiter", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_roman_rank_up_deployed_rank_8 ]]--

function att_trig_priest_roman_rank_up_deployed_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_roman" and context:character():rank() == 8)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_roman_rank_up_deployed_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_priest_of_hercules", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_roman_rank_up_deployed_rank_9 ]]--

function att_trig_priest_roman_rank_up_deployed_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_roman" and context:character():rank() == 9)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_roman_rank_up_deployed_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_cup_of_bacchus", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_roman_rank_up_embedded_rank_10 ]]--

function att_trig_priest_roman_rank_up_embedded_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_roman" and context:character():rank() == 10)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_roman_rank_up_embedded_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_anvil_of_hephaestus", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_roman_rank_up_embedded_rank_2_3 ]]--

function att_trig_priest_roman_rank_up_embedded_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_roman" and char_rank_between(context:character(), 2, 3))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_roman_rank_up_embedded_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_greco_roman_travellers_robes", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_roman_rank_up_embedded_rank_4_5 ]]--

function att_trig_priest_roman_rank_up_embedded_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_roman" and char_rank_between(context:character(), 4, 5))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_roman_rank_up_embedded_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_ichthys_fibula", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_roman_rank_up_embedded_rank_6_7 ]]--

function att_trig_priest_roman_rank_up_embedded_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_roman" and char_rank_between(context:character(), 6, 7))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_roman_rank_up_embedded_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_greco_roman_sacrificial_robes", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_roman_rank_up_embedded_rank_8 ]]--

function att_trig_priest_roman_rank_up_embedded_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_roman" and context:character():rank() == 8)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_roman_rank_up_embedded_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_statuette_of_mars", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_roman_rank_up_embedded_rank_9 ]]--

function att_trig_priest_roman_rank_up_embedded_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_roman" and context:character():rank() == 9)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_roman_rank_up_embedded_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_greco_roman_festival_robes", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_roman_rank_up_not_embedded_not_deployed_rank_10 ]]--

function att_trig_priest_roman_rank_up_not_embedded_not_deployed_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_roman" and context:character():rank() == 10)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_roman_rank_up_not_embedded_not_deployed_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_lionskin_cloak", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_roman_rank_up_not_embedded_not_deployed_rank_2_3 ]]--

function att_trig_priest_roman_rank_up_not_embedded_not_deployed_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_roman" and char_rank_between(context:character(), 2, 3))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_roman_rank_up_not_embedded_not_deployed_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_greco_roman_convert", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_roman_rank_up_not_embedded_not_deployed_rank_4_5 ]]--

function att_trig_priest_roman_rank_up_not_embedded_not_deployed_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_roman" and char_rank_between(context:character(), 4, 5))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_roman_rank_up_not_embedded_not_deployed_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_salian_apex", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_roman_rank_up_not_embedded_not_deployed_rank_6_7 ]]--

function att_trig_priest_roman_rank_up_not_embedded_not_deployed_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_roman" and char_rank_between(context:character(), 6, 7))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_roman_rank_up_not_embedded_not_deployed_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_greco_roman_follower", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_roman_rank_up_not_embedded_not_deployed_rank_8 ]]--

function att_trig_priest_roman_rank_up_not_embedded_not_deployed_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_roman" and context:character():rank() == 8)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_roman_rank_up_not_embedded_not_deployed_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_cinctus_gabinus", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_roman_rank_up_not_embedded_not_deployed_rank_9 ]]--

function att_trig_priest_roman_rank_up_not_embedded_not_deployed_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_roman" and context:character():rank() == 9)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_roman_rank_up_not_embedded_not_deployed_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_greco_roman_disciple", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_tengri_rank_up_deployed_rank_10 ]]--

function att_trig_priest_tengri_rank_up_deployed_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_tengri" and context:character():rank() == 10)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_tengri_rank_up_deployed_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_bozkurt", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_tengri_rank_up_deployed_rank_2_3 ]]--

function att_trig_priest_tengri_rank_up_deployed_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_tengri" and char_rank_between(context:character(), 2, 3))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_tengri_rank_up_deployed_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_flint", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_tengri_rank_up_deployed_rank_4_5 ]]--

function att_trig_priest_tengri_rank_up_deployed_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_tengri" and char_rank_between(context:character(), 4, 5))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_tengri_rank_up_deployed_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_tatar_ubyr", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_tengri_rank_up_deployed_rank_6_7 ]]--

function att_trig_priest_tengri_rank_up_deployed_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_tengri" and char_rank_between(context:character(), 6, 7))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_tengri_rank_up_deployed_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_birch_branch", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_tengri_rank_up_deployed_rank_8 ]]--

function att_trig_priest_tengri_rank_up_deployed_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_tengri" and context:character():rank() == 8)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_tengri_rank_up_deployed_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_kam", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_tengri_rank_up_deployed_rank_9 ]]--

function att_trig_priest_tengri_rank_up_deployed_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_tengri" and context:character():rank() == 9)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_tengri_rank_up_deployed_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_fire_of_ut_ana", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_tengri_rank_up_embedded_rank_10 ]]--

function att_trig_priest_tengri_rank_up_embedded_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_tengri" and context:character():rank() == 10)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_tengri_rank_up_embedded_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_statuette_of_tengri_han", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_tengri_rank_up_embedded_rank_2_3 ]]--

function att_trig_priest_tengri_rank_up_embedded_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_tengri" and char_rank_between(context:character(), 2, 3))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_tengri_rank_up_embedded_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_green_robes_of_the_earth", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_tengri_rank_up_embedded_rank_4_5 ]]--

function att_trig_priest_tengri_rank_up_embedded_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_tengri" and char_rank_between(context:character(), 4, 5))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_tengri_rank_up_embedded_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_statuette_of_eje", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_tengri_rank_up_embedded_rank_6_7 ]]--

function att_trig_priest_tengri_rank_up_embedded_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_tengri" and char_rank_between(context:character(), 6, 7))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_tengri_rank_up_embedded_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_red_robes_of_marriage", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_tengri_rank_up_embedded_rank_8 ]]--

function att_trig_priest_tengri_rank_up_embedded_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_tengri" and context:character():rank() == 8)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_tengri_rank_up_embedded_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_statuette_of_kuar", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_tengri_rank_up_embedded_rank_9 ]]--

function att_trig_priest_tengri_rank_up_embedded_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_tengri" and context:character():rank() == 9)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_tengri_rank_up_embedded_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_blue_robes_of_the_sky", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_tengri_rank_up_not_embedded_not_deployed_rank_10 ]]--

function att_trig_priest_tengri_rank_up_not_embedded_not_deployed_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_tengri" and context:character():rank() == 10)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_tengri_rank_up_not_embedded_not_deployed_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_white_and_blue_ribbon", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_tengri_rank_up_not_embedded_not_deployed_rank_10_hunnic ]]--

function att_trig_priest_tengri_rank_up_not_embedded_not_deployed_rank_10_hunnic_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_tengri" and context:character():rank() == 10) and context:character():faction():subculture() == "att_sub_cult_nomadic_hunnic"
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_tengri_rank_up_not_embedded_not_deployed_rank_10_hunnic_impl(context) then
		return true
	end
	return false
end

--[[ att_trig_priest_tengri_rank_up_not_embedded_not_deployed_rank_2_3 ]]--

function att_trig_priest_tengri_rank_up_not_embedded_not_deployed_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_tengri" and char_rank_between(context:character(), 2, 3))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_tengri_rank_up_not_embedded_not_deployed_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_tengri_convert", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_tengri_rank_up_not_embedded_not_deployed_rank_2_3_hunnic ]]--

function att_trig_priest_tengri_rank_up_not_embedded_not_deployed_rank_2_3_hunnic_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_tengri" and char_rank_between(context:character(), 2, 3)) and context:character():faction():subculture() == "att_sub_cult_nomadic_hunnic"
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_tengri_rank_up_not_embedded_not_deployed_rank_2_3_hunnic_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_tengri_convert_hunnic", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_tengri_rank_up_not_embedded_not_deployed_rank_4_5 ]]--

function att_trig_priest_tengri_rank_up_not_embedded_not_deployed_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_tengri" and char_rank_between(context:character(), 4, 5))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_tengri_rank_up_not_embedded_not_deployed_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_felt_tunic", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_tengri_rank_up_not_embedded_not_deployed_rank_4_5_hunnic ]]--

function att_trig_priest_tengri_rank_up_not_embedded_not_deployed_rank_4_5_hunnic_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_tengri" and char_rank_between(context:character(), 4, 5)) and context:character():faction():subculture() == "att_sub_cult_nomadic_hunnic"
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_tengri_rank_up_not_embedded_not_deployed_rank_4_5_hunnic_impl(context) then
		return true
	end
	return false
end

--[[ att_trig_priest_tengri_rank_up_not_embedded_not_deployed_rank_6_7 ]]--

function att_trig_priest_tengri_rank_up_not_embedded_not_deployed_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_tengri" and char_rank_between(context:character(), 6, 7))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_tengri_rank_up_not_embedded_not_deployed_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_tengri_follower", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_tengri_rank_up_not_embedded_not_deployed_rank_6_7_hunnic ]]--

function att_trig_priest_tengri_rank_up_not_embedded_not_deployed_rank_6_7_hunnic_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_tengri" and char_rank_between(context:character(), 6, 7)) and context:character():faction():subculture() == "att_sub_cult_nomadic_hunnic"
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_tengri_rank_up_not_embedded_not_deployed_rank_6_7_hunnic_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_tengri_follower_hunnic", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_tengri_rank_up_not_embedded_not_deployed_rank_8 ]]--

function att_trig_priest_tengri_rank_up_not_embedded_not_deployed_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_tengri" and context:character():rank() == 8)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_tengri_rank_up_not_embedded_not_deployed_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_ul_durbe", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_tengri_rank_up_not_embedded_not_deployed_rank_8_hunnic ]]--

function att_trig_priest_tengri_rank_up_not_embedded_not_deployed_rank_8_hunnic_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_tengri" and context:character():rank() == 8) and context:character():faction():subculture() == "att_sub_cult_nomadic_hunnic"
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_tengri_rank_up_not_embedded_not_deployed_rank_8_hunnic_impl(context) then
		return true
	end
	return false
end

--[[ att_trig_priest_tengri_rank_up_not_embedded_not_deployed_rank_9 ]]--

function att_trig_priest_tengri_rank_up_not_embedded_not_deployed_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_tengri" and context:character():rank() == 9)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_tengri_rank_up_not_embedded_not_deployed_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_tengri_disciple", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_tengri_rank_up_not_embedded_not_deployed_rank_9_hunnic ]]--

function att_trig_priest_tengri_rank_up_not_embedded_not_deployed_rank_9_hunnic_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_pag_tengri" and context:character():rank() == 9) and context:character():faction():subculture() == "att_sub_cult_nomadic_hunnic"
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_tengri_rank_up_not_embedded_not_deployed_rank_9_hunnic_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_tengri_disciple_hunnic", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_wounded_rank_10 ]]--

function att_trig_priest_wounded_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():rank() == 10)
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_priest_wounded_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_physician", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_wounded_rank_2_3 ]]--

function att_trig_priest_wounded_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and char_rank_between(context:character(), 2, 3))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_priest_wounded_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_seax", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_wounded_rank_4_5 ]]--

function att_trig_priest_wounded_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and char_rank_between(context:character(), 4, 5))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_priest_wounded_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_over_protective_nanny", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_wounded_rank_6_7 ]]--

function att_trig_priest_wounded_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and char_rank_between(context:character(), 6, 7))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_priest_wounded_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_parazonium", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_wounded_rank_8_9 ]]--

function att_trig_priest_wounded_rank_8_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and char_rank_between(context:character(), 8, 9))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_priest_wounded_rank_8_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_medicus", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_zoroastrian_rank_up_deployed_rank_10 ]]--

function att_trig_priest_zoroastrian_rank_up_deployed_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_east_zoroastrian" and context:character():rank() == 10)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_zoroastrian_rank_up_deployed_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_mobed", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_zoroastrian_rank_up_deployed_rank_2_3 ]]--

function att_trig_priest_zoroastrian_rank_up_deployed_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_east_zoroastrian" and char_rank_between(context:character(), 2, 3))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_zoroastrian_rank_up_deployed_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_barsom", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_zoroastrian_rank_up_deployed_rank_4_5 ]]--

function att_trig_priest_zoroastrian_rank_up_deployed_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_east_zoroastrian" and char_rank_between(context:character(), 4, 5))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_zoroastrian_rank_up_deployed_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_herbad", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_zoroastrian_rank_up_deployed_rank_6_7 ]]--

function att_trig_priest_zoroastrian_rank_up_deployed_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_east_zoroastrian" and char_rank_between(context:character(), 6, 7))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_zoroastrian_rank_up_deployed_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_book_of_arda_viraf", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_zoroastrian_rank_up_deployed_rank_8 ]]--

function att_trig_priest_zoroastrian_rank_up_deployed_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_east_zoroastrian" and context:character():rank() == 8)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_zoroastrian_rank_up_deployed_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_pyraethi", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_zoroastrian_rank_up_deployed_rank_9 ]]--

function att_trig_priest_zoroastrian_rank_up_deployed_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_east_zoroastrian" and context:character():rank() == 9)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_zoroastrian_rank_up_deployed_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_the_avesta", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_zoroastrian_rank_up_embedded_rank_10 ]]--

function att_trig_priest_zoroastrian_rank_up_embedded_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_east_zoroastrian" and context:character():rank() == 10)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_zoroastrian_rank_up_embedded_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_fire_vessel", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_zoroastrian_rank_up_embedded_rank_2_3 ]]--

function att_trig_priest_zoroastrian_rank_up_embedded_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_east_zoroastrian" and char_rank_between(context:character(), 2, 3))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_zoroastrian_rank_up_embedded_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_hooded_cap", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_zoroastrian_rank_up_embedded_rank_4_5 ]]--

function att_trig_priest_zoroastrian_rank_up_embedded_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_east_zoroastrian" and char_rank_between(context:character(), 4, 5))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_zoroastrian_rank_up_embedded_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_burning_glass", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_zoroastrian_rank_up_embedded_rank_6_7 ]]--

function att_trig_priest_zoroastrian_rank_up_embedded_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_east_zoroastrian" and char_rank_between(context:character(), 6, 7))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_zoroastrian_rank_up_embedded_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_sleeved_mantle", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_zoroastrian_rank_up_embedded_rank_8 ]]--

function att_trig_priest_zoroastrian_rank_up_embedded_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_east_zoroastrian" and context:character():rank() == 8)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_zoroastrian_rank_up_embedded_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_priest_haoma_plant", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_zoroastrian_rank_up_embedded_rank_9 ]]--

function att_trig_priest_zoroastrian_rank_up_embedded_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_east_zoroastrian" and context:character():rank() == 9)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_zoroastrian_rank_up_embedded_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_faravahar_pendant", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_zoroastrian_rank_up_not_embedded_not_deployed_rank_10 ]]--

function att_trig_priest_zoroastrian_rank_up_not_embedded_not_deployed_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_east_zoroastrian" and context:character():rank() == 10)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_zoroastrian_rank_up_not_embedded_not_deployed_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_kusti", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_zoroastrian_rank_up_not_embedded_not_deployed_rank_2_3 ]]--

function att_trig_priest_zoroastrian_rank_up_not_embedded_not_deployed_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_east_zoroastrian" and char_rank_between(context:character(), 2, 3))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_zoroastrian_rank_up_not_embedded_not_deployed_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_zoroastrian_convert", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_zoroastrian_rank_up_not_embedded_not_deployed_rank_4_5 ]]--

function att_trig_priest_zoroastrian_rank_up_not_embedded_not_deployed_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_east_zoroastrian" and char_rank_between(context:character(), 4, 5))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_zoroastrian_rank_up_not_embedded_not_deployed_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_varsa", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_zoroastrian_rank_up_not_embedded_not_deployed_rank_6_7 ]]--

function att_trig_priest_zoroastrian_rank_up_not_embedded_not_deployed_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_east_zoroastrian" and char_rank_between(context:character(), 6, 7))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_zoroastrian_rank_up_not_embedded_not_deployed_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_zoroastrian_follower", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_zoroastrian_rank_up_not_embedded_not_deployed_rank_8 ]]--

function att_trig_priest_zoroastrian_rank_up_not_embedded_not_deployed_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_east_zoroastrian" and context:character():rank() == 8)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_zoroastrian_rank_up_not_embedded_not_deployed_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_priest_sudreh", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_priest_zoroastrian_rank_up_not_embedded_not_deployed_rank_9 ]]--

function att_trig_priest_zoroastrian_rank_up_not_embedded_not_deployed_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("priest") and context:character():faction():state_religion() == "att_rel_east_zoroastrian" and context:character():rank() == 9)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_priest_zoroastrian_rank_up_not_embedded_not_deployed_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_priest_zoroastrian_disciple", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_action_critical_failure_rank_2_4 ]]--

function att_trig_spy_action_critical_failure_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:mission_result_critial_failure() and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_spy_action_critical_failure_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_spy_eastern_scribe", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_action_critical_failure_rank_5_7 ]]--

function att_trig_spy_action_critical_failure_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:mission_result_critial_failure() and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_spy_action_critical_failure_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_spy_pet_jackdaw", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_action_critical_failure_rank_8_10 ]]--

function att_trig_spy_action_critical_failure_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:mission_result_critial_failure() and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_spy_action_critical_failure_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_spy_numismatist", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_action_opportune_failure_rank_10 ]]--

function att_trig_spy_action_opportune_failure_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:mission_result_opportune_failure() and context:character():rank() == 10)
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_spy_action_opportune_failure_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_spy_pet_monkey", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_action_opportune_failure_rank_2_3 ]]--

function att_trig_spy_action_opportune_failure_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:mission_result_opportune_failure() and char_rank_between(context:character(), 2, 3))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_spy_action_opportune_failure_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_spy_false_beard", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_action_opportune_failure_rank_4_5 ]]--

function att_trig_spy_action_opportune_failure_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:mission_result_opportune_failure() and char_rank_between(context:character(), 4, 5))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_spy_action_opportune_failure_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_spy_guard_dog", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_action_opportune_failure_rank_6_7 ]]--

function att_trig_spy_action_opportune_failure_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:mission_result_opportune_failure() and char_rank_between(context:character(), 6, 7))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_spy_action_opportune_failure_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_spy_hair_dye", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_action_opportune_failure_rank_8 ]]--

function att_trig_spy_action_opportune_failure_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:mission_result_opportune_failure() and context:character():rank() == 8)
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_spy_action_opportune_failure_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_spy_pet_snake", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_action_opportune_failure_rank_9 ]]--

function att_trig_spy_action_opportune_failure_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:mission_result_opportune_failure() and context:character():rank() == 9)
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_spy_action_opportune_failure_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_spy_wigs_&_disguises", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_action_success_assassinate_rank_2_4 ]]--

function att_trig_spy_action_success_assassinate_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_spy_hinder_character_assassinate" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_spy_action_success_assassinate_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_spy_tincture_of_hemlock", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_action_success_assassinate_rank_5_7 ]]--

function att_trig_spy_action_success_assassinate_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_spy_hinder_character_assassinate" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_spy_action_success_assassinate_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_spy_poisoned_feather", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_action_success_assassinate_rank_8_10 ]]--

function att_trig_spy_action_success_assassinate_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_spy_hinder_character_assassinate" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_spy_action_success_assassinate_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_spy_atropa_belladonna", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_action_success_deceive_rank_2_4 ]]--

function att_trig_spy_action_success_deceive_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_spy_hinder_character_deceive" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_spy_action_success_deceive_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_spy_villager_disguise", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_action_success_deceive_rank_5_7 ]]--

function att_trig_spy_action_success_deceive_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_spy_hinder_character_deceive" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_spy_action_success_deceive_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_spy_leper_disguise", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_action_success_deceive_rank_8_10 ]]--

function att_trig_spy_action_success_deceive_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_spy_hinder_character_deceive" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_spy_action_success_deceive_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_spy_messenger_disguise", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_action_success_exploit_corruption_rank_2_4 ]]--

function att_trig_spy_action_success_exploit_corruption_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_spy_hinder_settlement_exploit_corruption" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_spy_action_success_exploit_corruption_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_spy_fake_tax_chest", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_action_success_exploit_corruption_rank_5_7 ]]--

function att_trig_spy_action_success_exploit_corruption_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_spy_hinder_settlement_exploit_corruption" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_spy_action_success_exploit_corruption_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_spy_lewd_wax_carving", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_action_success_exploit_corruption_rank_8_10 ]]--

function att_trig_spy_action_success_exploit_corruption_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_spy_hinder_settlement_exploit_corruption" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_spy_action_success_exploit_corruption_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_spy_acylis", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_action_success_extort_rank_2_4 ]]--

function att_trig_spy_action_success_extort_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_spy_hinder_character_extort" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_spy_action_success_extort_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_spy_curse_doll", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_action_success_extort_rank_5_7 ]]--

function att_trig_spy_action_success_extort_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_spy_hinder_character_extort" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_spy_action_success_extort_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_spy_curse_tablet", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_action_success_extort_rank_8_10 ]]--

function att_trig_spy_action_success_extort_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_spy_hinder_character_extort" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_spy_action_success_extort_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_spy_scroll_of_voces_mysticae", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_action_success_gather_intelligence_rank_2_4 ]]--

function att_trig_spy_action_success_gather_intelligence_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_spy_hinder_army_gather_intelligence" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_spy_action_success_gather_intelligence_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_spy_old_man", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_action_success_gather_intelligence_rank_5_7 ]]--

function att_trig_spy_action_success_gather_intelligence_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_spy_hinder_army_gather_intelligence" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_spy_action_success_gather_intelligence_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_spy_master_of_thieves", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_action_success_gather_intelligence_rank_8_10 ]]--

function att_trig_spy_action_success_gather_intelligence_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_spy_hinder_army_gather_intelligence" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_spy_action_success_gather_intelligence_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_spy_geomancer", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_action_success_hinder_development_rank_2_4 ]]--

function att_trig_spy_action_success_hinder_development_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_spy_hinder_settlement_misdirect_administration" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_spy_action_success_hinder_development_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_spy_refugee_outfit", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_action_success_hinder_development_rank_5_7 ]]--

function att_trig_spy_action_success_hinder_development_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_spy_hinder_settlement_misdirect_administration" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_spy_action_success_hinder_development_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_spy_gromas_outfit", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_action_success_hinder_development_rank_8_10 ]]--

function att_trig_spy_action_success_hinder_development_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_spy_hinder_settlement_misdirect_administration" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_spy_action_success_hinder_development_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_spy_agrimensors_outfit", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_action_success_infiltrate_rank_2_3 ]]--

function att_trig_spy_action_success_infiltrate_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_spy_passive_ability_infiltrate" and char_rank_between(context:character(), 2, 3))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_spy_action_success_infiltrate_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_spy_hooded_cloak", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_action_success_infiltrate_rank_4_6 ]]--

function att_trig_spy_action_success_infiltrate_rank_4_6_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_spy_passive_ability_infiltrate" and char_rank_between(context:character(), 4, 6))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_spy_action_success_infiltrate_rank_4_6_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_spy_caracallus", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_action_success_infiltrate_rank_7_8 ]]--

function att_trig_spy_action_success_infiltrate_rank_7_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_spy_passive_ability_infiltrate" and char_rank_between(context:character(), 7, 8))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_spy_action_success_infiltrate_rank_7_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_spy_beggar_disguise", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_action_success_infiltrate_rank_9_10 ]]--

function att_trig_spy_action_success_infiltrate_rank_9_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_spy_passive_ability_infiltrate" and char_rank_between(context:character(), 9, 10))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_spy_action_success_infiltrate_rank_9_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_spy_cursus_publicus_uniform", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_action_success_investigate_corruption_not_horde_rank_5_7 ]]--

function att_trig_spy_action_success_investigate_corruption_not_horde_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_spy_assist_province_investigate_corruption" and not context:character():faction():is_horde() and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_spy_action_success_investigate_corruption_not_horde_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_spy_census_records", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_action_success_investigate_corruption_not_horde_rank_8_10 ]]--

function att_trig_spy_action_success_investigate_corruption_not_horde_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_spy_assist_province_investigate_corruption" and not context:character():faction():is_horde() and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_spy_action_success_investigate_corruption_not_horde_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_spy_tax_permit", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_action_success_investigate_corruption_rank_2_4 ]]--

function att_trig_spy_action_success_investigate_corruption_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_spy_assist_province_investigate_corruption" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_spy_action_success_investigate_corruption_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_spy_house_registry", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_action_success_misdirect_army_rank_2_4 ]]--

function att_trig_spy_action_success_misdirect_army_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_spy_hinder_army_misdirect_army" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_spy_action_success_misdirect_army_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_spy_calcitrapa", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_action_success_misdirect_army_rank_5_7 ]]--

function att_trig_spy_action_success_misdirect_army_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_spy_hinder_army_misdirect_army" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_spy_action_success_misdirect_army_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_spy_naphtha", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_action_success_misdirect_army_rank_8_10 ]]--

function att_trig_spy_action_success_misdirect_army_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_spy_hinder_army_misdirect_army" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_spy_action_success_misdirect_army_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_spy_pala", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_action_success_ruin_provisions_rank_2_4 ]]--

function att_trig_spy_action_success_ruin_provisions_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_spy_hinder_army_poison_provisions" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_spy_action_success_ruin_provisions_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_spy_salt", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_action_success_ruin_provisions_rank_5_7 ]]--

function att_trig_spy_action_success_ruin_provisions_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_spy_hinder_army_poison_provisions" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_spy_action_success_ruin_provisions_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_spy_candle", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_action_success_ruin_provisions_rank_8_10 ]]--

function att_trig_spy_action_success_ruin_provisions_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_spy_hinder_army_poison_provisions" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_spy_action_success_ruin_provisions_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_spy_fire_tipped_arrow", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_action_success_ruin_stores_rank_2_4 ]]--

function att_trig_spy_action_success_ruin_stores_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_spy_hinder_settlement_poison_stores" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_spy_action_success_ruin_stores_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_spy_farmers_garb", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_action_success_ruin_stores_rank_5_7 ]]--

function att_trig_spy_action_success_ruin_stores_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_spy_hinder_settlement_poison_stores" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_spy_action_success_ruin_stores_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_spy_quartermasters_uniform", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_action_success_ruin_stores_rank_8_10 ]]--

function att_trig_spy_action_success_ruin_stores_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_spy_hinder_settlement_poison_stores" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_spy_action_success_ruin_stores_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_spy_clientes_outfit", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_action_success_scout_ahead_rank_2_4 ]]--

function att_trig_spy_action_success_scout_ahead_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_spy_assist_army_scout_ahead" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_spy_action_success_scout_ahead_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_spy_ibex_skin_cloak", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_action_success_scout_ahead_rank_5_7 ]]--

function att_trig_spy_action_success_scout_ahead_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_spy_assist_army_scout_ahead" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_spy_action_success_scout_ahead_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_spy_wolfskin_cloak", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_action_success_scout_ahead_rank_8_10 ]]--

function att_trig_spy_action_success_scout_ahead_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_spy_assist_army_scout_ahead" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_spy_action_success_scout_ahead_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_spy_tigerskin_cloak", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_multi_turn_move_on_land_not_moved_rank_2_3 ]]--

function att_trig_spy_multi_turn_move_on_land_not_moved_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:character():action_points_remaining_percent() == 0 and char_rank_between(context:character(), 2, 3))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_spy_multi_turn_move_on_land_not_moved_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_spy_gelding", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_multi_turn_move_on_land_not_moved_rank_4_6 ]]--

function att_trig_spy_multi_turn_move_on_land_not_moved_rank_4_6_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:character():action_points_remaining_percent() == 0 and char_rank_between(context:character(), 4, 6))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_spy_multi_turn_move_on_land_not_moved_rank_4_6_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_spy_wagon", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_multi_turn_move_on_land_not_moved_rank_7_8 ]]--

function att_trig_spy_multi_turn_move_on_land_not_moved_rank_7_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:character():action_points_remaining_percent() == 0 and char_rank_between(context:character(), 7, 8))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_spy_multi_turn_move_on_land_not_moved_rank_7_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_spy_horse_drawn_wagon", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_multi_turn_move_on_land_not_moved_rank_9_10 ]]--

function att_trig_spy_multi_turn_move_on_land_not_moved_rank_9_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:character():action_points_remaining_percent() == 0 and char_rank_between(context:character(), 9, 10))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if att_trig_spy_multi_turn_move_on_land_not_moved_rank_9_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_spy_shabrang_behzad", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_rank_up_deployed_rank_10 ]]--

function att_trig_spy_rank_up_deployed_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:character():is_deployed() and context:character():rank() == 10)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_spy_rank_up_deployed_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_spy_pet_raven", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_rank_up_deployed_rank_2 ]]--

function att_trig_spy_rank_up_deployed_rank_2_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:character():is_deployed() and context:character():rank() == 2)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_spy_rank_up_deployed_rank_2_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_spy_hidden_pocket_trousers", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_rank_up_deployed_rank_3 ]]--

function att_trig_spy_rank_up_deployed_rank_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:character():is_deployed() and context:character():rank() == 3)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_spy_rank_up_deployed_rank_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_spy_comic_mask", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_rank_up_deployed_rank_4 ]]--

function att_trig_spy_rank_up_deployed_rank_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:character():is_deployed() and context:character():rank() == 4)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_spy_rank_up_deployed_rank_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_spy_fake_letter", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_rank_up_deployed_rank_5 ]]--

function att_trig_spy_rank_up_deployed_rank_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:character():is_deployed() and context:character():rank() == 5)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_spy_rank_up_deployed_rank_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_spy_tool_belt", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_rank_up_deployed_rank_6 ]]--

function att_trig_spy_rank_up_deployed_rank_6_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:character():is_deployed() and context:character():rank() == 6)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_spy_rank_up_deployed_rank_6_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_spy_bronze_mirror", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_rank_up_deployed_rank_7 ]]--

function att_trig_spy_rank_up_deployed_rank_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:character():is_deployed() and context:character():rank() == 7)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_spy_rank_up_deployed_rank_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_spy_treasurer", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_rank_up_deployed_rank_8 ]]--

function att_trig_spy_rank_up_deployed_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:character():is_deployed() and context:character():rank() == 8)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_spy_rank_up_deployed_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_spy_alopekis", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_rank_up_deployed_rank_9 ]]--

function att_trig_spy_rank_up_deployed_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:character():is_deployed() and context:character():rank() == 9)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_spy_rank_up_deployed_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_spy_senators_robes", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_rank_up_embedded_rank_10 ]]--

function att_trig_spy_rank_up_embedded_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:character():is_embedded_in_military_force() and context:character():rank() == 10)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_spy_rank_up_embedded_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_spy_nimrud_lens", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_rank_up_embedded_rank_2 ]]--

function att_trig_spy_rank_up_embedded_rank_2_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:character():is_embedded_in_military_force() and context:character():rank() == 2)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_spy_rank_up_embedded_rank_2_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_spy_silver_coin", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_rank_up_embedded_rank_3_4 ]]--

function att_trig_spy_rank_up_embedded_rank_3_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:character():is_embedded_in_military_force() and char_rank_between(context:character(), 3, 4))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_spy_rank_up_embedded_rank_3_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_spy_merchants_outfit", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_rank_up_embedded_rank_5_6 ]]--

function att_trig_spy_rank_up_embedded_rank_5_6_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:character():is_embedded_in_military_force() and char_rank_between(context:character(), 5, 6))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_spy_rank_up_embedded_rank_5_6_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_spy_pet_black_cat", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_rank_up_embedded_rank_7 ]]--

function att_trig_spy_rank_up_embedded_rank_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:character():is_embedded_in_military_force() and context:character():rank() == 7)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_spy_rank_up_embedded_rank_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_spy_traders_outfit", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_rank_up_embedded_rank_8 ]]--

function att_trig_spy_rank_up_embedded_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:character():is_embedded_in_military_force() and context:character():rank() == 8)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_spy_rank_up_embedded_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_spy_breaitheamh", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_rank_up_embedded_rank_9 ]]--

function att_trig_spy_rank_up_embedded_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:character():is_embedded_in_military_force() and context:character():rank() == 9)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_spy_rank_up_embedded_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_spy_list_of_contacts", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_rank_up_not_embedded_not_deployed_rank_10 ]]--

function att_trig_spy_rank_up_not_embedded_not_deployed_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and context:character():rank() == 10)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_spy_rank_up_not_embedded_not_deployed_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_spy_jewelled_mask", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_rank_up_not_embedded_not_deployed_rank_2 ]]--

function att_trig_spy_rank_up_not_embedded_not_deployed_rank_2_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and context:character():rank() == 2)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_spy_rank_up_not_embedded_not_deployed_rank_2_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_spy_wise_woman", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_rank_up_not_embedded_not_deployed_rank_3 ]]--

function att_trig_spy_rank_up_not_embedded_not_deployed_rank_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and context:character():rank() == 3)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_spy_rank_up_not_embedded_not_deployed_rank_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_spy_courtesan", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_rank_up_not_embedded_not_deployed_rank_4 ]]--

function att_trig_spy_rank_up_not_embedded_not_deployed_rank_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and context:character():rank() == 4)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_spy_rank_up_not_embedded_not_deployed_rank_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_veteran_corinthian_helmet", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_rank_up_not_embedded_not_deployed_rank_5 ]]--

function att_trig_spy_rank_up_not_embedded_not_deployed_rank_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and context:character():rank() == 5)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_spy_rank_up_not_embedded_not_deployed_rank_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_spy_gold_coin", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_rank_up_not_embedded_not_deployed_rank_6 ]]--

function att_trig_spy_rank_up_not_embedded_not_deployed_rank_6_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and context:character():rank() == 6)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_spy_rank_up_not_embedded_not_deployed_rank_6_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_spy_skilled_courtesan", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_rank_up_not_embedded_not_deployed_rank_7 ]]--

function att_trig_spy_rank_up_not_embedded_not_deployed_rank_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and context:character():rank() == 7)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_spy_rank_up_not_embedded_not_deployed_rank_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_spy_tragic_mask", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_rank_up_not_embedded_not_deployed_rank_8 ]]--

function att_trig_spy_rank_up_not_embedded_not_deployed_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and context:character():rank() == 8)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_spy_rank_up_not_embedded_not_deployed_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_spy_secret_policeman", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_rank_up_not_embedded_not_deployed_rank_9 ]]--

function att_trig_spy_rank_up_not_embedded_not_deployed_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and context:character():rank() == 9)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_spy_rank_up_not_embedded_not_deployed_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_spy_famous_courtesan", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_siege_looted_settlement_rank_2_4 ]]--

function att_trig_spy_siege_looted_settlement_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and char_rank_between(context:character(), 2, 4))
end 

events.CharacterLootedSettlement[#events.CharacterLootedSettlement+1] =
function (context)
	if att_trig_spy_siege_looted_settlement_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_spy_uncouth_brigand", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_siege_looted_settlement_rank_5_7 ]]--

function att_trig_spy_siege_looted_settlement_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and char_rank_between(context:character(), 5, 7))
end 

events.CharacterLootedSettlement[#events.CharacterLootedSettlement+1] =
function (context)
	if att_trig_spy_siege_looted_settlement_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_spy_saka_tribesman", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_siege_looted_settlement_rank_8_10 ]]--

function att_trig_spy_siege_looted_settlement_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and char_rank_between(context:character(), 8, 10))
end 

events.CharacterLootedSettlement[#events.CharacterLootedSettlement+1] =
function (context)
	if att_trig_spy_siege_looted_settlement_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_spy_haruspex", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_wounded_rank_10 ]]--

function att_trig_spy_wounded_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:character():rank() == 10)
end 

events.CharacterWoundedInAssassinationAttempt[#events.CharacterWoundedInAssassinationAttempt+1] =
function (context)
	if att_trig_spy_wounded_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_spy_poison_dust", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_wounded_rank_2_3 ]]--

function att_trig_spy_wounded_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and char_rank_between(context:character(), 2, 3))
end 

events.CharacterWoundedInAssassinationAttempt[#events.CharacterWoundedInAssassinationAttempt+1] =
function (context)
	if att_trig_spy_wounded_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_spy_caestus", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_wounded_rank_4_5 ]]--

function att_trig_spy_wounded_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and char_rank_between(context:character(), 4, 5))
end 

events.CharacterWoundedInAssassinationAttempt[#events.CharacterWoundedInAssassinationAttempt+1] =
function (context)
	if att_trig_spy_wounded_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_spy_herbalist", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_wounded_rank_6_7 ]]--

function att_trig_spy_wounded_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and char_rank_between(context:character(), 6, 7))
end 

events.CharacterWoundedInAssassinationAttempt[#events.CharacterWoundedInAssassinationAttempt+1] =
function (context)
	if att_trig_spy_wounded_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_spy_hidden_blade", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_wounded_rank_8 ]]--

function att_trig_spy_wounded_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:character():rank() == 8)
end 

events.CharacterWoundedInAssassinationAttempt[#events.CharacterWoundedInAssassinationAttempt+1] =
function (context)
	if att_trig_spy_wounded_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_spy_medicine_man", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_spy_wounded_rank_9 ]]--

function att_trig_spy_wounded_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:character():rank() == 9)
end 

events.CharacterWoundedInAssassinationAttempt[#events.CharacterWoundedInAssassinationAttempt+1] =
function (context)
	if att_trig_spy_wounded_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_spy_zealot", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_critical_failure_rank_2_4 ]]--

function att_trig_veteran_action_critical_failure_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_critial_failure() and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_critical_failure_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_veteran_emerald_ring", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_critical_failure_rank_5_7 ]]--

function att_trig_veteran_action_critical_failure_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_critial_failure() and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_critical_failure_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_veteran_golden_torc", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_critical_failure_rank_8_10 ]]--

function att_trig_veteran_action_critical_failure_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_critial_failure() and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_critical_failure_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_veteran_phrygian_helmet", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_critical_success_rank_10 ]]--

function att_trig_veteran_action_critical_success_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_critial_success() and context:character():rank() == 10)
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_critical_success_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_veteran_hunting_dog", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_critical_success_rank_3 ]]--

function att_trig_veteran_action_critical_success_rank_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_critial_success() and context:character():rank() == 3)
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_critical_success_rank_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_veteran_prisoners_head", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_critical_success_rank_4 ]]--

function att_trig_veteran_action_critical_success_rank_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_critial_success() and context:character():rank() == 4)
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_critical_success_rank_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_veteran_dancer", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_critical_success_rank_5 ]]--

function att_trig_veteran_action_critical_success_rank_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_critial_success() and context:character():rank() == 5)
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_critical_success_rank_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_veteran_lupa", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_critical_success_rank_6 ]]--

function att_trig_veteran_action_critical_success_rank_6_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_critial_success() and context:character():rank() == 6)
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_critical_success_rank_6_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_veteran_war_helm", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_critical_success_rank_7 ]]--

function att_trig_veteran_action_critical_success_rank_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_critial_success() and context:character():rank() == 7)
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_critical_success_rank_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_veteran_bursa", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_critical_success_rank_8 ]]--

function att_trig_veteran_action_critical_success_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_critial_success() and context:character():rank() == 8)
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_critical_success_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_veteran_hasta_pura", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_critical_success_rank_9 ]]--

function att_trig_veteran_action_critical_success_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_critial_success() and context:character():rank() == 9)
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_critical_success_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_veteran_diobolaria", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_opportune_failure_rank_2_4 ]]--

function att_trig_veteran_action_opportune_failure_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_opportune_failure() and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_opportune_failure_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_veteran_old_leather_armour", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_opportune_failure_rank_5_7 ]]--

function att_trig_veteran_action_opportune_failure_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_opportune_failure() and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_opportune_failure_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_veteran_chainmail_armour", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_opportune_failure_rank_8_10 ]]--

function att_trig_veteran_action_opportune_failure_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_opportune_failure() and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_opportune_failure_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_veteran_lamellar_armour", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_success_assault_rank_2_4 ]]--

function att_trig_veteran_action_success_assault_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_champion_hinder_character_assault" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_success_assault_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_veteran_xiphos", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_success_assault_rank_5_7 ]]--

function att_trig_veteran_action_success_assault_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_champion_hinder_character_assault" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_success_assault_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_veteran_kopis", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_success_assault_rank_8_10 ]]--

function att_trig_veteran_action_success_assault_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_champion_hinder_character_assault" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_success_assault_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_veteran_falcata", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_success_assault_unit_rank_2_4 ]]--

function att_trig_veteran_action_success_assault_unit_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_champion_hinder_army_assault_unit" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_success_assault_unit_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_veteran_club", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_success_assault_unit_rank_5_7 ]]--

function att_trig_veteran_action_success_assault_unit_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_champion_hinder_army_assault_unit" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_success_assault_unit_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_veteran_gladius", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_success_assault_unit_rank_8_10 ]]--

function att_trig_veteran_action_success_assault_unit_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_champion_hinder_army_assault_unit" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_success_assault_unit_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_veteran_longsword", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_success_guerrilla_activity_rank_2_3 ]]--

function att_trig_veteran_action_success_guerrilla_activity_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_champion_passive_ability_guerrilla_activity" and char_rank_between(context:character(), 2, 3))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_success_guerrilla_activity_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_veteran_grey_camouflage", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_success_guerrilla_activity_rank_4_6 ]]--

function att_trig_veteran_action_success_guerrilla_activity_rank_4_6_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_champion_passive_ability_guerrilla_activity" and char_rank_between(context:character(), 4, 6))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_success_guerrilla_activity_rank_4_6_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_veteran_bed_roll", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_success_guerrilla_activity_rank_7_8 ]]--

function att_trig_veteran_action_success_guerrilla_activity_rank_7_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_champion_passive_ability_guerrilla_activity" and char_rank_between(context:character(), 7, 8))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_success_guerrilla_activity_rank_7_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_veteran_campfire", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_success_guerrilla_activity_rank_9_10 ]]--

function att_trig_veteran_action_success_guerrilla_activity_rank_9_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_champion_passive_ability_guerrilla_activity" and char_rank_between(context:character(), 9, 10))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_success_guerrilla_activity_rank_9_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_veteran_camp_fire", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_success_harass_army_rank_2_4 ]]--

function att_trig_veteran_action_success_harass_army_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_champion_hinder_army_harass_army" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_success_harass_army_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_veteran_verutum", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_success_harass_army_rank_5_7 ]]--

function att_trig_veteran_action_success_harass_army_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_champion_hinder_army_harass_army" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_success_harass_army_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_veteran_dacian_falx", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_success_military_training_not_horde_rank_2_4 ]]--

function att_trig_veteran_action_success_military_training_not_horde_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_champion_assist_army_military_training" and not context:character():faction():is_horde() and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_success_military_training_not_horde_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_veteran_armatura", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_success_military_training_not_horde_rank_8_10 ]]--

function att_trig_veteran_action_success_military_training_not_horde_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_champion_assist_army_military_training" and not context:character():faction():is_horde() and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_success_military_training_not_horde_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_veteran_quintain", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_success_military_training_rank_2_4 ]]--

function att_trig_veteran_action_success_military_training_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_champion_assist_army_military_training" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_success_military_training_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_veteran_kassai_target", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_success_oppress_rank_2_4 ]]--

function att_trig_veteran_action_success_oppress_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_champion_hinder_character_intimidate" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_success_oppress_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_veteran_torturer", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_success_oppress_rank_5_7 ]]--

function att_trig_veteran_action_success_oppress_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_champion_hinder_character_intimidate" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_success_oppress_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_veteran_kindly_torturer", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_success_oppress_rank_8_10 ]]--

function att_trig_veteran_action_success_oppress_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_champion_hinder_character_intimidate" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_success_oppress_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_veteran_carnifex", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_success_raid_settlement_rank_2_4 ]]--

function att_trig_veteran_action_success_raid_settlement_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_champion_hinder_settlement_raid_settlement" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_success_raid_settlement_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_veteran_raiders_boots", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_success_raid_settlement_rank_5_7 ]]--

function att_trig_veteran_action_success_raid_settlement_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_champion_hinder_settlement_raid_settlement" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_success_raid_settlement_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_veteran_raiders_helm", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_success_raid_settlement_rank_8_10 ]]--

function att_trig_veteran_action_success_raid_settlement_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_champion_hinder_settlement_raid_settlement" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_success_raid_settlement_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_veteran_raiders_armour", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_success_rally_troops_not_horde_rank_2_4 ]]--

function att_trig_veteran_action_success_rally_troops_not_horde_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_champion_assist_province_military_administration" and not context:character():faction():is_horde() and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_success_rally_troops_not_horde_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_veteran_bard", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_success_rally_troops_not_horde_rank_8_10 ]]--

function att_trig_veteran_action_success_rally_troops_not_horde_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_champion_assist_province_military_administration" and not context:character():faction():is_horde() and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_success_rally_troops_not_horde_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_veteran_epic_bard", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_success_rally_troops_rank_2_4 ]]--

function att_trig_veteran_action_success_rally_troops_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_champion_assist_province_military_administration" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_success_rally_troops_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_veteran_smooth_tongued_bard", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_success_sabotage_army_rank_2_4 ]]--

function att_trig_veteran_action_success_sabotage_army_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_champion_hinder_army_sabotage_army" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_success_sabotage_army_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_veteran_broken_arrows", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_success_sabotage_army_rank_5_7 ]]--

function att_trig_veteran_action_success_sabotage_army_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_champion_hinder_army_sabotage_army" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_success_sabotage_army_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_veteran_rusty_blade", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_success_sabotage_army_rank_8_10 ]]--

function att_trig_veteran_action_success_sabotage_army_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_champion_hinder_army_sabotage_army" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_success_sabotage_army_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_veteran_rusty_armour", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_success_sabotage_building_rank_2_4 ]]--

function att_trig_veteran_action_success_sabotage_building_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_champion_hinder_army_sabotage_army" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_success_sabotage_building_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_veteran_plebeian_turncoat", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_success_sabotage_building_rank_5_7 ]]--

function att_trig_veteran_action_success_sabotage_building_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_champion_hinder_army_sabotage_army" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_success_sabotage_building_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_veteran_german_giant", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_success_sabotage_building_rank_8_10 ]]--

function att_trig_veteran_action_success_sabotage_building_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_champion_hinder_army_sabotage_army" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_success_sabotage_building_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_veteran_spymaster", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_success_sap_wall_rank_2_4 ]]--

function att_trig_veteran_action_success_sap_wall_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_champion_hinder_settlement_sabotage_gates" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_success_sap_wall_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_veteran_wagon_riders_disguise", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_success_sap_wall_rank_5_7 ]]--

function att_trig_veteran_action_success_sap_wall_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_champion_hinder_settlement_sabotage_gates" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_success_sap_wall_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_veteran_soldier_disguise", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_success_sap_wall_rank_8_10 ]]--

function att_trig_veteran_action_success_sap_wall_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_champion_hinder_settlement_sabotage_gates" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_success_sap_wall_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_veteran_generals_disguise", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_success_trap_rank_2_4 ]]--

function att_trig_veteran_action_success_trap_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_champion_hinder_character_trap" and char_rank_between(context:character(), 2, 4))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_success_trap_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_veteran_woodsmans_garb", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_success_trap_rank_5_7 ]]--

function att_trig_veteran_action_success_trap_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_champion_hinder_character_trap" and char_rank_between(context:character(), 5, 7))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_success_trap_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_veteran_trappers_outfit", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_action_success_trap_rank_8_10 ]]--

function att_trig_veteran_action_success_trap_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_success() and context:agent_action_key() == "att_agent_action_champion_hinder_character_trap" and char_rank_between(context:character(), 8, 10))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if att_trig_veteran_action_success_trap_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_veteran_hunters_cloak", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_multi_turn_move_on_land_not_moved_rank_2_4 ]]--

function att_trig_veteran_multi_turn_move_on_land_not_moved_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:character():action_points_remaining_percent() == 0 and char_rank_between(context:character(), 2, 4))
end 

events.MultiTurnMove[#events.MultiTurnMove+1] =
function (context)
	if att_trig_veteran_multi_turn_move_on_land_not_moved_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_veteran_grain_trader", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_multi_turn_move_on_land_not_moved_rank_5_7 ]]--

function att_trig_veteran_multi_turn_move_on_land_not_moved_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:character():action_points_remaining_percent() == 0 and char_rank_between(context:character(), 5, 7))
end 

events.MultiTurnMove[#events.MultiTurnMove+1] =
function (context)
	if att_trig_veteran_multi_turn_move_on_land_not_moved_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_veteran_animal_trader", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_multi_turn_move_on_land_not_moved_rank_8_10 ]]--

function att_trig_veteran_multi_turn_move_on_land_not_moved_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:character():action_points_remaining_percent() == 0 and char_rank_between(context:character(), 8, 10))
end 

events.MultiTurnMove[#events.MultiTurnMove+1] =
function (context)
	if att_trig_veteran_multi_turn_move_on_land_not_moved_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_veteran_master_trader", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_rank_up_deployed_rank_10 ]]--

function att_trig_veteran_rank_up_deployed_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:character():is_deployed() and context:character():rank() == 10)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_veteran_rank_up_deployed_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_veteran_kylix", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_rank_up_deployed_rank_2 ]]--

function att_trig_veteran_rank_up_deployed_rank_2_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:character():is_deployed() and context:character():rank() == 2)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_veteran_rank_up_deployed_rank_2_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_veteran_coins", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_rank_up_deployed_rank_3 ]]--

function att_trig_veteran_rank_up_deployed_rank_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:character():is_deployed() and context:character():rank() == 3)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_veteran_rank_up_deployed_rank_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_veteran_german_heroic_axeman", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_rank_up_deployed_rank_4 ]]--

function att_trig_veteran_rank_up_deployed_rank_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:character():is_deployed() and context:character():rank() == 4)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_veteran_rank_up_deployed_rank_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_veteran_golden_bulla", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_rank_up_deployed_rank_5 ]]--

function att_trig_veteran_rank_up_deployed_rank_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:character():is_deployed() and context:character():rank() == 5)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_veteran_rank_up_deployed_rank_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_veteran_coinmaker", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_rank_up_deployed_rank_6 ]]--

function att_trig_veteran_rank_up_deployed_rank_6_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:character():is_deployed() and context:character():rank() == 6)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_veteran_rank_up_deployed_rank_6_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_veteran_gallic_pendant", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_rank_up_deployed_rank_7 ]]--

function att_trig_veteran_rank_up_deployed_rank_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:character():is_deployed() and context:character():rank() == 7)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_veteran_rank_up_deployed_rank_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_veteran_rhyton", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_rank_up_deployed_rank_8 ]]--

function att_trig_veteran_rank_up_deployed_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:character():is_deployed() and context:character():rank() == 8)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_veteran_rank_up_deployed_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_veteran_iberian_mercenary_captain", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_rank_up_deployed_rank_9 ]]--

function att_trig_veteran_rank_up_deployed_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:character():is_deployed() and context:character():rank() == 9)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_veteran_rank_up_deployed_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_veteran_illyrian_pendant", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_rank_up_embedded_rank_10 ]]--

function att_trig_veteran_rank_up_embedded_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:character():is_embedded_in_military_force() and context:character():rank() == 10)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_veteran_rank_up_embedded_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_veteran_master_of_assassins", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_rank_up_embedded_rank_3 ]]--

function att_trig_veteran_rank_up_embedded_rank_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:character():is_embedded_in_military_force() and context:character():rank() == 3)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_veteran_rank_up_embedded_rank_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_veteran_cyrenaican_spy", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_rank_up_embedded_rank_4 ]]--

function att_trig_veteran_rank_up_embedded_rank_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:character():is_embedded_in_military_force() and context:character():rank() == 4)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_veteran_rank_up_embedded_rank_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_veteran_childhood_friend", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_rank_up_embedded_rank_5 ]]--

function att_trig_veteran_rank_up_embedded_rank_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:character():is_embedded_in_military_force() and context:character():rank() == 5)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_veteran_rank_up_embedded_rank_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_veteran_tafl_board", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_rank_up_embedded_rank_6 ]]--

function att_trig_veteran_rank_up_embedded_rank_6_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:character():is_embedded_in_military_force() and context:character():rank() == 6)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_veteran_rank_up_embedded_rank_6_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_veteran_flayed_enemys_skin", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_rank_up_embedded_rank_7 ]]--

function att_trig_veteran_rank_up_embedded_rank_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:character():is_embedded_in_military_force() and context:character():rank() == 7)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_veteran_rank_up_embedded_rank_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_veteran_german_scout", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_rank_up_embedded_rank_8 ]]--

function att_trig_veteran_rank_up_embedded_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:character():is_embedded_in_military_force() and context:character():rank() == 8)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_veteran_rank_up_embedded_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_veteran_twisted_assassin", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_rank_up_embedded_rank_9 ]]--

function att_trig_veteran_rank_up_embedded_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:character():is_embedded_in_military_force() and context:character():rank() == 9)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_veteran_rank_up_embedded_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_veteran_chest_of_coins", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_rank_up_not_embedded_not_deployed_rank_10 ]]--

function att_trig_veteran_rank_up_not_embedded_not_deployed_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and context:character():rank() == 10)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_veteran_rank_up_not_embedded_not_deployed_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_veteran_trophy_hunter", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_rank_up_not_embedded_not_deployed_rank_2 ]]--

function att_trig_veteran_rank_up_not_embedded_not_deployed_rank_2_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and context:character():rank() == 2)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_veteran_rank_up_not_embedded_not_deployed_rank_2_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_veteran_thracian_drinking_horn", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_rank_up_not_embedded_not_deployed_rank_3 ]]--

function att_trig_veteran_rank_up_not_embedded_not_deployed_rank_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and context:character():rank() == 3)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_veteran_rank_up_not_embedded_not_deployed_rank_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_veteran_body_slave", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_rank_up_not_embedded_not_deployed_rank_4 ]]--

function att_trig_veteran_rank_up_not_embedded_not_deployed_rank_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and context:character():rank() == 4)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_veteran_rank_up_not_embedded_not_deployed_rank_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_veteran_veterans_helm", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_rank_up_not_embedded_not_deployed_rank_5 ]]--

function att_trig_veteran_rank_up_not_embedded_not_deployed_rank_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and context:character():rank() == 5)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_veteran_rank_up_not_embedded_not_deployed_rank_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_veteran_veterans_shield", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_rank_up_not_embedded_not_deployed_rank_6 ]]--

function att_trig_veteran_rank_up_not_embedded_not_deployed_rank_6_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and context:character():rank() == 6)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_veteran_rank_up_not_embedded_not_deployed_rank_6_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_veteran_ludus_latrunculorum", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_rank_up_not_embedded_not_deployed_rank_7 ]]--

function att_trig_veteran_rank_up_not_embedded_not_deployed_rank_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and context:character():rank() == 7)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_veteran_rank_up_not_embedded_not_deployed_rank_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_veteran_bodyguard", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_rank_up_not_embedded_not_deployed_rank_8 ]]--

function att_trig_veteran_rank_up_not_embedded_not_deployed_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and context:character():rank() == 8)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_veteran_rank_up_not_embedded_not_deployed_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_veteran_chatrang_board", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_rank_up_not_embedded_not_deployed_rank_9 ]]--

function att_trig_veteran_rank_up_not_embedded_not_deployed_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and context:character():rank() == 9)
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_veteran_rank_up_not_embedded_not_deployed_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_veteran_veterans_armour", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_rank_up_not_horde_embedded_rank_8_10 ]]--

function att_trig_veteran_rank_up_not_horde_embedded_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:character():is_embedded_in_military_force() and not context:character():faction():is_horde() and char_rank_between(context:character(), 8, 10))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if att_trig_veteran_rank_up_not_horde_embedded_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_veteran_golden_seal_ring", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_siege_looted_settlement_rank_2_4 ]]--

function att_trig_veteran_siege_looted_settlement_rank_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and char_rank_between(context:character(), 2, 4))
end 

events.CharacterLootedSettlement[#events.CharacterLootedSettlement+1] =
function (context)
	if att_trig_veteran_siege_looted_settlement_rank_2_4_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_veteran_vandal_tunic", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_siege_looted_settlement_rank_5_7 ]]--

function att_trig_veteran_siege_looted_settlement_rank_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and char_rank_between(context:character(), 5, 7))
end 

events.CharacterLootedSettlement[#events.CharacterLootedSettlement+1] =
function (context)
	if att_trig_veteran_siege_looted_settlement_rank_5_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_veteran_vandal_helmet", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_siege_looted_settlement_rank_8_10 ]]--

function att_trig_veteran_siege_looted_settlement_rank_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and char_rank_between(context:character(), 8, 10))
end 

events.CharacterLootedSettlement[#events.CharacterLootedSettlement+1] =
function (context)
	if att_trig_veteran_siege_looted_settlement_rank_8_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_apparel_veteran_vandal_armour", 10,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_wounded_rank_10 ]]--

function att_trig_veteran_wounded_rank_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:character():rank() == 10)
end 

events.CharacterWoundedInAssassinationAttempt[#events.CharacterWoundedInAssassinationAttempt+1] =
function (context)
	if att_trig_veteran_wounded_rank_10_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_veteran_witch", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_wounded_rank_2_3 ]]--

function att_trig_veteran_wounded_rank_2_3_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and char_rank_between(context:character(), 2, 3))
end 

events.CharacterWoundedInAssassinationAttempt[#events.CharacterWoundedInAssassinationAttempt+1] =
function (context)
	if att_trig_veteran_wounded_rank_2_3_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_veteran_plumbatus", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_wounded_rank_4_5 ]]--

function att_trig_veteran_wounded_rank_4_5_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and char_rank_between(context:character(), 4, 5))
end 

events.CharacterWoundedInAssassinationAttempt[#events.CharacterWoundedInAssassinationAttempt+1] =
function (context)
	if att_trig_veteran_wounded_rank_4_5_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_veteran_wise_man", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_wounded_rank_6_7 ]]--

function att_trig_veteran_wounded_rank_6_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and char_rank_between(context:character(), 6, 7))
end 

events.CharacterWoundedInAssassinationAttempt[#events.CharacterWoundedInAssassinationAttempt+1] =
function (context)
	if att_trig_veteran_wounded_rank_6_7_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_veteran_spiked_shield", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_wounded_rank_8 ]]--

function att_trig_veteran_wounded_rank_8_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:character():rank() == 8)
end 

events.CharacterWoundedInAssassinationAttempt[#events.CharacterWoundedInAssassinationAttempt+1] =
function (context)
	if att_trig_veteran_wounded_rank_8_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_companion_veteran_medicus", 20,  context)
		end
		return true
	end
	return false
end

--[[ att_trig_veteran_wounded_rank_9 ]]--

function att_trig_veteran_wounded_rank_9_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:character():rank() == 9)
end 

events.CharacterWoundedInAssassinationAttempt[#events.CharacterWoundedInAssassinationAttempt+1] =
function (context)
	if att_trig_veteran_wounded_rank_9_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_veteran_false_toe", 20,  context)
		end
		return true
	end
	return false
end

--[[ cha_anc_Axe ]]--

function cha_anc_Axe_impl (context)
		return context:character():model():campaign_name("cha_attila") and context:character():character_type("general") 
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if cha_anc_Axe_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_item_frankish_general_reliquary", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_avar_general_coiner", 10,  context)
		end
		return true
	end
	return false
end

--[[ cha_anc_assasin_performed_action ]]--

function cha_anc_assasin_performed_action_impl (context)
		return context:character():model():campaign_name("cha_attila") and context:character():character_type("champion")
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if cha_anc_assasin_performed_action_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_all_agent_apprentice_assassin", 10,  context)
		end
		return true
	end
	return false
end

--[[ cha_anc_building_completed_agricultural ]]--

function cha_anc_building_completed_agricultural_impl (context)
		return context:character():model():campaign_name("cha_attila") and char_is_governor(context:character()) and ( context:building():superchain() == "att_sch_agriculture")  and context:character():faction():subculture() == "att_sub_cult_eastern_sassanid"
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if cha_anc_building_completed_agricultural_impl(context) then
		return true
	end
	return false
end

--[[ cha_anc_building_completed_church_school ]]--

function cha_anc_building_completed_church_school_impl (context)
		return context:character():model():campaign_name("cha_attila") and char_is_governor(context:character()) and ( context:building():chain() == "cha_bch_church_school" or context:building():chain() == "cha_bch_christian_city")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if cha_anc_building_completed_church_school_impl(context) then
		return true
	end
	return false
end

--[[ cha_anc_building_completed_religious ]]--

function cha_anc_building_completed_religious_impl (context)
		return context:character():model():campaign_name("cha_attila") and char_is_governor(context:character()) and ( context:building():chain() == "cha_bch_madrasa" or context:building():chain() == "cha_bch_mosque")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if cha_anc_building_completed_religious_impl(context) then
		return true
	end
	return false
end

--[[ cha_anc_building_completed_tavern ]]--

function cha_anc_building_completed_tavern_impl (context)
		return context:character():model():campaign_name("cha_attila") and char_is_governor(context:character()) and ( context:building():superchain() == "cha_bch_tavern")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if cha_anc_building_completed_tavern_impl(context) then
		return true
	end
	return false
end

--[[ cha_anc_building_completed_treasury_council ]]--

function cha_anc_building_completed_treasury_council_impl (context)
		return context:character():model():campaign_name("cha_attila") and char_is_governor(context:character()) and ( context:building():superchain() == "cha_sch_council" or  context:building():superchain() == "cha_sch_treasury")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if cha_anc_building_completed_treasury_council_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_all_general_meteorologist", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_all_admiral_shipwright", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_all_admiral_navigator", 10,  context)
		end
		return true
	end
	return false
end

--[[ cha_anc_completed_battle ]]--

function cha_anc_completed_battle_impl (context)
		return context:character():model():campaign_name("cha_attila") and context:character():character_type("general") 
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if cha_anc_completed_battle_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_item_all_general_sword", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_all_general_shieldbearer", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_apparel_all_general_mailcoat_long", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_item_all_general_shield", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_apparel_all_general_helmet_1", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_item_all_general_shield_embossed", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_item_all_general_bow", 10,  context)
		end
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_item_barbarian_war_helm", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_item_all_general_mace", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_all_general_bodyguard", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_apparel_all_general_mail_hood", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_item_all_general_fighting_target", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_all_general_lombard_turncoat", 10,  context)
		end
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_item_barbarian_hunting_horn", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_item_all_general_lance", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_all_general_warhorse", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_apparel_all_general_helmet_2", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_apparel_all_general_mail_curtain", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_apparel_all_general_mailcoat_short", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_all_general_byzantine_turncoat", 10,  context)
		end
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_companion_barbarian_childhood_friend", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_apparel_all_general_mail_leggings", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_apparel_all_general_helmet_3", 10,  context)
		end
		return true
	end
	return false
end

--[[ cha_anc_spy_performed_action ]]--

function cha_anc_spy_performed_action_impl (context)
		return context:character():model():campaign_name("cha_attila") and context:character():character_type("spy")
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if cha_anc_spy_performed_action_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_all_agent_dancer", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_all_agent_courtesan", 10,  context)
		end
		return true
	end
	return false
end

--[[ cha_arab_anc_building_completed_agricultural ]]--

function cha_arab_anc_building_completed_agricultural_impl (context)
		return context:character():model():campaign_name("cha_attila") and char_is_governor(context:character()) and ( context:building():superchain() == "att_sch_agriculture")  and context:character():faction():subculture() == "att_sub_cult_eastern_sassanid" and context:character():faction():subculture() == "att_sub_cult_eastern_sassanid"
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if cha_arab_anc_building_completed_agricultural_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_arab_companion_all_general_stablemaster", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_all_general_dog_guard", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_all_general_executioner", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_arab_companion_all_general_meteorologist", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_arab_companion_all_general_foodtaster", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_all_general_arab_turncoat", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_arab_companion_all_general_supply_clerk", 10,  context)
		end
		return true
	end
	return false
end

--[[ cha_arab_anc_building_completed_church_school ]]--

function cha_arab_anc_building_completed_church_school_impl (context)
		return context:character():model():campaign_name("cha_attila") and char_is_governor(context:character()) and ( context:building():chain() == "cha_bch_church_school" or context:building():chain() == "cha_bch_christian_city") and context:character():faction():subculture() == "att_sub_cult_eastern_sassanid"
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if cha_arab_anc_building_completed_church_school_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_cordoba_historical_musician_ziryab", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_arab_companion_all_general_judge", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_arab_companion_all_general_historian", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_arab_companion_all_general_astronomer", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_cordoba_historical_scholar_lubna_of_cordoba", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_arab_companion_all_general_alchemist", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_cordoba_historical_scholar_abbas_ibn_firmas", 10,  context)
		end
		return true
	end
	return false
end

--[[ cha_arab_anc_building_completed_religious ]]--

function cha_arab_anc_building_completed_religious_impl (context)
		return context:character():model():campaign_name("cha_attila") and char_is_governor(context:character()) and ( context:building():chain() == "cha_bch_madrasa" or context:building():chain() == "cha_bch_mosque") and context:character():faction():subculture() == "att_sub_cult_eastern_sassanid"
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if cha_arab_anc_building_completed_religious_impl(context) then
		return true
	end
	return false
end

--[[ cha_arab_anc_building_completed_tavern ]]--

function cha_arab_anc_building_completed_tavern_impl (context)
		return context:character():model():campaign_name("cha_attila") and char_is_governor(context:character()) and ( context:building():superchain() == "cha_bch_tavern") and context:character():faction():subculture() == "att_sub_cult_eastern_sassanid"
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if cha_arab_anc_building_completed_tavern_impl(context) then
		return true
	end
	return false
end

--[[ cha_arab_anc_building_completed_treasury_council ]]--

function cha_arab_anc_building_completed_treasury_council_impl (context)
		return context:character():model():campaign_name("cha_attila") and char_is_governor(context:character()) and ( context:building():superchain() == "cha_sch_council" or  context:building():superchain() == "cha_sch_treasury") and context:character():faction():subculture() == "att_sub_cult_eastern_sassanid"
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if cha_arab_anc_building_completed_treasury_council_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_arab_companion_all_general_mason", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_arab_companion_all_general_architect", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_arab_companion_all_general_tutor", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_arab_companion_all_general_astrologer", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_arab_companion_all_general_merchant", 10,  context)
		end
		return true
	end
	return false
end

--[[ cha_arab_anc_completed_battle ]]--

function cha_arab_anc_completed_battle_impl (context)
		return context:character():model():campaign_name("cha_attila") and context:character():character_type("general") and context:character():faction():subculture() == "att_sub_cult_eastern_sassanid"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if cha_arab_anc_completed_battle_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_arab_companion_all_general_strategist", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_arab_companion_all_general_drillmaster", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_arab_companion_all_general_siege_engineer", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_all_frankish_general_turncoat", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_cordoba_general_khurusani_warrior", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_arab_companion_all_general_armourer", 10,  context)
		end
		return true
	end
	return false
end

--[[ cha_avar_anc_building_completed_agricultural ]]--

function cha_avar_anc_building_completed_agricultural_impl (context)
		return context:character():model():campaign_name("cha_attila") and char_is_governor(context:character()) and ( context:building():superchain() == "att_sch_agriculture")  and context:character():faction():subculture() == "att_sub_cult_eastern_sassanid" and context:character():faction():subculture() == "att_sub_cult_nomadic_sarmatian"
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if cha_avar_anc_building_completed_agricultural_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_nomad_grain_trader", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_nomad_slave_trader", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_nomad_animal_trader", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_nomad_skins_trader", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_nomad_metalworker", 10,  context)
		end
		return true
	end
	return false
end

--[[ cha_avar_anc_building_completed_church_school ]]--

function cha_avar_anc_building_completed_church_school_impl (context)
		return context:character():model():campaign_name("cha_attila") and char_is_governor(context:character()) and ( context:building():chain() == "cha_bch_church_school" or context:building():chain() == "cha_bch_christian_city") and context:character():faction():subculture() == "att_sub_cult_nomadic_sarmatian"
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if cha_avar_anc_building_completed_church_school_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_companion_barbarian_historian", 10,  context)
		end
		return true
	end
	return false
end

--[[ cha_avar_anc_building_completed_religious ]]--

function cha_avar_anc_building_completed_religious_impl (context)
		return context:character():model():campaign_name("cha_attila") and char_is_governor(context:character()) and ( context:building():chain() == "cha_bch_madrasa" or context:building():chain() == "cha_bch_mosque") and context:character():faction():subculture() == "att_sub_cult_nomadic_sarmatian"
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if cha_avar_anc_building_completed_religious_impl(context) then
		return true
	end
	return false
end

--[[ cha_avar_anc_building_completed_tavern ]]--

function cha_avar_anc_building_completed_tavern_impl (context)
		return context:character():model():campaign_name("cha_attila") and char_is_governor(context:character()) and ( context:building():superchain() == "cha_bch_tavern") and context:character():faction():subculture() == "att_sub_cult_nomadic_sarmatian"
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if cha_avar_anc_building_completed_tavern_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_companion_barbarian_outlander_educated_weakling", 10,  context)
		end
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_companion_barbarian_oglach", 10,  context)
		end
		return true
	end
	return false
end

--[[ cha_avar_anc_building_completed_treasury_council ]]--

function cha_avar_anc_building_completed_treasury_council_impl (context)
		return context:character():model():campaign_name("cha_attila") and char_is_governor(context:character()) and ( context:building():superchain() == "cha_sch_council" or  context:building():superchain() == "cha_sch_treasury") and context:character():faction():subculture() == "att_sub_cult_nomadic_sarmatian"
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if cha_avar_anc_building_completed_treasury_council_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_item_avar_treasure_horde", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_nomad_coiner", 10,  context)
		end
		return true
	end
	return false
end

--[[ cha_avar_anc_completed_battle ]]--

function cha_avar_anc_completed_battle_impl (context)
		return context:character():model():campaign_name("cha_attila") and context:character():character_type("general") and context:character():faction():subculture() == "att_sub_cult_eastern_sassanid" and context:character():faction():subculture() == "att_sub_cult_nomadic_sarmatian"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if cha_avar_anc_completed_battle_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_item_barbarian_drinking_horn", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_avar_general_armourer", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_item_nomad_gold_buckle", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_item_nomad_gold_brooch", 10,  context)
		end
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_item_barbarian_golden_arm_ring", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_avar_general_gepid_slave", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_nomad_general_ancient_warrior", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_item_nomad_gold_amulet", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_item_nomad_rhyton", 10,  context)
		end
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_item_barbarian_chainmail_shirt", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_item_nomad_kontos", 10,  context)
		end
		return true
	end
	return false
end

--[[ cha_european_anc_building_completed_agricultural ]]--

function cha_european_anc_building_completed_agricultural_impl (context)
		return context:character():model():campaign_name("cha_attila") and char_is_governor(context:character()) and ( context:building():superchain() == "att_sch_agriculture")  and context:character():faction():subculture() == "att_sub_cult_eastern_sassanid" and context:character():faction():subculture() == "att_sub_cult_eastern_sassanid"
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if cha_european_anc_building_completed_agricultural_impl(context) then
		return true
	end
	return false
end

--[[ cha_european_anc_building_completed_church_school ]]--

function cha_european_anc_building_completed_church_school_impl (context)
		return context:character():model():campaign_name("cha_attila") and char_is_governor(context:character()) and ( context:building():chain() == "cha_bch_church_school" or context:building():chain() == "cha_bch_christian_city") and context:character():faction():subculture() == "att_sub_cult_eastern_sassanid"
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if cha_european_anc_building_completed_church_school_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_all_general_astronomer", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_all_general_physician", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_all_general_alchemist", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_all_general_historian", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_all_general_musician", 10,  context)
		end
		return true
	end
	return false
end

--[[ cha_european_anc_building_completed_religious ]]--

function cha_european_anc_building_completed_religious_impl (context)
		return context:character():model():campaign_name("cha_attila") and char_is_governor(context:character()) and ( context:building():chain() == "cha_bch_church_school" or context:building():chain() == "cha_bch_hospice")
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if cha_european_anc_building_completed_religious_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_all_general_nun", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_all_general_mason", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_all_general_monk", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_cordoba_priest_convert", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_all_general_astrologer", 10,  context)
		end
		return true
	end
	return false
end

--[[ cha_european_anc_building_completed_tavern ]]--

function cha_european_anc_building_completed_tavern_impl (context)
		return context:character():model():campaign_name("cha_attila") and char_is_governor(context:character()) and ( context:building():superchain() == "cha_bch_tavern") and context:character():faction():subculture() == "att_sub_cult_eastern_sassanid"
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if cha_european_anc_building_completed_tavern_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_all_general_merchant", 10,  context)
		end
		return true
	end
	return false
end

--[[ cha_european_anc_building_completed_treasury_council ]]--

function cha_european_anc_building_completed_treasury_council_impl (context)
		return context:character():model():campaign_name("cha_attila") and char_is_governor(context:character()) and ( context:building():superchain() == "cha_sch_council" or  context:building():superchain() == "cha_sch_treasury") and context:character():faction():subculture() == "att_sub_cult_eastern_sassanid"
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if cha_european_anc_building_completed_treasury_council_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_all_general_judge", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_all_general_architect", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_all_general_foodtaster", 10,  context)
		end
		return true
	end
	return false
end

--[[ cha_european_anc_completed_battle ]]--

function cha_european_anc_completed_battle_impl (context)
		return context:character():model():campaign_name("cha_attila") and context:character():character_type("general") and context:character():faction():subculture() ~= "att_sub_cult_eastern_sassanid"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if cha_european_anc_completed_battle_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_all_general_supply_clerk", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_all_general_gepid_turncoat", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_all_general_stablemaster", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_item_all_general_pommel_saddle", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_all_general_blacksmith", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_all_general_armourer", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_all_general_drillmaster", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_all_general_saxon_turncoat", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_all_general_strategist", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_all_general_tutor", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_all_general_runner", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_all_general_siege_engineer", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_all_general_servant", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_all_general_dog_hunting", 10,  context)
		end
		return true
	end
	return false
end

--[[ cha_frankish_anc_building_completed_agricultural ]]--

function cha_frankish_anc_building_completed_agricultural_impl (context)
		return context:character():model():campaign_name("cha_attila") and char_is_governor(context:character()) and ( context:building():superchain() == "att_sch_agriculture")  and context:character():faction():subculture() == "att_sub_cult_eastern_sassanid" and context:character():faction():subculture() == "att_sub_cult_roman_west"
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if cha_frankish_anc_building_completed_agricultural_impl(context) then
		return true
	end
	return false
end

--[[ cha_frankish_anc_building_completed_church_school ]]--

function cha_frankish_anc_building_completed_church_school_impl (context)
		return context:character():model():campaign_name("cha_attila") and char_is_governor(context:character()) and ( context:building():chain() == "cha_bch_church_school" or context:building():chain() == "cha_bch_christian_city") and context:character():faction():subculture() == "att_sub_cult_roman_west"
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if cha_frankish_anc_building_completed_church_school_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_frankish_scholar", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_charlemagne_historical_scholar_alcuin", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_charlemagne_historical_scholar_einhard", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_frankish_biographer", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_charlemagne_historical_poet_theodulf_of_orleans", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_frankish_church_singer", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_charlemagne_historical_diplomat_saint_angilbert", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_frankish_church_composer", 10,  context)
		end
		return true
	end
	return false
end

--[[ cha_frankish_anc_building_completed_religious ]]--

function cha_frankish_anc_building_completed_religious_impl (context)
		return context:character():model():campaign_name("cha_attila") and char_is_governor(context:character()) and ( context:building():chain() == "cha_bch_church_school" or context:building():chain() == "cha_bch_hospice") and context:character():faction():subculture() == "att_sub_cult_roman_west"
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if cha_frankish_anc_building_completed_religious_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_charlemagne_historical_monk_paul_the_deacon", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_item_frankish_general_relic_splinter", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_item_frankish_general_relic_remains", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_item_frankish_general_relic_nails", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_frankish_fighting_bishop", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_item_frankish_general_relic_face", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_item_frankish_general_relic_thorns", 10,  context)
		end
		return true
	end
	return false
end

--[[ cha_frankish_anc_building_completed_tavern ]]--

function cha_frankish_anc_building_completed_tavern_impl (context)
		return context:character():model():campaign_name("cha_attila") and char_is_governor(context:character()) and ( context:building():superchain() == "cha_bch_tavern") and context:character():faction():subculture() == "att_sub_cult_roman_west"
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if cha_frankish_anc_building_completed_tavern_impl(context) then
		return true
	end
	return false
end

--[[ cha_frankish_anc_building_completed_treasury_council ]]--

function cha_frankish_anc_building_completed_treasury_council_impl (context)
		return context:character():model():campaign_name("cha_attila") and char_is_governor(context:character()) and ( context:building():superchain() == "cha_sch_council" or  context:building():superchain() == "cha_sch_treasury") and context:character():faction():subculture() == "att_sub_cult_roman_west"
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if cha_frankish_anc_building_completed_treasury_council_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_companion_frankish_master_of_the_palace", 10,  context)
		end
		return true
	end
	return false
end

--[[ cha_frankish_anc_completed_battle ]]--

function cha_frankish_anc_completed_battle_impl (context)
		return context:character():model():campaign_name("cha_attila") and context:character():character_type("general") and context:character():faction():subculture() == "att_sub_cult_eastern_sassanid" and context:character():faction():subculture() == "att_sub_cult_roman_west"
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if cha_frankish_anc_completed_battle_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_apparel_frankish_general_breastplate", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_item_frankish_general_throwing_axe", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_item_frankish_general_throwing_sword", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_item_frankish_general_throwing_dagger", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("att_cha_apparel_frankish_general_greaves", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_apparel_all_fur_trimmed_cloak ]]--

function mk_anc_apparel_all_fur_trimmed_cloak_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():has_region() and (context:character():region():building_exists("att_bld_all_resources_furs_2") or context:character():region():building_exists("att_bld_all_resources_furs_3") or context:character():region():building_exists("att_bld_all_resources_furs_4")))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if mk_anc_apparel_all_fur_trimmed_cloak_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_apparel_all_general_fur_trimmed_cloak", 20,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_companion_all_admiral_euro ]]--

function mk_anc_companion_all_admiral_euro_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():has_region() and (context:character():region():building_exists("att_bld_all_resources_port_military_2") or context:character():region():building_exists("att_bld_all_resources_port_military_3") or context:character():region():building_exists("att_bld_all_resources_port_military_4")) and (context:character():faction():subculture() == "att_sub_cult_roman_west" or context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_north" or context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_west" or context:character():faction():subculture() == "att_sub_cult_roman_east"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if mk_anc_companion_all_admiral_euro_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_admiral_navigator_euro", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_admiral_shipwright_euro", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_completed_battle ]]--

function mk_anc_completed_battle_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and context:character():character_type("general")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if mk_anc_completed_battle_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_apparel_all_general_coif", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_apparel_all_general_hauberk", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_apparel_all_general_mail_leggings", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_item_all_general_buckler", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_item_all_general_lance", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_item_all_general_round_shield", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_item_all_general_sword", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_item_all_general_winged_mace", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_item_all_general_fighting_target", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_item_all_admiral_compass ]]--

function mk_anc_item_all_admiral_compass_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and (context:character():faction():has_technology("mk_barb_military_dry_compass") or context:character():faction():has_technology("mk_east_military_dry_compass") or context:character():faction():has_technology("mk_noma_military_dry_compass") or context:character():faction():has_technology("mk_orth_military_dry_compass") or context:character():faction():has_technology("mk_west_military_dry_compass")))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if mk_anc_item_all_admiral_compass_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_item_all_admiral_compass", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_item_all_assassin_action ]]--

function mk_anc_item_all_assassin_action_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion"))
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if mk_anc_item_all_assassin_action_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_item_all_assassin_foul_concoction", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_assassin_street_urchin", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_item_all_assassin_critical_success ]]--

function mk_anc_item_all_assassin_critical_success_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("champion") and context:mission_result_critial_success())
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if mk_anc_item_all_assassin_critical_success_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_item_all_assassin_hidden_blade", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_item_all_blood_januarius ]]--

function mk_anc_item_all_blood_januarius_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():has_region() and context:character():region():name() == "att_reg_italia_neapolis" and context:character():faction():state_religion() == "att_rel_chr_catholic")
end 

events.CharacterLootedSettlement[#events.CharacterLootedSettlement+1] =
function (context)
	if mk_anc_item_all_blood_januarius_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_item_all_general_relic_blood_januarius", 100,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_item_all_spy_action ]]--

function mk_anc_item_all_spy_action_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and context:character():character_type("spy")
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if mk_anc_item_all_spy_action_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_item_all_spy_bountiful_purse", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_item_all_spy_critical_success ]]--

function mk_anc_item_all_spy_critical_success_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:mission_result_critial_success())
end 

events.CharacterCharacterTargetAction[#events.CharacterCharacterTargetAction+1] =
function (context)
	if mk_anc_item_all_spy_critical_success_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_item_all_spy_forged_documents", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_item_all_spy_rank_up_deployed ]]--

function mk_anc_item_all_spy_rank_up_deployed_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and context:character():is_deployed() and char_rank_between(context:character(), 2, 10))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if mk_anc_item_all_spy_rank_up_deployed_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_spy_courtesan", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_spy_dancer", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_item_all_spy_rank_up_not_deployed ]]--

function mk_anc_item_all_spy_rank_up_not_deployed_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("spy") and not context:character():is_deployed() and not context:character():is_embedded_in_military_force() and char_rank_between(context:character(), 2, 10))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if mk_anc_item_all_spy_rank_up_not_deployed_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_item_all_spy_well_groomed_horse", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_item_decorate_koran_ibadi ]]--

function mk_anc_item_decorate_koran_ibadi_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "mk_rel_ibadi_islam" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if mk_anc_item_decorate_koran_ibadi_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_item_all_general_decorated_koran_ibadi", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_item_decorate_koran_shia ]]--

function mk_anc_item_decorate_koran_shia_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "mk_rel_shia_islam" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if mk_anc_item_decorate_koran_shia_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_item_all_general_decorated_koran_shia", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_item_decorate_koran_sunni ]]--

function mk_anc_item_decorate_koran_sunni_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_semitic_paganism" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if mk_anc_item_decorate_koran_sunni_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_item_all_general_decorated_koran_sunni", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_item_illuminated_bible_bogomilist ]]--

function mk_anc_item_illuminated_bible_bogomilist_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "mk_rel_chr_bogomilist" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if mk_anc_item_illuminated_bible_bogomilist_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_item_all_general_illuminated_bible_bogomilist", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_item_illuminated_bible_cathar ]]--

function mk_anc_item_illuminated_bible_cathar_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "mk_rel_chr_cathar" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if mk_anc_item_illuminated_bible_cathar_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_item_all_general_illuminated_bible_cathar", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_item_illuminated_bible_catholic ]]--

function mk_anc_item_illuminated_bible_catholic_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_chr_catholic" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if mk_anc_item_illuminated_bible_catholic_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_item_all_general_illuminated_bible_catholic", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_item_illuminated_bible_eastern ]]--

function mk_anc_item_illuminated_bible_eastern_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_church_east" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if mk_anc_item_illuminated_bible_eastern_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_item_all_general_illuminated_bible_eastern", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_item_illuminated_bible_orthodox ]]--

function mk_anc_item_illuminated_bible_orthodox_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:character():faction():state_religion() == "att_rel_chr_orthodox" and (context:building():superchain() == "att_sch_religion_minor" or context:building():superchain() == "att_sch_religion_major"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if mk_anc_item_illuminated_bible_orthodox_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_item_all_general_illuminated_bible_orthodox", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_trig_governor_rank_up_2_4 ]]--

function mk_trig_governor_rank_up_2_4_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and char_rank_between(context:character(), 2, 4))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if mk_trig_governor_rank_up_2_4_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_executioner", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_item_all_general_cat", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_trig_governor_rank_up_5_7 ]]--

function mk_trig_governor_rank_up_5_7_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and char_rank_between(context:character(), 5, 7))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if mk_trig_governor_rank_up_5_7_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_executioner", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_item_all_general_cat", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_trig_governor_rank_up_8_10 ]]--

function mk_trig_governor_rank_up_8_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and char_rank_between(context:character(), 8, 10))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if mk_trig_governor_rank_up_8_10_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_executioner", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_item_all_general_cat", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_trig_priest_multi_turn_move_on_land_not_moved_rank_1_10 ]]--

function mk_trig_priest_multi_turn_move_on_land_not_moved_rank_1_10_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("dignitary") and context:character():action_points_remaining_percent() == 0 and char_rank_between(context:character(), 1, 10))
end 

events.MultiTurnMove[#events.MultiTurnMove+1] =
function (context)
	if mk_trig_priest_multi_turn_move_on_land_not_moved_rank_1_10_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_apparel_all_priest_pilgrims_sandals", 20,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_purebred_arab ]]--

function mk_anc_purebred_arab_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and (context:character():faction():subculture() == "att_sub_cult_eastern_caucasian" or context:character():faction():subculture() == "att_sub_cult_eastern_desert" or context:character():faction():subculture() == "att_sub_cult_roman_east"))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if mk_anc_purebred_arab_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_item_eastern_general_purebred_arab", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_purebred_turkoman ]]--

function mk_anc_purebred_turkoman_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and (context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east" or context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_west" or context:character():faction():subculture() == "att_sub_cult_eastern_sassanid" or context:character():faction():subculture() == "att_sub_cult_nomadic_hunnic"))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if mk_anc_purebred_turkoman_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_item_eastern_general_purebred_turkoman", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_fine_charger_heater ]]--

function mk_anc_fine_charger_heater_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and (context:character():faction():subculture() == "att_sub_cult_roman_west" or context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_north"))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if mk_anc_fine_charger_heater_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_item_western_general_fine_charger", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_item_western_general_heraldic_heater_shield", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_kalkan_shield ]]--

function mk_anc_kalkan_shield_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and (context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east" or context:character():faction():subculture() == "att_sub_cult_eastern_caucasian" or context:character():faction():subculture() == "att_sub_cult_eastern_sassanid" or context:character():faction():subculture() == "att_sub_cult_nomadic_hunnic" or context:character():faction():subculture() == "att_sub_cult_eastern_desert"))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if mk_anc_kalkan_shield_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_item_eastern_general_kalkan_shield", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_recurve_conical_teardrop ]]--

function mk_anc_recurve_conical_teardrop_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and (context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east" or context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_west" or context:character():faction():subculture() == "att_sub_cult_eastern_sassanid" or context:character():faction():subculture() == "att_sub_cult_nomadic_hunnic" or context:character():faction():subculture() == "att_sub_cult_eastern_caucasian" or context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_north" or context:character():faction():subculture() == "att_sub_cult_eastern_desert" or context:character():faction():subculture() == "att_sub_cult_roman_east"))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if mk_anc_recurve_conical_teardrop_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_item_eastern_general_recurve_bow", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_item_eastern_general_teardrop_shield", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_apparel_eastern_general_conical_helmet", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_greathelm_longbow_kite ]]--

function mk_anc_greathelm_longbow_kite_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and context:character():faction():subculture() == "att_sub_cult_roman_west")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if mk_anc_greathelm_longbow_kite_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_apparel_western_general_great_helm", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_item_western_general_kite_shield", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_item_western_general_longbow", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_companion_all_admiral_east ]]--

function mk_anc_companion_all_admiral_east_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():has_region() and (context:character():region():building_exists("att_bld_all_resources_port_military_2") or context:character():region():building_exists("att_bld_all_resources_port_military_3") or context:character():region():building_exists("att_bld_all_resources_port_military_4")) and (context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east" or context:character():faction():subculture() == "att_sub_cult_eastern_caucasian" or context:character():faction():subculture() == "att_sub_cult_eastern_sassanid" or context:character():faction():subculture() == "att_sub_cult_nomadic_hunnic" or context:character():faction():subculture() == "att_sub_cult_eastern_desert"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if mk_anc_companion_all_admiral_east_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_admiral_navigator_east", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_admiral_shipwright_east", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_trig_governor_rank_up_2_4_euro ]]--

function mk_trig_governor_rank_up_2_4_euro_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and char_rank_between(context:character(), 2, 4) and (context:character():faction():subculture() == "att_sub_cult_roman_west" or context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_north" or context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_west" or context:character():faction():subculture() == "att_sub_cult_roman_east"))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if mk_trig_governor_rank_up_2_4_euro_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_tax_assessor_euro", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_trig_governor_rank_up_5_7_euro ]]--

function mk_trig_governor_rank_up_5_7_euro_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and char_rank_between(context:character(), 5, 7) and (context:character():faction():subculture() == "att_sub_cult_roman_west" or context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_north" or context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_west" or context:character():faction():subculture() == "att_sub_cult_roman_east"))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if mk_trig_governor_rank_up_5_7_euro_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_court_musician_euro", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_tax_assessor_euro", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_trig_governor_rank_up_8_10_euro ]]--

function mk_trig_governor_rank_up_8_10_euro_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and char_rank_between(context:character(), 8, 10) and (context:character():faction():subculture() == "att_sub_cult_roman_west" or context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_north" or context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_west" or context:character():faction():subculture() == "att_sub_cult_roman_east"))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if mk_trig_governor_rank_up_8_10_euro_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_court_musician_euro", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_tax_assessor_euro", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_chronicler_euro", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_trig_governor_rank_up_2_4_east ]]--

function mk_trig_governor_rank_up_2_4_east_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and char_rank_between(context:character(), 2, 4) and (context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east" or context:character():faction():subculture() == "att_sub_cult_eastern_caucasian" or context:character():faction():subculture() == "att_sub_cult_eastern_sassanid" or context:character():faction():subculture() == "att_sub_cult_nomadic_hunnic" or context:character():faction():subculture() == "att_sub_cult_eastern_desert"))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if mk_trig_governor_rank_up_2_4_east_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_tax_assessor_east", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_item_eastern_general_zurna", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_trig_governor_rank_up_5_7_east ]]--

function mk_trig_governor_rank_up_5_7_east_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and char_rank_between(context:character(), 5, 7) and (context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east" or context:character():faction():subculture() == "att_sub_cult_eastern_caucasian" or context:character():faction():subculture() == "att_sub_cult_eastern_sassanid" or context:character():faction():subculture() == "att_sub_cult_nomadic_hunnic" or context:character():faction():subculture() == "att_sub_cult_eastern_desert"))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if mk_trig_governor_rank_up_5_7_east_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_court_musician_east", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_tax_assessor_east", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_item_eastern_general_zurna", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_trig_governor_rank_up_8_10_east ]]--

function mk_trig_governor_rank_up_8_10_east_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and char_rank_between(context:character(), 8, 10) and (context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east" or context:character():faction():subculture() == "att_sub_cult_eastern_caucasian" or context:character():faction():subculture() == "att_sub_cult_eastern_sassanid" or context:character():faction():subculture() == "att_sub_cult_nomadic_hunnic" or context:character():faction():subculture() == "att_sub_cult_eastern_desert"))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if mk_trig_governor_rank_up_8_10_east_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_court_musician_east", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_tax_assessor_east", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_chronicler_east", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_item_eastern_general_zurna", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_hero_veteran_jouster ]]--

function mk_anc_hero_veteran_jouster_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and context:character():faction():subculture() == "att_sub_cult_roman_west")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if mk_anc_hero_veteran_jouster_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_anc_hero_veteran_jouster", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_hero_master_long_sword ]]--

function mk_anc_hero_master_long_sword_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and character_get_percentage_of_unit_class_in_army("inf_mel", context:character():military_force():unit_list()) >= 0.25 and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and context:character():faction():subculture() == "att_sub_cult_roman_west")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if mk_anc_hero_master_long_sword_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("att_sp_item_general_rhomphaia", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_hero_bagatur ]]--

function mk_anc_hero_veteran_jouster_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and context:character():faction():subculture() == "att_sub_cult_nomadic_hunnic")
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if mk_anc_hero_veteran_jouster_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_anc_hero_veteran_jouster", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_hero_faris ]]--

function mk_anc_hero_faris_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and (context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east" or context:character():faction():subculture() == "att_sub_cult_eastern_caucasian" or context:character():faction():subculture() == "att_sub_cult_eastern_sassanid" or context:character():faction():subculture() == "att_sub_cult_eastern_desert"))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if mk_anc_hero_faris_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_anc_hero_veteran_jouster", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_cavalry_commander ]]--

function mk_anc_cavalry_commander_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and player_battle_result(context:character(), context:pending_battle()) == "heroic_victory" and (context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_north" or context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_west" or context:character():faction():subculture() == "att_sub_cult_roman_east"))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if mk_anc_cavalry_commander_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_anc_hero_veteran_jouster", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_trig_general_rank_up_2_4_euro ]]--

function mk_trig_general_rank_up_2_4_euro_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general_with_army(context:character()) and char_rank_between(context:character(), 2, 4) and (context:character():faction():subculture() == "att_sub_cult_roman_west" or context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_north" or context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_west" or context:character():faction():subculture() == "att_sub_cult_roman_east"))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if mk_trig_general_rank_up_2_4_euro_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_cook_euro", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_page_euro", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_shieldbearer_euro", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_item_all_general_guard_dog", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_trig_general_rank_up_5_7_euro ]]--

function mk_trig_general_rank_up_5_7_euro_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general_with_army(context:character()) and char_rank_between(context:character(), 5, 7) and (context:character():faction():subculture() == "att_sub_cult_roman_west" or context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_north" or context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_west" or context:character():faction():subculture() == "att_sub_cult_roman_east"))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if mk_trig_general_rank_up_5_7_euro_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_bodyguard_euro", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_military_chaplain_euro", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_sparring_partner_euro", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_trig_general_rank_up_8_10_euro ]]--

function mk_trig_general_rank_up_8_10_euro_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general_with_army(context:character()) and char_rank_between(context:character(), 8, 10) and (context:character():faction():subculture() == "att_sub_cult_roman_west" or context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_north" or context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_west" or context:character():faction():subculture() == "att_sub_cult_roman_east"))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if mk_trig_general_rank_up_8_10_euro_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_quartermaster_euro", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_stable_master_euro", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_drillmaster_euro", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_trig_general_rank_up_2_4_east ]]--

function mk_trig_general_rank_up_2_4_east_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general_with_army(context:character()) and char_rank_between(context:character(), 2, 4) and (context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east" or context:character():faction():subculture() == "att_sub_cult_eastern_caucasian" or context:character():faction():subculture() == "att_sub_cult_eastern_sassanid" or context:character():faction():subculture() == "att_sub_cult_nomadic_hunnic" or context:character():faction():subculture() == "att_sub_cult_eastern_desert"))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if mk_trig_general_rank_up_2_4_east_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_cook_east", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_page_east", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_shieldbearer_east", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_item_all_general_guard_dog", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_trig_general_rank_up_5_7_east ]]--

function mk_trig_general_rank_up_5_7_east_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general_with_army(context:character()) and char_rank_between(context:character(), 5, 7) and (context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east" or context:character():faction():subculture() == "att_sub_cult_eastern_caucasian" or context:character():faction():subculture() == "att_sub_cult_eastern_sassanid" or context:character():faction():subculture() == "att_sub_cult_nomadic_hunnic" or context:character():faction():subculture() == "att_sub_cult_eastern_desert"))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if mk_trig_general_rank_up_5_7_east_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_bodyguard_east", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_military_chaplain_east", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_sparring_partner_east", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_trig_general_rank_up_8_10_east ]]--

function mk_trig_general_rank_up_8_10_east_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general_with_army(context:character()) and char_rank_between(context:character(), 8, 10) and (context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east" or context:character():faction():subculture() == "att_sub_cult_eastern_caucasian" or context:character():faction():subculture() == "att_sub_cult_eastern_sassanid" or context:character():faction():subculture() == "att_sub_cult_nomadic_hunnic" or context:character():faction():subculture() == "att_sub_cult_eastern_desert"))
end 

events.CharacterRankUp[#events.CharacterRankUp+1] =
function (context)
	if mk_trig_general_rank_up_8_10_east_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_quartermaster_east", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_stable_master_east", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_drillmaster_east", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_siege_engineer_euro ]]--

function mk_anc_siege_engineer_euro_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():offensive_sieges_won() >= 3 and (context:character():faction():subculture() == "att_sub_cult_roman_west" or context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_north" or context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_west" or context:character():faction():subculture() == "att_sub_cult_roman_east"))
end 

events.CharacterBesiegesSettlement[#events.CharacterBesiegesSettlement+1] =
function (context)
	if mk_anc_siege_engineer_euro_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("mk_companion_all_general_siege_engineer_euro", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_siege_engineer_east ]]--

function mk_anc_siege_engineer_east_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():offensive_sieges_won() >= 3 and (context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east" or context:character():faction():subculture() == "att_sub_cult_eastern_caucasian" or context:character():faction():subculture() == "att_sub_cult_eastern_sassanid" or context:character():faction():subculture() == "att_sub_cult_nomadic_hunnic" or context:character():faction():subculture() == "att_sub_cult_eastern_desert"))
end 

events.CharacterBesiegesSettlement[#events.CharacterBesiegesSettlement+1] =
function (context)
	if mk_anc_siege_engineer_east_impl(context) then
		if conditions.DateInRange(0, 1352, context) then 
			effect.ancillary("mk_companion_all_general_siege_engineer_east", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_indian_khandayat ]]--

function mk_anc_indian_khandayat_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():has_region() and (context:character():region():building_exists("att_bld_all_resources_port_spice_2") or context:character():region():building_exists("att_bld_all_resources_port_spice_3") or context:character():region():building_exists("att_bld_all_resources_port_spice_4")))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if mk_anc_indian_khandayat_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_indian_khandayat", 20,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_civic_euro ]]--

function mk_anc_civic_euro_impl (context)
		return not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and (context:building():superchain() == "att_sch_civic_major" or  context:building():superchain() == "att_sch_civic_minor") and (context:character():faction():subculture() == "att_sub_cult_roman_west" or context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_north" or context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_west" or context:character():faction():subculture() == "att_sub_cult_roman_east"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if mk_anc_civic_euro_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_alchemist", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_architect_euro", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_astronomer", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_judge_euro", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_master_mason_euro", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_merchant_euro", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_civic_east ]]--

function mk_anc_civic_east_impl (context)
		return not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and (context:building():superchain() == "att_sch_civic_major" or  context:building():superchain() == "att_sch_civic_minor") and (context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east" or context:character():faction():subculture() == "att_sub_cult_eastern_caucasian" or context:character():faction():subculture() == "att_sub_cult_eastern_sassanid" or context:character():faction():subculture() == "att_sub_cult_nomadic_hunnic" or context:character():faction():subculture() == "att_sub_cult_eastern_desert"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if mk_anc_civic_east_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_alchemist", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_architect_east", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_astronomer", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_judge_east", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_master_mason_east", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_merchant_east", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_industry_euro ]]--

function mk_anc_industry_euro_impl (context)
		return not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and (context:building():superchain() == "att_sch_industry_major" or  context:building():superchain() == "att_sch_industry_minor") and (context:character():faction():subculture() == "att_sub_cult_roman_west" or context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_north" or context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_west" or context:character():faction():subculture() == "att_sub_cult_roman_east"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if mk_anc_industry_euro_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_artisan_euro", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_industry_east ]]--

function mk_anc_industry_east_impl (context)
		return not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and (context:building():superchain() == "att_sch_industry_major" or  context:building():superchain() == "att_sch_industry_minor") and (context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east" or context:character():faction():subculture() == "att_sub_cult_eastern_caucasian" or context:character():faction():subculture() == "att_sub_cult_eastern_sassanid" or context:character():faction():subculture() == "att_sub_cult_nomadic_hunnic" or context:character():faction():subculture() == "att_sub_cult_eastern_desert"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if mk_anc_industry_east_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_artisan_east", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_forge_euro ]]--

function mk_anc_forge_euro_impl (context)
		return not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:building():superchain() == "att_sch_military_upgrades" and (context:character():faction():subculture() == "att_sub_cult_roman_west" or context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_north" or context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_west" or context:character():faction():subculture() == "att_sub_cult_roman_east"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if mk_anc_forge_euro_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_master_armourer_euro", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_master_blacksmith_euro", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_forge_east ]]--

function mk_anc_forge_east_impl (context)
		return not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:building():superchain() == "att_sch_military_upgrades" and (context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east" or context:character():faction():subculture() == "att_sub_cult_eastern_caucasian" or context:character():faction():subculture() == "att_sub_cult_eastern_sassanid" or context:character():faction():subculture() == "att_sub_cult_nomadic_hunnic" or context:character():faction():subculture() == "att_sub_cult_eastern_desert"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if mk_anc_forge_east_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_master_armourer_east", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_master_blacksmith_east", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_military_euro ]]--

function mk_anc_military_euro_impl (context)
		return not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:building():superchain() == "att_sch_military_either" and (context:character():faction():subculture() == "att_sub_cult_roman_west" or context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_north" or context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_west" or context:character():faction():subculture() == "att_sub_cult_roman_east"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if mk_anc_military_euro_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_military_inspector_euro", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_military_east ]]--

function mk_anc_military_east_impl (context)
		return not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and context:building():superchain() == "att_sch_military_either" and (context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east" or context:character():faction():subculture() == "att_sub_cult_eastern_caucasian" or context:character():faction():subculture() == "att_sub_cult_eastern_sassanid" or context:character():faction():subculture() == "att_sub_cult_nomadic_hunnic" or context:character():faction():subculture() == "att_sub_cult_eastern_desert"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if mk_anc_military_east_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_military_inspector_east", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_court_jew_euro ]]--

function mk_anc_court_jew_euro_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():has_region() and (context:building():chain() == "mk_bch_religion_jewish_community_major" or context:building():chain() == "mk_bch_religion_jewish_community_minor" or context:building():chain() == "mk_bch_religion_jewish_community_pol_major" or context:building():chain() == "mk_bch_religion_jewish_community_pol_minor") and (context:character():faction():subculture() == "att_sub_cult_roman_west" or context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_north" or context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_west" or context:character():faction():subculture() == "att_sub_cult_roman_east"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if mk_anc_court_jew_euro_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_court_jew_euro", 20,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_court_jew_east ]]--

function mk_anc_court_jew_east_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():has_region() and (context:building():chain() == "mk_bch_religion_jewish_community_major" or context:building():chain() == "mk_bch_religion_jewish_community_minor" or context:building():chain() == "mk_bch_religion_jewish_community_pol_major" or context:building():chain() == "mk_bch_religion_jewish_community_pol_minor") and (context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east" or context:character():faction():subculture() == "att_sub_cult_eastern_caucasian" or context:character():faction():subculture() == "att_sub_cult_eastern_sassanid" or context:character():faction():subculture() == "att_sub_cult_nomadic_hunnic" or context:character():faction():subculture() == "att_sub_cult_eastern_desert"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if mk_anc_court_jew_east_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_court_jew_east", 20,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_religious_christian ]]--

function mk_anc_religious_christian_impl (context)
		return not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and (context:building():superchain() == "att_sch_religion_major" or  context:building():superchain() == "att_sch_religion_minor") and (context:character():faction():state_religion() == "mk_rel_chr_bogomilist" or context:character():faction():state_religion() == "mk_rel_chr_cathar" or context:character():faction():state_religion() == "att_rel_chr_catholic" or context:character():faction():state_religion() == "att_rel_church_east" or context:character():faction():state_religion() == "att_rel_chr_orthodox"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if mk_anc_religious_christian_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_monk_euro", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_religious_muslim ]]--

function mk_anc_religious_muslim_impl (context)
		return not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and (context:building():superchain() == "att_sch_religion_major" or  context:building():superchain() == "att_sch_religion_minor") and (context:character():faction():state_religion() == "mk_rel_ibadi_islam" or context:character():faction():state_religion() == "mk_rel_shia_islam" or context:character():faction():state_religion() == "att_rel_semitic_paganism"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if mk_anc_religious_muslim_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_dervish_east", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_doctor_euro ]]--

function mk_anc_doctor_euro_impl (context)
		return not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and (context:building():superchain() == "att_sch_water_major" or  context:building():superchain() == "att_sch_water_minor") and (context:character():faction():subculture() == "att_sub_cult_roman_west" or context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_north" or context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_west" or context:character():faction():subculture() == "att_sub_cult_roman_east"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if mk_anc_doctor_euro_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_doctor_euro", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_doctor_east ]]--

function mk_anc_doctor_east_impl (context)
		return not context:character():model():campaign_name("cha_attila") and (char_is_governor(context:character()) and (context:building():superchain() == "att_sch_water_major" or  context:building():superchain() == "att_sch_water_minor") and (context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east" or context:character():faction():subculture() == "att_sub_cult_eastern_caucasian" or context:character():faction():subculture() == "att_sub_cult_eastern_sassanid" or context:character():faction():subculture() == "att_sub_cult_nomadic_hunnic" or context:character():faction():subculture() == "att_sub_cult_eastern_desert"))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if mk_anc_doctor_east_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_doctor_east", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_trade_port ]]--

function mk_anc_trade_port_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():has_region() and (context:character():region():building_exists("att_bld_all_resources_port_trade_2") or context:character():region():building_exists("att_bld_all_resources_port_trade_3") or context:character():region():building_exists("att_bld_all_resources_port_trade_4")))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if mk_anc_trade_port_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_item_all_general_expensive_dyes", 10,  context)
		end
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_item_all_general_ostrich_feathers", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_military_advisor_east ]]--

function mk_anc_military_advisor_east_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and (player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" or player_battle_result(context:character(), context:pending_battle()) == "heroic_victory") and (context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east" or context:character():faction():subculture() == "att_sub_cult_eastern_caucasian" or context:character():faction():subculture() == "att_sub_cult_eastern_sassanid" or context:character():faction():subculture() == "att_sub_cult_nomadic_hunnic" or context:character():faction():subculture() == "att_sub_cult_eastern_desert"))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if mk_anc_military_advisor_east_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_military_advisor_east", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_military_advisor_euro ]]--

function mk_anc_military_advisor_euro_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():won_battle() and not context:pending_battle():naval_battle() and context:character():has_military_force() and (player_battle_result(context:character(), context:pending_battle()) == "decisive_victory" or player_battle_result(context:character(), context:pending_battle()) == "heroic_victory") and (context:character():faction():subculture() == "att_sub_cult_roman_west" or context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_north" or context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_west" or context:character():faction():subculture() == "att_sub_cult_roman_east"))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if mk_anc_military_advisor_euro_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_military_advisor_euro", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_tutor_east ]]--

function mk_anc_tutor_east_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and (context:character():faction():has_technology("mk_barb_civil_regional_chronicling") or context:character():faction():has_technology("mk_east_civil_patronage_astronomy") or context:character():faction():has_technology("mk_noma_civil_urban_settlement")) and (context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_east" or context:character():faction():subculture() == "att_sub_cult_eastern_caucasian" or context:character():faction():subculture() == "att_sub_cult_eastern_sassanid" or context:character():faction():subculture() == "att_sub_cult_nomadic_hunnic" or context:character():faction():subculture() == "att_sub_cult_eastern_desert"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if mk_anc_tutor_east_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_tutor_east", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_tutor_euro ]]--

function mk_anc_tutor_euro_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (context:character():character_type("general") and (context:character():faction():has_technology("mk_barb_civil_regional_chronicling") or context:character():faction():has_technology("mk_west_civil_scholasticism") or context:character():faction():has_technology("mk_orth_civil_literary_revival")) and (context:character():faction():subculture() == "att_sub_cult_roman_west" or context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_north" or context:character():faction():subculture() == "att_sub_cult_barbarian_germanic_west" or context:character():faction():subculture() == "att_sub_cult_roman_east"))
end 

events.CharacterFactionCompletesResearch[#events.CharacterFactionCompletesResearch+1] =
function (context)
	if mk_anc_tutor_euro_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_tutor_euro", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_relic_piece_true_cross ]]--

function mk_anc_relic_piece_true_cross_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general_with_army(context:character()) and (context:character():faction():state_religion() == "att_rel_chr_catholic") and context:character():won_battle() and context:character():has_region() and (context:character():region():name() == "att_reg_aegyptus_alexandria" or context:character():region():name() == "att_reg_palaestinea_aelia_capitolina" or context:character():region():name() == "att_reg_palaestinea_aila" or context:character():region():name() == "att_reg_palaestinea_nova_trajana_bostra" or context:character():region():name() == "att_reg_syria_antiochia" or context:character():region():name() == "att_reg_syria_emesa" or context:character():region():name() == "att_reg_syria_tyrus"))
end 

events.CharacterCompletedBattle[#events.CharacterCompletedBattle+1] =
function (context)
	if mk_anc_relic_piece_true_cross_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_item_all_general_relic_piece_true_cross", 10,  context)
		end
		return true
	end
	return false
end

--[[ mk_anc_chinese_traveller ]]--

function mk_anc_chinese_traveller_impl (context)
		return  not context:character():model():campaign_name("cha_attila") and (char_is_general(context:character()) and context:character():has_region() and (context:character():region():name() == "att_reg_scythia_sarai" or context:character():region():name() == "att_reg_transcaspia_kath" or context:character():region():name() == "att_reg_transcaspia_dahistan" or context:character():region():name() == "att_reg_khwarasan_merv" or context:character():region():name() == "att_reg_khwarasan_harey" or context:character():region():name() == "att_reg_khwarasan_abarshahr") and (context:character():region():building_exists("mk_bld_afrkingdoms_civic_major_market_3") or context:character():region():building_exists("mk_bld_afrkingdoms_civic_minor_market_3") or context:character():region():building_exists("mk_bld_arakingdoms_civic_major_bazaar_3") or context:character():region():building_exists("mk_bld_arakingdoms_civic_minor_bazaar_3") or context:character():region():building_exists("mk_bld_cenkingdoms_civic_major_market_3") or context:character():region():building_exists("mk_bld_cenkingdoms_civic_minor_market_3") or context:character():region():building_exists("mk_bld_crukingdoms_civic_major_market_3") or context:character():region():building_exists("mk_bld_crukingdoms_civic_minor_market_3") or context:character():region():building_exists("mk_bld_easkingdoms_civic_major_bazaar_3") or context:character():region():building_exists("mk_bld_easkingdoms_civic_minor_bazaar_3") or context:character():region():building_exists("mk_bld_ibekingdoms_civic_major_market_3") or context:character():region():building_exists("mk_bld_ibekingdoms_civic_minor_market_3") or context:character():region():building_exists("mk_bld_itakingdoms_civic_major_market_4") or context:character():region():building_exists("mk_bld_itakingdoms_civic_minor_market_4") or context:character():region():building_exists("mk_bld_mookingdoms_civic_major_bazaar_3") or context:character():region():building_exists("mk_bld_mookingdoms_civic_minor_bazaar_3") or context:character():region():building_exists("mk_bld_nomkingdoms_civic_major_market_3") or context:character():region():building_exists("mk_bld_nomkingdoms_civic_minor_market_3") or context:character():region():building_exists("mk_bld_ortkingdoms_civic_major_market_3") or context:character():region():building_exists("mk_bld_ortkingdoms_civic_minor_market_3") or context:character():region():building_exists("mk_bld_slakingdoms_civic_major_market_3") or context:character():region():building_exists("mk_bld_slakingdoms_civic_minor_market_3") or context:character():region():building_exists("mk_bld_weskingdoms_civic_major_market_3") or context:character():region():building_exists("mk_bld_weskingdoms_civic_minor_market_3")))
end 

events.CharacterBuildingCompleted[#events.CharacterBuildingCompleted+1] =
function (context)
	if mk_anc_chinese_traveller_impl(context) then
		if conditions.DateInRange(0, 4000, context) then 
			effect.ancillary("mk_companion_all_general_chinese_traveller", 10,  context)
		end
		return true
	end
	return false
end