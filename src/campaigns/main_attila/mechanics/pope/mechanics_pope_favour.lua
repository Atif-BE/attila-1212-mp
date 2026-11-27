------------------------------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------------------------
--
-- 	MEDIEVAL KINGDOMS 1212 - MECHANICS: POPE FAVOUR
-- 	By: DETrooper
--
------------------------------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------------------------

-- This is the code that makes the Pope disapprove of your actions, you heretic!
-- Favour works from 0 to 10, similar to Medieval II. Being at 1 is a mild chance of excommunication, while 0 is excommunication for sure!
-- This script also handles the 'borrow money from the pope' decision for Catholic factions.

PAPAL_STATES_KEY = "mk_fact_papacy";

PAPAL_FAVOUR_SYSTEM_ACTIVE = true; -- Disabled if Papal States faction does not exist.
PAPAL_FAVOUR_SYSTEM_FORCE_STOPPED = false; -- Papal favour will never restart even if the Papal States faction is alive.
FACTION_POPE_FAVOUR = {};
FACTION_EXCOMMUNICATED = {};
POPE_MONEY_MP_ASKED = {};
MAX_POPE_FAVOUR = 10;
MIN_POPE_FAVOUR = 0;
AT_WAR_WITH_POPE = {};
FAVOUR_LAST_ATTACKED_GARRISON = "";
POSTBATTLE_DECISION_ENEMY_CATHOLIC = false;
POSTBATTLE_DECISION_MADE_RECENTLY = false;
POPE_DEPOSED = false;
PRIEST_PAPAL_FAVOUR_GAIN = 1;
-- The Pope's religious request to convert a region (att_religious_catholic_convert_region_1) is worth more than his other requests (+1).
-- 2026-11-13.
PAPAL_CONVERT_REGION_FAVOUR_GAIN = 3;
PAPAL_PEACE_MISSION = "mk_religious_catholic_intervention_end_war";
PAPAL_PEACE_MISSION_CHANCE = 15;
PAPAL_PEACE_MISSION_FIRST_TURN = 4;
PAPAL_PEACE_MISSION_COOLDOWN = 40;
PAPAL_PEACE_LAST_ISSUED = {}; -- Saved faction -> turn: changing opponents must not bypass the request's cooldown.
PAPAL_PEACE_TEST_ISSUED = false; -- TEST build only (CONCLAVE_DEBUG_PAPAL_PEACE): the Cease Hostilities mission has been forced once.
PRIEST_PAPAL_FAVOUR_AWARDED = {}; -- Saved CQIs, once per priest's lifetime, even after conversion or a change of realm.
PRIEST_CARDINAL_SUPPORT_AWARDED = {}; -- The separate second-level reward, once per priest.
PRIEST_PAPAL_FAVOUR_LEVELS = {}; -- CQI|skill key -> purchased levels (1/2); has_skill itself only returns a boolean.
PRIEST_PAPAL_FAVOUR_SKILLS = {
	"mk_skill_w_priest_papal_favour", "mk_skill_e_priest_papal_favour", "mk_skill_m_priest_papal_favour",
	"mk_skill_n_priest_papal_favour", "mk_skill_a_priest_papal_favour"
};

-- Spies: Undermine Papal Favour (2026-11-15). The spy skill Papal Intrigue (mk_skill_<w/e/m/n/a>_spy_papal_intrigue in the compbuild, in the
-- spot of the priests' Papal Favour) enables a settlement action, mk_agent_action_spy_hinder_settlement_undermine_papal_favour; its second
-- level adds to the action's chance of success. The game rolls the action and charges its gold as it does any other; this script takes the
-- favour. Since 2026-11-24 the gold is the game's own action cost, raised by the skill (the College build's SPY_PAPAL_SKILL_LEVELS) to
-- about SPY_PAPAL_ACTION_COST on a typical target and shown in the action panel; the script no longer charges it (before, the skill made
-- the action free and the script took 2,500). The skill also sets the chance of success, about 15% at level I and 65% at level II. On
-- success the target realm loses SPY_PAPAL_ACTION_MIN_LOSS to SPY_PAPAL_ACTION_MAX_LOSS papal favour at random. Against a realm whose
-- favour can't fall (Get_Spy_Papal_Problem_Pope) nothing happens; the action panel greys the button there (mechanics_pope_ui.lua). AI
-- spies may learn the skill too, but their attempts do nothing (players only, 2026-11-15). Single player only, like the College.
-- CharacterGarrisonTargetAction names an action's ability and attribute, not the action itself (read from the game's binaries, 2026-11-15).
-- Every other spy settlement action uses subterfuge, so this one uses authority to be told apart: no other spy hinder_settlement action may.
SPY_PAPAL_ACTION_ABILITY = "hinder_settlement";
SPY_PAPAL_ACTION_ATTRIBUTE = "authority";
SPY_PAPAL_ACTION_COST = 2500; -- The gold the game's own action cost aims at (the College build's DB values); not charged by the script.
SPY_PAPAL_ACTION_MIN_LOSS = 1;
SPY_PAPAL_ACTION_MAX_LOSS = 3;
SPY_PAPAL_ACTION_MESSAGE = "message_event_text_text_mk_event_spy_papal_intrigue_"; -- ..title, ..secondary_<outcome> (texts in build.py).

-- A Catholic player who takes Rome from the Papal States chooses: spare the Pope (Rome is left to him), depose him and end the papacy, or, in
-- single player, depose him and raise a Pope of the player's own (Install_Pope_Pope_College), who names the player pretender to the Imperial
-- throne if it can be (mkHRE:Can_Pope_Name_Pretender). That choice's dilemma payload sets Catholic realms against the player for 10 turns.
ROME_REGION_KEY = "att_reg_italia_roma";
ROME_DILEMMA = "mk_dilemma_rome_attacked_christian"; -- Multiplayer: spare or depose the Pope.
ROME_DILEMMA_INSTALL = "mk_dilemma_rome_conquered_catholic"; -- Single player: depose him, or raise our own Pope...
ROME_DILEMMA_INSTALL_PRETENDER = "mk_dilemma_rome_conquered_catholic_pretender"; -- ...who also names us pretender.
ROME_RETURN_TRIGGER = "mk1212_rome_returned";
ROME_RETURN_UNIT = "mk_pap_t1_spear_militia"; -- Four of these bring back a destroyed Papal States (as BUFFER_STATE_SPEAR_UNITS does).
ROME_RETURN_FACTION = ""; -- The realm giving Rome back, until ROME_RETURN_TRIGGER fires...
ROME_RETURN_INSTALL = false; -- ...and whether it then raises its own Pope.
ROME_POPE_NAME = ""; -- The Pope when Rome fell (saved): if sparing him finds the Papal States' leader gone, he is seated again.
ROME_POPE_AGE = 0;
-- Single player: any siege a Catholic player wins at Rome (occupy, loot, sack, or occupy and gift it) asks at that player's next turn start
-- (2026-11-23). With a Pope reigning or the College electing one, and Rome the Papal States', it is the conquest dilemma above; a ballot
-- waiting for the player's vote is put off until it is answered. With no Pope and the papal system off (he was deposed, or the Papal States
-- fell), whoever held Rome, it is ROME_DILEMMA_RESTORE: leave the See empty, or restore the Papacy (Rome goes to the Papal States and the
-- College elects a new Pope). Multiplayer keeps its own dilemma at once.
ROME_DILEMMA_RESTORE = "mk_dilemma_rome_restore_papacy";
ROME_PENDING_FACTION = ""; -- Saved: the player who won Rome, until the dilemma is answered...
ROME_PENDING_KIND = ""; -- ..."conquest" or "restore"...
ROME_PENDING_ASKED = false; -- ...and whether the dilemma has been put to it yet.
ROME_RETURN_RESTORE = false; -- The hand-over is a restoration: the College then elects a new Pope.
ROME_RETURN_MILITIA = false;

