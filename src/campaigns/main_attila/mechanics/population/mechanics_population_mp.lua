----------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------
--
-- 	MEDIEVAL KINGDOMS 1212 - MECHANICS: POPULATION (MULTIPLAYER)
-- 	MP desync fixes submod
--
----------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------

POPULATION_MP_MAX_TRIES = 30;

local population_mp_disband_watches = {};
local population_mp_disband_pressed = nil;
local population_mp_replace = nil;
local population_mp_max_refund = 0;

function Population_MP_Register()
	for _, unit_population_table in pairs(POPULATION_UNITS_TO_POPULATION) do
		population_mp_max_refund = math.max(population_mp_max_refund, unit_population_table[1] * 20);
	end

	MP_Send_Register("pop_recruit", Population_MP_Recruit);
	MP_Send_Register("pop_dequeue", Population_MP_Dequeue);
	MP_Send_Register("pop_disband", Population_MP_Disband);
	MP_Send_Register("pop_replace", Population_MP_Replace);
end

function Population_MP_Send(action, data)
	return MP_Send ~= nil and MP_Send(action, data);
end

local function population_mp_path()
	return MP_Send_Available ~= nil and MP_Send_Available();
end

local function population_mp_character(sender, cqi)
	local character = cm:model():character_for_command_queue_index(tonumber(cqi) or -1);

	if character:is_null_interface() or character:faction():name() ~= sender then
		return nil;
	end

	return character;
end

local function population_mp_change(character, unit_population_table, sign)
	if not character:faction():is_horde() and character:has_region() then
		Change_Manpower_Region(character:region():name(), unit_population_table[2], sign * unit_population_table[1]);
	end
end

local function population_mp_refresh_cards(sender)
	if sender == cm:get_local_faction() and cm:ui_root():Find("recuitment_list") then
		cm:add_time_trigger("Unit_Cards", 0.0);
	end
end

function Population_MP_Recruit(sender, data)
	local character = population_mp_character(sender, data.character);
	local unit_population_table = data.unit and POPULATION_UNITS_TO_POPULATION[data.unit];

	if character and unit_population_table then
		local key = tostring(character:cqi());

		population_mp_change(character, unit_population_table, -1);

		if POPULATION_UNITS_IN_RECRUITMENT[key] == nil then
			POPULATION_UNITS_IN_RECRUITMENT[key] = {};
		end

		table.insert(POPULATION_UNITS_IN_RECRUITMENT[key], data.unit);
	end

	population_mp_refresh_cards(sender);
end

function Population_MP_Dequeue(sender, data)
	local character = population_mp_character(sender, data.character);
	local index = tonumber(data.index);
	local queue = character and POPULATION_UNITS_IN_RECRUITMENT[tostring(character:cqi())];
	local unit_name = queue and index and queue[index];
	local unit_population_table = unit_name and POPULATION_UNITS_TO_POPULATION[unit_name];

	if unit_population_table then
		population_mp_change(character, unit_population_table, 1);
		table.remove(queue, index);
	end

	population_mp_refresh_cards(sender);
end

function Population_MP_Disband(sender, data)
	local region_name = data.region;
	local cqi = tonumber(data.character);
	local amounts = {};

	if region_name == nil or POPULATION_REGIONS_MANPOWER[region_name] == nil or cqi == nil then
		return;
	end

	local character = cm:model():character_for_command_queue_index(cqi);

	if not character:is_null_interface() and character:faction():name() ~= sender then
		return;
	end

	for i = 1, 5 do
		local amount = tonumber(data["c"..tostring(i)] or "0");

		if amount == nil or amount < 0 or amount ~= math.floor(amount) or amount > population_mp_max_refund then
			return;
		end

		amounts[i] = amount;
	end

	for i = 1, 5 do
		if amounts[i] > 0 then
			Change_Manpower_Region(region_name, i, amounts[i]);
		end
	end
end

