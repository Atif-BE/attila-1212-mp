# nicknames/nicknames_tracking.lua
**MP status:** ACTIVE — `Nicknames_Initializer` (`original/campaigns/main_attila/nicknames/main.lua:14-16`, called from `mk1212_start.lua:70`) always registers the listeners; no MP gate.
**Purpose:** Tracks per-character stats (regions taken, captives killed, heroic victories, etc.) and assigns display nicknames into the Lua tables `CHARACTERS_TO_NICKNAMES` / `CHARACTERS_TO_NICKNAME_STATS`. Both are saved. No cm model calls: nicknames are only shown by nicknames_ui.lua.

## Findings
### NICK-1 MEDIUM (UNVERIFIED) — `cm:random_number` inside a `pairs()` loop
- **Status:** ACCEPTED, no change (2026-10-29) | now LOW
- **Reason:**
  - `cm:random_number` is synced. Each qualifying trait makes exactly one call whatever the iteration order, so every machine consumes the same model RNG draws and the shared sequence stays in step.
  - `TRAITS_TO_NICKNAMES` is a constant table built identically by the same Lua build on every machine, and rebuilt identically after a load, so the `pairs` order matches too.
  - Even a different order would only change which nickname a character shows, which nothing in the model reads.

  Changing to sorted order would alter SP nickname outcomes for no MP gain.
- Where: `original/campaigns/main_attila/nicknames/nicknames_tracking.lua:176-186` (`for trait, nickname in pairs(TRAITS_TO_NICKNAMES)` with `cm:random_number(10, 1) == 1` at `:183`). This runs for every general on every FactionTurnStart (`:94-103`).
- What: a 10% roll per qualifying trait. Which nickname wins between equal priorities depends on `pairs` order (`Add_Character_Nickname` in nicknames/main.lua:19-35 only replaces on strictly lower priority).
- Why it desyncs / breaks MP: if `cm:random_number` is unsynced (`math.random`), each machine assigns different nicknames and saves different `CHARACTERS_TO_NICKNAMES`. That is display-only divergence, not a model desync, because nothing in the model reads nicknames. If `cm:random_number` draws from the synced model RNG, the draw count must match on every machine; `pairs` order over this constant string-keyed table is the same under identical Lua 5.1 builds and load order, so it should. Confirm the `cm:random_number` implementation (engine `campaign_manager.lua`).
- Fix direction: use a confirmed synced RNG and iterate traits in a fixed (sorted/ipairs) order.

### NICK-2 LOW — undefined `faction_name` in new-game historical nicknames
- Where: `:65-73`. `faction_by_key(faction_name)` uses an undefined global (should be `k`), so faction-keyed historical nicknames are never applied, or the call errors (UNVERIFIED which). Deterministic either way.

### NICK-3 LOW — save iteration order
- Where: `:298-306` uses `pairs` to build the save string. The order only affects string layout; the load rebuilds a keyed table. SAFE.

## Dependencies
- `Add_Character_Nickname` (nicknames/main.lua), also called from kingdoms/kingdom_persia.lua, kingdom_serbia.lua, byzantium_reconquest.lua and pope scripts. `SaveKeyPairTable`/`LoadKeyPairTable`/`SplitString` (common).
- nicknames_ui.lua (UI-only: `CharacterSelected`, `ComponentMouseOn`, `ComponentLClickUp`, `PanelOpened/ClosedCampaign`, `TimeTrigger` listeners only update UI components, and `cm:get_local_faction()` at nicknames_ui.lua:177 is a UI filter → SAFE).
