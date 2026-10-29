-- Mock of the Attila campaign_manager (`cm`) and game model for determinism tests.
-- Every Mock.new() is a fresh world. State-changing calls are appended to m.log in order;
-- model RNG draws are appended to m.draws. Unknown cm/model methods raise an error, so a
-- script that needs more API fails loudly instead of silently passing.
--
-- Options: seed (model RNG), turn, multiplayer, local_faction, new_game, factions.
--
-- Known simplification: create_force runs its callback immediately. Vanilla with the command
-- queue defers it to a ScriptedForceCreated event, so tests that depend on that ordering
-- need the mock extended first.

local Mock = {}

-- cm methods that change game state: recorded as { name, args... } and otherwise no-ops.
local RECORDED = {
	"add_unit_to_force", "apply_effect_bundle", "apply_effect_bundle_to_characters_force",
	"apply_effect_bundle_to_region", "remove_effect_bundle", "remove_effect_bundle_from_characters_force",
	"remove_effect_bundle_from_region", "trigger_incident", "trigger_dilemma", "trigger_mission",
	"force_declare_war", "force_make_peace", "treasury_mod", "transfer_region_to_faction",
	"kill_character", "force_add_trait", "force_remove_trait", "force_add_ancillary",
	"show_message_event", "set_faction_name_override", "disable_saving_game", "end_turn",
}

-- Park-Miller minimal standard generator: exact in double precision.
local function new_rng(seed)
	local state = (seed or 1) % 2147483647
	if state <= 0 then state = state + 2147483646 end
	return function()
		state = (state * 16807) % 2147483647
		return state
	end
end

local function strict(name, t)
	return setmetatable(t, { __index = function(_, k)
		error("mock " .. name .. ": unsupported method " .. tostring(k), 2)
	end })
end

local function record_args(name, ...)
	local entry = { name }
	for i = 1, select("#", ...) do
		local v = select(i, ...)
		if type(v) == "function" then v = "<fn>" end
		table.insert(entry, v)
	end
	return entry
end

function Mock.new(opts)
	opts = opts or {}
	local m = { log = {}, draws = {}, listeners = {}, saving = {}, loading = {}, saved = {} }
	local next_raw = new_rng(opts.seed or 1)
	local next_cqi = 1000

	local model = {}
	function model:turn_number() return opts.turn or 1 end
	function model:random_percent(p)
		local roll = next_raw() % 100
		local result = roll < p
		table.insert(m.draws, { "random_percent", p, result })
		return result
	end
	-- World: opts.factions = { { name = "mk_fact_x", human = true }, ... }
	local factions, by_key = {}, {}
	for _, f in ipairs(opts.factions or {}) do
		local faction = strict("faction", {
			name = function() return f.name end,
			is_human = function() return f.human == true end,
		})
		table.insert(factions, faction)
		by_key[f.name] = faction
	end
	local faction_list = strict("faction_list", {
		num_items = function() return #factions end,
		item_at = function(_, i) return factions[i + 1] end,
	})
	local world = strict("world", {
		faction_list = function() return faction_list end,
		faction_by_key = function(_, key) return by_key[key] or error("mock world: unknown faction " .. tostring(key), 2) end,
	})
	function model:world() return world end
	strict("model", model)

	local cm = {}
	function cm:model() return model end
	function cm:is_multiplayer() return opts.multiplayer == true end
	function cm:is_new_game() return opts.new_game == true end
	function cm:get_local_faction() return opts.local_faction or "" end

	-- Inert UI root: every method returns itself. UI is not game state, so nothing is logged.
	local ui_root = setmetatable({}, { __index = function(self) return function() return self end end })
	function cm:ui_root() return ui_root end

	-- Same algorithm as vanilla lib_campaign_manager.lua campaign_manager:random_number:
	-- assembles bits from model random_percent(50) draws and retries when out of range.
	-- Invalid bounds behave like vanilla: script_error (logged here), return 0, no draw.
	function cm:random_number(max_num, min_num)
		max_num = max_num or 100
		min_num = min_num or 1
		local function invalid(why)
			table.insert(m.log, { "script_error", "random_number: " .. why, max_num, min_num })
			return 0
		end
		if type(max_num) ~= "number" or math.floor(max_num) < max_num then return invalid("max is not an integer") end
		if max_num == min_num then return max_num end
		if min_num == 1 and max_num < min_num then return invalid("max below 1 without a min") end
		if type(min_num) ~= "number" or min_num >= max_num or math.floor(min_num) < min_num then
			return invalid("min is not an integer less than max")
		end
		local internal_max = max_num + 1 - min_num
		local count, depth = 2, 1
		while count < internal_max do
			count = count * 2
			depth = depth + 1
		end
		local n = 1
		for i = 0, depth - 1 do
			if self:model():random_percent(50) then n = n + 2 ^ i end
		end
		if n > internal_max then return self:random_number(max_num, min_num) end
		return n + min_num - 1
	end

	function cm:create_force(faction, units, region, x, y, id, exclude_from_history, callback)
		table.insert(m.log, record_args("create_force", faction, units, region, x, y, id, exclude_from_history, callback))
		next_cqi = next_cqi + 1
		if type(callback) == "function" then callback(next_cqi) end
	end

	-- Save/load: callbacks are stored; m.save() / m.load() run them against m.saved.
	function cm:register_saving_game_callback(fn) table.insert(m.saving, fn) end
	function cm:register_loading_game_callback(fn) table.insert(m.loading, fn) end
	function cm:save_value(key, value, context) m.saved[key] = value end
	function cm:load_value(key, default, context)
		local v = m.saved[key]
		if v == nil then return default end
		return v
	end

	function cm:add_listener(name, event, condition, callback, persistent)
		m.listeners[event] = m.listeners[event] or {}
		table.insert(m.listeners[event], { name = name, condition = condition, callback = callback, persistent = persistent })
	end

	for _, name in ipairs(RECORDED) do
		cm[name] = function(self, ...) table.insert(m.log, record_args(name, ...)) end
	end

	m.cm = strict("cm", cm)
	m.model = model

	function m.save()
		for _, fn in ipairs(m.saving) do fn({}) end
	end
	function m.load()
		for _, fn in ipairs(m.loading) do fn({}) end
	end

	-- Fires an event to the listeners registered before dispatch, in registration order.
	-- Non-persistent listeners are removed after they run once (as in vanilla).
	function m.fire(event, context)
		local snapshot = {}
		for i, l in ipairs(m.listeners[event] or {}) do snapshot[i] = l end
		for _, l in ipairs(snapshot) do
			local pass = l.condition
			if type(pass) == "function" then pass = pass(context) end
			if pass then
				if not l.persistent then
					local list = m.listeners[event]
					for i = #list, 1, -1 do
						if list[i] == l then table.remove(list, i) end
					end
				end
				l.callback(context)
			end
		end
	end

	return m
end

return Mock
