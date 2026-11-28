---------------------------------------------------------------------------------------------------
---------------------------------------------------------------------------------------------------
--
-- 	MEDIEVAL KINGDOMS 1212 - MECHANICS: POPE
-- 	Modified By: DETrooper
-- 	Original Script by Creative Assembly
--
---------------------------------------------------------------------------------------------------
---------------------------------------------------------------------------------------------------
-- Controls several aspects related to the Pope, including: who the Pope is, consequences for declaring war on the Papacy, and occupying/sacking Rome.
-- Also serves as a hub for all papal-related scripts.

-- Other Pope stuff!!!
require("mechanics/pope/mechanics_pope_lists");
require("mechanics/pope/mechanics_pope_favour");
require("mechanics/pope/mechanics_pope_college");
require("mechanics/pope/mechanics_pope_crusades");
--require("mechanics/pope/mechanics_pope_missions");
require("mechanics/pope/mechanics_pope_ui");

MIN_YEARS_YEARS_IN_OFFICE = 10; -- The minimum number of years a generated Pope must be in office before we consider replacing him.
MAX_YEARS_YEARS_IN_OFFICE = 20; -- The maximum number of years a generated Pope can be in office before we replace him.
PAPAL_STATES_KEY = "mk_fact_papacy";
POPE_MIN_AGE = 40; -- Minimum age for generated popes.
POPE_MAX_AGE = 70; -- Maximum age for generated popes.

AUTOMATIC_POPE_SELECTION = false;
CURRENT_POPE = 1;
LAST_POPE = 0;
PAPAL_STATES_DEAD = false;
POPE_CONTROLLING_FACTION = "mk_fact_papacy";
POPE_DEAD = false;
POPE_TRAIT_PENDING = false;

function Add_Pope_Listeners()
	cm:add_listener(
		"CharacterBecomesFactionLeader_Pope",
		"CharacterBecomesFactionLeader",
		true,
		function(context) CharacterBecomesFactionLeader_Pope(context) end,
		true
	);
	cm:add_listener(
		"CharacterBecomesFactionLeader_Pope_Trait",
		"CharacterBecomesFactionLeader",
		true,
		function(context) CharacterBecomesFactionLeader_Pope_Trait(context) end,
		true
	);
	cm:add_listener(
		"FactionTurnStart_Pope",
		"FactionTurnStart",
		true,
		function(context) FactionTurnStart_Pope(context) end,
		true
	);

	Add_Pope_Favour_Listeners();
	--Add_Pope_Mission_Listeners();
	Add_Player_Priest_Listeners_Pope_College();
	Add_Crusade_Event_Listeners();
	Add_Pope_College_Listeners();

	if cm:is_multiplayer() == false then
		Add_Pope_UI_Listeners();
	else
		AUTOMATIC_POPE_SELECTION = true;
		Add_Pope_UI_MP_Listeners();
	end
	
	local faction = cm:model():world():faction_by_key(PAPAL_STATES_KEY);
	
	-- Nobody but the player can war the Pope!
	local faction_list = cm:model():world():faction_list();
	
	for i = 0, faction_list:num_items() - 1 do
		local current_faction = faction_list:item_at(i);
		
		if current_faction:is_null_interface() == false then
			if current_faction:name() ~= PAPAL_STATES_KEY then
				-- This is not the Pope, but stop the Pope going to war with them
				cm:force_diplomacy(PAPAL_STATES_KEY, current_faction:name(), "war", false, false);
				cm:force_diplomacy(PAPAL_STATES_KEY, current_faction:name(), "join war", false, false);
				cm:force_diplomacy( current_faction:name(), PAPAL_STATES_KEY, "join war", false, false);

				-- Can't ally the Pope...
				cm:force_diplomacy(PAPAL_STATES_KEY, current_faction:name(), "defensive alliance", false, false);
				cm:force_diplomacy(PAPAL_STATES_KEY, current_faction:name(), "military alliance", false, false);
				cm:force_diplomacy(current_faction:name(), PAPAL_STATES_KEY, "defensive alliance", false, false);
				cm:force_diplomacy(current_faction:name(), PAPAL_STATES_KEY, "military alliance", false, false);

				-- Can't marry the Pope...
				cm:force_diplomacy(PAPAL_STATES_KEY, current_faction:name(), "marriage", false, false);
				cm:force_diplomacy(current_faction:name(), PAPAL_STATES_KEY, "marriage", false, false);

				-- Can't vassalize the Pope...
				cm:force_diplomacy(PAPAL_STATES_KEY, current_faction:name(), "client state", false, false);
				cm:force_diplomacy(PAPAL_STATES_KEY, current_faction:name(), "vassal", false, false);
				cm:force_diplomacy(current_faction:name(), PAPAL_STATES_KEY, "client state", false, false);
				cm:force_diplomacy(current_faction:name(), PAPAL_STATES_KEY, "vassal", false, false);

				if current_faction:is_human() == false then
					-- This is an AI that is not the Pope, stop them going to war with the Pope
					cm:force_diplomacy(current_faction:name(), PAPAL_STATES_KEY, "war", false, false);
				end

				if cm:is_new_game() then
					if current_faction:is_human() == true and current_faction:state_religion() == "att_rel_chr_catholic" then
						cm:show_message_event(
							current_faction:name(),
							"message_event_text_text_mk_event_mk1212_popeintro_title",
							"message_event_text_text_mk_event_mk1212_popeintro_primary",
							"message_event_text_text_mk_event_mk1212_popeintro_secondary",
							true, 
							701
						);

						cm:make_region_visible_in_shroud(current_faction:name(), faction:home_region():name());
					end
				end
			end
		end
	end

	if faction:is_null_interface() == false and faction:has_faction_leader() then
		local current_pope = faction:faction_leader();
		cm:hide_character("character_cqi:"..current_pope:command_queue_index(), true);
	end

	Pope_Button_Check();
