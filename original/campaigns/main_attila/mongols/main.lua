-----------------------------------------------------------------------------------------------
--  MEDIEVAL KINGDOMS 1212 - MONGOLS: MAIN
--  By: DETrooper and Tycherious
-----------------------------------------------------------------------------------------------

if rawget(_G, "MK_HISTORICAL_ARMY_ENABLED") == nil then
  _G.MK_HISTORICAL_ARMY_ENABLED = false
end

local function dlog(msg) if dev and dev.log then dev.log(msg) end end
dlog("MONGOLS: FLAG=" .. tostring(_G.MK_HISTORICAL_ARMY_ENABLED))

require("mongols/mongol_invasion")
require("mongols/mongol_lists")

local function safe_require(path)
  local ok, err = pcall(require, path)
  if not ok then
    dlog("MONGOLS: require failed: " .. path .. " -> " .. tostring(err))
    script_error("Mongols require failed: " .. path .. " -> " .. tostring(err))
  end
  return ok
end

if _G.MK_HISTORICAL_ARMY_ENABLED then
  if safe_require("mongols/mongol_historical_army") then
    dlog("MONGOLS: historical army script loaded successfully")
    if type(MK_HISTARMY_Init) == "function" then
      local ok, err = pcall(MK_HISTARMY_Init)
      if ok then
        dlog("MONGOLS: historical army listeners initialized")
      else
        script_error("MK_HISTARMY_Init failed: " .. tostring(err))
      end
    else
      script_error("MK_HISTARMY_Init not found after require")
    end
  end
else
  dlog("MONGOLS: historical army disabled via flag")
end

function Mongol_Initializer()
  Add_Mongol_Invasion_Listeners()
  dlog("MONGOLS: Add_Mongol_Invasion_Listeners registered")
  if _G.MK_HISTORICAL_ARMY_ENABLED and type(MK_HISTARMY_Init) == "function" then
    local ok, err = pcall(MK_HISTARMY_Init)
    if ok then dlog("MONGOLS: MK_HISTARMY_Init invoked from Mongol_Initializer")
    else script_error("MK_HISTARMY_Init (from initializer) failed: " .. tostring(err)) end
  end
end
