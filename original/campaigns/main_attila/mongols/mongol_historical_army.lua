-----------------------------------------------------------------------------------
--  Mongol Historical Army: Hülegü (two-army, same-turn Ilkhanate fire, post-appoint bundles)
--  Incidents removed. Shows a message_event announcing "Hülegü at the walls of Baghdad"
--  to the human player(s) as soon as the armies spawn.
-----------------------------------------------------------------------------------

local DEBUG = true
local function log(msg) if dev and dev.log and DEBUG then dev.log("HISTARMY: "..tostring(msg)) end end
log("file loaded (same-turn Ilkhanate fire)")

-- global kill switch
if rawget(_G, "MK_HISTORICAL_ARMY_ENABLED") == false then log("disabled via flag"); return end

-----------------------------------------------------------------------------------
-- Config
-----------------------------------------------------------------------------------
local ILKHANATE_KEY  = rawget(_G, "TOLUI_KEY") or "mk_fact_ilkhanate"
local ABBASID_KEY    = "mk_fact_abbasids"
local DILEMMA_KEY    = "mk_dilemma_army_spawn_hulegu"

-- Message-event text keys (same shape as your working HRE election event)
local MSG_TITLE_KEY = "message_event_text_text_mk_event_hulegu_title"
local MSG_DESC_KEY  = "message_event_text_text_mk_event_hulegu_description"

-- Saved state
local SV_ANNOUNCE_PENDING = "mk_hulegu_announce_pending"  -- set when both armies spawn

-- Region + 4 candidate tiles (Baghdad/Ctesiphon area)
local POP_OUT_REGION_KEY = "att_reg_asorstan_ctesiphon"
local CANDIDATE_TILES = {
  {x=749, y=246}, -- #1
  {x=741, y=246}, -- #2
  {x=742, y=254}, -- #3
  {x=738, y=259}, -- #4
}

-- Upkeep: use Mongol invasion bundle (apply AFTER appointment)
local MK_INVADE_UPKEEP_BUNDLE_KEY   = "mk_bundle_army_mongol_invasion"
local MK_INVADE_UPKEEP_BUNDLE_TURNS = 25

-- Cash relief (unchanged)
local RELIEF_PER_TURN = 15000
local RELIEF_TURNS    = 5

-- Units
local MAIN_UNITS = {
  "mk_ilkhan_t1_dismounted_nokor","mk_ilkhan_t1_dismounted_nokor","mk_ilkhan_t1_dismounted_nokor",
  "mk_ilkhan_t1_dismounted_nokor","mk_ilkhan_t1_dismounted_nokor","mk_ilkhan_t1_dismounted_nokor",
  "mk_mon_t1_trebuchet","mk_mon_t1_trebuchet",
  "mk_mon_t1_catapult","mk_mon_t1_catapult",
  "mk_ilkhan_t1_dismounted_nokor","mk_ilkhan_t1_dismounted_nokor","mk_ilkhan_t1_dismounted_nokor",
  "mk_ilkhan_t1_dismounted_nokor","mk_ilkhan_t1_dismounted_nokor","mk_ilkhan_t1_dismounted_nokor",
  "mk_ilkhan_t1_tserig_crossbowmen","mk_ilkhan_t1_tserig_crossbowmen","mk_ilkhan_t1_tserig_crossbowmen"
}
local SECONDARY_UNITS = {
  "mk_ilkhan_t1_nokor","mk_ilkhan_t1_nokor","mk_ilkhan_t1_nokor",
  "mk_ilkhan_t1_nokor","mk_ilkhan_t1_nokor","mk_ilkhan_t1_nokor",
  "mk_ilkhan_t1_dismounted_nokor","mk_ilkhan_t1_dismounted_nokor","mk_ilkhan_t1_dismounted_nokor",
  "mk_ilkhan_t1_dismounted_nokor","mk_ilkhan_t1_dismounted_nokor","mk_ilkhan_t1_dismounted_nokor"
}
local HULEGU_NAME_KEY = "names_name_2147363467" -- Hülegü

