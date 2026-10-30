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
--     hide_character on the new Pope, and the "new Pope" message. Skipped in MP: the succession is off in MP
--     (POPE-6; in the 2026-10-30 session the old Pope's kill reached the client only and the game desynced).
--   Turn 6, kpol2_regions: if Lesser Poland is human, the four Polish regions it lacks are given to it
--     (Transfer_Region_To_Faction; a region held by the other human is taken from it too). The "Form the
--     Kingdom of Poland" dilemma appears at its turn-6 start: answer "Not yet." once, then "Proclaim the Kingdom!" on turn 7.
--   Turn 7, vas1_vassal: an AI faction is made the vassal of another AI faction (cm:force_make_vassal), so
--     both tracer logs show the vassal events at the same turn boundary (VAS-1).
--   Turn 8, Mongol invasion: the pack moves 1212's Mongol precursor turn to 7 and invasion turn to 8 (from 10
--     and 15), so the Golden Horde armies spawn on turn 8 (MONG-1: same tiles in both logs).
--   Turns 9-11, Q11 probes (MP only; POPE-6): where does a script kill reach every PC? A kill at the client's
--     turn start is already answered (2026-10-29/30: it reached the client only), so it is not repeated. Save at
--     the end of turn 8 and after each probe turn that passes: a probe may desync (resync then) or crash the host,
--     and a reload replays every probe after that save. Each writes the leader it reads back right after the kill
--     (leader_after_kill=... / leader_after_changeover=...); compare that line, CharacterBecomesFactionLeader and
--     the trait lines between the two logs.
--     Turn 9, q11_pope_ai_turn: 1212's Pope succession (Pope_Changeover_Automatic: spawn, kill, trait, hide) at
--       the Papal States' own (AI) turn start, the candidate moment for bringing it back in MP. It passes when
--       both logs show cha_trait_pope on the same new cqi, not on old_pope_cqi. Papal States dead or human: a
--       skip note at the first human turn start.
--     Turn 10, q11_kill_ai_turn: an AI leader (Sweden, else Norway) is killed at that faction's own turn start:
--       a plain kill at an AI turn, without the spawn of turn 9. It comes before the host-turn kill because it
--       decides POPE-6 option 2, and a host-turn kill that crashes every time would otherwise block it. No
--       candidate: a skip note at the first human turn start.
--     Turn 11, q11_kill_second_human_turn: an AI leader (Portugal, else Aragon) is killed at the turn start of the
--       human who does NOT go first (q11_first_human notes who did). The first human has been the client in
--       every session so far, so this is most likely the host's turn; the tracer header says which PC is the host.
--       With only one human it never runs.
--   Turn 12, q11_pope_queued (MP only): TDD's way of replacing a leader (notes/external/tdd/README.md), at the first
--     human turn start, where 1212's own kill reached one PC only. The new Pope is spawned as heir, the old one
--     killed through the command queue (kill_character's third argument true; 1212 passes false), and the trait and
--     hide go to the character of the Papal States' CharacterBecomesFactionLeader event, not to a re-read leader.
--     It passes when both logs show the event, cha_trait_pope and hide_character on the same new cqi.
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
MK1212_TESTTRIGGER_Q11_HUMAN = ""; -- the first human to start turn 11 (q11_first_human; saved)
MK1212_TESTTRIGGER_POPE_TRAIT_PENDING = false; -- q11_pope_queued waits for the new Pope's leader event (saved)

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
local Q11_KILL_A_CANDIDATES = { "mk_fact_portugal", "mk_fact_aragon" };
local Q11_KILL_B_CANDIDATES = { "mk_fact_sweden", "mk_fact_norway" };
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

-- Q11: the Pope succession at the Papal States' own turn start (see the header).
local function Scenario_Q11_Pope_AI_Turn()
	if not cm:is_multiplayer() then
		note("q11_pope_ai_turn", "skipped", "singleplayer");
		return;
	end

	local papacy = cm:model():world():faction_by_key(PAPACY_KEY_TT);

	if papacy:is_null_interface() or papacy:is_human() or PAPAL_STATES_DEAD == true or not Pope_Changeover_Automatic then
		note("q11_pope_ai_turn", "skipped", "papacy_human_dead_or_pope_script_missing");
		return;
	end

	local leader = papacy:faction_leader();
	note("q11_pope_ai_turn", "turn_of=" .. context_faction_name,
		"old_pope_cqi=" .. (leader:is_null_interface() and "none" or tostring(leader:command_queue_index())),
		"current_pope=" .. tostring(CURRENT_POPE));

	-- As FactionTurnStart_Pope does when a scheduled Pope's turn comes (mechanics_pope.lua).
	CURRENT_POPE = CURRENT_POPE + 1;
	LAST_POPE = cm:model():turn_number();
	Pope_Changeover_Automatic();

	local new_leader = papacy:faction_leader();
	note("q11_pope_ai_turn", "leader_after_changeover=" .. (new_leader:is_null_interface() and "none" or tostring(new_leader:command_queue_index())));
end

-- Q11: kills an AI faction leader now and notes the leader read back straight after, as Pope_Changeover does.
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
	cm:kill_character("character_cqi:" .. cqi, false, false);

	local after = faction:faction_leader();
	note(name, "leader_after_kill=" .. (after:is_null_interface() and "none" or tostring(after:command_queue_index())));
end

-- Q11 with TDD's technique: queued kill, trait from the leader event (see the header).
local function Scenario_Q11_Pope_Queued()
	if not cm:is_multiplayer() then
		note("q11_pope_queued", "skipped", "singleplayer");
		return;
	end

	local papacy = cm:model():world():faction_by_key(PAPACY_KEY_TT);

	if papacy:is_null_interface() or papacy:is_human() or PAPAL_STATES_DEAD == true or not POPE_LIST then
		note("q11_pope_queued", "skipped", "papacy_human_dead_or_pope_script_missing");
		return;
	end

	local leader = papacy:faction_leader();

	if leader:is_null_interface() then
		note("q11_pope_queued", "skipped", "no_leader");
		return;
	end

	local pope = POPE_LIST[CURRENT_POPE + 1];

	if not pope then
		note("q11_pope_queued", "skipped", "no_next_pope_in_list");
		return;
	end

	CURRENT_POPE = CURRENT_POPE + 1;
	LAST_POPE = cm:model():turn_number();

	local cqi = leader:command_queue_index();
	note("q11_pope_queued", "turn_of=" .. context_faction_name, "old_pope_cqi=" .. tostring(cqi), "new_pope=" .. pope.name);

	-- As Pope_Changeover (mechanics_pope.lua), except for the queued kill and the trait.
	cm:spawn_character_into_family_tree(PAPACY_KEY_TT, pope.name, "", "", "", pope.age, true, "", "", true, "mk_pap_t1_pope", true, false);
	MK1212_TESTTRIGGER_POPE_TRAIT_PENDING = true;
	cm:set_character_immortality("character_cqi:" .. cqi, false);
	cm:kill_character("character_cqi:" .. cqi, false, true);

	local after = papacy:faction_leader();
	note("q11_pope_queued", "leader_after_kill=" .. (after:is_null_interface() and "none" or tostring(after:command_queue_index())));
end

local function Scenario_Q11_First_Human()
	MK1212_TESTTRIGGER_Q11_HUMAN = context_faction_name;
	note("q11_first_human", "faction=" .. context_faction_name);
end

local function Scenario_Q11_Kill_Second_Human_Turn()
	Q11_Kill_Leader("q11_kill_second_human_turn", Q11_KILL_A_CANDIDATES);
end

local function Scenario_Q11_Kill_AI_Turn()
	Q11_Kill_Leader("q11_kill_ai_turn", Q11_KILL_B_CANDIDATES);
end

local function Is_Human_Turn(faction)
	return faction:is_human();
end

-- The Papal States' own turn start; or the first human's when they cannot take a turn as AI, so the skip is noted.
local function Is_Papacy_Turn(faction)
	local papacy = cm:model():world():faction_by_key(PAPACY_KEY_TT);
	local available = not papacy:is_null_interface() and not papacy:is_human() and PAPAL_STATES_DEAD ~= true;

	if available then
		return faction:name() == PAPACY_KEY_TT;
	end

	return faction:is_human();
end

local function Is_Other_Human_Turn(faction)
	return faction:is_human() and MK1212_TESTTRIGGER_Q11_HUMAN ~= "" and faction:name() ~= MK1212_TESTTRIGGER_Q11_HUMAN;
end

-- The kill candidate's own turn start; or the first human's when there is none, so the skip is noted.
local function Is_Kill_Candidate_Turn(faction)
	local candidate = pick_faction(Q11_KILL_B_CANDIDATES, {}, false);

	if candidate then
		return faction:name() == candidate:name();
	end

	return faction:is_human();
end

-- when: whose turn start runs the scenario (the first one in that turn that matches). Default: a human's.
local SCENARIOS = {
	{ turn = 3, name = "com6_transfer", run = Scenario_COM6_Transfer },
	{ turn = 4, name = "pfav3_manual", run = Scenario_PFAV3_Manual },
	{ turn = 5, name = "pfav3_new_leader", run = Scenario_PFAV3_New_Leader },
	{ turn = 5, name = "pope_changeover", run = Scenario_Pope_Changeover },
	{ turn = 6, name = "kpol2_regions", run = Scenario_KPOL2_Regions },
	{ turn = 7, name = "vas1_vassal", run = Scenario_VAS1_Vassal },
	{ turn = 9, name = "q11_pope_ai_turn", run = Scenario_Q11_Pope_AI_Turn, when = Is_Papacy_Turn },
	{ turn = 10, name = "q11_kill_ai_turn", run = Scenario_Q11_Kill_AI_Turn, when = Is_Kill_Candidate_Turn },
	{ turn = 11, name = "q11_first_human", run = Scenario_Q11_First_Human },
	{ turn = 11, name = "q11_kill_second_human_turn", run = Scenario_Q11_Kill_Second_Human_Turn, when = Is_Other_Human_Turn },
	{ turn = 12, name = "q11_pope_queued", run = Scenario_Q11_Pope_Queued },
	{ turn = 13, name = "annex1_vassal", run = Scenario_Annex1_Vassal },
	{ turn = 14, name = "annex1_ready", run = Scenario_Annex1_Ready },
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

	for i = 1, #SCENARIOS do
		local scenario = SCENARIOS[i];
		local when = scenario.when or Is_Human_Turn;

		if scenario.turn == cm:model():turn_number() and not MK1212_TESTTRIGGER_DONE[scenario.name] and when(faction) then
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

local function CharacterBecomesFactionLeader_TestTrigger(context)
	if not MK1212_TESTTRIGGER_POPE_TRAIT_PENDING then
		return;
	end

	local character = context:character();

	if character:faction():name() ~= PAPACY_KEY_TT then
		return;
	end

	MK1212_TESTTRIGGER_POPE_TRAIT_PENDING = false;

	local lookup = "character_cqi:" .. character:command_queue_index();
	note("q11_pope_queued", "new_leader_event_cqi=" .. tostring(character:command_queue_index()));
	cm:force_add_trait(lookup, "cha_trait_pope", false);
	cm:hide_character(lookup, true);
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
	"CharacterBecomesFactionLeader_MK1212_TestTrigger",
	"CharacterBecomesFactionLeader",
	true,
	function(context) CharacterBecomesFactionLeader_TestTrigger(context) end,
	true
);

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
		cm:save_value("MK1212_TESTTRIGGER_POPE_TRAIT_PENDING", MK1212_TESTTRIGGER_POPE_TRAIT_PENDING, context);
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
		MK1212_TESTTRIGGER_POPE_TRAIT_PENDING = cm:load_value("MK1212_TESTTRIGGER_POPE_TRAIT_PENDING", false, context);
		Move_Mongol_Invasion(); -- mongol_invasion.lua sets 10/15 when it loads; battles may read them before the next turn start
		MK1212_TESTTRIGGER_DONE = {};

		for name in string.gmatch(cm:load_value("MK1212_TESTTRIGGER_DONE", "", context), "[^,]+") do
			MK1212_TESTTRIGGER_DONE[name] = true;
		end
	end
);
