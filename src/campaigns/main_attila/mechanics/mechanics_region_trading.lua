-------------------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------------------
--
-- 	MEDIEVAL KINGDOMS 1212 - MECHANICS: REGION TRADING
-- 	By: DETrooper
--
-------------------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------------------

local min_gift_value = 1500; -- Minimum value of a region before the AI will accept it as a gift.
local regions_giving = {}; -- Regions being given to the AI.
local regions_recieving = {}; -- Regions being demanded by the player.
local region_trade_panel_open = false;

function Add_Region_Trading_Listeners()
	cm:add_listener(
		"OnComponentLClickUp_Region_Trading_UI",
		"ComponentLClickUp",
		true,
		function(context) OnComponentLClickUp_Region_Trading_UI(context) end,
		true
	);
	cm:add_listener(
		"OnPanelOpenedCampaign_Region_Trading_UI",
		"PanelOpenedCampaign",
		true,
		function(context) OnPanelOpenedCampaign_Region_Trading_UI(context) end,
		true
	);
	cm:add_listener(
		"TimeTrigger_Region_Trading_UI",
		"TimeTrigger",
		true,
		function(context) TimeTrigger_Region_Trading_UI(context) end,
		true
	);

	if cm:is_multiplayer() == true then
		cm:add_listener(
			"FactionTurnStart_Region_Trade_MP",
			"FactionTurnStart",
			true,
			function(context) Region_Trade_Offers_Turn_Start(context) end,
			true
		);

		if MP_Send_Register then
			MP_Send_Register("region_trade", Region_Trade_MP);
			MP_Send_Register("region_offer", Region_Trade_Offer_MP);
			MP_Send_Register("region_offer_reply", Region_Trade_Offer_Reply_MP);
		end
	end
end

local function Calculate_Region_Value(region, purchaser_name)
	local buildings_list = region:garrison_residence():buildings();
	local owner = region:owning_faction();
	local regionX = region:settlement():logical_position_x();
	local regionY = region:settlement():logical_position_y();
	local farthest_region_distance;
	local value = 0; -- Value of the region.

	-- Increase the value of the region by the sum of the monetary value of its buildings.
	for i = 0, buildings_list:num_items() - 1 do
		local building_value = REGION_TRADING_BUILDING_VALUES[buildings_list:item_at(i):name()] or 0;

		value = value + building_value;
	end

	if purchaser_name then -- Region belongs to the player.
		local purchaser_faction = cm:model():world():faction_by_key(purchaser_name);
		local purchaser_region_list = purchaser_faction:region_list();

		-- Modify value based off the region owner's attitude towards the purchasing faction.
		local stance = cm:model():campaign_ai():strategic_stance_between_factions(owner:name(), purchaser_name);

		if REGION_TRADING_STANCE_MODIFIERS[tostring(stance)] then
			value = value + REGION_TRADING_STANCE_MODIFIERS[tostring(stance)];
		end

		-- Decrease the value of the region by its distance from the purchasing faction's borders.
		for i = 0, purchaser_region_list:num_items() - 1 do
			local purchaser_region = purchaser_region_list:item_at(i);
			local purchaser_region_adjacent_region_list = purchaser_region:adjacent_region_list();
			local purchaser_regionX = purchaser_region:settlement():logical_position_x();
			local purchaser_regionY = purchaser_region:settlement():logical_position_y();
			local purchaser_region_distance = ((purchaser_regionX - regionX) ^ 2 + (purchaser_regionY - regionY) ^ 2) ^ 0.5;

			-- If any of the purchasing faction's regions are adjacent to the traded region, skip the penalty.
			if purchaser_region_adjacent_region_list:num_items() > 0 then
				for k = 0, purchaser_region_adjacent_region_list:num_items() - 1 do
					local adjacent_region = purchaser_region_adjacent_region_list:item_at(k);

					if adjacent_region:name() == region:name() or purchaser_region_distance < 50 then
						farthest_region_distance = "adjacent";
						break;
					end
				end

				if farthest_region_distance == "adjacent" then
					break;
				end
			end

			if not farthest_region_distance or farthest_region_distance < purchaser_region_distance then
				farthest_region_distance = purchaser_region_distance;
			end
		end

		if farthest_region_distance and farthest_region_distance ~= "adjacent" then
			local distance_penalty = math.floor(farthest_region_distance * (value / 500));

			--dev.log(region:name().." pre-penalty value: "..tostring(value));
			value = value - distance_penalty;
			--dev.log(region:name().." post-penalty value: "..tostring(value));
		end
	end

	return value;
