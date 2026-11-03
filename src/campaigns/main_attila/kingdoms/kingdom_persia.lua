----------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------
--
-- 	MEDIEVAL KINGDOMS 1212 - KINGDOM: PERSIAN EMPIRE
-- 	By: DETrooper
--
----------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------

GHURIDS_KEY = "mk_fact_ghurids";
HAZARASPIDS_KEY = "mk_fact_hazaraspids";
ILDEGIZIDS_KEY = "mk_fact_ildegizids";
SALGHURIDS_KEY = "mk_fact_salghurids";
PERSIAN_EMPIRE_FACTION = "NIL";
PERSIAN_EMPIRE_REGIONS_OWNED = false;
PERSIAN_EMPIRE_CANDIDATES = {GHURIDS_KEY, HAZARASPIDS_KEY, ILDEGIZIDS_KEY, SALGHURIDS_KEY}; -- MP fixes submod (KPER-2): the factions that hold the decision

function Add_Kingdom_Persia_Listeners()
	-- MP fixes submod (KPER-2): registered even once formed, so a saved offer's answer is still handled.
	MP_Choice_Register("mpfix_form_empire_persia", Persian_Empire_MP_Choice, true); -- MPC-1: snoozable

	if PERSIAN_EMPIRE_FACTION == "NIL" then
		cm:add_listener(
			"FactionTurnStart_Persian_Empire_Check",
			"FactionTurnStart",
			true,
			function(context) Persian_Empire_Check(context) end,
			true
		);
		cm:add_listener(
			"SettlementOccupied_Persian_Empire_Regions_Check",
			"SettlementOccupied",
			true,
			function(context) Persian_Empire_Regions_Check(context) end,
			true
		);
	end

	-- MP fixes submod (DEC-UI-3): registered in MP too, so the view-only panel shows it (tooltip and map are UI only).
	Register_Decision(
		"form_empire_persia", 
		function() 	
			local conditionstring = "Conditions:\n\n([[rgba:8:201:27:150]]Y[[/rgba]]) - Is the Ghurid Sultanate, Hazaraspid Atabegate, Ildegizid Atabegate, or Salghurid Atabegate.\n([[rgba:8:201:27:150]]Y[[/rgba:8:201:27:150]]) - The Persian Empire does not yet exist.\n";
			local faction_name = cm:get_local_faction();

			if mkHRE and HasValue(mkHRE.factions, faction_name) then
				conditionstring = conditionstring.."([[rgba:255:0:0:150]]X[[/rgba]]) - Is not a member of the Holy Roman Empire.\n";
			else
				conditionstring = conditionstring.."([[rgba:8:201:27:150]]Y[[/rgba]]) - Is not a member of the Holy Roman Empire.\n";
			end

			for i = 1, #REGIONS_PERSIA do
				local region = cm:model():world():region_manager():region_by_key(REGIONS_PERSIA[i]);
				
				if region:owning_faction():name() == cm:get_local_faction() then
					conditionstring = conditionstring.."([[rgba:8:201:27:150]]Y[[/rgba]]) - Own the region of "..REGIONS_NAMES_LOCALISATION[REGIONS_PERSIA[i]]..".\n";
				else
					conditionstring = conditionstring.."([[rgba:255:0:0:150]]X[[/rgba]]) - Own the region of "..REGIONS_NAMES_LOCALISATION[REGIONS_PERSIA[i]]..".\n";
				end
			end
		
			conditionstring = conditionstring.."\nEffects:\n\n- Become the [[rgba:255:215:0:215]]Persian Empire[[/rgba]].";
		
			return conditionstring;
		end, 
		REGIONS_PERSIA, 
		{map_name = "kingdom_persia_map", x = "650", y = "650", map_pips = REGIONS_ILKHANATE_PERSIA_FACTION_PIPS_LOCATIONS},
		Persian_Empire_Formed
	);

	if cm:is_multiplayer() == true then
		-- MP fixes submod (DEC-1): added for every human Ghurid, Hazaraspid, Ildegizid or Salghurid faction from model data,
		-- as a priority decision like SP's, so every machine holds the same list. Run on every load (Add_Decision skips
		-- duplicates), so MP saves from before the panel get it.
		if PERSIAN_EMPIRE_FACTION == "NIL" then
			for i = 1, #PERSIAN_EMPIRE_CANDIDATES do
				local candidate = cm:model():world():faction_by_key(PERSIAN_EMPIRE_CANDIDATES[i]);

				if not candidate:is_null_interface() and candidate:is_human() then
					Add_Decision("form_empire_persia", PERSIAN_EMPIRE_CANDIDATES[i], false, true);
				end
			end
		end
	else
		if cm:is_new_game() then
			local faction_name = cm:get_local_faction();
			
			if faction_name == GHURIDS_KEY or faction_name == HAZARASPIDS_KEY or faction_name == ILDEGIZIDS_KEY or faction_name == SALGHURIDS_KEY then
				Add_Decision("form_empire_persia", faction_name, false, true);
			end
		end
	end
