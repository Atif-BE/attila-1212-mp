-- Mock of the Attila campaign_manager (`cm`) and game model for determinism tests.
-- Every Mock.new() is a fresh world. State-changing calls are appended to m.log in order;
-- model RNG draws are appended to m.draws. Unknown cm/model methods raise an error, so a
-- script that needs more API fails loudly instead of silently passing.
--
-- Options: seed (model RNG), turn, multiplayer, local_faction, new_game, factions, abandoned
-- (region keys with no owner), missing_factions (keys faction_by_key answers with a null interface, as the
-- engine does for a key not in the world; any other unknown key still errors), session (false = start before
-- NewSession; see below).
--
-- Diplomacy: factions[i].allies / .wars list faction keys (symmetric). m.set_allied(a, b, bool) and
-- m.set_war(a, b, bool) change them mid-scenario.
--
-- Battles: m.pending_battle = <table> is what cm:model():pending_battle() returns (tests build it).
--
-- cm:trigger_event is only logged; unlike vanilla it does not dispatch to script listeners.
--
-- Buildings: factions[i].buildings = { region_key = { { name, health }, ... } } fills that region's
-- slot_list (one building per slot).
--
-- Tracer detail: factions[i].character_details = { { cqi, x, y, rank, age, loyalty, gravitas, leader, army, type, forename, traits = { key = level } } }
-- (trait_level is -1 for a trait the character lacks; force_add_trait is only logged and changes no level), a force's
-- unit_details = { { key, strength } } (on top of its units count), factions[i].tax_level and public_order = { region_key = n }.
-- A detail's type = "dignitary" etc. answers character_type, forename answers get_forename, skills = { key = true }
-- answers has_skill (a boolean, as Attila's), and
-- cm:model():character_for_command_queue_index finds it by its cqi while it is listed.
-- These are read live, so a test can change them, or empty the lists, between turns.
--
-- Population: factions[i].sieges = { region_key = true } (garrison under siege), food_shortage = true, techs = { keys }.
-- A force's region = key puts its general in that region (has_region, region()); type = "colonel" etc. for character_type;
-- navy = true for is_navy. A force's force_cqi (default: its general's cqi) is the force's own cqi, so changing
-- forces[i].cqi replaces its general; model:military_force_for_command_queue_index finds it. A unit's commander = true
-- marks the general's own unit (has_unit_commander).
-- opts.stable_interfaces = true: a force and its general are the same object on every lookup (by default each lookup
-- builds new ones, so == between them is false).
--
-- Regions: m.set_region_owner(region, faction) moves one (a siege won, a gift); opts.live_transfers makes cm:transfer_region_to_faction
-- move it too. Otherwise a region stays with the faction that lists it.
--
-- Characters and governors: factions[i].governors = { region_key = cqi } gives a region a governor;
-- cm:model():character_for_command_queue_index finds governors and force generals (by forces[i].cqi; null interface
-- otherwise);
-- m.remove_character(cqi) makes one disappear (death). Attila has no cm:get_character_by_cqi.
--
-- Timers (T1): cm:add_time_trigger and cm:callback are logged and queued. Nothing fires on its own; a test calls
-- m.run_timers() wherever that machine's clock would fire them, so two machines can interleave
-- timers and model events differently. An error in a timer handler is logged as
-- { "timer_error", name } and the rest of the queue still runs.
--
-- Boot semantics follow vanilla lib_campaign_manager.lua. Lua-library methods live on the class
-- (the instance's metatable) and always work. Engine methods (model, treasury_mod, ...) are
-- forwarded by __index only once the session exists. Before that, vanilla logs a script_error
-- and returns nil, and the mock does the same. m.new_session() starts the session and runs
-- register_session_created_callback callbacks. Tests that don't care start with the session running.
--
-- Known simplification: create_force runs its callback immediately. Vanilla with the command
-- queue defers it to a ScriptedForceCreated event; tests that depend on that ordering pass
-- opts.queue_forces and call m.create_queued_forces() where the forces would appear.

local Mock = {}

-- cm methods that change game state: recorded as { name, args... } and otherwise no-ops.
local RECORDED = {
	"add_unit_to_force", "apply_effect_bundle", "apply_effect_bundle_to_characters_force",
	"apply_effect_bundle_to_region", "remove_effect_bundle", "remove_effect_bundle_from_characters_force",
	"remove_effect_bundle_from_region", "trigger_incident", "trigger_dilemma", "trigger_mission",
	"force_declare_war", "force_make_peace", "treasury_mod", "transfer_region_to_faction",
	"kill_character", "force_add_trait", "force_remove_trait", "force_add_ancillary",
	"show_message_event", "set_faction_name_override", "disable_saving_game", "end_turn",
	"set_character_immortality", "shutdown", "instant_set_building_health_percent",
	"add_event_restricted_unit_record_for_faction",
	"cai_strategic_stance_manager_clear_all_promotions_between_factions",
	"cai_strategic_stance_manager_clear_all_blocking_between_factions",
	"cai_strategic_stance_manager_promote_specified_stance_towards_target_faction",
	"cai_strategic_stance_manager_block_all_stances_but_that_specified_towards_target_faction",
	"attack", "override_ui", "override_mission_succeeded_status", "force_make_vassal", "hide_character",
	"spawn_character_into_family_tree", "cancel_custom_mission", "make_region_seen_in_shroud", "force_diplomacy",
	"disable_movement_for_character", "award_experience_level", "remove_effect_bundle_from_force",
	"set_region_abandoned", "autosave_at_next_opportunity", "force_change_cai_faction_personality", "add_agent_experience",
}

-- Null interface returned for missing game objects (e.g. the owner of an abandoned region).
local null_interface = setmetatable({}, { __index = function(_, k)
	if k == "is_null_interface" then return function() return true end end
	return function() error("mock: method " .. tostring(k) .. " called on a null interface", 2) end
end })

-- Park-Miller minimal standard generator: exact in double precision.
local function new_rng(seed)
	local state = (seed or 1) % 2147483647
	if state <= 0 then state = state + 2147483646 end
	return function()
		state = (state * 16807) % 2147483647
		return state
	end, function() return state end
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
	local m = { log = {}, draws = {}, listeners = {}, saving = {}, loading = {}, saved = {}, first_tick_callbacks = {},
		session_callbacks = {}, session_started = opts.session ~= false, timers = {}, ui_created_callbacks = {} }
	local next_raw, rng_state = new_rng(opts.seed or 1)
	-- The model RNG's position, which the engine keeps in the save: Mock.new({ seed = m.rng_state() }) resumes it on a reloaded machine.
	m.rng_state = rng_state
	local next_cqi = 1000

	local model = {}
	function model:turn_number() return opts.turn or 1 end
	function m.set_turn(n) opts.turn = n end -- the next round
	function model:random_percent(p)
		local roll = next_raw() % 100
		local result = roll < p
		table.insert(m.draws, { "random_percent", p, result })
		return result
	end
	-- World: opts.factions = { { name, human, treasury, characters (count), regions = { keys },
	--   forces = { { cqi, x, y, units } } }, ... }. Regions are owned by the faction that lists them.
	local function list_of(items, name)
		return strict(name or "list", {
			num_items = function() return #items end,
			item_at = function(_, i) return items[i + 1] end,
		})
	end
	local factions, by_key, regions, region_by_key = {}, {}, {}, {}
	-- m.set_region_owner moves a region: region_owner[key] is its new owner, regions_of[faction] each faction's current list.
	local region_owner, regions_of = {}, {}
	local faction_by_cqi = {}
	local characters_by_cqi = {}
	local force_general_finders, force_finders, removed_characters, detail_finders = {}, {}, {}, {}
	-- relations[kind][a .. "|" .. b] = true, stored both ways.
	local relations = { allied = {}, war = {} }
	local function set_relation(kind, a, b, on)
		relations[kind][a .. "|" .. b] = on or nil
		relations[kind][b .. "|" .. a] = on or nil
	end
	for _, f in ipairs(opts.factions or {}) do
		for _, other in ipairs(f.allies or {}) do set_relation("allied", f.name, other, true) end
		for _, other in ipairs(f.wars or {}) do set_relation("war", f.name, other, true) end
	end
	function m.set_allied(a, b, on) set_relation("allied", a, b, on) end
	function m.set_war(a, b, on) set_relation("war", a, b, on) end
	-- m.capitals[faction] = region key: the faction's home_region (twase.set_faction_capital in lib/twase_net)
	m.capitals = {}
	function m.set_capital(faction, region) m.capitals[faction] = region end
	for _, f in ipairs(opts.factions or {}) do
		if f.capital then m.capitals[f.name] = f.capital end
	end
	for _, f in ipairs(opts.factions or {}) do
		local faction
		local faction_cqi = f.cqi or (100 + #factions + 1)
		local own_regions, characters = {}, {}
		regions_of[f.name] = own_regions
		for _ = 1, (f.characters or 0) do table.insert(characters, strict("character", {})) end
		for _, cqi in ipairs(f.character_cqis or {}) do
			table.insert(characters, strict("character", { command_queue_index = function() return cqi end }))
		end
		local function detail_character(c)
			return strict("character", {
				is_null_interface = function() return false end,
				command_queue_index = function() return c.cqi end,
				cqi = function() return c.cqi end,
				character_type = function(_, t) return (c.type or "general") == t end,
				get_forename = function() return c.forename or "names_name_mock" end,
				logical_position_x = function() return c.x end,
				logical_position_y = function() return c.y end,
				rank = function() return c.rank end,
				age = function() return c.age end,
				loyalty = function() return c.loyalty end,
				gravitas = function() return c.gravitas end,
				is_faction_leader = function() return c.leader == true end,
				has_military_force = function() return c.army == true end,
				faction = function() return faction end,
				trait_level = function(_, key) return (c.traits or {})[key] or -1 end,
				has_trait = function(_, key) return (c.traits or {})[key] ~= nil end,
				has_skill = function(_, key) return (c.skills or {})[key] == true end,
			})
		end
		local function current_characters()
			local list = {}
			for _, c in ipairs(characters) do table.insert(list, c) end
			for _, c in ipairs(f.character_details or {}) do table.insert(list, detail_character(c)) end
			return list
		end
		-- character_for_command_queue_index finds them too (after governors and force generals), while still listed.
		table.insert(detail_finders, function(cqi)
			for _, c in ipairs(f.character_details or {}) do
				if c.cqi == cqi then return detail_character(c) end
			end
		end)
		local function make_force(fc)
			local force
			local general = strict("character", {
				is_null_interface = function() return false end,
				logical_position_x = function() return fc.x end,
				logical_position_y = function() return fc.y end,
				command_queue_index = function() return fc.cqi end,
				cqi = function() return fc.cqi end,
				faction = function() return faction end,
				has_military_force = function() return true end,
				military_force = function() return force end,
				has_region = function() return fc.at_sea ~= true end,
				region = function()
					if fc.at_sea then return null_interface end
					if fc.region then return region_by_key[fc.region] or error("mock world: unknown region " .. tostring(fc.region), 2) end
					return strict("region", { majority_religion = function() return fc.region_religion or "att_rel_chr_catholic" end })
				end,
				character_type = function(_, t) return (fc.type or "general") == t end,
			})
			-- Live, as the engine's interfaces are: a unit added to or removed from fc shows on objects made earlier.
			local function current_units()
				local units = {}
				for _ = 1, (fc.units or 0) do
					table.insert(units, strict("unit", { percentage_proportion_of_full_strength = function() return 100 end }))
				end
				for _, u in ipairs(fc.unit_details or {}) do
					table.insert(units, strict("unit", {
						has_unit_commander = function() return u.commander == true end,
						unit_key = function() return u.key end,
						percentage_proportion_of_full_strength = function() return u.strength end,
					}))
				end
				return units
			end
			force = strict("military_force", {
				is_null_interface = function() return false end,
				command_queue_index = function() return fc.force_cqi or fc.cqi end,
				upkeep = function() return fc.upkeep or 100 end, -- 0 for a garrison, as in 1212's own checks
				has_general = function() return true end,
				general_character = function() return general end,
				is_army = function() return fc.navy ~= true end,
				is_navy = function() return fc.navy == true end,
				unit_list = function() return list_of(current_units(), "unit_list") end,
			})
			return force
		end
		local stable_forces = setmetatable({}, { __mode = "k" })
		local function build_force(fc)
			if not opts.stable_interfaces then return make_force(fc) end
			stable_forces[fc] = stable_forces[fc] or make_force(fc)
			return stable_forces[fc]
		end
		local function current_forces()
			local list = {}
			for _, fc in ipairs(f.forces or {}) do table.insert(list, build_force(fc)) end
			return list
		end
		-- A force's general is found by its cqi too (forces[i].cqi), built live from the faction's current forces.
		table.insert(force_general_finders, function(cqi)
			for _, fc in ipairs(f.forces or {}) do
				if fc.cqi == cqi then return build_force(fc):general_character() end
			end
		end)
		table.insert(force_finders, function(cqi)
			for _, fc in ipairs(f.forces or {}) do
				if (fc.force_cqi or fc.cqi) == cqi then return build_force(fc) end
			end
		end)
		faction = strict("faction", {
			is_null_interface = function() return false end,
			name = function() return f.name end,
			is_human = function() return f.human == true end,
			-- factions[i].cqi, else 100 + its position in the list.
			command_queue_index = function() return faction_cqi end,
			state_religion = function() return f.religion or "att_rel_pag_pagan" end,
			treasury = function() return f.treasury or 0 end,
			tax_level = function() return f.tax_level or 0 end,
			region_list = function() return list_of(own_regions, "region_list") end,
			military_force_list = function() return list_of(current_forces(), "military_force_list") end,
			character_list = function() return list_of(current_characters(), "character_list") end,
			allied_with = function(_, other) return relations.allied[f.name .. "|" .. other:name()] == true end,
			num_allies = function()
				local count = 0
				for key, allied in pairs(relations.allied) do
					if allied and key:sub(1, #f.name + 1) == f.name .. "|" then count = count + 1 end
				end
				return count
			end,
			at_war_with = function(_, other) return relations.war[f.name .. "|" .. other:name()] == true end,
			at_war = function()
				for key in pairs(relations.war) do
					if key:sub(1, #f.name + 1) == f.name .. "|" then return true end
				end
				return false
			end,
			is_horde = function() return f.horde == true end,
			has_food_shortage = function() return f.food_shortage == true end,
			has_technology = function(_, key)
				for _, t in ipairs(f.techs or {}) do
					if t == key then return true end
				end
				return false
			end,
			-- factions[i].capital or m.set_capital, else the first region
			home_region = function()
				if m.capitals[f.name] then return region_by_key[m.capitals[f.name]] end
				return own_regions[1] or null_interface
			end,
			has_home_region = function() return m.capitals[f.name] ~= nil or own_regions[1] ~= nil end,
			has_faction_leader = function() return f.leader_cqi ~= nil end,
			-- factions[i].leader_cqi gives the faction a leader (null interface otherwise).
			faction_leader = function()
				if not f.leader_cqi then return null_interface end
				return strict("character", {
					is_null_interface = function() return false end,
					cqi = function() return f.leader_cqi end,
					command_queue_index = function() return f.leader_cqi end,
					get_forename = function() return f.leader_forename or "names_name_mock" end,
					age = function() return f.leader_age or 50 end,
					-- The leader leads an army if one of factions[i].forces has his cqi.
					has_military_force = function()
						for _, fc in ipairs(f.forces or {}) do
							if fc.cqi == f.leader_cqi then return true end
						end
						return false
					end,
				})
			end,
		})
		for _, key in ipairs(f.regions or {}) do
			local governor_cqi = (f.governors or {})[key]
			local governor
			if governor_cqi then
				governor = strict("character", {
					is_null_interface = function() return false end,
					command_queue_index = function() return governor_cqi end,
				})
				characters_by_cqi[governor_cqi] = governor
			end
			local slots, buildings = {}, {}
			for _, b in ipairs((f.buildings or {})[key] or {}) do
				local building = strict("building", {
					name = function() return b.name end,
					percent_health = function() return b.health or 100 end,
				})
				table.insert(buildings, building)
				table.insert(slots, strict("slot", {
					has_building = function() return true end,
					building = function() return building end,
				}))
			end
			local region = strict("region", {
				is_null_interface = function() return false end,
				name = function() return key end,
				owning_faction = function() return region_owner[key] or faction end,
				-- factions[i].sieges = { [region] = true }; buildings as factions[i].buildings
				garrison_residence = function()
					return strict("garrison_residence", {
						is_under_siege = function() return (f.sieges or {})[key] == true end,
						buildings = function() return list_of(buildings, "building_list") end,
					})
				end,
				-- opts.adjacency = { [region] = { region keys } }
				adjacent_region_list = function()
					local list = {}
					for _, other in ipairs((opts.adjacency or {})[key] or {}) do table.insert(list, region_by_key[other]) end
					return list_of(list, "region_list")
				end,
				-- factions[i].positions = { [region] = { x, y } }, else (1, 2)
				settlement = function()
					local pos = (f.positions or {})[key] or { 1, 2 }
					return strict("settlement", { logical_position_x = function() return pos[1] end, logical_position_y = function() return pos[2] end })
				end,
				slot_list = function() return list_of(slots, "slot_list") end,
				-- factions[i].ports = { [region] = true }
				slot_type_exists = function(_, slot_type) return slot_type == "port" and (f.ports or {})[key] == true end,
				has_governor = function() return governor ~= nil end,
				governor = function() return governor or null_interface end,
				public_order = function() return (f.public_order or {})[key] or 0 end,
				garrison_residence = function()
					return strict("garrison_residence", {
						buildings = function() return list_of(buildings, "building_list") end,
						is_under_siege = function() return (f.sieges or {})[key] == true end,
					})
				end,
			})
			table.insert(own_regions, region)
			table.insert(regions, region)
			region_by_key[key] = region
		end
		table.insert(factions, faction)
		by_key[f.name] = faction
		faction_by_cqi[faction:command_queue_index()] = faction
	end
	for _, key in ipairs(opts.abandoned or {}) do
		local region = strict("region", {
			name = function() return key end,
			owning_faction = function() return null_interface end,
		})
		table.insert(regions, region)
		region_by_key[key] = region
	end
	-- opts.rebels_object: faction_by_key("rebels") and every owner/participant named "rebels" is this object, which has a name and
	-- little else: any other method is nil, as the engine answered on the rig (has_home_region, allied_with; 2026-11-28).
	local rebels_object = opts.rebels_object and {
		name = function() return "rebels" end,
		is_human = function() return false end,
		state_religion = function() return "att_rel_chr_orthodox" end,
		is_null_interface = function() return false end,
	}
	-- opts.rebel_regions: owned by "rebels", which the engine keeps out of faction_list (rig, 2026-11-28)
	for _, key in ipairs(opts.rebel_regions or {}) do
		local rebels = rebels_object or strict("faction", {
			name = function() return "rebels" end,
			is_null_interface = function() return false end,
		})
		local region = strict("region", {
			name = function() return key end,
			owning_faction = function() return rebels end,
		})
		table.insert(regions, region)
		region_by_key[key] = region
	end
	local region_manager = strict("region_manager", {
		region_list = function() return list_of(regions, "region_list") end,
		region_by_key = function(_, key)
			if region_by_key[key] then return region_by_key[key] end
			-- opts.missing_regions: keys answered with a null interface
			for _, missing in ipairs(opts.missing_regions or {}) do
				if missing == key then return null_interface end
			end
			error("mock world: unknown region " .. tostring(key), 2)
		end,
	})
	local world = strict("world", {
		faction_list = function() return list_of(factions, "faction_list") end,
		faction_by_key = function(_, key)
			if by_key[key] then return by_key[key] end
			if key == "rebels" and rebels_object then return rebels_object end
			for _, missing in ipairs(opts.missing_factions or {}) do
				if missing == key then return null_interface end
			end
			error("mock world: unknown faction " .. tostring(key), 2)
		end,
		region_manager = function() return region_manager end,
	})
	function model:world() return world end
	-- Strategic stance: opts.stances = { ["faction|other"] = n }, 0 otherwise.
	function model:campaign_ai()
		return strict("campaign_ai", {
			strategic_stance_between_factions = function(_, a, b) return (opts.stances or {})[a .. "|" .. b] or 0 end,
		})
	end
	function model:faction_for_command_queue_index(cqi) return faction_by_cqi[cqi] or null_interface end
	function model:character_for_command_queue_index(cqi)
		if characters_by_cqi[cqi] then return characters_by_cqi[cqi] end
		if removed_characters[cqi] then return null_interface end
		for _, find in ipairs(force_general_finders) do
			local general = find(cqi)
			if general then return general end
		end
		for _, find in ipairs(detail_finders) do
			local character = find(cqi)
			if character then return character end
		end
		return null_interface
	end
	function model:military_force_for_command_queue_index(cqi)
		for _, find in ipairs(force_finders) do
			local force = find(cqi)
			if force then return force end
		end
		return null_interface
	end
	function m.remove_character(cqi) characters_by_cqi[cqi] = nil removed_characters[cqi] = true end
	function model:pending_battle()
		return m.pending_battle or error("mock model: no pending battle set (m.pending_battle)", 2)
	end
	function model:difficulty_level() return opts.difficulty or 0 end
	function model:campaign_type() return opts.campaign_type or 0 end
	strict("model", model)

	-- Lua-library methods (the class); engine methods are added to `engine` below.
	local cm = {}
	local engine = {}
	function engine:model() return model end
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
		if type(callback) ~= "function" then return end
		if opts.queue_forces then
			local cqi = next_cqi
			table.insert(m.queued_forces, function() callback(cqi) end)
		else
			callback(next_cqi)
		end
	end
	-- opts.queue_forces: create_force callbacks wait here, as for vanilla's command queue, until the test calls this
	m.queued_forces = {}
	function m.create_queued_forces()
		local queued = m.queued_forces
		m.queued_forces = {}
		for _, fn in ipairs(queued) do fn() end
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

	function cm:register_first_tick_callback(fn) table.insert(m.first_tick_callbacks, fn) end
	function cm:register_session_created_callback(fn) table.insert(m.session_callbacks, fn) end
	function cm:register_ui_created_callback(fn) table.insert(m.ui_created_callbacks, fn) end

	-- Like vanilla (lib_campaign_manager -> eh:remove_listener): removes every listener with that name.
	function cm:remove_listener(name)
		for _, list in pairs(m.listeners) do
			for i = #list, 1, -1 do
				if list[i].name == name then table.remove(list, i) end
			end
		end
	end

	function cm:add_listener(name, event, condition, callback, persistent)
		m.listeners[event] = m.listeners[event] or {}
		table.insert(m.listeners[event], { name = name, condition = condition, callback = callback, persistent = persistent })
	end

	-- Script events: logged by name, with game objects reduced to their keys.
	function engine:trigger_event(event, ...)
		local entry = { "trigger_event", event }
		for i = 1, select("#", ...) do
			local v = select(i, ...)
			if type(v) == "table" and v.name then v = v:name() end
			table.insert(entry, v)
		end
		table.insert(m.log, entry)
	end

	function engine:add_time_trigger(name, seconds)
		table.insert(m.log, { "add_time_trigger", name, seconds })
		table.insert(m.timers, name)
	end

	-- Vanilla cm:callback is built on add_time_trigger (lib_misc_campaign.lua add_callback).
	function cm:callback(fn, seconds, name)
		table.insert(m.log, { "callback", seconds })
		table.insert(m.timers, fn)
	end

	for _, name in ipairs(RECORDED) do
		engine[name] = function(self, ...) table.insert(m.log, record_args(name, ...)) end
	end
	-- Moves a region to another faction (its owning_faction, both factions' region_list and home region). Not logged.
	function m.set_region_owner(region_key, faction_key)
		local region = region_by_key[region_key] or error("mock world: unknown region " .. tostring(region_key), 2)
		local new_owner = by_key[faction_key] or error("mock world: unknown faction " .. tostring(faction_key), 2)
		local old_list = regions_of[region:owning_faction():name()]
		for i = #old_list, 1, -1 do
			if old_list[i] == region then table.remove(old_list, i) end
		end
		table.insert(regions_of[faction_key], region)
		region_owner[region_key] = new_owner
	end
	-- opts.live_transfers: cm:transfer_region_to_faction is logged and also moves the region.
	if opts.live_transfers then
		function engine:transfer_region_to_faction(region_key, faction_key)
			table.insert(m.log, { "transfer_region_to_faction", region_key, faction_key })
			m.set_region_owner(region_key, faction_key)
		end
	end
	-- Native (empire.retail.dll). Its last argument is the event context: recorded without it (no object references).
	function engine:grant_faction_handover(receiver, giver, first_turn, last_turn)
		table.insert(m.log, { "grant_faction_handover", receiver, giver, first_turn, last_turn })
	end

	-- Class lookup like vanilla campaign_manager:__index: class first, then the engine interface
	-- once the session exists; before that, script_error + nil.
	cm.__index = function(_, key)
		local f = rawget(cm, key)
		if f ~= nil then return f end
		if not m.session_started then
			table.insert(m.log, { "script_error", "looked up [" .. tostring(key) .. "] before the game_interface is created" })
			return nil
		end
		if engine[key] ~= nil then return engine[key] end
		error("mock cm: unsupported method " .. tostring(key), 2)
	end
	m.cm = setmetatable({}, cm)
	m.model = model

	function m.new_session()
		m.session_started = true
		for _, fn in ipairs(m.session_callbacks) do fn({}) end
	end

	function m.ui_created()
		for _, fn in ipairs(m.ui_created_callbacks) do fn() end
	end

	function m.first_tick()
		for _, fn in ipairs(m.first_tick_callbacks) do fn() end
	end

	function m.save()
		for _, fn in ipairs(m.saving) do fn({}) end
	end
	function m.load()
		for _, fn in ipairs(m.loading) do fn({}) end
	end

	-- Fires every queued time trigger, oldest first, as this machine's clock would. limit: fire only that many
	-- (m.run_timers_once fires those already queued, not the ones they add: one tick of a retry loop).
	function m.run_timers(limit)
		local fired = 0
		while #m.timers > 0 and (limit == nil or fired < limit) do
			fired = fired + 1
			local name = table.remove(m.timers, 1)
			local ok
			if type(name) == "function" then
				ok = pcall(name)
				name = "<callback>"
			else
				ok = pcall(m.fire, "TimeTrigger", { string = name })
			end
			if not ok then table.insert(m.log, { "timer_error", name }) end
		end
	end

	function m.run_timers_once() m.run_timers(#m.timers) end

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
