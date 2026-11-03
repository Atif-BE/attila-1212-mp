-------------------------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------------------------
--
-- 	MEDIEVAL KINGDOMS 1212 - KINGDOM: GOLDEN HORDE
-- 	By: DETrooper
--
-------------------------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------------------------

JOCHI_KEY = "mk_fact_goldenhorde";
GOLDEN_HORDE_FACTION = "NIL";
GOLDEN_HORDE_REGIONS_OWNED = false;

function Add_Kingdom_Golden_Horde_Listeners()
	-- MP fixes submod (KGH-2): registered even once formed, so a saved offer's answer is still handled.
	MP_Choice_Register("mpfix_form_empire_golden_horde", Golden_Horde_MP_Choice, true); -- MPC-1: snoozable

	if GOLDEN_HORDE_FACTION == "NIL" then
		cm:add_listener(
			"FactionTurnStart_Golden_Horde_Check",
			"FactionTurnStart",
			true,
			function(context) Golden_Horde_Check(context) end,
			true
		);
		cm:add_listener(
			"SettlementOccupied_Golden_Horde_Regions_Check",
			"SettlementOccupied",
			true,
			function(context) Golden_Horde_Regions_Check(context) end,
			true
		);
	end

	-- MP fixes submod (DEC-UI-3): registered in MP too, so the view-only panel shows it (tooltip and map are UI only).
	Register_Decision(
		"form_empire_golden_horde", 
		function() 	
			local conditionstring = "Conditions:\n\n([[rgba:8:201:27:150]]Y[[/rgba]]) - Is the Ulus of Jochi.\n([[rgba:8:201:27:150]]Y[[/rgba:8:201:27:150]]) - The Golden Horde does not yet exist.\n";
			local faction_name = cm:get_local_faction();

			if mkHRE and HasValue(mkHRE.factions, faction_name) then
				conditionstring = conditionstring.."([[rgba:255:0:0:150]]X[[/rgba]]) - Is not a member of the Holy Roman Empire.\n";
			else
				conditionstring = conditionstring.."([[rgba:8:201:27:150]]Y[[/rgba]]) - Is not a member of the Holy Roman Empire.\n";
			end

			for i = 1, #REGIONS_GOLDEN_HORDE do
				local region = cm:model():world():region_manager():region_by_key(REGIONS_GOLDEN_HORDE[i]);
				
				if region:owning_faction():name() == cm:get_local_faction() then
					conditionstring = conditionstring.."([[rgba:8:201:27:150]]Y[[/rgba]]) - Own the region of "..REGIONS_NAMES_LOCALISATION[REGIONS_GOLDEN_HORDE[i]]..".\n";
				else
					conditionstring = conditionstring.."([[rgba:255:0:0:150]]X[[/rgba]]) - Own the region of "..REGIONS_NAMES_LOCALISATION[REGIONS_GOLDEN_HORDE[i]]..".\n";
				end
			end
		
			conditionstring = conditionstring.."\nEffects:\n\n- Become the [[rgba:255:215:0:215]]Golden Horde[[/rgba]].";
		
			return conditionstring;
		end, 
		REGIONS_GOLDEN_HORDE, 
		{map_name = "kingdom_golden_horde_map", x = "1200", y = "900", map_pips = REGIONS_GOLDEN_HORDE_FACTION_PIPS_LOCATIONS},
		Golden_Horde_Formed
	);

	if cm:is_multiplayer() == true then
		-- MP fixes submod (DEC-1): added for a human Ulus of Jochi from model data, as a priority decision like SP's, so every
		-- machine holds the same list. Run on every load (Add_Decision skips duplicates), so MP saves from before the panel get it.
		local candidate = cm:model():world():faction_by_key(JOCHI_KEY);

		if GOLDEN_HORDE_FACTION == "NIL" and not candidate:is_null_interface() and candidate:is_human() then
			Add_Decision("form_empire_golden_horde", JOCHI_KEY, false, true);
		end
	else
		if cm:is_new_game() then
			local faction_name = cm:get_local_faction();
			
			if faction_name == JOCHI_KEY then
				Add_Decision("form_empire_golden_horde", faction_name, false, true);
			end
		end
	end
