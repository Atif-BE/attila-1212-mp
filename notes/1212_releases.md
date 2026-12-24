# 1212 releases and our baseline

Which 1212 release `original/` and the tools are built against, and what changed at each switch. The plan for the rebase is in the architecture board `rebirth-1212-25-11` (stories S-001 to S-020).

## 1212 public release, December 2026 (baseline since 2026-12-24)

The 25.11.26 files, folded into the normal Workshop packs. No add-on packs any more.

| Pack | Workshop date | Compared with 25.11.26 |
|---|---|---|
| `1-1212scripts.pack` | 2026-12-13 | **Every Lua file is byte-identical** to `1212scripts-24.11.26-0.0.1.pack`, so `original/` and `src/` need no change. Only `db/character_skill_level_to_effects_junctions_tables/` left the pack (compbuild has it) |
| `1212compbuild_v2.pack` | 2026-12-18 | Now holds what `1212compbuild-25.11.26.pack` and `1212startpos-25.11.26.pack` added. Newer: unit, mercenary and building DB tables, unit names, variant meshes, campaign lighting, LOD ranges, start position |
| `1212models1_v2.pack` to `1212models9.pack` | 2026-12-12/13 | New sizes, contents not compared (we override no unit models in the fixes pack) |
| `Custom cities beta.pack` | unchanged | Same MD5, so the building LODs stay valid |

- **Start position:** five starting buildings differ, nothing else: Avaricum (market to water supply), Rotomagus (church to water supply), Turonum (theatre to water supply), Aquileia (garrison to farm level 2), Gortyna (farm level 3 to 2). Same 58 playable factions and missions. Regenerated with `gen_mp_victory.py`; without that, our copy would have undone these five.
- **Its compressed block now ends with an LZMA end marker**, which our reader refused ("Corrupt input data"). `attila_esf.lzma_decompress` reads both kinds. What we write still has no marker, like CA's own.
- **DB and loc keys:** 46 names left and 58 came. None of the 46 is used by `src/`, `src-testtrigger/` or `original/`.
- **LOD ranges:** the all-zero table is gone (BLOD-4).
- `source-packs/` holds these two packs; the October ones are in `source-packs/old-2026-10/`.

## 1212 25.11.26 (baseline 2026-11-27 to 2026-12-24, S-001)

### Packs
| Pack | Role |
|---|---|
| `1212scripts-24.11.26-0.0.1.pack` | Replaces `1-1212scripts.pack`. Source of `original/` and `reference/1212loc/` |
| `1212compbuild-25.11.26.pack` | Add-on above `1212compbuild_v2.pack`, which stays. DB, loc and 60 skill icons. Ships no Lua and no `startpos.esf` |
| `1212startpos-25.11.26.pack` | Only `campaigns/main_attila/startpos.esf`. The default input of `tools/gen_mp_victory.py` |
| `1212compbuild_v2.pack` | Unchanged. Still ships the older `startpos.esf`, and `lua_scripts/export_ancillaries.lua` (the only `original/` file not in the scripts pack) |

`source-packs/` holds all four. `1-1212scripts.pack` is gone. In a git worktree, `source-packs/` can be hard links to the main folder's copies (`ln <main>/source-packs/<pack> source-packs/<pack>`), so nothing is copied.

### How the baseline was rebuilt
- `python tools/packtool.py extract source-packs/1212scripts-24.11.26-0.0.1.pack original campaigns/ lua_scripts/ script/` writes the pack's 157 Lua files over `original/`. Nothing was deleted: the old pack had no Lua file the new one lacks.
- `python tools/packtool.py totext source-packs/1212scripts-24.11.26-0.0.1.pack reference/1212loc` writes 23 files. The same command on the old pack reproduced the old dump exactly. The only difference was `db/dilemmas_tables`, which the old dump predates because the table was added to `tools/attila_db_schema.json` later.

### `original/`: 31 changed Lua files, 1 new
`git diff --stat original/`: 31 files, +7461 / -1387. New: `campaigns/main_attila/mechanics/mechanics_agent_skills.lua`. Under `campaigns/main_attila/`:

