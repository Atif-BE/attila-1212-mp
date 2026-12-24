--------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------
--
-- 	MEDIEVAL KINGDOMS 1212 - MP TEST TRIGGERS (optional test pack)
--
--------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------

MK1212_TESTTRIGGER_DONE = {};
MK1212_TESTTRIGGER_TRIED = {};
MK1212_TESTTRIGGER_ACTIVE = false;
MK1212_TESTTRIGGER_WARS = {};
MK1212_TESTTRIGGER_ACTED = -1;
MK1212_TESTTRIGGER_REGION_TRANSFER = false;
MK1212_TESTTRIGGER_QUICK = true;

local CATHOLIC = "att_rel_chr_catholic";
local ROME_REGION = "att_reg_italia_roma";
local AI_CARDINAL_REALM = "mk_fact_sicily";
local CARDINALS_EACH = 2;
local GOLD_EACH = 40000;
local MONEY_FAVOUR = 9;
local PRETENDER_FAVOUR = 3;
local CRUSADES_DONE = 5;
local CARDINAL_LIFE_TURNS = 8;
local HARD_STOP_TURN = 40;
local EMPEROR_WAIT_TURN = 12;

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

local function papacy_key()
	return PAPAL_STATES_KEY or "mk_fact_papacy";
end

local function is_excommunicated(faction_name)
	return type(FACTION_EXCOMMUNICATED) == "table" and FACTION_EXCOMMUNICATED[faction_name] == true;
end

local function is_human_key(key)
	local faction = faction_by_key(key);

	return faction ~= nil and faction:is_human();
end

local function in_list(list, value)
	for i = 1, #list do
		if list[i] == value then
			return true;
		end
	end

	return false;
end

local function Faction_Keys()
	local keys = {};
	local faction_list = cm:model():world():faction_list();

	for i = 0, faction_list:num_items() - 1 do
		table.insert(keys, faction_list:item_at(i):name());
	end

	table.sort(keys);

	return keys;
end

local function Human_Keys(catholic_only)
	local keys = {};
	local names = Faction_Keys();

	for i = 1, #names do
		local faction = faction_by_key(names[i]);

		if faction:is_human() and (not catholic_only or (faction:state_religion() == CATHOLIC and not is_excommunicated(names[i]))) then
			table.insert(keys, names[i]);
		end
	end

	return keys;
end

local function Pope_Ready()
	return PAPAL_FAVOUR_SYSTEM_ACTIVE == true and type(COLLEGE_OF_CARDINALS) == "table" and type(Is_Sede_Vacante_Pope_College) == "function"
		and type(Pope_Succession) == "function" and type(Set_Support_Pope_College) == "function" and type(Update_Pope_Favour) == "function"
		and type(Sorted_Keys_Pope_College) == "function" and type(Count_Faction_Supporters_Pope_College) == "function" and type(Can_Field_Party_Pope_College) == "function"
		and type(FACTION_POPE_FAVOUR) == "table";
end

local function Rome_Pending()
	return type(Rome_Dilemma_Pending_Pope) == "function" and Rome_Dilemma_Pending_Pope() == true;
end

local function Hre_Ready()
	return type(mkHRE) == "table" and type(mkHRE.factions) == "table" and mkHRE.destroyed ~= true and (mkHRE.current_reform or 0) < 9;
end

local function Free_Cardinals(turn_number)
	local free = {};
	local ids = Sorted_Keys_Pope_College(COLLEGE_OF_CARDINALS);

	for i = 1, #ids do
		local cardinal = COLLEGE_OF_CARDINALS[ids[i]];

		if cardinal.support == papacy_key() and cardinal.cqi == "" and cardinal.pope == 0 and cardinal.hostile == ""
			and (cardinal.death_turn == nil or cardinal.death_turn >= turn_number + CARDINAL_LIFE_TURNS) then
			table.insert(free, ids[i]);
		end
	end

	return free;
end

local function Top_Up_Cardinals(faction_name, free)
	local given = 0;

	while Count_Faction_Supporters_Pope_College(faction_name) < CARDINALS_EACH and #free > 0 do
		Set_Support_Pope_College(table.remove(free, 1), faction_name);
		given = given + 1;
	end

	return given;
