# One co-op test campaign (about 20 turns)

One throwaway MP campaign that checks everything queued in `STATUS.md` ("Queue for the next in-game session"). Afterwards, delete it and start the real campaign **without** the test-trigger pack.

## Setup (both PCs, identical)
- Packs: `!!1212ad_mp_desync_fixes.pack`, `!!1212ad_mp_tracer.pack`, `!!1212ad_mp_testtrigger.pack` (from `build/`), above the 1212 packs. Same files on both PCs: the turn table below needs the tracer at v10 or later. Nobody applies the slots patch.
- New co-op campaign. **Player 1: Lesser Poland. Player 2: any faction except England** (Hungary is fine, but avoid Almohads/Castile so the Las Navas battle stays out). For the crusade test, Player 2 must be Catholic and not the Ayyubids, so Hungary is the best pick.
- Host: if Lucky Nations or Ironman are ticked in the SP menu, leave them ticked (they must stay off in MP: LUCK-1, IRON).
- The pack only acts in a campaign it was in from turn 1. Added to an existing campaign, it does nothing.
- Check the launcher before starting and before any rejoin: both PCs must have exactly the same packs ticked, in the same order (e.g. after unticking our packs for a normal campaign, tick them again).

## What happens each turn, and what you do

| Turn | Forced by the pack | You do |
|---|---|---|
| 1 | — | Both: open the Decisions panel. P1 sees "Form the Kingdom of Poland" (greyed), with tooltip and map; P2 sees an empty panel. Hover the accept button: "You will be asked at the start of your turn." Clicking it does nothing. |
| 2 | Pop-up "The Fate of the Angevin" for both players (Q6) | **P1 picks the first option, P2 the second** (different options, so the logs show a non-zero choice). |
| 3 | An AI region with a governor changes hands; its old owner keeps another region (COM-6) | Nothing. |
| 4 | An AI Catholic faction is excommunicated and lifted (PFAV-3) | Nothing (a "lifted" message may show). |
| 5 | Nothing in MP. In SP only: an AI faction is excommunicated and its leader killed (PFAV-3), then the Pope is replaced through 1212's own succession | Nothing. |
| 6 | P1 (Lesser Poland) is given Gdansk, Poznan, Wroclaw and Krakow (KPOL-2); if P2 holds one, P2 loses it | P1: at your turn start the pop-up "Form the Kingdom of Poland" appears. Check the text reads well (blank line in the middle). Answer **"Not yet."** The panel entry is now active. |
| 7 | An AI faction becomes another AI's vassal (VAS-1: the logs show whether the game reports it as an event). Fifth Crusade preliminary message for both humans | P1: the pop-up comes again. Answer **"Proclaim the Kingdom!"**. Both: P1's faction is renamed to the Kingdom of Poland on both screens; the panel entry is gone. |
| 8 | The Mongol invasion starts (moved from turn 15; MONG-1) | Nothing; the Golden Horde armies appear in the east. |
| 9 | Nothing | Nothing. **At the end of turn 9, the host makes a manual save** (`q11_before`): turns 10 and 11 may desync or crash. |
| 10 | 1212's own Pope succession, not forced by the pack: Honorius III replaces the Pope at the first human's turn start (POPE-6: queued kill, trait from the leader-change event) | Catholic players: a "new Pope" message shows. If the game desyncs, resync as before and note it. If it passes, **the host saves again** (`q11_after_10`). |
| 11 | Q11, MP only: Portugal's leader is killed through the command queue at the start of the turn of the human who did **not** run the succession, so the two kills cover both humans' turns (`turn_of=` in the logs says whose) | Nothing. Note whether the game desynced or crashed. If it passes, the host saves again (`q11_after_11`). |
| 11 (also) | The Fifth Crusade starts (Cairo), a normal 1212 event | **Both: note whether the intro cutscene plays on both PCs, whether it blocks the other player, and whether the game desyncs.** Each human is asked "The Fifth Crusade" at their turn start: **P1 picks "Join the Crusade!"**, **P2 picks "Not for 5 turns."** P1 must have an army of 2+ units, ideally led by the faction leader, who should then show the crusade effect. P2 must not be asked before turn 16; if a crusade dilemma comes then, pick "Not this Crusade." |
| 12 | Nothing | Nothing. |
| 13 | Blocker 1, MP only: nothing by itself | **Each player clicks the objectives button** (top bar) once, **during their own turn**, one after the other. Only on turn 13; avoid other objectives-button clicks that turn. The clicker gets the turn-2 dilemma "The Fate of the Angevin" on their own screen: pick the **second** option. Note who clicked first, whether the other player saw anything, and whether the game desynced. |
| 13 (also) | ANNEX-1: each human is given an AI vassal (Serbia, Bulgaria, Denmark or Norway) at the first human turn start | Nothing. |
| 14 | ANNEX-1, MP: each human's new vassal is made ready to annex. Each human is asked **"Annex Vassal: ..."** at their own turn start (four choices, readable text) | **P1 picks "Begin the annexation."**, **P2 picks "Not for 15 turns."** P1: hover the Annex button in the diplomacy panel (it shows the turns left, and clicking it does nothing). Keep playing until P1's vassal is handed over (3 turns per region of that vassal, so usually turn 17-20). P2 must not be asked again before turn 29. |
| 14 (also) | — | **At the end of turn 14, the host saves** (`q11_before_15`): turns 15-17 may desync or crash. Play on through them while the annexation runs. |
| 15 | STOP-1, MP only: an AI faction's last region, with its governor, goes to the separatist Cumans at the first human turn start, so 1212's stopgap kills him and abandons the region by the next human turn start. A small AI faction may die | Nothing. Note any desync or crash. If it passes, the host saves again (`q11_after_15`). |
| 16 | Q11, MP only: Portugal's leader (else Aragon's) is killed queued at the first human's turn end (STOP-1) | Nothing. Same again (`q11_after_16`). |
| 17 | Q11, MP only: the same kill at that faction's own AI turn start (STOP-1). The riskiest probe: a failure replays on every reload from before it | Nothing. Note any desync or crash. |