end

-- The Pope button (bottom bar) opens the College of Cardinals panel for Catholic players in single player.
function Pope_Button_Check()
	local button_pope = cm:ui_root():Find("button_pope");

	if not button_pope then
		return;
	end

	local button_pope_uic = UIComponent(button_pope);
	local faction_name = cm:get_local_faction();

	if PAPAL_FAVOUR_SYSTEM_ACTIVE == true and cm:model():world():faction_by_key(faction_name):state_religion() == "att_rel_chr_catholic" then
		button_pope_uic:SetVisible(true);
	else
		button_pope_uic:SetVisible(false);
	end

	Arrange_Pope_Button();
end

-- The layout puts button_pope in button_hre's slot (the last one in the bar, 410 from the left of button_group_management), so the Pope button
-- covered the HRE button. While both show, the buttons from Decisions to the Pope are spaced 52 apart instead of 60 so all of them fit;
-- otherwise every button goes back to its place in the layout. The HRE's own check runs first each turn (its listeners are added first).
POPE_BUTTON_BAR = {{"button_decisions", 110}, {"button_missions", 170}, {"button_finance", 230}, {"button_technology", 290},
	{"button_diplomacy", 350}, {"button_hre", 410}, {"button_pope", 410}};
POPE_BUTTON_BAR_LAST = 410;
POPE_BUTTON_BAR_STEP = 52;

