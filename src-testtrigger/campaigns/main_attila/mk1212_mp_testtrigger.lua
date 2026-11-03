--------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------
--
-- 	MEDIEVAL KINGDOMS 1212 - MP TEST TRIGGERS (optional test pack)
--
--------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------

MK1212_TESTTRIGGER_DONE = {};
MK1212_TESTTRIGGER_ACTIVE = false;
MK1212_TESTTRIGGER_ANNEX_PAIRS = "";

local TEST_CRUSADE_MESSAGE_TURN = 2;
local TEST_CRUSADE_START_TURN = 3;

local LONDON_KEY = "att_reg_britannia_superior_londinium";
local TRANSFER_TARGETS = { "mk_fact_scotland", "mk_fact_france", "mk_fact_hungary" };
local ANNEX_CANDIDATES = { "mk_fact_serbia", "mk_fact_bulgaria", "mk_fact_denmark", "mk_fact_norway" };
local STOPGAP_FACTION_TT = "mk_fact_separatists_cumans";
local POLAND_KEY_TT = "mk_fact_lesserpoland";
local POLISH_REGIONS_TT = {
	"att_reg_gothiscandza_ascaucalis",
	"att_reg_gothiscandza_gothiscandza",
	"att_reg_hercynia_budorgis",
	"att_reg_transcarpathia_belz"
};

local function note(...)
	if MK1212_MP_TRACER_NOTE then
		pcall(MK1212_MP_TRACER_NOTE, "scenario", ...);
	end
end

local function is_human_key(key)
	local faction = cm:model():world():faction_by_key(key);
	return not faction:is_null_interface() and faction:is_human();
end

local function pick_faction(keys, exclude)
	local by_key = {};
	local faction_list = cm:model():world():faction_list();

	for i = 0, faction_list:num_items() - 1 do
		local faction = faction_list:item_at(i);
		by_key[faction:name()] = faction;
	end

	for i = 1, #keys do
		local faction = by_key[keys[i]];

		if faction and not faction:is_human() and faction:region_list():num_items() > 0 and not exclude[keys[i]] then
			return faction;
		end
	end
end

local function pick_governed_region()
	local region_manager = cm:model():world():region_manager();
	local london = region_manager:region_by_key(LONDON_KEY);

	local function usable(region)
		local owner = region:owning_faction();
		return not owner:is_null_interface() and not owner:is_human() and owner:region_list():num_items() > 1
			and region:has_governor();
	end

	if usable(london) then
		return london;
	end

	local region_list = region_manager:region_list();

	for i = 0, region_list:num_items() - 1 do
		local region = region_list:item_at(i);

		if usable(region) then
			return region;
		end
	end
end

local function Scenario_COM6_Transfer()
	local region = pick_governed_region();

	if not region then
		note("com6_transfer", "skipped", "no_ai_region_with_governor");
		return;
	end

	local owner = region:owning_faction();
	local target = pick_faction(TRANSFER_TARGETS, { [owner:name()] = true });

	if not target then
		note("com6_transfer", "skipped", "no_target");
		return;
	end

	note("com6_transfer", "region=" .. region:name(), "governor_cqi=" .. tostring(region:governor():command_queue_index()),
		"from=" .. owner:name(), "to=" .. target:name());
	Transfer_Region_To_Faction(region:name(), target:name());
end

local context_faction_name;

local function Scenario_KPOL2_Regions()
	local poland = cm:model():world():faction_by_key(POLAND_KEY_TT);

	if poland:is_null_interface() or not poland:is_human() then
		note("kpol2_regions", "skipped", "lesser_poland_not_human");
		return;
	end

	FACTION_TURN = context_faction_name;

	for i = 1, #POLISH_REGIONS_TT do
		local region = cm:model():world():region_manager():region_by_key(POLISH_REGIONS_TT[i]);
		local owner = region:owning_faction();

		if owner:is_null_interface() then
			note("kpol2_regions", "region=" .. POLISH_REGIONS_TT[i], "skipped", "no_owner");
		elseif owner:name() ~= POLAND_KEY_TT then
			note("kpol2_regions", "region=" .. POLISH_REGIONS_TT[i], "from=" .. owner:name());
			Transfer_Region_To_Faction(POLISH_REGIONS_TT[i], POLAND_KEY_TT);
		end
	end
