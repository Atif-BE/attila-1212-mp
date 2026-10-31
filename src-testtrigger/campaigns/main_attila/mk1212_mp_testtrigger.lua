--------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------
--
-- 	MEDIEVAL KINGDOMS 1212 - MP TEST TRIGGERS (optional test pack)
--
--------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------
-- Forces what is still unseen in game early in a throwaway 8-turn test campaign. Unlike the tracer, this CHANGES the
-- game: every player in an MP test must have the same version installed, or none. Never give it to ordinary players.
-- A scenario leaves the pack once its result is recorded in notes/STATUS.md (the order and what each player does:
-- notes/TEST_CAMPAIGN.md).
--
-- Each scenario runs once per campaign, at the first human turn start of its turn unless noted. With the tracer
-- installed, each writes "A scenario <name> ..." lines; the game's own effects show as the tracer's usual C/E lines.
--
-- Moved dates, in a test campaign only: the Fifth Crusade's message to turn 2 and its start to turn 3 (from 7 and 11),
-- so 1212's own crusade code runs early.
--
--   Turn 2, kpol2_regions (MPC-1): if Lesser Poland is human, the four Polish regions it lacks are given to it
--     (Transfer_Region_To_Faction; a region held by the other human is taken from it too), so it gets the four-choice
--     "Form the Kingdom of Poland" dilemma at its turn start.
--   Turn 3, com6_transfer (COM-6): an AI-held region with a governor (London if it has one), whose owner keeps at least
--     one other region (so the governor survives the handover), goes to an AI faction via 1212's
--     Transfer_Region_To_Faction. Expect set_character_immortality true, the transfer, then false, and no script error.
--     This runs before 1212's own turn-start code, so the transfer may come just after the "done" note, and the "false"
--     may come in the same turn start.
--   Turn 3, annex1_vassal (ANNEX-1): each human gets an AI vassal (cm:force_make_vassal).
--   Turn 3, annex1_record (ANNEX-1), at the next AI turn start (on turn 4 if none is left): each forced vassal is recorded in 1212's tracking with
--     Faction_Vassalized, as 1212's Buffer States does. Recorded earlier, 1212's check of the master's own turn start or
--     end can run before the force lands and drop the vassal: this happened to the first human in the 2026-10-30
--     session, most likely because the two still counted as at war.
--   Turn 4, annex1_ready (ANNEX-1): each human's first AI vassal that 1212's tracking recorded gets its 20-turn annex
--     delay set to 0, so each human is asked "Annex Vassal: ..." at its own turn-4 start. That can be a vassal the
--     faction starts with (Hungary's Croatia), not the forced one. A "skipped no_tracked_vassal=..." note means 1212's
--     tracking did not see the forced vassal.
--   Turn 6, stop1_separatist_region (STOP-1), MP only: an AI faction's LAST region with a governor goes to the separatist
--     Cumans, so the governor goes with it (2026-10-29 session) and 1212's own stopgap has a character to kill. It uses
--     the raw transfer: 1212's Transfer_Region_To_Faction makes the governor immortal. Both logs must show the same
--     set_region_abandoned (tracer v10) and queued kill by the next human turn start. kept_faction_region=true in the
--     note means no such last region existed, so probably no kill runs. The regions go before the queued kill lands, so
--     this is also the first look at a kill landing on a dying faction.
--   Turns 1-7, sim_click_recruit (Blocker 1), also in SP as a dry run: during their own turn, with an army's recruitment
--     list open, a player clicks the objectives button (top bar). That PC alone then simulates a click on the first unit
--     card, in turn SimulateClick and SimulateLClick. It tests whether a simulated click on a native button is sent as a
--     native synced command. If so, RecruitmentItemIssuedByPlayer shows in both logs ("sim_click_event" notes, also written
--     for a hand-made recruitment, the control) and the game stays in sync, and that event can carry a click to every PC.
--     Each note names the event's data and accessors, which show what such a channel could carry. It is not saved.
--   Turns 1-7, sim_click_build (Blocker 1), also in SP: with no unit card to click, the objectives click arms this, because
--     it closes the settlement panel. The next settlement panel opened then runs it, once. That PC clicks the first
--     affordable card in the hidden popup_upgrades, which already holds the settlement's upgrades, and 1.5 seconds later
--     clicks the same card in its slot, which cancels it. Runs take turns through SIM_BUILD_VARIANTS: on the third the
--     player hovers a building slot for 3 seconds. BuildingConstructionIssuedByPlayer must show in both logs with the same
--     residence_region, and the treasury must end unchanged. "sim_click_build" notes name each step.
--   Turn 8, u1_click_dilemma (Blocker 1), MP only: each player clicks the objectives button (top bar) once, during their
--     own turn: the clicking PC alone issues a dilemma to its own faction. Pick the SECOND option. The logs show whether
--     the dilemma shows only on the clicker's screen and whether its DilemmaChoiceMadeEvent reaches the other PC. Once per
--     player per game session (not saved), so a reload during turn 8 re-arms it. It comes last: it desynced on
--     2026-10-31 (DSYNC-8), and the turns after a desync cannot be read.
--
-- Scenarios only use AI factions (human ones are skipped) except kpol2_regions, which needs a human Lesser Poland, and
-- annex1_*, which give the humans vassals. Rules: do not play England (1212's England story reacts to the turn-8
-- dilemma); one player plays Lesser Poland.
--
-- Safety: everything only runs in a campaign that had this pack from its first turn (saved flag set on
-- turn 1). Added to an existing campaign by mistake, the pack does nothing.

MK1212_TESTTRIGGER_DONE = {}; -- scenario name -> true once run (saved)
MK1212_TESTTRIGGER_ACTIVE = false; -- true once this campaign had the pack on turn 1 (saved)
MK1212_TESTTRIGGER_ANNEX_PAIRS = ""; -- "master:vassal," forced by annex1_vassal, for annex1_record (saved)

local U1_CLICK_TURN = 8;
local U1_CLICK_COMPONENT = "button_missions";
local U1_DILEMMA = "mk_dilemma_story_england_war_with_france"; -- its choices only show text or apply a dummy payload
local u1_clicked = false; -- per PC on purpose: the probe tests a click on one machine

local SIM_CLICK_CALLS = { "SimulateClick", "SimulateLClick" };
local sim_clicks = 0; -- per PC on purpose, like u1_clicked
local sim_build; -- the scripted build in progress on this PC: { card_id, popup_shown }
local sim_build_runs = 0; -- per PC on purpose, not saved
local sim_build_armed = false; -- per PC on purpose, not saved
local SIM_BUILD_MAX_SLOTS = 10; -- by name, as mk1212_slots.lua: a walk of the panel found none in game
local SIM_BUILD_TREE_DEPTH = 5;
local SIM_BUILD_TREE_LENGTH = 3000;
local SIM_BUILD_START_TRIGGER = "MK1212_TT_Sim_Build_Start";
local SIM_BUILD_CANCEL_TRIGGER = "MK1212_TT_Sim_Build_Cancel";
local SIM_BUILD_START_SECONDS = 0.3; -- for the panel to fill in
-- A plain click on a hidden or shown card was ignored in game (2026-10-31), and a real click comes with the card hovered
-- and a slot hovered before it. The third way leaves 3 seconds for the player to hover a slot, which shows whether the hover
-- is what is missing.
local SIM_BUILD_VARIANTS = {
	{ hover = true, click = "SimulateClick" },
	{ hover = true, show = true, click = "SimulateLClick" },
	{ wait = 3, click = "SimulateClick" }
};
local SIM_BUILD_CANCEL_SECONDS = 1.5; -- for the card to reach the slot
-- Native player actions, from empire.retail.dll: is each sent to every PC, and what data does it carry?
local SIM_CLICK_EVENTS = {
	"RecruitmentItemIssuedByPlayer", "BuildingConstructionIssuedByPlayer", "ResearchStarted", "GovernorshipTaxRateChanged"
};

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

-- False for a key that is not in the world too: 1212's vassal lists can hold one, and its null interface has no is_human.
local function is_human_key(key)
	local faction = cm:model():world():faction_by_key(key);
	return not faction:is_null_interface() and faction:is_human();
end

-- An alive AI faction from the list (in list order), not excluded.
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
	local target = pick_faction(TRANSFER_TARGETS, { [owner:name()] = true });

	if not target then
		note("com6_transfer", "skipped", "no_target");
		return;
	end

	note("com6_transfer", "region=" .. region:name(), "governor_cqi=" .. tostring(region:governor():command_queue_index()),
		"from=" .. owner:name(), "to=" .. target:name());
	Transfer_Region_To_Faction(region:name(), target:name());
end

local context_faction_name; -- the faction whose turn start is running the scenarios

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

-- ANNEX-1: each human, in faction-list order (the same on every machine), gets its own AI vassal.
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

-- ANNEX-1: 1212's tracking does not record a forced vassal by itself (vassal_tracking note, 2026-10-30): record it as
-- 1212's Buffer States does (mechanics_buffer_states.lua:123-127). Its FactionVassalized starts the 20-turn annex
-- delay, which annex1_ready ends.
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

-- ANNEX-1: after annex1_record (which starts the 20-turn delay), each
-- human's first AI vassal that 1212's tracking recorded is made ready to annex.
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

-- An AI faction's last region, if it has a governor: he leaves with the region. Not a vassal of a human, or the
-- annexation may lose its vassal.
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

-- when: whose turn start runs the scenario (the first one in that turn that matches). Default: a human's.
-- or_later: also runs on a later turn if its own turn's moment did not come.
local SCENARIOS = {
	{ turn = 2, name = "kpol2_regions", run = Scenario_KPOL2_Regions },
	{ turn = 3, name = "com6_transfer", run = Scenario_COM6_Transfer },
	{ turn = 3, name = "annex1_vassal", run = Scenario_Annex1_Vassal },
	{ turn = 3, name = "annex1_record", run = Scenario_Annex1_Record, when = Is_Annex_Record_Turn, or_later = true },
	{ turn = 4, name = "annex1_ready", run = Scenario_Annex1_Ready },
	{ turn = 6, name = "stop1_separatist_region", run = Scenario_Stop1_Separatist_Region },
};

-- 1212 saves this schedule itself, so it moves once, on turn 1.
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

	-- This listener runs before 1212's, which are added later.
	Run_Scenarios(context:faction());
end

-- The first unit card in the open recruitment list, or nil and the reason.
local function find_recruit_card()
	local list_address = cm:ui_root():Find("recuitment_list");

	if not list_address then
		return nil, "no_recruitment_list";
	end

	local list_uic = UIComponent(list_address);

	if not list_uic:Visible() then
		return nil, "recruitment_list_closed";
	end

	local list_box_uic = UIComponent(list_uic:Find("list_box"));

	for i = 0, list_box_uic:ChildCount() - 1 do
		local card_uic = UIComponent(list_box_uic:Find(i));

		if string.find(card_uic:Id(), "_recruitable") and card_uic:CurrentState() ~= "inactive" then
			return card_uic;
		end
	end

	return nil, "no_unit_card";
end

-- The visible slots, or all of them if none reports as visible.
local function visible_slots()
	local slots, shown = {}, {};
	local panel_address = cm:ui_root():Find("main_settlement_panel");

	if panel_address then
		local panel_uic = UIComponent(panel_address);

		for i = 1, SIM_BUILD_MAX_SLOTS do
			local slot_address = panel_uic:Find("building_slot_" .. i);

			if slot_address then
				table.insert(slots, UIComponent(slot_address));
			end
		end
	end

	for i = 1, #slots do
		if slots[i]:Visible() then
			table.insert(shown, slots[i]);
		end
	end

	if #shown > 0 then
		return shown;
	end

	return slots;
end

-- "id:visible(children)", so the log shows the panel's real layout.
local function ui_tree(uic, depth)
	local text = uic:Id() .. ":" .. tostring(uic:Visible());

	if depth >= SIM_BUILD_TREE_DEPTH or string.find(uic:Id(), "^building_slot_") or uic:ChildCount() == 0 then
		return text;
	end

	local children = {};

	for i = 0, uic:ChildCount() - 1 do
		table.insert(children, ui_tree(UIComponent(uic:Find(i)), depth + 1));
	end

	return text .. "(" .. table.concat(children, ",") .. ")";
end

local function Note_Settlement_Panel()
	local panel_address = cm:ui_root():Find("settlement_panel");

	if panel_address then
		note("sim_click_build", "ui=" .. string.sub(ui_tree(UIComponent(panel_address), 1), 1, SIM_BUILD_TREE_LENGTH));
	end
end

local function next_sim_build_variant()
	return sim_build_runs % #SIM_BUILD_VARIANTS + 1;
end

local function Note_Popup()
	local popup_address = cm:ui_root():Find("popup_upgrades");

	if not popup_address then
		note("sim_click_build", "popup", "visible=missing");
		return;
	end

	local popup_uic = UIComponent(popup_address);
	local ids = {};

	for i = 0, popup_uic:ChildCount() - 1 do
		local child_uic = UIComponent(popup_uic:Find(i));
		table.insert(ids, child_uic:Id() .. ":" .. tostring(child_uic:CurrentState()));
	end

	note("sim_click_build", "popup", "visible=" .. tostring(popup_uic:Visible()), "children=" .. #ids, table.concat(ids, "+"));
end

-- The first affordable card. The hidden popup keeps cards from an earlier hover, but a click on them is ignored, and only a
-- player's real hover makes one work (2026-10-31, notes/BLOCKER1.md). Simulated hovers do not open it.
local function find_upgrade_card()
	local popup_address = cm:ui_root():Find("popup_upgrades");

	if not popup_address then
		return nil;
	end

	local popup_uic = UIComponent(popup_address);

	for i = 0, popup_uic:ChildCount() - 1 do
		local card_uic = UIComponent(popup_uic:Find(i));
		local state = card_uic:CurrentState();

		if string.find(card_uic:Id(), "_bld_") and state ~= "inactive" and state ~= "greyed" then
			return card_uic, popup_uic;
		end
	end
end

local function Sim_Build_Click()
	local card_uic, popup_uic = find_upgrade_card();

	if not card_uic then
		note("sim_click_build", "skipped", "no_card");
		return;
	end

	local number = next_sim_build_variant();
	local variant = SIM_BUILD_VARIANTS[number];
	sim_build_runs = sim_build_runs + 1;
	sim_build = { card_id = card_uic:Id(), popup_shown = variant.show };
	note("sim_click_build", "built_by=" .. cm:get_local_faction(), "card=" .. sim_build.card_id, "state=" .. tostring(card_uic:CurrentState()), "variant=" .. number);

	if variant.show then
		popup_uic:SetVisible(true);
	end

	if variant.hover then
		card_uic:SimulateMouseOn();
	end

	card_uic[variant.click](card_uic);
	cm:add_time_trigger(SIM_BUILD_CANCEL_TRIGGER, SIM_BUILD_CANCEL_SECONDS);
end

-- The card's upgrade lands in a slot the popup does not name, so every slot is searched. The first card with that id is
-- taken: if another slot holds the same building, the log's slot can be wrong, so check for a build event too.
local function Sim_Build_Cancel()
	local slots = visible_slots();
	local card_id = sim_build.card_id;
	local popup_shown = sim_build.popup_shown;
	sim_build = nil;

	if popup_shown then
		UIComponent(cm:ui_root():Find("popup_upgrades")):SetVisible(false);
	end

	for i = 1, #slots do
		for j = 0, slots[i]:ChildCount() - 1 do
			local card_uic = UIComponent(slots[i]:Find(j));

			if card_uic:Id() == card_id then
				note("sim_click_build", "cancel", "slot=" .. slots[i]:Id(), "card=" .. card_id);
				card_uic:SimulateClick();
				return;
			end
		end
	end

	note("sim_click_build", "cancel", "skipped", "card_not_in_a_slot=" .. card_id);
end

local function Sim_Build_Start()
	local faction_name = cm:get_local_faction();

	Note_Settlement_Panel();

	if sim_build then
		note("sim_click_build", "skipped", "already_running");
	elseif cm:model():turn_number() >= U1_CLICK_TURN then
		note("sim_click_build", "skipped", "past_turn_7");
	elseif context_faction_name and context_faction_name ~= faction_name then
		note("sim_click_build", "skipped", "not_your_turn=" .. context_faction_name);
	elseif #visible_slots() == 0 then
		note("sim_click_build", "skipped", "no_building_slot");
	else
		Note_Popup();
		Sim_Build_Click();
	end
end

-- The objectives click closes the settlement panel, so it only arms this (session of 2026-10-31).
local function PanelOpenedCampaign_TestTrigger(context)
	if sim_build_armed and context.string == "settlement_panel" then
		sim_build_armed = false;
		cm:add_time_trigger(SIM_BUILD_START_TRIGGER, SIM_BUILD_VARIANTS[next_sim_build_variant()].wait or SIM_BUILD_START_SECONDS);
	end
end

local function TimeTrigger_TestTrigger(context)
	local step;

	if context.string == SIM_BUILD_START_TRIGGER then
		step = Sim_Build_Start;
	elseif context.string == SIM_BUILD_CANCEL_TRIGGER and sim_build then
		step = Sim_Build_Cancel;
	end

	if step then
		local ok, err = pcall(step);

		if not ok then
			sim_build = nil;
			note("sim_click_build", "error", tostring(err));
		end
	end
end

-- Blocker 1 probe: a simulated click on a native button, on one PC (see the header).
local function Sim_Click_Recruit()
	local faction_name = cm:get_local_faction();

	if context_faction_name and context_faction_name ~= faction_name then
		note("sim_click_recruit", "skipped", "not_your_turn=" .. context_faction_name);
		return;
	end

	local card_uic, reason = find_recruit_card();

	if not card_uic then
		note("sim_click_recruit", "skipped", reason);
		sim_build_armed = true;
		note("sim_click_build", "armed");
		return;
	end

	local call = SIM_CLICK_CALLS[sim_clicks % #SIM_CLICK_CALLS + 1];
	sim_clicks = sim_clicks + 1;
	note("sim_click_recruit", "clicked_by=" .. faction_name, "call=" .. call, "card=" .. card_uic:Id(), "state=" .. tostring(card_uic:CurrentState()));
	card_uic[call](card_uic);
end

local function context_read(context, method, read)
	local ok, value = pcall(function() return read(context[method](context)); end);

	if ok then
		return value;
	end
end

-- The accessor names the event's context offers, sorted: pairs order is per machine.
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

local function Sim_Click_Event(event, context)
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
	add("region", context_read(context, "region", function(region) return region:name(); end));
	add("unit", context_read(context, "unit", function(unit) return unit:unit_key(); end));
	add("building", context_read(context, "building", function(building) return building:name(); end));
	add("residence_region", context_read(context, "garrison_residence", function(residence) return residence:region():name(); end));
	add("type", context_read(context, "type", function(value) return value; end));

	local ok, text = pcall(function() return context.string; end);

	if ok then
		add("string", text);
	end

	local listed, methods = pcall(context_methods, context);
	note("sim_click_event", "event=" .. event, table.concat(parts, ";"), "methods=" .. tostring(methods));
end

-- Where a building card sits in the UI, so a script can find it: read only.
local function Note_Building_Click(context)
	local uic = UIComponent(context.component);
	local path = uic:Id();
	local state = uic:CurrentState();

	while uic:Id() ~= "root" do
		uic = UIComponent(uic:Parent());
		path = uic:Id() .. " > " .. path;
	end

	note("building_click", "path=" .. path, "state=" .. tostring(state));
end

local function ComponentLClickUp_TestTrigger(context)
	if MK1212_TESTTRIGGER_ACTIVE and string.find(context.string, "_bld_") then
		local ok, err = pcall(Note_Building_Click, context);

		if not ok then
			note("building_click", "error", tostring(err));
		end

		return;
	end

	if MK1212_TESTTRIGGER_ACTIVE and context.string == U1_CLICK_COMPONENT and cm:model():turn_number() < U1_CLICK_TURN then
		local ok, err = pcall(Sim_Click_Recruit);

		if not ok then
			note("sim_click_recruit", "error", tostring(err));
		end

		return;
	end

	-- Blocker 1 probe: deliberately changes state from a click on one PC (see the header).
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
	"PanelOpenedCampaign_MK1212_TestTrigger",
	"PanelOpenedCampaign",
	true,
	function(context) PanelOpenedCampaign_TestTrigger(context) end,
	true
);

cm:add_listener(
	"TimeTrigger_MK1212_TestTrigger",
	"TimeTrigger",
	true,
	function(context) TimeTrigger_TestTrigger(context) end,
	true
);

for i = 1, #SIM_CLICK_EVENTS do
	local event = SIM_CLICK_EVENTS[i];

	cm:add_listener(
		event .. "_MK1212_TestTrigger",
		event,
		true,
		function(context) Sim_Click_Event(event, context) end,
		true
	);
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