function Arrange_Pope_Button()
	local root = cm:ui_root();
	local button_pope = root:Find("button_pope");
	local button_hre = root:Find("button_hre");

	if not button_pope or not button_hre then
		return;
	end

	-- The Pope button always sits in the last slot, so the bar's left edge can be worked out from it.
	local popeX, popeY = UIComponent(button_pope):Position();
	local barX = popeX - POPE_BUTTON_BAR_LAST;
	local squeeze = UIComponent(button_pope):Visible() and UIComponent(button_hre):Visible();
	local buttons = {};

	for i = 1, #POPE_BUTTON_BAR do
		local button = root:Find(POPE_BUTTON_BAR[i][1]);

		if button and UIComponent(button):Visible() then
			table.insert(buttons, {uic = UIComponent(button), x = POPE_BUTTON_BAR[i][2]});
		end
	end

	for i = 1, #buttons do
		local x = buttons[i].x;
		local _, buttonY = buttons[i].uic:Position();

		if squeeze then
			x = POPE_BUTTON_BAR_LAST - ((#buttons - i) * POPE_BUTTON_BAR_STEP);
		end

		buttons[i].uic:SetMoveable(true);
		buttons[i].uic:MoveTo(barX + x, buttonY);
		buttons[i].uic:SetMoveable(false);
	end

	Log_Conclave("UI: bottom bar arranged, "..tostring(#buttons).." buttons"..(squeeze and ", Pope and HRE side by side." or "."));
end

function CharacterBecomesFactionLeader_Pope(context)
	if PAPAL_FAVOUR_SYSTEM_ACTIVE --[[and not AUTOMATIC_POPE_SELECTION]] then
		local faction_name = context:character():faction():name();

		if faction_name == PAPAL_STATES_KEY then
			POPE_DEAD = true;
		end
	end
end

function CharacterBecomesFactionLeader_Pope_Trait(context)
	local character = context:character();

	if POPE_TRAIT_PENDING == true and character:faction():name() == PAPAL_STATES_KEY then
		POPE_TRAIT_PENDING = false;
		cm:force_add_trait("character_cqi:"..character:command_queue_index(), "cha_trait_pope", false);
		cm:hide_character("character_cqi:"..character:command_queue_index(), true);
	end
end

function FactionTurnStart_Pope(context)
	local papacy = cm:model():world():faction_by_key(PAPAL_STATES_KEY);

	if FactionIsAlive(PAPAL_STATES_KEY) ~= true and PAPAL_STATES_DEAD == false then
		Log_Conclave("The Papal States are gone (turn start of "..context:faction():name().."): the papal system stops.");
		Deactivate_Papal_Favour_System();
		PAPAL_STATES_DEAD = true;
	elseif FactionIsAlive(PAPAL_STATES_KEY) and PAPAL_STATES_DEAD == true and POPE_DEPOSED ~= true then
		-- (A deposed papacy comes back only through the Rome restoration dilemma, mechanics_pope_favour.lua.)
		-- Back again: the system starts once, here. (This used to add the listeners, and the Papal States' own turn start then reactivated the
		-- system and added them again, so every papal event ran twice.)
		Log_Conclave("The Papal States are back (turn start of "..context:faction():name().."): the papal system starts again.");

		if PAPAL_FAVOUR_SYSTEM_ACTIVE == false then
			Reactivate_Papal_Favour_System();
		end

		PAPAL_STATES_DEAD = false;
	end

	if context:faction():state_religion() == "att_rel_chr_catholic" and PAPAL_STATES_DEAD == false and context:faction():is_human() == true then
		-- (Landless Papal States, an army left after Rome fell, have no home region to show.)
		if cm:is_multiplayer() == false and papacy:has_home_region() then
			cm:make_region_visible_in_shroud(context:faction():name(), papacy:home_region():name());
		end
	end

	local succeeded = cm:is_multiplayer() and context:faction():is_human() and Pope_Succession_After_Assassination_Pope();

	-- While the See is vacant the College is still voting (mechanics_pope_college.lua); the schedule waits. So it does while Rome's conqueror
	-- has still to decide the Pope's fate (mechanics_pope_favour.lua).
	if context:faction():is_human() --[[and AUTOMATIC_POPE_SELECTION]] and not succeeded and not Is_Sede_Vacante_Pope_College() and not Rome_Dilemma_Pending_Pope()
		and MP_Once_Per_Round("pope_succession") then
		local turn_number = cm:model():turn_number();
		local years_in_office = (turn_number - LAST_POPE) / Pope_Turns_Per_Year();

		if not NextPope() or NextPope().year == -1 then
			-- There is no set date to install this Pope
			-- Make sure the current Pope has served his minimum term
			-- Give the current Pope an increasing chance of being replaced every turn
			if years_in_office >= MIN_YEARS_YEARS_IN_OFFICE then
				-- He's served his minimum term, he can now have a chance of being replaced
				local CHANCE = 100 / (MAX_YEARS_YEARS_IN_OFFICE - years_in_office);
				
				if cm:model():random_percent(CHANCE) then
					CURRENT_POPE = CURRENT_POPE + 1;
					LAST_POPE = turn_number;
					Pope_Succession();
				end
			end
		elseif GetTurnFromYear(NextPope().year) == turn_number then
			CURRENT_POPE = CURRENT_POPE + 1;
			LAST_POPE = turn_number;
			Pope_Succession();
		elseif turn_number > GetTurnFromYear(NextPope().year) then
			-- Basically a catch if somehow the Pope transition got skipped.
			for i = 1, #POPE_LIST do
				if GetTurnFromYear(POPE_LIST[i].year) > turn_number then
					CURRENT_POPE = i - 1;
					LAST_POPE = turn_number;
					Pope_Succession();
					break;
				end
			end
		end
	end
end

function Pope_Succession_After_Assassination_Pope()
	if POPE_ASSASSINATION_SUCCESSION == nil or POPE_ASSASSINATION_SUCCESSION == "" or Rome_Dilemma_Pending_Pope() then
		return false;
	end

	local faction_name = POPE_ASSASSINATION_SUCCESSION;

	POPE_ASSASSINATION_SUCCESSION = "";

	if PAPAL_STATES_DEAD == true then
		return false;
	end

	Pope_Succession(faction_name);

	return true;
end

function Pope_Turns_Per_Year()
	-- Works for 2 and 4 turns per year (4TPY redefines GetTurnFromYear).
	return GetTurnFromYear(1213) - GetTurnFromYear(1212);
end

-- The next Pope from POPE_LIST, or a generic Pope once the list has run out.
function Get_Roman_Candidate_Pope()
	local age = cm:random_number(POPE_MAX_AGE, POPE_MIN_AGE);
	local name = GENERIC_POPE_NAMES[cm:random_number(#GENERIC_POPE_NAMES)];

	if POPE_LIST[CURRENT_POPE] then
		age = POPE_LIST[CURRENT_POPE].age;
		-- His historical name, numbered after the Popes of this campaign (mechanics_pope_college.lua).
		name = Get_Curia_Regnal_Name_Pope_College(CURRENT_POPE);
	end

	return name, age;
end

-- The Pope's time is up: the See falls vacant and the College of Cardinals elects his successor (single player), otherwise Rome's candidate
-- takes over. quiet_faction: a realm whose assassins killed him (it has its own message).
function Pope_Succession(quiet_faction)
	if cm:is_multiplayer() == false and AUTOMATIC_POPE_SELECTION == false and PAPAL_FAVOUR_SYSTEM_ACTIVE == true then
		local name, age = Get_Roman_Candidate_Pope();

		Open_Sede_Vacante_Pope_College(name, age, quiet_faction);
	else
		Pope_Changeover_Automatic();
	end
end

function Pope_Changeover_Automatic()
	local name, age = Get_Roman_Candidate_Pope();
	local previous_controller = Set_Papal_Controller(PAPAL_STATES_KEY);

	if cm:is_multiplayer() then
		local curia = Get_Curia_Candidate_Pope_College(CURRENT_POPE, name);

		if curia.key then
			Remove_Cardinal_Pope_College(curia.key, "elected Pope");
		end
	end

	Pope_Changeover(name, age, previous_controller);
end

-- installed_by: the realm that took Rome and put this Pope on the throne (mechanics_pope_favour.lua); it gets its own message.
function Pope_Changeover(name, age, previous_controller, installed_by)
	Note_Regnal_Name_Pope_College(name);
	Seat_Pope_Character(name, age);

	-- Tell everyone about the new Pope!
	local faction_list = cm:model():world():faction_list();

	for i = 0, faction_list:num_items() - 1 do
		local current_faction = faction_list:item_at(i);

		if current_faction:is_null_interface() == false then
			-- Notify human Catholic factions about the new Pope.
			if current_faction:is_human() == true and current_faction:state_religion() == "att_rel_chr_catholic" then
				if current_faction:name() == installed_by then
					-- We took Rome and raised him.
					cm:show_message_event(
						current_faction:name(),
						"message_event_text_text_mk_event_pope_installed_title",
						name,
						"message_event_text_text_mk_event_pope_installed_secondary_detail",
						true,
						666
					);
				elseif current_faction:name() == POPE_CONTROLLING_FACTION and POPE_CONTROLLING_FACTION ~= PAPAL_STATES_KEY then
					-- Our cardinal was elected.
					cm:show_message_event(
						current_faction:name(),
						"message_event_text_text_mk_event_pope_new_pope_player_faction_title",
						name,
						"message_event_text_text_mk_event_pope_new_pope_player_faction_secondary_detail",
						true,
						666
					);
				elseif current_faction:name() == previous_controller and previous_controller ~= POPE_CONTROLLING_FACTION then
					-- Our Pope died and someone else's candidate was elected.
					cm:show_message_event(
						current_faction:name(),
						"message_event_text_text_mk_event_pope_new_pope_lost_control_title",
						name,
						"message_event_text_text_mk_event_pope_new_pope_lost_control_secondary_detail",
						true,
						666
					);
				else
					cm:show_message_event(
						current_faction:name(),
						"message_event_text_text_mk_event_pope_new_pope_title",
						name,
						"message_event_text_text_mk_event_pope_new_pope_secondary_detail",
						true,
						666
					);
				end
			end
		end
	end
end

-- The Pope's character: a new leader for the Papal States, who replaces whoever leads them now. No messages.
function Seat_Pope_Character(name, age)
	local papacy = cm:model():world():faction_by_key(PAPAL_STATES_KEY);

	-- Get a new Pope ready...
	cm:spawn_character_into_family_tree(
		PAPAL_STATES_KEY,				-- Faction Key
		name,							-- Forename Key
		"",								-- Family Name Key
		"",								-- Clan Name Key
		"", 							-- Other Name Key
		age, 							-- Age
		true, 							-- Is Male?
		"", 							-- Father Lookup
		"", 							-- Mother Lookup
		true, 							-- Is Immortal?
		"mk_pap_t1_pope", 				-- Art Set ID
		true, 							-- Make Heir?
		false							-- Is Attila?
	);
	
	-- Remove current Pope
	if papacy:has_faction_leader() then
		local current_pope = papacy:faction_leader();

		POPE_TRAIT_PENDING = cm:is_multiplayer();
		cm:set_character_immortality("character_cqi:"..current_pope:command_queue_index(), false);
		cm:kill_character("character_cqi:"..current_pope:command_queue_index(), false, cm:is_multiplayer());
	end
	
	-- Give the new Pope his trait and hide him
	if cm:is_multiplayer() == false and papacy:has_faction_leader() then
		local current_pope = papacy:faction_leader();

		cm:force_add_trait("character_cqi:"..current_pope:command_queue_index(), "cha_trait_pope", false);
		cm:hide_character("character_cqi:"..current_pope:command_queue_index(), true);
		Log_Conclave("New Pope "..Name_Pope_College(name).." (age "..tostring(age).."): the Papal States' leader is now "..Name_Pope_College(current_pope:get_forename())..".");
	end
end

function NextPope()
	--[[if POPE_LIST[CURRENT_POPE + 1] == nil then
		for i = 1, #POPE_LIST do
			if POPE_LIST[i].year == -1 then
				CURRENT_POPE = i - 1;
				return POPE_LIST[CURRENT_POPE + 1];
			end
		end
	end]]--

	return POPE_LIST[CURRENT_POPE + 1];
end

-- Returns the previous controller. Pope_Changeover tells the factions involved. The realm the Pope supports has the Papal Backing bundle.
function Set_Papal_Controller(faction_name)
	local previous_controller = POPE_CONTROLLING_FACTION;

	POPE_CONTROLLING_FACTION = faction_name;

	if previous_controller ~= PAPAL_STATES_KEY and previous_controller ~= faction_name then
		cm:remove_effect_bundle(PAPAL_BACKING_BUNDLE, previous_controller);
	end

	if faction_name ~= PAPAL_STATES_KEY then
		cm:apply_effect_bundle(PAPAL_BACKING_BUNDLE, faction_name, 0);
	end

	Pope_Button_Check();

	return previous_controller;
end

------------------------------------------------
---------------- Saving/Loading ----------------
------------------------------------------------
cm:register_saving_game_callback(
	function(context)
		cm:save_value("AUTOMATIC_POPE_SELECTION", AUTOMATIC_POPE_SELECTION, context);
		cm:save_value("CURRENT_POPE", CURRENT_POPE, context);
		cm:save_value("LAST_POPE", LAST_POPE, context);
		cm:save_value("PAPAL_STATES_DEAD", PAPAL_STATES_DEAD, context);
		cm:save_value("POPE_CONTROLLING_FACTION", POPE_CONTROLLING_FACTION, context);
		cm:save_value("POPE_TRAIT_PENDING", POPE_TRAIT_PENDING, context);
	end
);

cm:register_loading_game_callback(
	function(context)
		AUTOMATIC_POPE_SELECTION = cm:load_value("AUTOMATIC_POPE_SELECTION", false, context);
		CURRENT_POPE = cm:load_value("CURRENT_POPE", 1, context);
		LAST_POPE = cm:load_value("LAST_POPE", 0, context);
		PAPAL_STATES_DEAD = cm:load_value("PAPAL_STATES_DEAD", false, context);
		POPE_CONTROLLING_FACTION = cm:load_value("POPE_CONTROLLING_FACTION", "mk_fact_papacy", context);
		POPE_TRAIT_PENDING = cm:load_value("POPE_TRAIT_PENDING", false, context);
	end
);