end

local function Calculate_Region_Trade_Value()
	local root = cm:ui_root();
	local diplomacy_dropdown_uic = UIComponent(root:Find("diplomacy_dropdown"));
	local offers_panel_uic = UIComponent(diplomacy_dropdown_uic:Find("offers_panel"));
	local offers_list_panel_uic = UIComponent(offers_panel_uic:Find("offers_list_panel"));
	local list_offers_uic = UIComponent(offers_list_panel_uic:Find("list_offers"));
	local list_offers_list_box_uic = UIComponent(list_offers_uic:Find("list_box"));
	local list_demands_uic = UIComponent(offers_list_panel_uic:Find("list_demands"));
	local list_demands_list_box_uic = UIComponent(list_demands_uic:Find("list_box"));
	local button_set1_uic = UIComponent(offers_panel_uic:Find("button_set1"));
	local tx_likelihood_uic = UIComponent(offers_list_panel_uic:Find("tx_likelihood_of_success"));
	local dy_chance_uic = UIComponent(tx_likelihood_uic:Find("dy_chance"));
	local current_trade_weight = 0; -- Current trade weight from the player's side.
	local current_trade_value_other = 0; -- Trade weight of the other faction in diplomacy.
	local regions_checked = 0;

	regions_giving = {}; -- clear table
	regions_recieving = {}; -- clear table

	for i = 0, list_offers_list_box_uic:ChildCount() - 1 do
		local child = UIComponent(list_offers_list_box_uic:Find(i));
		local checkbox_uic = UIComponent(child:Find("checkbox"));

		if checkbox_uic:CurrentState() == "selected" or checkbox_uic:CurrentState() == "selected_hover" or checkbox_uic:CurrentState() == "down" then
			local region = cm:model():world():region_manager():region_by_key(child:Id());

			current_trade_weight = current_trade_weight + Calculate_Region_Value(region, DIPLOMACY_SELECTED_FACTION);

			table.insert(regions_giving, region:name());

			regions_checked = regions_checked + 1;
		end
	end;

	for i = 0, list_demands_list_box_uic:ChildCount() - 1 do
		local child = UIComponent(list_demands_list_box_uic:Find(i));
		local checkbox_uic = UIComponent(child:Find("checkbox"));

		if checkbox_uic:CurrentState() == "selected" or checkbox_uic:CurrentState() == "selected_hover" or checkbox_uic:CurrentState() == "down" then
			local region = cm:model():world():region_manager():region_by_key(child:Id());

			current_trade_value_other = current_trade_value_other + Calculate_Region_Value(region);

			table.insert(regions_recieving, region:name());

			regions_checked = regions_checked + 1;
		end
	end;

	if regions_checked > 0 then
		if current_trade_weight < current_trade_value_other - min_gift_value or (current_trade_weight < min_gift_value and current_trade_value_other <= 0) then
			dy_chance_uic:SetState("low");
			UIComponent(button_set1_uic:Find("button_send")):SetState("inactive");
		elseif current_trade_weight < current_trade_value_other then
			dy_chance_uic:SetState("moderate");
			UIComponent(button_set1_uic:Find("button_send")):SetState("inactive");
		elseif current_trade_weight >= current_trade_value_other and current_trade_weight < current_trade_value_other + (min_gift_value * 2) then
			dy_chance_uic:SetState("moderate");
			UIComponent(button_set1_uic:Find("button_send")):SetState("active");
		elseif current_trade_weight >= current_trade_value_other + (min_gift_value * 2) then
			dy_chance_uic:SetState("high");
			UIComponent(button_set1_uic:Find("button_send")):SetState("active");
		end

		tx_likelihood_uic:SetVisible(true);

		if cm:is_multiplayer() == true then
			local human_target = cm:model():world():faction_by_key(DIPLOMACY_SELECTED_FACTION):is_human();
			local fits = MP_Send_Fits(Region_Trade_MP_Action(human_target), Region_Trade_MP_Data(DIPLOMACY_SELECTED_FACTION, regions_giving, regions_recieving));

			if human_target then
				tx_likelihood_uic:SetVisible(false);

				if fits and not Region_Trade_Offer_Busy(cm:get_local_faction(), DIPLOMACY_SELECTED_FACTION) then
					UIComponent(button_set1_uic:Find("button_send")):SetState("active");
				else
					UIComponent(button_set1_uic:Find("button_send")):SetState("inactive");
				end
			elseif not fits then
				UIComponent(button_set1_uic:Find("button_send")):SetState("inactive");
			end
		end
	else
		tx_likelihood_uic:SetVisible(false);
		UIComponent(button_set1_uic:Find("button_send")):SetState("inactive");
	end
