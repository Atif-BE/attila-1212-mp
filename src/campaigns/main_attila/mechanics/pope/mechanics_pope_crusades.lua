 ------------------------------------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------------------------------
--
-- 	MEDIEVAL KINGDOMS 1212 - MECHANICS: POPE CRUSADES
-- 	By: DETrooper
--
------------------------------------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------------------------------
-- System for crusades. Deus Vult!

-- Constants
-- Timing at 2 turns per year. Scale_Crusade_Timing sets the values below from these for the campaign's calendar (at 4 turns per year twice
-- the turns and half the per-turn chance), so crusades keep the same spacing in years. Their length is in turns at any calendar: the crusade
-- missions' VAR_MISSION_LENGTH (scripts pack DB, set by the College build: 25 to take the target, 26 to defend it) can't follow it, and a
-- crusader's mission that ran out first would end the crusade as lost (MissionFailed_Crusades).
CRUSADE_ANCILLARY_CHANCE_PER_TURN_2TPY = 2;
TURNS_BETWEEN_CRUSADES_MAX_2TPY = 50;
TURNS_BETWEEN_CRUSADES_MIN_2TPY = 20;

CRUSADE_ANCILLARY_CHANCE_PER_TURN = CRUSADE_ANCILLARY_CHANCE_PER_TURN_2TPY;
CRUSADE_CANDIDATE_MIN_REGIONS = 4;
-- When a crusade begins every Catholic player but its target and the realm that asked for it is asked to join (College of Cardinals):
-- joining is the join button's war, peace lock, mission and absolution, and gains this much papal favour; refusing costs this much.
-- The plain dilemma; a crusade on a city of CRUSADE_REGIONS uses that city's own (Get_Join_Dilemma_Crusades).
CRUSADE_JOIN_DILEMMA = "mk_dilemma_crusades_join";
CRUSADE_JOIN_FAVOUR_GAIN = 2;
CRUSADE_ARMY_JOIN_FAVOUR_GAIN = 1; -- Each newly pledged player army, separate from the realm's join-dilemma reward.
CRUSADE_REFUSAL_FAVOUR_LOSS = 3;
CRUSADE_FAILURE_FAVOUR_LOSS = 5;
FIFTH_CRUSADE_START_YEAR = 1217;
CRUSADE_DURATION = 25;
MAX_NUM_OF_CRUSADES = 9;
TURNS_BETWEEN_CRUSADES_MAX = TURNS_BETWEEN_CRUSADES_MAX_2TPY;
TURNS_BETWEEN_CRUSADES_MIN = TURNS_BETWEEN_CRUSADES_MIN_2TPY;

-- Variables
CRUSADE_ACTIVE = false;
CRUSADE_END_EVENT_OPEN = false;
CRUSADE_INTRO_CUTSCENE_PLAYED = false;
CURRENT_CRUSADE = 4;
CURRENT_CRUSADE_MISSION_KEY = "nil";
CURRENT_CRUSADE_TARGET = "nil";
CURRENT_CRUSADE_TARGET_OWNER = "nil";
CURRENT_CRUSADE_TARGET_CATHOLIC = false; -- The target's owner was Catholic when it began (a crusade the Pope called against an excommunicated realm).
CURRENT_CRUSADE_TARGET_OWNED_REGIONS = {};
CURRENT_CRUSADE_TARGET_PREEXISTING_ENEMIES = {};
CURRENT_CRUSADE_FACTIONS_JOINED = {};
CURRENT_CRUSADE_RECRUITABLE_UNITS = {};
CURRENT_CRUSADE_RECRUITABLE_UNITS_CAPS = {};
CRUSADE_DEFENSIVE_FORCES = {};
MISSION_TAKE_JERUSALEM_ACTIVE = false;
MISSION_TAKE_JERUSALEM_FACTION = "nil";
FIFTH_CRUSADE_OUTCOME_FACTION = "nil";
FIFTH_CRUSADE_OUTCOME_CHOICE = -1; -- Pending until the Cairo settlement is answered: 0 sold Cairo to Jerusalem, 1 pushed on to Jerusalem.
FIFTH_CRUSADE_TRANSFER_PENDING = false;
NEXT_CRUSADE_MESSAGE_TURN = -1;
NEXT_CRUSADE_START_TURN = -1;
CRUSADE_PRELIMINARY_SENT = false;
CRUSADE_PLAYER_INVITATIONS = {}; -- 1 pending, 2 accepted, 3 refused; each answer is applied once.
CRUSADE_START_PRESENTATION_PENDING = false;
CRUSADE_START_REQUESTER = "nil";
LAST_CRUSADE_END_TURN = -100; -- When the last crusade ended (a crusade at the Pope's request waits some years after it, College of Cardinals).

MP_CRUSADE_RECRUITED = {};
CURRENT_CRUSADE_DEFENSE_MISSION_KEY = "nil";
CRUSADE_DEFENSIVE_PURGE_PENDING = false;
CRUSADE_OWNED_TARGET_DILEMMA_FACTION = "nil";

function Crusade_Human_Factions()
	if cm:is_multiplayer() == false then
		return {cm:get_local_faction()};
	end

	local humans = {};
	local faction_list = cm:model():world():faction_list();

	for i = 0, faction_list:num_items() - 1 do
		if faction_list:item_at(i):is_human() then
			table.insert(humans, faction_list:item_at(i):name());
		end
	end

	return humans;
end

function Crusade_Show_Message(title, primary, secondary, image)
	local humans = Crusade_Human_Factions();

	for i = 1, #humans do
		cm:show_message_event(humans[i], title, primary, secondary, true, image);
	end
end

function Crusade_Set_Mission_Status(faction_name, succeeded, except_faction)
	if cm:is_multiplayer() == false then
		cm:override_mission_succeeded_status(faction_name, CURRENT_CRUSADE_MISSION_KEY, succeeded);
		return;
	end

	local humans = Crusade_Human_Factions();

	for i = 1, #humans do
		if HasValue(CURRENT_CRUSADE_FACTIONS_JOINED, humans[i]) and humans[i] ~= except_faction then
			cm:override_mission_succeeded_status(humans[i], CURRENT_CRUSADE_MISSION_KEY, succeeded);
		end
	end
end

function Crusade_Mission_Key(defending)
	local scripted = SCRIPTED_CRUSADES_LIST[tostring(CURRENT_CRUSADE)];
	local target_short = Get_Target_Short_Crusades(CURRENT_CRUSADE_TARGET);

	if defending then
		if scripted then
			return scripted[5];
		end

		return "mk_mission_crusades_defense_"..target_short;
	elseif scripted then
		return scripted[4];
	end

	return "mk_mission_crusades_take_"..target_short;
end

function Crusade_Transfer_Jerusalem()
	FIFTH_CRUSADE_TRANSFER_PENDING = true;

	if cm:is_multiplayer() == false then
		cm:add_time_trigger("Transfer_Jerusalem_Crusades", 0.5);
	end
end

function Crusade_Issue_Owned_Target_Dilemma(faction_name)
	if cm:is_multiplayer() == false or FACTION_TURN == faction_name then
		cm:trigger_dilemma(faction_name, "mk_dilemma_crusades_owned_target");
	else
		CRUSADE_OWNED_TARGET_DILEMMA_FACTION = faction_name;
	end
end

function Crusade_MP_Pending_Turn_Start(context)
	local faction = context:faction();
	local faction_name = faction:name();

	if FIFTH_CRUSADE_TRANSFER_PENDING == true then
		TimeTrigger_Crusades({string = "Transfer_Jerusalem_Crusades"});
	end

	if faction:is_human() then
		if CRUSADE_DEFENSIVE_PURGE_PENDING == true then
			CRUSADE_DEFENSIVE_PURGE_PENDING = false;
			Purge_Crusade_Defensive_Armies();
		end

		if CRUSADE_START_PRESENTATION_PENDING == true then
			Complete_Crusade_Start_Crusades();
		end
	end

	if CRUSADE_OWNED_TARGET_DILEMMA_FACTION == faction_name then
		CRUSADE_OWNED_TARGET_DILEMMA_FACTION = "nil";

		if FIFTH_CRUSADE_OUTCOME_FACTION == faction_name and FIFTH_CRUSADE_OUTCOME_CHOICE == -1 then
			if Can_Offer_Fifth_Cairo_Settlement_Crusades(faction) then
				cm:trigger_dilemma(faction_name, "mk_dilemma_crusades_owned_target");
			else
				FIFTH_CRUSADE_OUTCOME_FACTION = "nil";
				Make_Peace_Crusades(faction_name);
			end
		end
	end
end

function Crusade_Join_Dilemma_Keys()
	local keys = {CRUSADE_JOIN_DILEMMA};

	for region_name in pairs(CRUSADE_REGIONS) do
		table.insert(keys, Get_Join_Dilemma_Crusades(region_name));
	end

	table.sort(keys);

	return keys;
end

function Crusade_Offer_Join_MP(faction)
	local faction_name = faction:name();
	local dilemma = Get_Join_Dilemma_Crusades(CURRENT_CRUSADE_TARGET);
	local answer = CRUSADE_PLAYER_INVITATIONS[faction_name];

	if CRUSADE_ACTIVE ~= true or CRUSADE_START_PRESENTATION_PENDING == true or not Is_Offered_Crusade_Crusades(faction)
		or (answer ~= nil and (answer ~= 1 or MP_Choice_Is_Pending(faction_name, dilemma))) then
		return;
	end

	if MP_Choice_Offer(faction_name, dilemma, {crusade = tostring(CURRENT_CRUSADE)}) then
		CRUSADE_PLAYER_INVITATIONS[faction_name] = 1;
		Log_Conclave("  "..faction_name.." is asked to join crusade "..tostring(CURRENT_CRUSADE)..".");
	end
end

function Crusade_Join_MP_Choice(faction_name, dilemma, choice, data)
	if data.crusade ~= tostring(CURRENT_CRUSADE) then
		return;
	end

	local faction = cm:model():world():faction_by_key(faction_name);

	if Answer_Join_Dilemma_Crusades(faction, dilemma, choice) and not Crusade_Join_MP_Click_Path() then
		local leader = faction:faction_leader();

		if not leader:is_null_interface() and leader:has_military_force() and not HasValue(CHARACTERS_ON_CRUSADE, leader:cqi()) then
			Crusade_Pledge_Army(faction_name, leader:cqi());
		end
	end
end

function Crusade_Pledge_Army(faction_name, cqi)
	cm:apply_effect_bundle_to_characters_force(Get_Crusade_Army_Bundle_Pope_College(), cqi, 0, true);

	if Join_Crusade_Crusades(faction_name, true) and FACTION_EXCOMMUNICATED[faction_name] == true then
		Remove_Excommunication_Manual(faction_name);
		Update_Pope_Favour(cm:model():world():faction_by_key(faction_name));
	end

	table.insert(CHARACTERS_ON_CRUSADE, cqi);
	Add_Pope_Favour(faction_name, CRUSADE_ARMY_JOIN_FAVOUR_GAIN, "joined_crusade");
end

function Crusade_Join_MP_Click_Path()
	return MP_Send_Available ~= nil and MP_Send_Available();
end

function Crusade_Join_MP_Click_Allowed(faction_name, character)
	if CRUSADE_ACTIVE ~= true or character == nil or character:is_null_interface() or character:faction():name() ~= faction_name
		or not character:has_military_force() or HasValue(CHARACTERS_ON_CRUSADE, character:cqi()) then
		return false;
	end

	local force = character:military_force();

	if force:upkeep() <= 0 or force:unit_list():num_items() <= 1 then
		return false;
	end

	return faction_name ~= CURRENT_CRUSADE_TARGET_OWNER and character:faction():state_religion() == "att_rel_chr_catholic";
end

function Crusade_Join_MP_Click(sender, data)
	local character = cm:model():character_for_command_queue_index(tonumber(data.character) or -1);

	if data.crusade == tostring(CURRENT_CRUSADE) and FACTION_TURN == sender and Crusade_Join_MP_Click_Allowed(sender, character) then
		Crusade_Pledge_Army(sender, character:cqi());
	end

	if sender == cm:get_local_faction() and LAST_CHARACTER_SELECTED and CharacterSelected_Pope_UI_MP then
		CharacterSelected_Pope_UI_MP(LAST_CHARACTER_SELECTED);
	end
end

function Crusade_Recruit_Units_Left(unit_name, faction_name)
	local cap = CURRENT_CRUSADE_RECRUITABLE_UNITS_CAPS[unit_name];

	if cm:is_multiplayer() == false or cap == nil then
		return cap;
	end

	return cap - ((MP_CRUSADE_RECRUITED[faction_name] or {})[unit_name] or 0);
end

function Crusade_Recruit_MP_Click(sender, data)
	local unit_name = data.unit;
	local character = cm:model():character_for_command_queue_index(tonumber(data.character) or -1);

	if data.crusade == tostring(CURRENT_CRUSADE) and CRUSADE_ACTIVE == true and FACTION_TURN == sender and unit_name
		and HasValue(CURRENT_CRUSADE_RECRUITABLE_UNITS, unit_name) and not character:is_null_interface()
		and character:faction():name() == sender and character:has_military_force()
		and character:faction():state_religion() == "att_rel_chr_catholic" and character:military_force():unit_list():num_items() > 1
		and CHARACTERS_ON_CRUSADE and HasValue(CHARACTERS_ON_CRUSADE, character:cqi())
		and character:has_region() and character:region():majority_religion() == "att_rel_chr_catholic"
		and character:military_force():unit_list():num_items() < 20
		and (Crusade_Recruit_Units_Left(unit_name, sender) or 0) > 0 then
		cm:add_unit_to_force(unit_name, character:military_force():command_queue_index());
		MP_CRUSADE_RECRUITED[sender] = MP_CRUSADE_RECRUITED[sender] or {};
		MP_CRUSADE_RECRUITED[sender][unit_name] = (MP_CRUSADE_RECRUITED[sender][unit_name] or 0) + 1;
	end

	if sender == cm:get_local_faction() then
		cm:add_time_trigger("Crusader_Recruit_MP_Refresh", 0.0);
	end
end

function Save_MP_Crusade_Recruited(context)
	local factions = {};
	local savestring = "";

	for faction_name, _ in pairs(MP_CRUSADE_RECRUITED) do
		table.insert(factions, faction_name);
	end

	table.sort(factions);

	for i = 1, #factions do
		local units = {};

		for unit_name, _ in pairs(MP_CRUSADE_RECRUITED[factions[i]]) do
			table.insert(units, unit_name);
		end

		table.sort(units);

		for j = 1, #units do
			savestring = savestring..factions[i].."|"..units[j].."|"..tostring(MP_CRUSADE_RECRUITED[factions[i]][units[j]])..";";
		end
	end

	cm:save_value("MP_CRUSADE_RECRUITED", savestring, context);
end

function Load_MP_Crusade_Recruited(context)
	MP_CRUSADE_RECRUITED = {};

	for entry in string.gmatch(cm:load_value("MP_CRUSADE_RECRUITED", "", context), "[^;]+") do
		local faction_name, unit_name, count = string.match(entry, "^([^|]+)|([^|]+)|(%d+)$");

		if faction_name then
			MP_CRUSADE_RECRUITED[faction_name] = MP_CRUSADE_RECRUITED[faction_name] or {};
			MP_CRUSADE_RECRUITED[faction_name][unit_name] = tonumber(count);
		end
	end
end

-- Whether the faction holding the target city has won it for the crusade: any Catholic, except - in a crusade against a Catholic realm the
-- Pope has excommunicated (College of Cardinals) - the target's own owner, who holds it from the start.
function Is_Crusade_Winner(faction)
	return faction:state_religion() == "att_rel_chr_catholic" and (CURRENT_CRUSADE_TARGET_CATHOLIC ~= true or faction:name() ~= CURRENT_CRUSADE_TARGET_OWNER);
end

function Is_Fifth_Cairo_Crusade_Crusades()
	return CURRENT_CRUSADE == 5 and CURRENT_CRUSADE_TARGET == "att_reg_aegyptus_oxyrhynchus"
		and CURRENT_CRUSADE_TARGET_CATHOLIC ~= true;
end

-- Keep the Fifth's settlement and optional Jerusalem expedition attached to its own target and wars.
function Is_Fifth_Crusade_Aftermath_Pending_Crusades()
	return (FIFTH_CRUSADE_OUTCOME_FACTION ~= "nil" and FIFTH_CRUSADE_OUTCOME_CHOICE == -1)
		or MISSION_TAKE_JERUSALEM_ACTIVE == true or FIFTH_CRUSADE_TRANSFER_PENDING == true;
end

function Can_Offer_Fifth_Cairo_Settlement_Crusades(faction)
	return Is_Fifth_Cairo_Crusade_Crusades() and faction:is_human()
		and faction:state_religion() == "att_rel_chr_catholic" and FactionIsAlive(faction:name()) == true
		and faction:name() ~= JERUSALEM_KEY and faction:name() ~= PAPAL_STATES_KEY
		and HasValue(CURRENT_CRUSADE_FACTIONS_JOINED, faction:name())
		and cm:model():world():region_manager():region_by_key(CURRENT_CRUSADE_TARGET):owning_faction():name() == faction:name();
end

-- There is a push to make while Jerusalem is held by a realm that isn't Catholic (the crusade's target or anyone else). An empty
-- Jerusalem counts as no push, like a Catholic one.
function Can_Push_On_To_Jerusalem_Crusades()
	local owner = cm:model():world():region_manager():region_by_key(JERUSALEM_REGION_KEY):owning_faction();
	return not owner:is_null_interface() and owner:state_religion() ~= "att_rel_chr_catholic";