After a crash, reload the latest of those saves and carry on: a reload replays every probe after that save, so the latest save skips the ones already done. A desync with resync needs no reload. If a turn desyncs and you play on without a resync, say so: the later turns' logs can't be read then. If the same turn crashes again after a reload, stop there and send the logs.

## Also during these turns (optional, if easy)
- **Battles (Q7, PFAV-2):** P2 fights one battle against an AI (autoresolve is fine), ideally as a Catholic against Catholics, then releases or slaughters captives.
- **Liberation (Q9):** if either player can, liberate a faction (note which one and whether as vassal).

## After the last turn (17, or until the turn-14 annexation is handed over)
Both: save, quit, and send the tracer logs. Turns 10-11 and 15-17 answer Q11 and STOP-1 from the logs alone: compare the `leader_after_kill` notes, `CharacterBecomesFactionLeader`, the trait lines and `set_region_abandoned` between the two PCs. The logs show by themselves:
- the difficulty on each PC (Q2);
- whether the humans are allied (Q10);
- the slots-patch state (SLOT-1);
- every script error (`SERR`).

If the game desyncs at any point, note the turn and what was happening, and send the logs from both PCs.

## Session log

**2026-10-29, MP co-op, 2 PCs (host: Lesser Poland, client: Austria), tracer v6.** Logs: host `MK1212_mptrace_mk_fact_lesserpoland_20261029_234103.log` (Attila folder), client `sessions/29102026/friend/MK1212_mptrace_mk_fact_austria_20261029_234109.log`.
- Turns 1-4: no desync. Apart from local lines (UI, nickname timers, dilemma starts), both logs match line for line. No `M`, `SERR` or `ERR` lines on either PC.
- Decisions panel opened with its tooltip for Lesser Poland (DEC-UI-3).
- Turn 2 (Q6): both players picked the first option; each choice appears in both logs (Q6 answered, see STATUS).
- Turn 3 (COM-6): Dyrrhachium went from Epirus to Scotland, the same on both PCs; it was Epirus's last region, so no immortality clear could be seen.
- Turn 4 (PFAV-3): Hungary excommunicated and lifted, the same on both PCs.
- Turn 5: Portugal's leader was killed at Austria's turn start. The client logged the new leader at once, the host did not, and the host crashed soon after (Q11, POPE-6). The leader kill now runs in SP only, and turn 5 tests 1212's own Pope succession instead.
- Afterwards the friend could not rejoin the reloaded campaign ("game versions are not the same"). Both PCs still had the same packs then (the host unticked ours only later, for a normal campaign), so the cause is unknown. Next time, note the exact message and which save was loaded (autosave or manual).