end

function Region_Trade_MP_Action(human_target)
	if human_target then
		return "region_offer";
	end

	return "region_trade";
end

function Region_Trade_MP_Data(target_faction_name, giving, receiving)
	local data = {t = target_faction_name};

	for i = 1, #giving do
		data["g"..tostring(i)] = giving[i];
	end

	for i = 1, #receiving do
		data["d"..tostring(i)] = receiving[i];
	end

	return data;
end

local function Region_Trade_MP_List(data, prefix)
	local list = {};
	local i = 1;

	while data[prefix..tostring(i)] do
		table.insert(list, data[prefix..tostring(i)]);
		i = i + 1;
	end

	return list;
end

local function Region_Trade_MP_Region_Ok(region_name, owner, seen)
	if seen[region_name] then
		return false;
	end

	seen[region_name] = true;

	local region = cm:model():world():region_manager():region_by_key(region_name);

	return not region:is_null_interface()
		and region:owning_faction():name() == owner:name()
		and region_name ~= owner:home_region():name()
		and region:garrison_residence():is_under_siege() ~= true;
end

function Region_Trade_MP_Valid(sender, target_faction_name, giving, receiving, human_target)
	if type(target_faction_name) ~= "string" or target_faction_name == sender or #giving + #receiving == 0 then
		return false;
	end

	local faction = cm:model():world():faction_by_key(sender);
	local target_faction = cm:model():world():faction_by_key(target_faction_name);

	if target_faction:is_null_interface() or not faction:is_human() or target_faction:is_human() ~= (human_target == true) or not FactionIsAlive(sender) or not FactionIsAlive(target_faction_name)
		or faction:is_horde() or target_faction:is_horde() or target_faction:at_war_with(faction) == true
		or (FACTIONS_VASSALIZED_ANNEXING and FACTIONS_VASSALIZED_ANNEXING[target_faction_name] == true) then
		return false;
	end

	local seen = {};

	for i = 1, #giving do
		if not Region_Trade_MP_Region_Ok(giving[i], faction, seen) then
			return false;
		end
	end

	for i = 1, #receiving do
		if not Region_Trade_MP_Region_Ok(receiving[i], target_faction, seen) then
			return false;
		end
	end

	return true;
end

function Region_Trade_MP(sender, data)
	local target_faction_name = data.t;
	local giving = Region_Trade_MP_List(data, "g");
	local receiving = Region_Trade_MP_List(data, "d");
	local giving_value = 0;
	local receiving_value = 0;

	if FACTION_TURN ~= sender or not Region_Trade_MP_Valid(sender, target_faction_name, giving, receiving, false) then
		Region_Trade_MP_Refused(sender);
		return;
	end

	for i = 1, #giving do
		giving_value = giving_value + Calculate_Region_Value(cm:model():world():region_manager():region_by_key(giving[i]), target_faction_name);
	end

	for i = 1, #receiving do
		receiving_value = receiving_value + Calculate_Region_Value(cm:model():world():region_manager():region_by_key(receiving[i]));
	end

	if giving_value < receiving_value or (giving_value < min_gift_value and receiving_value <= 0) then
		Region_Trade_MP_Refused(sender);
		return;
	end

	for i = 1, #giving do
		Transfer_Region_To_Faction(giving[i], target_faction_name);
	end

	for i = 1, #receiving do
		Transfer_Region_To_Faction(receiving[i], sender);
	end