end

function Persian_Empire_Check(context)
	local faction_name = context:faction():name();
	
	if faction_name == GHURIDS_KEY or faction_name == HAZARASPIDS_KEY or faction_name == ILDEGIZIDS_KEY or faction_name == SALGHURIDS_KEY then
		Persian_Empire_Regions_Check(context, true);
	end
end

function Persian_Empire_Regions_Check(context, turn_start)
	local faction_name = context:faction():name();
	local had_regions = PERSIAN_EMPIRE_REGIONS_OWNED;
	local has_regions = Has_Required_Regions(faction_name, REGIONS_PERSIA);
	PERSIAN_EMPIRE_REGIONS_OWNED = has_regions;

	if has_regions == true then
		if context:faction():is_human() == false then
			Persian_Empire_Formed(faction_name);
		elseif (not mkHRE or (mkHRE and HasValue(mkHRE.factions, faction_name) ~= true)) then
			if cm:is_multiplayer() == true then
				-- MP fixes submod (KPER-2): as in SP, the decision is the Persian factions'. It is asked through a synced
				-- dilemma instead of a panel click; "Not yet" asks again next turn, "Not for 15 turns" after 15, "Never" never (MPC-1), and a capture only asks
				-- when it completes the regions (as KPOL-2).
				if HasValue(PERSIAN_EMPIRE_CANDIDATES, faction_name) then
					Enable_Decision("form_empire_persia", faction_name);

					-- Only its own capture: the tracker is shared, and other factions' checks (captures, other candidates' turn starts)
					-- overwrite it; its own turn start has just refreshed it.
					if turn_start ~= true and had_regions ~= true then
						MP_Choice_Clear_Snooze(faction_name, "mpfix_form_empire_persia"); -- MPC-1: newly completed, ask even if snoozed ("Never" stays)
					end

					if turn_start == true or had_regions ~= true then
						Decision_MP_Offer(faction_name, "mpfix_form_empire_persia", {});
					end
				end
			else
				Enable_Decision("form_empire_persia");
			end
		end		
	end
end

-- MP fixes submod (KPER-2): the answer arrives on every machine (DilemmaChoiceMadeEvent). 0 = proclaim the empire.
function Persian_Empire_MP_Choice(faction_name, choice, data)
	if choice == 0 and PERSIAN_EMPIRE_FACTION == "NIL" and Has_Required_Regions(faction_name, REGIONS_PERSIA) then
		Persian_Empire_Formed(faction_name);
	end
end

function Persian_Empire_Formed(faction_name)
	FACTIONS_DFN_LEVEL[faction_name] = 4;
	PERSIAN_EMPIRE_FACTION = faction_name;
	Rename_Faction(faction_name, faction_name.."_lvl"..tostring(FACTIONS_DFN_LEVEL[faction_name]));

	if cm:is_multiplayer() == false then
		Remove_Decision("form_empire_persia");

		if IRONMAN_ENABLED then
			Unlock_Achievement("achievement_king_of_kings");
		end
	else
		-- MP fixes submod (DEC-1): every Persian faction's, whoever formed it.
		for i = 1, #PERSIAN_EMPIRE_CANDIDATES do
			Remove_Decision("form_empire_persia", PERSIAN_EMPIRE_CANDIDATES[i]);
		end
	end

	cm:show_message_event(
		faction_name, 
		"message_event_text_text_mk_event_persian_empire_formed_title", 
		"message_event_text_text_mk_event_persian_empire_formed_primary",
		"message_event_text_text_mk_event_persian_empire_formed_secondary",
		true, 
		720
	);

	if NICKNAMES then
		Add_Character_Nickname(cm:model():world():faction_by_key(faction_name):faction_leader():cqi(), "the_glorious", false);
	end

	cm:remove_listener("FactionTurnStart_Persian_Empire_Check");
	cm:remove_listener("SettlementOccupied_Persian_Empire_Regions_Check");
end

--------------------------------------------------------------
----------------------- SAVING / LOADING ---------------------
--------------------------------------------------------------
cm:register_saving_game_callback(
	function(context)
		cm:save_value("PERSIAN_EMPIRE_FACTION", PERSIAN_EMPIRE_FACTION, context);
		cm:save_value("PERSIAN_EMPIRE_REGIONS_OWNED", PERSIAN_EMPIRE_REGIONS_OWNED, context);
	end
);

cm:register_loading_game_callback(
	function(context)
		PERSIAN_EMPIRE_FACTION = cm:load_value("PERSIAN_EMPIRE_FACTION", "NIL", context);
		PERSIAN_EMPIRE_REGIONS_OWNED = cm:load_value("PERSIAN_EMPIRE_REGIONS_OWNED", false, context);
	end
);