| File | +/- lines | Overridden in `src/` |
|---|---|---|
| `byzantium/byzantium_reconquest.lua` | 2 | yes |
| `common/mk1212_campaign_cutscenes.lua` | 4 | |
| `common/mk1212_common.lua` | 191 | yes |
| `ironman/achievements/achievement_all_the_worlds_a_stage.lua` | 1 | |
| `ironman/ironman_achievements.lua` | 328 | |
| `kingdoms/kingdom_persia.lua` | 2 | yes |
| `mechanics/decisions/mechanics_decisions_ui.lua` | 2 | yes |
| `mechanics/hre/mechanics_hre.lua` | 14 | yes |
| `mechanics/hre/mechanics_hre_elections.lua` | 62 | yes |
| `mechanics/hre/mechanics_hre_factions.lua` | 101 | yes |
| `mechanics/hre/mechanics_hre_reforms.lua` | 26 | yes |
| `mechanics/hre/mechanics_hre_regions.lua` | 12 | yes |
| `mechanics/main.lua` | 2 | yes |
| `mechanics/mechanics_dynamic_faction_names.lua` | 17 | yes |
| `mechanics/mechanics_lists.lua` | 30 | |
| `mechanics/mechanics_plague.lua` | 4 | |
| `mechanics/mechanics_silk_road.lua` | 2 | |
| `mechanics/pope/mechanics_pope.lua` | 259 | yes |
| `mechanics/pope/mechanics_pope_college.lua` | 3392 | |
| `mechanics/pope/mechanics_pope_crusades.lua` | 895 | yes |
| `mechanics/pope/mechanics_pope_favour.lua` | 864 | yes |
| `mechanics/pope/mechanics_pope_ui.lua` | 2523 | yes |
| `mechanics/population/mechanics_population.lua` | 42 | yes |
| `mk1212_coord_retriever.lua` | 2 | |
| `mongols/mongol_historical_army.lua` | 16 | |
| `mongols/mongol_invasion.lua` | 5 | yes |
| `story/story_england.lua` | 10 | yes |
| `story/story_sicily.lua` | 21 | yes |
| `story/story_world.lua` | 6 | |
| `timurids/timurid_invasion.lua` | 2 | yes |

Plus `lua_scripts/frontend_scripted.lua` (11, not overridden). "Overridden" marks the 20 files that have a copy in `src/`. Our copies still hold the old upstream text until their rebase story lands (overview, "Overridden files").

### DB and loc in the scripts pack (`reference/1212loc/`, git-ignored)
`original/` holds Lua only, as before. 1212's own DB and loc are compared as TSV in `reference/1212loc/`. 13 of the 23 dumped files changed (counts are unique first-column keys, old → new):

| File | Old → new | Added / removed |
|---|---|---|
| `db/dilemmas_tables/mkscript_dilemmas.tsv` | 23 → 59 dilemmas (by `key`) | +36 / -2 |
| `db/cdir_events_dilemma_option_junctions_tables/...` | 25 → 61 | +38 / -2 |
| `db/cdir_events_dilemma_choice_details_tables/...` | rows changed, same keys | |
| `db/cdir_events_dilemma_payloads_tables/...` | rows changed, same keys | |
| `text/db/mkscript_advice_levels.loc.tsv` | 6 → 1 | +0 / -5 |
| `text/db/mkscript_campaign_localised_strings.loc.tsv` | 59 → 61 | +2 / -0 |
| `text/db/mkscript_campaign_payload_ui_details.loc.tsv` | 49 → 57 | +9 / -1 |
| `text/db/mkscript_cdir_events_dilemma_choice_details.loc.tsv` | 107 → 247 | +152 / -12 |
| `text/db/mkscript_dilemmas.loc.tsv` | 45 → 117 | +76 / -4 |
| `text/db/mkscript_effect_bundles.loc.tsv` | 345 → 377 | +32 / -0 |
| `text/db/mkscript_effects.loc.tsv` | 31 → 32 | +1 / -0 |
| `text/db/mkscript_message_event_text.loc.tsv` | 340 → 435 | +99 / -4 |
| `text/db/mkscript_missions.loc.tsv` | 93 → 661 | +568 / -0 |

- **Dilemmas removed:** `mk_dilemma_crusades_join_fifth_crusade` and `mk_dilemma_story_sicily_join_crusade`. Our `src/campaigns/main_attila/story/story_sicily.lua:105` fired the second one; since S-003 `src/` no longer overrides that file (SSIC-2).
- **Dilemmas added:** `mk_dilemma_college_vote_offer_2`..`_20`, `mk_dilemma_crusades_join` plus 15 per-city `mk_dilemma_crusades_join_<region>`, `mk_dilemma_rome_conquered_catholic`, `mk_dilemma_rome_conquered_catholic_pretender` and `mk_dilemma_rome_restore_papacy`.
- `tools/test_attila_db.py` RealDataTests round-trip all 4 of the pack's schema-covered tables and all 19 `.loc` files byte for byte. `tools/test_src_dilemmas.py` passes, so no `mpfix_` row collides with or references a removed key.