end

REGION_TRADE_OFFERS = {};
REGION_TRADE_OFFER_SERIAL = 0;

local function Region_Trade_Faction_String(faction_name)
	local faction_string = "factions_screen_name_"..faction_name;

	if FACTIONS_DFN_LEVEL and FACTIONS_DFN_LEVEL[faction_name] and FACTIONS_DFN_LEVEL[faction_name] > 1 then
		faction_string = "campaign_localised_strings_string_"..faction_name.."_lvl"..tostring(FACTIONS_DFN_LEVEL[faction_name]);
	end

	return faction_string;
end

local function Region_Trade_Message(faction_name, other_faction_name, key)
	cm:show_message_event(
		faction_name,
		"message_event_text_text_mpfix_region_trade_"..key.."_title",
		Region_Trade_Faction_String(other_faction_name),
		"message_event_text_text_mpfix_region_trade_"..key.."_secondary",
		true,
		704
	);
end

local function Region_Trade_Offer_Targets()
	local targets = {};

	for target_faction_name, _ in pairs(REGION_TRADE_OFFERS) do
		table.insert(targets, target_faction_name);
	end

	table.sort(targets);

	return targets;
end

function Region_Trade_Offer_Busy(sender, target_faction_name)
	if REGION_TRADE_OFFERS[target_faction_name] or REGION_TRADE_OFFERS[sender] then
		return true;
	end

	local targets = Region_Trade_Offer_Targets();

	for i = 1, #targets do
		if REGION_TRADE_OFFERS[targets[i]].from == sender or REGION_TRADE_OFFERS[targets[i]].from == target_faction_name then
			return true;
		end
	end

	return false;
end

function Region_Trade_Offer_MP(sender, data)
	local target_faction_name = data.t;
	local giving = Region_Trade_MP_List(data, "g");
	local receiving = Region_Trade_MP_List(data, "d");

	if FACTION_TURN ~= sender or not Region_Trade_MP_Valid(sender, target_faction_name, giving, receiving, true) or Region_Trade_Offer_Busy(sender, target_faction_name) then
		Region_Trade_MP_Refused(sender);
		return;
	end

	REGION_TRADE_OFFER_SERIAL = REGION_TRADE_OFFER_SERIAL + 1;
	REGION_TRADE_OFFERS[target_faction_name] = {id = REGION_TRADE_OFFER_SERIAL, from = sender, turn = cm:model():turn_number(), giving = giving, receiving = receiving};

	Region_Trade_Message(sender, target_faction_name, "offer_sent");
	Region_Trade_Message(target_faction_name, sender, "offer");

	if target_faction_name == cm:get_local_faction() then
		Region_Trade_Offer_Show_Protected();
	end
end

function Region_Trade_Offer_Reply_MP(sender, data)
	local offer = REGION_TRADE_OFFERS[sender];

	if not offer or offer.from ~= data.f or tostring(offer.id) ~= data.n then
		return;
	end

	REGION_TRADE_OFFERS[sender] = nil;

	if data.a ~= "1" then
		Region_Trade_Message(offer.from, sender, "declined");
		return;
	end

	if not Region_Trade_MP_Valid(offer.from, sender, offer.giving, offer.receiving, true) then
		Region_Trade_MP_Refused(offer.from);
		Region_Trade_MP_Refused(sender);
		return;
	end

	for i = 1, #offer.giving do
		Transfer_Region_To_Faction(offer.giving[i], sender);
	end

	for i = 1, #offer.receiving do
		Transfer_Region_To_Faction(offer.receiving[i], offer.from);
	end

	Region_Trade_Message(offer.from, sender, "accepted");
	Region_Trade_Message(sender, offer.from, "accepted");
end

