--------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------
--
-- 	MEDIEVAL KINGDOMS 1212 - MP TEST TRIGGERS (optional test pack)
--
--------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------

MK1212_TESTTRIGGER_DONE = {};
MK1212_TESTTRIGGER_ACTIVE = false;
MK1212_TESTTRIGGER_BUFFER = {};

local BUFFER_DEAD_FACTIONS = {"mk_fact_bosnia", "mk_fact_granada", "mk_fact_leon"};

local function note(...)
	if MK1212_MP_TRACER_NOTE then
		pcall(MK1212_MP_TRACER_NOTE, "scenario", ...);
	end
end

local function faction_by_key(key)
	local faction = cm:model():world():faction_by_key(key);

	if faction and not faction:is_null_interface() then
		return faction;
	end
end

local function sorted_keys(tab)
	local keys = {};

	for k, _ in pairs(tab) do
		table.insert(keys, k);
	end

	table.sort(keys);

	return keys;
end

local function Apply_Buffer_Liberation()
	if type(REGIONS_LIBERATION_FACTIONS) ~= "table" then
		return;
	end

	local regions = sorted_keys(MK1212_TESTTRIGGER_BUFFER);

	for i = 1, #regions do
		REGIONS_LIBERATION_FACTIONS[regions[i]] = MK1212_TESTTRIGGER_BUFFER[regions[i]];
	end
end

local function Buffer_Dead_Faction_Ok(faction_name, used)
	local faction = faction_by_key(faction_name);

	if used[faction_name] or not faction or faction:is_human() or FactionIsAlive(faction_name) then
		return false;
	end

	if type(mkHRE) == "table" and mkHRE.factions_start and mkHRE.current_reform and HasValue(mkHRE.factions_start, faction_name) and mkHRE.current_reform < 9 then
		return false;
	end

	return true;
end

local function Buffer_Region_Candidates(taken)
	local candidates = {};
	local region_list = cm:model():world():region_manager():region_list();

	for i = 0, region_list:num_items() - 1 do
		local region = region_list:item_at(i);
		local owner = region:owning_faction();

		if not taken[region:name()] and not owner:is_null_interface() and not owner:is_human() and owner:has_home_region()
			and owner:home_region():name() ~= region:name() and region:garrison_residence():is_under_siege() ~= true then
			table.insert(candidates, region:name());
		end
	end

	table.sort(candidates);

	return candidates;
end

local function Buffer_Adjacent_Regions(faction)
	local adjacent = {};
	local regions = faction:region_list();

	for i = 0, regions:num_items() - 1 do
		local adjacent_list = regions:item_at(i):adjacent_region_list();

		for j = 0, adjacent_list:num_items() - 1 do
			adjacent[adjacent_list:item_at(j):name()] = true;
		end
	end

	return adjacent;
end

local function Scenario_Buffer_Ready()
	local humans = {};
	local faction_list = cm:model():world():faction_list();

	for i = 0, faction_list:num_items() - 1 do
		if faction_list:item_at(i):is_human() then
			table.insert(humans, faction_list:item_at(i):name());
		end
	end

	table.sort(humans);

	local taken = {};
	local used = {};

	for i = 1, #humans do
		local dead_faction_name;

		for j = 1, #BUFFER_DEAD_FACTIONS do
			if not dead_faction_name and Buffer_Dead_Faction_Ok(BUFFER_DEAD_FACTIONS[j], used) then
				dead_faction_name = BUFFER_DEAD_FACTIONS[j];
			end
		end

		local candidates = Buffer_Region_Candidates(taken);
		local adjacent = Buffer_Adjacent_Regions(faction_by_key(humans[i]));
		local region_name;

		for j = 1, #candidates do
			if not region_name and adjacent[candidates[j]] then
				region_name = candidates[j];
			end
		end

		local is_adjacent = region_name ~= nil;

		region_name = region_name or candidates[1];

		if not dead_faction_name then
			note("buffer_ready", "skipped", "human=" .. humans[i], "no_dead_faction");
		elseif not region_name then
			note("buffer_ready", "skipped", "human=" .. humans[i], "no_region");
		else
			local owner_name = cm:model():world():region_manager():region_by_key(region_name):owning_faction():name();

			taken[region_name] = true;
			used[dead_faction_name] = true;
			MK1212_TESTTRIGGER_BUFFER[region_name] = dead_faction_name;
			Apply_Buffer_Liberation();
			Transfer_Region_To_Faction(region_name, humans[i]);
			note("buffer_ready", "human=" .. humans[i], "region=" .. region_name, "from=" .. owner_name,
				"liberation=" .. dead_faction_name, "adjacent=" .. tostring(is_adjacent));
		end
	end
end

local SCENARIOS = {
	{ turn = 2, name = "buffer_ready", run = Scenario_Buffer_Ready },
};

local function Run_Scenarios(faction)
	if faction:is_human() then
		FACTION_TURN = faction:name();
	end

	for i = 1, #SCENARIOS do
		local scenario = SCENARIOS[i];
		local turn_number = cm:model():turn_number();

		if scenario.turn == turn_number and not MK1212_TESTTRIGGER_DONE[scenario.name] and faction:is_human() then
			MK1212_TESTTRIGGER_DONE[scenario.name] = true;
			note(scenario.name, "begin");

			local ok, err = pcall(scenario.run);

			if ok then
				note(scenario.name, "done");
			else
				note(scenario.name, "error", tostring(err));
			end
		end
	end
end

local function FactionTurnStart_TestTrigger(context)
	if cm:model():turn_number() == 1 then
		MK1212_TESTTRIGGER_ACTIVE = true;
	end

	if not MK1212_TESTTRIGGER_ACTIVE then
		return;
	end

	local ok, err = pcall(Run_Scenarios, context:faction());

	if not ok then
		note("run", "error", tostring(err));
	end
end

cm:add_listener(
	"FactionTurnStart_MK1212_TestTrigger",
	"FactionTurnStart",
	true,
	function(context) FactionTurnStart_TestTrigger(context) end,
	true
);

cm:register_saving_game_callback(
	function(context)
		local done = "";
		local names = sorted_keys(MK1212_TESTTRIGGER_DONE);

		for i = 1, #names do
			done = done .. names[i] .. ",";
		end

		local buffer = "";
		local regions = sorted_keys(MK1212_TESTTRIGGER_BUFFER);

		for i = 1, #regions do
			buffer = buffer .. regions[i] .. "=" .. MK1212_TESTTRIGGER_BUFFER[regions[i]] .. ";";
		end

		cm:save_value("MK1212_TESTTRIGGER_DONE", done, context);
		cm:save_value("MK1212_TESTTRIGGER_ACTIVE", MK1212_TESTTRIGGER_ACTIVE, context);
		cm:save_value("MK1212_TESTTRIGGER_BUFFER", buffer, context);
	end
);

cm:register_loading_game_callback(
	function(context)
		MK1212_TESTTRIGGER_ACTIVE = cm:load_value("MK1212_TESTTRIGGER_ACTIVE", false, context);
		MK1212_TESTTRIGGER_DONE = {};
		MK1212_TESTTRIGGER_BUFFER = {};

		for name in string.gmatch(cm:load_value("MK1212_TESTTRIGGER_DONE", "", context), "[^,]+") do
			MK1212_TESTTRIGGER_DONE[name] = true;
		end

		for region_name, faction_name in string.gmatch(cm:load_value("MK1212_TESTTRIGGER_BUFFER", "", context), "([^=;]+)=([^;]+);") do
			MK1212_TESTTRIGGER_BUFFER[region_name] = faction_name;
		end

		Apply_Buffer_Liberation();
	end
);
