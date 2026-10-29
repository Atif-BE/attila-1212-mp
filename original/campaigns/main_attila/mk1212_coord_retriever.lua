------------------------------------------------------------------------------
------------------------------------------------------------------------------
-- X/Y Coordinate Retriever (Attila) 
-- Inspired by Jake Armitage / Mitch mod ideas
-- Revised: 2025-09-04 by Tycherious for for MK1212
------------------------------------------------------------------------------
------------------------------------------------------------------------------
--
-- [[ Instructions for use in other Attila mods ]]
-- 1. Place this file under your campaign folder, e.g.:
--      script/campaigns/main_attila/yourmod_coord_retriever.lua
-- 2. In your campaign start script (e.g. yourmod_start.lua), add:
--      local DEV_XY = true
--      if DEV_XY then
--        local ok, err = pcall(require, "campaigns.main_attila.yourmod_coord_retriever")
--        if not ok then out("DEV_XY failed: "..tostring(err)) end
--      end
-- 3. Launch game, click settlements/characters, check lua.log
--    (or enable WRITE_FILES below to output .txt logs).
-- ---------------------------------------------------------------------------

module(..., package.seeall)
_G.main_env = getfenv(1)

scripting = require "lua_scripts.EpisodicScripting"

-- ===== Config (keep it simple) =====
local WRITE_FILES = false            -- set true if you want xy_SETT.txt / xy_CHAR.txt
local FILE_SETT   = "xy_SETT.txt"
local FILE_CHAR   = "xy_CHAR.txt"

-- ===== Logger =====
local log = (dev and dev.log) or out

-- ===== File helper (no-op unless WRITE_FILES = true) =====
local function write_file(path, text)
  if not WRITE_FILES then return end
  local ok, fh = pcall(io.open, path, "a")
  if ok and fh then fh:write(text.."\n"); fh:close()
  else log("XY: failed to open file: "..tostring(path)) end
end

-- ===== Startup =====
local function on_world_created(_)
  log("XY: ---- session start ----")
  if WRITE_FILES then
    write_file(FILE_SETT, "---- NEW SESSION "..os.date().." ----")
    write_file(FILE_CHAR, "---- NEW SESSION "..os.date().." ----")
  end
end

-- ===== Settlement selection =====
function _FUN_OnSettlementSelected_XY(context)
  if not context then return end
  local gr = context:garrison_residence()
  if not gr or gr:is_null_interface() then return end

  local sett = gr:settlement_interface()
  if not sett or sett:is_null_interface() then return end

  local x, y = sett:logical_position_x(), sett:logical_position_y()

  local region_key = "?"
  local region = gr:region()
  if region and not region:is_null_interface() then region_key = region:name() end

  local sett_name = (sett.name and sett:name()) or "?"

  local line = string.format("XY-SETT: region=%s | settlement=%s | x=%d | y=%d",
                             region_key, sett_name, x, y)
  log(line)
  write_file(FILE_SETT, line)
end

-- ===== Character selection =====
function _FUN_OnCharacterSelected_XY(context)
  if not context then return end
  local char = context:character()
  if not char or char:is_null_interface() then return end

  local x, y = char:logical_position_x(), char:logical_position_y()
  local cqi  = (char.command_queue_index and char:command_queue_index()) or -1

  local fac = char:faction()
  local faction_key = (fac and not fac:is_null_interface()) and fac:name() or "?"

  local line = string.format("XY-CHAR: cqi=%d | faction=%s | x=%d | y=%d",
                             cqi, faction_key, x, y)
  log(line)
  write_file(FILE_CHAR, line)
end

-- ===== Hooks =====
scripting.AddEventCallBack("WorldCreated",       on_world_created)
scripting.AddEventCallBack("SettlementSelected", _FUN_OnSettlementSelected_XY)
scripting.AddEventCallBack("CharacterSelected",  _FUN_OnCharacterSelected_XY)