function Region_Trade_Offers_Turn_Start(context)
	local faction_name = context:faction():name();
	local targets = Region_Trade_Offer_Targets();

	for i = 1, #targets do
		local offer = REGION_TRADE_OFFERS[targets[i]];

		if (offer.from == faction_name and cm:model():turn_number() > offer.turn) or not FactionIsAlive(offer.from) or not FactionIsAlive(targets[i]) then
			REGION_TRADE_OFFERS[targets[i]] = nil;

			Region_Trade_Message(offer.from, targets[i], "lapsed");
			Region_Trade_Message(targets[i], offer.from, "lapsed");

			if targets[i] == cm:get_local_faction() then
				Region_Trade_Offer_Hide_Protected();
			end
		end
	end

	if REGION_TRADE_OFFERS[faction_name] and faction_name == cm:get_local_faction() then
		Region_Trade_Offer_Show_Protected();
	end
end

function Region_Trade_Offer_Hide_Protected()
	local ok, err = pcall(function()
		local panel = cm:ui_root():Find("Region_Trade_Offer");

		if panel then
			UIComponent(panel):SetVisible(false);
		end
	end);

	if not ok then
		script_error("Region trade offer panel: "..tostring(err));
	end
end

function Region_Trade_Offer_Show_Protected()
	local ok, err = pcall(Region_Trade_Offer_Show);

	if not ok then
		script_error("Region trade offer panel: "..tostring(err));
	end
end

local function Region_Trade_Offer_Region_Lines(regions)
	local text = "";

	if #regions == 0 then
		return "\n- nothing";
	end

	for i = 1, #regions do
		text = text.."\n- "..(REGIONS_NAMES_LOCALISATION[regions[i]] or regions[i]);
	end

	return text;
end

function Region_Trade_Offer_Show()
	local offer = REGION_TRADE_OFFERS[cm:get_local_faction()];

	if not offer then
		return;
	end

	local root = cm:ui_root();

	if not root:Find("Region_Trade_Offer") then
		root:CreateComponent("Region_Trade_Offer", "UI/new/buffer_warning");
	end

	local panel_uic = UIComponent(root:Find("Region_Trade_Offer"));
	local scroll_frame_uic = UIComponent(panel_uic:Find("scroll_frame"));
	local info = Get_DFN_Localisation(offer.from).." offers a trade of regions.\n\nWe give:"..Region_Trade_Offer_Region_Lines(offer.receiving).."\n\nWe receive:"..Region_Trade_Offer_Region_Lines(offer.giving);

	UIComponent(panel_uic:Find("heading_txt")):SetStateText("Region Trade Offer");
	UIComponent(panel_uic:Find("dy_buffer_info")):SetStateText(info);
	UIComponent(panel_uic:Find("txt")):SetStateText("Accept to trade these regions now. Decline to refuse. The offer lapses at the start of their next turn.");
	scroll_frame_uic:DestroyChildren();

	if FACTIONS_WITH_IMAGES and HasValue(FACTIONS_WITH_IMAGES, offer.from) then
		scroll_frame_uic:CreateComponent("faction_logo", "UI/new/faction_flags/"..offer.from.."_flag_big");
	else
		scroll_frame_uic:CreateComponent("faction_logo", "UI/new/faction_flags/mk_fact_unknown_flag_big");
	end

	local faction_logo_uic = UIComponent(scroll_frame_uic:Find(0));
	local scroll_frame_uicX, scroll_frame_uicY = scroll_frame_uic:Position();

	faction_logo_uic:SetMoveable(true);
	faction_logo_uic:MoveTo(scroll_frame_uicX + 152, scroll_frame_uicY + 70);
	faction_logo_uic:SetMoveable(false);
	faction_logo_uic:SetInteractive(false);

	panel_uic:SetVisible(true);
end

function Region_Trade_Offer_Clicked(component)
	local ok, result = pcall(function()
		local uic = UIComponent(component);

		for i = 1, 12 do
			if uic:Id() == "Region_Trade_Offer" then
				return true;
			elseif uic:Id() == "root" then
				return false;
			end

			local parent = uic:Parent();

			if not parent then
				return false;
			end

			uic = UIComponent(parent);
		end

		return false;
	end);

	return ok and result == true;
end