end

local function Scenario_College_Ready()
	if not Pope_Ready() then
		note("college_ready", "skipped", "no_pope");
		return;
	end

	local humans = Human_Keys(true);

	if #humans == 0 then
		note("college_ready", "skipped", "no_catholic_human");
		return;
	end

	local free = Free_Cardinals(cm:model():turn_number());

	for i = 1, #humans do
		local given = Top_Up_Cardinals(humans[i], free);

		cm:treasury_mod(humans[i], GOLD_EACH);
		note("college_ready", "human=" .. humans[i], "cardinals_given=" .. tostring(given), "cardinals=" .. tostring(Count_Faction_Supporters_Pope_College(humans[i])), "gold=" .. tostring(GOLD_EACH));
	end

	local realm = faction_by_key(AI_CARDINAL_REALM);

	if realm and not realm:is_human() and FactionIsAlive(AI_CARDINAL_REALM) == true and Can_Field_Party_Pope_College(AI_CARDINAL_REALM) then
		local given = Top_Up_Cardinals(AI_CARDINAL_REALM, free);

		note("college_ready", "realm=" .. AI_CARDINAL_REALM, "cardinals_given=" .. tostring(given), "cardinals=" .. tostring(Count_Faction_Supporters_Pope_College(AI_CARDINAL_REALM)));
	else
		note("college_ready", "skipped", "no_ai_cardinal_realm");
	end
end

local function Scenario_Pope_Money()
	if not Pope_Ready() then
		note("pope_money", "skipped", "no_pope");
		return;
	end

	local humans = Human_Keys(true);

	if #humans == 0 then
		note("pope_money", "skipped", "no_catholic_human");
		return;
	end

	if Is_Sede_Vacante_Pope_College() then
		return false, "see_vacant";
	end

	local name = humans[1];

	FACTION_POPE_FAVOUR[name] = math.max(FACTION_POPE_FAVOUR[name] or 5, MONEY_FAVOUR);
	Update_Pope_Favour(faction_by_key(name));
	note("pope_money", "human=" .. name, "favour=" .. tostring(FACTION_POPE_FAVOUR[name]));
end

local function Region_Transfer_Party_Ok(faction, humans)
	if not faction then
		return false;
	end

	local name = faction:name();

	if faction:is_human() or faction:is_horde() or FactionIsAlive(name) ~= true or name == papacy_key() or name == "rebels" or string.find(name, "separatist", 1, true) then
		return false;
	end

	if type(mkHRE) == "table" and type(mkHRE.factions) == "table" and in_list(mkHRE.factions, name) then
		return false;
	end

	for i = 1, #humans do
		if faction:allied_with(faction_by_key(humans[i])) then
			return false;
		end
	end

	return true;
end

local function Region_Neighbour_Owners(region, owner_name)
	local owners = {};
	local list = region:adjacent_region_list();

	for i = 0, list:num_items() - 1 do
		local owner = list:item_at(i):owning_faction();

		if not owner:is_null_interface() and owner:name() ~= owner_name and not in_list(owners, owner:name()) then
			table.insert(owners, owner:name());
		end
	end

	table.sort(owners);

	return owners;
end

local function Probe(stage)
	if type(cm:model():turn_number()) ~= "number" then
		error("state_broken_after=" .. stage, 0);
	end
end

local function Region_Transfer_Candidate()
	local names = Faction_Keys();
	local humans = Human_Keys(false);

	Probe("keys");

	for i = 1, #names do
		local owner = faction_by_key(names[i]);
		local ok = Region_Transfer_Party_Ok(owner, humans);

		Probe("party:" .. names[i]);

		if ok and owner:has_home_region() and owner:region_list():num_items() >= 2 then
			local capital = owner:home_region():name();
			local regions = {};
			local region_names = {};
			local list = owner:region_list();

			for j = 0, list:num_items() - 1 do
				local region = list:item_at(j);

				regions[region:name()] = region;
				table.insert(region_names, region:name());
			end

			table.sort(region_names);
			Probe("regions:" .. names[i]);

			for j = 1, #region_names do
				if region_names[j] ~= capital then
					local receivers = Region_Neighbour_Owners(regions[region_names[j]], names[i]);

					Probe("neighbours:" .. region_names[j]);

					for k = 1, #receivers do
						if in_list(names, receivers[k]) and Region_Transfer_Party_Ok(faction_by_key(receivers[k]), humans) then
							Probe("receiver:" .. receivers[k]);

							return region_names[j], names[i], receivers[k];
						end
					end
				end
			end
		end
	end
