# byzantium/byzantium_reconquest.lua
**MP status (2026-10-30):** restoring the Roman Empire is a synced choice for a human Byzantine Empire in MP (BYZR-4); the panel shows the decision view-only (BYZR-3). AI factions restore it automatically. Before: PARTIAL — listeners added by `Byzantium_Initializer` when `BYZANTINE_EMPIRE_FACTION ~= "NIL"` (`original/campaigns/main_attila/byzantium/main.lua:22-24`) or at restoration (`kingdoms/kingdom_byzantium.lua:125`); the decision registration is SP-only (`byzantium_reconquest.lua:41`); Roman Empire is auto-formed in MP (`:253-254`).
**Purpose:** Messages for reconquering old Byzantine provinces; when all are held (and the Latin Empire is dead) the Byzantine faction becomes the Roman Empire.

## Findings
### BYZR-1 MEDIUM — `BYZ_ANATOLIA` typo makes save/reload change behaviour
- Where: `original/campaigns/main_attila/byzantium/byzantium_reconquest.lua:13` declares `BYZ_ANATOLA`; `:180` checks `BYZ_ANATOLIA == false`; `:297`/`:311` save/load `BYZ_ANATOLIA` with default `false`.
- What: in a fresh session `BYZ_ANATOLIA` is nil, so `nil == false` is false and the Anatolia message never fires; after any save/load it becomes `false` and the message can fire.
- Why it desyncs / breaks MP: all machines load the same save so they agree, but behaviour differs between a continuous session and a reloaded one (and would differ for a rejoining client if the engine ever re-ran load callbacks on one machine only). Only `show_message_event` is affected.
- Fix direction: declare `BYZ_ANATOLIA = false`.

### BYZR-2 HIGH — SP decision path (if enabled in MP) uses local faction
- **Status:** FIXED (2026-10-30) by BYZR-4: in MP the restoration is a synced turn-start choice; nothing is enacted from the panel in MP (DEC-UI-1).
- Where: `:41-125` (`Register_Decision("restore_roman_empire", ...)`, condition text uses `cm:get_local_faction()` at `:45`) and `:255-256` (`Enable_Decision`).
- What: condition text is UI (SAFE); enabling/enacting the decision is SP-only today.
- Why it desyncs / breaks MP: if the MP gate were removed, enactment would come from a local UI click (decisions system) on one machine only.
- Fix direction: synced UI-trigger path for decision enactment.

## Safe local-only uses
- `:45` `cm:get_local_faction()` only builds the decision tooltip string (SP-only branch).

### BYZR-4 (blocker 1, phase 3) — Restoring the Roman Empire is a synced choice in MP
- **Decided (user, 2026-10-30):** a choice, like the Byzantine restoration: a player who chose not to become the Byzantine Empire might not want to become the Roman Empire either. (It replaces the earlier decision to keep it automatic, BYZR-3.) A human Byzantine Empire that is an HRE member is not asked, as in SP (in MP the HRE list stays empty, so this changes nothing in practice; it used to be restored automatically). The answer does not re-check HRE membership, for the same reason.
- **Status:** FIXED (2026-10-30) | Confidence: HIGH
- **Fix:** `src/.../byzantium/byzantium_reconquest.lua`. In MP a human Byzantine Empire that meets 1212's conditions (the Latin Empire gone, Constantinople and every old province held) and is not an HRE member gets `MP_Choice_Offer(faction, "mpfix_restore_roman_empire", {})` from `Byzantium_Regions_Check` at its own turn start, instead of the empire being restored at once. Meeting the conditions mid-turn (`CharacterEntersGarrison`) only enables the panel entry; the question comes at the next turn start (as KBYZ-2). `Roman_Empire_MP_Choice` restores it on choice 0 if it is not restored yet, the answering faction is the Byzantine Empire and `Roman_Empire_Conditions_Met` still holds (the same tests as `Byzantium_Regions_Check`); "Not yet" asks again at the next turn start. The panel entry is added for a human Byzantine Empire (BYZR-3's code) and enabled when the conditions hold; its accept button now says "You will be asked at the start of your turn.". AI factions and SP are unchanged. Dilemma rows: `mpfix_restore_roman_empire` (ids 7712027-7712029, 7712118-7712119), "Restore the Empire!" / "Not yet.".
- **Proof:** `tests/byzantium/byzantium_reconquest_panel_test.lua` (13 tests): the panel entry per human Byzantine Empire, the same on every machine; none for AI or once restored; asked at the turn start and nothing restored; restoring is identical on machines with different local factions and drops the entry; "Not yet" asks again; mid-turn only enables the entry; the answer re-checks the provinces, Constantinople and the Latin Empire's fall; not asked while the Latins live, a province is missing, or as an HRE member; a pending offer survives save/load; AI still restores on its own; SP unchanged.
- **Confidence reason:** the mechanism is verified in game with Poland; the conditions re-check copies 1212's own tests. The dilemma's own rows are not seen in game yet.
- **Not tested:** a missing Latin faction (`LATIN_EMPIRE_DEAD` fallback, as in `Byzantium_Regions_Check`); the region-list names are guarded by the test stub, not by in-game data.
- **In-game:** not yet tested.

