# One co-op test campaign (about 8 turns)

One throwaway MP campaign that checks everything queued in `STATUS.md` ("Queue for the next in-game session"). Afterwards, delete it and start the real campaign **without** the test-trigger pack.

## Setup (both PCs, identical)
- Packs: `!!1212ad_mp_desync_fixes.pack`, `!!1212ad_mp_tracer.pack`, `!!1212ad_mp_testtrigger.pack` (from `build/`), above the 1212 packs. Same files on both PCs. Nobody applies the slots patch.
- New co-op campaign. **Player 1: Lesser Poland. Player 2: any faction except England** (Hungary is fine, but avoid Almohads/Castile so the Las Navas battle stays out).
- Host: if Lucky Nations or Ironman are ticked in the SP menu, leave them ticked (they must stay off in MP: LUCK-1, IRON).
- The pack only acts in a campaign it was in from turn 1. Added to an existing campaign, it does nothing.

## What happens each turn, and what you do

| Turn | Forced by the pack | You do |
|---|---|---|
| 1 | — | Both: open the Decisions panel. P1 sees "Form the Kingdom of Poland" (greyed), with tooltip and map; P2 sees an empty panel. Hover the accept button: "You will be asked at the start of your turn." Clicking it does nothing. |
| 2 | Pop-up "The Fate of the Angevin" for both players (Q6) | **P1 picks the first option, P2 the second.** |
| 3 | An AI region with a governor changes hands (COM-6) | Nothing. |
| 4 | An AI Catholic faction is excommunicated and lifted (PFAV-3) | Nothing (a "lifted" message may show). |
| 5 | Another AI faction is excommunicated and its leader killed (PFAV-3) | Nothing. |
| 6 | P1 (Lesser Poland) is given Gdansk, Poznan, Wroclaw and Krakow (KPOL-2); if P2 holds one, P2 loses it | P1: at your turn start the pop-up "Form the Kingdom of Poland" appears. Check the text reads well (blank line in the middle). Answer **"Not yet."** The panel entry is now active. |
| 7 | An AI faction becomes another AI's vassal (VAS-1: the logs show whether the game reports it as an event) | P1: the pop-up comes again. Answer **"Proclaim the Kingdom!"**. Both: P1's faction is renamed to the Kingdom of Poland on both screens; the panel entry is gone. |
| 8 | The Mongol invasion starts (moved from turn 15; MONG-1) | Nothing; the Golden Horde armies appear in the east. |

## Also during these turns (optional, if easy)
- **Battles (Q7, PFAV-2):** P2 fights one battle against an AI (autoresolve is fine), ideally as a Catholic against Catholics, then releases or slaughters captives.
- **Liberation (Q9):** if either player can, liberate a faction (note which one and whether as vassal).

## After turn 8
Both: save, quit, and send the tracer logs. The logs show by themselves:
- the difficulty on each PC (Q2);
- whether the humans are allied (Q10);
- the slots-patch state (SLOT-1);
- every script error (`SERR`).

If the game desyncs at any point, note the turn and what was happening, and send the logs from both PCs.
