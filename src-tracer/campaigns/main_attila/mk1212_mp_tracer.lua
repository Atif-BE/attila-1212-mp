--------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------
--
-- 	MEDIEVAL KINGDOMS 1212 - MP DESYNC TRACER (optional test pack)
--
--------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------
-- Writes a per-machine log of what the campaign scripts see and do, so the logs of two MP machines
-- can be diffed after a session. Strictly passive: it only reads the game model and appends to its
-- own file. It never issues game commands and never draws from the model RNG. Every tracer step is
-- protected, so a tracer failure can never break a game listener.
--
-- Must be required right after `cm` is created in scripting.lua (before any other campaign script),
-- so its wrappers are in place before other scripts run and its listeners are registered first.
--
-- Line format (tab-separated): turn, acting faction, kind, then kind-specific fields.
--   H key value              header (machine environment)
--   MOD line                 one line of used_mods.txt (pack list and order; may contain local paths)
--   E event details          model event (fires on every machine; IncidentOccuredEvent/DilemmaIssuedEvent unverified, Q12)
--   L event details          local-only event (UI, timers): expected to differ between machines
--   C method args            state-changing cm call made by a script (forwarded unchanged)
--   R max,min result         cm:random_number call (synced model RNG)
--   M args result            math.random call (machine-local RNG: any M line in MP is suspect)
--   X scope faction hash     fingerprint: "world"/"world_after_load" once per turn, a faction at its turn start/end
--   S faction|regions ...    full world snapshot, once per turn
--   A probe details          engine probe or test note:
--                              Q9  "liberation liberator liberated allied=bool at=event|turn_end:faction"
--                              Q10 "humans_allied a b allied=bool" (once, at the first world snapshot)
--                              "scenario name step ..." written by the test-trigger pack via MK1212_MP_TRACER_NOTE
--   SERR message             a game script called script_error (incl. errors the fixes pack's guards
--                            report); a SERR on one machine only is a desync lead
--   ERR where message        tracer error (the game continues)
--
-- Not traced: model RNG draws made directly through cm:model():random_percent (cannot be wrapped
-- passively). They show up indirectly when later R/C/X lines diverge.

if MK1212_MP_TRACER_DISABLED then
	return;
end

local TRACER_VERSION = "10";
local LOG_FOLDER = "MK1212_mptrace";
local FLUSH_EVERY = 500;
local BUFFER_CAP = 50000;
local MAX_ARG_TEXT = 256; -- longer arguments (e.g. serialized save tables) are cut, plus a hash of the full value

local buffer = {};
local dropped = 0;
local file_path = nil;
local acting_faction = "-";
local last_world_turn = nil;
local session_started = false;
local loaded_from_save = false;
local pending_liberations = {}; -- Q9: { liberator, liberated } awaiting their turn-end probe
local crash_watch = false; -- v7: true from a test-pack note until the next round's first turn start (write every line)

local function now_turn()
	if not session_started then return "boot" end
	local ok, turn = pcall(function() return cm:model():turn_number() end);
	if ok then return tostring(turn) end
	return "?";
end

local function flush()
	if not file_path or #buffer == 0 then return end
	local lines = buffer;
	buffer = {};
	local f = io.open(file_path, "a");
	if not f then return end
	pcall(function()
		if dropped > 0 then
			f:write("?\t-\tERR\tbuffer\tdropped " .. dropped .. " lines\n");
			dropped = 0;
		end
		f:write(table.concat(lines, "\n"), "\n");
	end);
	pcall(function() f:close() end);
end

