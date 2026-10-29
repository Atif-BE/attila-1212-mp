# byzantium/byzantium_reconquest.lua
**MP status:** PARTIAL — listeners added by `Byzantium_Initializer` when `BYZANTINE_EMPIRE_FACTION ~= "NIL"` (`original/campaigns/main_attila/byzantium/main.lua:22-24`) or at restoration (`kingdoms/kingdom_byzantium.lua:125`); the decision registration is SP-only (`byzantium_reconquest.lua:41`); Roman Empire is auto-formed in MP (`:253-254`).
**Purpose:** Messages for reconquering old Byzantine provinces; when all are held (and the Latin Empire is dead) the Byzantine faction becomes the Roman Empire.

## Findings
### BYZR-1 MEDIUM — `BYZ_ANATOLIA` typo makes save/reload change behaviour
- Where: `original/campaigns/main_attila/byzantium/byzantium_reconquest.lua:13` declares `BYZ_ANATOLA`; `:180` checks `BYZ_ANATOLIA == false`; `:297`/`:311` save/load `BYZ_ANATOLIA` with default `false`.
- What: in a fresh session `BYZ_ANATOLIA` is nil, so `nil == false` is false and the Anatolia message never fires; after any save/load it becomes `false` and the message can fire.
- Why it desyncs / breaks MP: all machines load the same save so they agree, but behaviour differs between a continuous session and a reloaded one (and would differ for a rejoining client if the engine ever re-ran load callbacks on one machine only). Only `show_message_event` is affected.
- Fix direction: declare `BYZ_ANATOLIA = false`.

### BYZR-2 HIGH — SP decision path (if enabled in MP) uses local faction
- Where: `:41-125` (`Register_Decision("restore_roman_empire", ...)`, condition text uses `cm:get_local_faction()` at `:45`) and `:255-256` (`Enable_Decision`).
- What: condition text is UI (SAFE); enabling/enacting the decision is SP-only today.
- Why it desyncs / breaks MP: if the MP gate were removed, enactment would come from a local UI click (decisions system) on one machine only.
- Fix direction: synced UI-trigger path for decision enactment.

## Safe local-only uses
- `:45` `cm:get_local_faction()` only builds the decision tooltip string (SP-only branch).

## Dependencies
- `BYZANTINE_EMPIRE_FACTION` (kingdoms/kingdom_byzantium.lua, saved there), `BYZ_REGIONS_*` (byzantium/byzantium_regions.lua, data), `Has_Required_Regions`/`Rename_Faction` (common), `FACTIONS_DFN_LEVEL` (dynamic faction names), `Add_Character_Nickname` (nicknames; Lua-only).