function Add_Pope_Favour_Listeners()
	cm:add_listener(
		"MissionIssued_Papal_Peace_Pope",
		"MissionIssued",
		true,
		function(context) MissionIssued_Papal_Peace_Pope(context) end,
		true
	);
	-- Before any allocations this session: older packs allowed only one level, so an
	-- already-owned skill without a saved purchase count starts at level one.
	Initialize_Priest_Papal_Favour_Levels_Pope();
	cm:add_listener(
		"CharacterSkillPointAllocated_Priest_Papal_Favour",
		"CharacterSkillPointAllocated",
		true,
		function(context) CharacterSkillPointAllocated_Priest_Papal_Favour_Pope(context) end,
		true
	);

	-- A spy's settlement action: Undermine Papal Favour (single player only).
	cm:add_listener(
		"CharacterGarrisonTargetAction_Spy_Papal_Pope",
		"CharacterGarrisonTargetAction",
		true,
		function(context) CharacterGarrisonTargetAction_Spy_Papal_Pope(context) end,
		true
	);
	if cm:is_multiplayer() == true and MP_Send_Register then
		MP_Send_Register("priest_favour_skill", Priest_Papal_Favour_Skill_MP);
		MP_Send_Register("spy_papal_intrigue", Spy_Papal_Intrigue_MP);
	end
	cm:add_listener(
		"FactionTurnStart_Check_Catholic_Nations",
		"FactionTurnStart",
		true,
		function(context) FactionTurnStart_Check_Catholic_Nations(context) end,
		true
	);

	if cm:is_multiplayer() == true then
		MP_Choice_Register("mpfix_ask_pope_for_money", Pope_Money_MP_Choice);
		cm:add_listener(
			"FactionTurnStart_Pope_Money_MP",
			"FactionTurnStart",
			true,
			function(context) FactionTurnStart_Pope_Money_MP(context) end,
			true
		);
		cm:add_listener(
			"FactionTurnStart_Rome_Return_MP",
			"FactionTurnStart",
			true,
			function(context) FactionTurnStart_Rome_Return_MP(context) end,
			true
		);
	end
	-- The Rome dilemma's answer and the hand-over after it are heard even while the papal system is shut down: occupying Rome destroys the
	-- Papal States, and a turn start can shut the system down before the dilemma is answered (in game the answer then did nothing).
	cm:add_listener(
		"DilemmaChoiceMadeEvent_Pope",
		"DilemmaChoiceMadeEvent",
		true,
		function(context) DilemmaChoiceMadeEvent_Pope(context) end,
		true
	);
	cm:add_listener(
		"TimeTrigger_Pope",
		"TimeTrigger",
		true,
		function(context) TimeTrigger_Pope(context) end,
		true
	);

	-- Single player: a siege won at Rome, and the dilemma at the player's next turn start. Heard whether or not there is a Pope.
	cm:add_listener(
		"CharacterPerformsOccupationDecisionOccupy_Rome_Pope",
		"CharacterPerformsOccupationDecisionOccupy",
		true,
		function(context) Rome_Siege_Won_Pope(context, "OCCUPY") end,
		true
	);
	cm:add_listener(
		"CharacterPerformsOccupationDecisionLoot_Rome_Pope",
		"CharacterPerformsOccupationDecisionLoot",
		true,
		function(context) Rome_Siege_Won_Pope(context, "LOOTED") end,
		true
	);
	cm:add_listener(
		"CharacterPerformsOccupationDecisionSack_Rome_Pope",
		"CharacterPerformsOccupationDecisionSack",
		true,
		function(context) Rome_Siege_Won_Pope(context, "SACKED") end,
		true
	);
	-- Subjugating Rome's owner after the siege fires no occupation event, only this one (its context has other_faction, the
	-- subjugated realm).
	cm:add_listener(
		"FactionSubjugatesOtherFaction_Rome_Pope",
		"FactionSubjugatesOtherFaction",
		true,
		function(context) Rome_Subjugated_Pope(context) end,
		true
	);
	cm:add_listener(
		"FactionTurnStart_Rome_Pope",
		"FactionTurnStart",
		true,
		function(context) FactionTurnStart_Rome_Pope(context) end,
		true
	);

	if PAPAL_FAVOUR_SYSTEM_ACTIVE == true and PAPAL_FAVOUR_SYSTEM_FORCE_STOPPED == false then
		Activate_Papal_Favour_System();
	end

	Register_Decision(
		"ask_pope_for_money", 
		function() 	
			local conditionstring = "Conditions:\n\n([[rgba:8:201:27:150]]Y[[/rgba]]) - Is religion: Catholic.\n";
			local money = "5000";
			local faction_name = cm:get_local_faction();
			
			if FACTION_EXCOMMUNICATED[faction_name] == true then
				conditionstring = conditionstring.."([[rgba:255:0:0:150]]X[[/rgba]]) - Is not excommunicated.\n";
			else
				conditionstring = conditionstring.."([[rgba:8:201:27:150]]Y[[/rgba]]) - Is not excommunicated.\n";
			end
		
			if FACTION_POPE_FAVOUR[faction_name] > 7 then
				conditionstring = conditionstring.."([[rgba:8:201:27:150]]Y[[/rgba]]) - Papal Favour is greater than 7.\n";
			else
				conditionstring = conditionstring.."([[rgba:255:0:0:150]]X[[/rgba]]) - Papal Favour is greater than 7.\n";
			end

			if Is_Sede_Vacante_Pope_College() then
				conditionstring = conditionstring.."([[rgba:255:0:0:150]]X[[/rgba]]) - There is a Pope (the Apostolic See is vacant).\n";
			else
				conditionstring = conditionstring.."([[rgba:8:201:27:150]]Y[[/rgba]]) - There is a Pope.\n";
			end
		
			if FACTION_POPE_FAVOUR[faction_name] == 9 then
				money = "7500";
			elseif FACTION_POPE_FAVOUR[faction_name] == 10 then
				money = "10000";
			end
		
			conditionstring = conditionstring.."\nEffects:\n\n- Recieve [[rgba:255:215:0:215]]"..money.." money[[/rgba]] at the cost of [[rgba:255:0:0:150]]3 Papal Favour[[/rgba]].";
		
			return conditionstring;
		end, 
		nil, 
		nil, 
		Decision_Pope_Money
	);
	
	local faction_list = cm:model():world():faction_list();
	local pope_faction = cm:model():world():faction_by_key(PAPAL_STATES_KEY);

	for i = 0, faction_list:num_items() - 1 do
		local current_faction = faction_list:item_at(i);

		AT_WAR_WITH_POPE[current_faction:name()] = current_faction:at_war_with(pope_faction);

		if cm:is_new_game() then
			if current_faction:state_religion() == "att_rel_chr_catholic" and current_faction ~= pope_faction then
				if current_faction:name() ~= "mk_fact_hre" and current_faction:name() ~= "mk_fact_portugal" then
					cm:apply_effect_bundle("mk_bundle_pope_favour_5", current_faction:name(), 0);
					FACTION_POPE_FAVOUR[current_faction:name()] = 5;

					if current_faction:is_human() and cm:is_multiplayer() == false then
						Add_Decision("ask_pope_for_money", current_faction:name(), false, false);
					end
				else
					Force_Excommunication(current_faction:name(), true);
				end
			end
		end
	end
end

function Activate_Papal_Favour_System()
	cm:add_listener(
		"FactionLeaderDeclaresWar_Pope",
		"FactionLeaderDeclaresWar",
		true,
		function(context) Check_Excommunication_Pope_War(context) end,
		true
	);
	cm:add_listener(
		"GarrisonAttackedEvent_Pope",
		"GarrisonAttackedEvent",
		true,
		function(context) GarrisonAttackedEvent_Pope(context) end,
		true
	);
	cm:add_listener(
		"CharacterPerformsOccupationDecisionLoot_Pope",
		"CharacterPerformsOccupationDecisionLoot",
		true,
		function(context) Check_If_Catholic_Attacked(context, "LOOTED") end,
		true
	);
	cm:add_listener(
		"CharacterPerformsOccupationDecisionSack_Pope",
		"CharacterPerformsOccupationDecisionSack",
		true,
		function(context) Check_If_Catholic_Attacked(context, "SACKED") end,
		true 
	);
	cm:add_listener(
		"CharacterPerformsOccupationDecisionOccupy_Pope",
		"CharacterPerformsOccupationDecisionOccupy",
		true,
		function(context) Check_If_Catholic_Attacked(context, "OCCUPY") end,
		true
	);
	cm:add_listener(
		"CharacterCompletedBattle_Pope_Favour",
		"CharacterCompletedBattle",
		true,
		function(context) CharacterCompletedBattle_Pope_Favour(context) end,
		true
	);
	cm:add_listener(
		"CharacterParticipatedAsSecondaryGeneralInBattle_Pope_Favour",
		"CharacterParticipatedAsSecondaryGeneralInBattle",
		true,
		function(context) CharacterCompletedBattle_Pope_Favour(context) end,
		true
	);
	cm:add_listener(
		"CharacterPostBattleEnslave_Pope",
		"CharacterPostBattleEnslave",
		true,
		function(context) CharacterPostBattle_Favour(context, "ENSLAVE") end,
		true
	);
	cm:add_listener(
		"CharacterPostBattleRelease_Pope",
		"CharacterPostBattleRelease",
		true,
		function(context) CharacterPostBattle_Favour(context, "RELEASE") end,
		true
	);
	cm:add_listener(
		"CharacterPostBattleSlaughter_Pope",
		"CharacterPostBattleSlaughter",
		true,
		function(context) CharacterPostBattle_Favour(context, "SLAUGHTER") end,
		true
	);
	cm:add_listener(
		"CharacterBecomesFactionLeader_Pope",
		"CharacterBecomesFactionLeader",
		true,
		function(context) Remove_Excommunication(context) end,
		true
	);
	cm:add_listener(
		"FactionReligionConverted_Pope",
		"FactionReligionConverted",
		true,
		function(context) FactionReligionConverted_Pope(context) end,
		true
	);
	cm:add_listener(
		"MissionFailed_Check_Mission",
		"MissionFailed",
		true,
		function(context) MissionFailed_Check_Mission(context) end,
		true
	);
	cm:add_listener(
		"MissionSucceeded_Check_Mission",
		"MissionSucceeded",
		true,
		function(context) MissionSucceeded_Check_Mission(context) end,
		true
	);

	if cm:is_multiplayer() then
		cm:add_listener(
			"PendingBattle_Pope_Favour",
			"PendingBattle",
			true,
			function(context)
				POSTBATTLE_DECISION_MADE_RECENTLY = false;
				POSTBATTLE_DECISION_ENEMY_CATHOLIC = false;
			end,
			true
		);
	end
end

function Reactivate_Papal_Favour_System()
	if PAPAL_FAVOUR_SYSTEM_FORCE_STOPPED == false then
		PAPAL_FAVOUR_SYSTEM_ACTIVE = true;
		Activate_Papal_Favour_System();

		local faction_list = cm:model():world():faction_list();

		for i = 0, faction_list:num_items() - 1 do
			local current_faction = faction_list:item_at(i);

			cm:remove_effect_bundle("mk_bundle_christian_dejection", current_faction:name());

			if current_faction:state_religion() == "att_rel_chr_catholic" then
				cm:apply_effect_bundle("mk_bundle_pope_favour_5", current_faction:name(), 0);
				FACTION_POPE_FAVOUR[current_faction:name()] = 5;

				if current_faction:is_human() and cm:is_multiplayer() == false then
					Add_Decision("ask_pope_for_money", current_faction:name(), false, false);
				end
			end

			cm:show_message_event(
				current_faction:name(),
				"message_event_text_text_mk_event_pope_papacy_restored_title",
				"message_event_text_text_mk_event_pope_papacy_restored_primary",
				"message_event_text_text_mk_event_pope_papacy_restored_secondary",
				true,
				701
			);
		end
	end
end

function Deactivate_Papal_Favour_System()
	PAPAL_FAVOUR_SYSTEM_ACTIVE = false;
	cm:remove_listener("FactionLeaderDeclaresWar_Pope");
	cm:remove_listener("GarrisonAttackedEvent_Pope");
	cm:remove_listener("CharacterPerformsOccupationDecisionLoot_Pope");
	cm:remove_listener("CharacterPerformsOccupationDecisionSack_Pope");
	cm:remove_listener("CharacterPerformsOccupationDecisionOccupy_Pope");
	cm:remove_listener("CharacterCompletedBattle_Pope_Favour");
	cm:remove_listener("CharacterParticipatedAsSecondaryGeneralInBattle_Pope_Favour");
	cm:remove_listener("CharacterPostBattleEnslave_Pope");
	cm:remove_listener("CharacterPostBattleRelease_Pope");
	cm:remove_listener("CharacterPostBattleSlaughter_Pope");
	cm:remove_listener("CharacterBecomesFactionLeader_Pope");
	cm:remove_listener("FactionReligionConverted_Pope");
	cm:remove_listener("MissionFailed_Check_Mission");
	cm:remove_listener("MissionSucceeded_Check_Mission");
	cm:remove_listener("PendingBattle_Pope_Favour");

	local faction_list = cm:model():world():faction_list();

	for i = 0, faction_list:num_items() - 1 do
		local current_faction = faction_list:item_at(i);

		AT_WAR_WITH_POPE[current_faction:name()] = false;

		if FACTION_EXCOMMUNICATED[current_faction:name()] == true then
			Remove_Excommunication_Manual(current_faction:name());
		end

		if current_faction:is_human() and cm:is_multiplayer() == false then
			Remove_Decision("ask_pope_for_money");
		end

		for j = 0, 10 do
			cm:remove_effect_bundle("mk_bundle_pope_favour_"..j, current_faction:name());
		end
	end
end

function Force_Stop_Papal_Favour_System()
	Deactivate_Papal_Favour_System();
	PAPAL_FAVOUR_SYSTEM_FORCE_STOPPED = true;
end

