----------------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------------
--
-- 	MEDIEVAL KINGDOMS 1212 - MECHANICS: AGENT STARTING SKILL POINTS
--
----------------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------------
-- Spies, priests and assassins start with 2 skill points to assign, so the player picks each new agent's first ability.
-- The culture skill trees give no free action skills, so without these points a new agent has no action and can never
-- earn experience. Each new agent gets exactly the experience of its first rank: the first row for spy, dignitary and
-- champion in character_experience_skill_tiers is 8 experience for 2 skill points. The AI spends its agents' unspent
-- points itself on its own turns, on random skills it can take. Agents already on the map get the same when a new
-- campaign starts. A rank check makes it once per agent.
--
-- Test log (LOG and TEST builds only): MK1212_agent_skills_log.txt in the game folder lists every AI agent that gets the
-- points, then at the start of each of the next rounds its rank and which tree skills it has bought.

AGENT_START_TYPES = {"spy", "dignitary", "champion"};
AGENT_START_EXPERIENCE = 8;

AGENT_SKILLS_LOG_ENABLED = false;
AGENT_SKILLS_LOG_ROUNDS = 3; -- Each watched AI agent is reported at the start of this many rounds.
AGENT_SKILLS_WATCH = {}; -- Watched AI agents, oldest first: {cqi, faction, type, reports}. Not saved: a test log only.
AGENT_SKILLS_ARTS = {"w", "e", "m", "n", "a"}; -- The art styles of the culture skill trees.
AGENT_SKILLS_TREE = { -- Agent type -> key part and tree skills: 13 for spies and priests (Papal Intrigue, Papal Favour), 12 for assassins.
	spy = {"spy", {"surveillance", "local_agents", "subterfuge", "smuggler", "eyes_and_ears", "black_market", "arsonist", "sabotage", "determined", "sapping", "tracking", "misdirection", "papal_intrigue"}},
	dignitary = {"priest", {"prejudice", "rhetoric", "practice", "belief", "dogma", "damnation", "spiritual_leadership", "eyes_ears", "pessimism", "justice", "provocation", "conviction", "papal_favour"}},
	champion = {"assassin", {"assassin", "thugs", "determined", "terror", "assault_unit", "opportunism", "provision", "fear", "training", "coercion", "practice", "bodyguard"}}
};

AGENT_SKILLS_PENDING = {};
AGENT_SKILLS_EXISTING_DONE = false;

function Add_Agent_Skills_Listeners()
	cm:add_listener(
		"CharacterCreated_Agent_Skills",
		"CharacterCreated",
		true,
		function(context)
			if cm:is_multiplayer() then
				Queue_Agent_Start_Points(context:character());
			else
				Give_Agent_Start_Points(context:character());
			end
		end,
		true
	);

	if cm:is_multiplayer() then
		cm:add_listener(
			"FactionTurnStart_Agent_Skills_MP",
			"FactionTurnStart",
			function(context) return context:faction():is_human() end,
			function(context) Give_Pending_Agent_Start_Points() end,
			true
		);
	end

	if AGENT_SKILLS_LOG_ENABLED then
		cm:add_listener(
			"FactionTurnStart_Agent_Skills_Log",
			"FactionTurnStart",
			function(context) return context:faction():is_human() end,
			function(context) Report_Agent_Skills_Log() end,
			true
		);
	end

	if cm:is_new_game() and not cm:is_multiplayer() then
		Give_Start_Points_To_Existing_Agents();
	end
end

-- The agent type of a spy, priest or assassin, or nil.
function Agent_Start_Type(character)
	for i = 1, #AGENT_START_TYPES do
		if character:character_type(AGENT_START_TYPES[i]) then
			return AGENT_START_TYPES[i];
		end
	end

	return nil;
end

-- A spy, priest or assassin who has not reached his first rank yet (rank() is the experience tier plus 1).
function Agent_Needs_Start_Points(character)
	if character:is_null_interface() or character:rank() ~= 1 then
		return false;
	end

	return Agent_Start_Type(character) ~= nil;
end

function Give_Agent_Start_Points(character)
	if Agent_Needs_Start_Points(character) then
		cm:add_agent_experience("character_cqi:"..character:cqi(), AGENT_START_EXPERIENCE);
		Watch_Agent_Skills_Log(character);
	end
end

function Give_Start_Points_To_Existing_Agents()
	local faction_list = cm:model():world():faction_list();
	local given = 0;

	for i = 0, faction_list:num_items() - 1 do
		local character_list = faction_list:item_at(i):character_list();

		for j = 0, character_list:num_items() - 1 do
			if Agent_Needs_Start_Points(character_list:item_at(j)) then
				given = given + 1;
			end

			Give_Agent_Start_Points(character_list:item_at(j));
		end
	end

	Log_Agent_Skills("new campaign: "..tostring(given).." agents already on the map got their 2 starting points");
end