function Region_Trade_Offer_Answer(accept)
	local offer = REGION_TRADE_OFFERS[cm:get_local_faction()];
	local reply = "0";

	if accept then
		reply = "1";
	end

	if not offer or MP_Send("region_offer_reply", {f = offer.from, a = reply, n = tostring(offer.id)}) then
		UIComponent(cm:ui_root():Find("Region_Trade_Offer")):SetVisible(false);
	end
end

function Region_Trade_MP_Refused(sender)
	cm:show_message_event(
		sender,
		"message_event_text_text_mpfix_region_trade_refused_title",
		"message_event_text_text_mpfix_region_trade_refused_primary",
		"message_event_text_text_mpfix_region_trade_refused_secondary",
		true,
		704
	);
end

local function Process_Region_Trade()
	local root = cm:ui_root();
	local diplomacy_dropdown_uic = UIComponent(root:Find("diplomacy_dropdown"));
	local offers_panel_uic = UIComponent(diplomacy_dropdown_uic:Find("offers_panel"));
	local offers_list_panel_uic = UIComponent(offers_panel_uic:Find("offers_list_panel"));
	local list_offers_uic = UIComponent(offers_list_panel_uic:Find("list_offers"));
	local list_offers_list_box_uic = UIComponent(list_offers_uic:Find("list_box"));
	local list_demands_uic = UIComponent(offers_list_panel_uic:Find("list_demands"));
	local list_demands_list_box_uic = UIComponent(list_demands_uic:Find("list_box"));
	local tx_likelihood_uic = UIComponent(offers_list_panel_uic:Find("tx_likelihood_of_success"));
	local button_set1_uic = UIComponent(offers_panel_uic:Find("button_set1"));
	local faction_name = cm:get_local_faction();

	if cm:is_multiplayer() == true then
		MP_Send(Region_Trade_MP_Action(cm:model():world():faction_by_key(DIPLOMACY_SELECTED_FACTION):is_human()), Region_Trade_MP_Data(DIPLOMACY_SELECTED_FACTION, regions_giving, regions_recieving));
	else
		if #regions_giving > 0 then
			for i = 1, #regions_giving do
				Transfer_Region_To_Faction(regions_giving[i], DIPLOMACY_SELECTED_FACTION);
			end
		end

		if #regions_recieving > 0 then
			for i = 1, #regions_recieving do
				Transfer_Region_To_Faction(regions_recieving[i], faction_name);
			end
		end
	end

	UIComponent(button_set1_uic:Find("button_counteroffer")):SetVisible(true);
	list_offers_list_box_uic:DestroyChildren();
	list_offers_uic:SetVisible(false);
	list_demands_list_box_uic:DestroyChildren();
	list_demands_uic:SetVisible(false);
	tx_likelihood_uic:SetVisible(false);
end