-- Attila's has_skill accepts exactly one string and returns only a boolean. The
-- engine emits CharacterSkillPointAllocated once per committed purchase, exposing
-- its key as skill_point_spent_on(). Track those purchases, including non-Catholic
-- priests who may later join the Church. Counts are per cultural key, so owning
-- two different first-level variants never masquerades as a second level.
function Is_Priest_Papal_Favour_Skill_Pope(skill)
	for _, key in ipairs(PRIEST_PAPAL_FAVOUR_SKILLS) do
		if key == skill then return true; end
	end
	return false;
end

function Get_Priest_Papal_Favour_Level_Pope(character)
	local level = 0;
	for _, skill in ipairs(PRIEST_PAPAL_FAVOUR_SKILLS) do
		if character:has_skill(skill) then
			local key = tostring(character:cqi()).."|"..skill;
			if not PRIEST_PAPAL_FAVOUR_LEVELS[key] then PRIEST_PAPAL_FAVOUR_LEVELS[key] = 1; end
			level = math.max(level, PRIEST_PAPAL_FAVOUR_LEVELS[key]);
		end
	end
	return level;
end

function Initialize_Priest_Papal_Favour_Levels_Pope()
	local factions = cm:model():world():faction_list();
	for i = 0, factions:num_items() - 1 do
		local characters = factions:item_at(i):character_list();
		for j = 0, characters:num_items() - 1 do
			local character = characters:item_at(j);
			if not character:is_null_interface() and character:character_type("dignitary") then
				Get_Priest_Papal_Favour_Level_Pope(character);
			end
		end
	end
end

function CharacterSkillPointAllocated_Priest_Papal_Favour_Pope(context)
	local skill = context:skill_point_spent_on();
	if not Is_Priest_Papal_Favour_Skill_Pope(skill) then return; end
	local character = context:character();
	if character:is_null_interface() or not character:character_type("dignitary") then return; end
	if cm:is_multiplayer() then
		if character:faction():is_human() and character:faction():name() == cm:get_local_faction() then
			MP_Send("priest_favour_skill", {character = tostring(character:cqi()), skill = skill});
		end
		return;
	end
	Add_Priest_Papal_Favour_Level_Pope(character, skill);
end

function Add_Priest_Papal_Favour_Level_Pope(character, skill)
	local key = tostring(character:cqi()).."|"..skill;
	PRIEST_PAPAL_FAVOUR_LEVELS[key] = math.min(2, (PRIEST_PAPAL_FAVOUR_LEVELS[key] or 0) + 1);
end

function Priest_Papal_Favour_Skill_MP(sender, data)
	if not Is_Priest_Papal_Favour_Skill_Pope(data.skill) or not tonumber(data.character) then return; end
	local character = cm:model():character_for_command_queue_index(tonumber(data.character));
	if not character or character:is_null_interface() or not character:character_type("dignitary")
		or character:faction():name() ~= sender or not character:has_skill(data.skill) then return; end
	Add_Priest_Papal_Favour_Level_Pope(character, data.skill);
end

-- Apply both purchases on the next eligible faction turn. A full College needs no
-- new seat: level two wins an existing ordinary cardinal, and waits if none exists.
-- Level two is for human players only (2026-11-13): AI priests still give their realm +1 at level one, but winning cardinals
-- for AI realms would drain the Curia over a long campaign and shift the elections the College was balanced for.
-- Level two also waits while the realm is excommunicated (2026-11-13): the College releases an excommunicated realm's cardinals at
-- its next turn, so the cardinal would go straight back to the Curia and the once-per-priest reward would be spent for nothing.
function Check_Priest_Papal_Favour_Pope(faction)
	if PAPAL_FAVOUR_SYSTEM_ACTIVE ~= true or PAPAL_FAVOUR_SYSTEM_FORCE_STOPPED
		or faction:state_religion() ~= "att_rel_chr_catholic" or faction:name() == PAPAL_STATES_KEY then return; end
	local characters = faction:character_list();
	for i = 0, characters:num_items() - 1 do
		local character = characters:item_at(i);
		if not character:is_null_interface() and character:character_type("dignitary") then
			local cqi = tostring(character:cqi());
			local level = Get_Priest_Papal_Favour_Level_Pope(character);
			if level >= 1 and PRIEST_PAPAL_FAVOUR_AWARDED[cqi] ~= 1 then
				PRIEST_PAPAL_FAVOUR_AWARDED[cqi] = 1;
				Add_Pope_Favour(faction:name(), PRIEST_PAPAL_FAVOUR_GAIN, "priest_papal_favour");
			end
			if level >= 2 and faction:is_human() and FACTION_EXCOMMUNICATED[faction:name()] ~= true
				and PRIEST_CARDINAL_SUPPORT_AWARDED[cqi] ~= 1 then
				local cardinal = Get_Priest_Cardinal_Target_Pope_College(faction:name());
				if cardinal then
					PRIEST_CARDINAL_SUPPORT_AWARDED[cqi] = 1;
					Award_Priest_Cardinal_Support_Pope_College(faction:name(), cardinal);
				end
			end
		end
	end
end

-- A spy has finished a settlement action. Only Undermine Papal Favour (its ability and attribute) by a human player's spy counts; an AI
-- spy's attempt is only logged.
function CharacterGarrisonTargetAction_Spy_Papal_Pope(context)
	if context:ability() ~= SPY_PAPAL_ACTION_ABILITY or context:attribute() ~= SPY_PAPAL_ACTION_ATTRIBUTE then
		return;
	end

	local character = context:character();
	local garrison = context:garrison_residence();

	if character:is_null_interface() or garrison:is_null_interface() or not character:character_type("spy") then
		return;
	end

	local faction = character:faction();
	local target_name = garrison:faction():name();

	if not faction:is_human() then
		Log_Conclave("SPY PAPAL INTRIGUE: an AI spy of "..faction:name().." tried it against "..target_name..": AI attempts do nothing.");
		return;
	end

	local succeeded = context:mission_result_success() or context:mission_result_critial_success();

	if cm:is_multiplayer() then
		if faction:name() == cm:get_local_faction() then
			MP_Send("spy_papal_intrigue", {target = target_name, result = succeeded and "success" or "failure"});
		end
		return;
	end

	Undermine_Papal_Favour_Pope(faction:name(), target_name, succeeded);
end

function Spy_Papal_Intrigue_MP(sender, data)
	if (data.result ~= "success" and data.result ~= "failure") or not data.target or data.target == sender then return; end
	Undermine_Papal_Favour_Pope(sender, data.target, data.result == "success");
end

-- Why Undermine Papal Favour can do nothing against target_name (an outcome with its own message text), or nil if it can.
function Get_Spy_Papal_Problem_Pope(target_name)
	local target = cm:model():world():faction_by_key(target_name);

	if PAPAL_FAVOUR_SYSTEM_ACTIVE ~= true or PAPAL_FAVOUR_SYSTEM_FORCE_STOPPED then
		return "no_pope"; -- No Papal States, so no favour.
	elseif target_name == PAPAL_STATES_KEY then
		return "papacy";
	elseif not target or target:is_null_interface() or target:state_religion() ~= "att_rel_chr_catholic" then
		return "not_catholic";
	elseif FACTION_EXCOMMUNICATED[target_name] == true then
		return "excommunicated";
	elseif target_name == POPE_CONTROLLING_FACTION then
		return "backed"; -- The Pope supports it: its favour can't fall while he reigns (Subtract_Pope_Favour).
	end

	return nil;
end

-- A human player's spy has tried Undermine Papal Favour against a settlement of target_name; succeeded is the game's roll. On success
-- takes favour from the target; does nothing if the target's favour can't fall. The game has already charged the action's gold.
-- Tells the player either way. Returns {outcome ("success", "failure" or a Get_Spy_Papal_Problem_Pope reason), loss}.
function Undermine_Papal_Favour_Pope(faction_name, target_name, succeeded)
	local outcome = {outcome = Get_Spy_Papal_Problem_Pope(target_name), loss = 0};
	local text = nil;

	if outcome.outcome == nil then
		if succeeded then
			outcome.outcome = "success";
			outcome.loss = cm:random_number(SPY_PAPAL_ACTION_MAX_LOSS, SPY_PAPAL_ACTION_MIN_LOSS);
			text = "success_"..tostring(outcome.loss);
		else
			outcome.outcome = "failure";
		end
	end

	Message_Pope_College(faction_name, SPY_PAPAL_ACTION_MESSAGE.."title", Get_Faction_Name_Key_Pope_College(target_name),
		SPY_PAPAL_ACTION_MESSAGE.."secondary_"..(text or outcome.outcome), 707);

	if outcome.loss > 0 then
		Subtract_Pope_Favour(target_name, outcome.loss, "spy_papal_intrigue");
	end

	Log_Conclave("SPY PAPAL INTRIGUE: "..faction_name.." against "..target_name..": "..outcome.outcome.." (gold charged by the game)"..
		((outcome.loss > 0) and (", -"..tostring(outcome.loss).." favour (now "..tostring(FACTION_POPE_FAVOUR[target_name])..")") or "")..".");

	return outcome;
end