local function emit(kind, ...)
	if #buffer >= BUFFER_CAP then
		dropped = dropped + 1;
		return;
	end
	local fields = { now_turn(), acting_faction, kind };
	for i = 1, select("#", ...) do
		local v = tostring((select(i, ...)));
		fields[#fields + 1] = v:gsub("[\t\r\n]", " ");
	end
	buffer[#buffer + 1] = table.concat(fields, "\t");
	if crash_watch or #buffer >= FLUSH_EVERY then pcall(flush) end
end

local function guard(where, fn, ...)
	local ok, err = pcall(fn, ...);
	if not ok then
		pcall(emit, "ERR", where, err);
	end
end

-- Deterministic string hash. Attila's Lua appears to use single-precision numbers (the first real
-- log showed djb2 hashes collapsing to values like f4400000), so every intermediate stays below
-- 2^24: two small polynomial checksums modulo primes under 2^16, combined into 8 hex digits.
-- `observe` (tests only) receives each intermediate value.
local function hash(s, observe)
	local h1, h2 = 1, 0;
	for i = 1, #s do
		local b = s:byte(i);
		local a1, a2 = h1 * 31 + b, h2 * 37 + b;
		if observe then observe(a1); observe(a2) end
		h1, h2 = a1 % 65521, a2 % 65519;
	end
	return string.format("%04x%04x", h1, h2);
end
MK1212_MP_TRACER_HASH = hash;

-- script_error is a global from CA's lib_common, called by the game's scripts (and by the fixes pack's
-- listener/initializer guards). Log it as SERR, then forward unchanged.
local function wrap_script_error()
	local original = rawget(_G, "script_error");
	if type(original) ~= "function" then return end
	_G.script_error = function(msg, ...)
		guard("script_error", function() emit("SERR", tostring(msg)) end);
		return original(msg, ...);
	end;
end
guard("wrap_script_error", wrap_script_error);

-- For the optional test-trigger pack: write an A line. Read-only; never raises into the caller.
-- Also starts a crash watch: what a forced scenario sets off is written line by line for the rest of the
-- round (an engine reaction may come at a later AI turn), so a crash cannot take it with the buffer.
function MK1212_MP_TRACER_NOTE(...)
	local args = { ... };
	local n = select("#", ...);
	guard("note", function()
		for i = 1, n do
			local t = type(args[i]);
			if t ~= "string" and t ~= "number" and t ~= "boolean" then
				args[i] = "<" .. t .. ">";
			end
		end
		crash_watch = true;
		emit("A", unpack(args, 1, n));
	end);
end

--------------------------------------------------------------------------------------------------
-- State fingerprints (read-only)
--------------------------------------------------------------------------------------------------

local function faction_fingerprint(faction)
	local parts = {
		faction:name(),
		"t=" .. tostring(faction:treasury()),
		"r=" .. tostring(faction:region_list():num_items()),
		"c=" .. tostring(faction:character_list():num_items()),
	};
	local forces = faction:military_force_list();
	for i = 0, forces:num_items() - 1 do
		local force = forces:item_at(i);
		local pos = "-";
		if force:has_general() then
			local general = force:general_character();
			pos = tostring(general:logical_position_x()) .. "," .. tostring(general:logical_position_y());
		end
		parts[#parts + 1] = "f" .. tostring(force:command_queue_index()) .. "@" .. pos .. "#" .. tostring(force:unit_list():num_items());
	end
	return table.concat(parts, "|");
end

local function region_owners()
	local regions = cm:model():world():region_manager():region_list();
	local parts = {};
	for i = 0, regions:num_items() - 1 do
		local region = regions:item_at(i);
		local owner = region:owning_faction();
		local owner_name = "-";
		if not owner:is_null_interface() then owner_name = owner:name() end
		parts[#parts + 1] = region:name() .. "=" .. owner_name;
	end
	return table.concat(parts, ";");
end

-- Full world state, once per turn: every faction plus every region's owner.
local function world_snapshot()
	local factions = cm:model():world():faction_list();
	local parts = {};
	for i = 0, factions:num_items() - 1 do
		local faction = factions:item_at(i);
		local fp = faction_fingerprint(faction);
		parts[#parts + 1] = fp;
		emit("S", "faction", faction:name(), fp);
	end
	local owners = region_owners();
	emit("S", "regions", owners);
	parts[#parts + 1] = owners;
	return hash(table.concat(parts, "\n"));
end

--------------------------------------------------------------------------------------------------
-- Event details (read-only, every accessor optional)
--------------------------------------------------------------------------------------------------

local function try_field(context, method, read)
	local ok, fn = pcall(function() return context[method] end);
	if not ok or type(fn) ~= "function" then return nil end
	-- Script-triggered events (cm:trigger_event) can return nil from an accessor: skip that field only.
	local ok2, value = pcall(function()
		local object = fn(context);
		if object == nil then return nil end
		return read(object);
	end);
	if not ok2 then error(method .. ": " .. tostring(value), 0) end
	return value;
end

local function describe(context)
	local parts = {};
	local function add(key, value)
		if value ~= nil then parts[#parts + 1] = key .. "=" .. tostring(value) end
	end
	if type(context) == "table" or type(context) == "userdata" then
		add("faction", try_field(context, "faction", function(f) return f:name() end));
		add("character", try_field(context, "character", function(c) return c:command_queue_index() end));
		add("region", try_field(context, "region", function(r) return r:name() end));
		add("dilemma", try_field(context, "dilemma", function(d) return d end));
		add("choice", try_field(context, "choice", function(c) return c end));
		local ok, s = pcall(function() return context.string end);
		if ok and s ~= nil then add("string", s) end
	end
	return table.concat(parts, ";");
end

--------------------------------------------------------------------------------------------------
-- Listeners
--------------------------------------------------------------------------------------------------

local MODEL_EVENTS = {
	"FactionTurnStart", "FactionTurnEnd", "FactionAboutToEndTurn", "PendingBattle", "BattleCompleted",
	"CharacterCompletedBattle", "CharacterEntersGarrison", "SettlementOccupied", "GarrisonOccupiedEvent",
	"CharacterBesiegesSettlement", "CharacterPerformsOccupationDecisionOccupy", "CharacterPerformsOccupationDecisionLoot",
	"CharacterPerformsOccupationDecisionSack", "CharacterPerformsOccupationDecisionRaze",
	"CharacterPerformsOccupationDecisionResettle", "DilemmaChoiceMadeEvent",
	"MissionIssued", "MissionSucceeded", "MissionFailed", "FactionLeaderDeclaresWar",
	"FactionLeaderSignsPeaceTreaty", "PositiveDiplomaticEvent", "FactionSubjugatesOtherFaction",
	"FactionBecomesLiberationVassal", "FactionVassalized", "FactionUnvassalized", "RegionRebels",
	"RegionResettled", "CharacterBecomesFactionLeader", "FactionReligionConverted", "FactionEncountersOtherFaction",
	"UnitTrained", "CharacterParticipatedAsSecondaryGeneralInBattle", "CharacterPostBattleRelease",
	"CharacterPostBattleSlaughter", "CharacterPostBattleEnslave",
	-- Not yet known to reach every PC (Q12); TDD drives state from them. A diff of two MP logs shows it.
	"IncidentOccuredEvent", "DilemmaIssuedEvent",
};

-- DillemaOrIncidentStarted fires only on the machine that shows the dilemma (session 2026-10-29: each log
-- had its own player's dilemmas only), so it is local, unlike DilemmaChoiceMadeEvent.
local LOCAL_EVENTS = {
	"DillemaOrIncidentStarted", "ComponentLClickUp", "PanelOpenedCampaign", "PanelClosedCampaign", "CharacterSelected",
	"SettlementSelected", "ShortcutTriggered", "TimeTrigger",
};

-- Q10: are the human factions (co-op partners in MP) allied_with each other? Logged once per session.
local humans_allied_logged = false;

local function log_humans_allied()
	local faction_list = cm:model():world():faction_list();
	local humans = {};
	for i = 0, faction_list:num_items() - 1 do
		local faction = faction_list:item_at(i);
		if faction:is_human() then humans[#humans + 1] = faction end
	end
	for i = 1, #humans do
		for j = i + 1, #humans do
			emit("A", "humans_allied", humans[i]:name(), humans[j]:name(), "allied=" .. tostring(humans[i]:allied_with(humans[j])));
		end
	end
end

local function on_faction_turn(context, phase)
	local faction = context:faction();
	if phase == "start" then
		acting_faction = faction:name();
		local turn = now_turn();
		if turn ~= last_world_turn then
			last_world_turn = turn;
			crash_watch = false;
			-- LoadingGame also fires for new campaigns, and the first FactionTurnStart can come before
			-- first tick, so decide here.
			local scope = "world";
			local new_game = false;
			pcall(function() new_game = cm:is_new_game() end);
			if loaded_from_save and not new_game then
				scope = "world_after_load";
			end
			loaded_from_save = false;
			emit("X", scope, "-", world_snapshot(), "new_game=" .. tostring(new_game));
			if not humans_allied_logged then
				humans_allied_logged = true;
				guard("humans_allied", log_humans_allied);
			end
		end
	end
	emit("X", phase, faction:name(), hash(faction_fingerprint(faction)));
	if phase == "end" then
		flush();
	end
end

-- Q9: when FactionBecomesLiberationVassal fires, is the alliance (liberation, not vassal) already set?
local function allied_text(liberator, liberated)
	local world = cm:model():world();
	return "allied=" .. tostring(world:faction_by_key(liberator):allied_with(world:faction_by_key(liberated)));
end

local function on_liberation(context)
	local liberator = context:liberating_character():faction():name();
	local liberated = context:faction():name();
	emit("A", "liberation", liberator, liberated, allied_text(liberator, liberated), "at=event");
	pending_liberations[#pending_liberations + 1] = { liberator, liberated };
end

local function on_liberation_turn_end(context)
	if #pending_liberations == 0 then return end
	local pending = pending_liberations;
	pending_liberations = {};
	local at = "at=turn_end:" .. context:faction():name();
	for i = 1, #pending do
		local liberator, liberated = pending[i][1], pending[i][2];
		guard("liberation_probe", function()
			emit("A", "liberation", liberator, liberated, allied_text(liberator, liberated), at);
		end);
	end
end

local function add_tracer_listeners()
	for _, event in ipairs(MODEL_EVENTS) do
		cm:add_listener("MK1212_MP_Tracer_" .. event, event, true, function(context)
			guard(event, function() emit("E", event, describe(context)) end);
			if event == "FactionTurnStart" then
				guard(event, on_faction_turn, context, "start");
			elseif event == "FactionTurnEnd" then
				guard(event, on_liberation_turn_end, context);
				guard(event, on_faction_turn, context, "end");
			elseif event == "FactionBecomesLiberationVassal" then
				guard(event, on_liberation, context);
			end
		end, true);
	end
	for _, event in ipairs(LOCAL_EVENTS) do
		cm:add_listener("MK1212_MP_Tracer_" .. event, event, true, function(context)
			guard(event, function() emit("L", event, describe(context)) end);
		end, true);
	end
end

--------------------------------------------------------------------------------------------------
-- Command wrappers: log, then forward unchanged
--------------------------------------------------------------------------------------------------

local STATE_COMMANDS = {
	"add_unit_to_force", "apply_effect_bundle", "apply_effect_bundle_to_characters_force",
	"apply_effect_bundle_to_force", "apply_effect_bundle_to_region", "remove_effect_bundle",
	"remove_effect_bundle_from_characters_force", "remove_effect_bundle_from_force",
	"remove_effect_bundle_from_region", "trigger_incident", "trigger_dilemma", "trigger_mission",
	"trigger_custom_dilemma", "trigger_custom_mission", "force_declare_war", "force_make_peace",
	"treasury_mod", "transfer_region_to_faction", "kill_character", "force_add_trait", "force_remove_trait",
	"force_add_ancillary", "set_character_immortality", "spawn_character_into_family_tree", "create_force",
	"set_faction_name_override", "end_turn", "disable_saving_game", "trigger_event", "attack",
	"add_time_trigger", "save_value", "show_message_event", "hide_character", "force_make_vassal",
	"set_region_abandoned",
};

local wrapped = {};

local function args_text(...)
	local parts = {};
	for i = 1, select("#", ...) do
		local v = select(i, ...);
		local t = type(v);
		if t == "function" then v = "<fn>" elseif t == "table" or t == "userdata" then v = "<" .. t .. ">" end
		local ok, s = pcall(tostring, v);
		s = ok and s or "<?>";
		if #s > MAX_ARG_TEXT then
			s = s:sub(1, 200) .. "...(" .. #s .. " chars)#" .. hash(s);
		end
		parts[#parts + 1] = s;
	end
	return table.concat(parts, ",");
end

local function wrap(name, original)
	wrapped[name] = true;
	cm[name] = function(self, ...)
		local n = select("#", ...);
		local args = { ... };
		guard(name, function() emit("C", name, args_text(unpack(args, 1, n))) end);
		return original(self, ...);
	end
end

-- Lua-library methods live on the campaign_manager class and exist from the start. Look them up
-- with rawget so the lookup never reaches the engine forwarder before the session exists.
local function wrap_library_methods()
	local class = getmetatable(cm);
	for _, name in ipairs(STATE_COMMANDS) do
		local original = class and rawget(class, name);
		if type(original) == "function" then wrap(name, original) end
	end

	local random_number = class and rawget(class, "random_number");
	if type(random_number) == "function" then
		cm.random_number = function(self, max_num, min_num)
			local result = random_number(self, max_num, min_num);
			guard("random_number", function() emit("R", tostring(max_num) .. "," .. tostring(min_num), result) end);
			return result;
		end
	end
end

-- Engine methods are only reachable once the game interface exists (NewSession).
local function wrap_engine_methods()
	for _, name in ipairs(STATE_COMMANDS) do
		if not wrapped[name] then
			local ok, original = pcall(function() return cm[name] end);
			if ok and type(original) == "function" then wrap(name, original) end
		end
	end
end

-- math.random is machine-local: log every call made by campaign scripts, forwarding unchanged.
local function wrap_math_random()
	local original = math.random;
	math.random = function(...)
		local result = original(...);
		local args = args_text(...);
		guard("math.random", function() emit("M", args, result) end);
		return result;
	end
end

--------------------------------------------------------------------------------------------------
-- Start: header once the local faction is known
--------------------------------------------------------------------------------------------------

local function header_field(key, read)
	local ok, value = pcall(read);
	if ok then emit("H", key, tostring(value)) else emit("H", key, "unknown") end
end

local function write_header()
	local local_faction = "unknown";
	pcall(function() local_faction = cm:get_local_faction() end);
	-- Prefer the MK1212_mptrace subfolder of the game folder (created once by the player; Lua cannot
	-- create folders without a console window). Fall back to the game folder itself.
	local file_name = "MK1212_mptrace_" .. tostring(local_faction) .. "_" .. os.date("%Y%m%d_%H%M%S") .. ".log";
	file_path = file_name;
	local probe = io.open(LOG_FOLDER .. "/" .. file_name, "a");
	if probe then
		pcall(function() probe:close() end);
		file_path = LOG_FOLDER .. "/" .. file_name;
	end

	emit("H", "tracer_version", TRACER_VERSION);
	emit("H", "local_faction", local_faction);
	header_field("multiplayer", function() return cm:is_multiplayer() end);
	header_field("new_game", function() return cm:is_new_game() end);
	header_field("difficulty", function() return cm:model():difficulty_level() end);
	-- TDD reads it as 0 SP, 2 head-to-head, 4 co-op (unconfirmed).
	header_field("campaign_type", function() return cm:model():campaign_type() end);
	header_field("slots_patch", function() return svr:LoadBool("SBOOL_Hardcoded_Limits_Modified") end);

	guard("used_mods", function()
		local mods = io.open("used_mods.txt", "r");
		if not mods then
			emit("H", "used_mods", "not found");
			return;
		end
		local text = "";
		pcall(function() text = mods:read("*a") or "" end);
		pcall(function() mods:close() end);
		for line in text:gmatch("[^\r\n]+") do
			emit("MOD", line);
		end
	end);
	flush();
end

guard("wrap_library_methods", wrap_library_methods);
guard("wrap_math_random", wrap_math_random);
guard("add_tracer_listeners", add_tracer_listeners);
cm:register_session_created_callback(function()
	session_started = true;
	guard("wrap_engine_methods", wrap_engine_methods);
end);
cm:register_loading_game_callback(function() loaded_from_save = true end);
cm:register_first_tick_callback(function()
	-- Vanilla fires LoadingGame for new campaigns too, so only a non-new game counts as loaded.
	guard("load_marker", function()
		if cm:is_new_game() then loaded_from_save = false end
	end);
	guard("write_header", write_header);
end);
cm:register_saving_game_callback(function() pcall(flush) end);