### BYZR-3 (DEC-UI-4) — MP panel shows "Restore the Roman Empire" (superseded in part by BYZR-4: no longer automatic for humans)
- **Decided (user, 2026-10-30):** in MP the rank-ups and the Roman Empire stay automatic, as their effect is only a rename (plus the rank number, a message and, for Rome, the "the Glorious" nickname); no bonuses or effect bundles. They are shown in the Decisions panel with 1212's own conditions, and the accept button says they happen automatically.
- **Status:** DONE (2026-10-30) | Confidence: HIGH
- **Confidence reason:** the entry comes only from saved and model state inside the restoration's synced answer and the load path; the restoration itself is 1212's unchanged automatic path.
- **Fix:** `src/.../byzantium/byzantium_reconquest.lua`. `Register_Decision("restore_roman_empire")` now also runs in MP (tooltip reads the local faction, UI only; it lists Constantinople, the Latin Empire's fall and each old Byzantine province). In MP, `Add_Byzantium_Reconquest_Listeners` (run on the Byzantine restoration and on every load) adds the entry, as a priority decision like SP's, for a human Byzantine Empire while Rome is not restored, from saved and model state; `Roman_Empire_Restored` removes it. The accept button's MP tooltip says it happens automatically (DEC-UI-4). The automatic restoration itself is unchanged.
- **Proof:** `tests/byzantium/byzantium_reconquest_panel_test.lua` (4 tests): the entry for a human Byzantine Empire, the same on machines with different local factions, registered; none for an AI one or once Rome is restored; the automatic restoration still renames and drops the entry; SP unchanged. 2 fail without the change.
- **In-game:** not yet tested.

### BYZR-5 — achievement names the restoring faction (1212 25.11.26)
- **Status:** FIXED (2026-11-27, S-003: adopted from 1212 25.11.26) | Confidence: HIGH
- **Fix:** `Roman_Empire_Restored` passes `faction_name` to `Unlock_Achievement("achievement_basileia_rhomaion", ...)` (`src/.../byzantium/byzantium_reconquest.lua:310`). SP only, as KPER-4.
- **Proof:** `tests/byzantium/byzantium_reconquest_panel_test.lua`, "BYZR-5 SP".
- **Confidence reason:** one argument, SP only.
- **In-game:** not yet tested

## Dependencies
- `BYZANTINE_EMPIRE_FACTION` (kingdoms/kingdom_byzantium.lua, saved there), `BYZ_REGIONS_*` (byzantium/byzantium_regions.lua, data), `Has_Required_Regions`/`Rename_Faction` (common), `FACTIONS_DFN_LEVEL` (dynamic faction names), `Add_Character_Nickname` (nicknames; Lua-only).
