--------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------
--
-- 	MEDIEVAL KINGDOMS 1212 - MP TEST TRIGGERS (optional test pack)
--
--------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------
-- Forces rare situations early in a throwaway test campaign so one session answers engine
-- questions. Unlike the tracer, this CHANGES the game: every player in an MP test must have the
-- same version installed, or none. Never give it to ordinary players.
--
-- Q6: on turn 2 every human faction gets one existing 1212 dilemma whose choices only show text
-- (choice 1) or apply a dummy payload (choice 2). Each player picks a different option; both
-- tracer logs must then show both factions' DilemmaChoiceMadeEvent with the same choice numbers.
-- Do not play England in the test: 1212's England story reacts to this dilemma when England is human.
--
-- Scenarios, each run once per campaign at the first human turn start of its turn (SP and MP).
-- With the tracer installed, each writes "A scenario <name> ..." lines; the game's own effects show
-- as the tracer's usual C/E lines.
--   Turn 3, com6_transfer: an AI-held region with a governor (London if it has one), whose owner keeps at least one
--     other region (so the governor survives the handover), goes to an AI faction via 1212's
--     Transfer_Region_To_Faction. Expect set_character_immortality true, the transfer, then false, and
--     no script error. This runs before 1212's own turn-start code, so the transfer may come just after
--     the "done" note (deferred to the same turn start), and the "false" may come in the same turn start.
--   Turn 4, pfav3_manual: an AI Catholic faction is excommunicated, then lifted with
--     Remove_Excommunication_Manual. Expect the lifted message and no script error.
--   Turn 5, pfav3_new_leader (SP only): another AI Catholic faction is excommunicated silently and its leader
--     killed. Search for its CharacterBecomesFactionLeader (it may come later, e.g. at that faction's
--     own turn) and the excommunication bundle removed right after it. Skipped in MP: in the 2026-10-29
--     session this kill was followed by a host crash, with the leader change logged at once on the client
--     but not on the host.
--   Turn 5, pope_changeover: 1212's own Pope succession runs now (Pope_Changeover_Automatic, as its
--     scheduled-Pope branch does). It kills the Papal States' leader at a human turn start, which 1212 does
--     in every campaign at turn 10 (Honorius III, 1216.5) and at each later scheduled Pope. Expect the new
--     Pope's spawn, the old Pope's kill, cha_trait_pope and hide_character on the new Pope, and "new Pope"
--     messages, identical in both logs. It takes Honorius III's turn-10 change, so turn 10 then passes quietly.
--   Turn 6, kpol2_regions: if Lesser Poland is human, the four Polish regions it lacks are given to it
--     (Transfer_Region_To_Faction; a region held by the other human is taken from it too). The "Form the
--     Kingdom of Poland" dilemma appears at its turn-6 start: answer "Not yet." once, then "Proclaim the Kingdom!" on turn 7.
--   Turn 7, vas1_vassal: an AI faction is made the vassal of another AI faction (cm:force_make_vassal), so
--     both tracer logs show the vassal events at the same turn boundary (VAS-1).
--   Turn 8, Mongol invasion: the pack moves 1212's Mongol precursor turn to 7 and invasion turn to 8 (from 10
--     and 15), so the Golden Horde armies spawn on turn 8 (MONG-1: same tiles in both logs).
-- Scenarios only use AI factions (human ones are skipped) except kpol2_regions, which needs a human
-- Lesser Poland. Rules: do not play England; one player plays Lesser Poland.
--
-- Safety: everything only runs in a campaign that had this pack from its first turn (saved flag set on
-- turn 1). Added to an existing campaign by mistake, the pack does nothing.

local Q6_TURN = 2;
local Q6_DILEMMA = "mk_dilemma_story_england_war_with_france";

MK1212_TESTTRIGGER_Q6_ISSUED = {}; -- faction key -> true once the Q6 dilemma was issued (saved)
MK1212_TESTTRIGGER_DONE = {}; -- scenario name -> true once run (saved)
MK1212_TESTTRIGGER_ACTIVE = false; -- true once this campaign had the pack on turn 1 (saved)

local TEST_MONGOL_PRECURSOR_TURN = 7;
local TEST_MONGOL_INVASION_TURN = 8;