end

local function Scenario_Region_Transfer()
	if type(Transfer_Region_To_Faction) ~= "function" then
		note("region_transfer", "skipped", "no_transfer");
		return;
	end

	local region, owner, receiver = Region_Transfer_Candidate();

	if not region then
		return false, "no_region";
	end

	note("region_transfer", "region=" .. region, "from=" .. owner, "to=" .. receiver);
	Transfer_Region_To_Faction(region, receiver);
	Probe("transfer");
end

local function Rome_Neighbour_Humans(humans)
	local rome = cm:model():world():region_manager():region_by_key(ROME_REGION);
	local found = {};

	if rome:is_null_interface() or rome:owning_faction():is_null_interface() or rome:owning_faction():name() ~= papacy_key() then
		return found;
	end

	local neighbours = Region_Neighbour_Owners(rome, papacy_key());

	for i = 1, #humans do
		if in_list(neighbours, humans[i]) then
			table.insert(found, humans[i]);
		end
	end

	return found;
end

local function Rome_Free_Humans(humans)
	local rome_humans = Rome_Neighbour_Humans(humans);
	local free = {};

	for i = 1, #humans do
		if not in_list(rome_humans, humans[i]) then
			table.insert(free, humans[i]);
		end
	end

	return free;
end

local function Pope_Backer(candidates)
	local backer = POPE_CONTROLLING_FACTION;

	if not in_list(candidates, backer) then
		backer = candidates[1];
		Pope_Backs_Realm_Pope_College(backer, "gifts");
	end

	return backer;
end

local function Scenario_Pope_Succession()
	if not Pope_Ready() or type(CURRENT_POPE) ~= "number" or type(LAST_POPE) ~= "number" then
		note("pope_succession", "skipped", "no_pope");
		return;
	end

	if Is_Sede_Vacante_Pope_College() or Rome_Pending() then
		return false, "see_vacant_or_rome_pending";
	end

	CURRENT_POPE = CURRENT_POPE + 1;
	LAST_POPE = cm:model():turn_number();
	Pope_Succession();
	note("pope_succession", "pope=" .. tostring(CURRENT_POPE), "vacant=" .. tostring(Is_Sede_Vacante_Pope_College()), "curia_candidate=" .. tostring(CONCLAVE_VACANCY_NAME));
end

