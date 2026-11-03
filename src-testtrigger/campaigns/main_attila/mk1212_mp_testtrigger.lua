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

local U1_CLICK_TURN = 8;
local U1_CLICK_COMPONENT = "button_missions";
local U1_DILEMMA = "mk_dilemma_story_england_war_with_france";
local u1_clicked = false; -- per PC on purpose

local Q15_TAG = "#mpfix_q15";
local Q15_PATTERN = "#mpfix_q15 (mk_fact_[%w_]+) (%d+)";
local Q15_ID_PATTERN = "^mpfix_q15_(mk_fact_[%w_]+)_%d+$";
local Q15_MARKER_UNIT = "att_rom_cohors";
local Q15_POLL_TRIGGER = "MK1212_TT_Q15_Poll";
local Q15_POLL_SECONDS = 1;
local Q15_TREE_DEPTH = 6;
local Q15_TREE_LENGTH = 3000;
local q15_requests = 0; -- per PC on purpose
local q15_seen = {}; -- per PC on purpose
local q15_killed = {};
local q15_read_failed = false;
local q15_polling = false;
local Q15_Start_Polling;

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

	if cm:model():turn_number() < U1_CLICK_TURN then
		Q15_Start_Polling();
	end

	Run_Scenarios(context:faction());
end

local function context_read(context, method, read)
	local ok, value = pcall(function() return read(context[method](context)); end);

	if ok then
		return value;
	end
end

local function context_methods(context)
	local names = {};

	local function add(from)
		if type(from) == "table" then
			for name, _ in pairs(from) do
				if type(name) == "string" and string.sub(name, 1, 2) ~= "__" then
					names[name] = true;
				end
			end
		end
	end

	add(context);
	local meta = getmetatable(context);

	if type(meta) == "table" then
		add(meta);
		add(meta.__index);
	end

	local sorted = {};

	for name, _ in pairs(names) do
		table.insert(sorted, name);
	end

	table.sort(sorted);
	return table.concat(sorted, "+");
end

local function Note_Q14_Event(event, context)
	if not MK1212_TESTTRIGGER_ACTIVE then
		return;
	end

	local parts = {};

	local function add(key, value)
		if value ~= nil then
			table.insert(parts, key .. "=" .. tostring(value));
		end
	end

	add("faction", context_read(context, "faction", function(faction) return faction:name(); end));
	add("character", context_read(context, "character", function(character) return character:command_queue_index(); end));
	add("military_force", context_read(context, "military_force", function(force) return force:command_queue_index(); end));
	add("region", context_read(context, "region", function(region) return region:name(); end));

	local ok, text = pcall(function() return context.string; end);

	if ok then
		add("string", text);
	end

	local listed, methods = pcall(context_methods, context);
	note("q14_event", "event=" .. event, table.concat(parts, ";"), "methods=" .. tostring(methods));
end

local function q15_find(name)
	local address = cm:ui_root():Find(name);

	if address then
		return UIComponent(address);
	end
end

local function q15_tree(uic, depth)
	local text = uic:Id() .. ":" .. tostring(uic:Visible()) .. ":" .. tostring(uic:GetStateText());

	if depth >= Q15_TREE_DEPTH or uic:ChildCount() == 0 then
		return text;
	end

	local children = {};

	for i = 0, uic:ChildCount() - 1 do
		table.insert(children, q15_tree(UIComponent(uic:Find(i)), depth + 1));
	end

	return text .. "(" .. table.concat(children, ",") .. ")";
end

local q15_add_texts;
local Q15_Relay;

local function q15_highest_in_chat(faction_name)
	local list_uic = q15_find("chat_listview");
	local highest = 0;

	if list_uic then
		local texts = {};
		q15_add_texts(list_uic, texts, 1);

		for i = 1, #texts do
			for found, number in string.gmatch(texts[i], Q15_PATTERN) do
				if found == faction_name then
					highest = math.max(highest, tonumber(number));
				end
			end
		end
	end

	return highest;
end

local function Q15_Request()
	local faction_name = cm:get_local_faction();
	local chat_uic = q15_find("multiplayer_chat");

	if not chat_uic then
		q15_requests = q15_requests + 1;
		note("q15_relay", "request", "no_chat", "send_direct", "n=" .. q15_requests);
		Q15_Relay(faction_name, q15_requests);
		return;
	end

	local tree_ok, tree = pcall(q15_tree, chat_uic, 1);
	note("q15_relay", "chat", "read_ok=" .. tostring(tree_ok), "ui=" .. string.sub(tostring(tree), 1, Q15_TREE_LENGTH));

	local box_address = chat_uic:Find("chat_input_box");

	if not box_address then
		note("q15_relay", "request", "skipped", "no_input_box");
		return;
	end

	q15_requests = math.max(q15_requests, q15_highest_in_chat(faction_name)) + 1;

	local text = Q15_TAG .. " " .. faction_name .. " " .. q15_requests;
	local box_uic = UIComponent(box_address);
	local send_address = chat_uic:Find("button_send_chat");

	note("q15_relay", "request", "text=" .. text, "send_button=" .. tostring(send_address and true or false));
	box_uic:SimulateClick();
	box_uic:SetStateText(text);

	if send_address then
		UIComponent(send_address):SimulateClick();
	end