function FactionTurnStart_Check_Catholic_Nations(context)
	local faction_name = context:faction():name();
	local faction_religion = context:faction():state_religion();
	local turn_number = cm:model():turn_number();

	if faction_religion == "att_rel_chr_catholic" and faction_name ~= PAPAL_STATES_KEY then
		local pope_faction = cm:model():world():faction_by_key(PAPAL_STATES_KEY);
		local war_with_pope = context:faction():at_war_with(pope_faction);

		AT_WAR_WITH_POPE[faction_name] = war_with_pope;

		if PAPAL_FAVOUR_SYSTEM_ACTIVE then
			Check_Priest_Papal_Favour_Pope(context:faction());
			-- Todo: See if this block is even necessary, dunno why it would be.
			if context:faction():is_human() and cm:model():turn_number() > 1 then
				-- Human faction changed religion, giving them an effect bundle!
				cm:apply_effect_bundle("mk_bundle_pope_favour_5", faction_name, 0);
			end

			if FACTION_EXCOMMUNICATED[faction_name] ~= true then
				if war_with_pope then
					Force_Excommunication(faction_name);
				elseif Is_Sede_Vacante_Pope_College() then
					-- No Pope: favour neither rises nor falls.
				else
					-- AI favour drifts back from the extremes (8+ falls, 2 or less rises), so AI realms don't sit at the top or bottom.
					if not context:faction():is_human() then
						local favour = FACTION_POPE_FAVOUR[faction_name] or 5;

						if favour >= 8 and cm:random_number(100) <= COLLEGE_OF_CARDINALS_AI_FAVOUR_BALANCE then
							Subtract_Pope_Favour(faction_name, 1, "relations_decay");
						elseif favour <= 2 and cm:random_number(100) <= COLLEGE_OF_CARDINALS_AI_FAVOUR_BALANCE then
							Add_Pope_Favour(faction_name, 1, "relations_increase");
						end
					end

					-- Possible stances from strategic_stance_between_factions are -3 to 3, corresponding to diplomatic stances (i.e. 2 being Very Friendly, -2 being Hostile).
					local stance = cm:model():campaign_ai():strategic_stance_between_factions(PAPAL_STATES_KEY, faction_name);

					if stance <= -3 then
						local chance = cm:random_number(3);

						if chance == 1 then
							Subtract_Pope_Favour(faction_name, 1, "relations_decay");
						end
					elseif stance == -2 then
						local chance = cm:random_number(6);

						if chance == 1 then
							Subtract_Pope_Favour(faction_name, 1, "relations_decay");
						end
					elseif stance == 2 then
						local chance = cm:random_number(6);

						if chance == 1 then
							Add_Pope_Favour(faction_name, 1, "relations_increase");
						end
					elseif stance >= 3 then
						local chance = cm:random_number(3);
						
						if chance == 1 then
							Add_Pope_Favour(faction_name, 1, "relations_increase");
						end
					end
				end
			end

			Update_Pope_Favour(context:faction());
			Check_Papal_Peace_Mission_Pope(context:faction());
		end
	elseif faction_religion ~= "att_rel_chr_catholic" and FACTION_POPE_FAVOUR[faction_name]  then
		-- Faction is no longer Catholic!
		FACTION_POPE_FAVOUR[faction_name] = nil;

		for i = 0, 10 do
			cm:remove_effect_bundle("mk_bundle_pope_favour_"..i, faction_name);
		end

		Remove_Excommunication_Manual(faction_name);

		if context:faction():is_human() and cm:is_multiplayer() == false then
			Remove_Decision("ask_pope_for_money");
		elseif context:faction():is_human() then
			Remove_Decision("ask_pope_for_money", faction_name);
		end
	end

	if faction_name == PAPAL_STATES_KEY and PAPAL_FAVOUR_SYSTEM_ACTIVE == false and POPE_DEPOSED ~= true then
		-- Papal States liberated! (A deposed papacy comes back only through ROME_DILEMMA_RESTORE: after a sack the Papal States live on
		-- without a Pope.)
		Reactivate_Papal_Favour_System();
	end
end

function GarrisonAttackedEvent_Pope(context)
	FAVOUR_LAST_ATTACKED_GARRISON = "";

	if context:garrison_residence():is_null_interface() == false then
		if context:garrison_residence():faction():is_null_interface() == false then
			FAVOUR_LAST_ATTACKED_GARRISON = context:garrison_residence():faction():name();
		end
	end
end

function Check_If_Catholic_Attacked(context, type)
	local region = FindClosestRegion(context:character():logical_position_x(), context:character():logical_position_y(), "none"); -- Taking the character's region may be inaccurate if they're at sea or across a strait.

	if region then
		local region_name = region:name();
		local faction_name = context:character():faction():name();

		if region_name ~= "att_reg_italia_roma" and faction_name ~= PAPAL_STATES_KEY then
			if type == "LOOTED" or type == "SACKED" then
				if SackExploitCheck_Pope(region_name) == true then
					if context:character():faction():is_human() and context:character():faction():state_religion() == "att_rel_chr_catholic" and FACTION_EXCOMMUNICATED[faction_name] ~= true then
						local defender_cqi, defender_force_cqi, defender_name = cm:pending_battle_cache_get_defender(1);

						if defender_name ~= "rebels" then
							if FAVOUR_LAST_ATTACKED_GARRISON ~= "" and (FAVOUR_LAST_ATTACKED_GARRISON ~= defender_name) then
								defender_name = FAVOUR_LAST_ATTACKED_GARRISON;
							end

							local sacked_faction = cm:model():world():faction_by_key(defender_name);

							if sacked_faction:is_null_interface() == false then
								local sacked_rel = sacked_faction:state_religion();

								if sacked_rel == "att_rel_chr_catholic" and FACTION_EXCOMMUNICATED[defender_name] ~= true then
									-- Sacked/Looted another Catholic faction! (An excommunicated one, e.g. the target of a crusade, is fair game.)
									Subtract_Pope_Favour(faction_name, 1, "sacked_settlement");
								end
							end
						end
					end
				end
			end
		else
			if region:owning_faction():name() == PAPAL_STATES_KEY then
				if context:character():faction():is_human() then
					if context:character():faction():state_religion() == "att_rel_chr_catholic" then
						return; -- Single player: Rome_Siege_Won_Pope, and the dilemma next turn.
					else
						cm:show_message_event(
							faction_name,
							"message_event_text_text_mk_event_pope_rome_attacked_nonchrist_title",
							"message_event_text_text_mk_event_pope_rome_attacked_nonchrist_primary",
							"message_event_text_text_mk_event_pope_rome_attacked_nonchrist_secondary",
							true,
							708
						);

						for i = 0, faction_list:num_items() - 1 do
							local current_faction = faction_list:item_at(i);

							if current_faction:state_religion() == "att_rel_chr_catholic" then
								cm:apply_effect_bundle("mk_bundle_christian_dejection", current_faction:name(), 0);
							end
						end

						Deactivate_Papal_Favour_System();
					end
				end
			end
		end
	end
end

function Check_Excommunication_Pope_War(context)
	if AT_WAR_WITH_POPE[context:character():faction():name()] == false then
		-- They weren't at war with the Pope...
		local pope_faction = cm:model():world():faction_by_key(PAPAL_STATES_KEY);
		local now_at_war = context:character():faction():at_war_with(pope_faction);
			
		if now_at_war == true then
			-- They are now at war with the Pope!
			AT_WAR_WITH_POPE[context:character():faction():name()] = true;
				
			if context:character():faction():state_religion() == "att_rel_chr_catholic" then
				Force_Excommunication(context:character():faction():name());
			else
				cm:show_message_event(
					context:character():faction():name(),
					"message_event_text_text_mk_event_pope_enemy_of_christendom_title",
					"message_event_text_text_mk_event_pope_enemy_of_christendom_primary",
					"message_event_text_text_mk_event_pope_enemy_of_christendom_secondary",
					true,
					709
				);

				cm:apply_effect_bundle("mk_bundle_christendoms_outcry", context:character():faction():name(), 0);
			end
		end
	end
end

function CharacterCompletedBattle_Pope_Favour(context)
	local character = context:character();

	if character:faction():state_religion() == "att_rel_chr_catholic" and character:faction():is_human() then	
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
		end
		
		if pending_battle:has_defender() then
			defender_result = pending_battle:defender_battle_result();
		end
		
		if attacker_result == "close_defeat" and defender_result == "close_defeat" then
			-- They've both had a close defeat, probably a retreat!
			POSTBATTLE_DECISION_ENEMY_CATHOLIC = false;
			return;
		end

		if pending_battle:attacker():has_military_force() and pending_battle:attacker():faction():state_religion() == "att_rel_chr_catholic" and pending_battle:defender():has_military_force() and pending_battle:defender():faction():state_religion() == "att_rel_chr_catholic" then
			POSTBATTLE_DECISION_ENEMY_CATHOLIC = true;
		else
			POSTBATTLE_DECISION_ENEMY_CATHOLIC = false;
		end
	end
end

function CharacterPostBattle_Favour(context, type)
	if context:character():faction():state_religion() == "att_rel_chr_catholic" and context:character():faction():is_human() and POSTBATTLE_DECISION_MADE_RECENTLY == false and POSTBATTLE_DECISION_ENEMY_CATHOLIC == true then
		if FACTION_EXCOMMUNICATED[context:character():faction():name()] ~= true then
			if type == "RELEASE" then
				Add_Pope_Favour(context:character():faction():name(), 1, "released_captives");
			elseif type == "SLAUGHTER" then
				local faction_name = context:character():faction():name();

				if faction_name ~= PAPAL_STATES_KEY and faction_name ~= POPE_CONTROLLING_FACTION then
					Subtract_Pope_Favour(context:character():faction():name(), 1, "slaughtered_captives");
				end
			end
		end

		POSTBATTLE_DECISION_MADE_RECENTLY = true;
		
		if cm:is_multiplayer() == false then
			cm:add_time_trigger("Postbattle_Decision_Pope", 1);
		end

		Update_Pope_Favour(context:character():faction());
	end
end

function DilemmaChoiceMadeEvent_Pope(context)
	local dilemma = context:dilemma();

	if dilemma == ROME_DILEMMA or dilemma == ROME_DILEMMA_INSTALL or dilemma == ROME_DILEMMA_INSTALL_PRETENDER or dilemma == ROME_DILEMMA_RESTORE then
		local faction_name = context:faction():name();
		local answer = Get_Rome_Answer_Pope(dilemma, context:choice());

		Log_Conclave("Rome: "..faction_name.." answers "..dilemma.." with choice "..tostring(context:choice()).." ("..tostring(answer)..").");

		if faction_name == ROME_PENDING_FACTION then
			-- Answered: elections and the Pope's succession go on again.
			ROME_PENDING_FACTION, ROME_PENDING_KIND, ROME_PENDING_ASKED = "", "", false;
		end

		if answer == "spare" then
			-- Choice made to keep a puppet pope! Rome is left to him.
			Return_Rome_Pope(faction_name, false);
		elseif answer == "depose" then
			-- Choice made to depose the pope! An election under way ends with no Pope.
			POPE_DEPOSED = true;
			--[[if papacy:is_null_interface() == false then
				cm:grant_faction_handover(context:faction():name(), PAPAL_STATES_KEY, turn_number-1, turn_number-1, context);
			end]]--
			if cm:is_multiplayer() == false then
				End_Sede_Vacante_Pope_College();
			end

			Deactivate_Papal_Favour_System();
		elseif answer == "install" then
			-- Choice made to depose the pope and raise our own! The new Pope lifts the excommunication; Rome is his.
			Return_Rome_Pope(faction_name, true);
		elseif answer == "restore" then
			-- The Papacy restored: Rome to the Papal States, then the College elects a Pope.
			Return_Rome_Pope(faction_name, false, true);
		end
	end
end

-- What a Rome dilemma's choice means. Multiplayer's: spare him (0) or depose him (1). Single player's: depose him and end the papacy (0) or
-- raise our own Pope (1: the right-hand column, the only one with room for all its lines). Sparing him is no longer a single player choice,
-- since the realm has just won Rome by siege (2026-11-21). With no Pope (ROME_DILEMMA_RESTORE): leave the See empty (0) or restore the
-- Papacy (1).
function Get_Rome_Answer_Pope(dilemma, choice)
	if dilemma == ROME_DILEMMA then
		if choice == 0 then
			return "spare";
		elseif choice == 1 then
			return "depose";
		end
	elseif dilemma == ROME_DILEMMA_RESTORE then
		if choice == 0 then
			return "leave";
		elseif choice == 1 then
			return "restore";
		end
	elseif choice == 0 then
		return "depose";
	elseif choice == 1 then
		return "install";
	end

	return nil;
end