**2026-10-30, MP co-op, 2 PCs (host: Lesser Poland, client: Austria), tracer v7, difficulties 0 (host) and 1 (client).** Logs: host `MK1212_mptrace_mk_fact_lesserpoland_20261030_*.log` (Attila folder), client `sessions/29102026/friend/MK1212_mptrace_mk_fact_austria_20261030_*.log`. A first start (00:27) was left after turn 2; the test ran in the 00:31 campaign, resynced at turn 5 (00:39 logs).
- Turns 1-4: identical apart from local lines. Q6: the client picked 0 and the host 1 on turn 2, identical in both logs. COM-6: Cyzicus to Scotland, identical; the clear still unseen. PFAV-3 manual: identical.
- Turn 5: the forced Pope succession desynced (POPE-6 confirmed): the kill took effect at once on the client but not on the host. The game showed its desync message and offered a resync, which worked (state taken from the host).
- Turns 5-10 after the resync: identical line for line (68,503 lines each). KPOL-2 proclaimed on turn 6 and renamed on both PCs. VAS-1 forced vassal identical. MONG-1: the turn-8 Mongol armies spawned identically.
- Tracer: one `ERR` per PC (1212's own `FactionUnvassalized` has no character); fixed in v8, which also logs `force_make_vassal`.

**2026-10-30 evening, MP co-op, 2 PCs (host: Lesser Poland, client: Ayyubids), tracer v9.** Logs: host `MK1212_mptrace_mk_fact_lesserpoland_20261030_20*.log` (Attila folder), client `sessions/30102026/MK1212_mptrace_mk_fact_ayyubids_20261030_*.log`.
- Turns 1-8: identical up to the turn-9 probe (137,524 compared lines). MONG-1: the turn-8 armies again spawned identically.
- Turn 9: the old `q11_pope_ai_turn` probe (1212's own kill at the Papal States' AI turn) desynced in the first run and in 2 reloads, because the probe runs after the save a reload starts from. Result in `notes/mechanics/pope/mechanics_pope.md`, POPE-6. The AI-turn probes were then removed from the pack and TDD's queued kill moved to turn 9. The host went first this session (the client did on 2026-10-29/30), so turn 11's kill was made queued too: an unqueued kill at the client's turn is already answered. This campaign can be retested: a save from past the first human's turn 9 start runs the queued probe at the next human turn start, and turn 11 then uses the other human's turn. Both PCs need the new pack.
- **Retest (21:00, same campaign, loaded at the host's turn 9):** no desync. Logs: host `..._lesserpoland_20261030_210017.log`, client `sessions/30102026/..._ayyubids_20261030_210022.log`. All 173,664 compared lines are identical over turns 9-19, with no `M`, `SERR` or `ERR` lines.
  - Q11: the queued kill passed at the client's turn (Pope, turn 9) and at the host's (Portugal, turn 11). Details in POPE-6.
  - ANNEX-1: the client began annexing Mecca on turn 14 and got it on turn 17. The host was not asked: `no_tracked_vassal`, because the turn-13 forced Serbia was dropped from tracking at once. 1212's turn-start check (`mk1212_vassal_tracking.lua:111`) raised `FactionUnvassalized` at Lesser Poland's turn 13 start, the likely cause being that `force_make_vassal` had not landed yet, so Serbia still counted as at war. Bulgaria, the second human's, stayed tracked. Unconfirmed, and a test-pack timing effect, not a desync. The three other dilemma choices are still unseen.
  - Turn 13's click probe did not run: no objectives-button click on that turn. Blocker 1 is still open.
  - The game ended when the host's faction died: Brandenburg took Ascaucalis and Gothiscandza, and Kiev was besieging Belz, the last region, on turn 18. The logs end after the Latin Empire's turn 19, just before Kiev's, so the fall itself is not logged. `desync_report.txt` was not rewritten.

