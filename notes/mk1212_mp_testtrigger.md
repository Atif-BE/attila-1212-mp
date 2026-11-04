# mk1212_mp_testtrigger.lua (new, test-trigger pack `src-testtrigger/`)

Forces what is still unseen in game early in a throwaway test campaign. Unlike the tracer, this **changes** the game: every player in an MP test must have the same version installed, or none. Never give it to ordinary players. The order and what each player does: `notes/TEST_CAMPAIGN.md`.

Each scenario runs once per campaign, at the first human turn start of its turn. The pack's listener is registered before 1212's (`scripting.lua` requires it right after the tracer), so a scenario runs before 1212's own turn-start code for that faction. With the tracer installed, each writes `A scenario <name> ...` lines; the game's own effects show as the tracer's usual `C`/`E` lines.

**Safety:** everything only runs in a campaign that had this pack from its first turn (saved flag `MK1212_TESTTRIGGER_ACTIVE`, set on turn 1). Added to an existing campaign by mistake, the pack does nothing.

## Since 2026-11-04 (evening): the occupation-gift campaign (OCC-3)

The Buffer States scenario `buffer_ready` left the pack once its result was recorded (BUFF-4 and RT-2 passed on the rig, `TEST_CAMPAIGN.md`, 2026-11-04 20:36). Its code and its section of this note are in git history (`git log -- src-testtrigger`). The campaign is co-op, **host the HRE, client Bohemia** (allies from the start, so each has the other to gift to), TWASE on both PCs.

**Why a scenario is needed.** The gift option shows only on the panel after a capture, and nobody is at war on turn 2.

**Rig, 2026-11-04 21:06: the first version got stuck.** It declared both wars at the first human turn start of turn 2, together with 1212's own pretender war on the HRE (Sicily). Bohemia's PC got two "ally attacked" prompts at once; the first closed unanswered when the second opened, and the host's End Turn stayed greyed (user). The logs on both PCs matched: not a desync. So the wars moved to turn 3, one per human turn start.

- **Turn 3, `occupation_ready`, at the first human turn start, for every human** (sorted by key): the target is picked (below) and kept in `MK1212_TESTTRIGGER_WARS` (saved).
  - Among the settlements next to the human's own, a target is chosen: owned by an AI that has a capital and is not a horde; not allied with either human or with any AI ally of either, and not a tracked vassal of either (so the war can't pull in a gift recipient); and not that owner's capital. An owner outside the HRE comes first (members only if nothing else qualifies: a war between the emperor and a member changes 1212's HRE states), then the owner with the fewest regions, then the region key. Each owner is used once.
  - Not checked: vassals the engine has but 1212's tracking doesn't (e.g. from the start position). If one is a target, its master may join the war.
  - **Each human's war comes at that human's own turn start** (`occupation_war` note), from turn 3 on: the human and the owner go to war with `cm:force_declare_war`, as 1212's own pretender war does. Already at war: nothing is declared. So each call to arms on the other human's PC comes alone. The target is checked again then: if it died, became an ally (of a human or of a human's ally) or a tracked vassal, or is already at war with that human, no war comes and the note says `skipped`.
  - One note per human: `human=`, `region=`, `owner=`, `owner_regions=`. Or `skipped` with `no_target`.
- The capture itself is the player's: attack the settlement with a full army (autoresolve is fine). A walled settlement may need a siege turn first.

The listener runs under `pcall`. The pack's listener comes before 1212's, so an error in it would otherwise skip 1212's turn-start code for that faction.

**Proof:** `tests/testtrigger_test.lua`, 12 tests: nothing happens in a campaign without the pack from turn 1; the HRE and Buffer States scenarios are gone; the pick (fewest regions, then key, never an ally, a vassal or a capital); an existing war is kept; `no_target`; HRE members only as a fallback; never an ally of an ally, a horde or an unowned region, and a human with no region skipped; each war at its own human's turn start, kept across a reload between them, never twice, and skipped if the target became an ally or is already at war; save and load; the same log and draws with either local faction and either human moving first.

**Review (separate agent):** no desync and no runtime error. Fixed from it: HRE members as a fallback only, the allies-of-allies rule, two tests, and the campaign doc's wording.
**Review of the turn-3 change (separate agent):** no desync. Fixed from it: the target is checked again when its war comes. Left: if a call to arms from the first human's war is still open when the second human's war comes, two prompts could be open; the campaign steps say to answer each prompt at once.
