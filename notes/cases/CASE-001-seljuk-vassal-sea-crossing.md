# CASE-001: repeated desync when a Seljuk vassal crosses the sea (turn 47)

**Reported:** 2026-10-29 by the user, from a real co-op campaign that had to be abandoned.

## Report

- **Setup:** 2-player co-op campaign. The user played the Latin Empire (`mk_fact_latinempire`); a friend played the Seljuks (`mk_fact_seljuks`).
- **Symptom:** around turn 47, after both players ended their turns, the game desynced every time during the turn of an **AI vassal of the Seljuks**, at the moment that vassal's army **moved across the sea**.
- **Reproducibility:** it happened again on every attempt (a "desync circle"), so the campaign could not continue.

## Unknowns (ask the user)

1. Which packs were active, in which order? In particular, were Sol Invictus' `!1212ad_mp_fixes` and the LOD packs in use, and were the 1212 pack versions identical on both PCs?
2. Had both players applied the slots patch (`MK1212_10slots.exe`) before that session?
3. Which vassal faction was it, and where was it crossing from and to?
4. Did the army only embark and sail, or did it also land into or attack a settlement or army (battle, siege, occupation)?
5. Did the desync happen as the army set off, during the move, or on landing?
6. Does a save from turn 46/47 still exist, on either PC?

## What the script audit says (2026-10-29)

Nothing in the 1212 campaign scripts reacts specifically to sea movement:
- No listener exists for embark, naval or transport events.
- The only naval code is `Disable_Naval_Recruitment` (UI-state only, the same on all machines) and Population's port lookup (SP-only).

During an AI faction's turn, these MP-active scripts can run:

| When | Scripts | Desync risk |
|---|---|---|
| `FactionTurnStart` / `FactionTurnEnd` of the vassal | `FactionTurnStart_Global` / `FactionTurnEnd_Global` (common), vassal tracking, war weariness, settle upkeep, DFN, Pope favour (Catholics only), Mongols/Timurids (their factions only) | Deterministic as far as audited. Vassal tracking only uses timers on vassalage or diplomacy events, not on movement. |
| The army lands into a settlement | `CharacterEntersGarrison_Global`: `Check_Razed_Regions()`; Byzantium/Constantinople/story checks | `Check_Razed_Regions` (`common/mk1212_common.lua`) is deterministic: it only reads model state and fires `RegionResettled`. The Byzantium/story checks only run for their own factions or regions. |
| It attacks (battle / autoresolve) | War weariness `BattleCompleted_WW` (WW-1: `difficulty_level()`), nicknames (display only) | WW-1 if difficulty differs per machine (Q2) |
| Region changes hands on the AI's own turn | `Transfer_Region_To_Faction` defers it to `REGION_TO_TRANSFER` (not saved), then applies it with a governor-immortality clear on a **0.1 s real-time `cm:callback`** (T1) | Only reached by story England/France in MP, so it is unlikely here |

**Reading:** a desync that repeats at the same point, after reloading, suggests that something different on each machine feeds the same deterministic moment. Candidates, from most to least likely given the symptom:

1. **Different data or assets between the PCs:**
   - pack set or order;
   - model/variant-mesh packs (Sol Invictus' MP fix pack exists precisely because of a model-related desync);
   - slots-patch state.

   AI movement and pathing then differ. This would fit "only when that army moves".
2. **A machine-local input in one of the scripts listed above**, hit when the landing or battle happens (e.g. WW-1 difficulty).
3. **An engine-level AI naval-movement desync**, independent of 1212 scripts.

The script audit cannot tell these apart. The next step is evidence from the game.

## Lead found 2026-10-29: the user's active script pack spawns heirs with `math.random`

The user's `used_mods.txt` shows that `@mk1212_no_papal_favour_script.pack` loads first. It is an older copy of the 1212 scripts, and its `Check_Character_Age` spawns an heir with `math.random(16, 30)` age for every faction leader aged 60 or over who lacks one. This runs at every human turn start. See `notes/external/mk1212_no_papal_favour_script.md` (EXT-NP-1).

An old vassal leader would then get a different heir on each machine, and the divergence would surface on that vassal's turn. This is the strongest candidate so far. It also matters which packs the friend ran: if they lacked this pack, every machine was running different scripts. The user also runs `Bran_MK1212_Campaign_AI.pack` (campaign AI DB tables and 2 campaign-map files), `Bran_MK1212_Battle_AI.pack` and `2xtechnology.pack`. Any mismatch in these between the PCs could also desync AI movement.

## Proposed next step: MP desync tracer

A debug-only submod that, on every machine, appends to a local log file:
- every scripted event received (name, faction, character/army key, region, turn);
- every state-changing `cm` call the 1212 scripts make;
- the model RNG draw count.

It only writes; it never feeds anything back into the game. After a desync, diffing the host and client logs shows the first point where the machines diverged. If the logs stay identical up to the desync, the scripts are not the cause, which points to data/assets or the engine (candidates 1 and 3). Run it on the turn-46/47 save if one still exists, otherwise in a new co-op campaign.

## Status

OPEN. Waiting for the answers above. The tracer is not built yet.
