-----------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------
--
-- 	MEDIEVAL KINGDOMS 1212 - MECHANICS: BUFFER STATES
-- 	By: DETrooper
--
-----------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------

function Add_Buffer_States_Listeners()
	cm:add_listener(
		"OnComponentLClickUp_Buffer_UI",
		"ComponentLClickUp",
		true,
		function(context) OnComponentLClickUp_Buffer_UI(context) end,
		true
	);
	cm:add_listener(
		"SettlementSelected_Buffer",
		"SettlementSelected",
		true,
		function(context) OnSettlementSelected_Buffer(context) end,
		true
	);
	cm:add_listener(
		"SettlementDeselected_Buffer",
		"SettlementDeselected",
		true,
		function(context) OnSettlementDeselected_Buffer(context) end,
		true
	);
	cm:add_listener(
		"TimeTrigger_Buffer",
		"TimeTrigger",
		true,
		function(context) OnTimeTrigger_Buffer(context) end,
		true
	);

	CreateBufferStateUI();

	if cm:is_multiplayer() == true then
		cm:add_listener(
			"FactionTurnStart_Buffer_MP",
			"FactionTurnStart",
			true,
			function(context) Buffer_State_MP_Resolve() end,
			true
		);
		cm:add_listener(
			"FactionTurnEnd_Buffer_MP",
			"FactionTurnEnd",
			true,
			function(context) Buffer_State_MP_Resolve() end,
			true
		);

		if MP_Send_Register then
			MP_Send_Register("buffer_release", Buffer_State_MP_Release);
			MP_Send_Register("buffer_transfer", Buffer_State_MP_Transfer_Click);
		end
	end
end

BUFFER_MP_PENDING = {};

function Buffer_MP_Click_Path()
	return MP_Send_Available ~= nil and MP_Send_Available();
end

function Buffer_State_MP_Release(sender, data)
	local region_name = data.region;
	local vassal_faction_name = region_name and REGIONS_LIBERATION_FACTIONS[region_name];

	if not vassal_faction_name or FACTION_TURN ~= sender or BUFFER_MP_PENDING[region_name] then
		return;
	end

	local region = cm:model():world():region_manager():region_by_key(region_name);

	if region:owning_faction():name() ~= sender or cm:model():world():faction_by_key(vassal_faction_name):is_null_interface() or FactionIsAlive(vassal_faction_name) then
		return;
	end

	if mkHRE and mkHRE.factions_start and mkHRE.current_reform then
		if HasValue(mkHRE.factions_start, vassal_faction_name) and mkHRE.current_reform < 9 then
			return;
		end
	end

	local spear_unit = BUFFER_STATE_SPEAR_UNITS[vassal_faction_name];
	local unit_list = "att_rom_cohors";

	if spear_unit then
		unit_list = spear_unit..","..spear_unit..","..spear_unit..","..spear_unit;
	end

	BUFFER_MP_PENDING[region_name] = {sender, vassal_faction_name};

	cm:create_force(
		vassal_faction_name,
		unit_list,
		region_name,
		region:settlement():logical_position_x(),
		region:settlement():logical_position_y(),
		"VassalArmy_"..region_name..cm:model():turn_number(),
		true,
		function(cqi)

		end
	);

	cm:force_make_vassal(sender, vassal_faction_name);

	if FACTIONS_TO_FACTIONS_VASSALIZED then
		Faction_Vassalized(sender, vassal_faction_name, true, false, false);
	end

	if sender == cm:get_local_faction() then
		cm:add_time_trigger("buffer_mp_transfer|"..region_name, 0.1);
	end
end

function Buffer_State_MP_Transfer_Click(sender, data)
	local pending = data.region and BUFFER_MP_PENDING[data.region];

	if pending and pending[1] == sender then
		Buffer_State_MP_Transfer(data.region);
	end
end

function Buffer_State_MP_Transfer(region_name)
	local pending = BUFFER_MP_PENDING[region_name];

	if pending then
		BUFFER_MP_PENDING[region_name] = nil;

		if cm:model():world():region_manager():region_by_key(region_name):owning_faction():name() == pending[1] then
			Transfer_Region_To_Faction(region_name, pending[2]);
		end
	end
end

function Buffer_State_MP_Resolve()
	local regions = {};

	for region_name, _ in pairs(BUFFER_MP_PENDING) do
		table.insert(regions, region_name);
	end

	table.sort(regions);

	for i = 1, #regions do
		Buffer_State_MP_Transfer(regions[i]);
	end
end

