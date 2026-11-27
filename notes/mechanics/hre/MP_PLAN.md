# HRE in MP: plan

HRE is SP-only today (`mechanics/main.lua`). This plan turns it on in MP. SP stays unchanged. Findings are in the notes next to this file; line numbers are in `original/`.

## Decisions (user, 2026-10-31)

| Topic | Decision |
|---|---|
| Human election vote | Dilemma at turn start, at the campaign's start and whenever the emperor or pretender changes: back the emperor / back the pretender or strongest rival / vote for yourself / keep current vote. |
| Human emperor's decree | Two-page dilemma. Page 1: three decrees and "Other decrees...". Page 2, usually a turn later: the other three and "Not now". |
| Reform 9 | Human members stay independent. Only AI members are annexed. Deliberate MP difference from SP. |

## Defaults (not asked; SP parity or the existing MP pattern)

- **Passing a reform:** a human emperor with the authority and votes is asked at turn start, with the MPC-1 snooze choices, as every other MP decision.
- **Reform votes:** a human member is asked once per reform: support or oppose. Their vote stands until the next reform.
- **Panel:** view only in MP, as DEC-UI-3. Vote, decree and reform buttons act on nothing and say the player will be asked at turn start.
- **HRE dilemmas (`mk_dilemma_hre_*`) and the pretender nomination:** stay 1212's own dilemmas, reached from model events.

## What changes on the audit

`cm:random_number` is settled as synced (`STATUS.md`). So HREF-3, HREL-2, HRED-2 and HREV-1 need no RNG swap. They are safe once **every** draw comes from a model event on every machine. The draws that break this are HREV-2 (panel open) and HREV-3 (local event).

New from reading the code for this plan:

- `HRE_Event_Reset_Timer` (`mechanics_hre_events.lua:438`) passes (min, max), but vanilla's signature is `random_number(max_num, min_num)`. Reversed bounds raise a `script_error` and return 0 with no draw (`lib_campaign_manager.lua:1891-1894`). So a new human emperor's timer is always 0 and an event fires at their next turn start. It is the same on every machine, so not a desync, and the fix is a gameplay decision (leave it, as HRED-5).
- `Add_Event_Listeners` registers only if the emperor is human when it runs, so a human who takes the throne later adds them from `Replace_Emperor` (HREV-4). In MP they register once, for any emperor, and check inside the handler.
- `Pass_Reform` (reform 9) sets `self.factions = {}` before the message check, so its message never shows. Same on every machine.
- Turning HRE on reaches MP-active readers of `mkHRE` (HREF-1): DFN and all eight kingdoms start to see real members. HRE members stop forming kingdoms, as in SP. The MP kingdom dilemmas need a test for this.
- Old MP saves have no HRE state and `is_new_game` is false, so setup never runs. They need a first-run setup, as crusades did. Save keys absent means set up now.

## Slices

Nothing ships to players until C is done. HRE stays off in MP until B.

**A. Deterministic model, HRE still off in MP.** Each with a red determinism test first.
1. HREL-1: electors no longer seeded from the local faction. All human members are added, in `mkHRE.factions` order.
2. HREF-2: both 0.5 s timers become pending state, resolved at the next faction turn start or end in MP (as VAS-1). Saved. SP keeps the timers.
3. HREF-4, HREG-1, HRER-3: world-wide checks use `MP_Once_Per_Round`.
4. HREV-2: panel text uses no model RNG in MP. HREV-3: timer and current event move to the model path, with `DillemaOrIncidentStarted` out of state in MP. HREV-4: one registration.
5. HRE-1, HREF-6, HRED-3, HRER-4, HREG-2: messages go to each qualifying human, on every machine, not to the local faction.
6. HRED-4: `Refresh_Region_Growths_Population` skipped in MP while Population is off.
7. The new pending state is saved (HREF-2, HREV-3). HREF-5 and HREL-4 otherwise fall under the S1 decision (`STATUS.md`): every machine reloads the same save, so an unsaved cooldown cannot make them disagree.

**Open risk (Q13).** `State_Check` reads `campaign_ai():strategic_stance_between_factions` at the emperor's turn start and sets member states from it, and votes follow from those states. If that value differs between machines, HRE desyncs however clean the script is. `mechanics_pope_favour.lua` already reads it in MP, but it is not logged. The tracer needs an `A stance` line per member before HRE is trusted. If it differs, states must come from synced data instead.

**B. Enable, humans view only.**
8. Panel view only (HREU-1, HRED-1, HRER-1, HRER-2, HREL-3). HREU-2, HREU-3 and the panel's population read.
9. Old-save setup.
10. `Add_HRE_Listeners` in the MP branch. Test the DFN and kingdom readers with live `mkHRE` state (HREF-1).

Also done in B: 1212's HRE and Sicily story on in MP (STORY-HRE; Sicily's crusade dilemma stayed SP-only, as `mpfix_crusade_*` already asks; 1212 25.11.26 removed it, SSIC-2), one pretender offer at a time (HREF-9), abandoned regions (HREG-5).

**C. Human choices, through TWASE (user, 2026-11-03). Done 2026-11-03 (HREU-4, HRER-6, HREF-11).** This replaces the `MP_Choice` design in the decisions table above: the panel's own buttons act, as in SP, through `MP_Send` (HREU-4), like Decisions, Annex and the crusade join button. Without TWASE on every PC the panel stays view only; no `mpfix_hre_*` dilemmas are built.
11. Reform votes and passing a reform (`hre_reform_vote`, `hre_reform`).
12. Election vote and backing a candidate (`hre_vote`, `hre_back`).
13. Decrees (`hre_decree`): the six buttons, as in SP, so no decree pages.
14. Reform 9 leaves humans out (HRER-6).
15. *Dropped: the generated dilemmas.*
16. The 9 kingdom and Rome handlers re-check the HRE gate at the answer: a human elected emperor while a form-kingdom dilemma is queued must not form it. Done 2026-11-03 (HREF-11).

**D. In game.** Test-trigger scenarios for a forced election, decree, reform and pretender, on the rig. Include Frankfurt's transfer to a new emperor: it lands at a turn end, a moment no script transfer has been seen at in MP. HRE stays MEDIUM at best until seen.

## Not in scope

- Population stays off. Decrees and reform 9 run without it in MP.
- HRED-5, HREF-7, HREF-8, HREL-5, HRER-5 are the same on every machine: they need their own decision, as POP-6 does.
- `DebugLog`'s `io.open` (HRE-2) writes a file nothing reads and logic never sees. Left as is unless `io` turns out to be missing in game.
