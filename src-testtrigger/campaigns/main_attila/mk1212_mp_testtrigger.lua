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

local Q6_TURN = 2;
local Q6_DILEMMA = "mk_dilemma_story_england_war_with_france";

MK1212_TESTTRIGGER_Q6_ISSUED = {}; -- faction key -> true once the Q6 dilemma was issued (saved)

local function FactionTurnStart_TestTrigger(context)
	local faction = context:faction();

	if cm:model():turn_number() == Q6_TURN and faction:is_human() and not MK1212_TESTTRIGGER_Q6_ISSUED[faction:name()] then
		MK1212_TESTTRIGGER_Q6_ISSUED[faction:name()] = true;
		cm:trigger_dilemma(faction:name(), Q6_DILEMMA);
	end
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
	end
);

cm:register_loading_game_callback(
	function(context)
		MK1212_TESTTRIGGER_Q6_ISSUED = {};

		for key in string.gmatch(cm:load_value("MK1212_TESTTRIGGER_Q6_ISSUED", "", context), "[^,]+") do
			MK1212_TESTTRIGGER_Q6_ISSUED[key] = true;
		end
	end
);
