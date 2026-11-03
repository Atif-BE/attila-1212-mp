------------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------
--
-- 	MEDIEVAL KINGDOMS 1212 - KINGDOM: ITALY
-- 	By: DETrooper
--
------------------------------------------------------------------------------------------------
------------------------------------------------------------------------------------------------

ITALIAN_FACTIONS = {
	"mk_fact_bologna",
	"mk_fact_genoa",
	"mk_fact_milan",
	"mk_fact_naples",
	"mk_fact_pisa",
	"mk_fact_savoy",
	"mk_fact_sicily",
	"mk_fact_venice",
	"mk_fact_verona"
};

ITALIAN_KINGDOM_FACTION = "NIL";
ITALIAN_KINGDOM_REGIONS_OWNED = false;

function Add_Kingdom_Italy_Listeners()
	-- MP fixes submod (KITA-2): registered even once formed, so a saved offer's answer is still handled.
	MP_Choice_Register("mpfix_form_kingdom_italy", Italian_Kingdom_MP_Choice, true); -- MPC-1: snoozable

	if ITALIAN_KINGDOM_FACTION == "NIL" then
		cm:add_listener(
			"FactionTurnStart_Italy_Check",
			"FactionTurnStart",
			true,
			function(context) Italy_Check(context) end,
			true
		);
		cm:add_listener(
			"SettlementOccupied_Italian_Regions_Check",
			"SettlementOccupied",
			true,
			function(context) Italian_Regions_Check(context) end,
			true
		);
	end

	-- MP fixes submod (DEC-UI-3): registered in MP too, so the view-only panel shows it (tooltip and map are UI only).
	Register_Decision(
		"form_kingdom_italy", 
		function() 	
			local conditionstring = "Conditions:\n\n([[rgba:8:201:27:150]]Y[[/rgba]]) - Is an Italian faction.\n([[rgba:8:201:27:150]]Y[[/rgba:8:201:27:150]]) - The Kingdom of Italy does not yet exist.\n";
			local faction_name = cm:get_local_faction();

			if mkHRE then
				if faction_name == mkHRE.emperor_key then
					conditionstring = conditionstring.."([[rgba:255:0:0:150]]X[[/rgba]]) - Is not the Holy Roman Emperor.\n";
				else
					conditionstring = conditionstring.."([[rgba:8:201:27:150]]Y[[/rgba]]) - Is not the Holy Roman Emperor.\n";
				end
			end

			for i = 1, #REGIONS_ITALY do
				local region = cm:model():world():region_manager():region_by_key(REGIONS_ITALY[i]);
				
				if region:owning_faction():name() == cm:get_local_faction() then
					conditionstring = conditionstring.."([[rgba:8:201:27:150]]Y[[/rgba]]) - Own the region of "..REGIONS_NAMES_LOCALISATION[REGIONS_ITALY[i]]..".\n";
				else
					conditionstring = conditionstring.."([[rgba:255:0:0:150]]X[[/rgba]]) - Own the region of "..REGIONS_NAMES_LOCALISATION[REGIONS_ITALY[i]]..".\n";
				end
			end
			
			conditionstring = conditionstring.."\nEffects:\n\n- Become the [[rgba:255:215:0:215]]Kingdom of Italy[[/rgba]].";
		
			return conditionstring;
		end, 
		REGIONS_ITALY, 
		{map_name = "kingdom_italy_map", x = "500", y = "500", map_pips = REGIONS_ITALY_FACTION_PIPS_LOCATIONS},
		Italian_Kingdom_Formed
	);

	if cm:is_multiplayer() == true then
		-- MP fixes submod (DEC-1): added for every human Italian faction from model data, so every machine holds the
		-- same list. Run on every load (Add_Decision skips duplicates), so MP saves from before the panel get it.
		if ITALIAN_KINGDOM_FACTION == "NIL" then
			for i = 1, #ITALIAN_FACTIONS do
				local candidate = cm:model():world():faction_by_key(ITALIAN_FACTIONS[i]);

				if not candidate:is_null_interface() and candidate:is_human() then
					Add_Decision("form_kingdom_italy", ITALIAN_FACTIONS[i], false, false, true);
				end
			end
		end
	else
		if cm:is_new_game() then
			local faction_name = cm:get_local_faction();
			
			if HasValue(ITALIAN_FACTIONS, faction_name) then
				Add_Decision("form_kingdom_italy", faction_name, false, false, true);
			end
		end
	end
