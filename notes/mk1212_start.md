# mk1212_start.lua
**MP status:** ACTIVE — `start_game_all_factions()` is called from the first-tick callback on every machine (scripting.lua:87-97). It gates Change Capital to SP and has the Networking listeners commented out (`mk1212_start.lua:75-79`).
**Purpose:** First-tick bootstrap: on a new game, sends the intro message to each human and strips the group-trait bundles; then calls every area `*_Initializer()` / `Add_*_Listeners()` in a fixed order.

## Findings

### START-1 MEDIUM (E1) — Initializers run in a sequence with no protection, so one error on one machine skips everything after it
- **Status:** FIXED (2026-10-29) | Confidence: HIGH
- **Fix:** `start_game_all_factions` (`src/campaigns/main_attila/mk1212_start.lua`) runs each initializer through a local `Run_Initializer`. An initializer that errors, or one that is nil because its area's file failed to load (`boot_req` in scripting.lua), is reported through `script_error` with its name, and the later initializers still run. The order is unchanged. This applies in SP and MP, in line with the user's EH-1 decision (errors should not take down unrelated features).
- **Proof:** `tests/mk1212_start_test.lua`:
  - an erroring initializer no longer stops the later ones;
  - a missing (failed-to-load) area is skipped and reported, and the rest still start;
  - with no errors the order is the original one, with Change Capital SP-only and last.

  Against `original/`, the error escapes and everything after it is skipped.
- **What it does not do:** an area that failed to load on one machine is still missing on that machine, so that area alone can differ. The cause is mismatched packs, which the load-order rule in CLAUDE.md covers. The tracer `MOD` lines show it.
- **In-game:** not yet tested
- Where: `original/campaigns/main_attila/mk1212_start.lua:54-73`
- What: `start_general_ability_trait_system`, `Add_Stopgap_Listeners`, `Add_MK1212_Discord_Listeners`, `Add_MK1212_Slots_Listeners`, then `Common_Initializer` … `Timurid_Initializer` are plain calls in one function.
- Why it breaks MP: a runtime error in any of them aborts the rest on that machine. Several early ones are UI-heavy: Discord (`CreateDiscordPrompt` → `root:CreateComponent`), Slots (`CreateDisclaimerPrompt`), and Common → Global UI / Unit Information panels. UI construction is the most likely thing to differ between machines (UI layout state, missing component → nil `UIComponent`). If it fails on one client, that client never registers Common/Mechanics/Story/... listeners, while the host does. Whether a UI failure can actually differ per machine is UNVERIFIED, but the ordering means a UI-only failure can take down gameplay listeners.
- Fix direction: register gameplay (model) listeners before UI setup, or isolate UI setup with pcall so it cannot block gameplay initializers.

### START-2 MEDIUM — Networking is commented out and could not be enabled as-is
- Where: `mk1212_start.lua:75-76` (`--Add_MK1212_Networking_Listeners();`); `common/main.lua:10-23` never `require`s `common/mk1212_networking`, and no file anywhere does (grep for `mk1212_networking` finds only the file itself).
- What: if the line were uncommented, `Add_MK1212_Networking_Listeners` would be nil and the call would raise at first tick (it is after all initializers, so only the `fow_disabled` block would be lost). See notes/common/mk1212_networking.md for the module's own defects.
- Fix direction: n/a (analysis only). Note that enabling needs both a require and the handler-name fix.

### START-3 LOW — Dev fog-of-war toggle reveals shroud for the local faction
- **Status:** ACCEPTED, no change (2026-11-03) | Confidence: HIGH
- **Reason:** `fow_disabled` is a `local` constant set to `false` in the file, so the branch never runs in a shipped pack and no test can reach it without restructuring the boot file for a dev cheat. Rule kept: never ship it on.
- Where: `mk1212_start.lua:11`, `:81-89` (`cm:make_region_visible_in_shroud(cm:get_local_faction(), region_name)`)
- What: dev-only (`fow_disabled = false`). If turned on in MP, each machine reveals the map for a different faction. Whether shroud state is part of the synced model is UNVERIFIED. Treat it as a desync risk and never ship it enabled.
- Fix direction: keep off; if ever needed, apply to all human factions.

### START-4 LOW — `DEV_XY` coordinate logger require path
- Where: `mk1212_start.lua:12-18`
- What: dev-only (`false`). It loads `mk1212_coord_retriever`, which only logs on `SettlementSelected`/`CharacterSelected` (UI). It does not affect MP.

## Safe local-only uses
- `mk1212_start.lua:27-36`: `current_faction:is_human()` picks which factions get the intro `show_message_event`. `is_human()` is model state, the same on every machine, and the message is per faction. It is SAFE, and works with 2+ humans.
- `mk1212_start.lua:39-49`: `remove_effect_bundle` for all factions on a new game, iterating `faction_list` by index. Deterministic.

## Dependencies
- Every area initializer; `Add_Stopgap_Listeners` (pretender_crash_stopgap.lua), `Add_MK1212_Discord_Listeners`, `Add_MK1212_Slots_Listeners`, `Add_MK1212_Change_Capital_Listeners` (SP only).
- `start_general_ability_trait_system` is vanilla (Campaign_Script_Header, not in `original/`): UNVERIFIED for MP.