local function Open_Region_Trading_Panel()
	local root = cm:ui_root();
	local diplomacy_dropdown_uic = UIComponent(root:Find("diplomacy_dropdown"));
	local offers_panel_uic = UIComponent(diplomacy_dropdown_uic:Find("offers_panel"));
	local offers_list_panel_uic = UIComponent(offers_panel_uic:Find("offers_list_panel"));
	local button_set1_uic = UIComponent(offers_panel_uic:Find("button_set1"));
	
	UIComponent(offers_panel_uic:Find("current_treaties")):SetVisible(false);
	UIComponent(offers_panel_uic:Find("their_offers")):SetVisible(false);
	UIComponent(offers_panel_uic:Find("your_offers")):SetVisible(false);
	UIComponent(button_set1_uic:Find("button_counteroffer")):SetVisible(false);

	local diplomacy_faction = cm:model():world():faction_by_key(DIPLOMACY_SELECTED_FACTION);
	local diplomacy_faction_capital = diplomacy_faction:home_region():name();
	local diplomacy_faction_regions = diplomacy_faction:region_list();
	local faction = cm:model():world():faction_by_key(cm:get_local_faction());
	local faction_capital = faction:home_region():name();
	local faction_regions = faction:region_list();
	local list_offers_uic = UIComponent(offers_list_panel_uic:Find("list_offers"));
	local list_offers_list_box_uic = UIComponent(list_offers_uic:Find("list_box"));
	local list_demands_uic = UIComponent(offers_list_panel_uic:Find("list_demands"));
	local list_demands_list_box_uic = UIComponent(list_demands_uic:Find("list_box"));
	local tx_likelihood_uic = UIComponent(offers_list_panel_uic:Find("tx_likelihood_of_success"));

	list_offers_list_box_uic:DestroyChildren();
	list_demands_list_box_uic:DestroyChildren();

	for i = 0, faction_regions:num_items() - 1 do
		local region = faction_regions:item_at(i);
		local region_name = region:name();

		if region_name ~= faction_capital and region:garrison_residence():is_under_siege() ~= true then
			UIComponent(list_offers_list_box_uic:CreateComponent(region_name, "ui/new/template_region_list_item")):SetStateText(REGIONS_NAMES_LOCALISATION[region_name]);
		end
	end

	for i = 0, diplomacy_faction_regions:num_items() - 1 do
		local region = diplomacy_faction_regions:item_at(i);
		local region_name = region:name();

		if region_name ~= diplomacy_faction_capital and region:garrison_residence():is_under_siege() ~= true then
			UIComponent(list_demands_list_box_uic:CreateComponent(region_name, "ui/new/template_region_list_item")):SetStateText(REGIONS_NAMES_LOCALISATION[region_name]);
		end
	end

	list_offers_list_box_uic:Layout();
	list_offers_uic:SetVisible(true);
	list_demands_list_box_uic:Layout();
	list_demands_uic:SetVisible(true);
	tx_likelihood_uic:SetVisible(false);
end

function OnComponentLClickUp_Region_Trading_UI(context)
	if (context.string == "button_buffer_confirm" or context.string == "button_buffer_cancel") and cm:is_multiplayer() == true and Region_Trade_Offer_Clicked(context.component) then
		Region_Trade_Offer_Answer(context.string == "button_buffer_confirm");
	elseif context.string == "button_trade_regions" then
		local diplomacy_faction = cm:model():world():faction_by_key(DIPLOMACY_SELECTED_FACTION);

		if diplomacy_faction then
			local faction_panel_uic = UIComponent(UIComponent(context.component):Parent());

			region_trade_panel_open = true;

			UIComponent(faction_panel_uic:Find("button_ok")):SimulateClick();

			cm:add_time_trigger("region_trading_open_panel", 0);
		end
	elseif DIPLOMACY_PANEL_OPEN == true then
		if not region_trade_panel_open then
			if context.string == "map" or context.string == "button_icon" or context.string == "flag" or string.find(context.string, "faction_row_entry_") then
				local root = cm:ui_root();
				local diplomacy_dropdown_uic = UIComponent(root:Find("diplomacy_dropdown"));
				local button_trade_regions_uic = UIComponent(diplomacy_dropdown_uic:Find("button_trade_regions"));

				button_trade_regions_uic:SetState("inactive");

				cm:add_time_trigger("region_trading_diplo_hud_check", 0.1);
			end
		else
			if context.string == "button_cancel" then
				local root = cm:ui_root();
				local diplomacy_dropdown_uic = UIComponent(root:Find("diplomacy_dropdown"));
				local offers_panel_uic = UIComponent(diplomacy_dropdown_uic:Find("offers_panel"));
				local offers_list_panel_uic = UIComponent(offers_panel_uic:Find("offers_list_panel"));
				local list_offers_uic = UIComponent(offers_list_panel_uic:Find("list_offers"));
				local list_offers_list_box_uic = UIComponent(list_offers_uic:Find("list_box"));
				local list_demands_uic = UIComponent(offers_list_panel_uic:Find("list_demands"));
				local list_demands_list_box_uic = UIComponent(list_demands_uic:Find("list_box"));
				local tx_likelihood_uic = UIComponent(offers_list_panel_uic:Find("tx_likelihood_of_success"));
				local button_set1_uic = UIComponent(offers_panel_uic:Find("button_set1"));
				local button_trade_regions_uic = UIComponent(diplomacy_dropdown_uic:Find("button_trade_regions"));

				UIComponent(button_set1_uic:Find("button_counteroffer")):SetVisible(true);

				list_offers_list_box_uic:DestroyChildren();
				list_offers_uic:SetVisible(false);
				list_demands_list_box_uic:DestroyChildren();
				list_demands_uic:SetVisible(false);
				tx_likelihood_uic:SetVisible(false);

				if button_trade_regions_uic:CurrentState() == "down" then
					button_trade_regions_uic:SetState("active");
				end

				region_trade_panel_open = false;
			elseif context.string == "button_send" then
				Process_Region_Trade();

				region_trade_panel_open = false;
			elseif context.string == "checkbox" then
				Calculate_Region_Trade_Value();
			end
		end
	end