end

local function Scenario_PFAV7_Favour()
	local faction_list = cm:model():world():faction_list();

	for i = 0, faction_list:num_items() - 1 do
		local faction = faction_list:item_at(i);
		local faction_name = faction:name();

		if faction:is_human() and faction:state_religion() == "att_rel_chr_catholic" and FACTION_EXCOMMUNICATED[faction_name] ~= true then
			note("pfav7_favour", "faction=" .. faction_name, "from=" .. tostring(FACTION_POPE_FAVOUR[faction_name]));
			FACTION_POPE_FAVOUR[faction_name] = 8;
			Update_Pope_Favour(faction);
		elseif faction:is_human() then
			note("pfav7_favour", "skipped", "faction=" .. faction_name, "not_catholic_or_excommunicated");
		end
	end
end

local function Scenario_Annex1_Vassal()
	local faction_list = cm:model():world():faction_list();
	local used = {};

	for i = 0, faction_list:num_items() - 1 do
		local master = faction_list:item_at(i);

		if master:is_human() then
			local vassal = pick_faction(ANNEX_CANDIDATES, used);

			if vassal then
				used[vassal:name()] = true;
				note("annex1_vassal", "master=" .. master:name(), "vassal=" .. vassal:name());
				cm:force_make_vassal(master:name(), vassal:name());
				MK1212_TESTTRIGGER_ANNEX_PAIRS = MK1212_TESTTRIGGER_ANNEX_PAIRS .. master:name() .. ":" .. vassal:name() .. ",";
			else
				note("annex1_vassal", "skipped", "no_candidate_for=" .. master:name());
			end
		end
	end
end

local function Scenario_Annex1_Record()
	if not FACTIONS_TO_FACTIONS_VASSALIZED or not Faction_Vassalized then
		note("annex1_record", "skipped", "no_vassal_tracking");
		return;
	end

	for master, vassal in string.gmatch(MK1212_TESTTRIGGER_ANNEX_PAIRS, "([^:,]+):([^,]+)") do
		note("annex1_record", "master=" .. master, "vassal=" .. vassal);
		Faction_Vassalized(master, vassal, true, false, false);
	end
end

local function Scenario_Annex1_Ready()
	local faction_list = cm:model():world():faction_list();

	for i = 0, faction_list:num_items() - 1 do
		local master = faction_list:item_at(i);

		if master:is_human() then
			local vassals = (FACTIONS_TO_FACTIONS_VASSALIZED or {})[master:name()] or {};
			local ready;

			for j = 1, #vassals do
				if not ready and not cm:model():world():faction_by_key(vassals[j]):is_null_interface() and not is_human_key(vassals[j]) then
					ready = vassals[j];
				end
			end

			if ready and FACTIONS_VASSALIZED_DELAYS then
				note("annex1_ready", "master=" .. master:name(), "vassal=" .. ready, "delay_was=" .. tostring(FACTIONS_VASSALIZED_DELAYS[ready]));
				FACTIONS_VASSALIZED_DELAYS[ready] = 0;
			else
				note("annex1_ready", "skipped", "no_tracked_vassal=" .. master:name());
			end
		end
	end
end

local function pick_last_governed_region()
	local region_list = cm:model():world():region_manager():region_list();
	local human_vassal = {};

	for master, vassals in pairs(FACTIONS_TO_FACTIONS_VASSALIZED or {}) do
		if is_human_key(master) then
			for i = 1, #vassals do
				human_vassal[vassals[i]] = true;
			end
		end
	end

	for i = 0, region_list:num_items() - 1 do
		local region = region_list:item_at(i);
		local owner = region:owning_faction();

		if not owner:is_null_interface() and not owner:is_human() and owner:region_list():num_items() == 1 and region:has_governor()
		and not human_vassal[owner:name()] then
			return region;
		end
	end
