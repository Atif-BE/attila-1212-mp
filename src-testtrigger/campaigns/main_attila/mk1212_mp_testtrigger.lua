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
-- Scenarios, each run once per campaign at the first human turn start of its turn (SP and MP), unless noted.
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
--   Turn 5, pope_changeover (SP only): 1212's own Pope succession runs now (Pope_Changeover_Automatic, as its
--     scheduled-Pope branch does). Expect the new Pope's spawn, the old Pope's kill, cha_trait_pope and
--     hide_character on the new Pope, and the "new Pope" message. Skipped in MP: there 1212's own date, turn 10,
--     tests the succession (POPE-6).
--   Turn 6, kpol2_regions: if Lesser Poland is human, the four Polish regions it lacks are given to it
--     (Transfer_Region_To_Faction; a region held by the other human is taken from it too). The "Form the
--     Kingdom of Poland" dilemma appears at its turn-6 start: answer "Not yet." once, then "Proclaim the Kingdom!" on turn 7.
--   Turn 7, vas1_vassal: an AI faction is made the vassal of another AI faction (cm:force_make_vassal), so
--     both tracer logs show the vassal events at the same turn boundary (VAS-1).
--   Turn 8, Mongol invasion: the pack moves 1212's Mongol precursor turn to 7 and invasion turn to 8 (from 10
--     and 15), so the Golden Horde armies spawn on turn 8 (MONG-1: same tiles in both logs).
--   Turns 10-11, Q11 (MP only; POPE-6): 1212's own Pope succession now runs at turn 10's first human turn start,
--     with a queued kill and the trait from the leader event, so turn 9 is quiet and the pack replaces no Pope. Save at
--     the end of turn 9 and after each of these turns that passes. Compare CharacterBecomesFactionLeader, the trait
--     lines and the leader_after_kill=... note between the two logs. Which PC goes first varies, so the two kills run
--     at different humans' turns; turn_of= in the logs says whose.
--     Turn 10, q11_first_human: notes the human whose turn start ran the succession. A later turn's first human if a
--       save starts past that moment.
--     Turn 11, q11_kill_second_human_turn: an AI leader (Portugal, else Aragon) is killed through the command queue
--       at the turn start of the human who did NOT run the succession. It passes when both logs show the faction's
--       CharacterBecomesFactionLeader on the same cqi. With only one human it never runs.
--   Turn 13, u1_click_dilemma (MP only; Blocker 1): TDD's Nenya pattern. Each player clicks the objectives
--     button (top bar) once, during their own turn: the clicking PC alone issues the turn-2 test dilemma to its
--     own faction. Pick the SECOND option. The logs show whether the dilemma shows only on the clicker's screen and
--     whether its DilemmaChoiceMadeEvent reaches the other PC. Turn 13 only; once per player per game session (not
--     saved), so a reload during turn 13 re-arms it.
--   Turns 13-14, ANNEX-1 (MP annexation by dilemma): turn 13, annex1_vassal: each human gets an AI vassal
--     (cm:force_make_vassal at the first human turn start, recorded in 1212's tracking with Faction_Vassalized, as
--     1212's Buffer States does). Turn 14, annex1_ready: at the
--     first human turn start, each human's first AI vassal that 1212's tracking recorded gets its 20-turn annex delay
--     set to 0, so in MP each human is asked "Annex Vassal: ..." at its own turn-14 start. P1 picks "Begin the
--     annexation.", P2 "Not for 15 turns.". Both logs must show P1's mk_bundle_annex_vassal_regions_* bundle and,
--     regions x 3 turns later, the same grant_faction_handover; P2 is not asked again before turn 29. A
--     "skipped no_tracked_vassal=..." note means 1212's tracking did not see the forced vassal (a VAS-1 lead).
--   Turns 15-17, MP only (STOP-1, Q11): the stopgap as it ships, then the moments it gave up in MP, because a queued
--     kill is proven only at human turn starts. Both of those passing lets its checks come back at those moments. Save
--     at the end of turn 14 and after each turn that passes: a reload replays every probe after that save. Compare
--     CharacterBecomesFactionLeader on the same cqi in both logs, as on turn 11. The riskiest comes last.
--     Turn 15, stop1_separatist_region: an AI faction's LAST region with a governor goes to the separatist Cumans at
--       the first human turn start, so the governor goes with it (2026-10-29 session) and 1212's own stopgap has a
--       character to kill. It uses the raw transfer: 1212's Transfer_Region_To_Faction makes the governor immortal.
--       Both logs must show the same set_region_abandoned (tracer v10) and queued kill by the next human turn start.
--       kept_faction_region=true in the note means no such last region existed, so probably no kill runs. The regions
--       go before the queued kill lands, so this is also the first look at a kill landing on a dying faction.
--     Turn 16, q11_queued_turn_end: an AI leader (Portugal, else Aragon) is killed queued at the first human's turn end.
--     Turn 17, q11_queued_ai_turn: the same kill at that faction's own turn start. With neither alive it never runs,
--       and leaves no note. A failure here replays on every reload from before this turn.
-- Scenarios only use AI factions (human ones are skipped) except kpol2_regions, which needs a human
-- Lesser Poland, and annex1_*, which give the humans vassals. Rules: do not play England; one player plays Lesser Poland.
--
-- Safety: everything only runs in a campaign that had this pack from its first turn (saved flag set on
-- turn 1). Added to an existing campaign by mistake, the pack does nothing.

local Q6_TURN = 2;
local Q6_DILEMMA = "mk_dilemma_story_england_war_with_france";

MK1212_TESTTRIGGER_Q6_ISSUED = {}; -- faction key -> true once the Q6 dilemma was issued (saved)
MK1212_TESTTRIGGER_DONE = {}; -- scenario name -> true once run (saved)
MK1212_TESTTRIGGER_ACTIVE = false; -- true once this campaign had the pack on turn 1 (saved)
MK1212_TESTTRIGGER_Q11_HUMAN = ""; -- the human who ran turn 10's Pope succession (saved)

local U1_CLICK_TURN = 13;
local U1_CLICK_COMPONENT = "button_missions";
local u1_clicked = false; -- per PC on purpose: the probe tests a click on one machine

local TEST_MONGOL_PRECURSOR_TURN = 7;
local TEST_MONGOL_INVASION_TURN = 8;

local LONDON_KEY = "att_reg_britannia_superior_londinium";
local TRANSFER_TARGETS = { "mk_fact_scotland", "mk_fact_france", "mk_fact_hungary" };
-- Separate lists, so the two excommunication scenarios use different factions even after a reload.
local MANUAL_CANDIDATES = { "mk_fact_hungary", "mk_fact_bohemia" };
local NEW_LEADER_CANDIDATES = { "mk_fact_portugal", "mk_fact_aragon" };
local VASSAL_MASTERS = { "mk_fact_france", "mk_fact_hungary", "mk_fact_scotland" };
local VASSAL_CANDIDATES = { "mk_fact_bohemia", "mk_fact_aragon", "mk_fact_portugal" };
local ANNEX_CANDIDATES = { "mk_fact_serbia", "mk_fact_bulgaria", "mk_fact_denmark", "mk_fact_norway" };
local Q11_KILL_CANDIDATES = { "mk_fact_portugal", "mk_fact_aragon" };
local PAPACY_KEY_TT = "mk_fact_papacy";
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
	if cm:is_multiplayer() then
		note("pope_changeover", "skipped", "multiplayer");
		return;
	end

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

-- ANNEX-1: each human, in faction-list order (the same on every machine), gets its own AI vassal.
local function Scenario_Annex1_Vassal()
	local faction_list = cm:model():world():faction_list();
	local used = {};

	for i = 0, faction_list:num_items() - 1 do
		local master = faction_list:item_at(i);

		if master:is_human() then
			local vassal = pick_faction(ANNEX_CANDIDATES, used, false);

			if vassal then
				used[vassal:name()] = true;
				note("annex1_vassal", "master=" .. master:name(), "vassal=" .. vassal:name());
				cm:force_make_vassal(master:name(), vassal:name());

				-- 1212's tracking does not record a forced vassal by itself (vassal_tracking note, 2026-10-30): record it
				-- as 1212's Buffer States does (mechanics_buffer_states.lua:123-127). Its FactionVassalized starts the
				-- 20-turn annex delay, which annex1_ready ends.
				if FACTIONS_TO_FACTIONS_VASSALIZED and Faction_Vassalized then
					Faction_Vassalized(master:name(), vassal:name(), true, false, false);
				end
			else
				note("annex1_vassal", "skipped", "no_candidate_for=" .. master:name());
			end
		end
	end
end

-- ANNEX-1: a turn after annex1_vassal (so 1212's vassal events have arrived and set the 20-turn delay), each
-- human's first AI vassal that 1212's tracking recorded is made ready to annex.
local function Scenario_Annex1_Ready()
	local faction_list = cm:model():world():faction_list();

	for i = 0, faction_list:num_items() - 1 do
		local master = faction_list:item_at(i);

		if master:is_human() then
			local vassals = (FACTIONS_TO_FACTIONS_VASSALIZED or {})[master:name()] or {};
			local ready;

			for j = 1, #vassals do
				if not ready and not cm:model():world():faction_by_key(vassals[j]):is_human() then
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

-- Q11: kills an AI faction leader through the command queue and notes the leader read back straight after.
local function Q11_Kill_Leader(name, candidates)
	if not cm:is_multiplayer() then
		note(name, "skipped", "singleplayer");
		return;
	end

	local faction = pick_faction(candidates, {}, false);

	if not faction then
		note(name, "skipped", "no_candidate");
		return;
	end

	local leader = faction:faction_leader();

	if leader:is_null_interface() then
		note(name, "skipped", "no_leader");
		return;
	end

	local cqi = leader:command_queue_index();
	note(name, "turn_of=" .. context_faction_name, "faction=" .. faction:name(), "old_leader_cqi=" .. tostring(cqi));
	cm:set_character_immortality("character_cqi:" .. cqi, false);
	cm:kill_character("character_cqi:" .. cqi, false, true);

	local after = faction:faction_leader();
	note(name, "leader_after_kill=" .. (after:is_null_interface() and "none" or tostring(after:command_queue_index())));
end

-- The human whose turn start ran 1212's Pope succession: turn 11 uses the other human's turn.
local function Scenario_Q11_First_Human()
	MK1212_TESTTRIGGER_Q11_HUMAN = context_faction_name;
	note("q11_first_human", "faction=" .. MK1212_TESTTRIGGER_Q11_HUMAN);
end

local function Scenario_Q11_Kill_Second_Human_Turn()
	Q11_Kill_Leader("q11_kill_second_human_turn", Q11_KILL_CANDIDATES);
end

local function Scenario_Q11_Queued_AI_Turn()
	Q11_Kill_Leader("q11_queued_ai_turn", Q11_KILL_CANDIDATES);
end

local function Scenario_Q11_Queued_Turn_End()
	Q11_Kill_Leader("q11_queued_turn_end", Q11_KILL_CANDIDATES);
end

-- An AI faction's last region, if it has a governor: he leaves with the region. Not a faction annex1_vassal may have
-- given a human, or the turn-14 annexation would lose its vassal.
local function pick_last_governed_region()
	local region_list = cm:model():world():region_manager():region_list();
	local annex_candidate = {};

	for i = 1, #ANNEX_CANDIDATES do
		annex_candidate[ANNEX_CANDIDATES[i]] = true;
	end

	for i = 0, region_list:num_items() - 1 do
		local region = region_list:item_at(i);
		local owner = region:owning_faction();

		if not owner:is_null_interface() and not owner:is_human() and owner:region_list():num_items() == 1 and region:has_governor()
		and not annex_candidate[owner:name()] then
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

local function Is_Other_Human_Turn(faction)
	return faction:is_human() and MK1212_TESTTRIGGER_Q11_HUMAN ~= "" and faction:name() ~= MK1212_TESTTRIGGER_Q11_HUMAN;
end

local function Is_Q11_Candidate_Turn(faction)
	local candidate = pick_faction(Q11_KILL_CANDIDATES, {}, false);
	return candidate and candidate:name() == faction:name();
end

-- when: whose turn start runs the scenario (the first one in that turn that matches). Default: a human's.
-- at_end: runs at that faction's turn end instead of its turn start.
-- or_later: also runs on a later turn if its own turn's moment has passed (a save from after it).
local SCENARIOS = {
	{ turn = 3, name = "com6_transfer", run = Scenario_COM6_Transfer },
	{ turn = 4, name = "pfav3_manual", run = Scenario_PFAV3_Manual },
	{ turn = 5, name = "pfav3_new_leader", run = Scenario_PFAV3_New_Leader },
	{ turn = 5, name = "pope_changeover", run = Scenario_Pope_Changeover },
	{ turn = 6, name = "kpol2_regions", run = Scenario_KPOL2_Regions },
	{ turn = 7, name = "vas1_vassal", run = Scenario_VAS1_Vassal },
	{ turn = 10, name = "q11_first_human", run = Scenario_Q11_First_Human, or_later = true },
	{ turn = 11, name = "q11_kill_second_human_turn", run = Scenario_Q11_Kill_Second_Human_Turn, when = Is_Other_Human_Turn },
	{ turn = 13, name = "annex1_vassal", run = Scenario_Annex1_Vassal },
	{ turn = 14, name = "annex1_ready", run = Scenario_Annex1_Ready },
	{ turn = 15, name = "stop1_separatist_region", run = Scenario_Stop1_Separatist_Region },
	{ turn = 16, name = "q11_queued_turn_end", run = Scenario_Q11_Queued_Turn_End, at_end = true },
	{ turn = 17, name = "q11_queued_ai_turn", run = Scenario_Q11_Queued_AI_Turn, when = Is_Q11_Candidate_Turn },
};

local function Move_Mongol_Invasion()
	if MK1212_TESTTRIGGER_ACTIVE and MONGOL_INVASION_TURN then
		MONGOL_PRECURSOR_INCIDENT_TURN = TEST_MONGOL_PRECURSOR_TURN;
		MONGOL_INVASION_TURN = TEST_MONGOL_INVASION_TURN;
	end
end

local function Run_Scenarios(faction, at_end)
	context_faction_name = faction:name();

	for i = 1, #SCENARIOS do
		local scenario = SCENARIOS[i];
		local when = scenario.when or Is_Human_Turn;
		local turn_number = cm:model():turn_number();

		if (scenario.at_end == true) == at_end and (scenario.turn == turn_number or (scenario.or_later and turn_number > scenario.turn))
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
	local faction = context:faction();

	if cm:model():turn_number() == 1 then
		MK1212_TESTTRIGGER_ACTIVE = true;
	end

	if not MK1212_TESTTRIGGER_ACTIVE then
		return;
	end

	-- Every turn start (this listener runs before 1212's, which are added later), and on load.
	Move_Mongol_Invasion();

	if cm:model():turn_number() == Q6_TURN and faction:is_human() and not MK1212_TESTTRIGGER_Q6_ISSUED[faction:name()] then
		MK1212_TESTTRIGGER_Q6_ISSUED[faction:name()] = true;
		cm:trigger_dilemma(faction:name(), Q6_DILEMMA);
	end

	Run_Scenarios(faction, false);
end

local function FactionTurnEnd_TestTrigger(context)
	if MK1212_TESTTRIGGER_ACTIVE then
		Run_Scenarios(context:faction(), true);
	end
end

-- Blocker 1 probe: deliberately changes state from a click on one PC (see the header).
local function ComponentLClickUp_TestTrigger(context)
	if u1_clicked or not MK1212_TESTTRIGGER_ACTIVE or not cm:is_multiplayer() or context.string ~= U1_CLICK_COMPONENT
	or cm:model():turn_number() ~= U1_CLICK_TURN then
		return;
	end

	u1_clicked = true;

	local faction_name = cm:get_local_faction();
	note("u1_click_dilemma", "clicked_by=" .. faction_name);
	cm:trigger_dilemma(faction_name, Q6_DILEMMA);
end

cm:add_listener(
	"ComponentLClickUp_MK1212_TestTrigger",
	"ComponentLClickUp",
	true,
	function(context) ComponentLClickUp_TestTrigger(context) end,
	true
);

cm:add_listener(
	"FactionTurnStart_MK1212_TestTrigger",
	"FactionTurnStart",
	true,
	function(context) FactionTurnStart_TestTrigger(context) end,
	true
);

cm:add_listener(
	"FactionTurnEnd_MK1212_TestTrigger",
	"FactionTurnEnd",
	true,
	function(context) FactionTurnEnd_TestTrigger(context) end,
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
		cm:save_value("MK1212_TESTTRIGGER_Q11_HUMAN", MK1212_TESTTRIGGER_Q11_HUMAN, context);
	end
);

cm:register_loading_game_callback(
	function(context)
		MK1212_TESTTRIGGER_Q6_ISSUED = {};

		for key in string.gmatch(cm:load_value("MK1212_TESTTRIGGER_Q6_ISSUED", "", context), "[^,]+") do
			MK1212_TESTTRIGGER_Q6_ISSUED[key] = true;
		end

		MK1212_TESTTRIGGER_ACTIVE = cm:load_value("MK1212_TESTTRIGGER_ACTIVE", false, context);
		MK1212_TESTTRIGGER_Q11_HUMAN = cm:load_value("MK1212_TESTTRIGGER_Q11_HUMAN", "", context);
		Move_Mongol_Invasion(); -- mongol_invasion.lua sets 10/15 when it loads; battles may read them before the next turn start
		MK1212_TESTTRIGGER_DONE = {};

		for name in string.gmatch(cm:load_value("MK1212_TESTTRIGGER_DONE", "", context), "[^,]+") do
			MK1212_TESTTRIGGER_DONE[name] = true;
		end
	end
);
