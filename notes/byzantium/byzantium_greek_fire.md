# byzantium/byzantium_greek_fire.lua
**MP status:** ACTIVE — `Byzantium_Initializer` (`original/campaigns/main_attila/byzantium/main.lua:19-20`, called from `mk1212_start.lua:64`) always calls `Add_Byzantium_Greek_Fire_Listeners()`; there is no MP gate.
**Purpose:** Periodic "maintain Greek Fire" dilemma for human Epirus/Nicaea/Trebizond; refusing removes the siphonatores unit; 1%/turn chance of an "explosion" dilemma that damages Constantinople's buildings.

## Findings
### GF-1 HIGH (latent) (R1) — `math.random` decides building damage
- **Status:** FIXED (2026-10-29) | Confidence: HIGH
- **Fix:** the damage is `cm:random_number(40, 10)` (synced model RNG) in `src/campaigns/main_attila/byzantium/byzantium_greek_fire.lua`. The nil `faction_name` bug that keeps the explosion dilemma from ever being issued is left alone, so gameplay is unchanged today. This only makes sure it cannot desync if that bug is ever fixed.
- **Proof:** `tests/byzantium/byzantium_greek_fire_test.lua`. Machines with different `math.random` streams give identical building health and RNG draws (against `original/`, the city came out 8 on one and 16 on the other). Damage stays 10-40 below current health, never below 0, and ports are destroyed.
- **Confidence reason:** `cm:random_number` is confirmed synced (STATUS, settled questions), and the handler runs on a model event.
- **In-game:** not reachable today (see above)
- Where: `original/campaigns/main_attila/byzantium/byzantium_greek_fire.lua:174` inside `DillemaOrIncidentStarted_Byzantium_Greek_Fire` (`:161-189`), used by `cm:instant_set_building_health_percent` at `:182`.
- What: each castle/city building in Constantinople loses `math.random(10, 40)` % health when the explosion dilemma starts.
- Why it desyncs / breaks MP: the Lua RNG is per machine (no synced seed); host could set a building to 55%, client to 72% → model diverges. Currently unreachable: the explosion dilemma is only triggered behind `owning_faction():name() == faction_name` (`:69`, `:89`, `:109`) and `faction_name` is an undefined global (nil) in `Byzantium_Greek_Fire_Check` — no file assigns a global `faction_name` (only `local` uses, e.g. `common/ui/mk1212_global_ui.lua:140`). If that bug is fixed, this becomes CRITICAL.
- Fix direction: use the model RNG (`cm:model():random_percent` / a synced helper) or a fixed damage amount.

### GF-2 MEDIUM (UNVERIFIED) — timers rolled with `cm:random_number`
- **Resolved 2026-10-29 (no change needed):** `cm:random_number` uses the synced model RNG (STATUS, settled questions). The rolls happen at new game and on model events, the same on every machine.
- Where: `:51-53` (new game) and `:62`, `:82`, `:102` (each reset).
- What: dilemma timers are drawn from `cm:random_number(50, 25)` for all three factions, even for AI ones.
- Why it desyncs / breaks MP: if CA's `campaign_manager:random_number` wraps `math.random` (its source is engine-provided and not in `original/`), timers differ per machine → host triggers `trigger_dilemma` on a different turn than the client. If it wraps the model RNG it is safe. Confirm by checking the Attila `lua_scripts/campaign_manager.lua` in data.pack.
- Fix direction: draw from a confirmed synced RNG (e.g. `cm:model():random_percent`-based helper).

### GF-3 LOW — save of nil timers
- Where: `:126`, `:129`, `:132` set timers to `nil`; `:198-202` save them; `:210-214` load with default 0.
- What: after a refusal the timer is nil and reloads as 0. Harmless because the matching `GREEK_FIRE_*` flag is false. Deterministic.

### GF-4 HIGH (latent) (L1) — The explosion damage runs on a local event
- **Status:** FIXED (2026-11-03) | Confidence: HIGH (latent: unreachable today for the same reason as GF-1, the explosion dilemma is never issued)
- **Fix:** the damage moved to `Greek_Fire_Explosion_Damage` (`src/campaigns/main_attila/byzantium/byzantium_greek_fire.lua`). In MP it runs from `DilemmaChoiceMadeEvent` for the explosion dilemma, whatever the choice, before 1212's choice handling; `DillemaOrIncidentStarted` no longer does anything in MP. SP unchanged (damage when the dilemma starts).
- **Proof:** `tests/byzantium/byzantium_greek_fire_test.lua`: "GF-4 MP": a PC that sees the dilemma start and one that does not, with different `math.random` streams, give identical logs and draws for choices 0 and 1 (against the old code only the first PC damaged the city). "GF-4 MP: another dilemma's choice": no damage. "GF-4 SP": damage once at the start, not again at the choice.
- **Confidence reason:** `DilemmaChoiceMadeEvent` is proven to fire on every PC with the same choice (STATUS, settled questions), and the damage draws only from the synced RNG. MP difference, deliberate: the damage lands when the player answers, not when the dilemma appears.
- **In-game:** n/a (unreachable)
- Where: `DillemaOrIncidentStarted_Byzantium_Greek_Fire` (`original/campaigns/main_attila/byzantium/byzantium_greek_fire.lua:161-189`).
- What: the building damage and its RNG draws (`cm:random_number` since GF-1) happen when the explosion dilemma *starts*. The MP session of 2026-10-29 showed that `DillemaOrIncidentStarted` fires only on the machine that shows the dilemma (STATUS, settled questions).
- Why it breaks MP: if the dilemma is ever reachable, only the Byzantine player's PC damages Constantinople and draws from the model RNG, so both the city and the RNG sequence diverge. GF-1's fix alone does not make it safe.
- Fix direction (taken: the first): apply the damage in `DilemmaChoiceMadeEvent` for the explosion dilemma, or right where the dilemma is triggered (`Byzantium_Greek_Fire_Check`, a model event). Do it before the nil `faction_name` bug is ever fixed.

## Safe local-only uses
- None. `is_human()` checks (`:64`, `:73`, …) read synced model state.

## Dependencies
- `EPIRUS_KEY`/`NICAEA_KEY`/`TREBIZOND_KEY` (byzantium/main.lua, kingdoms/kingdom_byzantium.lua). `DilemmaChoiceMadeEvent` fires on every machine; `DillemaOrIncidentStarted` does not (MP session 2026-10-29, see GF-4).