### Open: one DB table in two 1212 packs
`db/character_skill_level_to_effects_junctions_tables/character_skill_level_to_effects_junctions` ships in the scripts pack (328,863 bytes), the new compbuild (328,123 bytes) and v2 (232,108 bytes), and all three differ. Same-named DB files don't merge: the higher pack wins. Which of the first two wins depends on 1212's intended load order, which is not known. This matters for the agent and priest skills (S-015, S-017). Ask the 1212 team, or check in game which rows are live. The table is not in our schema, so the rows weren't compared.

### Tools moved to the new names
`tools/gen_mp_victory.py` (default input is the startpos pack), `tools/test_mp_victory.py` (`source_pack()` and the skip reason), `tools/test_attila_db.py` (`SCRIPTS_PACK`), `tools/bench.py` (`PACKS_1212`: the three new packs replace `1-1212scripts.pack`, with the add-ons listed above v2), CLAUDE.md (Deliverables, Tooling, Load order) and `notes/victory_objectives.md`. `python -m unittest discover -s tools -p "test_*.py"` gives 184 tests, OK, 3 skipped. The 3 skips need Custom Cities or the model packs, which this change doesn't touch. RealStartPos (58 playable factions, both MP missions) and RealDataTests ran on the new packs.

### Lua tests that fail on the new `original/`
Before the switch the suite was 996 passed, 0 failed. After it: 984 passed, 12 failed. Every failure is an SP-equivalence test that compares our `src/` (still the old rebase) with the new `original/`. No determinism test fails.

| Test | Why it fails | Fixed by |
|---|---|---|
| `tests/mechanics/hre/mechanics_hre_mp_test.lua` "SP: src matches 1212's original through a full run of the changed paths" | Upstream's new elector code (humans first, `ai_voter`, non-member cleanup) makes 28 more log entries, starting with an extra `random_percent 50` draw at [1321]. Our `src/` HRE files are the old rebase | S-005 (passes since 2026-11-27) |
| `tests/mechanics/pope/mechanics_pope_crusades_test.lua` "SP unchanged: the preliminary message" | `original/.../mechanics_pope_crusades.lua:138` (`Scale_Crusade_Timing`, from `Add_Crusade_Event_Listeners`) calls `Pope_Turns_Per_Year`, now defined in `mechanics_pope.lua:266`, which the test's sandbox doesn't load | S-009 |
| same file, "SP unchanged: a crusade against an AI, won" | same | S-009 |
| same file, "SP unchanged: a crusade against the human player" | same | S-009 |
| same file, "SP unchanged: the timeout" | same | S-009 |
| same file, "SP unchanged: the timeout of a crusade against the human player" | same | S-009 |
| same file, "SP unchanged: the old target owner turning Catholic after a crusade ends it again" | same | S-009 |
| same file, "SP unchanged: defence armies are killed at once, unqueued" | same | S-009 |
| same file, "SP unchanged: difficulty sets the defence army's experience" | same | S-009 |
| same file, "SP unchanged: the Jerusalem mission" | same | S-009 |
| same file, "SP unchanged: the random target walks 1212's own order" | same | S-009 |
| same file, "SP unchanged: a defence army spawn" | same | S-009 |

Since S-003 the suite is green again: the crusade test stubs `Pope_Turns_Per_Year` at 2 turns per year (which fixes "difficulty sets the defence army's experience" and "the random target walks 1212's own order"), and the other 10 run as `pending(story, ...)` (`tests/lib/t.lua`). They are printed as PEND, and each fails the run once it passes, so S-005 and S-009 turn them back into `test()`.

Since S-005 the HRE SP test passes and is a `test()` again. Suite: 1022 passed, 0 failed, 9 pending (the S-009 crusade rows).

Since S-009 (2026-11-27) the crusade test is rewritten on upstream's flow: every SP scenario above is a `test()` comparing `src/` with the new `original/` (18 in all), and nothing is pending.

S-009 reworks `mechanics_pope_crusades_test.lua` on upstream's crusade flow (its SP tests are then checked against the new `original/`). The SP-equivalence tests for the other changed overrides (common, pope, favour, UI, population, DFN, story, invasions) still pass: they only cover paths that upstream left alone. Each rebase story re-checks them against the new upstream mechanics.
