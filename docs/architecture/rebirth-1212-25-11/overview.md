# MP Rebirth for 1212 25.11.26: Overview

Status: Approved
PRD: none (1212 release integration; analysis below)
Last updated: 2026-11-27

## Summary
1212's next release ships three packs: `1212scripts-24.11.26-0.0.1.pack`, `1212compbuild-25.11.26.pack` and `1212startpos-25.11.26.pack`. MP Rebirth replaces whole 1212 files, and 20 of the files we override changed upstream. Shipping Rebirth unchanged would remove 1212's new content in those files and break the new pope system. This board rebases Rebirth onto the new release and enables every new feature in MP.

## Rules
- **1212 is the source of truth for mechanics.** When the release changes how a feature works, our `src/` copy adopts their mechanics. Our layer only adds what MP needs: sync, once-per-round, MP_Send/MP_Choice, queued kills and saved state. Our own variants that upstream has now replaced are retired.
- **Every new feature is enabled in MP**, made deterministic first: note → red test → green → review → rig (CLAUDE.md workflow, `notes/PLAYBOOK.md` classes).
- Conventions are CLAUDE.md and `notes/PLAYBOOK.md`. There is no `docs/conventions.md`.

## Packs and load order
| Pack | Role | Notes |
|---|---|---|
| `1212scripts-24.11.26-0.0.1.pack` | Replaces `1-1212scripts.pack` | 31 Lua files changed, 1 new (`mechanics/mechanics_agent_skills.lua`). Adds pope UI assets (`papal_btn_*`, `button_small_*`) and 4 new movies. |
| `1212compbuild-25.11.26.pack` | Add-on above `1212compbuild_v2.pack` | 82 overriding files (DB, loc, skill icons) and 40 new ones (`compbuild_traditions_13_11_26`, start_pos_* tables, `_data` tables). v2 stays. |
| `1212startpos-25.11.26.pack` | Only `campaigns/main_attila/startpos.esf` | Newer BOB build. Same 184 factions and 58 playables, same victory blocks. None of 1212's script save values are baked in any more. |

Our fixes pack still loads above all of them. `tools/gen_mp_victory.py` works unchanged when given the startpos pack, but its default still points at v2's old start position.

**LOD risk:** the new compbuild's `warscape_rigid_lod_range_tables/_data` sets every range to 0, which means no LOD switching. Sol's `!mk1212_lod_range` should still win on file-name order. This is unverified in game (S-019).

**DB:** no collisions with our `mpfix_` rows, and every key those rows reference still exists. Removed upstream: `mk_dilemma_crusades_join_fifth_crusade` and `mk_dilemma_story_sicily_join_crusade`; our `src/.../story/story_sicily.lua:105` still fires the second one. Added upstream: `mk_dilemma_crusades_join` plus 15 per-city variants, `college_vote_offer_2..20`, `rome_conquered_*` and `rome_restore_papacy`.

## Overridden files: upstream vs ours
| File(s) | Upstream change | Upstream adopted from us | Ours to re-apply | Story |
|---|---|---|---|---|
| `mechanics/main.lua` | Registers agent skills (SP only) | — | MP registration of annex, buffer, decisions, HRE, population and trading; agent skills in MP | S-003, S-017 |
| `common/mk1212_common.lua` | Immortality on a 0.5 s TimeTrigger (T1); old-age check for every character, once per round; `Log_Immortality` | Once-per-round age check | COM-2/5/6/7, turn-boundary immortality clear, `REGION_TO_TRANSFER` save, MP difficulty 0, `cm:random_number` | S-004 |
| byzantium, persia, timurid, mongol, england, sicily, decisions_ui | `Unlock_Achievement(key, faction)`; `Cutscene_Play`; Mongol war declared by `TOLUI_KEY`; England old-save clean-up; Sicily dilemma removed; no decisions flash | ENG-3 | MP_Choice decisions, invasion sync, ENG-1/FRA-2 | S-003 |
| HRE (5 files) | Humans first among electors, `ai_voter`, non-member cleanup; 20-turn pretender; `Accept_Pretender`; expansionism cleared after reform 9; pretender named by the Pope | HREL-1, HRE debug `io.open` | HREL-5, HREF-2, HRER-3/4/6, HREG-1/2/5, MP_Send handlers, `Message_Factions` in `Accept_Pretender` (L1 at `factions:289`) | S-005 |
| population, DFN | Population cap 1,000,001; Persian factions have no rank 5 | — | POP-1/5/9 and bug fixes; DFN on in MP, `DFN_MP_Panel_Sync` | S-006 |
| `mechanics_pope.lua` | Requires the College; succession split (conclave in SP); `Seat_Pope_Character` | POPE-3 | POPE-2 (once per round, `:230`), POPE-6 (queued kill), crusades on in MP, MP UI listeners | S-007 |
| `mechanics_pope_favour.lua` | Priest skills, spy action, AI drift, Papal Peace missions, cardinals' plea, 4 Rome dilemmas | PFAV-3, CRUS-12 | PFAV-2, PFAV-7, Jerusalem faction check at `:1251` | S-008, S-011, S-015 |
| `mechanics_pope_crusades.lua` | New scheduling, requester, per-city join dilemmas, AI crusade armies, Catholic targets, Cairo choice | Part of CRUS-2 | CRUS-1/3/4/5/7–11, MP_Choice joins, per-faction recruit caps | S-009 |
| `mechanics_pope_ui.lua` | College, conclave, crusade request and spy panels; join and recruit reworked | — | MP listeners and MP_Send click path; recruiting rebuilt on `Get_Crusader_Card_Pope_UI` (our PUI-2 test probably never matched); PUI-6 wipe | S-010, S-013 |
| `mechanics_pope_college.lua` (not overridden) | New, 3,282 lines, SP-only, local-faction driven | — | Made per-faction and synced | S-012–S-014, S-016 |

## Known MP risks in the new upstream code
These run in MP today:
- `mechanics_pope.lua:285-299`: unqueued kill, then `faction_leader()` is re-read (K1).
- `:230`: succession runs once per human (M1).
- favour `:868` → `Return_Rome_Pope` → 0.5 s timer → `Rome_Returned_Pope`: transfer, peace and kill, with the `ROME_RETURN_*` state unsaved (T1/S1).
- common N:589: immortality clear on a `TimeTrigger` (T1).
- HRE factions `:289`: `get_local_faction()` message (L1).

These matter once the new features are on in MP:
- The crusade start is driven by `PanelClosedCampaign` and `LoadingScreenDismissed` (U1, crusades `:950`, `:357`).
- Mission keys come from `get_local_faction()` (crusades `:933`, `:967-979`).
- All humans get a dilemma off their own turn (crusades `:1041`).
- `pairs` and random draws (crusades `:1251-1287`).
- Unqueued kill (crusades `:1392`).
- The College and conclave act on `get_local_faction()` (ui `:1287`, `:1821`, `:1849`, `:1888`, `:2173`; college `:2320`, `:2402`, `:2498`, `:2952`).
- `CharacterCreated` agent commands at AI turns (agent_skills `:33-77`) have not been checked across PCs.

## Out of scope
Ironman achievements stay off in MP; upstream's `Unlock_Achievement` returns early in MP anyway.