end

function OnPanelOpenedCampaign_Region_Trading_UI(context)
	if context.string == "diplomacy_dropdown" then
		cm:add_time_trigger("region_trading_diplo_hud_check", 0.1);
	end
end

function TimeTrigger_Region_Trading_UI(context)
	if context.string == "region_trading_diplo_hud_check" then
		local root = cm:ui_root();
		local diplomacy_dropdown_uic = UIComponent(root:Find("diplomacy_dropdown"));

		if diplomacy_dropdown_uic then
			local button_trade_regions_uic = UIComponent(diplomacy_dropdown_uic:Find("button_trade_regions"));

			button_trade_regions_uic:SetState("inactive");
			button_trade_regions_uic:SetVisible(true);

			if DIPLOMACY_SELECTED_FACTION then
				local diplomacy_faction = cm:model():world():faction_by_key(DIPLOMACY_SELECTED_FACTION);
				local faction = cm:model():world():faction_by_key(cm:get_local_faction());

				if diplomacy_faction then
					if diplomacy_faction:is_horde() or faction:is_horde() then
						-- Hordes cannot trade regions!
						return;
					end

					if diplomacy_faction:at_war_with(faction) ~= true then
						if FACTIONS_VASSALIZED_ANNEXING and FACTIONS_VASSALIZED_ANNEXING[DIPLOMACY_SELECTED_FACTION] == true then
							return;
						end

						if cm:is_multiplayer() == true and not MP_Send_Available() then
							return;
						end

						button_trade_regions_uic:SetState("active");
					end
				end
			end
		end
	elseif context.string == "region_trading_open_panel" then
		Open_Region_Trading_Panel();
	end
end

cm:register_saving_game_callback(
	function(context)
		if cm:is_multiplayer() == true then
			local targets = Region_Trade_Offer_Targets();
			local offers_string = "";

			for i = 1, #targets do
				local offer = REGION_TRADE_OFFERS[targets[i]];

				offers_string = offers_string..targets[i].."|"..offer.from.."|"..tostring(offer.turn).."|"..table.concat(offer.giving, ":").."|"..table.concat(offer.receiving, ":").."|"..tostring(offer.id)..";";
			end

			cm:save_value("REGION_TRADE_OFFERS", offers_string, context);
			cm:save_value("REGION_TRADE_OFFER_SERIAL", REGION_TRADE_OFFER_SERIAL, context);
		end
	end
);

cm:register_loading_game_callback(
	function(context)
		REGION_TRADE_OFFERS = {};
		REGION_TRADE_OFFER_SERIAL = 0;

		if cm:is_multiplayer() == true then
			local offers_string = cm:load_value("REGION_TRADE_OFFERS", "", context);

			REGION_TRADE_OFFER_SERIAL = cm:load_value("REGION_TRADE_OFFER_SERIAL", 0, context);

			for entry in string.gmatch(offers_string, "([^;]+)") do
				local target_faction_name, from, turn, giving, receiving, id = string.match(entry, "^([^|]+)|([^|]+)|([^|]+)|([^|]*)|([^|]*)|([^|]+)$");

				if target_faction_name then
					local offer = {id = tonumber(id), from = from, turn = tonumber(turn), giving = {}, receiving = {}};

					for region_name in string.gmatch(giving, "([^:]+)") do
						table.insert(offer.giving, region_name);
					end

					for region_name in string.gmatch(receiving, "([^:]+)") do
						table.insert(offer.receiving, region_name);
					end

					REGION_TRADE_OFFERS[target_faction_name] = offer;
				end
			end
		end
	end
);