local function Scenario_Crusade_Ready()
	if not Pope_Ready() or type(Get_Crusade_Request_Pope_College) ~= "function" or type(Pope_Backs_Realm_Pope_College) ~= "function"
		or type(Schedule_Next_Crusade_Crusades) ~= "function" or type(CURRENT_CRUSADE) ~= "number" then
		note("crusade_ready", "skipped", "no_crusades");
		return;
	end

	if CRUSADE_ACTIVE == true then
		note("crusade_ready", "skipped", "crusade_active");
		return;
	end

	local humans = Human_Keys(true);

	if #humans == 0 then
		note("crusade_ready", "skipped", "no_catholic_human");
		return;
	end

	if Is_Sede_Vacante_Pope_College() or Rome_Pending() then
		return false, "see_vacant_or_rome_pending";
	end

	local candidates = Rome_Free_Humans(humans);

	if #candidates == 0 then
		note("crusade_ready", "skipped", "no_human_apart_from_rome_neighbour");
		return;
	end

	local backer = Pope_Backer(candidates);

	if CURRENT_CRUSADE < CRUSADES_DONE then
		CURRENT_CRUSADE = CRUSADES_DONE;
		Schedule_Next_Crusade_Crusades();
	end

	local status = Get_Crusade_Request_Pope_College(backer);
	local target = status.targets[1];

	note("crusade_ready", "backer=" .. backer, "crusade=" .. tostring(CURRENT_CRUSADE), "allowed=" .. tostring(status.allowed), "reason=" .. tostring(status.reason),
		"targets=" .. tostring(#status.targets), "first_target=" .. (target and target.faction or "none"));

	return true;
end

local function Scenario_Rome_Ready()
	if not Pope_Ready() then
		note("rome_ready", "skipped", "no_pope");
		return;
	end

	local rome = cm:model():world():region_manager():region_by_key(ROME_REGION);

	if rome:is_null_interface() or rome:owning_faction():is_null_interface() or rome:owning_faction():name() ~= papacy_key() then
		note("rome_ready", "skipped", "rome_not_papal");
		return;
	end

	if Is_Sede_Vacante_Pope_College() or Rome_Pending() then
		return false, "see_vacant_or_rome_pending";
	end

	local found = Rome_Neighbour_Humans(Human_Keys(true));

	for i = 1, #found do
		if faction_by_key(found[i]):at_war_with(faction_by_key(papacy_key())) then
			note("rome_ready", "human=" .. found[i], "already_at_war");
		else
			MK1212_TESTTRIGGER_WARS[found[i]] = papacy_key();
			note("rome_ready", "human=" .. found[i], "target=" .. papacy_key());
		end
	end

	if #found == 0 then
		note("rome_ready", "skipped", "no_human_next_to_rome");
		return;
	end

	return true;
end

local function Pending_War(faction_name)
	local target_name = MK1212_TESTTRIGGER_WARS[faction_name];

	if not target_name then
		return;
	end

	MK1212_TESTTRIGGER_WARS[faction_name] = nil;

	local faction = faction_by_key(faction_name);
	local target = faction_by_key(target_name);

	if not target or FactionIsAlive(target_name) ~= true or faction:at_war_with(target) or faction:allied_with(target) then
		note("pending_war", "skipped", "human=" .. faction_name, "target=" .. target_name);
		return;
	end

	cm:force_declare_war(faction_name, target_name);
	note("pending_war", "human=" .. faction_name, "target=" .. target_name);
end

local function Scenario_HRE_Election()
	if not Hre_Ready() or type(mkHRE.Process_Election_Result_HRE_Elections) ~= "function" then
		note("hre_election", "skipped", "no_hre");
		return;
	end

	local winner;

	for i = 1, #mkHRE.factions do
		if not winner and mkHRE.factions[i] ~= mkHRE.emperor_key and is_human_key(mkHRE.factions[i]) and FactionIsAlive(mkHRE.factions[i]) == true then
			winner = mkHRE.factions[i];
		end
	end

	if not winner then
		note("hre_election", "skipped", "no_human_member_but_the_emperor");
		return;
	end

	mkHRE:Refresh_HRE_Elections();

	local keys = sorted_keys(mkHRE.elector_votes);
	local overwritten = 0;

	for i = 1, #keys do
		if not is_human_key(keys[i]) then
			mkHRE.elector_votes[keys[i]] = winner;
			overwritten = overwritten + 1;
		end
	end

	note("hre_election", "old_emperor=" .. tostring(mkHRE.emperor_key), "for=" .. winner, "ai_votes=" .. tostring(overwritten));
	mkHRE:Process_Election_Result_HRE_Elections();
	note("hre_election", "new_emperor=" .. tostring(mkHRE.emperor_key), "pretender=" .. tostring(mkHRE.emperor_pretender_key));
end

local function Claimant_Candidates(emperor)
	local humans = Rome_Free_Humans(Human_Keys(true));
	local candidates = {};

	for i = 1, #humans do
		if humans[i] ~= emperor and not in_list(mkHRE.factions, humans[i]) and not faction_by_key(humans[i]):allied_with(faction_by_key(emperor)) then
			table.insert(candidates, humans[i]);
		end
	end

	return candidates;
end

local function Pope_Backs_Human_Claimant(emperor)
	local candidates = Claimant_Candidates(emperor);
	local backed = POPE_CONTROLLING_FACTION;

	if in_list(candidates, backed) then
		return backed;
	end

	if #candidates > 0 and (type(backed) ~= "string" or not is_human_key(backed) or in_list(Rome_Neighbour_Humans(Human_Keys(false)), backed)) then
		return Pope_Backer(candidates);
	end
end

local function Scenario_HRE_Pretender()
	if not Hre_Ready() or not Pope_Ready() or type(Pope_Backs_Realm_Pope_College) ~= "function" then
		note("hre_pretender", "skipped", "no_hre");
		return;
	end

	local emperor = mkHRE.emperor_key;

	if not is_human_key(emperor) then
		if cm:model():turn_number() >= EMPEROR_WAIT_TURN then
			note("hre_pretender", "skipped", "emperor_not_human");
			return;
		end

		return false, "emperor_not_human";
	end

	if Is_Sede_Vacante_Pope_College() or Rome_Pending() then
		return false, "see_vacant_or_rome_pending";
	end

	if mkHRE.emperor_pretender_key ~= "nil" then
		note("hre_pretender", "skipped", "pretender=" .. tostring(mkHRE.emperor_pretender_key));
		return;
	end

	local claimant = Pope_Backs_Human_Claimant(emperor);

	if not claimant then
		note("hre_pretender", "skipped", "pope_backs=" .. tostring(POPE_CONTROLLING_FACTION));
		return;
	end

	mkHRE.emperor_pretender_cooldown = 0;

	if (FACTION_POPE_FAVOUR[emperor] or 5) > PRETENDER_FAVOUR then
		FACTION_POPE_FAVOUR[emperor] = PRETENDER_FAVOUR;
		Update_Pope_Favour(faction_by_key(emperor));
	end

	note("hre_pretender", "emperor=" .. emperor, "claimant=" .. claimant, "favour=" .. tostring(FACTION_POPE_FAVOUR[emperor]));

	return true;
end

local SCENARIOS = {
	{ name = "college_ready", turn = 2, run = Scenario_College_Ready },
	{ name = "pope_money", turn = 3, run = Scenario_Pope_Money },
	{ name = "region_transfer", turn = 3, last = 6, late = true, run = Scenario_Region_Transfer },
	{ name = "pope_succession", turn = 4, last = 5, run = Scenario_Pope_Succession },
	{ name = "crusade_ready", turn = 6, last = HARD_STOP_TURN, one_a_turn = true, run = Scenario_Crusade_Ready },
	{ name = "hre_election", turn = 7, run = Scenario_HRE_Election },
	{ name = "hre_pretender", turn = 8, last = HARD_STOP_TURN, one_a_turn = true, run = Scenario_HRE_Pretender },
	{ name = "rome_ready", turn = 7, last = HARD_STOP_TURN, one_a_turn = true, after = { "crusade_ready", "hre_pretender" }, run = Scenario_Rome_Ready },
};

local QUICK_PLANS = {
	pope_money = { off = true },
	crusade_ready = { turn = 2, last = HARD_STOP_TURN },
	hre_election = { turn = 3, last = 3 },
	hre_pretender = { turn = 4, last = HARD_STOP_TURN },
	pope_succession = { turn = 6, last = HARD_STOP_TURN, after = { "crusade_ready", "hre_pretender" } },
	rome_ready = { turn = 7, last = HARD_STOP_TURN, after = { "pope_succession" } },
};

local function Plan(scenario)
	return MK1212_TESTTRIGGER_QUICK and QUICK_PLANS[scenario.name] or scenario;
end

local function Unfinished_Before(scenario)
	local before = Plan(scenario).after or {};

	for i = 1, #before do
		if not MK1212_TESTTRIGGER_DONE[before[i]] then
			return before[i];
		end
	end
end

local function Run_Scenario(scenario, turn_number, last)
	MK1212_TESTTRIGGER_TRIED[scenario.name] = turn_number;

	local unfinished = Unfinished_Before(scenario);

	if unfinished then
		note(scenario.name, "waiting", "after_" .. unfinished);
		return;
	elseif scenario.one_a_turn and MK1212_TESTTRIGGER_ACTED == turn_number then
		note(scenario.name, "waiting", "one_event_a_turn");
		return;
	end

	note(scenario.name, "begin");

	local ok, result, reason = pcall(scenario.run);

	if not ok then
		MK1212_TESTTRIGGER_DONE[scenario.name] = true;
		note(scenario.name, "error", tostring(result));
	elseif result == false and turn_number < last then
		note(scenario.name, "waiting", tostring(reason));
	elseif result == false then
		MK1212_TESTTRIGGER_DONE[scenario.name] = true;
		note(scenario.name, "gave_up", tostring(reason));
	else
		MK1212_TESTTRIGGER_DONE[scenario.name] = true;

		if result == true then
			MK1212_TESTTRIGGER_ACTED = turn_number;
		end

		note(scenario.name, "done");
	end
end

local function Run_Scenarios(faction, late)
	if not faction:is_human() then
		return;
	end

	local turn_number = cm:model():turn_number();

	for i = 1, #SCENARIOS do
		local scenario = SCENARIOS[i];
		local plan = Plan(scenario);
		local last = plan.last or plan.turn;

		if (scenario.late == true) == late and (not scenario.late or MK1212_TESTTRIGGER_REGION_TRANSFER) and not plan.off and not MK1212_TESTTRIGGER_DONE[scenario.name] then
			if turn_number > last then
				MK1212_TESTTRIGGER_DONE[scenario.name] = true;
				note(scenario.name, "expired");
			elseif turn_number >= plan.turn and MK1212_TESTTRIGGER_TRIED[scenario.name] ~= turn_number then
				Run_Scenario(scenario, turn_number, last);
			end
		end
	end

	if not late then
		Pending_War(faction:name());
	end
end

local function FactionTurnStart_TestTrigger(context, late)
	if not late and cm:model():turn_number() == 1 then
		MK1212_TESTTRIGGER_ACTIVE = true;
	end

	if not MK1212_TESTTRIGGER_ACTIVE then
		return;
	end

	local ok, err = pcall(Run_Scenarios, context:faction(), late);

	if not ok then
		note("run", "error", tostring(err));
	end
end

cm:add_listener(
	"FactionTurnStart_MK1212_TestTrigger",
	"FactionTurnStart",
	true,
	function(context) FactionTurnStart_TestTrigger(context, false) end,
	true
);

cm:register_ui_created_callback(
	function()
		cm:register_first_tick_callback(
			function()
				if not MK1212_TESTTRIGGER_REGION_TRANSFER then
					return;
				end

				cm:add_listener(
					"FactionTurnStart_MK1212_TestTrigger_Late",
					"FactionTurnStart",
					true,
					function(context) FactionTurnStart_TestTrigger(context, true) end,
					true
				);
			end
		);
	end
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
		cm:save_value("MK1212_TESTTRIGGER_ACTED", MK1212_TESTTRIGGER_ACTED, context);

		local tried = "";
		names = sorted_keys(MK1212_TESTTRIGGER_TRIED);

		for i = 1, #names do
			tried = tried .. names[i] .. "=" .. tostring(MK1212_TESTTRIGGER_TRIED[names[i]]) .. ";";
		end

		cm:save_value("MK1212_TESTTRIGGER_TRIED", tried, context);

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
		MK1212_TESTTRIGGER_ACTED = cm:load_value("MK1212_TESTTRIGGER_ACTED", -1, context);
		MK1212_TESTTRIGGER_DONE = {};
		MK1212_TESTTRIGGER_TRIED = {};
		MK1212_TESTTRIGGER_WARS = {};

		for faction_name, owner_name in string.gmatch(cm:load_value("MK1212_TESTTRIGGER_WARS", "", context), "([^=;]+)=([^;]+);") do
			MK1212_TESTTRIGGER_WARS[faction_name] = owner_name;
		end

		for name, turn_number in string.gmatch(cm:load_value("MK1212_TESTTRIGGER_TRIED", "", context), "([^=;]+)=([^;]+);") do
			MK1212_TESTTRIGGER_TRIED[name] = tonumber(turn_number);
		end

		for name in string.gmatch(cm:load_value("MK1212_TESTTRIGGER_DONE", "", context), "[^,]+") do
			MK1212_TESTTRIGGER_DONE[name] = true;
		end
	end
);