-- Hülegü reaches Baghdad in 1258 (early 1258). GetTurnFromYear (common/mk1212_common.lua) gives the turn for a year;
-- the 4TPY submod replaces it with its 4-turns-per-year version, so this works for 2 TPY (turn 93) and 4TPY (turn 185).
-- Worked out when needed, after every script (and 4TPY) has loaded. Falls back to 2 TPY if the function is missing.
local HULEGU_YEAR = 1258

local function hulegu_trigger_turn()
  if type(GetTurnFromYear) == "function" then
    return GetTurnFromYear(HULEGU_YEAR)
  end
  return (HULEGU_YEAR - 1212) * 2 + 1
end

-----------------------------------------------------------------------------------
-- Saved state
-----------------------------------------------------------------------------------
local SV_FIRE_NEXT_ILK   = "mk_hulegu_fire_next_ilk"     -- set by dilemma choice, consumed on Ilkhanate FTS
local SV_DONE            = "mk_hulegu_done"              -- full flow completed once
local SV_ANNOUNCED       = "mk_hulegu_announced"         -- message popup done once

local SV_HULEGU_CQI      = "mk_hulegu_cqi"

-- main army
local SV_MAIN_MF_CQI     = "mk_hulegu_main_mf_cqi"
local SV_MAIN_GEN_CQI    = "mk_hulegu_main_gen_cqi"
local SV_MAIN_TILE_IDX   = "mk_hulegu_main_tile_idx"

-- secondary army
local SV_SEC_MF_CQI      = "mk_hulegu_sec_mf_cqi"
local SV_SEC_GEN_CQI     = "mk_hulegu_sec_gen_cqi"
local SV_SEC_TILE_IDX    = "mk_hulegu_sec_tile_idx"

-- other
local SV_RELIEF_TURNS    = "mk_hulegu_relief_turns"
local SV_WAR_DONE        = "mk_hulegu_war_done"

-----------------------------------------------------------------------------------
-- Helpers
-----------------------------------------------------------------------------------
local function gv(k) return cm:get_saved_value(k) end
local function sv(k, v) cm:set_saved_value(k, v) end

local function fac(key)
  local w = cm:model() and cm:model():world(); if not w then return nil end
  local f = w:faction_by_key(key)
  if f and not f:is_null_interface() then return f end
  return nil
end

local function snapshot_char_cqis(fct)
  local seen = {}; if not fct then return seen end
  local cl = fct:character_list()
  for i = 0, cl:num_items()-1 do
    local c = cl:item_at(i); if not c:is_null_interface() then seen[c:command_queue_index()] = true end
  end
  return seen
end

local function first_new_char_with_force(prev, fct)
  if not fct then return nil end
  local cl = fct:character_list()
  for i = 0, cl:num_items()-1 do
    local c = cl:item_at(i)
    if not c:is_null_interface() and c:has_military_force() and not prev[c:command_queue_index()] then
      return c
    end
  end
  return nil
end

local function ensure_war_once(attacker_key, defender_key, tag)
  if gv(SV_WAR_DONE) then return true end
  if not (fac(attacker_key) and fac(defender_key)) then log("war: missing faction(s)"); return false end
  local ok=false
  if cm and cm.force_declare_war then
    ok = pcall(function() cm:force_declare_war(attacker_key, defender_key) end) or
         pcall(function() cm:force_declare_war(attacker_key, defender_key, true, true) end)
  end
  if (not ok) and cm and cm.get_game_interface then
    local gi = cm:get_game_interface()
    if gi and gi.force_declare_war then
      ok = pcall(function() gi:force_declare_war(attacker_key, defender_key, true, true) end)
    end
  end
  log("war("..(tag or "?").."): "..tostring(ok))
  if ok then sv(SV_WAR_DONE, true) end
  return ok
end

local function zero_ap(cqi)
  if type(cm.zero_action_points)=="function" and cqi then
    pcall(function() cm:zero_action_points("character_cqi:"..cqi) end)
  end
end

