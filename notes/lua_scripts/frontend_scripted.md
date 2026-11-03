# lua_scripts/frontend_scripted.lua (+ frontend_challenges.lua)
**MP status:** FRONTEND — runs in the main menu, not the campaign. It matters for MP only because it writes per-machine `ScriptedValueRegistry` flags that campaign scripts read on a new game.
**Purpose:** Main-menu customisation; the Ironman / Lucky Nations checkboxes (frontend_scripted) and the challenge toggles (frontend_challenges) are persisted through `svr:SaveBool`.

## Findings

### FE-1 MEDIUM — Campaign options travel through machine-local `svr`, not through the MP lobby
- **Status:** RESOLVED by LUCK-1, IRON-1 and CHAL-1 (2026-10-29), no change | Confidence: HIGH
- **Reason:** the campaign scripts force Lucky Nations, Ironman and every challenge off in MP, whatever each PC's `svr` holds, so the per-machine options no longer reach the campaign.
- Where: `original/lua_scripts/frontend_scripted.lua:107-108` (reset `SBOOL_IRONMAN_ENABLED`/`SBOOL_LUCKY_NATIONS_ENABLED` to false in `ChangeFrontend` on UI creation), `:120-136` (checkbox clicks set them); `original/lua_scripts/frontend_challenges.lua:51-57` (all `SBOOL_challenge_*` reset to false on every `FrontendScreenTransition`), `:200-204` (`UpdateChallenges`, `pairs` over toggles). Campaign readers: `challenges/main.lua:21-25`, `ironman/ironman.lua:19`, `luckynations/lucky_nations.lua:16` (other areas).
- What: each machine's campaign reads its own registry on a new game. Today MP stays consistent only because the frontend resets these flags to false on UI creation / screen transition, and the checkboxes live on the SP campaign screen.
- Why it is fragile: if a reset does not run on some machine (frontend script error, a path that skips the transition, a future change that exposes the options in the MP lobby), host and client start with different option sets. Different listeners would then be registered (Ironman/Lucky Nations/Challenges), which is a desync from turn 1. Whether those campaign readers are additionally gated by `cm:is_multiplayer()` is for those areas' notes.
- Fix direction: in MP, force these options off (or derive them from synced campaign state) in the campaign scripts rather than trusting `svr`.

## Other frontend scripts (classified, no MP findings)
- `frontend_cb_crash_fix.lua`: custom-battle preference cleanup (local `io`/`os.remove` under %APPDATA%). FRONTEND.
- `frontend_changelog.lua`, `frontend_discord.lua` (`os.execute` browser), `frontend_mp_campaign.lua` (MP disclaimer text listing which features are disabled), `frontend_pack_check.lua` (reads `used_mods.txt`), `frontend_start_date.lua`, `frontend_strings.lua`: FRONTEND, UI only.
- `frontend_disclaimer.lua`: FRONTEND, not loaded (commented out at frontend_scripted.lua:78). It contains the same slots-exe writer as SLOT-1 (notes/mk1212_slots.md).