function Population_MP_Replace(sender, data)
	local character = population_mp_character(sender, data.new);
	local old_cqi = tonumber(data.old);

	if character == nil or old_cqi == nil or old_cqi == character:cqi() or not character:has_military_force()
		or tostring(character:military_force():command_queue_index()) ~= data.force then
		return;
	end

	local old_character = cm:model():character_for_command_queue_index(old_cqi);

	if not old_character:is_null_interface() and old_character:faction():name() ~= sender then
		return;
	end

	local queue = POPULATION_UNITS_IN_RECRUITMENT[tostring(old_cqi)];
	local new_queue = {};

	if queue then
		for i = 1, #queue do
			new_queue[i] = queue[i];
		end
	end

	POPULATION_UNITS_IN_RECRUITMENT[tostring(character:cqi())] = new_queue;
	POPULATION_UNITS_IN_RECRUITMENT[tostring(old_cqi)] = nil;
end

function Population_MP_Recruit_Click(unit_name)
	if LAST_CHARACTER_SELECTED and not LAST_CHARACTER_SELECTED:is_null_interface() then
		Population_MP_Send("pop_recruit", {character = tostring(LAST_CHARACTER_SELECTED:cqi()), unit = unit_name});
	end
end

function Population_MP_Dequeue_Click(queue_number)
	if LAST_CHARACTER_SELECTED and not LAST_CHARACTER_SELECTED:is_null_interface() then
		Population_MP_Send("pop_dequeue", {character = tostring(LAST_CHARACTER_SELECTED:cqi()), index = tostring(queue_number)});
	end
end

local function population_mp_army(character)
	local units, strengths = {}, {};
	local unit_list = character:military_force():unit_list();

	for i = 0, unit_list:num_items() - 1 do
		if not unit_list:item_at(i):has_unit_commander() then
			table.insert(units, unit_list:item_at(i):unit_key());
			table.insert(strengths, unit_list:item_at(i):percentage_proportion_of_full_strength());
		end
	end

	return units, strengths;
end

local function population_mp_add_refund(refund, unit_name, strength)
	local unit_population_table = POPULATION_UNITS_TO_POPULATION[unit_name];

	if unit_population_table and not string.find(unit_name, "mk_merc") then
		local unit_class = unit_population_table[2];

		refund[unit_class] = refund[unit_class] + math.floor((unit_population_table[1] * (strength / 100)) + 0.5);
	end
end

local function population_mp_send_refund(cqi, region_name, refund)
	if region_name and (refund[1] + refund[2] + refund[3] + refund[4] + refund[5]) > 0 then
		Population_MP_Send("pop_disband", {character = tostring(cqi), region = region_name, c1 = tostring(refund[1]),
			c2 = tostring(refund[2]), c3 = tostring(refund[3]), c4 = tostring(refund[4]), c5 = tostring(refund[5])});
	end
end

local function population_mp_own_army(character)
	return character ~= nil and not character:is_null_interface() and character:faction():name() == cm:get_local_faction()
		and character:has_military_force();
end

function Population_MP_Disband_Pressed()
	local character = LAST_CHARACTER_SELECTED;

	population_mp_disband_pressed = nil;

	if population_mp_path() and population_mp_own_army(character) then
		local units, strengths = population_mp_army(character);
		local region_name = ARMY_SELECTED_REGION;

		if character:has_region() then
			region_name = character:region():name();
		end

		population_mp_disband_pressed = {cqi = character:cqi(), units = units, strengths = strengths, region = region_name};
	end
end

function Population_MP_Disband_Accepted()
	local pressed = population_mp_disband_pressed;

	population_mp_disband_pressed = nil;

	if pressed == nil then
		return;
	end

	for i = 1, #population_mp_disband_watches do
		local watch = population_mp_disband_watches[i];

		if watch.cqi == pressed.cqi then
			watch.pending = watch.pending + 1;
			watch.tries = 0;
			return;
		end
	end

	table.insert(population_mp_disband_watches, {cqi = pressed.cqi, units = pressed.units, strengths = pressed.strengths,
		region = pressed.region, pending = 1, tries = 0, refunded = false});

	if #population_mp_disband_watches == 1 then
		cm:add_time_trigger("Check_Disbanded_Units", 0.1);
	end