end

q15_add_texts = function(uic, texts, depth)
	local ok, text = pcall(function() return uic:GetStateText(); end);

	if ok and type(text) == "string" and text ~= "" then
		table.insert(texts, text);
	end

	if depth < Q15_TREE_DEPTH then
		for i = 0, uic:ChildCount() - 1 do
			q15_add_texts(UIComponent(uic:Find(i)), texts, depth + 1);
		end
	end
end

Q15_Relay = function(faction_name, number)
	local key = faction_name .. "_" .. number;

	if q15_seen[key] then
		return;
	end

	q15_seen[key] = true;

	local faction = cm:model():world():faction_by_key(faction_name);

	if faction:is_null_interface() or not faction:has_home_region() then
		note("q15_relay", "relay", "skipped", "no_home_region=" .. key);
		return;
	end

	local region = faction:home_region();
	local x = region:settlement():logical_position_x();
	local y = region:settlement():logical_position_y();
	local id = "mpfix_q15_" .. key;

	note("q15_relay", "relay", "request=" .. key, "by=" .. cm:get_local_faction(), "id=" .. id);
	cm:create_force(faction_name, Q15_MARKER_UNIT, region:name(), x, y, id, true, nil);
end

local function Q15_Read_Chat()
	local list_uic = q15_find("chat_listview");

	if not list_uic then
		return;
	end

	local texts = {};
	q15_add_texts(list_uic, texts, 1);

	for i = 1, #texts do
		for faction_name, number in string.gmatch(texts[i], Q15_PATTERN) do
			Q15_Relay(faction_name, number);
		end
	end
end

Q15_Start_Polling = function()
	if not q15_polling then
		q15_polling = true;
		cm:add_time_trigger(Q15_POLL_TRIGGER, Q15_POLL_SECONDS);
	end
end

local function TimeTrigger_TestTrigger(context)
	if context.string ~= Q15_POLL_TRIGGER then
		return;
	end

	if cm:model():turn_number() >= U1_CLICK_TURN then
		q15_polling = false;
		return;
	end

	local ok, err = pcall(Q15_Read_Chat);

	if not ok and not q15_read_failed then
		q15_read_failed = true;
		note("q15_relay", "read", "error", tostring(err));
	end

	cm:add_time_trigger(Q15_POLL_TRIGGER, Q15_POLL_SECONDS);
end

local function Q15_Clean_Up(context)
	local ok, id = pcall(function() return context.string; end);
	local faction_name = ok and type(id) == "string" and string.match(id, Q15_ID_PATTERN);

	if not faction_name then
		return;
	end

	local forces = cm:model():world():faction_by_key(faction_name):military_force_list();

	for i = 0, forces:num_items() - 1 do
		local force = forces:item_at(i);
		local units = force:unit_list();

		for j = 0, units:num_items() - 1 do
			if force:has_general() and units:num_items() <= 2 and units:item_at(j):unit_key() == Q15_MARKER_UNIT
			and not q15_killed[force:general_character():command_queue_index()] then
				local cqi = force:general_character():command_queue_index();
				q15_killed[cqi] = true;
				note("q15_cleanup", "id=" .. id, "general_cqi=" .. tostring(cqi));
				cm:kill_character("character_cqi:" .. cqi, true, true);
				return;
			end
		end
	end

	note("q15_cleanup", "id=" .. id, "skipped", "no_marker_army");
end

local function ComponentLClickUp_TestTrigger(context)
	if MK1212_TESTTRIGGER_ACTIVE and context.string == U1_CLICK_COMPONENT and cm:model():turn_number() < U1_CLICK_TURN then
		local ok, err = pcall(Q15_Request);

		if not ok then
			note("q15_relay", "request", "error", tostring(err));
		end

		Q15_Start_Polling();

		return;
	end

	if u1_clicked or not MK1212_TESTTRIGGER_ACTIVE or not cm:is_multiplayer() or context.string ~= U1_CLICK_COMPONENT
	or cm:model():turn_number() ~= U1_CLICK_TURN then
		return;
	end

	u1_clicked = true;

	local faction_name = cm:get_local_faction();
	note("u1_click_dilemma", "clicked_by=" .. faction_name);
	cm:trigger_dilemma(faction_name, U1_DILEMMA);
end

cm:add_listener(
	"ComponentLClickUp_MK1212_TestTrigger",
	"ComponentLClickUp",
	true,
	function(context) ComponentLClickUp_TestTrigger(context) end,
	true
);

cm:add_listener(
	"ScriptedForceCreated_MK1212_TestTrigger",
	"ScriptedForceCreated",
	true,
	function(context)
		Note_Q14_Event("ScriptedForceCreated", context);

		if MK1212_TESTTRIGGER_ACTIVE then
			local ok, err = pcall(Q15_Clean_Up, context);

			if not ok then
				note("q15_cleanup", "error", tostring(err));
			end
		end
	end,
	true
);

cm:add_listener(
	"TimeTrigger_MK1212_TestTrigger",
	"TimeTrigger",
	true,
	function(context) TimeTrigger_TestTrigger(context) end,
	true
);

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