end

-- The realms at war with the crusade's target alongside this one make peace with it too (every ending of the Fifth's settlement but the push).
function Make_Peace_With_Allies_Crusades(faction)
	local faction_list = cm:model():world():faction_list();
	local target_owner = cm:model():world():faction_by_key(CURRENT_CRUSADE_TARGET_OWNER);

	for i = 0, faction_list:num_items() - 1 do
		local possible_ally = faction_list:item_at(i);

		if faction:allied_with(possible_ally) == true and possible_ally:at_war_with(target_owner) then
			Make_Peace_Crusades(possible_ally:name());
		end
	end
end

function Complete_Fifth_Jerusalem_Mission_Crusades(faction_name)
	if not MISSION_TAKE_JERUSALEM_ACTIVE or faction_name ~= MISSION_TAKE_JERUSALEM_FACTION then return; end
	local owner = cm:model():world():region_manager():region_by_key(JERUSALEM_REGION_KEY):owning_faction();
	if owner:name() ~= faction_name or owner:state_religion() ~= "att_rel_chr_catholic" then return; end
	MISSION_TAKE_JERUSALEM_ACTIVE = false;
	Make_Peace_Crusades(faction_name);
	cm:override_mission_succeeded_status(faction_name, "mk_mission_crusades_take_jerusalem_dilemma", true);
	Crusade_Transfer_Jerusalem();
	cm:remove_listener("CharacterEntersGarrison_Jerusalem");
	cm:remove_listener("MissionFailed_Jerusalem");
end

-- Turns until the Pope's next crusade: TURNS_BETWEEN_CRUSADES_MIN to _MAX (the College's test build shortens the one after the Fifth,
-- Debug_Crusade_Interval_Pope_College).
function Get_Crusade_Interval_Crusades()
	local max_turns, min_turns = TURNS_BETWEEN_CRUSADES_MAX, TURNS_BETWEEN_CRUSADES_MIN;

	if Debug_Crusade_Interval_Pope_College then
		max_turns, min_turns = Debug_Crusade_Interval_Pope_College(max_turns, min_turns);
	end

	return cm:random_number(max_turns, min_turns);
end

-- The crusade timing for the campaign's turns per year (Pope_Turns_Per_Year, mechanics_pope.lua). Called when the campaign starts or loads,
-- after every script is in.
function Scale_Crusade_Timing()
	local turns_per_year = Pope_Turns_Per_Year();

	TURNS_BETWEEN_CRUSADES_MAX = math.floor((TURNS_BETWEEN_CRUSADES_MAX_2TPY * turns_per_year) / 2);
	TURNS_BETWEEN_CRUSADES_MIN = math.floor((TURNS_BETWEEN_CRUSADES_MIN_2TPY * turns_per_year) / 2);
	CRUSADE_ANCILLARY_CHANCE_PER_TURN = math.max(1, math.floor(((CRUSADE_ANCILLARY_CHANCE_PER_TURN_2TPY * 2) / turns_per_year) + 0.5));
end

-- Keep the historical Fifth on its scripted date. Later crusades retain their random interval.
-- Every scheduled crusade is announced exactly one turn before it begins.
function Get_Scripted_Crusade_Start_Turn_Crusades(number)
	if number == 5 then
		-- Use the campaign calendar directly, including 4TPY and saves with an outdated list.
		return 1 + (FIFTH_CRUSADE_START_YEAR - 1212) * Pope_Turns_Per_Year();
	end
	return SCRIPTED_CRUSADES_LIST[tostring(number)][3];
end

function Schedule_Next_Crusade_Crusades()
	local scripted = SCRIPTED_CRUSADES_LIST[tostring(CURRENT_CRUSADE + 1)];
	CRUSADE_PRELIMINARY_SENT = false;
	if scripted then
		NEXT_CRUSADE_START_TURN = Get_Scripted_Crusade_Start_Turn_Crusades(CURRENT_CRUSADE + 1);
	elseif CURRENT_CRUSADE < MAX_NUM_OF_CRUSADES then
		NEXT_CRUSADE_START_TURN = cm:model():turn_number() + Get_Crusade_Interval_Crusades();
	else
		NEXT_CRUSADE_START_TURN = -1;
	end
	NEXT_CRUSADE_MESSAGE_TURN = NEXT_CRUSADE_START_TURN > 0 and NEXT_CRUSADE_START_TURN - 1 or -1;
end

function Announce_Preliminary_Crusade_Crusades(faction_name)
	local next_crusade = tostring(CURRENT_CRUSADE + 1);
	local scripted = SCRIPTED_CRUSADES_LIST[next_crusade];
	local prefix = "message_event_text_text_mk_event_crusade_preliminary";
	if scripted then
		local owner = cm:model():world():region_manager():region_by_key(scripted[1]):owning_faction();
		if not HasValue(CRUSADE_TARGET_RELIGIONS, owner:state_religion()) then return; end
		prefix = prefix.."_"..next_crusade;
	end
	if cm:is_multiplayer() == true then
		Crusade_Show_Message("message_event_text_text_mk_event_crusade_"..next_crusade.."_title",
			prefix.."_primary", prefix.."_secondary", 706);
		return;
	end
	cm:show_message_event(faction_name, "message_event_text_text_mk_event_crusade_"..next_crusade.."_title",
		prefix.."_primary", prefix.."_secondary", true, 706);
end

function Has_Valid_Random_Target_Crusades()
	for region_name in pairs(CRUSADE_REGIONS) do
		local owner = cm:model():world():region_manager():region_by_key(region_name):owning_faction();
		if HasValue(CRUSADE_TARGET_RELIGIONS, owner:state_religion()) then return true; end
	end
	return false;
end