end

local function population_mp_check_watch(watch)
	local character = cm:model():character_for_command_queue_index(watch.cqi);

	if character:is_null_interface() or not character:has_military_force() then
		local refund = {0, 0, 0, 0, 0};

		for i = 1, #watch.units do
			population_mp_add_refund(refund, watch.units[i], watch.strengths[i]);
		end

		population_mp_send_refund(watch.cqi, watch.region, refund);
		return true;
	end

	local current, current_strengths = population_mp_army(character);
	local remaining = {};
	local refund = {0, 0, 0, 0, 0};
	local missing = false;

	for i = 1, #current do
		table.insert(remaining, current[i]);
	end

	for i = 1, #watch.units do
		local found = false;

		for j = 1, #remaining do
			if remaining[j] == watch.units[i] then
				table.remove(remaining, j);
				found = true;
				break;
			end
		end

		if not found then
			missing = true;
			population_mp_add_refund(refund, watch.units[i], watch.strengths[i]);
		end
	end

	if not missing then
		watch.tries = watch.tries + 1;

		if watch.tries < POPULATION_MP_MAX_TRIES then
			return false;
		end

		if not watch.refunded then
			script_error("Population: a disband of character "..tostring(watch.cqi).."'s army was not seen on this PC, so no manpower was refunded (local, not a desync)");
		end

		return true;
	end

	if character:has_region() then
		population_mp_send_refund(watch.cqi, character:region():name(), refund);
	else
		local port = FindClosestPort(character:logical_position_x(), character:logical_position_y(), character:faction());
		population_mp_send_refund(watch.cqi, port:name(), refund);
	end

	watch.units = current;
	watch.strengths = current_strengths;
	watch.pending = watch.pending - 1;
	watch.tries = 0;
	watch.refunded = true;

	return watch.pending <= 0;
end

function Population_MP_Check_Disbanded_Units()
	local watches = population_mp_disband_watches;

	population_mp_disband_watches = {};

	for i = 1, #watches do
		local ok, done = pcall(population_mp_check_watch, watches[i]);

		if not ok then
			script_error("Population: checking a disband failed on this PC (local, not a desync): "..tostring(done));
		elseif not done then
			table.insert(population_mp_disband_watches, watches[i]);
		end
	end

	if #population_mp_disband_watches > 0 then
		cm:add_time_trigger("Check_Disbanded_Units", 0.1);
	end
end

function Population_MP_Replace_Clicked()
	population_mp_replace = nil;

	if population_mp_path() and LAST_CHARACTER_SELECTED and not LAST_CHARACTER_SELECTED:is_null_interface()
		and LAST_CHARACTER_SELECTED:has_military_force() then
		population_mp_replace = {old = LAST_CHARACTER_SELECTED:cqi(), force = LAST_CHARACTER_SELECTED:military_force():command_queue_index(), tries = 0};
	end
end

function Population_MP_Update_Force_CQI()
	local replace = population_mp_replace;

	if replace == nil then
		return;
	end

	local force = cm:model():military_force_for_command_queue_index(replace.force);

	if force:is_null_interface() then
		population_mp_replace = nil;
		return;
	end

	if not force:has_general() or force:general_character():cqi() == replace.old then
		replace.tries = replace.tries + 1;

		if replace.tries < POPULATION_MP_MAX_TRIES then
			cm:add_time_trigger("Update_Force_CQI", 0.1);
		else
			population_mp_replace = nil;
		end

		return;
	end

	population_mp_replace = nil;
	Population_MP_Send("pop_replace", {force = tostring(replace.force), old = tostring(replace.old), new = tostring(force:general_character():cqi())});
end
