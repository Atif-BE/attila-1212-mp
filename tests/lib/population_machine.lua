-- A small 1212 world for the population tests (notes/mechanics/population/MP_PLAN.md): two humans and an AI, real
-- region, building, technology and unit keys from 1212's population lists, so the real lists load and are used.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local P = {}

P.HOST, P.CLIENT, P.AI = "mk_fact_pisa", "mk_fact_genoa", "mk_fact_milan"
P.REGIONS = { "att_reg_italia_fiorentia", "att_reg_italia_neapolis", "att_reg_italia_roma" }
P.CASTLE = "mk_bld_afrkingdoms_castle_1"
P.TECH_A, P.TECH_B = "mk_barb_civil_municipal_bureaucracy", "mk_barb_civil_pomestie_manorialism"
P.UNIT = "mk_abb_t1_awam_rumat" -- 130 manpower, class 3
P.HOST_GENERAL, P.CLIENT_GENERAL = 11, 21

-- opts: multiplayer (default true), local_faction, new_game, turn, original, net (lib/twase_net), no_twase,
-- host_units / client_units ({ { key, strength } }, the general first), sieges, techs, scripts (extra).
function P.machine(opts)
	opts = opts or {}
	local general = { key = "mk_general", strength = 100, commander = true }
	local host_units = opts.host_units or { general, { key = P.UNIT, strength = 50 }, { key = P.UNIT, strength = 100 } }
	local client_units = opts.client_units or { general, { key = P.UNIT, strength = 100 } }
	local factions = {
		{ name = P.HOST, human = true, regions = { P.REGIONS[1] }, buildings = { [P.REGIONS[1]] = { { name = P.CASTLE } } },
			techs = opts.techs, sieges = opts.sieges, ports = opts.host_ports,
			forces = opts.host_forces or { { cqi = P.HOST_GENERAL, x = 1, y = 1, region = P.REGIONS[1], unit_details = host_units } } },
		{ name = P.CLIENT, human = opts.client_human ~= false, regions = { P.REGIONS[2] }, buildings = { [P.REGIONS[2]] = { { name = P.CASTLE } } },
			techs = opts.techs,
			forces = opts.client_forces or { { cqi = P.CLIENT_GENERAL, x = 2, y = 2, region = P.REGIONS[2], unit_details = client_units } } },
		{ name = P.AI, regions = { P.REGIONS[3] }, buildings = { [P.REGIONS[3]] = { { name = P.CASTLE } } }, techs = opts.techs },
	}
	local m = Mock.new({ multiplayer = opts.multiplayer ~= false, local_faction = opts.local_faction or P.HOST,
		new_game = opts.new_game ~= false, turn = opts.turn or 2, seed = 3, factions = factions, stable_interfaces = opts.stable_interfaces })
	m.factions = factions
	local scripts = { "common/mk1212_common.lua" }
	for _, s in ipairs(opts.scripts or {}) do table.insert(scripts, s) end
	table.insert(scripts, "mechanics/population/mechanics_population.lua")
	local env = Scenario.load(m, scripts, { original = opts.original })
	env.script_error = function(msg) table.insert(m.log, { "script_error", msg }) end
	env.REGIONS_NAMES_LOCALISATION = setmetatable({}, { __index = function(_, k) return k end })
	env.UI_LOCALISATION = setmetatable({}, { __index = function(_, k) return k end })
	env.Round_Number_Text = tostring
	env.FACTION_TURN = opts.faction_turn or P.HOST
	if opts.net and not opts.no_twase then opts.net.attach(m, env, opts.local_faction or P.HOST) end
	return m, env
end

-- The population state every machine must agree on.
function P.state(env)
	return {
		populations = env.POPULATION_REGIONS_POPULATIONS, manpower = env.POPULATION_REGIONS_MANPOWER,
		growth = env.POPULATION_REGIONS_GROWTH_RATES, tech_bonuses = env.POPULATION_FACTION_TECH_BONUSES,
		tech_researched = env.POPULATION_FACTION_TECH_RESEARCHED, totals = env.POPULATION_FACTION_TOTAL_POPULATIONS,
		raiding = env.POPULATION_REGIONS_CHARACTERS_RAIDING, recruitment = env.POPULATION_UNITS_IN_RECRUITMENT,
	}
end

-- A copy of t whose pairs order differs: junk keys grow the hash part first, then go.
function P.reordered(t)
	local out = {}
	for i = 1, 64 do out["junk_" .. i] = true end
	local keys = {}
	for k in pairs(t) do table.insert(keys, k) end
	for i = #keys, 1, -1 do out[keys[i]] = t[keys[i]] end
	for i = 1, 64 do out["junk_" .. i] = nil end
	return out
end

function P.order(t)
	local keys = {}
	for k in pairs(t) do table.insert(keys, k) end
	return keys
end

return P