local LONDON_KEY = "att_reg_britannia_superior_londinium";
local TRANSFER_TARGETS = { "mk_fact_scotland", "mk_fact_france", "mk_fact_hungary" };
-- Separate lists, so the two excommunication scenarios use different factions even after a reload.
local MANUAL_CANDIDATES = { "mk_fact_hungary", "mk_fact_bohemia" };
local NEW_LEADER_CANDIDATES = { "mk_fact_portugal", "mk_fact_aragon" };
local VASSAL_MASTERS = { "mk_fact_france", "mk_fact_hungary", "mk_fact_scotland" };
local VASSAL_CANDIDATES = { "mk_fact_bohemia", "mk_fact_aragon", "mk_fact_portugal" };
local PAPACY_KEY_TT = "mk_fact_papacy";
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

-- An alive AI faction from the list (in list order), not excluded, optionally Catholic.
local function pick_faction(keys, exclude, catholic)
	local by_key = {};
	local faction_list = cm:model():world():faction_list();

	for i = 0, faction_list:num_items() - 1 do
		local faction = faction_list:item_at(i);
		by_key[faction:name()] = faction;
	end

	for i = 1, #keys do
		local faction = by_key[keys[i]];

		if faction and not faction:is_human() and faction:region_list():num_items() > 0 and not exclude[keys[i]]
		and (not catholic or faction:state_religion() == "att_rel_chr_catholic") then
			return faction;
		end
	end
end