local function apply_invasion_upkeep_to_gen(gen_cqi, label)
  if not gen_cqi then return false end
  local ok=false
  if type(cm.apply_effect_bundle_to_characters_force)=="function" then
    ok = pcall(function()
      cm:apply_effect_bundle_to_characters_force(
        MK_INVADE_UPKEEP_BUNDLE_KEY,
        gen_cqi,
        MK_INVADE_UPKEEP_BUNDLE_TURNS,
        true
      )
    end)
  end
  log(("bundle(mk_invasion) → %s gen=%s (%s)"):format(tostring(ok), tostring(gen_cqi), label or "?"))
  if (not ok) and type(cm.callback)=="function" then
    cm:callback(function()
      local ok2 = pcall(function()
        cm:apply_effect_bundle_to_characters_force(MK_INVADE_UPKEEP_BUNDLE_KEY, gen_cqi, MK_INVADE_UPKEEP_BUNDLE_TURNS, true)
      end)
      log(("bundle retry → %s gen=%s (%s)"):format(tostring(ok2), tostring(gen_cqi), label or "?"))
    end, 0.1)
  end
  return ok
end

local function dump_state(tag)
  log(("[STATE %s] DONE=%s HUL=%s MAIN(mf:%s gen:%s idx:%s) SEC(mf:%s gen:%s idx:%s) RELIEF=%s FIRE_NEXT=%s")
    :format(tag or "?",
      tostring(gv(SV_DONE)),
      tostring(gv(SV_HULEGU_CQI)),
      tostring(gv(SV_MAIN_MF_CQI)), tostring(gv(SV_MAIN_GEN_CQI)), tostring(gv(SV_MAIN_TILE_IDX)),
      tostring(gv(SV_SEC_MF_CQI)),  tostring(gv(SV_SEC_GEN_CQI)),  tostring(gv(SV_SEC_TILE_IDX)),
      tostring(gv(SV_RELIEF_TURNS)),
      tostring(gv(SV_FIRE_NEXT_ILK))
    ))
end

local function announce_hulegu_to(faction_key)
  local ok = pcall(function()
    cm:show_message_event(
      faction_key,
      MSG_TITLE_KEY,
      "",                                -- (string context, like HRE uses their faction string)
      MSG_DESC_KEY,
      true,
      936                                -- reuse the same extra int param the HRE script uses
    )
  end)
  log("Hülegü announce -> "..tostring(ok).." for "..tostring(faction_key))
  return ok
end

local function general_cqi_for_force(f_key, mf_cqi)
  local f = fac(f_key); if not f or not mf_cqi then return nil end
  local cl = f:character_list()
  for i = 0, cl:num_items()-1 do
    local c = cl:item_at(i)
    if not c:is_null_interface() and c:has_military_force() then
      local mf = c:military_force()
      if mf and not mf:is_null_interface() and mf:command_queue_index()==mf_cqi then
        return c:command_queue_index()
      end
    end
  end
  return nil
end

local function apply_invasion_upkeep_to_force(mf_cqi, label)
  if not mf_cqi then return false end
  local ok=false
  if type(cm.apply_effect_bundle_to_force)=="function" then
    ok = pcall(function()
      cm:apply_effect_bundle_to_force(MK_INVADE_UPKEEP_BUNDLE_KEY, mf_cqi, MK_INVADE_UPKEEP_BUNDLE_TURNS)
    end)
  end
  log(("bundle(mk_invasion) to FORCE → %s mf=%s (%s)"):format(tostring(ok), tostring(mf_cqi), label or "?"))

  if not ok then
    local gen_cqi = general_cqi_for_force(ILKHANATE_KEY, mf_cqi)
    if gen_cqi then
      ok = apply_invasion_upkeep_to_gen(gen_cqi, (label or "?").." fallback-char")
    else
      log("bundle fallback: no general found for mf="..tostring(mf_cqi))
    end
  end
  return ok
end

local function ensure_vassal_once(master_key, vassal_key, tag)
  if not (fac(master_key) and fac(vassal_key)) then log("vassal: missing faction(s)"); return false end
  local ok = false
  if cm and cm.force_make_vassal then
    ok = pcall(function() cm:force_make_vassal(master_key, vassal_key) end)
  end
  if (not ok) and cm and cm.get_game_interface then
    local gi = cm:get_game_interface()
    if gi and gi.force_make_vassal then
      ok = pcall(function() gi:force_make_vassal(master_key, vassal_key) end)
    end
  end
  log("vassal("..(tag or "?").."): "..tostring(ok).." "..tostring(master_key).." <- "..tostring(vassal_key))
  return ok
