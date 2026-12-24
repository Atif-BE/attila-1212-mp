# MP Rebirth for 1212 25.11.26: Stories

Status: Approved
PRD: none (1212 release integration; see overview.md)
Last updated: 2026-11-27

Every story follows the CLAUDE.md workflow: note, red test, green, full suite, reviewer, commit, record. Work happens in a worktree that merges to local `main`. Mechanics come from new 1212; our layer only makes them MP-safe. Tags: `backend` covers campaign script logic, DB and tools; `frontend` covers UI panels and click paths (MP_Send senders).

## E1: Baseline refresh

### S-001: Swap in the new 1212 packs and re-extract the baseline
Tag: backend
Size: hard
Epic: E1
PRD: I1
Depends on: none
Status: Todo

Put `1212scripts-24.11.26-0.0.1.pack`, `1212compbuild-25.11.26.pack` and `1212startpos-25.11.26.pack` from `C:\Users\Atif\Downloads\` into `source-packs/`. Remove `1-1212scripts.pack` and keep `1212compbuild_v2.pack`. Re-extract `original/` from the new scripts pack and re-dump `reference/1212loc/`. Update the pack names in:
- `tools/gen_mp_victory.py:19`
- `tools/test_mp_victory.py:31,267`
- `tools/test_attila_db.py:8`
- `tools/bench.py:33`
- CLAUDE.md (Tooling, Load order)
- `notes/victory_objectives.md`

List the Lua tests that now fail in the story notes.

Acceptance criteria:
- [ ] Given the new scripts pack, when `original/` is re-extracted, then `git diff --stat original/` shows exactly the 31 changed Lua files, the new `mechanics_agent_skills.lua` and the changed DB/loc files.
- [ ] Given the new pack names, when `python -m unittest discover -s tools -p "test_*.py"` runs, then it passes.
- [ ] Given the Lua suite, when it runs against the new `original/`, then every failure is listed in the story notes with the story that fixes it.

### S-002: Regenerate the MP start position from the new startpos pack
Tag: backend
Size: simple
Epic: E1
PRD: I1
Depends on: S-001
Status: Todo

Run `python tools/gen_mp_victory.py source-packs/1212startpos-25.11.26.pack` (VICT-1).

Acceptance criteria:
- [ ] Given the new start position, when the generator runs, then all 58 playable factions get both the versus and the co-op MP missions.
- [ ] Given `tools/test_mp_victory.py`, when it runs on the new file, then it passes.

## E2: Rebase the small overrides

### S-003: Rebase the story, kingdom and invasion overrides
Tag: backend
Size: standard
Epic: E2
PRD: I2
Depends on: S-001
Status: Todo

Start each file from the new upstream copy and re-apply our hunks.
- Pass `faction_name` to `Unlock_Achievement` in `byzantium_reconquest.lua` and `kingdom_persia.lua`. Do the same in the HRE reforms and population calls once S-005 and S-006 land.
- Add `Cutscene_Play` to `mongol_invasion.lua` and `timurid_invasion.lua`.
- Declare the Mongol war as `TOLUI_KEY` on Khwarazm.
- Add the old-save clean-up to `story_england.lua`.
- Take upstream's `story_sicily.lua`: its deleted `mk_dilemma_story_sicily_join_crusade` is no longer fired. Our `src/` copy still fires it at `:105`.
- Remove the decisions button flash.
- Add the agent-skills require to `mechanics/main.lua`. Enabling it in MP is S-017.

Acceptance criteria:
- [ ] Given the Mongol invasion starts, when its war is declared, then the Ilkhanate (`TOLUI_KEY`) declares on Khwarazm in SP and MP alike.
- [ ] Given each invasion start, when it fires in MP, then `Cutscene_Play` is called once per invasion, and the state logs of two machines are equal.
- [ ] Given an old save where Normandy was already won, when England's turn starts, then England and France are set neutral once.
- [ ] Given a Sicily campaign, when a crusade is under way, then no removed dilemma key is triggered.
- [ ] Given the full suite, when it runs, then the existing MP tests for these files pass.

### S-004: Rebase mk1212_common.lua (immortality and old age)
Tag: backend
Size: hard
Epic: E2
PRD: I2
Depends on: S-001
Status: Todo

Take upstream's old-age mechanics: `Check_All_Character_Ages` over every character, and the refactored `Check_Character_Age`. Run them once per round through `MP_Once_Per_Round`. Take `Log_Immortality`, which is off by default. Keep our design for the immortality clear after a region transfer: in MP it runs at the next turn boundary, not on upstream's 0.5 s `TimeTrigger` (T1). Read upstream's saved `TEMP_IMMORTAL_CHARACTERS` into our pending set. Keep COM-2/5/6/7.

Acceptance criteria:
- [ ] Given a region transfer in MP, when two machines process the turn, then each issues the same immortality-clear commands at the same boundary.
- [ ] Given a turn with characters due an age level, when two humans start their turns, then old age is checked once per round and the draws are equal on both machines.
- [ ] Given a save from plain new 1212 with `TEMP_IMMORTAL_CHARACTERS` set, when it is loaded, then those characters are cleared at the next boundary.
- [ ] Given SP, when a region transfer happens, then immortality is cleared as in the new `original/`.

## E3: HRE, population and DFN

### S-005: Rebase the five HRE files on upstream's mechanics
Tag: backend
Size: hard
Epic: E3
PRD: I3
Depends on: S-001
Status: Todo

Take upstream's mechanics:
- the elector code: humans first, `ai_voter`, removing non-members
- the 20-turn pretender mission and `Accept_Pretender`
- `Clear_All_Imperial_Expansion_Effect_Bundles` after reform 9
- the gated debug log

Drop our MP human-elector loop, which upstream replaces. Re-apply HREL-5 (`elections:582`), HREF-2, HRER-3/4/6, HREG-1/2/5, all MP_Send handlers and `Is_First_Run`. Put the MP pretender offer guard in front of `Accept_Pretender`, and use `Message_Factions` in it (L1 at `factions:289`).

Acceptance criteria:
- [ ] Given a human HRE member who isn't a historical elector, when reform 1 builds the prince-electors, then the human keeps an elector seat.
- [ ] Given a human vote cast through MP_Send, when the human's turn starts, then the vote isn't overwritten, on both machines.
- [ ] Given a pretender dilemma accepted in MP, when it resolves, then every human gets the message and the state logs of two machines are equal.
- [ ] Given reform 9 in MP, when it passes, then expansionism bundles are cleared and human members are not annexed (HRER-6).

### S-006: Rebase population and dynamic faction names
Tag: backend
Size: standard
Epic: E3
PRD: I3
Depends on: S-001
Status: Todo

Take upstream's `POPULATION_REGION_LIMIT` with `Enforce_Population_Limit_Region`, and the guards for Persian factions with no rank 5. Re-apply POP-1/5/9, the population bug fixes, the `has_region()` guards, DFN in MP and `DFN_MP_Panel_Sync`.

Acceptance criteria:
- [ ] Given a region above the population limit, when growth runs on two machines, then every class is scaled down to the same numbers.
- [ ] Given a Persian faction at rank 4, when the DFN rank check runs, then it isn't promoted, and no nil name reaches the UI.
- [ ] Given the existing population and DFN MP tests, when the suite runs, then they pass.

## E4: Rebase the pope core

### S-007: Rebase mechanics_pope.lua on the new succession
Tag: backend
Size: hard
Epic: E4
PRD: I4
Depends on: S-001
Status: Todo

Take upstream's succession split (`Pope_Succession`, `Pope_Changeover_Automatic`, `Seat_Pope_Character`, the new `Pope_Changeover` signature) and the `require` of the College, so the College loads in SP and MP. Re-apply:
- POPE-2: once-per-round succession at `:230`
- POPE-6: a queued kill and the pending trait in `Seat_Pope_Character`, with no re-read of `faction_leader()`
- crusade listeners registered in MP
- the MP pope UI listeners

Acceptance criteria:
- [ ] Given a Pope's death in MP with two humans, when the round runs, then the succession happens once, with one queued kill at a human turn start, and the state logs of two machines are equal.
- [ ] Given SP, when a Pope dies, then the succession matches the new `original/` (the conclave opens).
- [ ] Given a save with `POPE_TRAIT_PENDING`, when it is loaded, then the trait is applied on the leader event.

### S-008: Rebase mechanics_pope_favour.lua
Tag: backend
Size: hard
Epic: E4
PRD: I4
Depends on: S-007
Status: Todo

Take upstream's favour mechanics: AI favour drift, Papal Peace missions, the cardinals' plea against excommunication, and the listeners that are now always registered. Re-apply:
- PFAV-2: `PendingBattle` clears the debounce in MP
- PFAV-7: the MP "Ask the Pope for money" dilemma, lifting the 5 SP gates
- the Jerusalem faction check at `:1251`

Drop our PFAV-3 and CRUS-12, which upstream now covers. The Rome dilemmas are S-011, and priest skills and the spy action are S-015.

Acceptance criteria:
- [ ] Given AI factions at their turn starts, when favour drifts, then the values and draws are equal on two machines.
- [ ] Given a Papal Peace mission condition, when it is issued in MP, then it goes to the right faction at that faction's turn, on both machines.
- [ ] Given a human in MP, when they ask the Pope for money, then the dilemma resolves identically on both machines.

### S-009: Rebase mechanics_pope_crusades.lua on upstream's crusade flow
Tag: backend
Size: hard
Epic: E4
PRD: I4
Depends on: S-007, S-008
Status: Todo

Take upstream's mechanics:
- scheduling and the preliminary warning
- the `Begin_Crusade` requester
- `Join_Crusade_Crusades`
- per-city `mk_dilemma_crusades_join[_city]`
- AI crusade armies
- crusades against excommunicated Catholics
- the two-choice Fifth Crusade Cairo settlement

In MP:
- Each human gets 1212's own join dilemma at their own turn start, through `MP_Choice`.
- The crusade start moves off `PanelClosedCampaign`/`LoadingScreenDismissed` (U1) onto a turn-start path.
- Mission keys come from the joining faction, never `get_local_faction()`.

Re-port CRUS-1/3/4/5/9/10/11 and the per-faction recruit caps. Retire the `mpfix_crusade_*` rows and `tools/gen_crusade_dilemmas.py` with their tests. Rework `tests/mechanics/pope/mechanics_pope_crusades_test.lua`.

Acceptance criteria:
- [ ] Given a crusade is called in MP, when it starts, then it starts at the same deterministic point on both machines, with no UI event involved.
- [ ] Given two Catholic humans, when the crusade starts, then each gets the join dilemma at their own turn start, and the choices apply identically on both machines.
- [ ] Given a crusade against an excommunicated Catholic, when it runs and ends, then the state logs of two machines are equal.
- [ ] Given the Fifth Crusade takes Cairo, when the owner chooses, then both choices resolve identically on both machines.
- [ ] Given SP, when a crusade runs, then the flow matches the new `original/`.

### S-010: Crusade panel join and recruit through MP_Send
Tag: frontend
Size: hard
Epic: E4
PRD: I4
Depends on: S-009
Status: Todo

Rebase `mechanics_pope_ui.lua` on upstream's version and re-apply the MP listener block and the MP_Send click path. Rebuild recruiting on `Get_Crusader_Card_Pope_UI` and `Recruit_Crusader_Pope_UI`: our old `"_crusader"`/`"active"` test never matched. In MP, the join button applies upstream's bundle on the clicked army through MP_Send. Keep the PUI-6 wipe. Bump `MP_SEND_PROTOCOL`.

Acceptance criteria:
- [ ] Given a human clicks Join on one machine, when the message is handled, then the same army gets the bundle and the same favour on both machines.
- [ ] Given a human recruits a crusader card on one machine, when the message is handled, then the unit and the per-faction cap change identically on both machines.
- [ ] Given an older-protocol peer, when a message arrives, then it is refused, as the protocol check requires.

## E5: Enable 1212's new features in MP

### S-011: Rome dilemmas in MP
Tag: backend
Size: hard
Epic: E5
PRD: I5
Depends on: S-008
Status: Todo

Start with the MP design note. Enable the four Rome dilemmas (spare, depose, install, restore) in MP. `Return_Rome_Pope` → `Rome_Returned_Pope` resolves at the next human turn start from saved `ROME_RETURN_*` and `ROME_PENDING_*` state, not on the 0.5 s timer (T1/S1). Kills are queued (K1), and the `create_force` follow-up runs in its callback.

Acceptance criteria:
- [ ] Given each of the 4 choices in MP, when it resolves, then the transfer, peace, excommunication lift and kill happen at the same human turn start on both machines.
- [ ] Given a save made between the choice and the resolution, when it is loaded, then the resolution still happens once.

### S-012: College of Cardinals state per faction in MP
Tag: backend
Size: hard
Epic: E5
PRD: I5
Depends on: S-007
Status: Todo

Start with the MP design note: each human's cardinals, pensions and approaches in a multi-human campaign, following SP. Lift the College's SP gates. Key roster, pension and approach state by the acting faction, never `get_local_faction()`. Run turn processing once per round, and save every value.

Acceptance criteria:
- [ ] Given two Catholic humans with cardinals, when a round runs, then the College state and draws are equal on both machines.
- [ ] Given a save and load mid-campaign, when it is loaded, then the College state is restored for every human.
- [ ] Given SP, when the College runs, then it matches the new `original/`.

### S-013: College panel actions through MP_Send
Tag: frontend
Size: hard
Epic: E5
PRD: I5
Depends on: S-009, S-010, S-012
Status: Todo

The College panel sends bribe, threat, unseat, pension, assassinate the Pope and "Call a Crusade" through MP_Send. Synced handlers apply each one for the sending faction. The panel shows each player's own College and is otherwise UI only. Bump `MP_SEND_PROTOCOL`.

Acceptance criteria:
- [ ] Given a human performs each College action on their machine, when the message is handled, then the state changes identically on both machines.
- [ ] Given two humans, when each opens the panel, then each sees their own cardinals and options.
- [ ] Given "Call a Crusade" is sent, when it is accepted, then the crusade starts through S-009's deterministic path.

### S-014: Conclave in MP
Tag: backend
Size: hard
Epic: E5
PRD: I5
Depends on: S-007, S-012
Status: Todo

Start with the MP design note: who votes, and when, with several Catholic humans. Every Catholic human votes through a synced path. Vote offers come at each human's own turn. The result is decided at a deterministic point (a human turn start) with the queued kill and seat from S-007. The conclave panel is UI only and sends its vote through MP_Send.

Acceptance criteria:
- [ ] Given a conclave with two humans and AI cardinals, when it resolves, then the same Pope is elected and seated on both machines.
- [ ] Given a human doesn't vote, when the conclave closes, then the result is still decided the same way on both machines.
- [ ] Given SP, when a conclave runs, then it matches the new `original/`.

### S-015: Priest favour skills and the Undermine Papal Favour spy action in MP
Tag: backend
Size: standard
Epic: E5
PRD: I5
Depends on: S-008
Status: Todo

Enable the priest favour skills and the "Undermine Papal Favour" spy action in MP, made deterministic. If the action is clicked, it goes through MP_Send.

Acceptance criteria:
- [ ] Given a priest with favour skills, when the round runs, then the favour changes are equal on both machines.
- [ ] Given a spy uses Undermine Papal Favour, when it resolves, then the outcome and draws are equal on both machines.

### S-016: The Pope names a pretender in MP
Tag: backend
Size: standard
Epic: E5
PRD: I5
Depends on: S-005, S-012
Status: Todo

Enable `Pope_Opposes_Emperor_Pope_College`, `Can_Pope_Name_Pretender` and `Pope_Names_Pretender` in MP, on synced College and favour state. Feed the result into S-005's MP pretender offer.

Acceptance criteria:
- [ ] Given a Pope who opposes the Emperor in MP, when the pretender check runs, then the same pretender is named and offered on both machines.

### S-017: Agent starting skills in MP
Tag: backend
Size: standard
Epic: E5
PRD: I5
Depends on: S-003
Status: Todo

Register `Add_Agent_Skills_Listeners` in MP. Using the tracer, check on the rig that `add_agent_experience` issued from `CharacterCreated` at an AI turn reaches both PCs. If it doesn't, defer the command to the next human turn start from saved state. Fix up existing agents when an old MP save is loaded.

Acceptance criteria:
- [ ] Given an agent created at an AI turn in MP, when the skills are granted, then both machines' logs show the same experience commands.
- [ ] Given an old MP save, when it is loaded, then existing agents get their starting skills once.
- [ ] Given the rig check, when it is done, then its result is recorded in `notes/STATUS.md`.

## E6: Verify and release

### S-018: Two-instance MP rig session with the tracer
Tag: backend
Size: hard
Epic: E6
PRD: I6
Depends on: S-002, S-003, S-004, S-005, S-006, S-007, S-008, S-009, S-010, S-011, S-012, S-013, S-014, S-015, S-016, S-017
Status: Todo

Play a test campaign on the two-instance rig with the tracer and the test-trigger pack. Cover:
- a Pope succession and a conclave
- a College action
- a crusade start, join and recruit
- a Rome dilemma
- an HRE election
- a region transfer
- an agent created at an AI turn

Acceptance criteria:
- [ ] Given the session, when every scenario above has run, then the tracer shows no desync, and the results are in `notes/STATUS.md`.

### S-019: LOD check with Sol's packs and the new compbuild
Tag: backend
Size: simple
Epic: E6
PRD: I6
Depends on: S-001
Status: Todo

The new compbuild ships `warscape_rigid_lod_range_tables/_data` with every range at 0. Check in a battle with Sol's packs, the new 1212 packs and our fixes pack.

Acceptance criteria:
- [ ] Given a siege battle, when the camera moves from 50 m out to 400 m, then building and unit LODs visibly switch. If they don't, the issue is written up for Sol and the 1212 team in `notes/performance/building_lods.md`.

### S-020: Release prep for 1212 25.11.26
Tag: backend
Size: simple
Epic: E6
PRD: I6
Depends on: S-018
Status: Todo

Under "Unreleased" in `notes/workshop/changelog.txt`, say:
- the release needs 1212 25.11.26
- every MP player must update
- the new pope features, the College, conclave, Rome dilemmas and agent skills now work in MP
- old mid-campaign saves are not guaranteed to work

Update `notes/workshop/description.txt` and the `notes/STATUS.md` rows, and build the fixes pack. Do not deploy until 1212 publishes its release.

Acceptance criteria:
- [ ] Given the built fixes pack, when it is opened in RPFM, then it has the new start position and every rebased override.
- [ ] Given the changelog, when it is read, then it states the 1212 version requirement and the mandatory update.

## Coverage
| Area | Stories |
|---|---|
| I1 Baseline (packs, `original/`, start position) | S-001, S-002 |
| I2 Small overrides and `mk1212_common` | S-003, S-004 |
| I3 HRE, population, DFN | S-005, S-006 |
| I4 Pope core rebase (succession, favour, crusades, UI) | S-007, S-008, S-009, S-010 |
| I5 New 1212 features in MP | S-011, S-012, S-013, S-014, S-015, S-016, S-017 |
| I6 Verify and release | S-018, S-019, S-020 |