end

function Golden_Horde_Check(context)
	local faction_name = context:faction():name();
	
	if faction_name == JOCHI_KEY then
		Golden_Horde_Regions_Check(context, true);
	end
end

function Golden_Horde_Regions_Check(context, turn_start)
	local faction_name = context:faction():name();
	local had_regions = GOLDEN_HORDE_REGIONS_OWNED;
	local has_regions = Has_Required_Regions(faction_name, REGIONS_GOLDEN_HORDE);
	GOLDEN_HORDE_REGIONS_OWNED = has_regions;
		
	if has_regions == true then
		if context:faction():is_human() == false then
			Golden_Horde_Formed(faction_name);
		elseif (not mkHRE or (mkHRE and HasValue(mkHRE.factions, faction_name) ~= true)) then
			if cm:is_multiplayer() == true then
				-- MP fixes submod (KGH-2): as in SP, the decision is Ulus of Jochi's. It is asked through a synced dilemma
				-- instead of a panel click; "Not yet" asks again next turn, "Not for 15 turns" after 15, "Never" never (MPC-1), and a capture only asks when
				-- it completes the regions (as KPOL-2).
				if faction_name == JOCHI_KEY then
					Enable_Decision("form_empire_golden_horde", faction_name);

					-- Only its own capture: the tracker is shared, and other factions' checks (captures, other candidates' turn starts)
					-- overwrite it; its own turn start has just refreshed it.
					if turn_start ~= true and had_regions ~= true then
						MP_Choice_Clear_Snooze(faction_name, "mpfix_form_empire_golden_horde"); -- MPC-1: newly completed, ask even if snoozed ("Never" stays)
					end

					if turn_start == true or had_regions ~= true then
						Decision_MP_Offer(faction_name, "mpfix_form_empire_golden_horde", {});
					end
				end
			else
				Enable_Decision("form_empire_golden_horde");
			end
		end	
	end
end

-- MP fixes submod (KGH-2): the answer arrives on every machine (DilemmaChoiceMadeEvent). 0 = proclaim the empire.
function Golden_Horde_MP_Choice(faction_name, choice, data)
	if choice == 0 and GOLDEN_HORDE_FACTION == "NIL" and Has_Required_Regions(faction_name, REGIONS_GOLDEN_HORDE) then
		Golden_Horde_Formed(faction_name);
	end
end

function Golden_Horde_Formed(faction_name)
	FACTIONS_DFN_LEVEL[faction_name] = 5;
	GOLDEN_HORDE_FACTION = faction_name;
	Rename_Faction(faction_name, faction_name.."_lvl"..tostring(FACTIONS_DFN_LEVEL[faction_name]));

	if cm:is_multiplayer() == false then
		Remove_Decision("form_empire_golden_horde");
	else
		Remove_Decision("form_empire_golden_horde", JOCHI_KEY); -- MP fixes submod (DEC-1): Ulus of Jochi's, whoever formed it
	end

	cm:show_message_event(
		faction_name, 
		"message_event_text_text_mk_event_golden_horde_formed_title", 
		"message_event_text_text_mk_event_golden_horde_formed_primary",
		"message_event_text_text_mk_event_golden_horde_formed_secondary",
		true, 
		719
	);

	cm:remove_listener("FactionTurnStart_Golden_Horde_Check");
	cm:remove_listener("SettlementOccupied_Golden_Horde_Regions_Check");
end

--------------------------------------------------------------
----------------------- SAVING / LOADING ---------------------
--------------------------------------------------------------
cm:register_saving_game_callback(
	function(context)
		cm:save_value("GOLDEN_HORDE_FACTION", GOLDEN_HORDE_FACTION, context);
		cm:save_value("GOLDEN_HORDE_REGIONS_OWNED", GOLDEN_HORDE_REGIONS_OWNED, context);
	end
);

cm:register_loading_game_callback(
	function(context)
		GOLDEN_HORDE_FACTION = cm:load_value("GOLDEN_HORDE_FACTION", "NIL", context);
		GOLDEN_HORDE_REGIONS_OWNED = cm:load_value("GOLDEN_HORDE_REGIONS_OWNED", false, context);
	end
);