-- Old saves may contain one entry per AI turn. Preserve order, once per realm.
function Normalize_Crusade_Participants()
	local unique, seen = {}, {};
	for _, key in ipairs(CURRENT_CRUSADE_FACTIONS_JOINED) do
		if type(key) == "string" and key ~= "" and key ~= "nil" and not seen[key] then
			unique[#unique + 1] = key;
			seen[key] = true;
		end
	end
	CURRENT_CRUSADE_FACTIONS_JOINED = unique;
end

function Is_AI_Crusade_Candidate(faction)
	if faction:is_human() or faction:state_religion() ~= "att_rel_chr_catholic" then return false; end
	local faction_name = faction:name();
	if faction_name == CURRENT_CRUSADE_TARGET_OWNER or FactionIsAlive(faction_name) ~= true then return false; end
	-- AI realms cut off from the Church cannot take the cross; joining is not a route to AI absolution.
	if FACTION_EXCOMMUNICATED[faction_name] == true then return false; end
	-- A realm already committed stays on the crusade if it loses territory.
	if HasValue(CURRENT_CRUSADE_FACTIONS_JOINED, faction_name) then return true; end
	local scripted = SCRIPTED_CRUSADES_LIST[tostring(CURRENT_CRUSADE)];
	if scripted then return HasValue(scripted[6], faction_name); end
	return faction_name == JERUSALEM_KEY or faction:region_list():num_items() >= CRUSADE_CANDIDATE_MIN_REGIONS;
end

-- Support armies in the target's original lands, without penalising home armies fighting
-- Catholics or spending the player's finite crusader unit pool.
function Update_AI_Crusade_Armies(faction, clear_only)
	if faction:is_human() and not clear_only then return; end
	local joined = not clear_only and CRUSADE_ACTIVE == true and faction:state_religion() == "att_rel_chr_catholic"
		and FACTION_EXCOMMUNICATED[faction:name()] ~= true and HasValue(CURRENT_CRUSADE_FACTIONS_JOINED, faction:name());
	local forces = faction:military_force_list();
	for i = 0, forces:num_items() - 1 do
		local force = forces:item_at(i);
		local force_cqi = force:command_queue_index();
		cm:remove_effect_bundle_from_force("mk_bundle_army_crusade", force_cqi);
		cm:remove_effect_bundle_from_force(CRUSADE_ARMY_BUNDLE_EXCOMMUNICATED, force_cqi);
		if joined and force:has_general() and not force:is_navy() and force:unit_list():num_items() > 1 then
			local general = force:general_character();
			if not general:is_null_interface() and general:has_region() and HasValue(CURRENT_CRUSADE_TARGET_OWNED_REGIONS, general:region():name()) then
				local bundle = Get_Crusade_Army_Bundle_Pope_College();
				cm:apply_effect_bundle_to_characters_force(bundle, general:cqi(), 0, true);
				Log_Conclave("AI CRUSADE: "..faction:name().." force "..tostring(force_cqi).." general "..tostring(general:cqi())..
					" at "..general:region():name().." receives "..bundle..".");
			end
		end
	end
end

function Join_AI_Crusade_Crusades(faction)
	if CRUSADE_ACTIVE ~= true or not Is_AI_Crusade_Candidate(faction) then return false; end
	local faction_name = faction:name();
	local joined = Join_Crusade_Crusades(faction_name);
	-- Repair an already-registered realm whose old save lost the forced diplomacy.
	if not joined and not faction:at_war_with(cm:model():world():faction_by_key(CURRENT_CRUSADE_TARGET_OWNER)) then
		cm:force_declare_war(faction_name, CURRENT_CRUSADE_TARGET_OWNER);
		cm:force_diplomacy(faction_name, CURRENT_CRUSADE_TARGET_OWNER, "peace", false, false);
		cm:force_diplomacy(CURRENT_CRUSADE_TARGET_OWNER, faction_name, "peace", false, false);
	end
	Update_AI_Crusade_Armies(faction);
	return joined;
end

-- The join dilemma for a crusade on this city: each city of CRUSADE_REGIONS has its own, which names it (CRUSADE_JOIN_DILEMMA.."_"..the region
-- key without att_reg_, written by the College build); any other target gets the plain one.
function Get_Join_Dilemma_Crusades(target_region)
	if CRUSADE_REGIONS[target_region] then
		local target_short = string.gsub(target_region, "att_reg_", "");

		return CRUSADE_JOIN_DILEMMA.."_"..target_short;
	end

	return CRUSADE_JOIN_DILEMMA;
end

-- The short name in a crusade's mission and start message keys: the city's region key without att_reg_ for a city of CRUSADE_REGIONS. Any
-- other target (the capital of an excommunicated realm that holds no crusade city, College of Cardinals, 2026-11-23) uses the general
-- mk_mission_crusades_take_/defense_excommunicated missions and the mk_event_crusade_go_excommunicated message, written by the College build.
CRUSADE_EXCOMMUNICATED_TARGET_SHORT = "excommunicated";

function Get_Target_Short_Crusades(target_region)
	if CRUSADE_REGIONS[target_region] then
		return (string.gsub(target_region, "att_reg_", ""));
	end

	return CRUSADE_EXCOMMUNICATED_TARGET_SHORT;
end

function Is_Join_Dilemma_Crusades(dilemma_key)
	if dilemma_key == CRUSADE_JOIN_DILEMMA then
		return true;
	end

	for region_name in pairs(CRUSADE_REGIONS) do
		if dilemma_key == Get_Join_Dilemma_Crusades(region_name) then
			return true;
		end
	end

	return false;
end

-- Whether this realm is asked to join the crusade that is beginning (Offer_Crusade_To_Players_Crusades): a living Catholic player that is not
-- its target and not on it yet.
function Is_Offered_Crusade_Crusades(faction)
	local faction_name = faction:name();

	return faction:is_human() and faction:state_religion() == "att_rel_chr_catholic" and FactionIsAlive(faction_name) == true
		and faction_name ~= CURRENT_CRUSADE_TARGET_OWNER and not HasValue(CURRENT_CRUSADE_FACTIONS_JOINED, faction_name);
end

-- The crusade's start message goes only to a player who isn't asked to join: its join dilemma names the city (2026-11-12). A target
-- without a dilemma of its own gets the plain one, so there the message still comes first.
function Should_Announce_Crusade_Start_Crusades(faction)
	return Get_Join_Dilemma_Crusades(CURRENT_CRUSADE_TARGET) == CRUSADE_JOIN_DILEMMA or not Is_Offered_Crusade_Crusades(faction);
end

function Add_Crusade_Event_Listeners()
	Scale_Crusade_Timing();

	cm:add_listener(
		"FactionTurnStart_Pope_Crusades",
		"FactionTurnStart",
		true,
		function(context) FactionTurnStart_Pope_Crusades(context) end,
		true
	);
	cm:add_listener(
		"DillemaOrIncidentStarted_Crusades",
		"DillemaOrIncidentStarted",
		true,
		function(context) DillemaOrIncidentStarted_Crusades(context) end,
		true
	);
	cm:add_listener(
		"DilemmaChoiceMadeEvent_Crusades",
		"DilemmaChoiceMadeEvent",
		true,
		function(context) DilemmaChoiceMadeEvent_Crusades(context) end,
		true
	);
	cm:add_listener(
		"FactionReligionConverted_Crusades",
		"FactionReligionConverted",
		true,
		function(context) FactionReligionConverted_Crusades(context) end,
		true
	);
	cm:add_listener(
		"MissionIssued_Crusades",
		"MissionIssued",
		true,
		function(context) MissionIssued_Crusades(context) end,
		true
	);
	cm:add_listener(
		"TimeTrigger_Crusades",
		"TimeTrigger",
		true,
		function(context) TimeTrigger_Crusades(context) end,
		true
	);

	if cm:is_multiplayer() == true then
		local join_dilemmas = Crusade_Join_Dilemma_Keys();

		for i = 1, #join_dilemmas do
			local dilemma = join_dilemmas[i];

			MP_Choice_Register_1212(dilemma, function(faction_name, choice, data) Crusade_Join_MP_Choice(faction_name, dilemma, choice, data) end);
		end

		if MP_Send_Register then
			MP_Send_Register("crusade_join", Crusade_Join_MP_Click);
			MP_Send_Register("crusade_recruit", Crusade_Recruit_MP_Click);
		end
	end

	if cm:is_new_game() then
		Schedule_Next_Crusade_Crusades();
	elseif CRUSADE_ACTIVE == true then
		if CRUSADE_START_PRESENTATION_PENDING and cm:is_multiplayer() == false then
			-- A save made while the movie was open resumes the outstanding invitation once on load.
			cm:add_listener("LoadingScreenDismissed_Crusade_Start", "LoadingScreenDismissed", true,
				function() Complete_Crusade_Start_Crusades() end, false);
		end
		cm:add_listener(
			"CharacterCompletedBattle_Crusades",
			"CharacterCompletedBattle",
			true,
			function(context) CharacterCompletedBattle_Crusades(context) end,
			true
		);
		cm:add_listener(
			"CharacterParticipatedAsSecondaryGeneralInBattle_Crusades",
			"CharacterParticipatedAsSecondaryGeneralInBattle",
			true,
			function(context) CharacterCompletedBattle_Crusades(context) end,
			true
		);
		cm:add_listener(
			"CharacterEntersGarrison_Crusades",
			"CharacterEntersGarrison",
			true,
			function(context) CharacterEntersGarrison_Crusades(context) end,
			true
		);
		cm:add_listener(
			"CharacterTurnStart_Crusades",
			"CharacterTurnStart",
			true,
			function(context) CharacterTurnStart_Crusades(context) end,
			true
		);
		cm:add_listener(
			"MissionFailed_Crusades",
			"MissionFailed",
			true,
			function(context) MissionFailed_Crusades(context) end,
			true
		);
	elseif MISSION_TAKE_JERUSALEM_ACTIVE == true then
		cm:add_listener(
			"CharacterEntersGarrison_Jerusalem",
			"CharacterEntersGarrison",
			true,
			function(context) CharacterEntersGarrison_Jerusalem(context) end,
			true
		);
		cm:add_listener(
			"MissionFailed_Jerusalem",
			"MissionFailed",
			true,
			function(context) MissionFailed_Jerusalem(context) end,
			true
		);
	end
	if FIFTH_CRUSADE_TRANSFER_PENDING and cm:is_multiplayer() == false then
		cm:add_time_trigger("Transfer_Jerusalem_Crusades", 0.5);
	end
end

function FactionTurnStart_Pope_Crusades(context)
	if cm:is_multiplayer() == true then
		Crusade_MP_Pending_Turn_Start(context);
	end

	FactionTurnStart_Crusades_Main(context);

	if cm:is_multiplayer() == true and context:faction():is_human() then
		Crusade_Offer_Join_MP(context:faction());
	end
end

function FactionTurnStart_Crusades_Main(context)
	-- Without the Papacy (the Papal States destroyed) a crusade under way is called off: nothing below would ever end it.
	if PAPAL_FAVOUR_SYSTEM_ACTIVE ~= true and CRUSADE_ACTIVE == true and context:faction():is_human() then
		End_Crusade("aborted");
	end

	if PAPAL_FAVOUR_SYSTEM_ACTIVE == true then
		local faction_name = context:faction():name();

		if (CURRENT_CRUSADE < MAX_NUM_OF_CRUSADES or CRUSADE_ACTIVE == true) then
			if CRUSADE_ACTIVE ~= true and not Is_Fifth_Crusade_Aftermath_Pending_Crusades()
				and context:faction():is_human() and NEXT_CRUSADE_START_TURN > 0 then
				local turn = cm:model():turn_number();
				if not CRUSADE_PRELIMINARY_SENT and turn == NEXT_CRUSADE_START_TURN - 1 then
					if not SCRIPTED_CRUSADES_LIST[tostring(CURRENT_CRUSADE + 1)] and not Has_Valid_Random_Target_Crusades() then
						-- Do not promise a launch until there is a target. Retry preparation next turn.
						NEXT_CRUSADE_START_TURN = turn + 2;
						NEXT_CRUSADE_MESSAGE_TURN = turn + 1;
					else
						CRUSADE_PRELIMINARY_SENT = true;
						NEXT_CRUSADE_MESSAGE_TURN = -1;
						Announce_Preliminary_Crusade_Crusades(faction_name);
					end
				end

				-- A missed warning must never consume the launch turn or postpone the Fifth.
				if turn >= NEXT_CRUSADE_START_TURN then
					NEXT_CRUSADE_MESSAGE_TURN = -1;
					local target = nil;

					if SCRIPTED_CRUSADES_LIST[tostring(CURRENT_CRUSADE + 1)]  then
						target = SCRIPTED_CRUSADES_LIST[tostring(CURRENT_CRUSADE + 1)][1];
					else
						target = GetCrusadeTarget_Crusades();

						if target == nil then
							NEXT_CRUSADE_START_TURN = turn + 2;
							NEXT_CRUSADE_MESSAGE_TURN = turn + 1;
							CRUSADE_PRELIMINARY_SENT = false;
							return;
						elseif not CRUSADE_PRELIMINARY_SENT then
							-- A later crusade loaded after its preparation turn still gets a full turn's notice.
							Announce_Preliminary_Crusade_Crusades(faction_name);
							CRUSADE_PRELIMINARY_SENT = true;
							NEXT_CRUSADE_START_TURN = turn + 1;
							return;
						end
					end

					CURRENT_CRUSADE = CURRENT_CRUSADE + 1;

					local owner = cm:model():world():region_manager():region_by_key(target):owning_faction();
					local owner_religion = owner:state_religion();

					if HasValue(CRUSADE_TARGET_RELIGIONS, owner_religion) then
						Begin_Crusade(target, owner);
					else
						Crusade_Show_Message(
							"message_event_text_text_mk_event_crusade_"..tostring(CURRENT_CRUSADE).."_title",
							"message_event_text_text_mk_event_crusade_aborted_primary",
							"message_event_text_text_mk_event_crusade_aborted_secondary",
							706
						);

						Schedule_Next_Crusade_Crusades();
					end
				end
			end

			if CRUSADE_ACTIVE == true then
				local owner = cm:model():world():faction_by_key(CURRENT_CRUSADE_TARGET_OWNER);
				local true_owner = cm:model():world():region_manager():region_by_key(CURRENT_CRUSADE_TARGET):owning_faction();

				if context:faction():is_human() then
					if Is_Crusade_Winner(true_owner) then
						Crusade_Set_Mission_Status(faction_name, true);
						End_Crusade("won");
					elseif true_owner:state_religion() == "att_rel_chr_orthodox" or true_owner:state_religion() == "att_rel_church_east" then
						End_Crusade("aborted");
					elseif CURRENT_CRUSADE_TARGET_CATHOLIC == true and FACTION_EXCOMMUNICATED[CURRENT_CRUSADE_TARGET_OWNER] ~= true then
						-- The excommunicated realm the crusade was called against has made its peace with the Church.
						End_Crusade("aborted");
					end

					-- On or after the deadline: a turn that missed it (an error earlier in the turn, a load) no longer leaves the crusade running for ever.
					if CRUSADE_ACTIVE == true and cm:model():turn_number() >= NEXT_CRUSADE_START_TURN + CRUSADE_DURATION then
						local target_faction = cm:model():world():faction_by_key(CURRENT_CRUSADE_TARGET_OWNER);
			
						End_Crusade("lost");

						if target_faction:is_human() == false or cm:is_multiplayer() == true then
							Crusade_Set_Mission_Status(faction_name, false);
						end
					end
				else
					if HasValue(CURRENT_CRUSADE_FACTIONS_JOINED, faction_name) and
						(context:faction():state_religion() ~= "att_rel_chr_catholic" or FACTION_EXCOMMUNICATED[faction_name] == true) then
						Remove_Faction_From_Crusade(faction_name);
					end

					Join_AI_Crusade_Crusades(context:faction());
				end
			end
		end

		if MISSION_TAKE_JERUSALEM_ACTIVE then
			if context:faction():is_human() and faction_name == MISSION_TAKE_JERUSALEM_FACTION then
				local region = cm:model():world():region_manager():region_by_key(JERUSALEM_REGION_KEY);
				
				if region:owning_faction():name() == faction_name then
					if context:faction():state_religion() == "att_rel_chr_catholic" then
						Complete_Fifth_Jerusalem_Mission_Crusades(faction_name);
					end
				end
			end
		end
	end
end

function DillemaOrIncidentStarted_Crusades(context)
	if context.string == "mk_dilemma_crusades_owned_target" and Is_Fifth_Cairo_Crusade_Crusades()
		and FIFTH_CRUSADE_OUTCOME_CHOICE == -1 and cm:is_multiplayer() == false then
		CRUSADE_END_EVENT_OPEN = true;
	end
end

function Answer_Join_Dilemma_Crusades(faction, dilemma, choice)
	local faction_name = faction:name();
	local answer = CRUSADE_PLAYER_INVITATIONS[faction_name];

	local matches_target = dilemma == Get_Join_Dilemma_Crusades(CURRENT_CRUSADE_TARGET)
		or (answer == nil and dilemma == CRUSADE_JOIN_DILEMMA);
	if CRUSADE_ACTIVE ~= true or not matches_target
		or (answer ~= nil and answer ~= 1) then
		-- Ignore stale or repeated answers. A missing record allows a dilemma from an older save to finish.
	elseif choice == 0 then
		CRUSADE_PLAYER_INVITATIONS[faction_name] = 2;
		if Join_Crusade_Crusades(faction_name) then
			if FACTION_EXCOMMUNICATED[faction_name] == true then
				Remove_Excommunication_Manual(faction_name);
			end

			Add_Pope_Favour(faction_name, CRUSADE_JOIN_FAVOUR_GAIN, "joined_crusade");
			Update_Pope_Favour(faction);
			return true;
		end
	elseif choice == 1 and Is_Offered_Crusade_Crusades(faction) then
		CRUSADE_PLAYER_INVITATIONS[faction_name] = 3;
		Log_Conclave("  "..faction_name.." refuses to join crusade "..tostring(CURRENT_CRUSADE)..".");
		Subtract_Pope_Favour(faction_name, CRUSADE_REFUSAL_FAVOUR_LOSS, "refused_crusade");
	end

	return false;
end

function DilemmaChoiceMadeEvent_Crusades(context)
	if Is_Join_Dilemma_Crusades(context:dilemma()) then
		if cm:is_multiplayer() == false then
			Answer_Join_Dilemma_Crusades(context:faction(), context:dilemma(), context:choice());
		end
	elseif context:dilemma() == "mk_dilemma_crusades_owned_target" then
		local faction_name = context:faction():name();
		local choice = context:choice();
		-- Two choices since 2026-11-23: 0 sells Cairo to the Kingdom of Jerusalem (the dilemma's TREASURY payload pays the 20,000
		-- gold), 1 pushes on to Jerusalem. A dilemma left open in an older save had four: its push (2) and give-only-the-target (3) are
		-- read as the new ones; its comply (0) now gives up Cairo only, and its refuse (1) becomes the push.
		if choice == 2 then
			choice = 1;
		elseif choice == 3 then
			choice = 0;
		end
		if CRUSADE_ACTIVE or not Can_Offer_Fifth_Cairo_Settlement_Crusades(context:faction())
			or FIFTH_CRUSADE_OUTCOME_CHOICE ~= -1
			or (FIFTH_CRUSADE_OUTCOME_FACTION ~= "nil" and FIFTH_CRUSADE_OUTCOME_FACTION ~= faction_name)
			or choice < 0 or choice > 1 then return; end
		-- A missing realm allows an unanswered Fifth settlement from an older save to finish.
		FIFTH_CRUSADE_OUTCOME_FACTION = faction_name;
		FIFTH_CRUSADE_OUTCOME_CHOICE = choice;
		CRUSADE_END_EVENT_OPEN = false;

		if choice == 0 then
			-- Cairo goes to the Kingdom of Jerusalem for 20,000 gold; the realm keeps any other conquests, and the Crusade's wars end.
			Make_Peace_Crusades(faction_name);
			Make_Peace_With_Allies_Crusades(context:faction());
			Transfer_Region_To_Faction(CURRENT_CRUSADE_TARGET, JERUSALEM_KEY);
		elseif not Can_Push_On_To_Jerusalem_Crusades() then
			-- Push on to Jerusalem, but Jerusalem is already in Christian hands (2026-11-13): it ends like a finished push. The realm
			-- keeps its conquests without losing favour, and the Crusade's wars end. (This used to return here and leave the Fifth's
			-- settlement pending for good, which blocked every later crusade.)
			Make_Peace_Crusades(faction_name);
			Make_Peace_With_Allies_Crusades(context:faction());
			cm:show_message_event(
				faction_name,
				"message_event_text_text_mk_event_crusade_"..tostring(CURRENT_CRUSADE).."_title",
				"message_event_text_text_mk_event_crusade_jerusalem_christian_primary",
				"message_event_text_text_mk_event_crusade_jerusalem_christian_secondary",
				true,
				731
			);
		else
			-- Choice made to push on to Jerusalem!
			MISSION_TAKE_JERUSALEM_ACTIVE = true;
			MISSION_TAKE_JERUSALEM_FACTION = faction_name;
			cm:trigger_mission(faction_name, "mk_mission_crusades_take_jerusalem_dilemma");

			cm:add_listener(
				"CharacterEntersGarrison_Jerusalem",
				"CharacterEntersGarrison",
				true,
				function(context) CharacterEntersGarrison_Jerusalem(context) end,
				true
			);
			cm:add_listener(
				"MissionFailed_Jerusalem",
				"MissionFailed",
				true,
				function(context) MissionFailed_Jerusalem(context) end,
				true
			);
		end
	end
