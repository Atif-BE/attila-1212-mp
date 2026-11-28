--------------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------
--
-- 	MEDIEVAL KINGDOMS 1212 - MECHANICS: POPE UI
-- 	By: DETrooper
--
--------------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------

CHARACTERS_ON_CRUSADE = {};
COLLEGE_OF_CARDINALS_PANEL_OPEN = false;
CRUSADER_RECRUITMENT_PANEL_CREATED = false;
CRUSADER_RECRUITMENT_PANEL_OPEN = false;
POPE_ELECTION_PANEL_OPEN = false;
CRUSADE_PANEL_OPEN = false; -- The crusade target panel (the Conclave panel's layout) is open.
CRUSADE_SELECTED_ROW = nil; -- Target row whose tick the player clicked last.
CRUSADE_PANEL_TARGETS = {}; -- The targets listed, in row order (Get_Crusade_Targets_Pope_College).
COLLEGE_HIDDEN_MODEL = {}; -- Portrait components hidden while the See is vacant -> whether each was visible before.
CONCLAVE_PANEL_RESULT = nil; -- Result shown in the Conclave panel (nil while it waits for the player's vote).
CONCLAVE_SELECTED_ROW = nil; -- Candidate row whose tick the player clicked last.
CONCLAVE_PANEL_MP_VOTE = false;
CONCLAVE_PANEL_PARTIES = {};
CONCLAVE_TEXTPANEL_EXTRA_HEIGHT = 20; -- Added to the Conclave panel's text box so three lines fit.
COLLEGE_SELECTED_CARDINAL = nil; -- Cardinal id selected in the College panel.
COLLEGE_ROW_RANK_TEXT = {}; -- Cardinal id -> the rank line of his row in the College panel, without the selection mark.
COLLEGE_POPE_SELECTION = "pope"; -- COLLEGE_SELECTED_CARDINAL when the Pope is selected (his portrait was clicked).
-- The parts of the Pope's portrait in the College panel (the 3D model and its frame, background, floor and title plaque).
COLLEGE_POPE_COMPONENTS = {["3D_window"] = true, ["fe_flag_background"] = true, ["portrait_frame"] = true, ["mon"] = true, ["fe_floor"] = true,
	["minspec_model_image"] = true, ["full_body"] = true, ["title_plaque_pope"] = true, ["tx_pope"] = true, ["college_row_pope"] = true};
-- The Pope on his throne (3D model, and the picture shown instead on low settings): hidden while the See is vacant.
COLLEGE_POPE_MODEL_COMPONENTS = {"3D_window", "minspec_model_image"};
-- What the crusade target rows say for each cause (CRUSADE_TARGET_RELIGIONS); Catholic targets are excommunicated.
CRUSADE_CAUSE_TEXT = {["att_rel_semitic_paganism"] = "Infidel", ["mk_rel_shia_islam"] = "Infidel", ["mk_rel_ibadi_islam"] = "Infidel",
	["att_rel_pag_slavic"] = "Pagan", ["mk_rel_chr_cathar"] = "Heretic", ["att_rel_other"] = "Heretic", ["att_rel_chr_catholic"] = "Excommunicated"};
-- The status line sits on the dark stone under the parchment, where the template's dark red text can't be read: this colour markup (as used in
-- the frontend scripts) makes it light. Set to "" for the template's own colour.
COLLEGE_STATUS_COLOUR = "255:255:242:150";
-- Centred on the OK button the status line sat high on that stone; this many pixels lower it sits in the middle of it.
COLLEGE_STATUS_DROP = 8;
-- The action buttons stand in a row centred under the Pope's portrait, halfway between its frame and the panel's bottom edge. Measured on
-- A 1920x1080 screenshot of the panel (11 Nov 2026): the frame's centre is 768 pixels from the panel's left edge, its bottom 825
-- pixels below the panel's top and the panel's bottom edge 896; the 60-pixel button sockets centred in that gap have their tops at 830.
COLLEGE_ACTIONS_CENTRE_X = 768;
COLLEGE_ACTIONS_TOP = 830;
COLLEGE_ACTIONS_GAP = 12;
-- The places in that row, in order, each with the buttons that share it: a coloured button and its grey copy (shown while the action can't be
-- taken; its tooltip and a click say why), the cardinal's and the Pope's pictures for gifts and pressure, and Force Him Out with Call a Crusade
-- (one needs a cardinal selected, the other the Pope). A place with nothing shown is left out and the rest close up.
COLLEGE_ACTION_SLOTS = {
	{{"button_cardinal_gifts", "UI/new/button_small_bribes"}, {"button_cardinal_gifts_off", "UI/new/button_small_bribes_off"},
		{"button_pope_gifts", "UI/new/button_small_bribes_pope"}, {"button_pope_gifts_off", "UI/new/button_small_bribes_pope_off"}},
	{{"button_cardinal_pressure", "UI/new/button_small_threat"}, {"button_cardinal_pressure_off", "UI/new/button_small_threat_off"},
		{"button_pope_pressure", "UI/new/button_small_threat_pope"}, {"button_pope_pressure_off", "UI/new/button_small_threat_pope_off"}},
	{{"button_cardinal_unseat", "UI/new/button_small_unseat"}, {"button_cardinal_unseat_off", "UI/new/button_small_unseat_off"},
		{"button_cardinal_crusade", "UI/new/button_small_crusade"}, {"button_cardinal_crusade_off", "UI/new/button_small_crusade_off"}},
	{{"button_cardinal_assassinate", "UI/new/button_small_dagger"}, {"button_cardinal_assassinate_off", "UI/new/button_small_dagger_off"}},
};

-- Where the labels and values of a cardinal row go (x from the row's left edge, width; nil = keep). The template was laid out for "Faction:" and
-- "Level:" with the values 60 and 44 to the right of the labels at 78 and 340, so "Supports:" and "Nature:" ran into their values. The values
-- move right and the Age/Nature column moves a little left so "Worldly" still ends inside the row's frame. Labels first: each value is a child
-- of its label and moves with it.
COLLEGE_ROW_FIELDS = {
	{"tx_cardinal_age", 328}, {"tx_cardinal_level", 328},
	{"dy_cardinal_name", 152, 172}, {"dy_cardinal_faction", 152, 172},
	{"dy_cardinal_age", 388}, {"dy_cardinal_level", 388, 120},
	{"dy_cardinal_rank"}, {"tx_cardinal_name"}, {"tx_cardinal_faction"}
};
-- The game doesn't clip a text to its box, so a long name or realm ran on into the Age and Nature labels ("Ugolino dei Conti di Segni"). A value
-- longer than COLLEGE_ROW_VALUE_MAX_CHARS is cut to COLLEGE_ROW_VALUE_CUT characters, at the end of a word if one ends within 5 characters of
-- that, and ends in "...". Measured on a 1920x1080 screenshot (11 Nov 2026): names draw 6.9 to 8.4 pixels a character, and the box has
-- 170 pixels before the labels.
COLLEGE_ROW_VALUE_MAX_CHARS = 20;
COLLEGE_ROW_VALUE_CUT = 17;

-- The conclave text box fits three lines (about 230 characters). The College panel's status line must end before the OK button: about 60
-- characters with the longest name (Ottaviano dei Conti di Segni).
COLLEGE_UI_TEXT = {
	["approach_already"] = "He already supports us.",
	["approach_curia_man"] = "He is the Curia's own man and cannot be won over.",
	["approach_envoy"] = "Our envoy can approach no more cardinals this turn.",
	["approach_pressure_used"] = "We have already put pressure on a cardinal this turn.",
	["approach_excommunicated"] = "No cardinal will deal with a realm outside the Church.",
	["approach_gold"] = "We cannot afford the gifts.",
	["approach_hostile"] = "He resisted our pressure and will never support us.",
	["approach_leverage"] = "No leverage: we must hold his home or have an army there.",
	["approach_none"] = "Click a cardinal in the list first.",
	["approach_priest"] = "He serves his own realm: he can only be forced out.",
	["approach_loyal"] = "He keeps faith with his realm: a year between approaches.",
	["approach_recent"] = "He was approached less than a year ago.",
	["button_tooltip"] = "College of Cardinals||See the cardinals, the realms they support and who could be the next Pope. Select a cardinal to try to win his support or force him out of the College, or the Pope himself to bribe or threaten him.",
	["button_tooltip_backing"] = "\n\nThe Pope supports our cause.",
	["button_tooltip_ours"] = "\n\nOur cardinals: %d. Their pensions cost %d gold a turn.",
	["button_tooltip_vacant"] = "\n\nThe Apostolic See is vacant: the College has not yet agreed on a Pope.",
	["coerced"] = " (coerced)",
	["crusade_active"] = "A crusade is already under way.",
	["crusade_army_favour"] = "Papal favour +%d when an army first takes the cross.",
	["crusade_confirm_tooltip"] = "Ask the Pope to preach the crusade against the ticked target.",
	["crusade_decline_tooltip"] = "Close without asking for a crusade.",
	["crusade_label_cause"] = "Cause:",
	["crusade_label_city"] = "City:",
	["crusade_label_regions"] = "Regions:",
	["crusade_no_targets"] = "No infidel or excommunicated realm to crusade against.",
	["crusade_none_left"] = "Christendom will take the cross no more.",
	["crusade_not_backed"] = "Only a Pope who backs our cause will call a crusade for us.",
	["crusade_requested"] = "This Pope has already called a crusade for us.",
	["mp_dropped"] = "Things changed before our envoy arrived.",
	["mp_no_path"] = "In MP this needs TWASE on every player's game.",
	["mp_not_our_turn"] = "We can only deal with Rome in our own turn.",
	["mp_sent"] = "Our envoy sets out for Rome...",
	["crusade_scripted"] = "The Pope is preparing the next crusade himself.",
	["crusade_wait"] = "Too soon after the last crusade: wait %d more turns.",
	["crusade_targets"] = "Targets",
	["crusade_text"] = "His Holiness will preach a crusade at our request against one of these enemies of the Church, aimed at the city named. Tick the target and confirm. He will do this once while he reigns.",
	["crusade_tick_tooltip"] = "Tick to choose this target, then confirm.",
	["crusade_title"] = "Call a Crusade",
	["crusade_tooltip"] = "Call a Crusade||Ask the Pope who supports our cause to preach a crusade against an infidel or a heretic who holds one of Christendom's great cities, or against any ruler he has excommunicated (aimed at the ruler's great city or, with none, the capital). He will do this once while he reigns, never before the Fifth Crusade has run its course, and not until three years after the last crusade ended.",
	["candidates"] = "Candidates",
	["assassinate_excommunication"] = ", and there is a %d%% chance he excommunicates us",
	["assassinate_failure"] = "we lose %d papal favour and every Catholic realm thinks less of us (-%d relations for %d years)",
	["assassinate_mild"] = ". Our power softens the blow",
	["assassinate_not_catholic"] = "Only a Catholic realm can reach the Pope's household.",
	["assassinate_ours"] = "The Pope supports our cause.",
	["assassinate_tooltip"] = "Assassinate the Pope||Send assassins after Pope %s. Chance: %d%% (%d%% for each region we hold: %d; %d%% for each of our assassins of level %d-%d: %d; %d%% for each of level %d or more: %d; %d%% for each of our spies of level %d-%d: %d; %d%% for each of level %d or more: %d; at most %d%%). If they succeed he dies and nobody suspects us: the See falls vacant and the College gathers to elect his successor. If they fail, %s. We can try this once with each Pope.",
	["cardinals"] = "Cardinals",
	["confirm_tooltip"] = "Cast our votes for the ticked candidate. If another realm's candidate we vote for is elected, he and his realm will remember it.",
	["curia"] = "Roman Curia",
	["decline_tooltip"] = "Let the cardinals who support us vote for our own candidate, or for the Curia's if we have none.",
	["elected_suffix"] = " - Elected Pope",
	["excommunicated"] = " (excommunicated)",
	["gifts_scandal"] = " A pious or stern cardinal who refuses may denounce us to the Pope: -1 papal favour.",
	["realm_hold"] = "\n\n%s holds %d regions, which makes its cardinals harder to win away: -%d%%.",
	["gifts_tooltip"] = "Offer Gifts||Offer %s gifts worth %d gold to win his support. Chance: %d%%. The gold is only spent if he accepts, and he will expect a pension of %d gold a turn.%s\n\nEvery cardinal we already have makes the next dearer and, once the Curia is down to a third of the College, less likely. Our envoy can approach one cardinal a turn, or two once we reach Imperium 5.",
	["gifts_tooltip_none"] = "Offer Gifts||Offer a cardinal gifts to win his support. The gold is only spent if he accepts.\n\nSelect the Pope (click his portrait) to try to bribe him instead.",
	["gathering_hint"] = "See vacant: first ballot next turn. Ours: %d cardinals.",
	["habemus_papam"] = "Habemus Papam",
	["label_nature"] = "Nature:",
	["label_supports"] = "Supports:",
	["nature_pious"] = "Pious",
	["nature_stern"] = "Stern",
	["nature_timid"] = "Timid",
	["nature_worldly"] = "Worldly",
	["outcome_assassinate_excommunicated"] = "Our assassins failed, and we are excommunicated.",
	["outcome_assassinate_failed"] = "Our assassins failed. Pope %s knows who sent them.",
	["outcome_assassinate_won"] = "Pope %s is dead. The See is vacant.",
	["outcome_gifts_refused"] = "%s refuses our gifts.",
	["outcome_gifts_scandal"] = "%s refuses and denounces us.",
	["outcome_gifts_won"] = "%s accepts and now supports us.",
	["outcome_pressure_refused"] = "%s resists and turns against us.",
	["outcome_pressure_won"] = "%s bends and now supports us.",
	["outcome_unseat_refused"] = "%s resists and turns against us.",
	["outcome_unseat_won"] = "%s gives up his seat.",
	["outcome_pope_gifts_refused"] = "Pope %s refuses our gold and rebukes us.",
	["outcome_pope_gifts_won"] = "Pope %s accepts our gold and our cause.",
	["outcome_pope_pressure_excommunicated"] = "Pope %s defies us and excommunicates us.",
	["outcome_pope_pressure_refused"] = "Pope %s defies our threats.",
	["outcome_pope_pressure_won"] = "Pope %s yields to our threats.",
	["pope_gifts_tooltip"] = "Bribe the Pope||Offer Pope %s %d gold for his support. Chance: %d%%. The gold is only paid if he accepts; if he refuses we lose %d papal favour. We can try this once with each Pope.\n\nIf he accepts he supports our cause for the rest of his reign, as if our cardinal had been elected.",
	["pope_header"] = "The Pope",
	["pope_ours"] = "The Pope already supports our cause.",
	["pope_rank"] = "Pope",
	["pope_pressure_tooltip"] = "Threaten the Pope||Threaten Pope %s with the might of our %d regions to gain his support. Chance: %d%% (%d%% for each region we hold, at most %d%%). If he defies us, there is a %d%% chance he excommunicates us. We can try this once with each Pope.\n\nIf he yields he supports our cause for the rest of his reign, as if our cardinal had been elected.",
	["pope_selected"] = "Selected: Pope %s",
	["pope_tried"] = "We have already tried this with this Pope.",
	["pope_vacant"] = "There is no Pope while the See is vacant.",
	["pressure_tooltip"] = "Apply Pressure||Lean on %s through his home, %s, to win his support. Chance: %d%%. Costs 1 papal favour, or 2 if he resists, and a cardinal who resists will never support us. A coerced cardinal may still vote with the Curia, expects a pension of %d gold a turn, and goes back to the Curia within 5 to 10 years.\n\nHolding his home or having an army there adds 40%% to the chance. We can put pressure on one cardinal a turn, apart from our envoy's approaches.",
	["pressure_tooltip_none"] = "Apply Pressure||Lean on a cardinal through his home region, which we must hold or have an army in, to win his support. Costs papal favour.\n\nSelect the Pope (click his portrait) to try to threaten him instead.",
	["rank_rome"] = "Curia's Candidate",
	["result_line"] = "%s (%s): %d votes",
	["result_line_one"] = "%s (%s): 1 vote",
	["result_deserted"] = " %d of ours voted with the Curia.",
	["result_locked_in"] = " After three years the most votes decided.",
	["result_tied"] = "After three years the votes are tied, so no candidate is elected. The Apostolic See stays vacant, and the College will vote again next turn.",
	["result_no_votes"] = " No cardinal supported us in this election.",
	["result_ours"] = " He supports our cause.",
	["result_backed"] = " Our votes helped elect him.",
	["result_outsider"] = "%s, who supports %s, is elected with %d votes and will reign as Pope %s.",
	["result_rome"] = "%s, the Curia's candidate, is elected and will reign as Pope %s.",
	["result_vacant"] = "No candidate won two-thirds of the votes (%d of %d). The Apostolic See stays vacant, and the College will vote again next turn.",
	["results"] = "Results",
	["select_hint"] = "Click a cardinal, or the Pope, to win his support.",
	["select_hint_ours"] = "Our cardinals: %d (pensions %d a turn). Click to approach.",
	["selected"] = "Selected: %s, %s",
	["select_pope_first"] = "Select the Pope (click his portrait) first.",
	["selected_suffix"] = " - Selected",
	["sede_vacante"] = "Sede Vacante",
	["unavailable"] = "%s||%s",
	["unseat_priest"] = " He still serves his realm, which can never raise him to the College again.",
	["unseat_tooltip"] = "Force Him Out||Press %s to give up his seat in the College. Chance: %d%% (at most %d%%). Costs 1 papal favour, or 2 if he resists, and a cardinal who resists will never yield to us.%s\n\nA freed seat goes to a new man the Pope names or to a realm's priest of level 3 or more, ours among them.",
	["vote_text"] = "Pope %s has died, and the Apostolic See stands vacant. The College of Cardinals gathers to elect his successor. %d of the %d cardinals support us; %d votes elect.",
	["vote_pledged"] = " %d more are paid to vote for our candidate.",
	["vote_text_again"] = "The College has not yet agreed on a successor to Pope %s, and votes again. %d of the %d cardinals support us; %d votes elect.",
	["vote_tooltip"] = "Tick to choose this candidate, then confirm. Three men stand: the Curia's and those of the two realms with the most cardinals; the cardinals of the others vote for one of the three. If fewer realms have cardinals, senior men of the Curia stand in their place. Two-thirds of the votes elect a Pope; without them the See stays vacant and the College votes again next turn. After three years the most votes decide. If first place is tied, the See stays vacant and voting continues next turn."
};

function Add_Pope_UI_Listeners()
	cm:add_listener(
		"CharacterSelected_Pope_UI",
		"CharacterSelected",
		true,
		function(context) CharacterSelected_Pope_UI(context) end,
		true
	);
	cm:add_listener(
		"FactionReligionConverted_Pope",
		"FactionReligionConverted",
		true,
		function(context) FactionReligionConverted_Pope_UI(context) end,
		true
	);
	cm:add_listener(
		"OnComponentMouseOn_Pope_UI",
		"ComponentMouseOn",
		true,
		function(context) OnComponentMouseOn_Pope_UI(context) end,
		true
	);
	cm:add_listener(
		"OnComponentLClickUp_Pope_UI",
		"ComponentLClickUp",
		true,
		function(context) OnComponentLClickUp_Pope_UI(context) end,
		true
	);
	cm:add_listener(
		"OnPanelOpenedCampaign_Pope_UI",
		"PanelOpenedCampaign",
		true,
		function(context) OnPanelOpenedCampaign_Pope_UI(context) end,
		true
	);
	cm:add_listener(
		"OnPanelClosedCampaign_Pope_UI",
		"PanelClosedCampaign",
		true,
		function(context) OnPanelClosedCampaign_Pope_UI(context) end,
		true
	);
	cm:add_listener(
		"TimeTrigger_Pope_UI",
		"TimeTrigger",
		true,
		function(context) TimeTrigger_Pope_UI(context) end,
		true
	);
	cm:add_listener(
		"UnitDisbanded_Pope_UI",
		"UnitDisbanded",
		true,
		function(context) UnitDisbanded_Pope_UI(context) end,
		true
	);

	Add_Spy_Papal_UI_Listeners();
	Create_College_Panel_Pope_UI();
	CreateCrusaderRecruitmentPanel();

	-- A conclave was waiting for the player's vote when the game was saved.
	if CONCLAVE_PENDING_NAME ~= "" then
		Open_Conclave_Panel_Pope_UI(nil);
	end

	if CRUSADE_ACTIVE == true then
		PopulateCrusaderRecruitmentPanel();
	end
end

function Add_Pope_UI_MP_Listeners()
	cm:add_listener(
		"CharacterSelected_Pope_UI_MP",
		"CharacterSelected",
		true,
		function(context) CharacterSelected_Pope_UI_MP(context:character()) end,
		true
	);
	cm:add_listener(
		"OnComponentMouseOn_Pope_UI_MP",
		"ComponentMouseOn",
		function(context) return context.string == "button_join_crusade" or context.string == "button_pope" or CRUSADER_RECRUITMENT_PANEL_OPEN == true
			or COLLEGE_OF_CARDINALS_PANEL_OPEN == true or CRUSADE_PANEL_OPEN == true or POPE_ELECTION_PANEL_OPEN == true end,
		function(context) OnComponentMouseOn_Pope_UI(context) end,
		true
	);
	cm:add_listener(
		"FactionTurnStart_Pope_UI_MP",
		"FactionTurnStart",
		function(context) return context:faction():name() == cm:get_local_faction() end,
		function(context) Conclave_Turn_Start_Pope_UI_MP() end,
		true
	);
	cm:add_listener(
		"FactionTurnEnd_Pope_UI_MP",
		"FactionTurnEnd",
		function(context) return context:faction():name() == cm:get_local_faction() and CONCLAVE_PANEL_MP_VOTE == true end,
		function(context) Remove_Conclave_Panel_Pope_UI() end,
		true
	);
	cm:add_listener(
		"OnComponentLClickUp_Pope_UI_MP",
		"ComponentLClickUp",
		true,
		function(context) OnComponentLClickUp_Pope_UI_MP(context) end,
		true
	);
	cm:add_listener(
		"OnPanelClosedCampaign_Pope_UI_MP",
		"PanelClosedCampaign",
		true,
		function(context) OnPanelClosedCampaign_Pope_UI(context) end,
		true
	);
	cm:add_listener(
		"TimeTrigger_Pope_UI_MP",
		"TimeTrigger",
		true,
		function(context) TimeTrigger_Pope_UI_MP(context) end,
		true
	);
	cm:add_listener(
		"OnPanelOpenedCampaign_Pope_UI_MP",
		"PanelOpenedCampaign",
		true,
		function(context)
			if context.string ~= "events" then
				CloseCollegeOfCardinalsPanel(false);
			end

			CloseCrusaderRecruitmentPanel(false);
		end,
		true
	);
	cm:add_listener(
		"UnitDisbanded_Pope_UI_MP",
		"UnitDisbanded",
		true,
		function(context) UnitDisbanded_Pope_UI(context) end,
		true
	);

	Create_College_Panel_Pope_UI();
	CreateCrusaderRecruitmentPanel();
end

function OnComponentLClickUp_College_Pope_UI_MP(context)
	if CRUSADE_PANEL_OPEN == true and OnComponentLClickUp_Crusade_Pope_UI(context) then
		return true;
	end

	if COLLEGE_OF_CARDINALS_PANEL_OPEN == true and OnComponentLClickUp_College_Pope_UI(context) then
		return true;
	end

	if context.string == "button_pope" then
		if COLLEGE_OF_CARDINALS_PANEL_OPEN == false then
			OpenCollegeOfCardinalsPanel();
		else
			CloseCollegeOfCardinalsPanel(true);
		end

		return true;
	elseif COLLEGE_OF_CARDINALS_PANEL_OPEN == true and (context.string == "button_ok" or context.string == "root") then
		CloseCollegeOfCardinalsPanel(false);
		return context.string == "button_ok";
	end

	return false;
end

function College_MP_Reason_Pope_UI()
	if FACTION_TURN ~= cm:get_local_faction() then
		return COLLEGE_UI_TEXT["mp_not_our_turn"];
	elseif not MP_Send_Available() then
		return COLLEGE_UI_TEXT["mp_no_path"];
	end

	return nil;
end

function College_Send_Pope_UI(action, data)
	local reason = College_MP_Reason_Pope_UI();

	if not reason and not MP_Send(action, data) then
		reason = COLLEGE_UI_TEXT["mp_no_path"];
	end

	Update_College_Actions_Pope_UI(reason or COLLEGE_UI_TEXT["mp_sent"]);
	return reason == nil;
end

function College_MP_Result_Pope_UI(action, data, outcome, name)
	if COLLEGE_OF_CARDINALS_PANEL_OPEN ~= true then
		return;
	end

	local text = COLLEGE_UI_TEXT["mp_dropped"];

	if outcome and action == "approach" then
		local text_key = "outcome_"..data.kind.."_"..(outcome.success and "won" or "refused");

		if data.kind == "gifts" and not outcome.success and outcome.scandal then
			text_key = "outcome_gifts_scandal";
		elseif outcome.unseated and COLLEGE_SELECTED_CARDINAL == data.cardinal then
			COLLEGE_SELECTED_CARDINAL = nil;
		end

		text = string.format(COLLEGE_UI_TEXT[text_key], tostring(name));
	elseif outcome and action == "pope" then
		local text_key = "outcome_pope_"..data.kind.."_"..(outcome.success and "won" or "refused");

		if outcome.excommunicated then
			text_key = "outcome_pope_pressure_excommunicated";
		end

		text = string.format(COLLEGE_UI_TEXT[text_key], tostring(name));
	elseif outcome and action == "assassinate" then
		local text_key = "outcome_assassinate_"..(outcome.success and "won" or (outcome.excommunicated and "excommunicated" or "failed"));

		if COLLEGE_SELECTED_CARDINAL == COLLEGE_POPE_SELECTION and outcome.success then
			COLLEGE_SELECTED_CARDINAL = nil;
		end

		text = string.format(COLLEGE_UI_TEXT[text_key], tostring(name));
	elseif action == "crusade" then
		return;
	end

	Populate_College_Panel_Pope_UI(UIComponent(cm:ui_root():Find("college_of_cardinals_panel")));
	Update_College_Actions_Pope_UI(text);
end

function CharacterSelected_Pope_UI_MP(character)
	local root = cm:ui_root();
	local button_crusaders_uic = UIComponent(root:Find("button_crusaders"));
	local button_join_crusade_uic = UIComponent(root:Find("button_join_crusade"));
	local faction_name = cm:get_local_faction();

	if CRUSADER_RECRUITMENT_PANEL_OPEN == true then
		CloseCrusaderRecruitmentPanel(false);
	end

	if not Crusade_Join_MP_Click_Path() or CRUSADE_ACTIVE ~= true or character:is_null_interface() or character:faction():name() ~= faction_name then
		button_crusaders_uic:SetVisible(false);
		button_join_crusade_uic:SetState("inactive");
		button_join_crusade_uic:SetVisible(false);
		return;
	end

	button_crusaders_uic:SetVisible(character:has_military_force() and HasValue(CHARACTERS_ON_CRUSADE, character:cqi())
		and character:faction():state_religion() == "att_rel_chr_catholic" and character:military_force():unit_list():num_items() > 1
		and character:has_region() and character:region():majority_religion() == "att_rel_chr_catholic");
	button_join_crusade_uic:SetState("inactive");

	if Crusade_Join_MP_Click_Allowed(faction_name, character) then
		button_join_crusade_uic:SetVisible(true);
		button_join_crusade_uic:SetState("active");
	else
		button_join_crusade_uic:SetVisible(HasValue(CHARACTERS_ON_CRUSADE, character:cqi()));
	end
end

function Can_Vote_Conclave_Pope_UI_MP()
	return PAPAL_FAVOUR_SYSTEM_ACTIVE == true and CONCLAVE_VACANCY_TURN > 0 and MP_Send_Available ~= nil and MP_Send_Available()
		and Count_Faction_Votes_Pope_College(cm:get_local_faction()) > 0;
end

function Conclave_Turn_Start_Pope_UI_MP()
	if Can_Vote_Conclave_Pope_UI_MP() then
		Open_Conclave_Panel_Pope_UI(nil);
	elseif CONCLAVE_PANEL_MP_VOTE == true then
		Remove_Conclave_Panel_Pope_UI();
	end
end

function OnComponentLClickUp_Pope_UI_MP(context)
	if POPE_ELECTION_PANEL_OPEN == true and OnComponentLClickUp_Conclave_Pope_UI(context) then
		return;
	end

	local ok, handled = pcall(OnComponentLClickUp_College_Pope_UI_MP, context);

	if not ok then
		Log_Conclave("UI ERROR (College panel click in MP on "..tostring(context.string).."): "..tostring(handled));
	elseif handled then
		return;
	end

	if not Crusade_Join_MP_Click_Path() then
		return;
	end

	if CRUSADER_RECRUITMENT_PANEL_OPEN == true then
		local found, unit_card_uic, unit_name = pcall(Get_Crusader_Card_Pope_UI, context.component);

		if found and unit_card_uic then
			if LAST_CHARACTER_SELECTED and not LAST_CHARACTER_SELECTED:is_null_interface() and LAST_CHARACTER_SELECTED:has_military_force() then
				local ok, err = pcall(Recruit_Crusader_Pope_UI, unit_card_uic, unit_name, context.string);

				if not ok then
					Log_Conclave("UI: ERROR recruiting crusaders: "..tostring(err));
				end
			end

			return;
		end
	end

	if context.string == "button_join_crusade" then
		if Crusade_Join_MP_Click_Allowed(cm:get_local_faction(), LAST_CHARACTER_SELECTED)
			and MP_Send("crusade_join", {character = tostring(LAST_CHARACTER_SELECTED:cqi()), crusade = tostring(CURRENT_CRUSADE)}) then
			UIComponent(context.component):SetState("inactive");
		end
	elseif context.string == "button_crusaders" then
		if CRUSADER_RECRUITMENT_PANEL_OPEN == false then
			PopulateCrusaderRecruitmentPanel();
			OpenCrusaderRecruitmentPanel();
		else
			CloseCrusaderRecruitmentPanel(true);
		end
	elseif CRUSADER_RECRUITMENT_PANEL_OPEN == true then
		if context.string == "button_minimise" or context.string == "button_recruitment" or context.string == "button_mercenaries" or context.string == "root" then
			CloseCrusaderRecruitmentPanel(false);
		end
	end
end

function TimeTrigger_Pope_UI_MP(context)
	if context.string == "Crusader_Recruit_MP_Refresh" then
		if CRUSADER_RECRUITMENT_PANEL_OPEN == true and LAST_CHARACTER_SELECTED and not LAST_CHARACTER_SELECTED:is_null_interface() then
			PopulateCrusaderRecruitmentPanel();
			RefreshCrusaderRecruitmentPanel(true, false);

			local tab_units_uic = Find_Path_Pope_UI(cm:ui_root(), {"layout", "bar_small_top", "tab_units"});

			if tab_units_uic:CurrentState() == "selected" then
				Click_Army_Row_Pope_UI();
				cm:add_time_trigger("Check_Army_Size", 0.0);
			else
				tab_units_uic:SimulateClick();
				cm:add_time_trigger("Hide_Units_Dropdown", 0.0);
			end
		end
	else
		TimeTrigger_Pope_UI(context);
	end
end

-- The crusader recruitment panel (ui/new/units_panel_crusades): made once, hidden, above the bottom bar; shown by the button_crusaders button.
function CreateCrusaderRecruitmentPanel()
	local root = cm:ui_root();
	local garbage = UIComponent(root:Find("garbage"));

	garbage:CreateComponent("crusader_units_panel", "ui/new/units_panel_crusades");

	local crusader_recruitment_docker_uic = Find_Path_Pope_UI(garbage, {"crusader_units_panel", "recruitment_docker_crusaders"});

	root:Adopt(crusader_recruitment_docker_uic:Address());
	garbage:DestroyChildren();

	local crusader_recruitment_clip_uic = UIComponent(crusader_recruitment_docker_uic:Find("recruitment_clip"));
	local crusader_recruitment_options_uic = UIComponent(crusader_recruitment_clip_uic:Find("recruitment_options"));
	local posX, posY = Find_Path_Pope_UI(root, {"layout", "hud_center_docker"}):Position();

	crusader_recruitment_docker_uic:SetMoveable(true);
	crusader_recruitment_docker_uic:MoveTo(posX, posY - 253);
	crusader_recruitment_docker_uic:SetMoveable(false);
	crusader_recruitment_docker_uic:SetVisible(false);
	crusader_recruitment_clip_uic:SetVisible(true);
	crusader_recruitment_options_uic:SetVisible(true);
	Set_Visible_Pope_UI(crusader_recruitment_options_uic, "button_confirm", false);
	Set_Text_Pope_UI(crusader_recruitment_options_uic, "tx_recruitment_options", UI_LOCALISATION["pope_crusader_recruitment"]);
	Set_Visible_Pope_UI(crusader_recruitment_options_uic, "tx_mercenariers_cost", false);

	CRUSADER_RECRUITMENT_PANEL_CREATED = true;
end

-- Selecting a character closes the crusader panel. During a crusade an army of ours (not an agent or a lone general) shows the join button,
-- active until it has joined; once it has, it can recruit crusaders (button_crusaders) in a Catholic region.
function CharacterSelected_Pope_UI(context)
	local character = context:character();
	local root = cm:ui_root();
	local button_crusaders_uic = UIComponent(root:Find("button_crusaders"));
	local button_join_crusade_uic = UIComponent(root:Find("button_join_crusade"));

	button_crusaders_uic:SetVisible(false);
	button_join_crusade_uic:SetState("inactive");
	button_join_crusade_uic:SetVisible(false);

	if CRUSADER_RECRUITMENT_PANEL_OPEN == true then
		CloseCrusaderRecruitmentPanel(false);
	end

	-- An excommunicated realm's army may join too: joining absolves it, as the join dilemma does. (The check that was meant to stop it never
	-- matched: HasValue only reads lists, and FACTION_EXCOMMUNICATED is keyed by faction.)
	if CRUSADE_ACTIVE == true and character:faction():name() == cm:get_local_faction() and character:faction():state_religion() == "att_rel_chr_catholic"
	and character:military_force():unit_list():num_items() > 1 then
		button_join_crusade_uic:SetVisible(true);

		if not HasValue(CHARACTERS_ON_CRUSADE, LAST_CHARACTER_SELECTED:cqi()) then
			button_join_crusade_uic:SetState("active");
		elseif LAST_CHARACTER_SELECTED:region():majority_religion() == "att_rel_chr_catholic" then
			button_crusaders_uic:SetVisible(true);
		end
	end
end

function FactionReligionConverted_Pope_UI(context)
	local faction = context:faction();

	if faction:is_human() then
		Pope_Button_Check();
	end
end

function OnComponentMouseOn_Pope_UI(context)
	if context.string == "button_pope" then
		UIComponent(context.component):SetTooltipText(Get_Pope_Button_Tooltip_Pope_UI());
	elseif COLLEGE_OF_CARDINALS_PANEL_OPEN == true and (context.string == "button_cardinal_crusade" or context.string == "button_cardinal_crusade_off") then
		UIComponent(context.component):SetTooltipText((Get_Pope_Action_Tooltip_Pope_UI("crusade")));
	elseif COLLEGE_OF_CARDINALS_PANEL_OPEN == true and (context.string == "button_cardinal_assassinate" or context.string == "button_cardinal_assassinate_off") then
		UIComponent(context.component):SetTooltipText((Get_Pope_Action_Tooltip_Pope_UI("assassinate")));
	elseif CRUSADE_PANEL_OPEN == true and string.find(context.string, "^button_crusade_") then
		UIComponent(context.component):SetTooltipText(COLLEGE_UI_TEXT["crusade_tick_tooltip"]);
	elseif CRUSADE_PANEL_OPEN == true and context.string == "button_accept" then
		UIComponent(context.component):SetTooltipText(COLLEGE_UI_TEXT["crusade_confirm_tooltip"]);
	elseif CRUSADE_PANEL_OPEN == true and context.string == "button_decline" then
		UIComponent(context.component):SetTooltipText(COLLEGE_UI_TEXT["crusade_decline_tooltip"]);
	elseif COLLEGE_OF_CARDINALS_PANEL_OPEN == true and Is_Approach_Button_Pope_UI(context.string, "gifts") then
		UIComponent(context.component):SetTooltipText(Get_College_Action_Tooltip_Pope_UI("gifts"));
	elseif COLLEGE_OF_CARDINALS_PANEL_OPEN == true and Is_Approach_Button_Pope_UI(context.string, "pressure") then
		UIComponent(context.component):SetTooltipText(Get_College_Action_Tooltip_Pope_UI("pressure"));
	elseif COLLEGE_OF_CARDINALS_PANEL_OPEN == true and (context.string == "button_cardinal_unseat" or context.string == "button_cardinal_unseat_off") then
		UIComponent(context.component):SetTooltipText(Get_College_Action_Tooltip_Pope_UI("unseat"));
	elseif POPE_ELECTION_PANEL_OPEN == true and string.find(context.string, "^button_vote_") then
		UIComponent(context.component):SetTooltipText(COLLEGE_UI_TEXT["vote_tooltip"]);
	elseif POPE_ELECTION_PANEL_OPEN == true and context.string == "button_decline" then
		UIComponent(context.component):SetTooltipText(COLLEGE_UI_TEXT["decline_tooltip"]);
	elseif POPE_ELECTION_PANEL_OPEN == true and context.string == "button_accept" and CONCLAVE_PANEL_RESULT == nil and (CONCLAVE_PENDING_NAME ~= "" or CONCLAVE_PANEL_MP_VOTE == true) then
		UIComponent(context.component):SetTooltipText(COLLEGE_UI_TEXT["confirm_tooltip"]);
	elseif context.string == "button_join_crusade" then
		local faction = cm:model():world():faction_by_key(cm:get_local_faction());
		local text = UI_LOCALISATION["pope_crusade_button"];

		if faction:at_war_with(cm:model():world():faction_by_key(CURRENT_CRUSADE_TARGET_OWNER)) == false then
			text = UI_LOCALISATION["pope_crusade_button_war"]; -- Joining means war with the target.
		end
		text = text.."\n\n"..string.format(COLLEGE_UI_TEXT["crusade_army_favour"], CRUSADE_ARMY_JOIN_FAVOUR_GAIN);

		UIComponent(context.component):SetTooltipText(text.."\n\n"..UI_LOCALISATION["pope_crusade_button_turns_pt1"]..tostring(Get_Crusade_Turns_Left_Pope_UI())..
			UI_LOCALISATION["pope_crusade_button_turns_pt2"]);
	elseif POSTBATTLE_DECISION_ENEMY_CATHOLIC == true then
		if context.string == "button_kill" then
			local root = cm:ui_root();
			local tooltip_captive_options_uic = UIComponent(root:Find("tooltip_captive_options"));
			local txt_description_uic = UIComponent(tooltip_captive_options_uic:Find("txt_description"));
			local txt_description_text = txt_description_uic:GetStateText();
			local faction_name = cm:get_local_faction();

			if FACTION_POPE_FAVOUR[faction_name] > 1 then
				txt_description_uic:SetStateText(txt_description_text..UI_LOCALISATION["pope_execution_tooltip"]);
				tooltip_captive_options_uic:Resize(278, 270);
			elseif FACTION_EXCOMMUNICATED[faction_name] ~= true then
				txt_description_uic:SetStateText(txt_description_text..UI_LOCALISATION["pope_execution_excommunication_tooltip"]);
				tooltip_captive_options_uic:Resize(278, 290);
			end
		elseif context.string == "option_button" then
			local option_button_uic = UIComponent(context.component);
			local option_button_parent_id = UIComponent(option_button_uic:Parent()):Id();
			local faction_name = cm:get_local_faction();

			if option_button_parent_id == "occupation_decision_loot" or option_button_parent_id == "occupation_decision_sack" then
				local tooltip_text = "";

				if option_button_parent_id == "occupation_decision_loot" then
					tooltip_text = subLootOccupy;
				else
					tooltip_text = subSack;
				end

				if FACTION_POPE_FAVOUR[faction_name] > 1 then
					option_button_uic:SetTooltipText(tooltip_text..UI_LOCALISATION["pope_sacking_tooltip"]);
				elseif FACTION_EXCOMMUNICATED[faction_name] == false then
					option_button_uic:SetTooltipText(tooltip_text..UI_LOCALISATION["pope_sacking_excommunication_tooltip"]);
				end
			end
		end
	elseif CRUSADER_RECRUITMENT_PANEL_OPEN == true then
		-- The game sends the hover for a component inside the card (Get_Crusader_Card_Pope_UI); the tooltip goes on that one.
		local found, unit_card_uic, unit_name = pcall(Get_Crusader_Card_Pope_UI, context.component);

		if found and unit_card_uic and (Crusade_Recruit_Units_Left(unit_name, cm:get_local_faction()) or 0) > 0 then
			UIComponent(context.component):SetTooltipText((UNIT_NAMES_LOCALISATION[unit_name] or UI_LOCALISATION["unknown_unit"])..UI_LOCALISATION["pope_crusader_recruitment_tooltip"]);
			UpdateUnitInformationPanel(unit_name);
			SetUnitInformationPanelVisible(true, false);
		end
	end
end

function OnComponentLClickUp_Pope_UI(context)
	-- A click on a crusader card, first: the branches below used to let an open missions panel (MISSION_PANEL_OPEN) take it.
	if CRUSADER_RECRUITMENT_PANEL_OPEN == true then
		local found, unit_card_uic, unit_name = pcall(Get_Crusader_Card_Pope_UI, context.component);

		if found and unit_card_uic then
			local ok, err = pcall(Recruit_Crusader_Pope_UI, unit_card_uic, unit_name, context.string);

			if not ok then
				Log_Conclave("UI: ERROR recruiting crusaders: "..tostring(err));
			end

			return;
		end
	end

	if CRUSADE_PANEL_OPEN == true then
		Log_Conclave("UI: click on "..tostring(context.string).." while the Crusade panel is open.");

		if OnComponentLClickUp_Crusade_Pope_UI(context) then
			return;
		end
	end

	if POPE_ELECTION_PANEL_OPEN == true then
		Log_Conclave("UI: click on "..tostring(context.string).." while the Conclave panel is open.");

		if OnComponentLClickUp_Conclave_Pope_UI(context) then
			return;
		end
	end

	if COLLEGE_OF_CARDINALS_PANEL_OPEN == true then
		Log_Conclave("UI: click on "..tostring(context.string).." while the College panel is open.");

		if OnComponentLClickUp_College_Pope_UI(context) then
			return;
		end
	end

	if context.string == "button_pope" then
		if COLLEGE_OF_CARDINALS_PANEL_OPEN == false then
			OpenCollegeOfCardinalsPanel();
		else
			CloseCollegeOfCardinalsPanel(true);
		end
	elseif context.string == "button_join_crusade" then
		local faction_name = LAST_CHARACTER_SELECTED:faction():name();
		local faction = LAST_CHARACTER_SELECTED:faction();
		local force = LAST_CHARACTER_SELECTED:cqi();
		-- A stale or invalid button event cannot pledge an army or claim favour. Already
		-- pledged armies cannot claim it again; a new army of a joined realm still can.
		if CRUSADE_ACTIVE ~= true or faction:state_religion() ~= "att_rel_chr_catholic"
			or faction_name == CURRENT_CRUSADE_TARGET_OWNER or HasValue(CHARACTERS_ON_CRUSADE, force) then
			return;
		end

		cm:apply_effect_bundle_to_characters_force(Get_Crusade_Army_Bundle_Pope_College(), force, 0, true);

		-- The realm's first army to join takes the realm onto the crusade (war, no peace, the mission and the joined message) and lifts an
		-- excommunication. Each new army pledge grants favour, even after the realm has joined (2026-11-12).
		if Join_Crusade_Crusades(faction_name, true) then
			if FACTION_EXCOMMUNICATED[faction_name] == true then
				Remove_Excommunication_Manual(faction_name);
				Update_Pope_Favour(faction);
			end
		end

		if LAST_CHARACTER_SELECTED:region():majority_religion() == "att_rel_chr_catholic" then
			local root = cm:ui_root();
			local button_crusaders_uic = UIComponent(root:Find("button_crusaders"));

			button_crusaders_uic:SetVisible(true);
		end

		UIComponent(context.component):SetState("inactive");
		table.insert(CHARACTERS_ON_CRUSADE, force);
		Add_Pope_Favour(faction_name, CRUSADE_ARMY_JOIN_FAVOUR_GAIN, "joined_crusade");
	elseif context.string == "button_crusaders" then
		if CRUSADER_RECRUITMENT_PANEL_OPEN == false then
			OpenCrusaderRecruitmentPanel();
		else
			CloseCrusaderRecruitmentPanel(true);
		end
	elseif COLLEGE_OF_CARDINALS_PANEL_OPEN == true then
		if context.string == "button_ok" or context.string == "root" then
			CloseCollegeOfCardinalsPanel(false);
		end
	elseif context.string == "button_missions" then
		cm:add_time_trigger("Crusade_Mission_UI_Check", 0.0);
	elseif MISSION_PANEL_OPEN == true then
		if context.string == "tab_missions" or (context.string ~= "root" and UIComponent(UIComponent(context.component):Parent()):Id() == "button_group") then
			cm:add_time_trigger("Crusade_Mission_UI_Check", 0.0);
		end
	elseif CRUSADER_RECRUITMENT_PANEL_OPEN == true then
		if context.string == "button_minimise" or context.string == "button_recruitment" or context.string == "button_mercenaries" or context.string == "root" then
			CloseCrusaderRecruitmentPanel(false);
		end
	end
end

-- A click on a crusader unit card: the unit joins the selected army (if it has fewer than 20 units) and takes one of the crusade's places for it.
-- The army's unit list doesn't show new units by itself, so it is refreshed.
-- The crusader card an event came from, and its unit (or nil). A card is the top component of a ui/new/unit_cards layout, named
-- <unit>_crusader by PopulateCrusaderRecruitmentPanel. The game sends clicks and hovers for a component inside it: the layout's own card
-- (named after an older unit key, mk_jer_...) or its icon. So the component and its parents are searched. (The old check looked for
-- "_crusader" in the clicked component's id and wanted the card "active", but the top component's only state is NewState: every
-- click on a crusader card was ignored.)
function Get_Crusader_Card_Pope_UI(component)
	if not component then
		return nil;
	end

	local uic = UIComponent(component);

	for depth = 1, 6 do
		local unit_name = string.match(tostring(uic:Id()), "^(.+)_crusader$");

		if unit_name and CURRENT_CRUSADE_RECRUITABLE_UNITS_CAPS[unit_name] ~= nil then
			return uic, unit_name;
		end

		local parent = uic:Parent();

		if not parent then
			return nil;
		end

		uic = UIComponent(parent);
	end

	return nil;
end

-- A click on a crusader card: the unit joins the selected army if it has places left and the army fewer than 20 units. Checked against the
-- script's own counts, not the card's look. clicked_id: the component the game sent the click for (logged).
function Recruit_Crusader_Pope_UI(unit_card_uic, unit_name, clicked_id)
	local force = LAST_CHARACTER_SELECTED:military_force();
	local size = force:unit_list():num_items();
	local left = Crusade_Recruit_Units_Left(unit_name, cm:get_local_faction()) or 0;

	Log_Conclave("UI: crusader card "..unit_name.." clicked ("..tostring(clicked_id).."): "..tostring(left).." places left, the army has "..tostring(size).." units.");

	if size >= 20 or left <= 0 then
		return;
	end

	if cm:is_multiplayer() then
		MP_Send("crusade_recruit", {character = tostring(LAST_CHARACTER_SELECTED:cqi()), crusade = tostring(CURRENT_CRUSADE), unit = unit_name});
		return;
	end

	local unit_num_left = left - 1;

	cm:add_unit_to_force(unit_name, force:command_queue_index());
	Log_Conclave("UI: "..unit_name.." added to the army of "..tostring(LAST_CHARACTER_SELECTED:cqi())..", "..tostring(unit_num_left).." places left.");
	CURRENT_CRUSADE_RECRUITABLE_UNITS_CAPS[unit_name] = unit_num_left;
	UIComponent(unit_card_uic:Find("max_units")):SetStateText(tostring(unit_num_left));

	if unit_num_left == 0 then
		Set_Crusader_Card_Pope_UI(unit_card_uic, false);
	end

	local unit_list = force:unit_list();
	local army_full_strength = true;

	for i = 0, unit_list:num_items() - 1 do
		if unit_list:item_at(i):percentage_proportion_of_full_strength() ~= 100 then
			army_full_strength = false;
			break;
		end
	end

	if army_full_strength == true then
		-- No unit can be merged, so the auto-merge shortcut is safe, and it refreshes the unit list.
		Find_Path_Pope_UI(cm:ui_root(), {"units_panel", "main_units_panel", "button_group_unit", "button_merge"}):TriggerShortcut("auto_merge_units");
		RefreshCrusaderRecruitmentPanel(true, true);
		cm:add_time_trigger("Reselect_Crusader_Recruitment_Button", 0.2);
		return;
	end

	-- Auto-merge would merge damaged units. Instead the army's row in the units dropdown (top right) is clicked, which shows the dropdown for
	-- a moment and makes a sound.
	local tab_units_uic = Find_Path_Pope_UI(cm:ui_root(), {"layout", "bar_small_top", "tab_units"});

	if tab_units_uic:CurrentState() == "selected" then
		-- The dropdown is open already.
		Click_Army_Row_Pope_UI();
		cm:add_time_trigger("Check_Army_Size", 0.0);
	else
		-- Its rows can only be clicked a moment after it opens (Hide_Units_Dropdown).
		tab_units_uic:SimulateClick();
		cm:add_time_trigger("Hide_Units_Dropdown", 0.0);
	end
end

-- Clicks the selected army's row in the units dropdown, which refreshes the army's unit list.
function Click_Army_Row_Pope_UI()
	local list_box_uic = Find_Path_Pope_UI(cm:ui_root(), {"units_dropdown", "sortable_list_units", "list_box"});
	local row_id = "character_row_"..tostring(LAST_CHARACTER_SELECTED:cqi());

	for i = 0, list_box_uic:ChildCount() - 1 do
		local child = UIComponent(list_box_uic:Find(i));

		if child:Id() == row_id then
			child:SimulateClick();
		end
	end
end

-- Turns until the crusade under way ends.
function Get_Crusade_Turns_Left_Pope_UI()
	return (NEXT_CRUSADE_START_TURN + CRUSADE_DURATION) - cm:model():turn_number();
end

function OnPanelOpenedCampaign_Pope_UI(context)
	if context.string == "events" then
		if CRUSADE_END_EVENT_OPEN == true then
			local num_owned_regions = 0;
			local root = cm:ui_root();
			local option3_button = find_uicomponent_by_table(root, {"panel_manager", "events", "event_dilemma", "dilemma3_window", "dilemma3_template", "choice_button"});
			local option4_button = find_uicomponent_by_table(root, {"panel_manager", "events", "event_dilemma", "dilemma4_window", "dilemma4_template", "choice_button"});

			option4_button:SetState("inactive"); -- Default to inactive in case player owns only the crusade target.

			if cm:model():world():region_manager():region_by_key(JERUSALEM_REGION_KEY):owning_faction():state_religion() == "att_rel_chr_catholic" or HasValue(CURRENT_CRUSADE_TARGET_OWNED_REGIONS, JERUSALEM_REGION_KEY) ~= true then
				option3_button:SetState("inactive");
			end

			for i = 1, #CURRENT_CRUSADE_TARGET_OWNED_REGIONS do
				if cm:model():world():region_manager():region_by_key(CURRENT_CRUSADE_TARGET_OWNED_REGIONS[i]):owning_faction():name() == cm:get_local_faction() then
					num_owned_regions = num_owned_regions + 1;

					if num_owned_regions > 1 then
						-- Player owns more than just the crusade target so enable the option to only give away the crusade target and keep the other conquered land.
						option4_button:SetState("active");
						break;
					end
				end
			end

			CRUSADE_END_EVENT_OPEN = false;
		else -- Ensure crusade mission duration is in sync with the actual crusade duration as the mission can be issued late.
			local root = cm:ui_root();
			--local tx_title_uic = find_uicomponent_by_table(cm:ui_root(), {"panel_manager", "events", "title_plaque", "tx_title"});
			local event_mission_uic = find_uicomponent_by_table(root, {"panel_manager", "events", "event_mission"});

			--if tx_title_uic and tx_title_uic:GetStateText() == "Mission Issued" then
			if event_mission_uic:Visible() then
				local dy_subtitle_uic = UIComponent(event_mission_uic:Find("dy_subtitle"));

				-- Is the mission a crusade mission?
				if string.find(dy_subtitle_uic:GetStateText(), UI_LOCALISATION["pope_crusade_mission_title_prefix"]) then
					UIComponent(event_mission_uic:Find("dy_extra_info")):SetStateText("Turns remaining:  "..tostring(Get_Crusade_Turns_Left_Pope_UI()));
				end
			end
		end
	end

	-- Event messages (e.g. lost papal favour after approaching a cardinal) leave the College panel open.
	if context.string ~= "events" then
		CloseCollegeOfCardinalsPanel(false);
	end

	CloseCrusaderRecruitmentPanel(false);
end

function OnPanelClosedCampaign_Pope_UI(context)
	if context.string == "units_panel" then
		CloseCrusaderRecruitmentPanel(false);
		SetUnitInformationPanelVisible(false, false);
	end
end

function TimeTrigger_Pope_UI(context)
	if context.string == "Pope_Conclave_Show_Result" then
		Open_Conclave_Panel_Pope_UI(CONCLAVE_PANEL_RESULT);
	elseif context.string == "Pope_Crusade_Open" then
		Open_Crusade_Panel_Pope_UI();
	elseif context.string == "Pope_Conclave_Close" then
		Remove_Conclave_Panel_Pope_UI();
	elseif context.string == "Check_Army_Size" then
		RefreshCrusaderRecruitmentPanel(true, false);
	elseif context.string == "Reactivate_Crusader_Recruitment_Button" then
		local button_crusaders_uic = UIComponent(cm:ui_root():Find("button_crusaders"));

		button_crusaders_uic:SetState("hover");
		button_crusaders_uic:SetInteractive(true);
	elseif context.string == "Reselect_Crusader_Recruitment_Button" then
		local button_crusaders_uic = UIComponent(cm:ui_root():Find("button_crusaders"));

		button_crusaders_uic:SetState("selected");
		button_crusaders_uic:SetInteractive(true);
	elseif context.string == "Hide_Units_Dropdown" then
		-- The units dropdown Recruit_Crusader_Pope_UI opened: click the army's row, then close it again.
		Click_Army_Row_Pope_UI();
		Find_Path_Pope_UI(cm:ui_root(), {"layout", "bar_small_top", "tab_units"}):SimulateClick();
		cm:add_time_trigger("Check_Army_Size", 0.0);
		cm:add_time_trigger("Reselect_Crusader_Recruitment_Button", 0.0);
	elseif context.string == "Crusade_Mission_UI_Check" then
		local dy_title_uic = find_uicomponent_by_table(cm:ui_root(), {"objectives_screen", "TabGroup", "tab_missions", "missions", "dy_title"});
		local dy_turns_uic = find_uicomponent_by_table(cm:ui_root(), {"objectives_screen", "TabGroup", "tab_missions", "missions", "subpanel_reward", "dy_turns"});

		if dy_title_uic and dy_turns_uic and string.find(dy_title_uic:GetStateText(), UI_LOCALISATION["pope_crusade_mission_title_prefix"]) then
			dy_turns_uic:SetStateText(tostring(Get_Crusade_Turns_Left_Pope_UI()));
		end
	end
end

function UnitDisbanded_Pope_UI(context)
	if CRUSADER_RECRUITMENT_PANEL_OPEN == true then
		if LAST_CHARACTER_SELECTED  then
			RefreshCrusaderRecruitmentPanel(false, false);
			cm:add_time_trigger("Reselect_Crusader_Recruitment_Button", 0.1);
		end
	end
end

-- Shows the crusader panel in place of the army's recruitment panel.
function OpenCrusaderRecruitmentPanel()
	local root = cm:ui_root();
	local real_recruitment_options_uic = Find_Path_Pope_UI(root, {"recuitment_docker", "recruitment_options"});

	UIComponent(root:Find("recruitment_docker_crusaders")):SetVisible(true);
	CRUSADER_RECRUITMENT_PANEL_OPEN = true; -- Before the refresh: if that fails, the open panel still takes clicks.

	if real_recruitment_options_uic:Visible() then
		real_recruitment_options_uic:SetVisible(false);
	end

	local ok, err = pcall(RefreshCrusaderRecruitmentPanel, true, false);

	Log_Conclave("UI: crusader panel opened, "..tostring(Get_Crusader_List_Box_Pope_UI():ChildCount()).." cards"..(ok and "." or ("; ERROR refreshing it: "..tostring(err))));
end

-- hover: closed by its own button, which is still under the mouse (it shows its hover look again a moment later).
function CloseCrusaderRecruitmentPanel(hover)
	local root = cm:ui_root();
	local button_crusaders_uic = UIComponent(root:Find("button_crusaders"));

	UIComponent(root:Find("recruitment_docker_crusaders")):SetVisible(false);

	if hover == true then
		button_crusaders_uic:SetInteractive(false);
		cm:add_time_trigger("Reactivate_Crusader_Recruitment_Button", 0.0);
	else
		button_crusaders_uic:SetState("active");
	end

	CRUSADER_RECRUITMENT_PANEL_OPEN = false;
end

-- The list box that holds the crusader panel's unit cards.
function Get_Crusader_List_Box_Pope_UI()
	return Find_Path_Pope_UI(cm:ui_root(), {"recruitment_docker_crusaders", "recruitment_clip", "recruitment_options", "listview", "list_clip", "list_box"});
end

-- A unit card of the crusader panel: available, or greyed with its icon off. The look is on the layout's own card (the top component's one
-- child, states active and inactive) and its icon.
function Set_Crusader_Card_Pope_UI(unit_card_uic, available)
	local state = available and "active" or "inactive";

	unit_card_uic:SetDisabled(not available);
	UIComponent(unit_card_uic:Find("unit_icon")):SetState(state);

	if unit_card_uic:ChildCount() > 0 then
		UIComponent(unit_card_uic:Find(0)):SetState(state);
	end
end

-- A card for each of the crusade's units (CURRENT_CRUSADE_RECRUITABLE_UNITS) with its places left. Called when a crusade begins or loads.
function PopulateCrusaderRecruitmentPanel()
	local crusader_list_box_uic = Get_Crusader_List_Box_Pope_UI();
	local crusader_list_box_uicX, crusader_list_box_uicY = crusader_list_box_uic:Position();

	crusader_list_box_uic:DestroyChildren();

	for i = 1, #CURRENT_CRUSADE_RECRUITABLE_UNITS do
		local unit_name = CURRENT_CRUSADE_RECRUITABLE_UNITS[i];

		crusader_list_box_uic:CreateComponent(unit_name.."_crusader", "ui/new/unit_cards/"..unit_name);

		local unit_card_uic = UIComponent(crusader_list_box_uic:Find(i - 1));
		local unit_card_recruitment_cost_uic = UIComponent(unit_card_uic:Find("RecruitmentCost"));
		local unit_card_max_units_uic = UIComponent(unit_card_uic:Find("max_units"));
		local unit_card_merch_type_uic = UIComponent(unit_card_uic:Find("merch_type"));

		unit_card_uic:SetMoveable(true);
		unit_card_uic:MoveTo(crusader_list_box_uicX + (64 * (i - 1)), crusader_list_box_uicY);
		unit_card_uic:SetMoveable(false);
		unit_card_recruitment_cost_uic:SetVisible(false);
		unit_card_max_units_uic:SetVisible(true);
		unit_card_max_units_uic:SetStateText(tostring(Crusade_Recruit_Units_Left(unit_name, cm:get_local_faction())));
		unit_card_merch_type_uic:SetVisible(true);
		unit_card_merch_type_uic:SetState("crusader");
	end
end

-- Greys the cards of units with no places left. check_units: also greys every card if the army is full (20 units), counted from the units panel's
-- cards; minus_one: that count may be one short, as just after auto_merge_units.
function RefreshCrusaderRecruitmentPanel(check_units, minus_one)
	local crusader_list_box_uic = Get_Crusader_List_Box_Pope_UI();
	local army_full = false;

	if check_units == true then
		local units_uic = Find_Path_Pope_UI(cm:ui_root(), {"units_panel", "main_units_panel", "units"});
		local target_number = 21; -- 20 unit cards + the frame UIC.

		if minus_one == true then
			target_number = 20;
		end

		army_full = (units_uic:ChildCount() >= target_number);
	end

	for i = 0, crusader_list_box_uic:ChildCount() - 1 do
		local unit_card_uic = UIComponent(crusader_list_box_uic:Find(i));
		local unit_name = string.gsub(unit_card_uic:Id(), "_crusader", "");

		Set_Crusader_Card_Pope_UI(unit_card_uic, not army_full and Crusade_Recruit_Units_Left(unit_name, cm:get_local_faction()) ~= 0);
	end
end

------------------------------------------------
------- College of Cardinals and Conclave ------
------------------------------------------------
-- Panels: ui/new/college_of_cardinals_panel (Pope button in the bottom bar) and ui/new/pope_election_panel (when a Pope dies).
-- Every step is wrapped in pcall and logged (MK1212_conclave_log.txt in test builds), so a broken layout can't stop an election.

-- The component at the end of a path of ids (or child indexes) under parent, each found with Find under the one before.
function Find_Path_Pope_UI(parent, path)
	local uic = parent;

	for i = 1, #path do
		uic = UIComponent(uic:Find(path[i]));
	end

	return uic;
end

-- Finds a component under parent. Logs and returns nil if it's missing.
function Find_UI_Pope(parent, id)
	local found = parent:Find(id);

	if not found then
		Log_Conclave("UI: missing component "..tostring(id));
		return nil;
	end

	return UIComponent(found);
end

function Set_Text_Pope_UI(parent, id, text)
	local uic = Find_UI_Pope(parent, id);

	if uic then
		uic:SetStateText(text);
	end
end

function Set_Visible_Pope_UI(parent, id, visible)
	local uic = Find_UI_Pope(parent, id);

	if uic then
		uic:SetVisible(visible);
	end

	return uic;
end

function Get_Flag_Key_Pope_UI(faction_name)
	if HasValue(FACTIONS_WITH_IMAGES, faction_name) then
		return faction_name;
	end

	return "mk_fact_unknown";
end

-- "Roman Curia" or the realm's name.
function Get_Support_Text_Pope_UI(faction_name)
	if faction_name == PAPAL_STATES_KEY then
		return COLLEGE_UI_TEXT["curia"];
	end

	return Get_DFN_Localisation(faction_name);
end

function Get_Nature_Text_Pope_UI(nature)
	return COLLEGE_UI_TEXT["nature_"..tostring(nature)] or "-";
end

function Get_Region_Text_Pope_UI(region_name)
	if REGIONS_NAMES_LOCALISATION and REGIONS_NAMES_LOCALISATION[region_name] then
		return REGIONS_NAMES_LOCALISATION[region_name];
	end

	return tostring(region_name);
end

-- A row value cut to fit before the Age and Nature labels (see COLLEGE_ROW_VALUE_MAX_CHARS). Counts characters, not bytes, so an accented
-- letter is never split.
function Fit_Row_Value_Pope_UI(text)
	text = tostring(text or "");

	local chars = {};

	for ch in string.gmatch(text, "[%z\1-\127\194-\244][\128-\191]*") do
		table.insert(chars, ch);
	end

	if #chars <= COLLEGE_ROW_VALUE_MAX_CHARS then
		return text;
	end

	local cut = COLLEGE_ROW_VALUE_CUT;

	for i = COLLEGE_ROW_VALUE_CUT + 1, COLLEGE_ROW_VALUE_CUT - 5, -1 do
		if chars[i] == " " then
			cut = i - 1;
			break;
		end
	end

	local kept = table.concat(chars, "", 1, cut);

	kept = string.gsub(kept, "[%s,%-]+$", "");

	return kept.."...";
end

-- One cardinal_template row with a big faction flag, as DETrooper laid it out. The Faction and Level fields show who he supports and his nature.
-- The whole row is one click target: its texts pass clicks through to it (selection in the College panel).
function Add_Cardinal_Row_Pope_UI(list_box, row_id, flag_faction, name, support_text, age, nature_text, rank_text)
	list_box:CreateComponent(row_id, "UI/new/cardinal_template");

	local row = UIComponent(list_box:Find(row_id));
	local rowX, rowY = row:Position();

	row:SetInteractive(true);

	for i = 1, #COLLEGE_ROW_FIELDS do
		local field = COLLEGE_ROW_FIELDS[i];
		local uic = Find_UI_Pope(row, field[1]);

		if uic then
			if field[2] then
				local _, fieldY = uic:Position();

				uic:SetMoveable(true);
				uic:MoveTo(rowX + field[2], fieldY);
				uic:SetMoveable(false);
			end

			if field[3] then
				local _, field_height = uic:Bounds();

				uic:Resize(field[3], field_height);
			end

			uic:SetInteractive(false);
		end
	end

	Set_Text_Pope_UI(row, "dy_cardinal_name", Fit_Row_Value_Pope_UI(name));
	Set_Text_Pope_UI(row, "tx_cardinal_faction", COLLEGE_UI_TEXT["label_supports"]);
	Set_Text_Pope_UI(row, "dy_cardinal_faction", Fit_Row_Value_Pope_UI(support_text));
	Set_Text_Pope_UI(row, "dy_cardinal_age", tostring(age));
	Set_Text_Pope_UI(row, "tx_cardinal_level", COLLEGE_UI_TEXT["label_nature"]);
	Set_Text_Pope_UI(row, "dy_cardinal_level", nature_text);
	Set_Text_Pope_UI(row, "dy_cardinal_rank", rank_text);

	row:CreateComponent("faction_logo", "UI/new/faction_flags/"..Get_Flag_Key_Pope_UI(flag_faction).."_flag_big");

	local faction_logo_uic = UIComponent(row:Find("faction_logo"));

	faction_logo_uic:Resize(64, 64);
	faction_logo_uic:SetMoveable(true);
	faction_logo_uic:MoveTo(rowX, rowY + 22);
	faction_logo_uic:SetMoveable(false);
	faction_logo_uic:SetInteractive(false);

	return row;
end

function Get_Member_Rank_Text_Pope_UI(member)
	local text = Get_Order_Text_Pope_College(member);

	if member.support ~= PAPAL_STATES_KEY and FACTION_EXCOMMUNICATED[member.support] == true then
		text = text..COLLEGE_UI_TEXT["excommunicated"];
	end

	if member.coerced then
		text = text..COLLEGE_UI_TEXT["coerced"];
	end

	return text;
end

function Add_Member_Row_Pope_UI(list_box, member, rank_text)
	local text = rank_text or Get_Member_Rank_Text_Pope_UI(member);

	COLLEGE_ROW_RANK_TEXT[member.key] = text;

	if member.key == COLLEGE_SELECTED_CARDINAL then
		text = text..COLLEGE_UI_TEXT["selected_suffix"];
	end

	return Add_Cardinal_Row_Pope_UI(list_box, "college_row_"..member.key, member.support, member.name, Get_Support_Text_Pope_UI(member.support), member.age,
		Get_Nature_Text_Pope_UI(member.nature), text);
end

-- Adds or removes " - Selected" on a cardinal's rank line, without rebuilding the list (which would lose the scroll position).
function Mark_Selected_Row_Pope_UI(id, selected)
	local panel = cm:ui_root():Find("college_of_cardinals_panel");

	if not panel or not id or not COLLEGE_ROW_RANK_TEXT[id] then
		return;
	end

	local row = UIComponent(panel):Find("college_row_"..id);

	if row then
		local text = COLLEGE_ROW_RANK_TEXT[id];

		if selected then
			text = text..COLLEGE_UI_TEXT["selected_suffix"];
		end

		Set_Text_Pope_UI(UIComponent(row), "dy_cardinal_rank", text);
	end
end

-- The status line when the panel opens: how many cardinals we have and what their pensions cost.
function Get_College_Hint_Pope_UI()
	local faction_name = cm:get_local_faction();
	local count = Count_Faction_Supporters_Pope_College(faction_name);

	if CONCLAVE_VACANCY_TURN > 0 and CONCLAVE_BALLOTS == 0 then
		-- The cardinals are gathering: there is still this turn to win them.
		return string.format(COLLEGE_UI_TEXT["gathering_hint"], count);
	elseif count == 0 then
		return COLLEGE_UI_TEXT["select_hint"];
	end

	return string.format(COLLEGE_UI_TEXT["select_hint_ours"], count, Get_Pensions_Due_Pope_UI(faction_name));
end

-- What the realm's cardinals cost each turn (its own priests are free).
function Get_Pensions_Due_Pope_UI(faction_name)
	local due = 0;

	for k, v in pairs(COLLEGE_OF_CARDINALS) do
		if v.support == faction_name and v.cqi == "" then
			due = due + Get_Pension_Pope_College();
		end
	end

	return due;
end

function Get_Pope_Button_Tooltip_Pope_UI()
	local faction_name = cm:get_local_faction();
	local count = Count_Faction_Supporters_Pope_College(faction_name);
	local tooltip = COLLEGE_UI_TEXT["button_tooltip"];

	if count > 0 then
		tooltip = tooltip..string.format(COLLEGE_UI_TEXT["button_tooltip_ours"], count, Get_Pensions_Due_Pope_UI(faction_name));
	end

	if Is_Sede_Vacante_Pope_College() then
		tooltip = tooltip..COLLEGE_UI_TEXT["button_tooltip_vacant"];
	elseif POPE_CONTROLLING_FACTION == faction_name then
		tooltip = tooltip..COLLEGE_UI_TEXT["button_tooltip_backing"];
	end

	return tooltip;
end

-- The Pope's row at the top of the College list: who he is and the realm he supports. Clicking it selects him (like his portrait).
function Add_Pope_Row_Pope_UI(list_box, pope)
	local rank_text = COLLEGE_UI_TEXT["pope_rank"];
	local text = rank_text;

	COLLEGE_ROW_RANK_TEXT[COLLEGE_POPE_SELECTION] = rank_text;

	if COLLEGE_SELECTED_CARDINAL == COLLEGE_POPE_SELECTION then
		text = text..COLLEGE_UI_TEXT["selected_suffix"];
	end

	return Add_Cardinal_Row_Pope_UI(list_box, "college_row_"..COLLEGE_POPE_SELECTION, POPE_CONTROLLING_FACTION, UI_LOCALISATION["pope_prefix"]..Get_Pope_Name_Pope_UI(),
		Get_Support_Text_Pope_UI(POPE_CONTROLLING_FACTION), pope:age(), "-", text);
end

-- Shows or hides the Pope on his throne in the portrait; the papal background stays. What was hidden is put back as it was.
function Show_Pope_Model_Pope_UI(panel_uic, shown)
	for i = 1, #COLLEGE_POPE_MODEL_COMPONENTS do
		local id = COLLEGE_POPE_MODEL_COMPONENTS[i];
		local found = panel_uic:Find(id);

		if found then
			local uic = UIComponent(found);

			if not shown and COLLEGE_HIDDEN_MODEL[id] == nil then
				COLLEGE_HIDDEN_MODEL[id] = uic:Visible();
				uic:SetVisible(false);
			elseif shown and COLLEGE_HIDDEN_MODEL[id] ~= nil then
				uic:SetVisible(COLLEGE_HIDDEN_MODEL[id]);
				COLLEGE_HIDDEN_MODEL[id] = nil;
			end
		end
	end
end

-- The Conclave and crusade panels: a fresh election panel (ui/new/pope_election_panel) in pope_conclave_holder, with its text box made taller.
function Create_Election_Panel_Pope_UI()
	local root = cm:ui_root();

	if not root:Find("pope_conclave_holder") then
		root:CreateComponent("pope_conclave_holder", "UI/campaign ui/script_dummy");
	end

	local holder_uic = UIComponent(root:Find("pope_conclave_holder"));

	holder_uic:DestroyChildren();
	holder_uic:CreateComponent("pope_election_panel", "ui/new/pope_election_panel");

	local panel_uic = UIComponent(holder_uic:Find("pope_election_panel"));

	-- Left over from the recruitment panel it was copied from. (preferati_list_panel itself holds the list, so it stays.)
	Set_Visible_Pope_UI(panel_uic, "button_hire", false);
	Set_Visible_Pope_UI(panel_uic, "button_confirm", false);

	-- The text box (495 x 48 in the layout, at y 93) only shows two and a half lines. The header parchment it sits on ends at y 168,
	-- so there is room to make it taller for a full third line.
	local textpanel_uic = Find_UI_Pope(panel_uic, "textpanel");

	if textpanel_uic then
		local textpanel_width, textpanel_height = textpanel_uic:Bounds();

		textpanel_uic:Resize(textpanel_width, textpanel_height + CONCLAVE_TEXTPANEL_EXTRA_HEIGHT);
		Log_Conclave("UI: text box "..tostring(textpanel_width).."x"..tostring(textpanel_height).." made "..tostring(textpanel_height + CONCLAVE_TEXTPANEL_EXTRA_HEIGHT).." tall.");
	end

	return panel_uic;
end

-- A tick (toggle) at the right of each row, named prefix..row.
function Add_Row_Ticks_Pope_UI(list_box_uic, rows, prefix, tooltip)
	for i = 1, #rows do
		local rowX, rowY = rows[i]:Position();

		list_box_uic:CreateComponent(prefix..tostring(i), "UI/new/basic_toggle_accept");

		local tick_uic = UIComponent(list_box_uic:Find(prefix..tostring(i)));

		tick_uic:SetMoveable(true);
		tick_uic:MoveTo(rowX + 448, rowY + 30);
		tick_uic:SetMoveable(false);
		tick_uic:SetTooltipText(tooltip);
		tick_uic:SetState("active"); -- The toggle starts inactive and ignores clicks (same as map_accept in the decisions UI).
	end
end

function Get_Tick_Pope_UI(prefix, row)
	local holder = cm:ui_root():Find("pope_conclave_holder");
	local tick = holder and UIComponent(holder):Find(prefix..tostring(row));

	return tick and UIComponent(tick) or nil;
end

-- Only one row can be ticked: clicking one clears the others.
function Untick_Other_Rows_Pope_UI(prefix, count, row)
	for i = 1, count do
		local tick = Get_Tick_Pope_UI(prefix, i);

		if tick and i ~= row then
			tick:SetState("active");
		end
	end
end

-- The ticked row: the ticks are toggles, so their state is read; the last clicked row breaks ties. Also returns the states, for the log.
function Get_Ticked_Row_Pope_UI(prefix, count, last_clicked)
	local selected = nil;
	local states = "";

	for row = 1, count do
		local tick = Get_Tick_Pope_UI(prefix, row);

		if tick then
			local state = tostring(tick:CurrentState());

			states = states.." "..tostring(row).."="..state;

			if string.find(state, "selected") and (selected == nil or row == last_clicked) then
				selected = row;
			end
		end
	end

	return selected or last_clicked, states;
end

-- The crusade target panel: the Conclave panel's layout, one row per target (flag, city, cause, regions) with a tick, Confirm and Decline.
function Open_Crusade_Panel_Pope_UI()
	CloseCollegeOfCardinalsPanel(false);

	local ok, err = pcall(Build_Crusade_Panel_Pope_UI);

	if not ok then
		Log_Conclave("UI ERROR (Crusade panel): "..tostring(err));
		Remove_Conclave_Panel_Pope_UI();
	end
end

function Build_Crusade_Panel_Pope_UI()
	local panel_uic = Create_Election_Panel_Pope_UI();

	CRUSADE_PANEL_OPEN = true;
	CRUSADE_SELECTED_ROW = nil;
	CRUSADE_PANEL_TARGETS = Get_Crusade_Request_Pope_College(cm:get_local_faction()).targets;

	Set_Text_Pope_UI(panel_uic, "tx_preferati", COLLEGE_UI_TEXT["crusade_targets"]);
	Set_Text_Pope_UI(panel_uic, "dy_pope_name", COLLEGE_UI_TEXT["crusade_title"]);
	Set_Text_Pope_UI(panel_uic, "textpanel", COLLEGE_UI_TEXT["crusade_text"]);

	local list_box_uic = Find_UI_Pope(panel_uic, "list_box");
	local rows = {};

	list_box_uic:DestroyChildren();

	for i = 1, #CRUSADE_PANEL_TARGETS do
		local target = CRUSADE_PANEL_TARGETS[i];
		local faction = cm:model():world():faction_by_key(target.faction);
		local cause = CRUSADE_CAUSE_TEXT[faction:state_religion()] or "Infidel";
		local row = Add_Cardinal_Row_Pope_UI(list_box_uic, "crusade_row_"..tostring(i), target.faction, Get_Region_Text_Pope_UI(target.region), cause,
			faction:region_list():num_items(), "", Get_Support_Text_Pope_UI(target.faction));

		Set_Text_Pope_UI(row, "tx_cardinal_name", COLLEGE_UI_TEXT["crusade_label_city"]);
		Set_Text_Pope_UI(row, "tx_cardinal_faction", COLLEGE_UI_TEXT["crusade_label_cause"]);
		Set_Text_Pope_UI(row, "tx_cardinal_age", COLLEGE_UI_TEXT["crusade_label_regions"]);
		Set_Text_Pope_UI(row, "tx_cardinal_level", "");
		rows[i] = row;
	end

	list_box_uic:Layout();
	Add_Row_Ticks_Pope_UI(list_box_uic, rows, "button_crusade_", COLLEGE_UI_TEXT["crusade_tick_tooltip"]);
	Set_Visible_Pope_UI(panel_uic, "button_set", true);

	local accept_decline_uic = Set_Visible_Pope_UI(panel_uic, "accept_decline", true);

	Set_Visible_Pope_UI(panel_uic, "accept", false);

	if accept_decline_uic then
		Set_Visible_Pope_UI(accept_decline_uic, "button_accept", true);
		Set_Visible_Pope_UI(accept_decline_uic, "button_decline", true);
	end

	panel_uic:LockPriority(60);
	Log_Conclave("UI: Crusade panel shown, "..tostring(#CRUSADE_PANEL_TARGETS).." targets.");
end

-- Returns true if the click belonged to the crusade panel. It is closed by time trigger, not inside its own click.
function OnComponentLClickUp_Crusade_Pope_UI(context)
	local id = tostring(context.string);
	local row = tonumber(string.match(id, "^button_crusade_(%d+)$") or "");

	if row then
		CRUSADE_SELECTED_ROW = row;
		Untick_Other_Rows_Pope_UI("button_crusade_", #CRUSADE_PANEL_TARGETS, row);
		return true;
	elseif id == "button_decline" and Is_In_Election_Panel_Pope_UI(context.component) then
		Log_Conclave("UI: the player closes the Crusade panel.");
		cm:add_time_trigger("Pope_Conclave_Close", 0.1);
		return true;
	elseif id == "button_accept" and Is_In_Election_Panel_Pope_UI(context.component) then
		local selected = Get_Ticked_Row_Pope_UI("button_crusade_", #CRUSADE_PANEL_TARGETS, CRUSADE_SELECTED_ROW);

		if selected and CRUSADE_PANEL_TARGETS[selected] and cm:is_multiplayer() then
			local reason = College_MP_Reason_Pope_UI();

			if not reason and not MP_Send("college_crusade", {pope = tostring(CURRENT_POPE), target = CRUSADE_PANEL_TARGETS[selected].faction}) then
				reason = COLLEGE_UI_TEXT["mp_no_path"];
			end

			if reason then
				Set_Text_Pope_UI(UIComponent(cm:ui_root():Find("pope_conclave_holder")), "textpanel", reason);
			else
				cm:add_time_trigger("Pope_Conclave_Close", 0.1);
			end
		elseif selected and CRUSADE_PANEL_TARGETS[selected] then
			local ok, err = pcall(Request_Crusade_Pope_College, cm:get_local_faction(), CRUSADE_PANEL_TARGETS[selected].faction);

			if not ok then
				Log_Conclave("UI ERROR (calling the crusade): "..tostring(err));
			end

			cm:add_time_trigger("Pope_Conclave_Close", 0.1);
		else
			Log_Conclave("UI: Confirm clicked with no target ticked.");
		end

		return true;
	end

	return false;
end

-- The reigning Pope's name ("Innocentius III").
function Get_Pope_Name_Pope_UI()
	local papacy = cm:model():world():faction_by_key(PAPAL_STATES_KEY);

	if papacy and papacy:has_faction_leader() then
		return Name_Pope_College(papacy:faction_leader():get_forename());
	end

	return "-";
end

-- Light text for the status line (see COLLEGE_STATUS_COLOUR).
function Colour_Status_Text_Pope_UI(text)
	if COLLEGE_STATUS_COLOUR == "" then
		return text;
	end

	return "[[rgba:"..COLLEGE_STATUS_COLOUR.."]]"..text.."[[/rgba:"..COLLEGE_STATUS_COLOUR.."]]";
end

function Create_College_Panel_Pope_UI()
	local ok, err = pcall(function()
		local root = cm:ui_root();

		root:CreateComponent("college_of_cardinals_panel", "ui/new/college_of_cardinals_panel");

		local panel_uic = UIComponent(root:Find("college_of_cardinals_panel"));

		-- Left over from the vanilla layout it was copied from.
		Set_Visible_Pope_UI(panel_uic, "dog_model", false);
		Set_Visible_Pope_UI(panel_uic, "regency_label", false);
		panel_uic:SetVisible(false);
	end);

	if ok then
		Log_Conclave("UI: College panel created.");
	else
		Log_Conclave("UI ERROR (creating the College panel): "..tostring(err));
	end
end

-- The status line and the Offer Gifts / Apply Pressure buttons in the College panel's bottom bar, either side of the OK button.
function Create_College_Actions_Pope_UI(panel_uic)
	if panel_uic:Find("college_status") then
		return;
	end

	local button_ok_uic = Find_UI_Pope(panel_uic, "button_ok");

	if not button_ok_uic then
		return;
	end

	local okX, okY = button_ok_uic:Position();
	local ok_width, ok_height = button_ok_uic:Bounds();
	local panelX, panelY = panel_uic:Position();

	panel_uic:CreateComponent("college_status", "UI/new/tx_votes");

	local status_uic = UIComponent(panel_uic:Find("college_status"));

	-- The game keeps this text box at its layout width (500), so it reaches across the OK button: it must let clicks through, and its texts
	-- are kept to about 60 characters so they end before the button.
	status_uic:Resize(okX - panelX - 60, 24);
	status_uic:SetMoveable(true);
	status_uic:MoveTo(panelX + 40, okY + math.floor((ok_height - 24) / 2) + COLLEGE_STATUS_DROP);
	status_uic:SetMoveable(false);
	status_uic:SetInteractive(false);

	local status_width, status_height = status_uic:Bounds();

	Log_Conclave("UI: status line at x "..tostring(panelX + 40).." is "..tostring(status_width).." wide; OK button at x "..tostring(okX).." is "..tostring(ok_width).." wide.");

	-- Every action button, hidden: Update_College_Actions_Pope_UI shows the right one in each place and lines the row up.
	for _, slot in ipairs(COLLEGE_ACTION_SLOTS) do
		for _, action in ipairs(slot) do
			panel_uic:CreateComponent(action[1], action[2]);

			local button_uic = UIComponent(panel_uic:Find(action[1]));

			button_uic:SetVisible(false);
		end
	end
end

-- Lines up the shown action buttons (shown_ids: id -> true) centred under the Pope's portrait; every button of a place goes on the same spot.
function Arrange_College_Actions_Pope_UI(panel_uic, shown_ids)
	local panelX, panelY = panel_uic:Position();
	local places = {};
	local row_width = 0;

	for _, slot in ipairs(COLLEGE_ACTION_SLOTS) do
		for _, action in ipairs(slot) do
			local button = panel_uic:Find(action[1]);

			if shown_ids[action[1]] == true and button then
				local width = UIComponent(button):Bounds();

				table.insert(places, {slot = slot, width = width});
				row_width = row_width + width;
				break;
			end
		end
	end

	if #places == 0 then
		return;
	end

	row_width = row_width + COLLEGE_ACTIONS_GAP * (#places - 1);

	local left = panelX + COLLEGE_ACTIONS_CENTRE_X - math.floor(row_width / 2);
	local x = left;
	local y = panelY + COLLEGE_ACTIONS_TOP;

	for _, place in ipairs(places) do
		for _, action in ipairs(place.slot) do
			local button = panel_uic:Find(action[1]);

			if button then
				local button_uic = UIComponent(button);

				button_uic:SetMoveable(true);
				button_uic:MoveTo(x, y);
				button_uic:SetMoveable(false);
			end
		end

		x = x + place.width + COLLEGE_ACTIONS_GAP;
	end

	Log_Conclave("UI: "..tostring(#places).." action buttons from x "..tostring(left).." at y "..tostring(y)..".");
end

-- True for any of the four buttons of Offer Gifts ("gifts") or Apply Pressure ("pressure"): the cardinal's and the Pope's, coloured or grey.
function Is_Approach_Button_Pope_UI(id, kind)
	return id == "button_cardinal_"..kind or id == "button_cardinal_"..kind.."_off" or id == "button_pope_"..kind or id == "button_pope_"..kind.."_off";
end

function OpenCollegeOfCardinalsPanel()
	local ok, err = pcall(function()
		local panel_uic = UIComponent(cm:ui_root():Find("college_of_cardinals_panel"));

		COLLEGE_SELECTED_CARDINAL = nil;
		Populate_College_Panel_Pope_UI(panel_uic);
		panel_uic:SetVisible(true);
		Create_College_Actions_Pope_UI(panel_uic);
		Update_College_Actions_Pope_UI(Get_College_Hint_Pope_UI());
	end);

	if ok then
		COLLEGE_OF_CARDINALS_PANEL_OPEN = true;
		Log_Conclave("UI: College panel opened.");
	else
		Log_Conclave("UI ERROR (opening the College panel): "..tostring(err));
	end
end

function CloseCollegeOfCardinalsPanel(hover)
	local root = cm:ui_root();
	local panel = root:Find("college_of_cardinals_panel");

	if panel then
		UIComponent(panel):SetVisible(false);
	end

	if COLLEGE_OF_CARDINALS_PANEL_OPEN == true then
		local button_pope = root:Find("button_pope");

		if button_pope then
			if hover == true then
				UIComponent(button_pope):SetState("hover");
			else
				UIComponent(button_pope):SetState("active");
			end
		end
	end

	COLLEGE_OF_CARDINALS_PANEL_OPEN = false;
	COLLEGE_SELECTED_CARDINAL = nil;
end

-- The Pope, then the candidates (the Curia's man and the realms' leading cardinals), then everyone else: our supporters first, then other
-- realms', then the Curia's.
function Populate_College_Panel_Pope_UI(panel_uic)
	local list_box_uic = Find_UI_Pope(panel_uic, "list_box");
	local papacy = cm:model():world():faction_by_key(PAPAL_STATES_KEY);
	local members, parties;

	if cm:is_multiplayer() then
		members, parties = Peek_Conclave_Candidates_Pope_College();
	else
		members, parties = Get_Conclave_Candidates_Pope_College();
	end

	local player_faction_name = cm:get_local_faction();
	local curia_key = nil;
	local listed = {};
	local others = {};

	if Is_Sede_Vacante_Pope_College() then
		Set_Text_Pope_UI(panel_uic, "tx_pope", COLLEGE_UI_TEXT["sede_vacante"]);
	elseif papacy and papacy:has_faction_leader() then
		Set_Text_Pope_UI(panel_uic, "tx_pope", UI_LOCALISATION["pope_prefix"]..Name_Pope_College(papacy:faction_leader():get_forename()));
	end

	Show_Pope_Model_Pope_UI(panel_uic, not Is_Sede_Vacante_Pope_College());

	-- The Curia's man for the next election (for this one while the See is vacant).
	local curia_pope = CURRENT_POPE + 1;

	if Is_Sede_Vacante_Pope_College() then
		curia_pope = CURRENT_POPE;
	end

	for i = 1, #members do
		if members[i].pope > 0 and members[i].pope == curia_pope then
			curia_key = members[i].key;
		end
	end

	list_box_uic:DestroyChildren();
	COLLEGE_ROW_RANK_TEXT = {};

	-- The reigning Pope and the realm he supports (none while the See is vacant).
	if not Is_Sede_Vacante_Pope_College() and papacy and papacy:has_faction_leader() then
		list_box_uic:CreateComponent("dy_pope_header", "ui/new/preferati_hbar");
		Set_Text_Pope_UI(list_box_uic, "dy_pope_header", COLLEGE_UI_TEXT["pope_header"]);
		Add_Pope_Row_Pope_UI(list_box_uic, papacy:faction_leader());
	end

	-- A layout's top component takes the id it's created with, so the header text is on "dy_preferati" itself (dy_preferati_hbar in the file).
	list_box_uic:CreateComponent("dy_preferati", "ui/new/preferati_hbar");
	Set_Text_Pope_UI(list_box_uic, "dy_preferati", COLLEGE_UI_TEXT["candidates"]);

	for i = 1, #members do
		if members[i].key == curia_key then
			Add_Member_Row_Pope_UI(list_box_uic, members[i], COLLEGE_UI_TEXT["rank_rome"]);
			listed[members[i].key] = true;
		end
	end

	for i = 1, #parties do
		Add_Member_Row_Pope_UI(list_box_uic, parties[i].candidate, nil);
		listed[parties[i].candidate.key] = true;
	end

	for i = 1, #members do
		if not listed[members[i].key] then
			local group = 3;

			if members[i].support == player_faction_name then
				group = 1;
			elseif members[i].support ~= PAPAL_STATES_KEY then
				group = 2;
			end

			table.insert(others, {member = members[i], group = group, index = i});
		end
	end

	table.sort(others, function(a, b)
		if a.group ~= b.group then
			return a.group < b.group;
		end

		return a.index < b.index;
	end);

	list_box_uic:CreateComponent("dy_cardinals", "ui/new/cardinals_hbar");
	Set_Text_Pope_UI(list_box_uic, "dy_cardinals", COLLEGE_UI_TEXT["cardinals"]);

	for i = 1, #others do
		Add_Member_Row_Pope_UI(list_box_uic, others[i].member, nil);
	end

	list_box_uic:Layout();
	Log_Conclave("UI: College panel lists "..tostring(#members).." cardinals, "..tostring(#parties).." candidates besides the Curia's.");
end

-- The status line (selection or outcome) and the action buttons. The buttons stay clickable: an inactive button gets no mouse events in this
-- game, so it could show no tooltip. Their tooltip says what the action would do or why it can't be done, and a click that can't go ahead
-- puts the reason in the status line.
function Update_College_Actions_Pope_UI(status_text)
	local panel = cm:ui_root():Find("college_of_cardinals_panel");

	if not panel then
		return;
	end

	local panel_uic = UIComponent(panel);

	if status_text then
		Set_Text_Pope_UI(panel_uic, "college_status", Colour_Status_Text_Pope_UI(status_text));
	end

	local pope_selected = (COLLEGE_SELECTED_CARDINAL == COLLEGE_POPE_SELECTION);
	local player_faction_name = cm:get_local_faction();
	local shown_ids = {};

	-- Offer Gifts and Apply Pressure: the Pope's pictures while he is selected, the cardinal's otherwise (also when nobody is), coloured if the
	-- approach can be made now and grey if not (nobody selected, not enough gold, the envoy already out this turn...).
	for _, kind in ipairs({"gifts", "pressure"}) do
		local tooltip = Get_College_Action_Tooltip_Pope_UI(kind);
		local status = nil;

		if pope_selected then
			status = Get_Pope_Approach_Pope_College(player_faction_name, kind);
		else
			status = Get_Approach_Pope_College(player_faction_name, COLLEGE_SELECTED_CARDINAL, kind);
		end

		local wanted = "button_"..(pope_selected and "pope" or "cardinal").."_"..kind..(status.allowed and "" or "_off");

		for _, who in ipairs({"cardinal", "pope"}) do
			for _, suffix in ipairs({"", "_off"}) do
				local id = "button_"..who.."_"..kind..suffix;
				local button = panel_uic:Find(id);

				shown_ids[id] = (id == wanted);

				if button then
					UIComponent(button):SetVisible(shown_ids[id]);
					UIComponent(button):SetState("active");
					UIComponent(button):SetTooltipText(tooltip);
				end
			end
		end
	end

	-- Call a Crusade and Assassinate the Pope act on the Pope: hidden unless he is selected, then the coloured button if it can be done or the
	-- greyed one (the reason in its tooltip) if not.
	local cardinal_selected = (COLLEGE_OF_CARDINALS[COLLEGE_SELECTED_CARDINAL or ""] ~= nil);
	local unseat_status = Get_Approach_Pope_College(player_faction_name, COLLEGE_SELECTED_CARDINAL, "unseat");
	local unseat_tooltip = Get_College_Action_Tooltip_Pope_UI("unseat");

	-- Force Him Out acts on the selected cardinal, in the same way.
	for id, shown in pairs({["button_cardinal_unseat"] = cardinal_selected and unseat_status.allowed, ["button_cardinal_unseat_off"] = cardinal_selected and not unseat_status.allowed}) do
		local button = panel_uic:Find(id);

		shown_ids[id] = shown;

		if button then
			UIComponent(button):SetVisible(shown);
			UIComponent(button):SetState("active");
			UIComponent(button):SetTooltipText(unseat_tooltip);
		end
	end

	for _, kind in ipairs({"crusade", "assassinate"}) do
		local tooltip, status = Get_Pope_Action_Tooltip_Pope_UI(kind);

		for id, shown in pairs({["button_cardinal_"..kind] = pope_selected and status.allowed, ["button_cardinal_"..kind.."_off"] = pope_selected and not status.allowed}) do
			local button = panel_uic:Find(id);

			shown_ids[id] = shown;

			if button then
				UIComponent(button):SetVisible(shown);
				UIComponent(button):SetState("active");
				UIComponent(button):SetTooltipText(tooltip);
			end
		end
	end

	Arrange_College_Actions_Pope_UI(panel_uic, shown_ids);
end

-- A tooltip with, in red under it, why the action can't be done (nothing added when reason is nil).
function Add_Reason_Pope_UI(tooltip, reason)
	if not reason then
		return tooltip;
	end

	return tooltip.."\n\n[[rgba:230:0:0:150]]"..reason.."[[/rgba:230:0:0:150]]";
end

-- Call a Crusade ("crusade") or Assassinate the Pope ("assassinate"): why it can't be used now (its own reason, or the Pope not selected; nil
-- when it can), and its status (Get_Crusade_Request_Pope_College or Get_Pope_Assassination_Pope_College).
function Get_Pope_Action_Reason_Pope_UI(kind)
	local status = nil;

	if kind == "crusade" then
		status = Get_Crusade_Request_Pope_College(cm:get_local_faction());
	else
		status = Get_Pope_Assassination_Pope_College(cm:get_local_faction());
	end

	if not status.allowed then
		return Get_Reason_Text_Pope_UI(status), status;
	elseif COLLEGE_SELECTED_CARDINAL ~= COLLEGE_POPE_SELECTION then
		return COLLEGE_UI_TEXT["select_pope_first"], status;
	end

	return nil, status;
end

-- The tooltip of Call a Crusade or Assassinate the Pope (what it does or risks, and why it can't be used now), and its status.
function Get_Pope_Action_Tooltip_Pope_UI(kind)
	local reason, status = Get_Pope_Action_Reason_Pope_UI(kind);
	local tooltip = COLLEGE_UI_TEXT["crusade_tooltip"];

	if kind == "assassinate" then
		local failure = string.format(COLLEGE_UI_TEXT["assassinate_failure"], status.favour, status.relations, status.years);

		if status.excommunication > 0 then
			failure = failure..string.format(COLLEGE_UI_TEXT["assassinate_excommunication"], status.excommunication);
		end

		if status.severity == "mild" then
			failure = failure..COLLEGE_UI_TEXT["assassinate_mild"];
		end

		local low, high = POPE_ASSASSINATION_AGENT_MIN_LEVEL, POPE_ASSASSINATION_AGENT_HIGH_LEVEL;

		tooltip = string.format(COLLEGE_UI_TEXT["assassinate_tooltip"], Get_Pope_Name_Pope_UI(), status.chance, POPE_ASSASSINATION_CHANCE_PER_REGION, status.regions,
			POPE_ASSASSINATION_CHANCE_PER_ASSASSIN, low, high - 1, status.assassins, POPE_ASSASSINATION_CHANCE_PER_HIGH_ASSASSIN, high, status.assassins_high,
			POPE_ASSASSINATION_CHANCE_PER_SPY, low, high - 1, status.spies, POPE_ASSASSINATION_CHANCE_PER_HIGH_SPY, high, status.spies_high,
			POPE_ASSASSINATION_MAX_CHANCE, failure);
	end

	return Add_Reason_Pope_UI(tooltip, reason), status;
end

-- Why an action can't be done: its reason's text (for a crusade, with the turns still to wait after the last one).
function Get_Reason_Text_Pope_UI(status)
	if status.reason == "crusade_wait" then
		return string.format(COLLEGE_UI_TEXT["crusade_wait"], status.wait);
	end

	return COLLEGE_UI_TEXT[status.reason];
end

function Get_College_Action_Tooltip_Pope_UI(kind)
	local player_faction_name = cm:get_local_faction();

	if COLLEGE_SELECTED_CARDINAL == COLLEGE_POPE_SELECTION and kind ~= "unseat" then
		local pope_status = Get_Pope_Approach_Pope_College(player_faction_name, kind);
		local pope_tooltip = "";

		if kind == "gifts" then
			pope_tooltip = string.format(COLLEGE_UI_TEXT["pope_gifts_tooltip"], Get_Pope_Name_Pope_UI(), pope_status.cost, pope_status.chance, POPE_BRIBE_FAVOUR_LOSS);
		else
			pope_tooltip = string.format(COLLEGE_UI_TEXT["pope_pressure_tooltip"], Get_Pope_Name_Pope_UI(), pope_status.regions, pope_status.chance, POPE_THREAT_CHANCE_PER_REGION,
				POPE_THREAT_MAX_CHANCE, pope_status.excommunication);
		end

		if not pope_status.allowed then
			pope_tooltip = Add_Reason_Pope_UI(pope_tooltip, Get_Reason_Text_Pope_UI(pope_status));
		end

		return pope_tooltip;
	end

	local status = Get_Approach_Pope_College(player_faction_name, COLLEGE_SELECTED_CARDINAL, kind);
	local cardinal = COLLEGE_OF_CARDINALS[COLLEGE_SELECTED_CARDINAL or ""];
	local tooltip = "";

	if not cardinal then
		-- (Force Him Out is hidden until a cardinal is selected.)
		tooltip = COLLEGE_UI_TEXT[kind.."_tooltip_none"] or "";
	elseif kind == "gifts" then
		local scandal = "";

		if cardinal.nature == "pious" or cardinal.nature == "stern" then
			scandal = COLLEGE_UI_TEXT["gifts_scandal"];
		end

		tooltip = string.format(COLLEGE_UI_TEXT["gifts_tooltip"], cardinal.name, status.cost, status.chance, status.pension, scandal);
	elseif kind == "unseat" then
		tooltip = string.format(COLLEGE_UI_TEXT["unseat_tooltip"], cardinal.name, status.chance, COLLEGE_OF_CARDINALS_UNSEAT_MAX_CHANCE,
			(cardinal.cqi ~= "") and COLLEGE_UI_TEXT["unseat_priest"] or "");
	else
		tooltip = string.format(COLLEGE_UI_TEXT["pressure_tooltip"], cardinal.name, Get_Region_Text_Pope_UI(cardinal.home), status.chance, status.pension);
	end

	if cardinal and status.hold > 0 then
		tooltip = tooltip..string.format(COLLEGE_UI_TEXT["realm_hold"], Get_DFN_Localisation(cardinal.support),
			cm:model():world():faction_by_key(cardinal.support):region_list():num_items(), status.hold);
	end

	if not status.allowed then
		tooltip = Add_Reason_Pope_UI(tooltip, Get_Reason_Text_Pope_UI(status));
	end

	return tooltip;
end

-- Returns true if the click belonged to the College panel's selection or actions. Errors are logged instead of stopping the click.
function OnComponentLClickUp_College_Pope_UI(context)
	local ok, handled = pcall(Click_College_Pope_UI, tostring(context.string));

	if not ok then
		Log_Conclave("UI ERROR (College panel click on "..tostring(context.string).."): "..tostring(handled));
		return true;
	end

	return handled;
end

-- Works from the clicked component's id only. A row's texts and flag let clicks through, so a click anywhere on a cardinal arrives as
-- "college_row_<cardinal id>". (The selection used to look the row up through context.component, and never got as far as selecting in game.)
function Click_College_Pope_UI(id)
	if id == "button_cardinal_crusade" or id == "button_cardinal_crusade_off" then
		local reason = Get_Pope_Action_Reason_Pope_UI("crusade");

		if not reason and cm:is_multiplayer() then
			reason = College_MP_Reason_Pope_UI();
		end

		if reason then
			Update_College_Actions_Pope_UI(reason);
		else
			cm:add_time_trigger("Pope_Crusade_Open", 0.1);
		end

		return true;
	end

	if id == "button_cardinal_assassinate" or id == "button_cardinal_assassinate_off" then
		local reason = Get_Pope_Action_Reason_Pope_UI("assassinate");

		if reason then
			Update_College_Actions_Pope_UI(reason);
			return true;
		end

		if cm:is_multiplayer() then
			College_Send_Pope_UI("college_assassinate", {pope = tostring(CURRENT_POPE)});
			return true;
		end

		local pope_name = Get_Pope_Name_Pope_UI();
		local outcome = Assassinate_Pope_Pope_College(cm:get_local_faction());

		if outcome then
			local text_key = "outcome_assassinate_"..(outcome.success and "won" or (outcome.excommunicated and "excommunicated" or "failed"));

			if COLLEGE_SELECTED_CARDINAL == COLLEGE_POPE_SELECTION and outcome.success then
				COLLEGE_SELECTED_CARDINAL = nil;
			end

			Populate_College_Panel_Pope_UI(UIComponent(cm:ui_root():Find("college_of_cardinals_panel")));
			Update_College_Actions_Pope_UI(string.format(COLLEGE_UI_TEXT[text_key], pope_name));
		end

		return true;
	end

	-- The Pope's own buttons (coloured or grey), or a cardinal's one clicked while the Pope is selected.
	if id == "button_pope_gifts" or id == "button_pope_gifts_off" or id == "button_pope_pressure" or id == "button_pope_pressure_off"
		or ((Is_Approach_Button_Pope_UI(id, "gifts") or Is_Approach_Button_Pope_UI(id, "pressure")) and COLLEGE_SELECTED_CARDINAL == COLLEGE_POPE_SELECTION) then
		local kind = Is_Approach_Button_Pope_UI(id, "gifts") and "gifts" or "pressure";
		local status = Get_Pope_Approach_Pope_College(cm:get_local_faction(), kind);

		if not status.allowed then
			Update_College_Actions_Pope_UI(COLLEGE_UI_TEXT[status.reason]);
			return true;
		end

		if cm:is_multiplayer() then
			College_Send_Pope_UI("college_pope", {kind = kind, pope = tostring(CURRENT_POPE)});
			return true;
		end

		local pope_name = Get_Pope_Name_Pope_UI();
		local outcome = Approach_Pope_Pope_College(cm:get_local_faction(), kind);

		if outcome then
			local text_key = "outcome_pope_"..kind.."_"..(outcome.success and "won" or "refused");

			if outcome.excommunicated then
				text_key = "outcome_pope_pressure_excommunicated";
			end

			Populate_College_Panel_Pope_UI(UIComponent(cm:ui_root():Find("college_of_cardinals_panel")));
			Update_College_Actions_Pope_UI(string.format(COLLEGE_UI_TEXT[text_key], pope_name));
		end

		return true;
	end

	if COLLEGE_POPE_COMPONENTS[id] then
		Mark_Selected_Row_Pope_UI(COLLEGE_SELECTED_CARDINAL, false);
		COLLEGE_SELECTED_CARDINAL = COLLEGE_POPE_SELECTION;
		Mark_Selected_Row_Pope_UI(COLLEGE_POPE_SELECTION, true);
		Log_Conclave("UI: the Pope selected.");
		Update_College_Actions_Pope_UI(string.format(COLLEGE_UI_TEXT["pope_selected"], Get_Pope_Name_Pope_UI()));
		return true;
	end

	local cardinal_action = {["button_cardinal_gifts"] = "gifts", ["button_cardinal_gifts_off"] = "gifts", ["button_cardinal_pressure"] = "pressure",
		["button_cardinal_pressure_off"] = "pressure", ["button_cardinal_unseat"] = "unseat", ["button_cardinal_unseat_off"] = "unseat"};

	if cardinal_action[id] then
		local kind = cardinal_action[id];
		local player_faction_name = cm:get_local_faction();
		local cardinal = COLLEGE_OF_CARDINALS[COLLEGE_SELECTED_CARDINAL or ""];
		local status = Get_Approach_Pope_College(player_faction_name, COLLEGE_SELECTED_CARDINAL, kind);

		if not status.allowed then
			Update_College_Actions_Pope_UI(COLLEGE_UI_TEXT[status.reason]);
			return true;
		end

		if cm:is_multiplayer() then
			College_Send_Pope_UI("college_approach", {cardinal = COLLEGE_SELECTED_CARDINAL, kind = kind});
			return true;
		end

		local outcome = Approach_Cardinal_Pope_College(player_faction_name, COLLEGE_SELECTED_CARDINAL, kind);

		if outcome and cardinal then
			local text_key = "outcome_"..kind.."_"..(outcome.success and "won" or "refused");

			if kind == "gifts" and not outcome.success and outcome.scandal then
				text_key = "outcome_gifts_scandal";
			elseif outcome.unseated then
				-- He has left the College: nobody is selected now.
				COLLEGE_SELECTED_CARDINAL = nil;
			end

			Populate_College_Panel_Pope_UI(UIComponent(cm:ui_root():Find("college_of_cardinals_panel")));
			Update_College_Actions_Pope_UI(string.format(COLLEGE_UI_TEXT[text_key], cardinal.name));
		end

		return true;
	end

	local row = string.match(id, "^college_row_(.+)$");

	if row and COLLEGE_OF_CARDINALS[row] then
		local cardinal = COLLEGE_OF_CARDINALS[row];
		local previous = COLLEGE_SELECTED_CARDINAL;

		COLLEGE_SELECTED_CARDINAL = row;
		Log_Conclave("UI: cardinal "..cardinal.name.." ("..row..") selected.");
		Mark_Selected_Row_Pope_UI(previous, false);
		Mark_Selected_Row_Pope_UI(row, true);
		Update_College_Actions_Pope_UI(string.format(COLLEGE_UI_TEXT["selected"], cardinal.name, Get_Nature_Text_Pope_UI(cardinal.nature)));
		return true;
	end

	return false;
end

-- result = nil: the election is waiting for the player's vote. Otherwise shows the result of Hold_Conclave_Pope_College.
-- Returns false if the panel couldn't be built.
function Open_Conclave_Panel_Pope_UI(result)
	CloseCollegeOfCardinalsPanel(false);

	local ok, err = pcall(Build_Conclave_Panel_Pope_UI, result);

	if not ok then
		Log_Conclave("UI ERROR (Conclave panel): "..tostring(err));
		Remove_Conclave_Panel_Pope_UI();
		return false;
	end

	return true;
end

function Remove_Conclave_Panel_Pope_UI()
	local holder = cm:ui_root():Find("pope_conclave_holder");

	if holder then
		UIComponent(holder):DestroyChildren();
	end

	POPE_ELECTION_PANEL_OPEN = false;
	CONCLAVE_PANEL_RESULT = nil;
	CONCLAVE_SELECTED_ROW = nil;
	CONCLAVE_PANEL_MP_VOTE = false;
	CONCLAVE_PANEL_PARTIES = {};
	CRUSADE_PANEL_OPEN = false;
	CRUSADE_SELECTED_ROW = nil;
end

function Get_Conclave_Result_Text_Pope_UI(result)
	local player_faction_name = cm:get_local_faction();
	local text = "";

	if result.vacant and result.locked_in then
		text = COLLEGE_UI_TEXT["result_tied"];
	elseif result.vacant then
		text = string.format(COLLEGE_UI_TEXT["result_vacant"], result.needed or 0, result.total_votes or 0);
	else
		text = string.format(COLLEGE_UI_TEXT["result_rome"], result.curia.name, Name_Pope_College(result.pope_name));
	end

	if result.winning_member then
		local pope_name = Name_Pope_College(result.pope_name);
		local votes = 0;

		if result.winner > 0 then
			votes = result.votes[result.winner];
		end

		text = string.format(COLLEGE_UI_TEXT["result_outsider"], result.winning_member.name, Get_Support_Text_Pope_UI(result.winning_member.support), votes, pope_name);

		if result.winning_member.support == player_faction_name then
			text = text..COLLEGE_UI_TEXT["result_ours"];
		elseif result.backed_winner then
			text = text..COLLEGE_UI_TEXT["result_backed"];
		end
	end

	if result.locked_in and not result.vacant then
		text = text..COLLEGE_UI_TEXT["result_locked_in"];
	end

	if result.player_votes == 0 then
		text = text..COLLEGE_UI_TEXT["result_no_votes"];
	elseif (result.deserted or 0) > 0 then
		text = text..string.format(COLLEGE_UI_TEXT["result_deserted"], result.deserted);
	end

	return text;
end

function Build_Conclave_Panel_Pope_UI(result)
	local panel_uic = Create_Election_Panel_Pope_UI();
	local voting = (result == nil);
	local mp_vote = voting and cm:is_multiplayer();
	local roman_name = CONCLAVE_PENDING_NAME;
	local roman_age = CONCLAVE_PENDING_AGE;
	local curia = nil;
	local parties = nil;
	local members = nil;
	local player_votes = 0;
	local late_pope = CONCLAVE_PENDING_LATE_POPE;

	POPE_ELECTION_PANEL_OPEN = true;
	CONCLAVE_PANEL_RESULT = result;
	CONCLAVE_PANEL_MP_VOTE = mp_vote;

	if mp_vote then
		local papacy = cm:model():world():faction_by_key(PAPAL_STATES_KEY);

		roman_name = CONCLAVE_VACANCY_NAME;
		roman_age = CONCLAVE_VACANCY_AGE;

		if papacy and papacy:has_faction_leader() then
			late_pope = papacy:faction_leader():get_forename();
		end

		members, parties = Peek_Conclave_Candidates_Pope_College();
		CONCLAVE_PANEL_PARTIES = parties;
		curia = Get_Curia_Candidate_Pope_College(CURRENT_POPE, roman_name);
		player_votes = Count_Faction_Votes_Pope_College(cm:get_local_faction());
	elseif voting then
		members, parties = Get_Conclave_Candidates_Pope_College();
		curia = Get_Curia_Candidate_Pope_College(CURRENT_POPE, roman_name);
		player_votes = Count_Faction_Votes_Pope_College(cm:get_local_faction());
	else
		roman_name = result.roman_name;
		curia = result.curia;
		parties = result.parties;
		player_votes = result.player_votes;
		late_pope = result.late_pope;
	end

	Set_Text_Pope_UI(panel_uic, "tx_preferati", voting and COLLEGE_UI_TEXT["candidates"] or COLLEGE_UI_TEXT["results"]);

	if voting then
		local vote_text = (CONCLAVE_BALLOTS > 0) and COLLEGE_UI_TEXT["vote_text_again"] or COLLEGE_UI_TEXT["vote_text"];

		Set_Text_Pope_UI(panel_uic, "dy_pope_name", COLLEGE_UI_TEXT["sede_vacante"]);
		local pledged = Count_Pledged_Votes_Pope_College();

		vote_text = string.format(vote_text, Name_Pope_College(late_pope), player_votes, #members, Get_Votes_Needed_Pope_College(#members));

		if pledged > 0 then
			vote_text = vote_text..string.format(COLLEGE_UI_TEXT["vote_pledged"], pledged);
		end

		Set_Text_Pope_UI(panel_uic, "textpanel", vote_text);
	else
		Set_Text_Pope_UI(panel_uic, "dy_pope_name", result.vacant and COLLEGE_UI_TEXT["sede_vacante"] or COLLEGE_UI_TEXT["habemus_papam"]);
		Set_Text_Pope_UI(panel_uic, "textpanel", Get_Conclave_Result_Text_Pope_UI(result));
	end

	local list_box_uic = Find_UI_Pope(panel_uic, "list_box");

	list_box_uic:DestroyChildren();

	if voting then
		-- Row 1 is the Curia's candidate (choice 0), the next rows the realms' candidates (up to COLLEGE_OF_CARDINALS_MAX_PARTY_CANDIDATES), each with a tick.
		local rows = {};

		rows[1] = Add_Cardinal_Row_Pope_UI(list_box_uic, "conclave_row_1", PAPAL_STATES_KEY, curia.name, COLLEGE_UI_TEXT["curia"], curia.age or roman_age,
			Get_Nature_Text_Pope_UI(curia.nature), COLLEGE_UI_TEXT["rank_rome"]);

		for i = 1, #parties do
			local candidate = parties[i].candidate;

			rows[i + 1] = Add_Cardinal_Row_Pope_UI(list_box_uic, "conclave_row_"..tostring(i + 1), candidate.support, candidate.name, Get_Support_Text_Pope_UI(candidate.support),
				candidate.age, Get_Nature_Text_Pope_UI(candidate.nature), Get_Member_Rank_Text_Pope_UI(candidate));
		end

		list_box_uic:Layout();
		Add_Row_Ticks_Pope_UI(list_box_uic, rows, "button_vote_", COLLEGE_UI_TEXT["vote_tooltip"]);
	else
		-- Only the tally: one line per candidate, most votes first, with a row of flags (one per vote) under it.
		local entries = {{index = 0, name = curia.name, faction_text = COLLEGE_UI_TEXT["curia"]}};

		for i = 1, #parties do
			table.insert(entries, {index = i, name = parties[i].candidate.name, faction_text = Get_Support_Text_Pope_UI(parties[i].faction)});
		end

		table.sort(entries, function(a, b)
			local votes_a = result.votes[a.index] or 0;
			local votes_b = result.votes[b.index] or 0;

			if votes_a ~= votes_b then
				return votes_a > votes_b;
			end

			return a.index < b.index;
		end);

		for i = 1, #entries do
			local votes = result.votes[entries[i].index] or 0;
			local line = string.format(COLLEGE_UI_TEXT["result_line"], tostring(entries[i].name), entries[i].faction_text, votes);

			if votes == 1 then
				line = string.format(COLLEGE_UI_TEXT["result_line_one"], tostring(entries[i].name), entries[i].faction_text);
			end

			if result.winner == entries[i].index then
				line = line..COLLEGE_UI_TEXT["elected_suffix"];
			end

			list_box_uic:CreateComponent("result_line_"..tostring(i), "UI/new/tx_votes");
			UIComponent(list_box_uic:Find("result_line_"..tostring(i))):SetStateText(line);
			list_box_uic:CreateComponent("result_flags_"..tostring(i), "UI/new/tx_votes");
			UIComponent(list_box_uic:Find("result_flags_"..tostring(i))):SetStateText("");
		end

		list_box_uic:Layout();

		for i = 1, #entries do
			local flags_uicX, flags_uicY = UIComponent(list_box_uic:Find("result_flags_"..tostring(i))):Position();

			for j, faction_name in ipairs(result.voter_factions[entries[i].index] or {}) do
				local flag_id = "vote_flag_"..tostring(entries[i].index).."_"..tostring(j);

				list_box_uic:CreateComponent(flag_id, "UI/new/faction_flags/"..Get_Flag_Key_Pope_UI(faction_name).."_flag_small");

				local flag_uic = UIComponent(list_box_uic:Find(flag_id));

				flag_uic:SetMoveable(true);
				flag_uic:MoveTo(flags_uicX + (25 * (j - 1)), flags_uicY);
				flag_uic:SetMoveable(false);
				flag_uic:SetInteractive(false);
			end
		end
	end

	-- Voting: Confirm (the ticked candidate) and Decline (our cardinals vote for our own candidate). Result: only Accept (close).
	local button_set_uic = Set_Visible_Pope_UI(panel_uic, "button_set", true);
	local accept_decline_uic = Set_Visible_Pope_UI(panel_uic, "accept_decline", voting);
	local accept_uic = Set_Visible_Pope_UI(panel_uic, "accept", not voting);

	CONCLAVE_SELECTED_ROW = nil;

	if accept_decline_uic then
		Set_Visible_Pope_UI(accept_decline_uic, "button_accept", voting);
		Set_Visible_Pope_UI(accept_decline_uic, "button_decline", voting);
	end

	if accept_uic then
		Set_Visible_Pope_UI(accept_uic, "button_accept", not voting);
	end

	panel_uic:LockPriority(60);
	Log_Conclave("UI: Conclave panel shown ("..(voting and "vote" or "result")..", "..tostring(#parties).." candidates besides the Curia's, player has "..tostring(player_votes).." votes).");
end

-- Whether a clicked component is part of the Conclave or crusade panel (both are a pope_election_panel), not another panel's button of the same name.
function Is_In_Election_Panel_Pope_UI(component)
	local uic = UIComponent(component);

	for i = 1, 15 do
		if uic:Id() == "pope_election_panel" then
			return true;
		end

		local parent = uic:Parent();

		if not parent then
			return false;
		end

		uic = UIComponent(parent);
	end

	return false;
end

-- Holds the waiting election with the player's choice (nil = his cardinals vote for his own candidate) and schedules the result.
function Cast_Conclave_Vote_Pope_UI(row)
	if CONCLAVE_PENDING_NAME == "" then
		Log_Conclave("UI: no election is waiting for a vote.");
		return;
	end

	local choice = nil;

	if row then
		choice = row - 1;
	end

	local ok, result = pcall(Resolve_Pending_Conclave_Pope_College, choice);

	if not ok then
		Log_Conclave("UI ERROR (casting the vote): "..tostring(result));
		return;
	end

	CONCLAVE_PANEL_RESULT = result;

	if result then
		cm:add_time_trigger("Pope_Conclave_Show_Result", 0.1);
	end
end

function Send_Conclave_Vote_MP_Pope_UI(row)
	local party = CONCLAVE_PANEL_PARTIES[row - 1];
	local candidate = (row == 1) and "curia" or (party and party.candidate.key);

	if candidate and Send_Conclave_Vote_Pope_College(candidate) then
		Log_Conclave("UI: vote for "..candidate.." sent.");
		cm:add_time_trigger("Pope_Conclave_Close", 0.1);
	else
		Log_Conclave("UI: the vote for row "..tostring(row).." was not sent.");
	end
end

-- Returns true if the click belonged to the Conclave panel. The panel is rebuilt or closed by time trigger, not inside its own click.
-- Voting: tick a candidate, then Confirm (button_accept in accept_decline); Decline lets our cardinals vote for our own candidate.
function OnComponentLClickUp_Conclave_Pope_UI(context)
	local id = tostring(context.string);
	local row = tonumber(string.match(id, "^button_vote_(%d+)$") or "");
	local mp_vote = (CONCLAVE_PANEL_MP_VOTE == true and CONCLAVE_PANEL_RESULT == nil);
	local waiting = mp_vote or (CONCLAVE_PENDING_NAME ~= "" and CONCLAVE_PANEL_RESULT == nil);

	if row then
		Log_Conclave("UI: tick "..tostring(row).." clicked (waiting for a vote: "..tostring(waiting)..").");

		if waiting then
			CONCLAVE_SELECTED_ROW = row;
			Untick_Other_Rows_Pope_UI("button_vote_", 1 + COLLEGE_OF_CARDINALS_MAX_PARTY_CANDIDATES, row);
		end

		return true;
	elseif id == "button_decline" and Is_In_Election_Panel_Pope_UI(context.component) then
		if mp_vote then
			Log_Conclave("UI: player declines to direct his cardinals.");
			cm:add_time_trigger("Pope_Conclave_Close", 0.1);
		elseif waiting then
			Log_Conclave("UI: player declines to direct his cardinals.");
			Cast_Conclave_Vote_Pope_UI(nil);
		end

		return true;
	elseif id == "button_accept" and Is_In_Election_Panel_Pope_UI(context.component) then
		if waiting then
			local selected_row, states = Get_Ticked_Row_Pope_UI("button_vote_", 1 + COLLEGE_OF_CARDINALS_MAX_PARTY_CANDIDATES, CONCLAVE_SELECTED_ROW);

			Log_Conclave("UI: vote button states:"..states.." (last clicked "..tostring(CONCLAVE_SELECTED_ROW)..")");

			if selected_row then
				Log_Conclave("UI: player confirms his vote for row "..tostring(selected_row)..".");

				if mp_vote then
					Send_Conclave_Vote_MP_Pope_UI(selected_row);
				else
					Cast_Conclave_Vote_Pope_UI(selected_row);
				end
			else
				Log_Conclave("UI: Confirm clicked with no candidate ticked.");
			end
		else
			cm:add_time_trigger("Pope_Conclave_Close", 0.1);
		end

		return true;
	end

	return false;
end

------------------------------------------------
------------ Undermine Papal Favour ------------
------------------------------------------------
-- The game offers the spy action Undermine Papal Favour against any settlement, but mechanics_pope_favour.lua takes no favour when the
-- owner's favour can't fall: the Papal States, a non-Catholic realm and the other cases of Get_Spy_Papal_Problem_Pope. So that the
-- player's spy isn't sent on a pointless mission (the game charges the action's gold, 2026-11-24), its button in the spy's action panel
-- is greyed out there, with the reason as its tooltip. The target is the settlement nearest the spy, who stands next to it when the panel
-- opens. If the panel isn't laid out as expected, nothing is changed and the attempt takes no favour.
SPY_PAPAL_UI_PANEL = "agent_options";
SPY_PAPAL_UI_ACTION_NAME = "Undermine Papal Favour"; -- The action's on-screen name (dy_method_name).
SPY_PAPAL_UI_ICON_STATES = {authority = true, command = true}; -- icon_method states of an authority action.
SPY_PAPAL_UI_RECHECKS = {0.1, 0.4, 1.0}; -- Seconds after the panel opens: the game fills it in after the event, and may redraw it.
SPY_PAPAL_UI_TOOLTIPS = {
	["papacy"] = "The Holy See cannot be turned against itself.",
	["not_catholic"] = "This realm does not answer to Rome, so it has no papal favour to lose.",
	["excommunicated"] = "This realm is already cut off from the Church and has no papal favour left to lose.",
	["backed"] = "The Pope supports this realm's cause, and while he reigns its papal favour cannot fall.",
	["no_pope"] = "With the Papacy gone, no realm has papal favour to lose."
};
SPY_PAPAL_UI_SPY_CQI = nil; -- The player's spy selected last.
SPY_PAPAL_UI_OPEN = false;

function Add_Spy_Papal_UI_Listeners()
	if cm:is_multiplayer() then
		return; -- The action itself is single player only (Add_Pope_Favour_Listeners).
	end

	cm:add_listener(
		"CharacterSelected_Spy_Papal_UI",
		"CharacterSelected",
		true,
		function(context) CharacterSelected_Spy_Papal_UI(context) end,
		true
	);
	cm:add_listener(
		"PanelOpenedCampaign_Spy_Papal_UI",
		"PanelOpenedCampaign",
		function(context) return context.string == SPY_PAPAL_UI_PANEL end,
		function(context) PanelOpenedCampaign_Spy_Papal_UI(context) end,
		true
	);
	cm:add_listener(
		"PanelClosedCampaign_Spy_Papal_UI",
		"PanelClosedCampaign",
		function(context) return context.string == SPY_PAPAL_UI_PANEL end,
		function(context) SPY_PAPAL_UI_OPEN = false end,
		true
	);
end

function CharacterSelected_Spy_Papal_UI(context)
	local character = context:character();

	if character:character_type("spy") and character:faction():name() == cm:get_local_faction() then
		SPY_PAPAL_UI_SPY_CQI = character:cqi();
	else
		SPY_PAPAL_UI_SPY_CQI = nil;
	end
end

function PanelOpenedCampaign_Spy_Papal_UI(context)
	SPY_PAPAL_UI_OPEN = true;

	for i = 1, #SPY_PAPAL_UI_RECHECKS do
		cm:callback(function() if SPY_PAPAL_UI_OPEN then Check_Spy_Papal_UI() end end, SPY_PAPAL_UI_RECHECKS[i]);
	end
end

-- The faction whose settlement the selected spy targets and why Undermine Papal Favour can't work there, or nil if it can (or the spy or
-- target is unknown). Returns problem, target faction name, region name.
function Get_Spy_Papal_UI_Target()
	if not SPY_PAPAL_UI_SPY_CQI then
		return nil;
	end

	local spy = cm:model():character_for_command_queue_index(SPY_PAPAL_UI_SPY_CQI);

	if not spy or spy:is_null_interface() then
		return nil;
	end

	local region = FindClosestRegion(spy:logical_position_x(), spy:logical_position_y(), "none");

	if not region or region:is_null_interface() then
		return nil;
	end

	local target_name = region:owning_faction():name();

	if target_name == spy:faction():name() then
		return nil; -- The player's own settlement: its actions are other ones.
	end

	return Get_Spy_Papal_Problem_Pope(target_name), target_name, region:name();
end

-- Greys out Undermine Papal Favour in the open spy action panel when its target can't lose favour.
function Check_Spy_Papal_UI()
	local problem, target_name, region_name = Get_Spy_Papal_UI_Target();

	if not problem then
		return;
	end

	local panel = Find_UI_Pope(cm:ui_root(), SPY_PAPAL_UI_PANEL);

	if not panel then
		return;
	end

	local blocked = Block_Spy_Papal_UI(panel, SPY_PAPAL_UI_ACTION_NAME.."||"..(SPY_PAPAL_UI_TOOLTIPS[problem] or ""));

	Log_Conclave("SPY PAPAL INTRIGUE UI: target "..tostring(target_name).." ("..tostring(region_name).."), "..problem..", "..
		tostring(blocked).." button(s) greyed out.");
end

-- Every button_method under uic whose action is Undermine Papal Favour (by its name, or failing that by its authority icon) is made
-- inactive with the tooltip. Returns how many it changed.
function Block_Spy_Papal_UI(uic, tooltip)
	local count = 0;

	for i = 0, uic:ChildCount() - 1 do
		local child = UIComponent(uic:Find(i));

		if child:Id() == "button_method" and Is_Spy_Papal_Method_UI(child) then
			if child:CurrentState() ~= "inactive" then
				child:SetState("inactive");
			end

			child:SetTooltipText(tooltip);
			count = count + 1;
		else
			count = count + Block_Spy_Papal_UI(child, tooltip);
		end
	end

	return count;
end

function Is_Spy_Papal_Method_UI(button)
	local name = button:Find("dy_method_name");

	if name then
		local text = UIComponent(name):GetStateText();

		if text and text ~= "" then
			return string.find(text, SPY_PAPAL_UI_ACTION_NAME, 1, true) ~= nil;
		end
	end

	local icon = button:Find("icon_method");

	return icon ~= nil and SPY_PAPAL_UI_ICON_STATES[UIComponent(icon):CurrentState()] == true;
end

------------------------------------------------
---------------- Saving/Loading ----------------
------------------------------------------------
cm:register_saving_game_callback(
	function(context)
		SaveTable(context, CHARACTERS_ON_CRUSADE, "CHARACTERS_ON_CRUSADE");
	end
);

cm:register_loading_game_callback(
	function(context)
		CHARACTERS_ON_CRUSADE = LoadTableNumbers(context, "CHARACTERS_ON_CRUSADE");
	end
);