-- An AI-held region with a governor, so the governor-immortality path runs, whose owner keeps another region
-- (a faction's last region took its governor with it in the 2026-10-29 session): London if it qualifies,
-- otherwise the first such region in the model's region list (the same order on every machine).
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
	local target = pick_faction(TRANSFER_TARGETS, { [owner:name()] = true }, false);

	if not target then
		note("com6_transfer", "skipped", "no_target");
		return;
	end

	note("com6_transfer", "region=" .. region:name(), "governor_cqi=" .. tostring(region:governor():command_queue_index()),
		"from=" .. owner:name(), "to=" .. target:name());
	Transfer_Region_To_Faction(region:name(), target:name());
end

local function Scenario_PFAV3_Manual()
	local faction = pick_faction(MANUAL_CANDIDATES, {}, true);

	if not faction or PAPAL_FAVOUR_SYSTEM_ACTIVE ~= true then
		note("pfav3_manual", "skipped", "no_candidate_or_favour_inactive");
		return;
	end

	note("pfav3_manual", "faction=" .. faction:name());
	Force_Excommunication(faction:name(), false);
	Remove_Excommunication_Manual(faction:name());
end

local function Scenario_PFAV3_New_Leader()
	if cm:is_multiplayer() then
		note("pfav3_new_leader", "skipped", "multiplayer");
		return;
	end

	local faction = pick_faction(NEW_LEADER_CANDIDATES, {}, true);

	if not faction or PAPAL_FAVOUR_SYSTEM_ACTIVE ~= true then
		note("pfav3_new_leader", "skipped", "no_candidate_or_favour_inactive");
		return;
	end

	local leader = faction:faction_leader();

	if leader:is_null_interface() then
		note("pfav3_new_leader", "skipped", "no_leader");
		return;
	end

	note("pfav3_new_leader", "faction=" .. faction:name(), "leader_cqi=" .. tostring(leader:command_queue_index()));
	Force_Excommunication(faction:name(), true);
	cm:kill_character("character_cqi:" .. leader:command_queue_index(), false, false);
end

local function Scenario_Pope_Changeover()
	local papacy = pick_faction({ PAPACY_KEY_TT }, {}, false);

	if not papacy or PAPAL_STATES_DEAD == true or not Pope_Changeover_Automatic then
		note("pope_changeover", "skipped", "papacy_human_dead_or_without_regions_or_pope_script_missing");
		return;
	end

	local leader = papacy:faction_leader();
	note("pope_changeover", "old_pope_cqi=" .. (leader:is_null_interface() and "none" or tostring(leader:command_queue_index())),
		"current_pope=" .. tostring(CURRENT_POPE));

	-- As FactionTurnStart_Pope does when a scheduled Pope's turn comes (mechanics_pope.lua).
	CURRENT_POPE = CURRENT_POPE + 1;
	LAST_POPE = cm:model():turn_number();
	Pope_Changeover_Automatic();
end

local context_faction_name; -- the faction whose FactionTurnStart is running the scenarios

local function Scenario_KPOL2_Regions()
	local poland = cm:model():world():faction_by_key(POLAND_KEY_TT);

	if poland:is_null_interface() or not poland:is_human() then
		note("kpol2_regions", "skipped", "lesser_poland_not_human");
		return;
	end

	-- This listener runs before 1212's FactionTurnStart_Global, so FACTION_TURN still names the faction whose turn
	-- just ended. Set it now (1212 sets the same value next), or a region owned by that AI faction would be deferred
	-- into 1212's single REGION_TO_TRANSFER slot and Poland would not hold all four at its turn start.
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

local function Scenario_VAS1_Vassal()
	local master = pick_faction(VASSAL_MASTERS, {}, false);

	if not master then
		note("vas1_vassal", "skipped", "no_master");
		return;
	end

	local vassal = pick_faction(VASSAL_CANDIDATES, { [master:name()] = true }, false);

	if not vassal then
		note("vas1_vassal", "skipped", "no_vassal");
		return;
	end

	-- Probes the engine: the VAS-1 check is whether FactionSubjugatesOtherFaction / PositiveDiplomaticEvent arrive
	-- for a forced vassal, at the same turn boundary on both PCs. If no such event shows, 1212's tracking simply
	-- never sees this vassal (buffer states call Faction_Vassalized themselves for that reason).
	note("vas1_vassal", "master=" .. master:name(), "vassal=" .. vassal:name());
	cm:force_make_vassal(master:name(), vassal:name());
end

local SCENARIOS = {
	{ turn = 3, name = "com6_transfer", run = Scenario_COM6_Transfer },
	{ turn = 4, name = "pfav3_manual", run = Scenario_PFAV3_Manual },
	{ turn = 5, name = "pfav3_new_leader", run = Scenario_PFAV3_New_Leader },
	{ turn = 5, name = "pope_changeover", run = Scenario_Pope_Changeover },
	{ turn = 6, name = "kpol2_regions", run = Scenario_KPOL2_Regions },
	{ turn = 7, name = "vas1_vassal", run = Scenario_VAS1_Vassal },
};

local function Move_Mongol_Invasion()
	if MK1212_TESTTRIGGER_ACTIVE and MONGOL_INVASION_TURN then
		MONGOL_PRECURSOR_INCIDENT_TURN = TEST_MONGOL_PRECURSOR_TURN;
		MONGOL_INVASION_TURN = TEST_MONGOL_INVASION_TURN;
	end
end

local function FactionTurnStart_TestTrigger(context)
	local faction = context:faction();

	if cm:model():turn_number() == 1 then
		MK1212_TESTTRIGGER_ACTIVE = true;
	end

	if not MK1212_TESTTRIGGER_ACTIVE then
		return;
	end

	-- Every turn start (this listener runs before 1212's, which are added later), and on load.
	Move_Mongol_Invasion();
	context_faction_name = faction:name();

	if cm:model():turn_number() == Q6_TURN and faction:is_human() and not MK1212_TESTTRIGGER_Q6_ISSUED[faction:name()] then
		MK1212_TESTTRIGGER_Q6_ISSUED[faction:name()] = true;
		cm:trigger_dilemma(faction:name(), Q6_DILEMMA);
	end

	if faction:is_human() then
		for i = 1, #SCENARIOS do
			local scenario = SCENARIOS[i];

			if scenario.turn == cm:model():turn_number() and not MK1212_TESTTRIGGER_DONE[scenario.name] then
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
		local issued = "";
		local keys = {};

		for key, _ in pairs(MK1212_TESTTRIGGER_Q6_ISSUED) do
			table.insert(keys, key);
		end

		table.sort(keys);

		for i = 1, #keys do
			issued = issued .. keys[i] .. ",";
		end

		cm:save_value("MK1212_TESTTRIGGER_Q6_ISSUED", issued, context);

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
	end
);

cm:register_loading_game_callback(
	function(context)
		MK1212_TESTTRIGGER_Q6_ISSUED = {};

		for key in string.gmatch(cm:load_value("MK1212_TESTTRIGGER_Q6_ISSUED", "", context), "[^,]+") do
			MK1212_TESTTRIGGER_Q6_ISSUED[key] = true;
		end

		MK1212_TESTTRIGGER_ACTIVE = cm:load_value("MK1212_TESTTRIGGER_ACTIVE", false, context);
		Move_Mongol_Invasion(); -- mongol_invasion.lua sets 10/15 when it loads; battles may read them before the next turn start
		MK1212_TESTTRIGGER_DONE = {};

		for name in string.gmatch(cm:load_value("MK1212_TESTTRIGGER_DONE", "", context), "[^,]+") do
			MK1212_TESTTRIGGER_DONE[name] = true;
		end
	end
);