end

function Allied_With_Crusade_Target_Crusades(faction)
	if faction.allied_with == nil then
		return false;
	end

	return faction:allied_with(cm:model():world():faction_by_key(CURRENT_CRUSADE_TARGET_OWNER)) == true;
end

function CharacterCompletedBattle_Crusades(context)
	local character = context:character();
	local character_faction_name = context:character():faction():name();
	local character_force_cqi = -1;
			
	if character:has_military_force() then
		character_force_cqi = character:military_force():command_queue_index();
	end
		
	if character_force_cqi == -1 then
		return;
	end
		
	local pending_battle = cm:model():pending_battle();
	local attacker_result = nil;
	local defender_result = nil;
		
	if pending_battle:has_attacker() then
		attacker_result = pending_battle:attacker_battle_result();
	else
		return;
	end

	if pending_battle:has_defender() then
		defender_result = pending_battle:defender_battle_result();
	else
		return;
	end

	if HasValue(CURRENT_CRUSADE_FACTIONS_JOINED, character_faction_name) then
		if pending_battle:attacker():faction():name() == character_faction_name then
			if pending_battle:defender():faction():name() ~= CURRENT_CRUSADE_TARGET_OWNER and Allied_With_Crusade_Target_Crusades(pending_battle:defender():faction()) ~= true then
				return;
			end
		elseif pending_battle:defender():faction():name() == character_faction_name then
			if pending_battle:attacker():faction():name() ~= CURRENT_CRUSADE_TARGET_OWNER and Allied_With_Crusade_Target_Crusades(pending_battle:attacker():faction()) ~= true then
				return;
			end
		end
	elseif character_faction_name == CURRENT_CRUSADE_TARGET_OWNER or Allied_With_Crusade_Target_Crusades(character:faction()) then
		if pending_battle:attacker():faction():name() == character_faction_name then
			if not HasValue(CURRENT_CRUSADE_FACTIONS_JOINED, pending_battle:defender():faction():name()) then
				return;
			end
		elseif pending_battle:defender():faction():name() == character_faction_name then
			if not HasValue(CURRENT_CRUSADE_FACTIONS_JOINED, pending_battle:attacker():faction():name()) then
				return;
			end
		end
	else
		return;
	end

	if attacker_result == "close_defeat" and defender_result == "close_defeat" then
		-- They've both had a close defeat, probably a retreat!
		return;
	elseif pending_battle:attacker():won_battle() then
		if character:faction():name() == pending_battle:attacker():faction():name() then
			Check_Trait_Crusade_Battle_Victory(character);
		end
	elseif pending_battle:defender():won_battle() then
		if character:faction():name() == pending_battle:defender():faction():name() then
			Check_Trait_Crusade_Battle_Victory(character);
		end
	end