end

-----------------------------------------------------------------------------------
-- Spawning (4-tile fallback) – returns via callback when both are up
-----------------------------------------------------------------------------------
local function spawn_force_over_candidates(units_tbl, reserved_idx, mf_sv, gen_sv, tileidx_sv, tag, done_cb)
  local fct = fac(ILKHANATE_KEY); if not fct then log("spawn("..tag.."): no Ilkhanate"); if done_cb then done_cb(false) end; return end
  local units = table.concat(units_tbl, ",")
  local tried = {}

  local function try_index(idx)
    local tile = CANDIDATE_TILES[idx]; if not tile then return false end
    if idx == reserved_idx or tried[idx] then return false end
    tried[idx] = true

    local before = snapshot_char_cqis(fct)
    local force_key = "hulegu_force_"..tostring(cm:model():turn_number()).."_"..(tag or "?").."_"..tostring(idx)
    log(("create %s at #%d (%d,%d) %s"):format(tag or "?", idx, tile.x, tile.y, POP_OUT_REGION_KEY))

    cm:create_force(ILKHANATE_KEY, units, POP_OUT_REGION_KEY, tile.x, tile.y, force_key, true, function()
      local tries, max_tries = 0, 12
      local function probe()
        tries = tries + 1
        local gen = first_new_char_with_force(before, fct)
        if not gen then
          if tries < max_tries and type(cm.callback)=="function" then cm:callback(probe, 0.25) else
            for nxt=1,#CANDIDATE_TILES do if not tried[nxt] and nxt ~= reserved_idx then return try_index(nxt) end end
            log("spawn("..(tag or "?")..") failed at all candidates"); if done_cb then done_cb(false) end
          end
          return
        end

        local mf = gen:military_force(); if not mf or mf:is_null_interface() then return end
        local mf_cqi, gen_cqi = mf:command_queue_index(), gen:command_queue_index()
        sv(mf_sv, mf_cqi); sv(gen_sv, gen_cqi); sv(tileidx_sv, idx)
        log(tag.." OK mf="..mf_cqi.." gen="..gen_cqi.." (tile#"..idx..")")

        zero_ap(gen_cqi)
        if type(cm.callback)=="function" then cm:callback(function() zero_ap(gen_cqi) end, 0.1) end

        -- arm/extend cash relief
        local current = tonumber(gv(SV_RELIEF_TURNS)) or 0
        if current < RELIEF_TURNS then sv(SV_RELIEF_TURNS, RELIEF_TURNS) end

        if done_cb then done_cb(true) end
      end
      probe()
    end)

    return true
  end

  for i=1,#CANDIDATE_TILES do
    if try_index(i) then return end
  end
  if done_cb then done_cb(false) end
end

local function spawn_both_armies_then(cb)
  spawn_force_over_candidates(MAIN_UNITS, nil, SV_MAIN_MF_CQI, SV_MAIN_GEN_CQI, SV_MAIN_TILE_IDX, "MAIN", function(ok_main)
    if not ok_main then if cb then cb(false) end; return end
    local reserved_idx = gv(SV_MAIN_TILE_IDX)
    spawn_force_over_candidates(SECONDARY_UNITS, reserved_idx, SV_SEC_MF_CQI, SV_SEC_GEN_CQI, SV_SEC_TILE_IDX, "SEC", function(ok_sec)
      if cb then cb(ok_sec) end
    end)
  end)
end

-----------------------------------------------------------------------------------
-- Hülegü
-----------------------------------------------------------------------------------
local function spawn_hulegu_statesman_once()
  if gv(SV_HULEGU_CQI) then return true end
  local ok = pcall(function()
    cm:spawn_character_into_family_tree(ILKHANATE_KEY, HULEGU_NAME_KEY, "", "", "", 41, true, "", "", false, "", false, true)
  end)
  log("spawn hulegu statesman -> "..tostring(ok))

  local f = fac(ILKHANATE_KEY); if not f then return false end
  local cl = f:character_list()
  local newest_cqi
  for i = 0, cl:num_items()-1 do
    local c = cl:item_at(i)
    if not c:is_null_interface() and not c:has_military_force() then newest_cqi = c:command_queue_index() end
  end
  if newest_cqi then sv(SV_HULEGU_CQI, newest_cqi); log("hulegu cqi="..newest_cqi); return true end
  return false