function Queue_Agent_Start_Points(character)
	if Agent_Needs_Start_Points(character) and not HasValue(AGENT_SKILLS_PENDING, character:cqi()) then
		table.insert(AGENT_SKILLS_PENDING, character:cqi());
	end
end

function Give_Pending_Agent_Start_Points()
	local pending = AGENT_SKILLS_PENDING;

	AGENT_SKILLS_PENDING = {};

	if not AGENT_SKILLS_EXISTING_DONE then
		AGENT_SKILLS_EXISTING_DONE = true;
		Give_Start_Points_To_Existing_Agents();
		return;
	end

	for i = 1, #pending do
		local character = cm:model():character_for_command_queue_index(pending[i]);

		if character then
			Give_Agent_Start_Points(character);
		end
	end
end

cm:register_saving_game_callback(
	function(context)
		SaveTable(context, AGENT_SKILLS_PENDING, "AGENT_SKILLS_PENDING");
		cm:save_value("AGENT_SKILLS_EXISTING_DONE", AGENT_SKILLS_EXISTING_DONE, context);
	end
);

cm:register_loading_game_callback(
	function(context)
		AGENT_SKILLS_PENDING = LoadTableNumbers(context, "AGENT_SKILLS_PENDING");
		AGENT_SKILLS_EXISTING_DONE = cm:load_value("AGENT_SKILLS_EXISTING_DONE", false, context);
	end
);

---------------------------------------------------------------- test log
function Log_Agent_Skills(text)
	if not AGENT_SKILLS_LOG_ENABLED then
		return;
	end

	local logfile = io.open("MK1212_agent_skills_log.txt", "a");

	if logfile then
		logfile:write("[turn "..tostring(cm:model():turn_number()).."] "..text.."\n");
		logfile:close();
	end
end

-- Notes a new AI agent that was just given its points, with its rank straight after (the experience may only count a moment later).
function Watch_Agent_Skills_Log(character)
	if not AGENT_SKILLS_LOG_ENABLED or character:faction():is_human() then
		return;
	end

	local agent_type = Agent_Start_Type(character);
	local faction_name = character:faction():name();

	table.insert(AGENT_SKILLS_WATCH, {cqi = character:cqi(), faction = faction_name, agent_type = agent_type, reports = 0});
	Log_Agent_Skills("AI "..faction_name.." "..agent_type.." cqi "..tostring(character:cqi()).." given "..tostring(AGENT_START_EXPERIENCE).." experience, rank now "..tostring(character:rank()));
end

-- The tree skills a character has, without the culture part of the key ("arsonist, sabotage"), or "none".
function Agent_Tree_Skills(character, agent_type)
	local tree = AGENT_SKILLS_TREE[agent_type];
	local owned = {};

	for i = 1, #tree[2] do
		for j = 1, #AGENT_SKILLS_ARTS do
			if character:has_skill("mk_skill_"..AGENT_SKILLS_ARTS[j].."_"..tree[1].."_"..tree[2][i]) then
				table.insert(owned, tree[2][i]);
				break;
			end
		end
	end

	if #owned == 0 then
		return "none", 0;
	end

	return table.concat(owned, ", "), #owned;
end

-- At the start of the player's turn: each watched AI agent's rank and tree skills, then a count.
function Report_Agent_Skills_Log()
	local world = cm:model():world();
	local still_watched = {};
	local with_skills, without_skills, gone = 0, 0, 0;

	for i = 1, #AGENT_SKILLS_WATCH do
		local entry = AGENT_SKILLS_WATCH[i];
		local faction = world:faction_by_key(entry.faction);
		local found = nil;

		if faction and not faction:is_null_interface() then
			local character_list = faction:character_list();

			for j = 0, character_list:num_items() - 1 do
				if character_list:item_at(j):cqi() == entry.cqi then
					found = character_list:item_at(j);
					break;
				end
			end
		end

		entry.reports = entry.reports + 1;

		if found then
			local skills, count = Agent_Tree_Skills(found, entry.agent_type);

			if count > 0 then
				with_skills = with_skills + 1;
			else
				without_skills = without_skills + 1;
			end

			Log_Agent_Skills("  AI "..entry.faction.." "..entry.agent_type.." cqi "..tostring(entry.cqi).." rank "..tostring(found:rank()).." skills: "..skills);
		else
			gone = gone + 1;
			Log_Agent_Skills("  AI "..entry.faction.." "..entry.agent_type.." cqi "..tostring(entry.cqi).." is gone (dead or left the faction)");
		end

		if found and entry.reports < AGENT_SKILLS_LOG_ROUNDS then
			table.insert(still_watched, entry);
		end
	end

	if #AGENT_SKILLS_WATCH > 0 then
		Log_Agent_Skills("round report: "..tostring(with_skills).." AI agents have tree skills, "..tostring(without_skills).." have none yet, "..tostring(gone).." gone");
	end

	AGENT_SKILLS_WATCH = still_watched;
end
