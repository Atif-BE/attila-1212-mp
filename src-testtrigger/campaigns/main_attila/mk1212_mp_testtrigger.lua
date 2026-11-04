--------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------
--
-- 	MEDIEVAL KINGDOMS 1212 - MP TEST TRIGGERS (optional test pack)
--
--------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------

MK1212_TESTTRIGGER_DONE = {};
MK1212_TESTTRIGGER_ACTIVE = false;
MK1212_TESTTRIGGER_WARS = {};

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

local function Faction_Region_Count(faction)
	return faction:region_list():num_items();
end

local function Occupation_Friends(humans)
	local friends = {};
	local faction_list = cm:model():world():faction_list();

	for i = 1, #humans do
		table.insert(friends, faction_by_key(humans[i]));
	end

	for i = 0, faction_list:num_items() - 1 do
		local faction = faction_list:item_at(i);

		for j = 1, #humans do
			if not faction:is_human() and faction:allied_with(faction_by_key(humans[j])) then
				table.insert(friends, faction);
			end
		end
	end

	return friends;
end

local function Occupation_Target_Ok(owner, humans, friends, taken)
	if owner:is_null_interface() or owner:is_human() or owner:is_horde() or not owner:has_home_region() or taken[owner:name()] then
		return false;
	end

	for i = 1, #friends do
		if owner:allied_with(friends[i]) then
			return false;
		end
	end

	for i = 1, #humans do
		local vassals = FACTIONS_TO_FACTIONS_VASSALIZED and FACTIONS_TO_FACTIONS_VASSALIZED[humans[i]];

		if vassals and HasValue(vassals, owner:name()) then
			return false;
		end
	end

	return true;
end

local function Is_HRE_Member(faction_name)
	return type(mkHRE) == "table" and type(mkHRE.factions) == "table" and HasValue(mkHRE.factions, faction_name);
end

local function Occupation_Humans()
	local humans = {};
	local faction_list = cm:model():world():faction_list();

	for i = 0, faction_list:num_items() - 1 do
		if faction_list:item_at(i):is_human() then
			table.insert(humans, faction_list:item_at(i):name());
		end
	end

	table.sort(humans);

	return humans;
end

local function Scenario_Occupation_Ready()
	local humans = Occupation_Humans();

	local taken = {};
	local friends = Occupation_Friends(humans);

	for i = 1, #humans do
		local human = faction_by_key(humans[i]);
		local regions = human:region_list();
		local best_region, best_owner, best_count, best_member;

		for j = 0, regions:num_items() - 1 do
			local adjacent_list = regions:item_at(j):adjacent_region_list();

			for k = 0, adjacent_list:num_items() - 1 do
				local region = adjacent_list:item_at(k);
				local owner = region:owning_faction();

				if Occupation_Target_Ok(owner, humans, friends, taken) and owner:home_region():name() ~= region:name() then
					local count = Faction_Region_Count(owner);
					local member = Is_HRE_Member(owner:name());

					if not best_region or (best_member and not member)
						or (member == best_member and (count < best_count or (count == best_count and region:name() < best_region))) then
						best_region = region:name();
						best_owner = owner:name();
						best_count = count;
						best_member = member;
					end
				end
			end
		end

		if not best_region then
			note("occupation_ready", "skipped", "human=" .. humans[i], "no_target");
		else
			taken[best_owner] = true;

			if not human:at_war_with(faction_by_key(best_owner)) then
				MK1212_TESTTRIGGER_WARS[humans[i]] = best_owner;
			end

			note("occupation_ready", "human=" .. humans[i], "region=" .. best_region, "owner=" .. best_owner, "owner_regions=" .. tostring(best_count));
		end
	end
end

local function Occupation_War(faction_name)
	local owner_name = MK1212_TESTTRIGGER_WARS[faction_name];

	if owner_name then
		MK1212_TESTTRIGGER_WARS[faction_name] = nil;

		local humans = Occupation_Humans();
		local owner = faction_by_key(owner_name);

		if not owner or not FactionIsAlive(owner_name) or owner:at_war_with(faction_by_key(faction_name))
			or not Occupation_Target_Ok(owner, humans, Occupation_Friends(humans), {}) then
			note("occupation_war", "skipped", "human=" .. faction_name, "owner=" .. owner_name);
			return;
		end

		cm:force_declare_war(faction_name, owner_name);
		note("occupation_war", "human=" .. faction_name, "owner=" .. owner_name);
	end
end

local SCENARIOS = {
	{ turn = 3, name = "occupation_ready", run = Scenario_Occupation_Ready },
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

	if faction:is_human() then
		Occupation_War(faction:name());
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

		cm:save_value("MK1212_TESTTRIGGER_DONE", done, context);
		cm:save_value("MK1212_TESTTRIGGER_ACTIVE", MK1212_TESTTRIGGER_ACTIVE, context);

		local wars = "";
		local humans = sorted_keys(MK1212_TESTTRIGGER_WARS);

		for i = 1, #humans do
			wars = wars .. humans[i] .. "=" .. MK1212_TESTTRIGGER_WARS[humans[i]] .. ";";
		end

		cm:save_value("MK1212_TESTTRIGGER_WARS", wars, context);
	end
);

cm:register_loading_game_callback(
	function(context)
		MK1212_TESTTRIGGER_ACTIVE = cm:load_value("MK1212_TESTTRIGGER_ACTIVE", false, context);
		MK1212_TESTTRIGGER_DONE = {};
		MK1212_TESTTRIGGER_WARS = {};

		for faction_name, owner_name in string.gmatch(cm:load_value("MK1212_TESTTRIGGER_WARS", "", context), "([^=;]+)=([^;]+);") do
			MK1212_TESTTRIGGER_WARS[faction_name] = owner_name;
		end

		for name in string.gmatch(cm:load_value("MK1212_TESTTRIGGER_DONE", "", context), "[^,]+") do
			MK1212_TESTTRIGGER_DONE[name] = true;
		end
	end
);