end

local function is_general_of_force(f_key, gen_cqi, mf_cqi)
  local f = fac(f_key); if not f then return false end
  local cl = f:character_list()
  for i = 0, cl:num_items()-1 do
    local c = cl:item_at(i)
    if not c:is_null_interface() and c:has_military_force() then
      local mf = c:military_force()
      if mf and not mf:is_null_interface() and mf:command_queue_index()==mf_cqi and c:command_queue_index()==gen_cqi then
        return true
      end
    end
  end
  return false
end

local function appoint_hulegu_to_most_expensive_with_retries()
  local h_cqi, mf_main = gv(SV_HULEGU_CQI), gv(SV_MAIN_MF_CQI)
  if not h_cqi or not mf_main then log("appoint: missing CQIs"); return false end
  if type(cm.appoint_character_to_most_expensive_force) ~= "function" then log("appoint: API missing"); return false end

  local function try_once(tag)
    local ok = pcall(function() cm:appoint_character_to_most_expensive_force("character_cqi:"..h_cqi) end)
    log("appoint("..tag..") -> "..tostring(ok))
    local ours = is_general_of_force(ILKHANATE_KEY, h_cqi, mf_main)
    log("appoint verify ours="..tostring(ours))
    return ours
  end

  if try_once("immediate") then return true end
  if type(cm.callback)=="function" then
    for _,dt in ipairs{0.05, 0.15, 0.35} do
      cm:callback(function()
        if not is_general_of_force(ILKHANATE_KEY, h_cqi, mf_main) then
          if try_once("retry "..tostring(dt)) then return end
        end
      end, dt)
    end
    cm:add_listener("MK_Hul_T3_EndAppoint","FactionTurnEnd",true,function(ctx)
      local f = ctx and ctx:faction()
      if f and not f:is_null_interface() and f:name()==ILKHANATE_KEY then
        if not is_general_of_force(ILKHANATE_KEY, h_cqi, mf_main) then try_once("EOT") end
        cm:remove_listener("MK_Hul_T3_EndAppoint")
      end
    end,false)
  end
  return false
end

-----------------------------------------------------------------------------------
-- Execution on Ilkhanate FTS (same round as choice)
-----------------------------------------------------------------------------------
local function execute_flow_on_ilkhan_turn()
  if gv(SV_DONE) then return true end

  ensure_war_once(ILKHANATE_KEY, ABBASID_KEY, "ILKTURN")

  if not gv(SV_HULEGU_CQI) then
    if not spawn_hulegu_statesman_once() then
      log("halt: failed to spawn Hülegü")
      return false
    end
  end

  spawn_both_armies_then(function(ok_both)
    if not ok_both then
      log("halt: armies spawn failure")
      return
    end

    -- Arm the one-time announcement so the next human FTS gets the popup
    if not gv(SV_ANNOUNCED) then
      sv(SV_ANNOUNCE_PENDING, true)
      log("Hülegü popup armed (will show on next human FTS)")
    end

    -- appointment first (uses current upkeep; bundles applied after)
    appoint_hulegu_to_most_expensive_with_retries()

    -- apply upkeep bundles to both
    local mf_main, mf_sec = gv(SV_MAIN_MF_CQI), gv(SV_SEC_MF_CQI)
    apply_invasion_upkeep_to_force(mf_main, "MAIN")
    apply_invasion_upkeep_to_force(mf_sec,  "SEC")
    if type(cm.callback)=="function" then
      cm:callback(function()
        local main_gen, sec_gen = gv(SV_MAIN_GEN_CQI), gv(SV_SEC_GEN_CQI)
        apply_invasion_upkeep_to_gen(main_gen, "MAIN")
        apply_invasion_upkeep_to_gen(sec_gen,  "SEC")
        sv(SV_RELIEF_TURNS, math.max(tonumber(gv(SV_RELIEF_TURNS)) or 0, RELIEF_TURNS))
        sv(SV_DONE, true); sv(SV_FIRE_NEXT_ILK, false)
        log("complete — bundles applied, flow done")
        dump_state("done")
      end, 0.2)
    else
      local main_gen, sec_gen = gv(SV_MAIN_GEN_CQI), gv(SV_SEC_GEN_CQI)
      apply_invasion_upkeep_to_gen(main_gen, "MAIN")
      apply_invasion_upkeep_to_gen(sec_gen,  "SEC")
      sv(SV_RELIEF_TURNS, math.max(tonumber(gv(SV_RELIEF_TURNS)) or 0, RELIEF_TURNS))
      sv(SV_DONE, true); sv(SV_FIRE_NEXT_ILK, false)
      log("complete — bundles applied, flow done (no-callback path)")
      dump_state("done")
    end
  end)

  return true
