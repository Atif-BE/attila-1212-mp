-------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------
--
-- 	MEDIEVAL KINGDOMS 1212 - KINGDOM: SPAIN
-- 	By: DETrooper
--
-------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------

ARAGON_KEY = "mk_fact_aragon";
CASTILE_KEY = "mk_fact_castile";
NAVARRE_KEY = "mk_fact_navarre";
SPANISH_KINGDOM_MISSION_TURN = 4;

SPANISH_KINGDOM_FACTION = "NIL";
SPANISH_KINGDOM_REGIONS_OWNED = false;
SPANISH_KINGDOM_CANDIDATES = {ARAGON_KEY, CASTILE_KEY, NAVARRE_KEY}; -- MP fixes submod (KSPA-2): the factions that hold the decision

function Add_Kingdom_Spain_Listeners()
	-- MP fixes submod (KSPA-2): registered even once formed, so a saved offer's answer is still handled.
	MP_Choice_Register("mpfix_form_kingdom_spain", Spanish_Kingdom_MP_Choice, true); -- MPC-1: snoozable

	if SPANISH_KINGDOM_FACTION == "NIL" then
		cm:add_listener(
			"FactionTurnStart_Spain_Check",
			"FactionTurnStart",
			true,
			function(context) Spain_Check(context) end,
			true
		);
		cm:add_listener(
			"SettlementOccupied_Spanish_Regions_Check",
			"SettlementOccupied",
			true,
			function(context) Spanish_Regions_Check(context) end,
			true
		);
	end

	-- MP fixes submod (DEC-UI-3): registered in MP too, so the view-only panel shows it (tooltip and map are UI only).
	Register_Decision(
		"form_kingdom_spain", 
		function() 	
			local conditionstring = "Conditions:\n\n([[rgba:8:201:27:150]]Y[[/rgba]]) - Is the Crown of Aragon, Kingdom of Castile, or Kingdom of Navarre.\n([[rgba:8:201:27:150]]Y[[/rgba:8:201:27:150]]) - The Kingdom of Spain does not yet exist.\n";
			local faction_name = cm:get_local_faction();

			if mkHRE then
				if faction_name == mkHRE.emperor_key then
					conditionstring = conditionstring.."([[rgba:255:0:0:150]]X[[/rgba]]) - Is not the Holy Roman Emperor.\n";
				else
					conditionstring = conditionstring.."([[rgba:8:201:27:150]]Y[[/rgba]]) - Is not the Holy Roman Emperor.\n";
				end
			end

			for i = 1, #REGIONS_SPAIN_NO_PORTUGAL do
				local region = cm:model():world():region_manager():region_by_key(REGIONS_SPAIN_NO_PORTUGAL[i]);
				
				if region:owning_faction():name() == cm:get_local_faction() then
					conditionstring = conditionstring.."([[rgba:8:201:27:150]]Y[[/rgba]]) - Own the region of "..REGIONS_NAMES_LOCALISATION[REGIONS_SPAIN_NO_PORTUGAL[i]]..".\n";
				else
					conditionstring = conditionstring.."([[rgba:255:0:0:150]]X[[/rgba]]) - Own the region of "..REGIONS_NAMES_LOCALISATION[REGIONS_SPAIN_NO_PORTUGAL[i]]..".\n";
				end
			end
		
			conditionstring = conditionstring.."\nEffects:\n\n- Become the [[rgba:255:215:0:215]]Kingdom of Spain[[/rgba]].";
		
			return conditionstring;
		end, 
		REGIONS_SPAIN_NO_PORTUGAL, 
		{map_name = "kingdom_spain_map", x = "500", y = "500", map_pips = REGIONS_SPAIN_FACTION_PIPS_LOCATIONS},
		Spanish_Kingdom_Formed
	);

	if cm:is_multiplayer() == true then
		-- MP fixes submod (DEC-1): added for every human Aragon, Castile or Navarre from model data, so every machine
		-- holds the same list. Run on every load (Add_Decision skips duplicates), so MP saves from before the panel get it.
		if SPANISH_KINGDOM_FACTION == "NIL" then
			for i = 1, #SPANISH_KINGDOM_CANDIDATES do
				local candidate = cm:model():world():faction_by_key(SPANISH_KINGDOM_CANDIDATES[i]);

				if not candidate:is_null_interface() and candidate:is_human() then
					Add_Decision("form_kingdom_spain", SPANISH_KINGDOM_CANDIDATES[i], false, true);
				end
			end
		end
	else
		if cm:is_new_game() then
			local faction_name = cm:get_local_faction();
			
			if faction_name == ARAGON_KEY or faction_name == CASTILE_KEY or faction_name == NAVARRE_KEY then
				Add_Decision("form_kingdom_spain", faction_name, false, true);
			end
		end
	end
