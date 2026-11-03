--------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------
--
-- 	MEDIEVAL KINGDOMS 1212 - MP TEST TRIGGERS (optional test pack)
--
--------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------

MK1212_TESTTRIGGER_DONE = {};
MK1212_TESTTRIGGER_ACTIVE = false;

local TEST_AUTHORITY = 100;
local TEST_REFORM_BEFORE_LAST = 8;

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

local function is_human_key(key)
	local faction = faction_by_key(key);
	return faction ~= nil and faction:is_human();
end

local function hre_ready(name)
	if type(mkHRE) ~= "table" or mkHRE.destroyed or mkHRE.current_reform >= 9 then
		note(name, "skipped", "no_hre");
		return false;
	end

	return true;
end

local function sorted_keys(tab)
	local keys = {};

	for k, _ in pairs(tab) do
		table.insert(keys, k);
	end

	table.sort(keys);

	return keys;
end

local function Note_HRE_State()
	if type(mkHRE) ~= "table" then
		return;
	end

	local human_votes = {};

	for i = 1, #mkHRE.factions do
		if is_human_key(mkHRE.factions[i]) then
			table.insert(human_votes, mkHRE.factions[i] .. ">" .. tostring(mkHRE.elector_votes[mkHRE.factions[i]]));
		end
	end

	local frankfurt = mkHRE.Region_Owner_Name and mkHRE:Region_Owner_Name(mkHRE.frankfurt_region_key);

	note("hre_state", "emperor=" .. tostring(mkHRE.emperor_key), "pretender=" .. tostring(mkHRE.emperor_pretender_key),
		"reform=" .. tostring(mkHRE.current_reform), "authority=" .. tostring(mkHRE.imperial_authority),
		"decree=" .. tostring(mkHRE.active_decree), "reform_votes=" .. tostring(#mkHRE.reforms_votes),
		"members=" .. tostring(#mkHRE.factions), "electors=" .. tostring(#mkHRE.elector_factions),
		"human_votes=" .. table.concat(human_votes, ";"), "frankfurt=" .. tostring(frankfurt), "destroyed=" .. tostring(mkHRE.destroyed));
end

local function Set_Authority(name)
	note(name, "authority_from=" .. tostring(mkHRE.imperial_authority), "emperor=" .. tostring(mkHRE.emperor_key));
	mkHRE.imperial_authority = TEST_AUTHORITY;
end

local function Make_AI_Members_Puppets(name)
	local count = 0;

	for i = 1, #mkHRE.factions do
		local faction_name = mkHRE.factions[i];
		local faction = faction_by_key(faction_name);

		if faction_name ~= mkHRE.emperor_key and faction and not faction:is_human() and FactionIsAlive(faction_name) then
			mkHRE:Set_Faction_State(faction_name, "puppet", true);
			count = count + 1;
		end
	end

	note(name, "puppets=" .. tostring(count), "members=" .. tostring(#mkHRE.factions));
end

local function Scenario_HRE_Reform_Ready()
	if not hre_ready("hre_reform_ready") then
		return;
	end

	Make_AI_Members_Puppets("hre_reform_ready");
	Set_Authority("hre_reform_ready");
end

local function Scenario_HRE_Decree_Ready()
	if not hre_ready("hre_decree_ready") then
		return;
	end

	Set_Authority("hre_decree_ready");
end

local function Scenario_HRE_Election()
	if not hre_ready("hre_election") then
		return;
	end

	local winner;

	for i = 1, #mkHRE.factions do
		if not winner and mkHRE.factions[i] ~= mkHRE.emperor_key and is_human_key(mkHRE.factions[i]) then
			winner = mkHRE.factions[i];
		end
	end

	if not winner then
		note("hre_election", "skipped", "no_human_member_but_the_emperor");
		return;
	end

	mkHRE:Refresh_HRE_Elections();

	local keys = sorted_keys(mkHRE.elector_votes);

	for i = 1, #keys do
		if not is_human_key(keys[i]) then
			mkHRE.elector_votes[keys[i]] = winner;
		end
	end

	note("hre_election", "old_emperor=" .. tostring(mkHRE.emperor_key), "for=" .. winner, "ai_votes=" .. tostring(#keys));
	mkHRE:Process_Election_Result_HRE_Elections();
	note("hre_election", "new_emperor=" .. tostring(mkHRE.emperor_key));
end

local function Scenario_HRE_New_Emperor_Decree_Ready()
	if not hre_ready("hre_new_emperor_decree_ready") then
		return;
	end

	Set_Authority("hre_new_emperor_decree_ready");
end

local function Scenario_HRE_Pretender()
	if not hre_ready("hre_pretender") then
		return;
	end

	if mkHRE.emperor_pretender_key ~= "nil" then
		note("hre_pretender", "skipped", "pretender=" .. tostring(mkHRE.emperor_pretender_key));
		return;
	end

	note("hre_pretender", "cooldown_was=" .. tostring(mkHRE.emperor_pretender_cooldown), "mission_active_was=" .. tostring(mkHRE.emperor_mission_active));
	mkHRE.emperor_pretender_cooldown = 0;
	mkHRE.emperor_mission_active = false;
	mkHRE.emperor_mission_win_turn = 0;
	mkHRE:Assign_New_Pretender(true);
	note("hre_pretender", "pretender=" .. tostring(mkHRE.emperor_pretender_key), "offer=" .. tostring(mkHRE.mp_pretender_offer));
end

local function Scenario_HRE_Last_Reform_Ready()
	if not hre_ready("hre_last_reform_ready") then
		return;
	end

	note("hre_last_reform_ready", "reform_was=" .. tostring(mkHRE.current_reform));
	mkHRE.current_reform = TEST_REFORM_BEFORE_LAST;
	Make_AI_Members_Puppets("hre_last_reform_ready");
	Set_Authority("hre_last_reform_ready");
end

local SCENARIOS = {
	{ turn = 2, name = "hre_reform_ready", run = Scenario_HRE_Reform_Ready },
	{ turn = 3, name = "hre_decree_ready", run = Scenario_HRE_Decree_Ready },
	{ turn = 4, name = "hre_election", run = Scenario_HRE_Election },
	{ turn = 5, name = "hre_new_emperor_decree_ready", run = Scenario_HRE_New_Emperor_Decree_Ready },
	{ turn = 6, name = "hre_pretender", run = Scenario_HRE_Pretender },
	{ turn = 7, name = "hre_last_reform_ready", run = Scenario_HRE_Last_Reform_Ready },
};

local function Run_Scenarios(faction)
	if faction:is_human() then
		FACTION_TURN = faction:name();

		local ok, err = pcall(Note_HRE_State);

		if not ok then
			note("hre_state", "error", tostring(err));
		end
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

		cm:save_value("MK1212_TESTTRIGGER_DONE", done, context);
		cm:save_value("MK1212_TESTTRIGGER_ACTIVE", MK1212_TESTTRIGGER_ACTIVE, context);
	end
);

cm:register_loading_game_callback(
	function(context)
		MK1212_TESTTRIGGER_ACTIVE = cm:load_value("MK1212_TESTTRIGGER_ACTIVE", false, context);
		MK1212_TESTTRIGGER_DONE = {};

		for name in string.gmatch(cm:load_value("MK1212_TESTTRIGGER_DONE", "", context), "[^,]+") do
			MK1212_TESTTRIGGER_DONE[name] = true;
		end
	end
);