end

function ApplyMongolInvasionBundle(CQI)
  -- CQI is the general’s CQI from create_force callback.
  local mdl = (cm and cm.model and cm:model())  -- guard in case this runs too early
  if not mdl then return end

  local character = mdl:character_for_command_queue_index(CQI)
  if not character or character:is_null_interface() or not character:has_military_force() then return end

  local force = character:military_force()
  if not force or force:is_null_interface() then return end
  local force_cqi = force:command_queue_index()

  local BUNDLE_KEY = MK_INVADE_UPKEEP_BUNDLE_KEY
  local DURATION   = MK_INVADE_UPKEEP_BUNDLE_TURNS

  -- Prefer applying to the FORCE; fall back to the character’s force bundle API.
  local applied = false
  if type(cm.apply_effect_bundle_to_force) == "function" then
    applied = pcall(function() cm:apply_effect_bundle_to_force(BUNDLE_KEY, force_cqi, DURATION) end)
           or pcall(function() cm:apply_effect_bundle_to_force(BUNDLE_KEY, force_cqi, DURATION, true) end)
  end
  if (not applied) and type(cm.apply_effect_bundle_to_characters_force) == "function" then
    applied = pcall(function() cm:apply_effect_bundle_to_characters_force(BUNDLE_KEY, CQI, DURATION, true) end)
  end

  -- Light retry in case interfaces aren’t fully ready yet.
  if (not applied) and type(cm.callback) == "function" then
    cm:callback(function()
      pcall(function() cm:apply_effect_bundle_to_force(BUNDLE_KEY, force_cqi, DURATION) end)
      pcall(function() cm:apply_effect_bundle_to_characters_force(BUNDLE_KEY, CQI, DURATION, true) end)
    end, 0.1)
  end

  log(("bundle(%s) applied to mf=%s (ok=%s)"):format(BUNDLE_KEY, tostring(force_cqi), tostring(applied)))
end

-----------------------------------------------------------------------------------
-- Dilemma flow → schedule for *next Ilkhanate FTS* (same round)
-----------------------------------------------------------------------------------
local function trigger_hulegu_dilemma_for_abbasids()
  if gv(SV_DONE) or gv(SV_FIRE_NEXT_ILK) then return false end
  local f = fac(ABBASID_KEY); if not f or not f:is_human() then return false end
  log("Triggering dilemma: "..DILEMMA_KEY.." for Abbasids")
  pcall(function() cm:trigger_dilemma(ABBASID_KEY, DILEMMA_KEY) end)
  return true
end

