----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------
--
-- 	MEDIEVAL KINGDOMS 1212 - KINGDOM: ARMENIA
-- 	By: DETrooper
--
----------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------

ARMENIA_KEY = "mk_fact_armenia";
ARMENIAN_KINGDOM_FACTION = "NIL";
ARMENIAN_KINGDOM_REGIONS_OWNED = false;

function Add_Kingdom_Armenia_Listeners()
	-- MP fixes submod (KARM-2): registered even once formed, so a saved offer's answer is still handled.
	MP_Choice_Register("mpfix_form_kingdom_armenia", Armenian_Kingdom_MP_Choice, true); -- MPC-1: snoozable

	if ARMENIAN_KINGDOM_FACTION == "NIL" then
		cm:add_listener(
			"FactionTurnStart_Armenia_Check",
			"FactionTurnStart",
			true,
			function(context) Armenia_Check(context) end,
			true
		);
		cm:add_listener(
			"SettlementOccupied_Armenian_Regions_Check",
			"SettlementOccupied",
			true,
			function(context) Armenian_Regions_Check(context) end,
			true
		);
	end


	-- MP fixes submod (DEC-UI-3): registered in MP too, so the view-only panel shows it (tooltip and map are UI only).
	Register_Decision(
		"form_kingdom_armenia", 
		function() 	
			local conditionstring = "Conditions:\n\n([[rgba:8:201:27:150]]Y[[/rgba]]) - Is the Kingdom of Cilicia.\n([[rgba:8:201:27:150]]Y[[/rgba:8:201:27:150]]) - The Kingdom of Armenia does not yet exist.\n";
			local faction_name = cm:get_local_faction();

			if mkHRE then
				if faction_name == mkHRE.emperor_key then
					conditionstring = conditionstring.."([[rgba:255:0:0:150]]X[[/rgba]]) - Is not the Holy Roman Emperor.\n";
				else
					conditionstring = conditionstring.."([[rgba:8:201:27:150]]Y[[/rgba]]) - Is not the Holy Roman Emperor.\n";
				end
			end

			for i = 1, #REGIONS_ARMENIA do
				local region = cm:model():world():region_manager():region_by_key(REGIONS_ARMENIA[i]);
				
				if region:owning_faction():name() == cm:get_local_faction() then
					conditionstring = conditionstring.."([[rgba:8:201:27:150]]Y[[/rgba]]) - Own the region of "..REGIONS_NAMES_LOCALISATION[REGIONS_ARMENIA[i]]..".\n";
				else
					conditionstring = conditionstring.."([[rgba:255:0:0:150]]X[[/rgba]]) - Own the region of "..REGIONS_NAMES_LOCALISATION[REGIONS_ARMENIA[i]]..".\n";
				end
			end
		
			conditionstring = conditionstring.."\nEffects:\n\n- Become the [[rgba:255:215:0:215]]Kingdom of Armenia[[/rgba]].";
		
			return conditionstring;
		end, 
		REGIONS_ARMENIA, 
		{map_name = "kingdom_armenia_map", x = "500", y = "500", map_pips = REGIONS_ARMENIA_FACTION_PIPS_LOCATIONS},
		Armenian_Kingdom_Formed
	);

	if cm:is_multiplayer() == true then
		-- MP fixes submod (DEC-1): added for a human Cilicia from model data, so every machine holds the same
		-- list. Run on every load (Add_Decision skips duplicates), so MP saves from before the panel get it too.
		local armenia = cm:model():world():faction_by_key(ARMENIA_KEY);

		if ARMENIAN_KINGDOM_FACTION == "NIL" and not armenia:is_null_interface() and armenia:is_human() then
			Add_Decision("form_kingdom_armenia", ARMENIA_KEY, false, false, true);
		end
	else
		if cm:is_new_game() then
			local faction_name = cm:get_local_faction();
			
			if faction_name == ARMENIA_KEY then
				Add_Decision("form_kingdom_armenia", faction_name, false, false, true);
			end
		end
	end
end

function Armenia_Check(context)
	local faction_name = context:faction():name();
	
	if faction_name == ARMENIA_KEY then
		Armenian_Regions_Check(context, true);
	end
