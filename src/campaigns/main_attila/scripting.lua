-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------
--
--	CAMPAIGN SCRIPT
--
--	First file that gets loaded by a scripted campaign.
--	This shouldn't need to be changed by per-campaign, except for the
--	require and callback commands at the bottom of the file
--
-----------------------------------------------------------------------------------
-----------------------------------------------------------------------------------

-- change this to false to not load the script
local load_script = true;

if not load_script then
	out.ting("*** WARNING: Not loading script for campaign " .. campaign_start_file .. " as load_script variable is set to false! Edit lua file at " .. debug.getinfo(1).source .. " to change this back ***");
	return;
end;

-- force reloading of the lua script library
package.loaded["lua_scripts.Campaign_Script_Header"] = nil;
require "lua_scripts.Campaign_Script_Header";

dev = require("lua_scripts.dev");
svr = ScriptedValueRegistry:new();
util = require("lua_scripts.util");

-- name of the campaign, sourced from the name of the containing folder
campaign_name = get_folder_name_and_shortform();

-- name of the local faction, to be filled in later
local_faction = "";

-- include path to other scripts associated with this campaign
package.path = package.path .. ";data/campaigns/" .. campaign_name .. "/?.lua";
package.path = package.path .. ";data/campaigns/" .. campaign_name .. "/factions/?.lua";

-- create campaign manager
cm = campaign_manager:new(campaign_name);

dev.log("BOOT: scripting.lua created cm for campaign = "..tostring(campaign_name))

-- MP fixes submod: start the optional MP desync tracer if its pack is installed. The tracer is
-- read-only, so it is safe for one machine to have it and another not. It must stay here, right
-- after cm is created and before any other campaign script.
local tracer_ok, tracer_err = pcall(require, "mk1212_mp_tracer");
if not tracer_ok and not string.find(tostring(tracer_err), "not found", 1, true) and dev and dev.log then
	dev.log("MP TRACER: failed to load: "..tostring(tracer_err))
end

-- MP fixes submod: start the optional test-trigger pack if installed (test campaigns only). Unlike
-- the tracer it changes the game, so in MP every player must have it, or none.
local testtrigger_ok, testtrigger_err = pcall(require, "mk1212_mp_testtrigger");
if not testtrigger_ok and not string.find(tostring(testtrigger_err), "not found", 1, true) and dev and dev.log then
	dev.log("MP TESTTRIGGER: failed to load: "..tostring(testtrigger_err))
end

-- require a file in the factions subfolder that matches the name of our local faction
cm:register_ui_created_callback(
	function()
		local_faction = cm:get_local_faction();
		if cm:is_multiplayer() then
			-- MP fixes submod (BOOT-1): decide from the human factions, which every machine shares,
			-- not from this machine's own faction, so all machines keep or stop the scripts together.
			local any_1212_human = false;
			local faction_list = cm:model():world():faction_list();
			for i = 0, faction_list:num_items() - 1 do
				local faction = faction_list:item_at(i);
				if faction:is_human() and string.find(faction:name(), "mk_fact") then
					any_1212_human = true;
				end
			end
			if not any_1212_human then cm:shutdown() end;
		elseif not string.find(local_faction, "mk_fact") then
			cm:shutdown()
		end;
		if not (local_faction == "") then
			inc_tab();
			_G.script_env = getfenv(1);
			
			-- faction scripts loaded here
			if load_faction_script(local_faction) and load_faction_script(local_faction .. "_intro") then
				dec_tab();
			else
				dec_tab();
			end;
		end
	end
);


-- try and load a faction script
function load_faction_script(scriptname)
	local success, err_code = pcall(function() require(scriptname) end);
			
	if success then
		output(scriptname .. ".lua loaded");
	else
		script_error("ERROR: Tried to load faction script " .. scriptname .. " without success - either the script is not present or it is not valid. See error below");
		output("*************");
		output("Returned lua error is:");
		output(err_code);
		output("*************");
	end;
	
	return success;
end;



-------------------------------------------------------
--	function to call when the first tick occurs
-------------------------------------------------------

cm:register_first_tick_callback(
	function()
		if is_function(start_game_for_faction) then
			start_game_for_faction(true);		-- set to false to not show cutscene
		else
			script_error("start_game_for_faction() function is being called but hasn't been loaded - the script has gone wrong somewhere else, investigate!");
		end;
		
		start_game_all_factions();
	end
);

-------------------------------------------------------
--	additional script files to load
-------------------------------------------------------

-- ---- BOOT DEBUG WRAPPER ----
local function boot_req(path)
  if dev and dev.log then dev.log("BOOT: require -> "..path) end
  local ok, err = pcall(require, path)
  if not ok then
    if dev and dev.log then dev.log("BOOT: require FAILED -> "..path.." :: "..tostring(err)) end
    -- also raise a visible script_error to stop hard (keeps CA’s behavior)
    script_error("BOOT require failed: "..path.." :: "..tostring(err))
  else
    if dev and dev.log then dev.log("BOOT: require OK -> "..path) end
  end
end
-- ----------------------------

-- additional script files to load
boot_req("mk1212_start")
boot_req("common/main")
boot_req("att_traits")

boot_req("mk1212_change_capital")
boot_req("mk1212_discord")
boot_req("mk1212_slots")

boot_req("byzantium/main")
boot_req("kingdoms/main")
boot_req("luckynations/main")
boot_req("mechanics/main")
boot_req("mongols/main")   -- <— this is the one we want to reach
boot_req("nicknames/main")
boot_req("startingbattles/main")
boot_req("story/main")
boot_req("timurids/main")

boot_req("challenges/main")
boot_req("ironman/main")

boot_req("pretender_crash_stopgap")
boot_req("civil_war_fix")