end

function Check_Trait_Crusade_Battle_Victory(character)
	local character_cqi = character:cqi();
	local character_faction_name = character:faction():name();

	if HasValue(CURRENT_CRUSADE_FACTIONS_JOINED, character_faction_name) then
		if NICKNAMES then
			Add_Character_Nickname(character_cqi, "the_crusader", false);
		end

		if character:is_faction_leader() and character:trait_level("mk_trait_crusades_crusader_king") < 3 then
			cm:force_add_trait("character_cqi:"..character_cqi, "mk_trait_crusades_crusader_king", true);

			if IRONMAN_ENABLED then
				if character:faction():is_human() then
					Unlock_Achievement("achievement_crusader_king");
				end
			end
		elseif character:is_faction_leader() == false and character:trait_level("mk_trait_crusades_crusader") < 3 then
			cm:force_add_trait("character_cqi:"..character_cqi, "mk_trait_crusades_crusader", true);
		end
	else
		if character:trait_level("mk_trait_crusades_mujahid") < 3 then
			cm:force_add_trait("character_cqi:"..character_cqi, "mk_trait_crusades_mujahid", true);
		end
	end
end

function CharacterTurnStart_Crusades(context)
	if context:character():has_region() then
		if HasValue(CURRENT_CRUSADE_TARGET_OWNED_REGIONS, context:character():region():name()) then
			if HasValue(CURRENT_CRUSADE_FACTIONS_JOINED, context:character():faction():name()) then
				if cm:random_number(100) <= CRUSADE_ANCILLARY_CHANCE_PER_TURN then
					local ancillary = CRUSADE_ANCILLARIES[cm:random_number(#CRUSADE_ANCILLARIES)];

					if context:character():has_ancillary(ancillary) == false then
						cm:force_add_ancillary("character_cqi:"..context:character():cqi(), ancillary);
					end
				end
			end
		end
	end
end

function CharacterEntersGarrison_Crusades(context)
	if context:character():has_region() and context:character():region():name() == CURRENT_CRUSADE_TARGET then
		if Is_Crusade_Winner(context:character():faction()) then
			Crusade_Set_Mission_Status(context:character():faction():name(), true);
			End_Crusade("won");
		elseif context:character():faction():state_religion() == "att_rel_chr_orthodox" or context:character():faction():state_religion() == "att_rel_church_east" then
			End_Crusade("aborted");
		end
	end
end

function CharacterEntersGarrison_Jerusalem(context)
	if MISSION_TAKE_JERUSALEM_ACTIVE and context:character():has_region() and context:character():region():name() == JERUSALEM_REGION_KEY then
		Complete_Fifth_Jerusalem_Mission_Crusades(context:character():faction():name());
	end
end

function FactionReligionConverted_Crusades(context)
	local faction_name = context:faction():name();
	local state_religion = context:faction():state_religion();

	if CRUSADE_ACTIVE then
		if HasValue(CURRENT_CRUSADE_FACTIONS_JOINED, faction_name) and state_religion ~= "att_rel_chr_catholic" then
			Remove_Faction_From_Crusade(faction_name);
		elseif faction_name == CURRENT_CRUSADE_TARGET_OWNER and state_religion == "att_rel_chr_catholic" and CURRENT_CRUSADE_TARGET_CATHOLIC ~= true then
			-- Conversion fulfils a crusade against a non-Catholic realm. A Catholic target's
			-- religion was already Catholic when called, so it must still be conquered or reconciled.
			-- The take-city objective may not detect a change of faith without a change of owner.
			local factions = cm:model():world():faction_list();
			for i = 0, factions:num_items() - 1 do
				local participant = factions:item_at(i);
				if participant:is_human() and HasValue(CURRENT_CRUSADE_FACTIONS_JOINED, participant:name()) then
					cm:override_mission_succeeded_status(participant:name(), CURRENT_CRUSADE_MISSION_KEY, true);
				end
			end
			End_Crusade("won");
		end
	elseif MISSION_TAKE_JERUSALEM_ACTIVE then
		if faction_name == MISSION_TAKE_JERUSALEM_FACTION and state_religion ~= "att_rel_chr_catholic" then
			MISSION_TAKE_JERUSALEM_ACTIVE = false;
			Make_Peace_Crusades(faction_name);
			cm:cancel_custom_mission(faction_name, "mk_mission_crusades_take_jerusalem_dilemma");
			cm:remove_listener("CharacterEntersGarrison_Jerusalem");
			cm:remove_listener("MissionFailed_Jerusalem");
		end
	end
end

function MissionIssued_Crusades(context)
	local mission_name = context:mission():mission_record_key();

	-- Catch if a crusade mission is somehow issued after a Crusade has ended.
	if not CRUSADE_ACTIVE and mission_name == CURRENT_CRUSADE_MISSION_KEY then
		local faction_name = context:faction():name();
		
		cm:cancel_custom_mission(faction_name, mission_name);
	end
end


function MissionFailed_Crusades(context)
	local faction_name = context:faction():name();
	local mission_name = context:mission():mission_record_key();

	if mission_name == CURRENT_CRUSADE_MISSION_KEY and CRUSADE_ACTIVE == true then
		End_Crusade("lost");

		if cm:is_multiplayer() == true then
			Crusade_Set_Mission_Status(faction_name, false, faction_name);
		end
	end
end

function MissionFailed_Jerusalem(context)
	local faction_name = context:faction():name();
	local mission_name = context:mission():mission_record_key();

	if mission_name == "mk_mission_crusades_take_jerusalem_dilemma" and MISSION_TAKE_JERUSALEM_ACTIVE
		and faction_name == MISSION_TAKE_JERUSALEM_FACTION then
		MISSION_TAKE_JERUSALEM_ACTIVE = false;
		Make_Peace_Crusades(faction_name);
		cm:remove_listener("CharacterEntersGarrison_Jerusalem");
		cm:remove_listener("MissionFailed_Jerusalem");

		if context:faction():state_religion() == "att_rel_chr_catholic" then
			Subtract_Pope_Favour(faction_name, 8, "mission_fail_take_jerusalem_dilemma");
		end
	end
end

-- requester: the realm that asked the Pope for this crusade (College of Cardinals), on it from the start; nil for the Pope's own crusades.
function Begin_Crusade(target, owner, requester)
	CRUSADE_ACTIVE = true;
	NEXT_CRUSADE_START_TURN = cm:model():turn_number();
	NEXT_CRUSADE_MESSAGE_TURN = -1;
	CRUSADE_START_PRESENTATION_PENDING = true;
	CRUSADE_START_REQUESTER = requester or "nil";
	CRUSADE_PLAYER_INVITATIONS = {};
	CURRENT_CRUSADE_FACTIONS_JOINED = {};
	CURRENT_CRUSADE_TARGET = target;
	CURRENT_CRUSADE_TARGET_OWNER = owner:name();
	CURRENT_CRUSADE_TARGET_CATHOLIC = (owner:state_religion() == "att_rel_chr_catholic");
	CURRENT_CRUSADE_TARGET_OWNED_REGIONS = {};
	CURRENT_CRUSADE_TARGET_PREEXISTING_ENEMIES = {};
	CURRENT_CRUSADE_RECRUITABLE_UNITS = {};
	CURRENT_CRUSADE_RECRUITABLE_UNITS_CAPS = {};
	CHARACTERS_ON_CRUSADE = {};
	MP_CRUSADE_RECRUITED = {};
	CURRENT_CRUSADE_DEFENSE_MISSION_KEY = "nil";

	local faction_list = cm:model():world():faction_list();
	local region_list = owner:region_list();
	local era = "early";
	local target_short = Get_Target_Short_Crusades(target);

	-- Save a list of factions who are at war with the crusade target for when the crusade ends so that automatic peace isn't inadvertently made.
	for i = 0, faction_list:num_items() - 1 do
		local faction = faction_list:item_at(i);

		if faction:at_war_with(owner) then
			table.insert(CURRENT_CRUSADE_TARGET_PREEXISTING_ENEMIES, faction:name());
		end
	end

	-- Every region it holds: region lists start at 0 (from 1, its first region - sometimes Jerusalem - was left out of the hand-over).
	for i = 0, region_list:num_items() - 1 do
		local region = region_list:item_at(i);
			
		table.insert(CURRENT_CRUSADE_TARGET_OWNED_REGIONS, region:name());
	end

	for i = 1, #CRUSADE_RECRUITABLE_UNITS[era] do
		local unit_name = CRUSADE_RECRUITABLE_UNITS[era][i];

		table.insert(CURRENT_CRUSADE_RECRUITABLE_UNITS, unit_name);
		CURRENT_CRUSADE_RECRUITABLE_UNITS_CAPS[unit_name] = CRUSADE_RECRUITABLE_UNITS_CAPS[era][unit_name];
	end

	if cm:is_multiplayer() == false then
		PopulateCrusaderRecruitmentPanel();
	end

	cm:apply_effect_bundle("mk_bundle_crusade_target", CURRENT_CRUSADE_TARGET_OWNER, 0);

	local humans = Crusade_Human_Factions();

	for i = 1, #humans do
		cm:make_region_seen_in_shroud(humans[i], CURRENT_CRUSADE_TARGET);
	end

	cm:add_listener(
		"CharacterCompletedBattle_Crusades",
		"CharacterCompletedBattle",
		true,
		function(context) CharacterCompletedBattle_Crusades(context) end,
		true
	);
	cm:add_listener(
		"CharacterParticipatedAsSecondaryGeneralInBattle_Crusades",
		"CharacterParticipatedAsSecondaryGeneralInBattle",
		true,
		function(context) CharacterCompletedBattle_Crusades(context) end,
		true
	);
	cm:add_listener(
		"CharacterEntersGarrison_Crusades",
		"CharacterEntersGarrison",
		true,
		function(context) CharacterEntersGarrison_Crusades(context) end,
		true
	);
	cm:add_listener(
		"CharacterTurnStart_Crusades",
		"CharacterTurnStart",
		true,
		function(context) CharacterTurnStart_Crusades(context) end,
		true
	);
	cm:add_listener(
		"MissionFailed_Crusades",
		"MissionFailed",
		true,
		function(context) MissionFailed_Crusades(context) end,
		true
	);

	-- The defenders are an Ayyubid army: only at a crusade city, not at the capital of an excommunicated realm that holds none.
	if owner:is_human() == false and CRUSADE_REGIONS[target] then
		local force = CRUSADE_DEFENSE_UNIT_LIST;

		if SpawnValidSettlement(target) == true then
			CreateDefensiveArmy_Crusades(target, force);
		end

		for i = 1, #CRUSADE_REGIONS_IN_MIDDLE_EAST do
			local region_name = CRUSADE_REGIONS_IN_MIDDLE_EAST[i];

			if region_name ~= CURRENT_CRUSADE_TARGET then
				if cm:model():world():region_manager():region_by_key(region_name):owning_faction() == owner then
					if SpawnValidSettlement(region_name) == true then
						CreateDefensiveArmy_Crusades(region_name, force);
					end
				end
			end
		end
	end

	if cm:is_multiplayer() == true then
		CURRENT_CRUSADE_MISSION_KEY = Crusade_Mission_Key(false);

		if owner:is_human() then
			CURRENT_CRUSADE_DEFENSE_MISSION_KEY = Crusade_Mission_Key(true);
		end
	else
		CURRENT_CRUSADE_MISSION_KEY = Crusade_Mission_Key(CURRENT_CRUSADE_TARGET_OWNER == cm:get_local_faction());
	end

	if CRUSADE_INTRO_CUTSCENE_PLAYED == false then
		CRUSADE_INTRO_CUTSCENE_PLAYED = true;
		if cm:is_multiplayer() == false then
			cm:add_listener("PanelClosedCampaign_Crusade_Start", "PanelClosedCampaign",
				function(context) return context.string == "event_movie_panel"; end,
				function() Complete_Crusade_Start_Crusades() end, false);
		end
		Cutscene_Play("mk1212_crusades_intro");
		if cm:is_multiplayer() == true then
			Complete_Crusade_Start_Crusades();
		end
	else
		Complete_Crusade_Start_Crusades();
	end
end

-- Present the launch once, after the intro panel closes. Later crusades have no repeated intro movie.
function Complete_Crusade_Start_Crusades()
	if not CRUSADE_START_PRESENTATION_PENDING or not CRUSADE_ACTIVE then return; end
	CRUSADE_START_PRESENTATION_PENDING = false;
	cm:remove_listener("PanelClosedCampaign_Crusade_Start");
	cm:remove_listener("LoadingScreenDismissed_Crusade_Start");
	local requester = CRUSADE_START_REQUESTER;
	CRUSADE_START_REQUESTER = "nil";
	if cm:is_multiplayer() == true then
		Complete_Crusade_Start_Crusades_MP(requester);
		return;
	end
	local local_faction = cm:model():world():faction_by_key(cm:get_local_faction());
	if Should_Announce_Crusade_Start_Crusades(local_faction) or requester == cm:get_local_faction() then
		local primary = "message_event_text_text_mk_event_crusade_go_";
		if SCRIPTED_CRUSADES_LIST[tostring(CURRENT_CRUSADE)] then
			primary = primary.."crusade_"..tostring(CURRENT_CRUSADE);
		else
			primary = primary..Get_Target_Short_Crusades(CURRENT_CRUSADE_TARGET);
		end
		cm:show_message_event(cm:get_local_faction(), "message_event_text_text_mk_event_crusade_"..tostring(CURRENT_CRUSADE).."_title",
			primary.."_primary", primary.."_secondary", true, 729);
	end
	if CURRENT_CRUSADE_TARGET_OWNER == cm:get_local_faction() then
		cm:trigger_mission(CURRENT_CRUSADE_TARGET_OWNER, CURRENT_CRUSADE_MISSION_KEY);
	end
	if requester ~= "nil" then Join_Crusade_Crusades(requester, true); end
	Offer_Crusade_To_Players_Crusades();
end

function Complete_Crusade_Start_Crusades_MP(requester)
	local humans = Crusade_Human_Factions();
	local primary = "message_event_text_text_mk_event_crusade_go_";

	if SCRIPTED_CRUSADES_LIST[tostring(CURRENT_CRUSADE)] then
		primary = primary.."crusade_"..tostring(CURRENT_CRUSADE);
	else
		primary = primary..Get_Target_Short_Crusades(CURRENT_CRUSADE_TARGET);
	end

	for i = 1, #humans do
		if Should_Announce_Crusade_Start_Crusades(cm:model():world():faction_by_key(humans[i])) or requester == humans[i] then
			cm:show_message_event(humans[i], "message_event_text_text_mk_event_crusade_"..tostring(CURRENT_CRUSADE).."_title",
				primary.."_primary", primary.."_secondary", true, 729);
		end
	end

	if CURRENT_CRUSADE_DEFENSE_MISSION_KEY ~= "nil" then
		cm:trigger_mission(CURRENT_CRUSADE_TARGET_OWNER, CURRENT_CRUSADE_DEFENSE_MISSION_KEY);
	end

	if requester ~= "nil" then Join_Crusade_Crusades(requester, true); end
	Offer_Crusade_To_Players_Crusades();
end

-- A realm joins the crusade (the realm that asked for it, a player who accepted the join dilemma or pressed an army's crusade button, or an
-- AI realm): at war with the target and no peace with it until the crusade ends, and a player gets the crusade mission. With announce a
-- player also gets the joined message: after the button or its own request, not after the dilemma, which said it already (
-- 2026-11-12). Its armies still join one by one for the crusader army bundle (button_join_crusade, mechanics_pope_ui.lua). Returns false
-- if it had joined already or can't join.
function Join_Crusade_Crusades(faction_name, announce)
	local faction = cm:model():world():faction_by_key(faction_name);
	if CRUSADE_ACTIVE ~= true or faction_name == CURRENT_CRUSADE_TARGET_OWNER
		or faction:state_religion() ~= "att_rel_chr_catholic" or FactionIsAlive(faction_name) ~= true then
		return false;
	end

	if HasValue(CURRENT_CRUSADE_FACTIONS_JOINED, faction_name) then
		return false;
	end

	table.insert(CURRENT_CRUSADE_FACTIONS_JOINED, faction_name);

	if faction:at_war_with(cm:model():world():faction_by_key(CURRENT_CRUSADE_TARGET_OWNER)) == false then
		cm:force_declare_war(faction_name, CURRENT_CRUSADE_TARGET_OWNER);
	end

	cm:force_diplomacy(faction_name, CURRENT_CRUSADE_TARGET_OWNER, "peace", false, false);
	cm:force_diplomacy(CURRENT_CRUSADE_TARGET_OWNER, faction_name, "peace", false, false);

	if faction:is_human() then
		cm:trigger_mission(faction_name, CURRENT_CRUSADE_MISSION_KEY);

		if announce == true then
			cm:show_message_event(
				faction_name,
				"message_event_text_text_mk_event_crusade_"..tostring(CURRENT_CRUSADE).."_title",
				"message_event_text_text_mk_event_crusade_joined_primary",
				"message_event_text_text_mk_event_crusade_joined_secondary",
				true,
				706
			);
		end
	end

	Log_Conclave("  "..faction_name.." joins crusade "..tostring(CURRENT_CRUSADE).." (mission "..tostring(CURRENT_CRUSADE_MISSION_KEY)..").");
	return true;
end

-- Every Catholic player is asked to join the crusade that has begun (its city's join dilemma, Get_Join_Dilemma_Crusades), except its target and
-- a realm already on it (the one that asked for it). Sicily too: its own story dilemma for this is gone (story_sicily.lua, 2026-11-04).
function Offer_Crusade_To_Players_Crusades()
	local faction_list = cm:model():world():faction_list();
	local dilemma = Get_Join_Dilemma_Crusades(CURRENT_CRUSADE_TARGET);

	if cm:is_multiplayer() == true then
		for i = 0, faction_list:num_items() - 1 do
			if faction_list:item_at(i):is_human() then
				Crusade_Offer_Join_MP(faction_list:item_at(i));
			end
		end

		return;
	end

	for i = 0, faction_list:num_items() - 1 do
		local current_faction = faction_list:item_at(i);
		local faction_name = current_faction:name();

		if Is_Offered_Crusade_Crusades(current_faction) and CRUSADE_PLAYER_INVITATIONS[faction_name] == nil then
			CRUSADE_PLAYER_INVITATIONS[faction_name] = 1;
			cm:trigger_dilemma(faction_name, dilemma);
			Log_Conclave("  "..faction_name.." is asked to join crusade "..tostring(CURRENT_CRUSADE)..".");
		end
	end
end

-- Ends the crusade. Its listeners go first, and it is over at the end whatever happens: if its messages, rewards and clean-up
-- (End_Crusade_Effects) fail, the error is logged and the next crusade is still scheduled, so a crusade can't stay under way for ever.
function End_Crusade(reason)
	if CRUSADE_ACTIVE ~= true then return; end
	-- Mark it over before rewards and mission callbacks can re-enter this function.
	CRUSADE_ACTIVE = false;
	cm:remove_listener("CharacterCompletedBattle_Crusades");
	cm:remove_listener("CharacterParticipatedAsSecondaryGeneralInBattle_Crusades");
	cm:remove_listener("CharacterEntersGarrison_Crusades");
	cm:remove_listener("CharacterTurnStart_Crusades");
	cm:remove_listener("MissionFailed_Crusades");

	local ok, err = pcall(End_Crusade_Effects, reason);

	if not ok then
		Log_Conclave("CRUSADE ERROR (ending crusade "..tostring(CURRENT_CRUSADE)..", "..tostring(reason).."): "..tostring(err));
	end

	Schedule_Next_Crusade_Crusades();
	CRUSADE_START_PRESENTATION_PENDING = false;
	cm:remove_listener("PanelClosedCampaign_Crusade_Start");
	cm:remove_listener("LoadingScreenDismissed_Crusade_Start");

	LAST_CRUSADE_END_TURN = cm:model():turn_number();
	CHARACTERS_ON_CRUSADE = {};
end

-- The messages, rewards and clean-up of the crusade's end.
function End_Crusade_Effects(reason)
	local target_short = Get_Target_Short_Crusades(CURRENT_CRUSADE_TARGET);

	if CURRENT_CRUSADE_TARGET_CATHOLIC == true then
		-- A crusade the Pope called against an excommunicated Catholic realm (College of Cardinals): the usual texts speak of infidels.
		local secondary = reason.."_excommunicated";
		local images = {won = 731, lost = 730, aborted = 706};

		if reason == "aborted" and FACTION_EXCOMMUNICATED[CURRENT_CRUSADE_TARGET_OWNER] ~= true and PAPAL_FAVOUR_SYSTEM_ACTIVE == true then
			secondary = "aborted_reconciled";
		elseif reason == "aborted" then
			secondary = "aborted";
		end

		Crusade_Show_Message(
			"message_event_text_text_mk_event_crusade_"..tostring(CURRENT_CRUSADE).."_title",
			"message_event_text_text_mk_event_crusade_"..reason.."_primary",
			"message_event_text_text_mk_event_crusade_"..secondary.."_secondary",
			images[reason] or 706
		);
	elseif reason == "won" and cm:model():world():region_manager():region_by_key(JERUSALEM_REGION_KEY):owning_faction():state_religion() == "att_rel_chr_catholic" then
		if CURRENT_CRUSADE_TARGET == JERUSALEM_REGION_KEY then
			-- Jerusalem was the target of the crusade and was taken.
			Crusade_Show_Message(
				"message_event_text_text_mk_event_crusade_"..tostring(CURRENT_CRUSADE).."_title", 
				"message_event_text_text_mk_event_crusade_won_primary", 
				"message_event_text_text_mk_event_crusade_won_jerusalem_target_secondary", 
				731
			);
		elseif HasValue(CURRENT_CRUSADE_TARGET_OWNED_REGIONS, JERUSALEM_REGION_KEY) then
			-- Jerusalem was taken during the crusade despite not being a target.
			Crusade_Show_Message(
				"message_event_text_text_mk_event_crusade_"..tostring(CURRENT_CRUSADE).."_title", 
				"message_event_text_text_mk_event_crusade_won_primary", 
				"message_event_text_text_mk_event_crusade_won_jerusalem_taken_secondary", 
				731
			);
		else
			-- Jerusalem is owned already or was taken outside of the crusade. 
			Crusade_Show_Message(
				"message_event_text_text_mk_event_crusade_"..tostring(CURRENT_CRUSADE).."_title", 
				"message_event_text_text_mk_event_crusade_won_primary", 
				"message_event_text_text_mk_event_crusade_won_jerusalem_secondary", 
				731
			);
		end
	else
		local image = 706;

		if reason == "lost" then
			image = 730;
		end

		Crusade_Show_Message(
			"message_event_text_text_mk_event_crusade_"..tostring(CURRENT_CRUSADE).."_title", 
			"message_event_text_text_mk_event_crusade_"..reason.."_primary", 
			"message_event_text_text_mk_event_crusade_"..reason.."_secondary", 
			image
		);
	end

	if cm:model():world():faction_by_key(CURRENT_CRUSADE_TARGET_OWNER):is_human() == false then
		if cm:is_multiplayer() == true then
			CRUSADE_DEFENSIVE_PURGE_PENDING = true;
		else
			Purge_Crusade_Defensive_Armies();
		end
	else
		local defense_mission_key = "mk_mission_crusades_defense_"..target_short;

		if cm:is_multiplayer() == true then
			defense_mission_key = CURRENT_CRUSADE_DEFENSE_MISSION_KEY;
		end

		if reason == "lost" then
			cm:override_mission_succeeded_status(CURRENT_CRUSADE_TARGET_OWNER, defense_mission_key, true);
		else
			cm:override_mission_succeeded_status(CURRENT_CRUSADE_TARGET_OWNER, defense_mission_key, false);
		end
	end
 
	Remove_Crusade_Effects();

	local faction_list = cm:model():world():faction_list();
	local owner = cm:model():world():region_manager():region_by_key(CURRENT_CRUSADE_TARGET):owning_faction();
	-- An old save can end the crusade before an excommunicated AI gets its next turn.
	-- Release its participation now, before any victory rewards or failure penalties.
	for i = 0, faction_list:num_items() - 1 do
		local faction = faction_list:item_at(i);
		if not faction:is_human() and FACTION_EXCOMMUNICATED[faction:name()] == true
			and HasValue(CURRENT_CRUSADE_FACTIONS_JOINED, faction:name()) then
			Remove_Faction_From_Crusade(faction:name());
		end
	end

	-- All non-human Catholic factions will give their conquered regions to the Kingdom of Jerusalem if the target of the crusade was in the Levant.
	-- A target that converted has not lost its own remaining lands to the crusaders.
	-- Not in a crusade against an excommunicated Catholic realm (College of Cardinals): the target keeps its own lands, and may be Jerusalem itself.
	if HasValue(CRUSADE_REGIONS_IN_MIDDLE_EAST, CURRENT_CRUSADE_TARGET) and CURRENT_CRUSADE_TARGET_CATHOLIC ~= true then
		for i = 1, #CURRENT_CRUSADE_TARGET_OWNED_REGIONS do
			local region = cm:model():world():region_manager():region_by_key(CURRENT_CRUSADE_TARGET_OWNED_REGIONS[i]);
			
			if region:owning_faction():state_religion() == "att_rel_chr_catholic" and region:owning_faction():is_human() == false
				and region:owning_faction():name() ~= CURRENT_CRUSADE_TARGET_OWNER then
				if region:owning_faction():name() ~= JERUSALEM_KEY and region:owning_faction():name() ~= POPE_CONTROLLING_FACTION then
					Transfer_Region_To_Faction(CURRENT_CRUSADE_TARGET_OWNED_REGIONS[i], JERUSALEM_KEY);
				end
			end
		end
	end

	for i = 0, faction_list:num_items() - 1 do
		local possible_christian_faction = faction_list:item_at(i);
		local possible_christian_faction_name = possible_christian_faction:name();
			
		if HasValue(CURRENT_CRUSADE_FACTIONS_JOINED, possible_christian_faction_name) then
			if reason == "lost" then
				if possible_christian_faction:is_human() then
					Subtract_Pope_Favour(possible_christian_faction_name, CRUSADE_FAILURE_FAVOUR_LOSS, "crusade_failure");
				end
				cm:apply_effect_bundle("mk_bundle_crusade_failure", possible_christian_faction_name, 10);
				Make_Peace_Crusades(possible_christian_faction_name);
			elseif reason == "aborted" then
				if possible_christian_faction:is_human() then
					cm:cancel_custom_mission(possible_christian_faction_name, CURRENT_CRUSADE_MISSION_KEY);
				end

				Make_Peace_Crusades(possible_christian_faction_name);
			elseif reason == "won" then
				cm:apply_effect_bundle("mk_bundle_crusade_victory", possible_christian_faction_name, 10);
				Add_Pope_Favour(possible_christian_faction_name, 10, "crusade_victory");

				-- Cairo's settlement belongs to the historical Fifth only. Papal backing does not waive this decision.
				if Can_Offer_Fifth_Cairo_Settlement_Crusades(possible_christian_faction) then
					FIFTH_CRUSADE_OUTCOME_FACTION = possible_christian_faction_name;
					FIFTH_CRUSADE_OUTCOME_CHOICE = -1;
					Crusade_Issue_Owned_Target_Dilemma(possible_christian_faction_name);
				else		
					Make_Peace_Crusades(possible_christian_faction_name);
				end
			end

			for j = 0, faction_list:num_items() - 1 do
				local possible_ally = faction_list:item_at(j);
				local possible_ally_name = possible_ally:name();
					
				if possible_christian_faction:allied_with(possible_ally) == true then
					if HasValue(CURRENT_CRUSADE_FACTIONS_JOINED, possible_ally_name) ~= true and possible_ally ~= owner and possible_ally:at_war_with(cm:model():world():faction_by_key(CURRENT_CRUSADE_TARGET_OWNER)) then
						Make_Peace_Crusades(possible_ally_name);
					end
				end
			end
		end
	end
end

function Remove_Crusade_Effects()
	cm:remove_effect_bundle("mk_bundle_crusade_target", CURRENT_CRUSADE_TARGET_OWNER);

	local faction_list = cm:model():world():faction_list();

	for i = 0, faction_list:num_items() - 1 do
		local faction = faction_list:item_at(i);
		local force_list = faction:military_force_list();

		for j = 0, force_list:num_items() - 1 do
			local force = force_list:item_at(j);
			cm:remove_effect_bundle_from_force("mk_bundle_army_crusade", force:command_queue_index());
			-- A crusade the Pope called against an excommunicated Catholic realm (College of Cardinals).
			cm:remove_effect_bundle_from_force(CRUSADE_ARMY_BUNDLE_EXCOMMUNICATED, force:command_queue_index());
		end
	end
end

local function Crusade_Target_Keys(valid_targets)
	local keys = {};

	for k, v in pairs(valid_targets) do
		table.insert(keys, k);
	end

	if cm:is_multiplayer() == true then
		table.sort(keys);
	end

	return keys;
end

function GetCrusadeTarget_Crusades()
	local valid_targets = nil;

	for k, v in pairs(CRUSADE_REGIONS) do
		local owner = cm:model():world():region_manager():region_by_key(k):owning_faction();
		local owner_religion = owner:state_religion();

		if HasValue(CRUSADE_TARGET_RELIGIONS, owner_religion) then
			if valid_targets == nil then
				valid_targets = {};
			end

			valid_targets[k] = v;
		end
	end

	if valid_targets  then
		local amount_stepped = 0;
		local total_weight = 0;

		for k, v in pairs(valid_targets) do
			total_weight = total_weight + v;
		end

		local keys = Crusade_Target_Keys(valid_targets);

		for i = 1, #keys do
			amount_stepped = amount_stepped + valid_targets[keys[i]];

			local chance = (amount_stepped / total_weight) * 100;
			chance = math.floor(chance + 0.5);

			if cm:model():random_percent(chance) then
				return keys[i];
			end
		end

		-- Still haven't found a target so pick the one with the highest weight.
		local max_weight = 0;
		local max_weight_region = nil;

		for i = 1, #keys do
			if valid_targets[keys[i]] > max_weight then
				max_weight = valid_targets[keys[i]];
				max_weight_region = keys[i];
			end
		end

		return max_weight_region;
	else
		-- No valid target for the next crusade.
		return;
	end
end

function Make_Peace_Crusades(faction_name)
	local faction = cm:model():world():faction_by_key(faction_name);
	local target_owner = cm:model():world():faction_by_key(CURRENT_CRUSADE_TARGET_OWNER);

	if faction:at_war_with(target_owner) then
		cm:force_diplomacy(faction_name, CURRENT_CRUSADE_TARGET_OWNER, "peace", true, true);
		cm:force_diplomacy(CURRENT_CRUSADE_TARGET_OWNER, faction_name, "peace", true, true);

		if not HasValue(CURRENT_CRUSADE_TARGET_PREEXISTING_ENEMIES, faction_name) then
			cm:force_make_peace(CURRENT_CRUSADE_TARGET_OWNER, faction_name);

			local faction_list = cm:model():world():faction_list();

			-- this probably isn't very optimized but whatever
			for i = 0, faction_list:num_items() - 1 do
				local possible_ally = faction_list:item_at(i);
				local possible_ally_name = possible_ally:name();

				if (faction:allied_with(target_owner) == true or (FACTIONS_TO_FACTIONS_VASSALIZED[CURRENT_CRUSADE_TARGET_OWNER] and 
				HasValue(FACTIONS_TO_FACTIONS_VASSALIZED[CURRENT_CRUSADE_TARGET_OWNER], possible_ally_name))) and possible_ally:at_war_with(faction) then
					Make_Peace_Crusades(possible_ally_name);
				end
			end
		end
	end
end

function Remove_Faction_From_Crusade(faction_name)
	local faction = cm:model():world():faction_by_key(faction_name);

	-- Conversion must not prevent releasing the peace lock.
	cm:force_diplomacy(faction_name, CURRENT_CRUSADE_TARGET_OWNER, "peace", true, true);
	cm:force_diplomacy(CURRENT_CRUSADE_TARGET_OWNER, faction_name, "peace", true, true);
	if faction:at_war_with(cm:model():world():faction_by_key(CURRENT_CRUSADE_TARGET_OWNER)) then
		Make_Peace_Crusades(faction_name);
	end

	for i = #CURRENT_CRUSADE_FACTIONS_JOINED, 1, -1 do
		if CURRENT_CRUSADE_FACTIONS_JOINED[i] == faction_name then
			table.remove(CURRENT_CRUSADE_FACTIONS_JOINED, i);
		end
	end
	Update_AI_Crusade_Armies(faction, true);
end

function CreateDefensiveArmy_Crusades(region_name, force)
	local region = cm:model():world():region_manager():region_by_key(region_name);
	local region_x = region:settlement():logical_position_x();
	local region_y = region:settlement():logical_position_y();
	local owner = region:owning_faction();
		
	cm:create_force(
		owner:name(),
		force,
		region_name,
		region_x,
		region_y,
		"CrusadeDefensiveArmy_"..region_name,
		true,
		function(cqi)
			Crusade_Defense_Force(cqi);		
		end
	);
end

function Crusade_Defense_Force(cqi)
	cm:apply_effect_bundle_to_characters_force("mk_bundle_army_crusade_defense", cqi, -1, true);
	cm:disable_movement_for_character("character_cqi:"..cqi);
	cm:set_character_immortality("character_cqi:"..cqi, true);
	
	local difficulty = cm:model():difficulty_level();
	local xp_lvl = 1;

	if cm:is_multiplayer() then
		difficulty = 0;
	end

	if difficulty == 0 then -- Normal
		xp_lvl = xp_lvl + 1;
	elseif difficulty == -1 then -- Hard
		xp_lvl = xp_lvl + 2;
	elseif difficulty == -2 then -- Very Hard
		xp_lvl = xp_lvl + 3;
	elseif difficulty == -3 then -- Legendary
		xp_lvl = xp_lvl + 4;
	end
	
	cm:award_experience_level("character_cqi:"..cqi, xp_lvl);
	table.insert(CRUSADE_DEFENSIVE_FORCES, cqi);
end

function Purge_Crusade_Defensive_Armies()
	for i = 1, #CRUSADE_DEFENSIVE_FORCES do
		if CRUSADE_DEFENSIVE_FORCES[i]  then
			cm:set_character_immortality("character_cqi:"..CRUSADE_DEFENSIVE_FORCES[i], false);
			cm:kill_character("character_cqi:"..CRUSADE_DEFENSIVE_FORCES[i], true, cm:is_multiplayer()); -- queued in MP
			CRUSADE_DEFENSIVE_FORCES[i] = nil;
		end
	end
end

function TimeTrigger_Crusades(context)
	if context.string == "Transfer_Jerusalem_Crusades" and FIFTH_CRUSADE_TRANSFER_PENDING then
		FIFTH_CRUSADE_TRANSFER_PENDING = false;
		local owner = cm:model():world():region_manager():region_by_key(JERUSALEM_REGION_KEY):owning_faction();
		if owner:name() == MISSION_TAKE_JERUSALEM_FACTION and owner:state_religion() == "att_rel_chr_catholic" then
			Transfer_Region_To_Faction(JERUSALEM_REGION_KEY, JERUSALEM_KEY);
		end
	end
end

--------------------------------------------------------------
----------------------- SAVING / LOADING ---------------------
--------------------------------------------------------------
cm:register_saving_game_callback(
	function(context)
		cm:save_value("CRUSADE_ACTIVE", CRUSADE_ACTIVE, context);
		cm:save_value("CRUSADE_END_EVENT_OPEN", CRUSADE_END_EVENT_OPEN, context);
		cm:save_value("CRUSADE_INTRO_CUTSCENE_PLAYED", CRUSADE_INTRO_CUTSCENE_PLAYED, context);
		cm:save_value("CURRENT_CRUSADE", CURRENT_CRUSADE, context);
		cm:save_value("CURRENT_CRUSADE_MISSION_KEY", CURRENT_CRUSADE_MISSION_KEY, context);
		cm:save_value("CURRENT_CRUSADE_TARGET", CURRENT_CRUSADE_TARGET, context);
		cm:save_value("CURRENT_CRUSADE_TARGET_OWNER", CURRENT_CRUSADE_TARGET_OWNER, context);
		cm:save_value("CURRENT_CRUSADE_TARGET_CATHOLIC", CURRENT_CRUSADE_TARGET_CATHOLIC, context);
		cm:save_value("MISSION_TAKE_JERUSALEM_ACTIVE", MISSION_TAKE_JERUSALEM_ACTIVE, context);
		cm:save_value("MISSION_TAKE_JERUSALEM_FACTION", MISSION_TAKE_JERUSALEM_FACTION, context);
		cm:save_value("FIFTH_CRUSADE_OUTCOME_FACTION", FIFTH_CRUSADE_OUTCOME_FACTION, context);
		cm:save_value("FIFTH_CRUSADE_OUTCOME_CHOICE", FIFTH_CRUSADE_OUTCOME_CHOICE, context);
		cm:save_value("FIFTH_CRUSADE_TRANSFER_PENDING", FIFTH_CRUSADE_TRANSFER_PENDING, context);
		cm:save_value("NEXT_CRUSADE_MESSAGE_TURN", NEXT_CRUSADE_MESSAGE_TURN, context);
		cm:save_value("NEXT_CRUSADE_START_TURN", NEXT_CRUSADE_START_TURN, context);
		cm:save_value("CRUSADE_PRELIMINARY_SENT", CRUSADE_PRELIMINARY_SENT, context);
		cm:save_value("CRUSADE_START_PRESENTATION_PENDING", CRUSADE_START_PRESENTATION_PENDING, context);
		cm:save_value("CRUSADE_START_REQUESTER", CRUSADE_START_REQUESTER, context);
		SaveKeyPairTable(context, CRUSADE_PLAYER_INVITATIONS, "CRUSADE_PLAYER_INVITATIONS");
		cm:save_value("LAST_CRUSADE_END_TURN", LAST_CRUSADE_END_TURN, context);
		SaveTable(context, CRUSADE_DEFENSIVE_FORCES, "CRUSADE_DEFENSIVE_FORCES");
		SaveTable(context, CURRENT_CRUSADE_FACTIONS_JOINED, "CURRENT_CRUSADE_FACTIONS_JOINED");
		SaveTable(context, CURRENT_CRUSADE_TARGET_OWNED_REGIONS, "CURRENT_CRUSADE_TARGET_OWNED_REGIONS");
		SaveTable(context, CURRENT_CRUSADE_TARGET_PREEXISTING_ENEMIES, "CURRENT_CRUSADE_TARGET_PREEXISTING_ENEMIES");
		SaveTable(context, CURRENT_CRUSADE_RECRUITABLE_UNITS, "CURRENT_CRUSADE_RECRUITABLE_UNITS");
		SaveKeyPairTable(context, CURRENT_CRUSADE_RECRUITABLE_UNITS_CAPS, "CURRENT_CRUSADE_RECRUITABLE_UNITS_CAPS");
		cm:save_value("CURRENT_CRUSADE_DEFENSE_MISSION_KEY", CURRENT_CRUSADE_DEFENSE_MISSION_KEY, context);
		cm:save_value("CRUSADE_DEFENSIVE_PURGE_PENDING", CRUSADE_DEFENSIVE_PURGE_PENDING, context);
		cm:save_value("CRUSADE_OWNED_TARGET_DILEMMA_FACTION", CRUSADE_OWNED_TARGET_DILEMMA_FACTION, context);
		Save_MP_Crusade_Recruited(context);
	end
);

cm:register_loading_game_callback(
	function(context)
		CRUSADE_ACTIVE = cm:load_value("CRUSADE_ACTIVE", false, context);
		CRUSADE_END_EVENT_OPEN = cm:load_value("CRUSADE_END_EVENT_OPEN", false, context);
		CRUSADE_INTRO_CUTSCENE_PLAYED = cm:load_value("CRUSADE_INTRO_CUTSCENE_PLAYED", false, context);
		CURRENT_CRUSADE = cm:load_value("CURRENT_CRUSADE", 4, context);
		CURRENT_CRUSADE_MISSION_KEY = cm:load_value("CURRENT_CRUSADE_MISSION_KEY", "nil", context);
		CURRENT_CRUSADE_TARGET = cm:load_value("CURRENT_CRUSADE_TARGET", "nil", context);
		CURRENT_CRUSADE_TARGET_OWNER = cm:load_value("CURRENT_CRUSADE_TARGET_OWNER", "nil", context);
		CURRENT_CRUSADE_TARGET_CATHOLIC = cm:load_value("CURRENT_CRUSADE_TARGET_CATHOLIC", false, context);
		MISSION_TAKE_JERUSALEM_ACTIVE = cm:load_value("MISSION_TAKE_JERUSALEM_ACTIVE", false, context);
		MISSION_TAKE_JERUSALEM_FACTION = cm:load_value("MISSION_TAKE_JERUSALEM_FACTION", "nil", context);
		FIFTH_CRUSADE_OUTCOME_FACTION = cm:load_value("FIFTH_CRUSADE_OUTCOME_FACTION", "nil", context);
		FIFTH_CRUSADE_OUTCOME_CHOICE = cm:load_value("FIFTH_CRUSADE_OUTCOME_CHOICE", -1, context);
		FIFTH_CRUSADE_TRANSFER_PENDING = cm:load_value("FIFTH_CRUSADE_TRANSFER_PENDING", false, context)
			or cm:load_value("CRUSADE_JERUSALEM_TRANSFER_PENDING", false, context);
		if MISSION_TAKE_JERUSALEM_ACTIVE and MISSION_TAKE_JERUSALEM_FACTION == "nil" then
			-- Older single-player saves attached the follow-up to the local player implicitly.
			MISSION_TAKE_JERUSALEM_FACTION = cm:get_local_faction();
			if Is_Fifth_Cairo_Crusade_Crusades() then
				FIFTH_CRUSADE_OUTCOME_FACTION = MISSION_TAKE_JERUSALEM_FACTION;
				FIFTH_CRUSADE_OUTCOME_CHOICE = 1; -- The push.
			end
		end
		NEXT_CRUSADE_MESSAGE_TURN = cm:load_value("NEXT_CRUSADE_MESSAGE_TURN", -1, context);
		NEXT_CRUSADE_START_TURN = cm:load_value("NEXT_CRUSADE_START_TURN", -1, context);
		CRUSADE_PRELIMINARY_SENT = cm:load_value("CRUSADE_PRELIMINARY_SENT", false, context);
		CRUSADE_START_PRESENTATION_PENDING = cm:load_value("CRUSADE_START_PRESENTATION_PENDING", false, context);
		CRUSADE_START_REQUESTER = cm:load_value("CRUSADE_START_REQUESTER", "nil", context);
		CRUSADE_PLAYER_INVITATIONS = LoadKeyPairTableNumbers(context, "CRUSADE_PLAYER_INVITATIONS");
		LAST_CRUSADE_END_TURN = cm:load_value("LAST_CRUSADE_END_TURN", -100, context);
		CRUSADE_DEFENSIVE_FORCES = LoadTableNumbers(context, "CRUSADE_DEFENSIVE_FORCES");
		CURRENT_CRUSADE_FACTIONS_JOINED = LoadTable(context, "CURRENT_CRUSADE_FACTIONS_JOINED");
		Normalize_Crusade_Participants();
		CURRENT_CRUSADE_TARGET_OWNED_REGIONS = LoadTable(context, "CURRENT_CRUSADE_TARGET_OWNED_REGIONS");
		CURRENT_CRUSADE_TARGET_PREEXISTING_ENEMIES = LoadTable(context, "CURRENT_CRUSADE_TARGET_PREEXISTING_ENEMIES");
		CURRENT_CRUSADE_RECRUITABLE_UNITS = LoadTable(context, "CURRENT_CRUSADE_RECRUITABLE_UNITS");
		CURRENT_CRUSADE_RECRUITABLE_UNITS_CAPS = LoadKeyPairTableNumbers(context, "CURRENT_CRUSADE_RECRUITABLE_UNITS_CAPS");
		CURRENT_CRUSADE_DEFENSE_MISSION_KEY = cm:load_value("CURRENT_CRUSADE_DEFENSE_MISSION_KEY", "nil", context);
		CRUSADE_DEFENSIVE_PURGE_PENDING = cm:load_value("CRUSADE_DEFENSIVE_PURGE_PENDING", false, context);
		CRUSADE_OWNED_TARGET_DILEMMA_FACTION = cm:load_value("CRUSADE_OWNED_TARGET_DILEMMA_FACTION", "nil", context);
		Load_MP_Crusade_Recruited(context);

		-- A scripted crusade that hasn't begun follows the turns in SCRIPTED_CRUSADES_LIST, so a corrected list (such as the 4TPY timings)
		-- also reaches saved games.
		local scripted = SCRIPTED_CRUSADES_LIST[tostring(CURRENT_CRUSADE + 1)];

		if scripted and CRUSADE_ACTIVE ~= true then
			NEXT_CRUSADE_START_TURN = Get_Scripted_Crusade_Start_Turn_Crusades(CURRENT_CRUSADE + 1);
		end
		if CRUSADE_ACTIVE ~= true then
			NEXT_CRUSADE_MESSAGE_TURN = not CRUSADE_PRELIMINARY_SENT and NEXT_CRUSADE_START_TURN > 0
				and NEXT_CRUSADE_START_TURN - 1 or -1;
		end
	end
);