end

function Armenian_Regions_Check(context, turn_start)
	local faction_name = context:faction():name();
	local had_regions = ARMENIAN_KINGDOM_REGIONS_OWNED;
	local has_regions = Has_Required_Regions(faction_name, REGIONS_ARMENIA);
	ARMENIAN_KINGDOM_REGIONS_OWNED = has_regions;
		
	if has_regions == true then
		if context:faction():is_human() == false then
			Armenian_Kingdom_Formed(faction_name);
		elseif not mkHRE or faction_name ~= mkHRE.emperor_key then
			if cm:is_multiplayer() == true then
				-- MP fixes submod (KARM-2): as in SP, the decision is Cilicia's. It is asked through a synced
				-- dilemma instead of a panel click; "Not yet" asks again next turn, "Not for 15 turns" after 15, "Never" never (MPC-1), and a capture
				-- only asks when it completes the regions (as KPOL-2).
				if faction_name == ARMENIA_KEY then
					Enable_Decision("form_kingdom_armenia", faction_name);

					-- Only its own capture: the tracker is shared, and other factions' checks (captures, other candidates' turn starts)
					-- overwrite it; its own turn start has just refreshed it.
					if turn_start ~= true and had_regions ~= true then
						MP_Choice_Clear_Snooze(faction_name, "mpfix_form_kingdom_armenia"); -- MPC-1: newly completed, ask even if snoozed ("Never" stays)
					end

					if turn_start == true or had_regions ~= true then
						Decision_MP_Offer(faction_name, "mpfix_form_kingdom_armenia", {});
					end
				end
			else
				Enable_Decision("form_kingdom_armenia");
			end
		end
	end
end

-- MP fixes submod (KARM-2): the answer arrives on every machine (DilemmaChoiceMadeEvent). 0 = proclaim the kingdom.
function Armenian_Kingdom_MP_Choice(faction_name, choice, data)
	if choice == 0 and ARMENIAN_KINGDOM_FACTION == "NIL" and Has_Required_Regions(faction_name, REGIONS_ARMENIA) then
		Armenian_Kingdom_Formed(faction_name);
	end
end

function Armenian_Kingdom_Formed(faction_name)
	FACTIONS_DFN_LEVEL[faction_name] = 4;
	ARMENIAN_KINGDOM_FACTION = faction_name;
	Rename_Faction(faction_name, faction_name.."_lvl"..tostring(FACTIONS_DFN_LEVEL[faction_name]));

	if cm:is_multiplayer() == false then
		Remove_Decision("form_kingdom_armenia");
		Add_Decision("found_an_empire", faction_name, false, false);
	else
		Remove_Decision("form_kingdom_armenia", ARMENIA_KEY); -- MP fixes submod (DEC-1): Cilicia's, whoever formed it
	end

	cm:show_message_event(
		faction_name, 
		"message_event_text_text_mk_event_armenian_kingdom_formed_title", 
		"message_event_text_text_mk_event_armenian_kingdom_formed_primary",
		"message_event_text_text_mk_event_armenian_kingdom_formed_secondary",
		true, 
		721
	);

	cm:remove_listener("FactionTurnStart_Armenia_Check");
	cm:remove_listener("SettlementOccupied_Armenian_Regions_Check");
end

--------------------------------------------------------------
----------------------- SAVING / LOADING ---------------------
--------------------------------------------------------------
cm:register_saving_game_callback(
	function(context)
		cm:save_value("ARMENIAN_KINGDOM_FACTION", ARMENIAN_KINGDOM_FACTION, context);
		cm:save_value("ARMENIAN_KINGDOM_REGIONS_OWNED", ARMENIAN_KINGDOM_REGIONS_OWNED, context);
	end
);

cm:register_loading_game_callback(
	function(context)
		ARMENIAN_KINGDOM_FACTION = cm:load_value("ARMENIAN_KINGDOM_FACTION", "NIL", context);
		ARMENIAN_KINGDOM_REGIONS_OWNED = cm:load_value("ARMENIAN_KINGDOM_REGIONS_OWNED", false, context);
	end
);