function CreateBufferStateUI()
	local root = cm:ui_root();

	root:CreateComponent("Buffer_Warning", "UI/new/buffer_warning");
	local panBufferWarning = UIComponent(root:Find("Buffer_Warning"));

	UIComponent(panBufferWarning:Find("heading_txt")):SetStateText(UI_LOCALISATION["buffer_state_prompt_heading_text"]);
	UIComponent(panBufferWarning:Find("dy_buffer_info")):SetStateText("");
	UIComponent(panBufferWarning:Find("txt")):SetStateText(UI_LOCALISATION["buffer_state_prompt_description"]);
	panBufferWarning:SetVisible(false);
end

function OnComponentLClickUp_Buffer_UI(context)
	if cm:is_multiplayer() == true and (context.string == "button_buffer_confirm" or context.string == "button_buffer_cancel")
		and Region_Trade_Offer_Clicked and Region_Trade_Offer_Clicked(context.component) then
		return;
	end

	if context.string == "button_release_buffer_state" then
		local root = cm:ui_root();
		local panBufferWarning = UIComponent(root:Find("Buffer_Warning"));
	
		if panBufferWarning:Visible() == false then
			local vassal_faction_name = REGIONS_LIBERATION_FACTIONS[REGION_SELECTED];
			local faction_string = Get_DFN_Localisation(vassal_faction_name);
			local region_string = REGIONS_NAMES_LOCALISATION[REGION_SELECTED];
			local dy_buffer_info_uic = UIComponent(panBufferWarning:Find("dy_buffer_info"));
			local scroll_frame_uic = UIComponent(panBufferWarning:Find("scroll_frame"));

			dy_buffer_info_uic:SetStateText(UI_LOCALISATION["buffer_state_prompt_info_pt1"]..faction_string..UI_LOCALISATION["buffer_state_prompt_info_pt2"]..region_string);
			scroll_frame_uic:DestroyChildren();

			if HasValue(FACTIONS_WITH_IMAGES, vassal_faction_name) then
				scroll_frame_uic:CreateComponent("faction_logo", "UI/new/faction_flags/"..vassal_faction_name.."_flag_big");
			else
				scroll_frame_uic:CreateComponent("faction_logo", "UI/new/faction_flags/mk_fact_unknown_flag_big");
			end

			local faction_logo_uic = UIComponent(scroll_frame_uic:Find(0));
			local scroll_frame_uicX, scroll_frame_uicY = scroll_frame_uic:Position();

			faction_logo_uic:SetMoveable(true);
			faction_logo_uic:MoveTo(scroll_frame_uicX + 152, scroll_frame_uicY + 70);
			faction_logo_uic:SetMoveable(false);
			faction_logo_uic:SetInteractive(false);

			panBufferWarning:SetVisible(true);
		else
			BufferPanelClosed(true);
		end
	elseif context.string == "button_buffer_confirm" and cm:is_multiplayer() == true then
		local root = cm:ui_root();
		local btnBuffer = UIComponent(root:Find("button_release_buffer_state"));

		if Buffer_MP_Click_Path() and type(REGION_SELECTED) == "string" and REGION_SELECTED ~= "" and UIComponent(root:Find("Buffer_Warning")):Visible() then
			MP_Send("buffer_release", {region = REGION_SELECTED});
		end

		BufferPanelClosed(false);
		btnBuffer:SetVisible(false);
	elseif context.string == "button_buffer_confirm" then
		local root = cm:ui_root();
		local btnBuffer = UIComponent(root:Find("button_release_buffer_state"));
		local faction_name = FACTION_TURN;
		local faction = cm:model():world():faction_by_key(faction_name);
		local vassal_faction_name = REGIONS_LIBERATION_FACTIONS[REGION_SELECTED];
		local vassal_faction = cm:model():world():faction_by_key(vassal_faction_name);
		local spear_unit = BUFFER_STATE_SPEAR_UNITS[vassal_faction_name];
		local unit_list = "";

		if spear_unit then
			unit_list = spear_unit..","..spear_unit..","..spear_unit..","..spear_unit;
		else
			-- We need to give them something even if it's inaccurate, otherwise the army will not spawn.
			unit_list = "att_rom_cohors";
		end

		if not FactionIsAlive(vassal_faction_name) then
			local region = cm:model():world():region_manager():region_by_key(REGION_SELECTED);
			local region_x = region:settlement():logical_position_x();
			local region_y = region:settlement():logical_position_y();

			cm:create_force(
				vassal_faction_name,
				unit_list,
				REGION_SELECTED,
				region_x,
				region_y,
				"VassalArmy_"..REGION_SELECTED..cm:model():turn_number(),
				true,
				function(cqi) 

				end
			);

			cm:force_make_vassal(faction_name, vassal_faction_name);
			cm:add_time_trigger("region_transfer", 0.1);

			if FACTIONS_TO_FACTIONS_VASSALIZED  then
				Faction_Vassalized(faction_name, vassal_faction_name, true, false, false);
			end
		else
			Transfer_Region_To_Faction(REGION_SELECTED, vassal_faction_name);
		end

		BufferPanelClosed(false);
		btnBuffer:SetVisible(false);
	elseif context.string == "button_buffer_cancel" then
		BufferPanelClosed(false);
	elseif context.string == "root" then
		local root = cm:ui_root();
		local panBufferWarning = UIComponent(root:Find("Buffer_Warning"));
		local btnBuffer = UIComponent(root:Find("button_release_buffer_state"));
	
		if panBufferWarning:Visible() == true then
			panBufferWarning:SetVisible(false);
		end

		if btnBuffer:Visible() == true then
			btnBuffer:SetState("inactive"); 
			btnBuffer:SetVisible(false);
		end
	end