cm:add_listener("MK_Hulegu_DilemmaChoice","DilemmaChoiceMadeEvent",true,function(ctx)
  if ctx and ctx:dilemma()==DILEMMA_KEY then
    local idx = ctx:choice() -- 0 = submit/vassal, 1 = invasion
    log("Dilemma choice index = "..tostring(idx).." → schedule/action")
    if idx == 1 then
      -- invasion path (existing behavior)
      sv(SV_FIRE_NEXT_ILK, true)
    elseif idx == 0 then
      -- submit/vassal path: try to create vassalage immediately and mark flow done
      local made = ensure_vassal_once(ILKHANATE_KEY, ABBASID_KEY, "CHOICE")
      if made then
        -- Stop the invasion flow from arming on later turns
        sv(SV_FIRE_NEXT_ILK, false)
        sv(SV_DONE, true)
        -- Optional: clear any partial state just in case
        sv(SV_MAIN_MF_CQI, false); sv(SV_MAIN_GEN_CQI, false); sv(SV_MAIN_TILE_IDX, false)
        sv(SV_SEC_MF_CQI,  false); sv(SV_SEC_GEN_CQI,  false); sv(SV_SEC_TILE_IDX,  false)
        sv(SV_RELIEF_TURNS, false)
        log("Submit path: Abbasids made vassal of Ilkhanate. Flow marked DONE.")
      else
        -- Fallback: if vassalization API fails for any reason, proceed with invasion to avoid a dead state
        log("Submit path: vassalization FAILED → falling back to invasion scheduling")
        sv(SV_FIRE_NEXT_ILK, true)
      end
    end
  end
end,true)

-----------------------------------------------------------------------------------
-- Driver
-----------------------------------------------------------------------------------
local function on_fts(ctx)
  local f = ctx and ctx:faction(); if not f or f:is_null_interface() then return end
  local name = f:name()

  -- Ilkhanate turn: fire if scheduled (do this first, so human Ilkhanate sees popup same FTS)
  if name == ILKHANATE_KEY and gv(SV_FIRE_NEXT_ILK) and not gv(SV_DONE) then
    log("FIRE (Ilkhanate turn) — spawning both, then appoint, then bundles")
    dump_state("pre-fire")
    execute_flow_on_ilkhan_turn()
  end

  -- One-time popup: first human who gets a turn after the spawn
  if f:is_human() and gv(SV_ANNOUNCE_PENDING) and not gv(SV_ANNOUNCED) then
    if announce_hulegu_to(name) then
      sv(SV_ANNOUNCE_PENDING, false)
      sv(SV_ANNOUNCED, true)
      log("Hülegü popup shown to "..name)
    end
  end

  -- small economy relief ticks for Ilkhanate only
  if name == ILKHANATE_KEY then
    local r = tonumber(gv(SV_RELIEF_TURNS)) or 0
    if r > 0 then
      if type(cm.treasury_mod)=="function" then
        pcall(function() cm:treasury_mod(ILKHANATE_KEY, RELIEF_PER_TURN) end)
      end
      sv(SV_RELIEF_TURNS, r - 1)
      log("econ relief +"..RELIEF_PER_TURN.." applied ("..tostring(r - 1).." Ilkhanate turns left)")
    end
  end

  -- Year 1258 bootstrap (AI Abbasids auto choose invasion; human gets dilemma)
  if name == ABBASID_KEY then
    local turn = cm:model():turn_number()
    if turn == hulegu_trigger_turn() and (not gv(SV_DONE)) and (gv(SV_FIRE_NEXT_ILK) ~= true) then
      local ab = fac(ABBASID_KEY)
      if ab and not ab:is_null_interface() and ab:is_human() then
        log("1258 gate reached on Abbasid human turn — triggering dilemma")
        trigger_hulegu_dilemma_for_abbasids()
      else
        log("1258 gate reached — Abbasids AI or gone, scheduling Ilkhanate fire on their FTS")
        sv(SV_FIRE_NEXT_ILK, true)
      end
    end
  end

  -- Cleanup when fully done (relief finished)
  if gv(SV_DONE) and (tonumber(gv(SV_RELIEF_TURNS)) or 0) <= 0 then
    if type(cm.remove_listener)=="function" then
      cm:remove_listener("MK_Hulegu_TurnGate")
      cm:remove_listener("MK_Hulegu_DilemmaChoice")
    end
    log("complete — listeners removed")
  end
end

local function register_flow()
  log("listeners registering")
  cm:add_listener("MK_Hulegu_TurnGate","FactionTurnStart",true,on_fts,true)
  log("listeners registered")
end

local _ADDED=false
function MK_HISTARMY_Init()
  if rawget(_G,"MK_HISTORICAL_ARMY_ENABLED")==false then return end
  if not _ADDED then _ADDED=true; register_flow() end
end

cm:register_first_tick_callback(function() MK_HISTARMY_Init() end)