end

local function Scenario_Stop1_Separatist_Region()
	if not cm:is_multiplayer() then
		note("stop1_separatist_region", "skipped", "singleplayer");
		return;
	end

	local last_region = pick_last_governed_region();
	local region = last_region or pick_governed_region();

	if not region then
		note("stop1_separatist_region", "skipped", "no_ai_region_with_governor");
		return;
	end

	note("stop1_separatist_region", "region=" .. region:name(), "from=" .. region:owning_faction():name(),
		"kept_faction_region=" .. tostring(last_region == nil));
	cm:transfer_region_to_faction(region:name(), STOPGAP_FACTION_TT);
end

local function Is_Human_Turn(faction)
	return faction:is_human();
end

local function Is_Annex_Record_Turn(faction)
	return not faction:is_human() and MK1212_TESTTRIGGER_DONE["annex1_vassal"] == true;
end

local SCENARIOS = {
	{ turn = 2, name = "kpol2_regions", run = Scenario_KPOL2_Regions },
	{ turn = 2, name = "pfav7_favour", run = Scenario_PFAV7_Favour },
	{ turn = 3, name = "com6_transfer", run = Scenario_COM6_Transfer },
	{ turn = 3, name = "annex1_vassal", run = Scenario_Annex1_Vassal },
	{ turn = 3, name = "annex1_record", run = Scenario_Annex1_Record, when = Is_Annex_Record_Turn, or_later = true },
	{ turn = 4, name = "annex1_ready", run = Scenario_Annex1_Ready },
	{ turn = 6, name = "stop1_separatist_region", run = Scenario_Stop1_Separatist_Region },
};

local function Move_Crusade()
	if CURRENT_CRUSADE == 4 and NEXT_CRUSADE_MESSAGE_TURN and NEXT_CRUSADE_MESSAGE_TURN > TEST_CRUSADE_MESSAGE_TURN then
		NEXT_CRUSADE_MESSAGE_TURN = TEST_CRUSADE_MESSAGE_TURN;
		NEXT_CRUSADE_START_TURN = TEST_CRUSADE_START_TURN;
	end
end

local function Run_Scenarios(faction)
	context_faction_name = faction:name();

	for i = 1, #SCENARIOS do
		local scenario = SCENARIOS[i];
		local when = scenario.when or Is_Human_Turn;
		local turn_number = cm:model():turn_number();

		if (scenario.turn == turn_number or (scenario.or_later and turn_number > scenario.turn))
		and not MK1212_TESTTRIGGER_DONE[scenario.name] and when(faction) then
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
		Move_Crusade();
	end

	if not MK1212_TESTTRIGGER_ACTIVE then
		return;
	end

	Run_Scenarios(context:faction());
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
		local names = {};

		for name, _ in pairs(MK1212_TESTTRIGGER_DONE) do
			table.insert(names, name);
		end

		table.sort(names);

		for i = 1, #names do
			done = done .. names[i] .. ",";
		end

		cm:save_value("MK1212_TESTTRIGGER_DONE", done, context);
		cm:save_value("MK1212_TESTTRIGGER_ACTIVE", MK1212_TESTTRIGGER_ACTIVE, context);
		cm:save_value("MK1212_TESTTRIGGER_ANNEX_PAIRS", MK1212_TESTTRIGGER_ANNEX_PAIRS, context);
	end
);

cm:register_loading_game_callback(
	function(context)
		MK1212_TESTTRIGGER_ACTIVE = cm:load_value("MK1212_TESTTRIGGER_ACTIVE", false, context);
		MK1212_TESTTRIGGER_ANNEX_PAIRS = cm:load_value("MK1212_TESTTRIGGER_ANNEX_PAIRS", "", context);
		MK1212_TESTTRIGGER_DONE = {};

		for name in string.gmatch(cm:load_value("MK1212_TESTTRIGGER_DONE", "", context), "[^,]+") do
			MK1212_TESTTRIGGER_DONE[name] = true;
		end
	end
);