end

function OnSettlementSelected_Buffer(context)
	local root = cm:ui_root();
	local btnBuffer = UIComponent(root:Find("button_release_buffer_state"));
	local faction_name = FACTION_TURN;
	local region_name = context:garrison_residence():region():name();
	local region_owner_name = context:garrison_residence():region():owning_faction():name();

	if btnBuffer:Visible() == true then
		btnBuffer:SetState("inactive"); 
		btnBuffer:SetVisible(false);
	end

	if region_owner_name == faction_name then
		local vassal_faction_name = REGIONS_LIBERATION_FACTIONS[region_name];
		local vassal_faction = cm:model():world():faction_by_key(vassal_faction_name);

		if not FactionIsAlive(vassal_faction_name) then
			-- Don't allow HRE factions to be released as buffer states unless Renovatio Imperii has already occured.
			if mkHRE and mkHRE.factions_start and mkHRE.current_reform then
				if HasValue(mkHRE.factions_start, vassal_faction_name) and mkHRE.current_reform < 9 then
					return;
				end
			end

			if cm:get_local_faction() == FACTION_TURN and (cm:is_multiplayer() == false or Buffer_MP_Click_Path()) then
				btnBuffer:SetState("active");
				btnBuffer:SetVisible(true);
			end
		end
	end
end

function OnSettlementDeselected_Buffer(context)
	local root = cm:ui_root();
	local panBufferWarning = UIComponent(root:Find("Buffer_Warning"));
	local btnBuffer = UIComponent(root:Find("button_release_buffer_state"));

	if panBufferWarning:Visible() == true then
		panBufferWarning:SetVisible(false);
	end

	if btnBuffer:Visible() == true then
		btnBuffer:SetState("inactive"); 
		btnBuffer:SetVisible(false);
	end
end

function OnTimeTrigger_Buffer(context)
	if context.string == "region_transfer" then
		Transfer_Region_To_Faction(REGION_SELECTED, REGIONS_LIBERATION_FACTIONS[REGION_SELECTED]);
	elseif string.sub(context.string, 1, 19) == "buffer_mp_transfer|" then
		MP_Send("buffer_transfer", {region = string.sub(context.string, 20)});
	end
end

function BufferPanelClosed(hover)
	local root = cm:ui_root();
	local panBufferWarning = UIComponent(root:Find("Buffer_Warning"));
	local btnBuffer = UIComponent(root:Find("button_release_buffer_state"));

	panBufferWarning:SetVisible(false);

	if hover == true then
		btnBuffer:SetState("hover");
	else
		btnBuffer:SetState("active");
	end
end

cm:register_saving_game_callback(
	function(context)
		if cm:is_multiplayer() == true then
			local regions = {};
			local pending_string = "";

			for region_name, _ in pairs(BUFFER_MP_PENDING) do
				table.insert(regions, region_name);
			end

			table.sort(regions);

			for i = 1, #regions do
				pending_string = pending_string..regions[i]..","..BUFFER_MP_PENDING[regions[i]][1]..","..BUFFER_MP_PENDING[regions[i]][2]..";";
			end

			cm:save_value("BUFFER_MP_PENDING", pending_string, context);
		end
	end
);

cm:register_loading_game_callback(
	function(context)
		BUFFER_MP_PENDING = {};

		if cm:is_multiplayer() == true then
			local pending_string = cm:load_value("BUFFER_MP_PENDING", "", context);

			for entry in string.gmatch(pending_string, "([^;]+)") do
				local region_name, sender, vassal_faction_name = string.match(entry, "^([^,]+),([^,]+),([^,]+)$");

				if region_name then
					BUFFER_MP_PENDING[region_name] = {sender, vassal_faction_name};
				end
			end
		end
	end
);
