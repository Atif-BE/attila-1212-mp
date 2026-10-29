# Victory objectives in MP (campaign data, not scripts)

**MP status:** BROKEN in 1212 MP. The Objectives screen is empty (reported by the user, 2026-10-29).

## VICT-1 MEDIUM — 1212's start position has no multiplayer victory missions
- **Where:** `campaigns/main_attila/startpos.esf` in `1212compbuild_v2.pack` (7.7 MB), compared with vanilla's loose `data/campaigns/main_attila/startpos.esf`. Both have a `VICTORY_MISSIONS_BLOCK`.
  - **Vanilla** defines the SP victory missions (`att_victory_mission_1_success`, `att_victory_mission_2_military_victory`, `att_victory_mission_2_cultural_victory`, `att_victory_mission_3_divine_triumph`) **plus** `att_victory_mp_coop` and `att_victory_mp_versus`, and the `att_mp_coop` / `att_mp_versus` victory types.
  - **1212's** start position only has the four SP missions.
- **What:** MP campaigns use the co-op / versus victory missions. 1212 rebuilt the start position without them, so in MP there is no victory mission to show.
- **Not scripts:** no 1212 Lua touches victory conditions. `mk1212_global_ui.lua:86-99` only sets `MISSION_PANEL_OPEN` when the screen opens. Unrelated to desyncs: it is the same on every machine.
- **Fix options (undecided):**
  1. **Patch the start position:** ship a copy of 1212's `startpos.esf` with the MP victory missions added, overriding 1212's. That needs an ESF editor (not built), and makes the fixes pack about 8 MB and tied to 1212's exact start position, which is redone on every 1212 map/faction update.
  2. **Scripted objectives:** at a new MP campaign, issue each human a scripted mission (e.g. 1212's own SP victory goals, or a co-op goal) through the mission system. These would appear under Missions, not as a true victory condition, and would not end the campaign.
  3. **Ask the 1212 team** to include the MP victory missions in their start position. This is the cleanest fix, since it belongs to their data.
- **Status:** OPEN, recorded only.
