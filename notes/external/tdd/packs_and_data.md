# TDD (The Dawnless Days) v1.1.0: packs and non-script data

Study notes only. TDD ships no licence or permission text (see below), so treat it as all rights reserved: nothing here is
copied into our packs. Extracted files are in `reference/tdd/data/` and `reference/tdd/tsv/` (git-ignored); file lists in
`reference/tdd/lists/p1.txt`..`p6.txt`.

## What this part is

Six PFH4 packs in `source-packs/external/`. Pack 1 holds all scripts plus db, `.loc`, UI, start position and audio; packs 2-6
are art only. This note covers everything except the Lua (covered by the other TDD notes).

## Pack split and load order

| Pack | Size | Files | Content |
|---|---|---|---|
| `tdd_pack1_main` | 1.0 GB | 23,591 | scripts, `db/` (~250 tables), `text/db` (216 .loc), `ui/`, `campaigns/main_attila_map/startpos.esf` + `missions.txt`, `campaign_maps/`, animations, audio, movies, fxc |
| `tdd_pack2_battles` | 4.6 GB | 7,552 | `terrain/tiles`, `terrain/battles`, textures |
| `tdd_pack3_campaign` | 0.3 GB | 436 | campaign map terrain and rigidmodels (`rom_third_age_map`) |
| `tdd_pack4_models` | 10.3 GB | 20,614 | `variantmeshes/_variantmodels` only |
| `tdd_pack5_buildings` | 4.6 GB | 8,215 | `rigidmodels/buildings` only |
| `tdd_pack6_weather` | 2.4 GB | 3,666 | vegetation, weather, `script/fauna_config.xml` (XML, not Lua) |

- All six headers: PFH4, pack type 3 (Mod), **0 pack dependencies** in the header, same as our builder writes. Every
  `dependencies_manager_v2.rpfm_reserved` is `[]` (pack 6 has none). So TDD declares no load order in the packs; order
  comes from the launcher / the user. The `pack1..pack6` names only sort the packs. Nothing collides across packs (each
  owns separate folders), so their relative order is not important. HIGH confidence (header bytes + file lists).
- `settings.rpfm_reserved` is RPFM's default (no compression). Pack 1 only adds two diagnostics ignores for
  `db/factions_tables` (`settler_rebellion_faction`, `movie_death_event`). `notes.rpfm_reserved` is empty everywhere.
- Load-order check: pack 1 has `lua_scripts/frontend_pack_check.lua` (front-end check that the packs are present). That is
  Lua, so it's left to the script notes; it's the only pack/version check found.
- Pack 1 also overrides `script/_lib/lib_campaign_manager.lua` (84 KB), so TDD runs a modified CA campaign manager. See
  the script notes for the diff.

## MP-specific data

- **`campaign_mp_coop_groups` / `_to_factions`:** one group, `main_attila_map_coop`, holding 23 factions (Dale, Gondor,
  Isengard, Mordor, Erebor, Harad, Rohan, Lothlorien, Woodland Realm, Gundabad, ...). This controls which factions can be
  picked together in an MP co-op lobby. Worth checking whether 1212 ships this table for `main_attila` (not checked here).
- **`mp_force_gen_template_junctions`** (37 KB): per-faction MP force templates for each battle type (`land_normal`,
  `siege_attack`, `naval_normal`, ...). Used by custom/MP battle force generation, not campaign. Not relevant to desyncs.
- **`campaigns_tables`:** a single campaign, `main_attila_map` on map `rom_third_age_map` (plus a `main_attila` row).
- **`campaign_variables` + `campaigns_campaign_variables_junctions`:** gameplay tuning (morale, occupation, horde food,
  zone of control, per difficulty). Nothing named MP or co-op. These are DB values, the same on every machine with the
  same pack, so no desync risk.
- **`plagues_permitted_campaigns`:** one plague, `rom_panic_outbreak`.

## Victory conditions (VICT-1)

**TDD has the MP victory missions in its start position; 1212 does not.** HIGH confidence.