end

function Spain_Check(context)
	local faction_name = context:faction():name();
	
	if faction_name == ARAGON_KEY or faction_name == CASTILE_KEY or faction_name == NAVARRE_KEY then
		Spanish_Regions_Check(context, true);
	end
end

function Spanish_Regions_Check(context, turn_start)
	local faction_name = context:faction():name();
	local had_regions = SPANISH_KINGDOM_REGIONS_OWNED;
	local has_regions = Has_Required_Regions(faction_name, REGIONS_SPAIN_NO_PORTUGAL);
	SPANISH_KINGDOM_REGIONS_OWNED = has_regions;
		
	if has_regions == true then
		if context:faction():is_human() == false then
			Spanish_Kingdom_Formed(faction_name);
		elseif not mkHRE or faction_name ~= mkHRE.emperor_key then
			if cm:is_multiplayer() == true then
				-- MP fixes submod (KSPA-2): as in SP, the decision is Aragon's, Castile's or Navarre's. It is asked
				-- through a synced dilemma instead of a panel click; "Not yet" asks again next turn, "Not for 15 turns" after 15, "Never" never (MPC-1),
				-- and a capture only asks when it completes the regions (as KPOL-2).
				if HasValue(SPANISH_KINGDOM_CANDIDATES, faction_name) then
					Enable_Decision("form_kingdom_spain", faction_name);

					-- Only its own capture: the tracker is shared, and other factions' checks (captures, other candidates' turn starts)
					-- overwrite it; its own turn start has just refreshed it.
					if turn_start ~= true and had_regions ~= true then
						MP_Choice_Clear_Snooze(faction_name, "mpfix_form_kingdom_spain"); -- MPC-1: newly completed, ask even if snoozed ("Never" stays)
					end

					if turn_start == true or had_regions ~= true then
						Decision_MP_Offer(faction_name, "mpfix_form_kingdom_spain", {});
					end
				end
			else
				Enable_Decision("form_kingdom_spain");
			end
		end
	end
end

-- MP fixes submod (KSPA-2): the answer arrives on every machine (DilemmaChoiceMadeEvent). 0 = proclaim the kingdom.
function Spanish_Kingdom_MP_Choice(faction_name, choice, data)
	if choice == 0 and SPANISH_KINGDOM_FACTION == "NIL" and Has_Required_Regions(faction_name, REGIONS_SPAIN_NO_PORTUGAL) then
		Spanish_Kingdom_Formed(faction_name);
	end
end

function Spanish_Kingdom_Formed(faction_name)
	FACTIONS_DFN_LEVEL[faction_name] = 4;
	SPANISH_KINGDOM_FACTION = faction_name;
	Rename_Faction(faction_name, faction_name.."_lvl"..tostring(FACTIONS_DFN_LEVEL[faction_name]));

	if cm:is_multiplayer() == false then
		Remove_Decision("form_kingdom_spain");
		Add_Decision("found_an_empire", faction_name, false, false);
	else
		-- MP fixes submod (DEC-1): every Spanish faction's, whoever formed it.
		for i = 1, #SPANISH_KINGDOM_CANDIDATES do
			Remove_Decision("form_kingdom_spain", SPANISH_KINGDOM_CANDIDATES[i]);
		end
	end

	cm:show_message_event(
		faction_name, 
		"message_event_text_text_mk_event_spanish_kingdom_formed_title", 
		"message_event_text_text_mk_event_spanish_kingdom_formed_primary",
		"message_event_text_text_mk_event_spanish_kingdom_formed_secondary_"..faction_name,
		true, 
		722
	);

	cm:remove_listener("FactionTurnStart_Spain_Check");
	cm:remove_listener("SettlementOccupied_Spanish_Regions_Check");
end

--------------------------------------------------------------
----------------------- SAVING / LOADING ---------------------
--------------------------------------------------------------
cm:register_saving_game_callback(
	function(context)
		cm:save_value("SPANISH_KINGDOM_FACTION", SPANISH_KINGDOM_FACTION, context);
		cm:save_value("SPANISH_KINGDOM_REGIONS_OWNED", SPANISH_KINGDOM_REGIONS_OWNED, context);
	end
);

cm:register_loading_game_callback(
	function(context)
		SPANISH_KINGDOM_FACTION = cm:load_value("SPANISH_KINGDOM_FACTION", "NIL", context);
		SPANISH_KINGDOM_REGIONS_OWNED = cm:load_value("SPANISH_KINGDOM_REGIONS_OWNED", false, context);
	end
);