-- The Rome dilemma for a Catholic player who took Rome: in single player with the choice of raising its own Pope, who names it pretender to the
-- Imperial throne if it can be.
function Get_Rome_Dilemma_Pope(faction_name)
	if mkHRE and mkHRE.Can_Pope_Name_Pretender and mkHRE:Can_Pope_Name_Pretender(faction_name) then
		return ROME_DILEMMA_INSTALL_PRETENDER;
	end

	return ROME_DILEMMA_INSTALL;
end

-- A Rome dilemma is waiting to be put to the player or answered: the College holds no ballot and no Pope succeeds meanwhile.
function Rome_Dilemma_Pending_Pope()
	return ROME_PENDING_FACTION ~= "" or (cm:is_multiplayer() and ROME_RETURN_FACTION ~= "");
end

-- Single player: a human Catholic realm has won a siege at Rome. Notes the dilemma it gets at its next turn start (FactionTurnStart_Rome_Pope).
-- At this point Rome is still its old owner's.
function Rome_Siege_Won_Pope(context, type)
	local character = context:character();
	local region = FindClosestRegion(character:logical_position_x(), character:logical_position_y(), "none"); -- As Check_If_Catholic_Attacked.

	if not region or region:name() ~= ROME_REGION_KEY then
		return;
	end

	Rome_Taken_Pope(character:faction(), region:owning_faction(), type);
end

-- Single player: a realm subjugated another after a siege. If the subjugated realm holds Rome and the player has an army at Rome, the player
-- has won Rome by siege and chosen to subjugate its owner (who keeps the city): the same dilemma as an occupation, at its next turn start.
function Rome_Subjugated_Pope(context)
	local subjugated_name = context:other_faction():name();
	local owner = cm:model():world():region_manager():region_by_key(ROME_REGION_KEY):owning_faction();

	if owner:is_null_interface() or owner:name() ~= subjugated_name then
		return;
	end

	local faction;

	if cm:is_multiplayer() then
		faction = context:faction();
	else
		faction = cm:model():world():faction_by_key(cm:get_local_faction());
	end

	if not faction or faction:is_null_interface() or not Army_At_Rome_Pope(faction) then
		Log_Conclave("Rome: "..subjugated_name.." (Rome's owner) was subjugated, but not by the player's army at Rome.");
		return;
	end

	Rome_Taken_Pope(faction, owner, "SUBJUGATED");
end

-- Whether one of the faction's armies stands at Rome (its closest region, as Rome_Siege_Won_Pope finds it).
function Army_At_Rome_Pope(faction)
	local character_list = faction:character_list();

	for i = 0, character_list:num_items() - 1 do
		local character = character_list:item_at(i);

		if character:has_military_force() then
			local region = FindClosestRegion(character:logical_position_x(), character:logical_position_y(), "none");

			if region and region:name() == ROME_REGION_KEY then
				return true;
			end
		end
	end

	return false;
end

-- A human Catholic realm has won Rome from its owner by siege (type: OCCUPY, LOOTED, SACKED or SUBJUGATED). Notes the dilemma it gets at its
-- next turn start.
function Rome_Taken_Pope(faction, owner, type)
	local faction_name = faction:name();

	if not faction:is_human() or faction:state_religion() ~= "att_rel_chr_catholic" or faction_name == PAPAL_STATES_KEY then
		return;
	end

	if ROME_PENDING_FACTION == faction_name and not ROME_PENDING_ASKED then
		-- The same siege heard twice (an occupation and a subjugation): it is noted already.
		Log_Conclave("Rome: "..faction_name.." took Rome ("..type.."); its dilemma is already noted.");
		return;
	end

	local owner_name = (owner and not owner:is_null_interface() and owner:name()) or "";
	local kind = nil;

	if PAPAL_FAVOUR_SYSTEM_ACTIVE then
		if owner_name == PAPAL_STATES_KEY then
			kind = "conquest";
		end
	elseif PAPAL_FAVOUR_SYSTEM_FORCE_STOPPED == false then
		kind = "restore";
	end

	if not kind then
		Log_Conclave("Rome: "..faction_name.." took Rome ("..type..") from "..owner_name.."; a Pope reigns elsewhere, nothing to decide.");
		return;
	end

	if kind == "conquest" then
		if owner:has_faction_leader() then
			ROME_POPE_NAME = owner:faction_leader():get_forename();
			ROME_POPE_AGE = owner:faction_leader():age();
		end

		Force_Excommunication(faction_name);
		-- The cardinals are in the city: a ballot waiting for the player's vote is put off until the dilemma is answered.
		Suspend_Ballot_Pope_College();
	end

	ROME_PENDING_FACTION, ROME_PENDING_KIND, ROME_PENDING_ASKED = faction_name, kind, false;
	Log_Conclave("Rome: "..faction_name.." took Rome ("..type..") from "..owner_name..": the "..kind.." dilemma at its next turn start.");
end

-- The player who won Rome starts its turn: it gets the dilemma, once.
function FactionTurnStart_Rome_Pope(context)
	local faction = context:faction();
	local faction_name = faction:name();

	if ROME_PENDING_FACTION == "" or ROME_PENDING_ASKED or faction_name ~= ROME_PENDING_FACTION then
		return;
	end

	if faction:state_religion() ~= "att_rel_chr_catholic" or (ROME_PENDING_KIND == "restore" and PAPAL_FAVOUR_SYSTEM_ACTIVE) then
		-- No longer Catholic, or the Papacy came back some other way: nothing to ask.
		Log_Conclave("Rome: the "..ROME_PENDING_KIND.." dilemma for "..faction_name.." is dropped.");
		ROME_PENDING_FACTION, ROME_PENDING_KIND, ROME_PENDING_ASKED = "", "", false;
		return;
	end

	local dilemma = ROME_DILEMMA_RESTORE;

	if ROME_PENDING_KIND == "conquest" then
		dilemma = Get_Rome_Dilemma_Pope(faction_name);
	end

	ROME_PENDING_ASKED = true;
	Log_Conclave("Rome: "..faction_name.." is asked "..dilemma..".");
	cm:trigger_dilemma(faction_name, dilemma);
end

-- Whether the Papal States exist, without failing: the game's FactionIsAlive (civil_war_fix.lua) calls methods on whatever faction_by_key
-- returns, and in game every Rome hand-over stopped before its first step.
function Papal_States_Alive_Pope()
	local ok, alive = pcall(FactionIsAlive, PAPAL_STATES_KEY);

	return ok and alive == true;
end