- A string scan of TDD's `campaigns/main_attila_map/startpos.esf` (4.2 MB) finds `VICTORY_MISSIONS_BLOCK`,
  `att_victory_mp_coop`, `att_victory_mp_versus`, the `att_mp_coop` / `att_mp_versus` victory types and their
  `missions_localised_title_/description_` keys: the vanilla MP entries from `notes/victory_objectives.md`. TDD has
  kept them while rebuilding the start position (its SP victory types are its own: `rom_vc_1_short`, `rom_vc_2_long`,
  `rom_vc_3_domination` in `victory_types` / `victory_type_links`).
- Its scripted chapter missions (`campaigns/main_attila_map/missions.txt`: `rom_campaign_objective_good_factions` /
  `_evil_factions`, fame level 10) are issued from `start_faction()` in each faction script
  (`reference/tdd/campaigns/main_attila_map/factions/rom_fact_dale.lua:148-152`). That runs only after the SP intro cutscene
  (`:73-80`); the MP callbacks (`:114-139`) are empty. So in MP TDD relies on the start position's `att_victory_mp_*`
  missions and adds no scripted ones.
- **Lesson for VICT-1:** the way TDD does it is fix option 1 (the MP victory missions in the start position). That
  confirms the missing entries are the cause, and that a mod-built start position can include them. It's still 1212's data,
  so option 3 (ask the 1212 team to keep the vanilla `att_victory_mp_*` entries when they rebuild `startpos.esf`) remains
  the cleanest. TDD is evidence we can point them to.

## Dilemmas and incidents (synced choices)

- 134 dilemmas in `db/dilemmas_tables/rom_dilemmas` (full cdir tables: payloads, option junctions, follow-ups) and a large
  incidents set.
- Relevant to Blocker 1 (UI to synced state): a family of **`rom_dilemma_liberate_<faction>`** (21 rows) and
  **`rom_dilemma_fact_lor_nenya_ability_*`** (Lothlorien "ability" choices). Going by the names (a guess), TDD makes player
  choices such as liberating a faction or using a faction ability through dilemmas, the same synced path we use
  (DilemmaChoiceMadeEvent). Whether they're issued from a model event or straight from a UI click is for the script notes
  to confirm (e.g. `mechanics/beacons_of_gondor.lua:176` calls `trigger_dilemma`).
- `rom_subject_mechanic_gondor_beacons` is a dilemma row linked through `dilemma_to_campaign_subject_junctions`.

## Licence / permission text

None. `text/credits.xml` is an in-game credits roll (mod director "victimized. aka MrJox", co-directors bloodmagpie,
Maestro, Vikus van der Merwe, plus art/audio teams) with no licence, permission or redistribution wording (grep for
licen/permission/redistrib/reupload: 0 hits). `audio/tdd_audio_readme.txt` (by Tollski, 2025-09-22) is only audio loudness
change notes. So: all rights reserved, study only, as the brief says.

## MP handling found (brief problems 1-5)

1. POPE-6 kills: nothing found in data (the startpos has no relevant data; scripts are out of scope here).
2. Blocker 1: the dilemma families above suggest dilemmas are their synced choice path (guess from names).
3. Local-faction / timers / RNG / pairs / save: nothing found in data.
4. MP detection: no MP-specific DB switches apart from the co-op group table and the start position's MP victory missions.
5. Reusable: front-end `frontend_pack_check.lua` (for the script notes); pack layout matches our builder (type 3, no deps).

## Desync risks TDD itself still has

None found in the data. DB/startpos are identical on every machine running the same packs. The real risk is version
mismatch between players, and the packs have no version marker besides the `v1.1.0` filename (the front-end pack check
may cover this).

## Ideas for us (ranked)

1. **VICT-1:** cite TDD's startpos (keeps `att_victory_mp_coop/versus`) when asking the 1212 team to restore the MP victory
   missions; keeps option 1/3 as the real fix, scripted missions (option 2) only as a fallback.
2. **Blocker 1:** look at how TDD issues `rom_dilemma_liberate_*` and Nenya ability dilemmas (script notes) as a model for
   turning 1212's UI actions into dilemmas.
3. **Co-op lobby:** check whether 1212 has `campaign_mp_coop_groups` rows for its playable factions; TDD's single
   all-factions group is the simple pattern.
