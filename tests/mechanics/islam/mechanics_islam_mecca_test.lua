-- MECCA-1 (E1): razing Mecca must complete (outcry bundle, occupied flag) instead of erroring
-- halfway, which left the model half-updated on every machine.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

local MECCA = "att_reg_arabia_magna_yathrib"

local function raze()
	local m = Mock.new({ multiplayer = true, factions = {
		{ name = "crusader", human = true, religion = "att_rel_chr_catholic", regions = { MECCA } },
		{ name = "ayyubid", human = true, religion = "mk_rel_shia_islam" },
	} })
	local env = Scenario.load(m, { "common/mk1212_common.lua", "mechanics/islam/mechanics_islam_mecca.lua" })
	local region = m.cm:model():world():region_manager():region_by_key(MECCA)
	env.FindClosestRegion = function() return region end -- not under test
	local crusader = m.cm:model():world():faction_by_key("crusader")
	local ok_run, err = pcall(env.CharacterPerformsOccupationDecision_Islam_Mecca, {
		character = function() return {
			faction = function() return crusader end,
			logical_position_x = function() return 1 end,
			logical_position_y = function() return 1 end,
		} end,
	}, "RAZE")
	return m, env, ok_run, err
end

test("razing Mecca completes: dejection for Muslims, outcry for the razer, Mecca marked occupied", function()
	local m, env, ok_run, err = raze()
	ok(ok_run, "raised: " .. tostring(err))
	local has = {}
	for _, e in ipairs(m.log) do
		if e[1] == "apply_effect_bundle" then has[e[2] .. "@" .. e[3]] = true end
	end
	ok(has["mk_bundle_islamic_dejection@ayyubid"], "no dejection for the Muslim faction")
	ok(has["mk_bundle_islams_outcry@crusader"], "no outcry for the razer")
	eq(env.MECCA_OCCUPIED, true)
end)
