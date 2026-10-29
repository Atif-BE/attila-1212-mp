-- NICK-2 (E1): new-game historical nicknames keyed by faction must go to that faction's leader.

local Mock = require("lib/mock_cm")
local Scenario = require("lib/scenario")

test("faction-keyed historical nicknames are given to the faction leader at new game", function()
	local m = Mock.new({ new_game = true, factions = { { name = "mk_fact_france", leader_cqi = 77 } } })
	local env = Scenario.load(m, { "common/mk1212_common.lua", "nicknames/main.lua" })
	env.HISTORICAL_CHARACTERS_TO_NICKNAMES = { mk_fact_france = "the_august", ["123"] = "the_bold" }
	local ok_run, err = pcall(env.Add_Nicknames_Tracking_Listeners)
	ok(ok_run, "raised: " .. tostring(err))
	eq(env.CHARACTERS_TO_NICKNAMES["77"], "the_august")
	eq(env.CHARACTERS_TO_NICKNAMES["123"], "the_bold")
end)