-- Peace with the Papal States, while they exist (a destroyed faction can't make peace; Return_Rome_Pope brings them back first).
function Make_Peace_With_Pope(faction_name)
	AT_WAR_WITH_POPE[faction_name] = false;

	if not Papal_States_Alive_Pope() then
		return;
	end

	local faction = cm:model():world():faction_by_key(faction_name);
	local papacy = cm:model():world():faction_by_key(PAPAL_STATES_KEY);

	if faction:at_war_with(papacy) then
		cm:force_make_peace(faction_name, PAPAL_STATES_KEY);
	end
end

-- One step of giving Rome back. A step that fails is logged and the others still run (in game a failing first step left the Papal States
-- destroyed, Rome with the player and no Pope).
function Rome_Step_Pope(label, fn)
	local ok, err = pcall(fn);

	Log_Conclave("Rome: "..label..(ok and "." or " FAILED: "..tostring(err)));
end

-- The realm that took Rome leaves a Pope in it: peace with him, and Rome goes back to the Papal States if the realm holds it (it may have
-- sacked the city instead). Rome's fall usually destroys the Papal States (Rome is all they hold): they come back with a few militia first,
-- as a released buffer state does, and the peace, the absolution and the hand-over wait for ROME_RETURN_TRIGGER. install: the realm then puts
-- its own Pope on the throne. restore: there was no Pope (ROME_DILEMMA_RESTORE); Rome goes to the Papal States whoever holds it, the papal
-- system starts again and the College elects a Pope.
function Return_Rome_Pope(faction_name, install, restore)
	ROME_RETURN_FACTION = faction_name;
	ROME_RETURN_INSTALL = install;
	ROME_RETURN_RESTORE = (restore == true);

	if cm:is_multiplayer() then
		ROME_RETURN_MILITIA = false;
		Log_Conclave("Rome: the hand-over for "..faction_name.." waits for the next human turn start.");
		return;
	end

	if ROME_RETURN_RESTORE then
		POPE_DEPOSED = false;
	end

	if Papal_States_Alive_Pope() then
		Rome_Step_Pope("peace with the Papal States", function() Make_Peace_With_Pope(faction_name); end);
	else
		Rome_Step_Pope("the Papal States come back with militia at Rome", function() Rome_Militia_Pope(function(cqi) end); end);
	end

	cm:add_time_trigger(ROME_RETURN_TRIGGER, 0.5);
end

function Rome_Militia_Pope(callback)
	local settlement = cm:model():world():region_manager():region_by_key(ROME_REGION_KEY):settlement();

	cm:create_force(
		PAPAL_STATES_KEY,
		ROME_RETURN_UNIT..","..ROME_RETURN_UNIT..","..ROME_RETURN_UNIT..","..ROME_RETURN_UNIT,
		ROME_REGION_KEY,
		settlement:logical_position_x(),
		settlement:logical_position_y(),
		"PapalArmy_"..ROME_REGION_KEY..cm:model():turn_number(),
		true,
		callback
	);
end

function FactionTurnStart_Rome_Return_MP(context)
	if ROME_RETURN_FACTION == "" or context:faction():is_human() == false then
		return;
	end

	if ROME_RETURN_RESTORE then
		POPE_DEPOSED = false;
	end

	if Papal_States_Alive_Pope() or ROME_RETURN_MILITIA then
		Rome_Returned_Pope();
	else
		ROME_RETURN_MILITIA = true;
		Rome_Step_Pope("the Papal States come back with militia at Rome", function() Rome_Militia_Pope(function(cqi) Rome_Returned_Pope(); end); end);
	end
end

function Rome_Returned_Pope()
	local faction_name = ROME_RETURN_FACTION;

	if faction_name == "" then
		return;
	end

	ROME_RETURN_FACTION = "";
	Log_Conclave("Rome: hand-over for "..faction_name..", the Papal States "..(Papal_States_Alive_Pope() and "exist" or "are still destroyed")..".");

	if PAPAL_FAVOUR_SYSTEM_ACTIVE == false and Papal_States_Alive_Pope() then
		-- A turn start found the Papal States destroyed before the dilemma was answered and shut the papal system down. They are back: it
		-- starts again, as when they are liberated (every Catholic realm at favour 5), before the answer sets ours.
		Rome_Step_Pope("the papal system starts again", function()
			Reactivate_Papal_Favour_System();

			if PAPAL_FAVOUR_SYSTEM_ACTIVE then
				PAPAL_STATES_DEAD = false;
			end

			Pope_Button_Check();
		end);
	end

	Rome_Step_Pope("peace with the Papal States", function() Make_Peace_With_Pope(faction_name); end);

	if ROME_RETURN_RESTORE then
		-- No Pope, so no excommunication to lift: the restarted system has put every Catholic realm, ours too, at favour 5.
	elseif ROME_RETURN_INSTALL then
		Rome_Step_Pope("excommunication lifted", function() Remove_Excommunication_Manual(faction_name); end);
	else
		Rome_Step_Pope("excommunication lifted, favour 10", function()
			Remove_Excommunication_Manual(faction_name);
			FACTION_POPE_FAVOUR[faction_name] = 10;
			Update_Pope_Favour(cm:model():world():faction_by_key(faction_name));
		end);
	end

	Rome_Step_Pope("Rome back to the Papal States", function()
		local owner = cm:model():world():region_manager():region_by_key(ROME_REGION_KEY):owning_faction():name();

		-- A restoration takes Rome from whoever holds it (the realm, an ally it was given to, or the owner it was sacked from).
		if owner == faction_name or (ROME_RETURN_RESTORE and owner ~= PAPAL_STATES_KEY) then
			Transfer_Region_To_Faction(ROME_REGION_KEY, PAPAL_STATES_KEY);
		end
	end);

	if ROME_RETURN_RESTORE then
		ROME_RETURN_RESTORE = false;
		Rome_Step_Pope("the College elects a new Pope", function()
			if not PAPAL_FAVOUR_SYSTEM_ACTIVE then
				error("the papal system did not start again");
			end

			Restore_Papacy_Election_Pope();
		end);
	elseif ROME_RETURN_INSTALL then
		Rome_Step_Pope("our own Pope on the throne", function() Install_Pope_Pope_College(faction_name); end);
		Rome_Step_Pope("the Pope names us pretender if he can", function()
			if mkHRE and mkHRE.Pope_Names_Pretender then
				mkHRE:Pope_Names_Pretender(faction_name);
			end
		end);
	else
		Rome_Step_Pope("the spared Pope on the throne", function()
			local papacy = cm:model():world():faction_by_key(PAPAL_STATES_KEY);

			if ROME_POPE_NAME ~= "" and not (papacy:has_faction_leader() and papacy:faction_leader():get_forename() == ROME_POPE_NAME) then
				-- He fell with the Papal States: he is seated again.
				Seat_Pope_Character(ROME_POPE_NAME, ROME_POPE_AGE);
			end
		end);
	end
end

-- The restored Papacy's first Pope: the See falls vacant and the College elects him from the next turn. Popes of POPE_LIST whose time came
-- while the See was empty are passed over, so the next succession isn't due at once.
function Restore_Papacy_Election_Pope()
	local turn_number = cm:model():turn_number();

	End_Sede_Vacante_Pope_College(); -- An election cut short by the deposition is not resumed.
	CURRENT_POPE = CURRENT_POPE + 1;

	while NextPope() and NextPope().year ~= -1 and GetTurnFromYear(NextPope().year) <= turn_number do
		CURRENT_POPE = CURRENT_POPE + 1;
	end

	LAST_POPE = turn_number;
	Pope_Succession();
end

function FactionReligionConverted_Pope(context)
	local faction = context:faction();
	local faction_name = faction:name();
	local state_religion = faction:state_religion();

	if PAPAL_FAVOUR_SYSTEM_ACTIVE == true then
		if state_religion == "att_rel_chr_catholic" then
			-- The Crusades conversion listener decides victory using the target's religion
			-- when the crusade began. Do not end it a second time from this listener.
			Update_Pope_Favour(faction);
		elseif FACTION_POPE_FAVOUR[faction_name]  then
			FACTION_POPE_FAVOUR[faction_name] = nil;

			for i = 0, 10 do
				cm:remove_effect_bundle("mk_bundle_pope_favour_"..i, faction_name);
			end

			Remove_Excommunication_Manual(faction_name);

			if faction:is_human() then 
				if cm:is_multiplayer() == false then
					Remove_Decision("ask_pope_for_money");
				else
					Remove_Decision("ask_pope_for_money", faction_name);
				end

				if MISSION_TAKE_JERUSALEM_ACTIVE == true and (cm:is_multiplayer() == false or faction_name == MISSION_TAKE_JERUSALEM_FACTION) then
					MISSION_TAKE_JERUSALEM_ACTIVE = false;
					cm:remove_listener("CharacterEntersGarrison_Jerusalem");
					cm:cancel_custom_mission(faction_name, "mk_mission_crusades_take_jerusalem_dilemma");
					Make_Peace_Crusades(faction_name);
				end
			end

			if HasValue(CURRENT_CRUSADE_FACTIONS_JOINED, faction_name) then
				Remove_Faction_From_Crusade(faction_name);
			end
		end
	end
end

-- The director cannot check the mod's excommunication table. Its untargeted peace request is disabled in the DB; instead choose an eligible
-- opponent here and issue a native MAKE_PEACE mission locked to that faction. Both realms must be Catholic and in communion with Rome.
-- The TEST build forces one eligible request from turn 4, using exactly the same checks and native objective as the normal build.
function Is_Papal_Peace_Mission_Pope(key)
	return key == PAPAL_PEACE_MISSION or string.sub(key, 1, #PAPAL_PEACE_MISSION + 1) == PAPAL_PEACE_MISSION.."_";
end

function MissionIssued_Papal_Peace_Pope(context)
	if cm:is_multiplayer() == false and Is_Papal_Peace_Mission_Pope(context:mission():mission_record_key()) then
		PAPAL_PEACE_LAST_ISSUED[context:faction():name()] = cm:model():turn_number();
		if CONCLAVE_DEBUG_PAPAL_PEACE == true then PAPAL_PEACE_TEST_ISSUED = true; end
	end
end

function Check_Papal_Peace_Mission_Pope(faction)
	if PAPAL_FAVOUR_SYSTEM_ACTIVE ~= true or PAPAL_FAVOUR_SYSTEM_FORCE_STOPPED
		or not faction:is_human() or faction:name() == PAPAL_STATES_KEY or faction:state_religion() ~= "att_rel_chr_catholic"
		or FACTION_EXCOMMUNICATED[faction:name()] == true then return; end
	local turn = cm:model():turn_number();
	if turn < PAPAL_PEACE_MISSION_FIRST_TURN then return; end
	local forced = CONCLAVE_DEBUG_PAPAL_PEACE == true;
	if forced and PAPAL_PEACE_TEST_ISSUED then return; end
	local last = PAPAL_PEACE_LAST_ISSUED[faction:name()];
	if last and turn - last < PAPAL_PEACE_MISSION_COOLDOWN then return; end
	local targets = {};
	local factions = cm:model():world():faction_list();
	for i = 0, factions:num_items() - 1 do
		local other = factions:item_at(i);
		if string.sub(other:name(), 1, 8) == "mk_fact_" and other:name() ~= faction:name() and other:name() ~= "mk_fact_toulouse"
			and other:name() ~= PAPAL_STATES_KEY and other:state_religion() == "att_rel_chr_catholic"
			and FACTION_EXCOMMUNICATED[other:name()] ~= true
			and faction:at_war_with(other) then
			table.insert(targets, other:name());
		end
	end
	if #targets == 0 or (not forced and cm:random_number(100) > PAPAL_PEACE_MISSION_CHANCE) then return; end
	local target = targets[cm:random_number(#targets)];
	cm:trigger_mission(faction:name(), PAPAL_PEACE_MISSION.."_"..target);
	-- The MissionIssued listener records the cooldown only if the engine actually creates the mission.
	if cm:is_multiplayer() then
		PAPAL_PEACE_LAST_ISSUED[faction:name()] = turn;
		if forced then PAPAL_PEACE_TEST_ISSUED = true; end
	end
end

function MissionSucceeded_Check_Mission(context)
	local faction_name = context:faction():name();

	if faction_name ~= PAPAL_STATES_KEY then
		local mission_name = context:mission():mission_record_key();

		if mission_name == "att_religious_catholic_assassinate_character_1" then
			Add_Pope_Favour(faction_name, 1, "mission_succeed_generic");
		elseif mission_name == "att_religious_catholic_construct_bch_religion_catholic_legendary_1" then
			Add_Pope_Favour(faction_name, 1, "mission_succeed_generic");
		elseif mission_name == "att_religious_catholic_construct_bch_religion_catholic_major_1" then
			Add_Pope_Favour(faction_name, 1, "mission_succeed_generic");
		elseif mission_name == "att_religious_catholic_construct_bch_religion_catholic_minor_1" then
			Add_Pope_Favour(faction_name, 1, "mission_succeed_generic");
		elseif mission_name == "att_religious_catholic_construct_building_religious_1" then
			Add_Pope_Favour(faction_name, 1, "mission_succeed_generic");
		elseif mission_name == "att_religious_catholic_convert_region_1" then
			Add_Pope_Favour(faction_name, PAPAL_CONVERT_REGION_FAVOUR_GAIN, "mission_succeed_generic");
		elseif mission_name == "att_religious_catholic_declare_war_1" then
			Add_Pope_Favour(faction_name, 1, "mission_succeed_generic");
		elseif mission_name == "att_religious_catholic_recruit_agent_1" then
			Add_Pope_Favour(faction_name, 1, "mission_succeed_generic");
		elseif Is_Papal_Peace_Mission_Pope(mission_name) then
			Add_Pope_Favour(faction_name, 1, "mission_succeed_peace");
		end

		if context:faction():state_religion() == "att_rel_chr_catholic" then
			Update_Pope_Favour(context:faction());	
		end
	end
end

function MissionFailed_Check_Mission(context)
	local faction_name = context:faction():name();

	if faction_name ~= PAPAL_STATES_KEY and faction_name ~= POPE_CONTROLLING_FACTION then
		local mission_name = context:mission():mission_record_key();

		if mission_name == "att_religious_catholic_construct_bch_religion_catholic_legendary_1" then
			Subtract_Pope_Favour(faction_name, 1, "mission_fail_generic");
		elseif mission_name == "att_religious_catholic_construct_bch_religion_catholic_major_1" then
			Subtract_Pope_Favour(faction_name, 1, "mission_fail_generic");
		elseif mission_name == "att_religious_catholic_construct_bch_religion_catholic_minor_1" then
			Subtract_Pope_Favour(faction_name, 1, "mission_fail_generic");
		elseif mission_name == "att_religious_catholic_construct_building_religious_1" then
			Subtract_Pope_Favour(faction_name, 1, "mission_fail_generic");
		elseif mission_name == "att_religious_catholic_convert_region_1" then
			Subtract_Pope_Favour(faction_name, 1, "mission_fail_generic");
		elseif Is_Papal_Peace_Mission_Pope(mission_name) then
			Subtract_Pope_Favour(faction_name, 3, "mission_fail_peace");
		end
		-- Failing the request to recruit a priest costs nothing (2026-11-13): the request can't check that the realm is able to recruit
		-- one (priest caps, no church that trains priests), so it may simply run out. Success still gives +1.
		
		if context:faction():state_religion() == "att_rel_chr_catholic" then
			Update_Pope_Favour(context:faction());	
		end
	end
end

function Update_Pope_Favour(faction)
	local pope_favour = 5;
	local bundle_applied = false;
	
	if FACTION_POPE_FAVOUR[faction:name()]  then
		pope_favour = FACTION_POPE_FAVOUR[faction:name()];
	else
		FACTION_POPE_FAVOUR[faction:name()] = 5;
	end

	-- Remove every Pope favour effect bundle from 0 to 10.
	for i = 0, 10 do
		cm:remove_effect_bundle("mk_bundle_pope_favour_"..i, faction:name());
	end
	
	-- Can only handle whole numbers
	pope_favour = math.floor(pope_favour);
	
	if pope_favour > 0 then
		cm:apply_effect_bundle("mk_bundle_pope_favour_"..pope_favour, faction:name(), 0);
		bundle_applied = true;
	else
		cm:apply_effect_bundle("mk_bundle_pope_favour_0", faction:name(), 0);
	end

	Check_Excommunication_Low_Favour(faction);

	if faction:is_human() and cm:is_multiplayer() == false then
		if pope_favour > 7 and not Is_Sede_Vacante_Pope_College() then
			Enable_Decision("ask_pope_for_money");
		else
			Disable_Decision("ask_pope_for_money");
		end
	elseif faction:is_human() then
		if Pope_Money_MP_Eligible(faction:name()) then
			Enable_Decision("ask_pope_for_money", faction:name());
		else
			Disable_Decision("ask_pope_for_money", faction:name());
		end
	end
end

function Check_Excommunication_Low_Favour(faction)
	local faction_name = faction:name();

	if FACTION_POPE_FAVOUR[faction_name] == 0 and FACTION_EXCOMMUNICATED[faction_name] ~= true then
		-- Its cardinals may plead for it once per Pope (mechanics_pope_college.lua): favour stays at 1.
		if Intercede_Pope_College(faction_name) then
			FACTION_POPE_FAVOUR[faction_name] = 1;
			cm:remove_effect_bundle("mk_bundle_pope_favour_0", faction_name);
			cm:apply_effect_bundle("mk_bundle_pope_favour_1", faction_name, 0);
			return;
		end

		cm:apply_effect_bundle("mk_bundle_pope_excommunication", faction_name, 0);
		FACTION_EXCOMMUNICATED[faction_name] = true;
		Revoke_Support_Pope_College(faction_name);

		if faction:is_human() and cm:is_multiplayer() == false then
			Remove_Decision("ask_pope_for_money");
		end

		if IRONMAN_ENABLED then
			if faction:is_human() and cm:is_multiplayer() == false then
				Unlock_Achievement("achievement_its_only_human_to_sin");
			end
		end

		cm:show_message_event(
			faction_name,
			"message_event_text_text_mk_event_pope_excommunication_title",
			"message_event_text_text_mk_event_pope_excommunication_primary",
			"message_event_text_text_mk_event_pope_excommunication_secondary",
			true, 
			707
		);

		local faction_list = cm:model():world():faction_list();

		for i = 0, faction_list:num_items() - 1 do
			local current_faction = faction_list:item_at(i);
			local current_faction_name = current_faction:name();

			if current_faction_name ~= faction_name and current_faction:is_human() then
				local faction_string = "factions_screen_name_"..faction_name;

				if FACTIONS_DFN_LEVEL[faction_name] and FACTIONS_DFN_LEVEL[faction_name] > 1 then
					faction_string = "campaign_localised_strings_string_"..faction_name.."_lvl"..tostring(FACTIONS_DFN_LEVEL[faction_name]);
				end

				cm:show_message_event(
					current_faction_name,
					"message_event_text_text_mk_event_pope_excommunication_other_title",
					faction_string,
					"message_event_text_text_mk_event_pope_excommunication_other_secondary",
					true,
					707
				);
			end
		end

		if NICKNAMES then
			Increase_Character_Nickname_Stat(faction:faction_leader():cqi(), "times_excommunicated", 1);
		end
	end
end

function Force_Excommunication(faction_name, silent)
	if FACTION_EXCOMMUNICATED[faction_name] ~= true then
		local faction = cm:model():world():faction_by_key(faction_name);

		FACTION_POPE_FAVOUR[faction_name] = 0;
		FACTION_EXCOMMUNICATED[faction_name] = true;
		Revoke_Support_Pope_College(faction_name);

		for i = 0, 10 do
			cm:remove_effect_bundle("mk_bundle_pope_favour_"..i, faction_name);
		end

		cm:apply_effect_bundle("mk_bundle_pope_favour_0", faction_name, 0);
		cm:apply_effect_bundle("mk_bundle_pope_excommunication", faction_name, 0);

		if faction:is_human() and cm:is_multiplayer() == false then
			Remove_Decision("ask_pope_for_money");
		end

		if not silent then
			if IRONMAN_ENABLED then
				if faction:is_human() and cm:is_multiplayer() == false then
					Unlock_Achievement("achievement_its_only_human_to_sin");
				end
			end

			cm:show_message_event(
				faction_name,
				"message_event_text_text_mk_event_pope_excommunication_title",
				"message_event_text_text_mk_event_pope_excommunication_primary",
				"message_event_text_text_mk_event_pope_excommunication_secondary",
				true, 
				707
			);

			Increase_Character_Nickname_Stat(faction:faction_leader():cqi(), "times_excommunicated", 1);

			local faction_list = cm:model():world():faction_list();

			for i = 0, faction_list:num_items() - 1 do
				local current_faction = faction_list:item_at(i);
				local current_faction_name = current_faction:name();

				if current_faction_name ~= faction_name and current_faction:is_human() then
					local faction_string = "factions_screen_name_"..faction_name;

					if FACTIONS_DFN_LEVEL[faction_name] and FACTIONS_DFN_LEVEL[faction_name] > 1 then
						faction_string = "campaign_localised_strings_string_"..faction_name.."_lvl"..tostring(FACTIONS_DFN_LEVEL[faction_name]);
					end

					cm:show_message_event(
						current_faction_name,
						"message_event_text_text_mk_event_pope_excommunication_other_title",
						faction_string,
						"message_event_text_text_mk_event_pope_excommunication_other_secondary",
						true,
						707
					);
				end
			end
		end
	end
end

function Remove_Excommunication(context)
	-- This faction has a new leader, so lets remove their excommunication!

	if FACTION_EXCOMMUNICATED[context:character():faction():name()] == true then
		FACTION_EXCOMMUNICATED[context:character():faction():name()] = false;
		cm:remove_effect_bundle("mk_bundle_pope_excommunication", context:character():faction():name());

		if context:character():faction():state_religion() == "att_rel_chr_catholic" then
			FACTION_POPE_FAVOUR[context:character():faction():name()] = 2;

			if context:character():faction():is_human() and cm:is_multiplayer() == false then
				Add_Decision("ask_pope_for_money", context:character():faction():name(), false, false);
			end

			local faction_name = context:character():faction():name();

			cm:show_message_event(
				faction_name,
				"message_event_text_text_mk_event_pope_excommunication_lifted_title",
				"message_event_text_text_mk_event_pope_excommunication_lifted_primary",
				"message_event_text_text_mk_event_pope_excommunication_lifted_secondary",
				true,
				701
			);

			local faction_list = cm:model():world():faction_list();

			for i = 0, faction_list:num_items() - 1 do
				local current_faction = faction_list:item_at(i);

				if current_faction:name() ~= faction_name and current_faction:is_human() then
					-- The faction's name as Remove_Excommunication_Manual gives it. FACTIONS_DFN_LEVEL is a table: calling it threw here
					-- whenever an excommunicated realm's new leader lifted it while a player was in the game (fixed 2026-11-12).
					local faction_string = "factions_screen_name_"..faction_name;

					if FACTIONS_DFN_LEVEL[faction_name] and FACTIONS_DFN_LEVEL[faction_name] > 1 then
						faction_string = "campaign_localised_strings_string_"..faction_name.."_lvl"..tostring(FACTIONS_DFN_LEVEL[faction_name]);
					end

					cm:show_message_event(
						current_faction:name(),
						"message_event_text_text_mk_event_pope_excommunication_lifted_other_title",
						faction_string,
						"message_event_text_text_mk_event_pope_excommunication_lifted_other_secondary",
						true, 
						707
					);
				end
			end
		end
	end
end

function Remove_Excommunication_Manual(faction_name)
	local faction = cm:model():world():faction_by_key(faction_name);

	FACTION_EXCOMMUNICATED[faction_name] = false;
	cm:remove_effect_bundle("mk_bundle_pope_excommunication", faction_name);

	if faction:state_religion() == "att_rel_chr_catholic" and PAPAL_FAVOUR_SYSTEM_ACTIVE == true then
		FACTION_POPE_FAVOUR[faction_name] = 2;

		if faction:is_human() and cm:is_multiplayer() == false then
			Add_Decision("ask_pope_for_money", faction_name, false, false);
		end

		cm:show_message_event(
			faction_name,
			"message_event_text_text_mk_event_pope_excommunication_lifted_title",
			"message_event_text_text_mk_event_pope_excommunication_lifted_primary",
			"message_event_text_text_mk_event_pope_excommunication_lifted_secondary",
			true, 
			701
		);

		local faction_list = cm:model():world():faction_list();

		for i = 0, faction_list:num_items() - 1 do
			local current_faction = faction_list:item_at(i);

			if current_faction:name() ~= faction_name and current_faction:is_human() then
				-- The faction's name as Force_Excommunication gives it (FACTIONS_DFN_LEVEL is a table: calling it stopped the script here).
				local faction_string = "factions_screen_name_"..faction_name;

				if FACTIONS_DFN_LEVEL[faction_name] and FACTIONS_DFN_LEVEL[faction_name] > 1 then
					faction_string = "campaign_localised_strings_string_"..faction_name.."_lvl"..tostring(FACTIONS_DFN_LEVEL[faction_name]);
				end

				cm:show_message_event(
					current_faction:name(),
					"message_event_text_text_mk_event_pope_excommunication_lifted_other_title",
					faction_string,
					"message_event_text_text_mk_event_pope_excommunication_lifted_other_secondary",
					true, 
					707
				);
			end
		end

		Update_Pope_Favour(faction);
	end
end

function Pope_Money_MP_Eligible(faction_name)
	local faction = cm:model():world():faction_by_key(faction_name);

	return PAPAL_FAVOUR_SYSTEM_ACTIVE == true and faction:state_religion() == "att_rel_chr_catholic" and FACTION_EXCOMMUNICATED[faction_name] ~= true
		and FACTION_POPE_FAVOUR[faction_name] ~= nil and FACTION_POPE_FAVOUR[faction_name] > 7 and not Is_Sede_Vacante_Pope_College();
end

function FactionTurnStart_Pope_Money_MP(context)
	local faction = context:faction();
	local faction_name = faction:name();

	if faction:is_human() == false or faction_name == PAPAL_STATES_KEY then
		return;
	end

	if PAPAL_FAVOUR_SYSTEM_ACTIVE == true and faction:state_religion() == "att_rel_chr_catholic" and FACTION_EXCOMMUNICATED[faction_name] ~= true then
		Add_Decision("ask_pope_for_money", faction_name, false, false);

		if Pope_Money_MP_Eligible(faction_name) then
			Enable_Decision("ask_pope_for_money", faction_name);

			if POPE_MONEY_MP_ASKED[faction_name] ~= true and Decision_MP_Offer(faction_name, "mpfix_ask_pope_for_money", {}) then
				POPE_MONEY_MP_ASKED[faction_name] = true;
			end

			return;
		end

		Disable_Decision("ask_pope_for_money", faction_name);
	else
		Remove_Decision("ask_pope_for_money", faction_name);
	end

	POPE_MONEY_MP_ASKED[faction_name] = nil;
end

function Pope_Money_MP_Choice(faction_name, choice, data)
	if choice == 0 and Pope_Money_MP_Eligible(faction_name) then
		Decision_Pope_Money(faction_name);
	end
end

function Decision_Pope_Money(faction_name)
	local faction =  cm:model():world():faction_by_key(faction_name);

	if Is_Sede_Vacante_Pope_College() then
		return;
	end

	if FACTION_POPE_FAVOUR[faction_name] == 8 then
		cm:treasury_mod(faction_name, 5000);
	elseif FACTION_POPE_FAVOUR[faction_name] == 9 then
		cm:treasury_mod(faction_name, 7500);
	elseif FACTION_POPE_FAVOUR[faction_name] == 10 then
		cm:treasury_mod(faction_name, 10000);
	end

	Subtract_Pope_Favour(faction_name, 3, "borrowed_money");
end

function Add_Pope_Favour(faction_name, amount, reason)
	local faction =  cm:model():world():faction_by_key(faction_name);

	if FACTION_POPE_FAVOUR[faction_name] == nil then
		FACTION_POPE_FAVOUR[faction_name] = 5 + amount;
		FACTION_POPE_FAVOUR[faction_name] = math.max(FACTION_POPE_FAVOUR[faction_name], MIN_POPE_FAVOUR);
		FACTION_POPE_FAVOUR[faction_name] = math.min(FACTION_POPE_FAVOUR[faction_name], MAX_POPE_FAVOUR);
	else
		FACTION_POPE_FAVOUR[faction_name] = FACTION_POPE_FAVOUR[faction_name] + amount;
		FACTION_POPE_FAVOUR[faction_name] = math.max(FACTION_POPE_FAVOUR[faction_name], MIN_POPE_FAVOUR);
		FACTION_POPE_FAVOUR[faction_name] = math.min(FACTION_POPE_FAVOUR[faction_name], MAX_POPE_FAVOUR);
	end

	cm:show_message_event(
		faction_name,
		"message_event_text_text_mk_event_pope_favour_increase_title",
		"message_event_text_text_mk_event_pope_favour_increase_primary_"..reason,
		"message_event_text_text_mk_event_pope_favour_increase_secondary_"..reason,
		true, 
		701
	);

	Update_Pope_Favour(faction);
end

function Subtract_Pope_Favour(faction_name, amount, reason)
	local faction =  cm:model():world():faction_by_key(faction_name);

	-- The faction whose cardinal became Pope keeps its favour, unless it borrows money from him.
	if faction_name == POPE_CONTROLLING_FACTION and faction_name ~= PAPAL_STATES_KEY and reason ~= "borrowed_money" then
		return;
	end

	if FACTION_POPE_FAVOUR[faction_name] == nil then
		FACTION_POPE_FAVOUR[faction_name] = 5 - amount;
		FACTION_POPE_FAVOUR[faction_name] = math.max(FACTION_POPE_FAVOUR[faction_name], MIN_POPE_FAVOUR);
		FACTION_POPE_FAVOUR[faction_name] = math.min(FACTION_POPE_FAVOUR[faction_name], MAX_POPE_FAVOUR);
	else
		FACTION_POPE_FAVOUR[faction_name] = FACTION_POPE_FAVOUR[faction_name] - amount;
		FACTION_POPE_FAVOUR[faction_name] = math.max(FACTION_POPE_FAVOUR[faction_name], MIN_POPE_FAVOUR);
		FACTION_POPE_FAVOUR[faction_name] = math.min(FACTION_POPE_FAVOUR[faction_name], MAX_POPE_FAVOUR);
	end

	cm:show_message_event(
		faction_name,
		"message_event_text_text_mk_event_pope_favour_decrease_title",
		"message_event_text_text_mk_event_pope_favour_decrease_primary_"..reason,
		"message_event_text_text_mk_event_pope_favour_decrease_secondary_"..reason,
		true, 
		707
	);

	Update_Pope_Favour(faction);
end

function TimeTrigger_Pope(context)
	if context.string == "Postbattle_Decision_Pope" then
		POSTBATTLE_DECISION_MADE_RECENTLY = false;
	elseif context.string == ROME_RETURN_TRIGGER then
		Rome_Returned_Pope();
	end
end

------------------------------------------------
---------------- Saving/Loading ----------------
------------------------------------------------
cm:register_saving_game_callback(
	function(context)
		SaveKeyPairTable(context, FACTION_POPE_FAVOUR, "FACTION_POPE_FAVOUR");
		SaveBooleanPairTable(context, FACTION_EXCOMMUNICATED, "FACTION_EXCOMMUNICATED");
		SaveBooleanPairTable(context, POPE_MONEY_MP_ASKED, "POPE_MONEY_MP_ASKED");
		SaveKeyPairTable(context, PAPAL_PEACE_LAST_ISSUED, "PAPAL_PEACE_LAST_ISSUED");
		SaveKeyPairTable(context, PRIEST_PAPAL_FAVOUR_AWARDED, "PRIEST_PAPAL_FAVOUR_AWARDED");
		SaveKeyPairTable(context, PRIEST_PAPAL_FAVOUR_LEVELS, "PRIEST_PAPAL_FAVOUR_LEVELS");
		SaveKeyPairTable(context, PRIEST_CARDINAL_SUPPORT_AWARDED, "PRIEST_CARDINAL_SUPPORT_AWARDED");
		-- Retain the old ledger for saves returned to the previous scripts build.
		SaveKeyPairTable(context, PRIEST_PAPAL_FAVOUR_AWARDED, "PRIEST_BELIEF_FAVOUR_AWARDED");
		cm:save_value("PAPAL_FAVOUR_SYSTEM_ACTIVE", PAPAL_FAVOUR_SYSTEM_ACTIVE, context);
		cm:save_value("PAPAL_FAVOUR_SYSTEM_FORCE_STOPPED", PAPAL_FAVOUR_SYSTEM_FORCE_STOPPED, context);
		cm:save_value("FAVOUR_LAST_ATTACKED_GARRISON", FAVOUR_LAST_ATTACKED_GARRISON, context);
		cm:save_value("POPE_DEPOSED", POPE_DEPOSED, context);
		cm:save_value("ROME_POPE_NAME", ROME_POPE_NAME, context);
		cm:save_value("ROME_POPE_AGE", ROME_POPE_AGE, context);
		cm:save_value("ROME_PENDING_FACTION", ROME_PENDING_FACTION, context);
		cm:save_value("ROME_PENDING_KIND", ROME_PENDING_KIND, context);
		cm:save_value("ROME_PENDING_ASKED", ROME_PENDING_ASKED, context);
		cm:save_value("ROME_RETURN_FACTION", ROME_RETURN_FACTION, context);
		cm:save_value("ROME_RETURN_INSTALL", ROME_RETURN_INSTALL, context);
		cm:save_value("ROME_RETURN_RESTORE", ROME_RETURN_RESTORE, context);
		cm:save_value("ROME_RETURN_MILITIA", ROME_RETURN_MILITIA, context);
	end
);

cm:register_loading_game_callback(
	function(context)
		FACTION_POPE_FAVOUR = LoadKeyPairTableNumbers(context, "FACTION_POPE_FAVOUR");
		FACTION_EXCOMMUNICATED = LoadBooleanPairTable(context, "FACTION_EXCOMMUNICATED");
		POPE_MONEY_MP_ASKED = LoadBooleanPairTable(context, "POPE_MONEY_MP_ASKED");
		PAPAL_PEACE_LAST_ISSUED = LoadKeyPairTableNumbers(context, "PAPAL_PEACE_LAST_ISSUED");
		PRIEST_PAPAL_FAVOUR_AWARDED = LoadKeyPairTableNumbers(context, "PRIEST_PAPAL_FAVOUR_AWARDED");
		PRIEST_PAPAL_FAVOUR_LEVELS = LoadKeyPairTableNumbers(context, "PRIEST_PAPAL_FAVOUR_LEVELS");
		PRIEST_CARDINAL_SUPPORT_AWARDED = LoadKeyPairTableNumbers(context, "PRIEST_CARDINAL_SUPPORT_AWARDED");
		-- A priest paid through Belief in 0.0.6 has already earned this lifetime reward.
		local previous_awards = LoadKeyPairTableNumbers(context, "PRIEST_BELIEF_FAVOUR_AWARDED");
		for cqi, awarded in pairs(previous_awards) do
			if awarded == 1 then PRIEST_PAPAL_FAVOUR_AWARDED[cqi] = 1; end
		end
		PAPAL_FAVOUR_SYSTEM_ACTIVE = cm:load_value("PAPAL_FAVOUR_SYSTEM_ACTIVE", true, context);
		PAPAL_FAVOUR_SYSTEM_FORCE_STOPPED = cm:load_value("PAPAL_FAVOUR_SYSTEM_FORCE_STOPPED", false, context);
		FAVOUR_LAST_ATTACKED_GARRISON = cm:load_value("FAVOUR_LAST_ATTACKED_GARRISON", "", context);
		POPE_DEPOSED = cm:load_value("POPE_DEPOSED", false, context);
		ROME_POPE_NAME = cm:load_value("ROME_POPE_NAME", "", context);
		ROME_POPE_AGE = cm:load_value("ROME_POPE_AGE", 0, context);
		ROME_PENDING_FACTION = cm:load_value("ROME_PENDING_FACTION", "", context);
		ROME_PENDING_KIND = cm:load_value("ROME_PENDING_KIND", "", context);
		ROME_PENDING_ASKED = cm:load_value("ROME_PENDING_ASKED", false, context);
		ROME_RETURN_FACTION = cm:load_value("ROME_RETURN_FACTION", "", context);
		ROME_RETURN_INSTALL = cm:load_value("ROME_RETURN_INSTALL", false, context);
		ROME_RETURN_RESTORE = cm:load_value("ROME_RETURN_RESTORE", false, context);
		ROME_RETURN_MILITIA = cm:load_value("ROME_RETURN_MILITIA", false, context);
	end
);