end

function Italy_Check(context)
	local faction_name = context:faction():name();

	if HasValue(ITALIAN_FACTIONS, faction_name) then
		Italian_Regions_Check(context, true);
	end
end

function Italian_Regions_Check(context, turn_start)
	local faction_name = context:faction():name();
	local had_regions = ITALIAN_KINGDOM_REGIONS_OWNED;
	local has_regions = Has_Required_Regions(faction_name, REGIONS_ITALY);
	ITALIAN_KINGDOM_REGIONS_OWNED = has_regions;
		
	if has_regions == true then
		if context:faction():is_human() == false then
			Italian_Kingdom_Formed(faction_name);
		elseif not mkHRE or faction_name ~= mkHRE.emperor_key then
			if cm:is_multiplayer() == true then
				-- MP fixes submod (KITA-2): as in SP, the decision is the Italian factions'. It is asked through a
				-- synced dilemma instead of a panel click; "Not yet" asks again next turn, "Not for 15 turns" after 15, "Never" never (MPC-1), and a
				-- capture only asks when it completes the regions (as KPOL-2).
				if HasValue(ITALIAN_FACTIONS, faction_name) then
					Enable_Decision("form_kingdom_italy", faction_name);

					-- Only its own capture: the tracker is shared, and other factions' checks (captures, other candidates' turn starts)
					-- overwrite it; its own turn start has just refreshed it.
					if turn_start ~= true and had_regions ~= true then
						MP_Choice_Clear_Snooze(faction_name, "mpfix_form_kingdom_italy"); -- MPC-1: newly completed, ask even if snoozed ("Never" stays)
					end

					if turn_start == true or had_regions ~= true then
						Decision_MP_Offer(faction_name, "mpfix_form_kingdom_italy", {});
					end
				end
			else
				Enable_Decision("form_kingdom_italy");
			end
		end
	end
end

-- MP fixes submod (KITA-2): the answer arrives on every machine (DilemmaChoiceMadeEvent). 0 = proclaim the kingdom.
function Italian_Kingdom_MP_Choice(faction_name, choice, data)
	if choice == 0 and ITALIAN_KINGDOM_FACTION == "NIL" and Has_Required_Regions(faction_name, REGIONS_ITALY) then
		Italian_Kingdom_Formed(faction_name);
	end
end

function Italian_Kingdom_Formed(faction_name)
	FACTIONS_DFN_LEVEL[faction_name] = 4;
	ITALIAN_KINGDOM_FACTION = faction_name;
	Rename_Faction(faction_name, faction_name.."_lvl"..tostring(FACTIONS_DFN_LEVEL[faction_name]));

	if cm:is_multiplayer() == false then
		Remove_Decision("form_kingdom_italy");
		Add_Decision("found_an_empire", faction_name, false, false);
	else
		-- MP fixes submod (DEC-1): every Italian faction's, whoever formed it.
		for i = 1, #ITALIAN_FACTIONS do
			Remove_Decision("form_kingdom_italy", ITALIAN_FACTIONS[i]);
		end
	end

	cm:show_message_event(
		faction_name, 
		"message_event_text_text_mk_event_Italian_kingdom_formed_title", 
		"message_event_text_text_mk_event_Italian_kingdom_formed_primary",
		"message_event_text_text_mk_event_Italian_kingdom_formed_secondary",
		true, 
		721
	);

	cm:remove_listener("FactionTurnStart_Italy_Check");
	cm:remove_listener("SettlementOccupied_Italian_Regions_Check");
end

--------------------------------------------------------------
----------------------- SAVING / LOADING ---------------------
--------------------------------------------------------------
cm:register_saving_game_callback(
	function(context)
		cm:save_value("ITALIAN_KINGDOM_FACTION", ITALIAN_KINGDOM_FACTION, context);
		cm:save_value("ITALIAN_KINGDOM_REGIONS_OWNED", ITALIAN_KINGDOM_REGIONS_OWNED, context);
	end
);

cm:register_loading_game_callback(
	function(context)
		ITALIAN_KINGDOM_FACTION = cm:load_value("ITALIAN_KINGDOM_FACTION", "NIL", context);
		ITALIAN_KINGDOM_REGIONS_OWNED = cm:load_value("ITALIAN_KINGDOM_REGIONS_OWNED", false, context);
	end
);
