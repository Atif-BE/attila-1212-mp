# Performance: more LODs and imposter models (plan)

Goal: raise battle FPS beyond Sol Invictus' packs by giving the rest of 1212's models proper LODs, and later cheap imposter meshes. Each part is built as its own `.pack`, can be tested alone, and is folded into the MP Rebirth release pack at deploy time.

The user works with the 1212 team, so building on Sol's packs is allowed. Sol's files still never go into git or into our packs (see "Rules" below).

## Progress

| step | state |
|---|---|
| Phase 0: RMV2 reader/writer (`tools/attila_rmv2.py`) | **done 2026-11-07.** Round-trips all 444 building models in Custom Cities byte for byte. Units (weighted vertices) not yet tried. |
| Phase 0: `packtool build --with` (merge), `.rigid_model_v2` packing | **done 2026-11-07** |
| Phase 1: decimator (`tools/rmv2_lod.py`) | **done for static buildings 2026-11-07.** Pure Python, no meshoptimizer: it has no Windows wheels, and the only compiler here is a 32-bit MinGW. Bone weights (units) not supported yet. |
| Phase B: `mk_` building LODs | **generated 2026-11-07, revised the same day:** `!!1212ad_mp_building_lods.pack`, 128 models with 5 LODs each. The game picks LODs from `warscape_rigid_lod_range` by LOD count, not from the model (BLOD-2); under Sol's table 5 LODs switch at 50/100/200/400 m. SP check passed 2026-11-07 (no gaps, about 120 → 130–135 FPS), MP rig siege passed, **merged into the fixes pack** (Unreleased). The 25.11.26 compbuild ships an all-zero `_data` range table; Sol's `!mk1212_lod_range` should still win by file name, in-game check open (BLOD-4). See `building_lods.md`. |
| Phases 1–3: unit LODs | **generated 2026-11-07 (ULOD-1):** the simplifier now handles weighted (skinned) vertices and double-sided cloth. 3,789 unit models get 4 LODs (6.31 M → 0.82 M triangles at the last LOD), standalone test pack `!!1212ad_mp_unit_lods.pack` (504 MB). SP battle check passed 2026-11-07; FPS on the dev PC unchanged (about 220, 2026-11-08), so the merge into Rebirth is on hold until a weaker PC shows a gain. See `unit_lods.md` |
| Track F: campaign-map forests | **researched 2026-11-07** (`campaign_forests.md`, FOR-1 to FOR-7): 123,029 vanilla tree instances, 12–80 triangles each; the cost is likely instance count or overdraw, not triangles. Next: an empty-tree-list test pack to measure the ceiling |

**Applies to the unit LODs too (phases 1–3):** the LOD count decides the switch distances. Sol's 4-LOD units switch at 40 / 80 / 160 m, so any unit we give LODs must use a count whose ranges fit its error limits.

## What we found (2026-11-07, read-only scan of `source-packs/`)

**How Sol's LODs work.** Example `man/shield/flandkite6.rigid_model_v2`:

| | LODs | index bytes per LOD | switch distance |
|---|---|---|---|
| 1212 (`1212models3.pack`) | 1 | 2568 | 100 |
| Sol (`!1212ad_performance_lods_2.pack`) | 4 | 2568 / 1404 / 708 / 312 (100 / 55 / 28 / 12 %) | 100 / 200 / 400 / 500 |

The mesh is RMV2 version 6. Sol keeps LOD0 unchanged and adds three decimated levels. We should copy this scheme (same ratios and distances) so our models look consistent next to theirs.

**What is left.** 25,360 unique `.rigid_model_v2` files across Models 1–9, Custom Cities and the Base pack. After removing the 14,700 that Sol's LOD packs override:

| state | models |
|---|---|
| real multi-LOD already | 5,304 |
| **1 LOD only** | **4,330** |
| **"fake" LODs** (all levels identical to LOD0) | **1,078** |
| weak LODs (last level > 60 % of LOD0) | 145 |

That leaves **5,408 targets** (+145 to review). They add up to about 46.8 M triangles at LOD0: median 946, p90 3,360, 395 models above 5k triangles, one at about 983k. By folder: `man` 3,727, battle `rigidmodels` (buildings) 289, `horse` 172, `terrain` 100, `ships` 40.

**`mk_` battle-map buildings (the 1212 team's request, 2026-11-07).** A 1212 dev asked for "the mk_xxx buildings on battlemaps to all display imposter models (LOD's) to help with performance". For Warscape buildings, the "imposter" is simply the **last, very low LOD inside the model file**. Vanilla Attila's `rigidmodels/buildings/western_*` (in `models.pack`/`models2.pack`) mostly have 3–5 LODs, for example `western_agora_church01_piece01_destruct01`: 3,796 / 2,972 / 2,371 / 378 triangles at 100 / 200 / 500 / 1000 m. Their last LOD keeps the same material types (mostly 68, also 63, 64, 86) but usually merges the mesh groups into one. 1212's buildings:

| | models | LODs |
|---|---|---|
| `rigidmodels/buildings/mk_*` (all in `Custom cities beta.pack`) | **133** in 116 folders | **all 1** |
| other 1212 buildings with 1 LOD (`roman_`, `western_`, `barbarian_`, `vik_`, …) | 84 | 1 |

The 133 `mk_` models add up to about 918k triangles at LOD0 (largest: `mk_gho_mosque_03` 31k, timbered 3-storey houses 23–28k, `mk_gho_westeu_church` 24k). 116 are `piece01_destruct01` (intact) and 17 are `destruct02` (damaged). Each folder also has a `*_tech.cs2.parsed` (collision/destruction): **we never touch it**, so the battle simulation sees the same buildings. These are static meshes with no bones, which makes them the easiest models to decimate. Sol's packs don't cover them: their `battlefield_buildings` / `GH_battlefield_buildings` tables are building settings, not models.

**Unit `imposter_model` is a different thing.** In a `.variantmeshdefinition`, `<VARIANT_MESH model="…" imposter_model="…">` names the mesh the engine uses for the unit's far-away "imposter" render. In 1212, an old script set `imposter_model` to *the same full-detail file* as `model` on small parts. Sol's `!1212ad_mp_fixes` removed more than 30,000 of those (6,936 definition files), calling it a **desync fix**. The `imposter_model` entries left (helmets, gambesons, …) still point at full-detail meshes.

## Deliverables

| pack | contents | needed in MP? |
|---|---|---|
| `!!1212ad_mp_building_lods.pack` (phase B, **first**) | LOD1–3 + far "imposter" LOD for the 133 `mk_` buildings (+ optionally the 84 other 1-LOD buildings) | yes, same version on every PC |
| `!!1212ad_mp_lods.pack` (phase 1–3) | our generated LOD1–3 for the 5,408 targets, at their original paths | yes, same version on every PC |
| `!!1212ad_mp_imposters.pack` (phase 4, gated) | cheap `*_imp.rigid_model_v2` meshes + edited `.variantmeshdefinition` files | yes, same version on every PC |
| `!!1212ad_mp_desync_fixes.pack` (Rebirth) | release build = scripts + the two packs above merged in | — |

- There is **no file overlap with Sol's packs**: targets are only paths Sol does not override. Our packs load next to Sol's in either order, and we never ship or override their `!mk1212_lod_range` table.
- **Imposters:** the 6,936 definition files Sol edited must keep Sol's removals. For those, the input is Sol's version, not 1212's, and that needs a word with Sol/the team before release (open question I3).

## Phases

### Phase 0: Tooling base (no game change)
1. **`tools/attila_rmv2.py`**: RMV2 v5/v6 reader and writer (header, LOD table, mesh groups, material blocks, vertex formats: default, weighted 2-bone, cinematic 4-bone). It must round-trip every 1212 model **byte-identically**, tested like `attila_esf.py`: on real files from `source-packs/` (or `MPFIX_1212_PACK`), skipped without them. Reference for the format: TheAssetEditor and RPFM sources (check licences; read, don't copy).
2. **`packtool.py build`**: allow `.rigid_model_v2` and `.variantmeshdefinition` in the generated trees, keeping `src/`'s current whitelist. Add a **merge** mode, e.g. `build src out.pack --with src-lods --with src-imposters`, where a duplicate path is an error. Tests in `tools/test_packtool.py`.
3. **`tools/scan_lods.py`**: the scan above, made repeatable. It writes `notes/performance/lod_targets.tsv` (path, pack, LOD count, triangles, class) so every 1212 update shows what changed.

### Phase B: `mk_` building LODs (team request; first real deliverable)
Smallest set, static meshes and an explicit ask, so it goes first and tests the whole pipeline before the 5,408 unit models.
- **B1 Targets:** the 133 `rigidmodels/buildings/mk_*` models from `Custom cities beta.pack`, listed by `scan_lods.py`. The 84 other 1-LOD buildings are optional (B6).
- **B2 Scheme:** match vanilla buildings, not Sol's unit scheme. Four levels: LOD0 unchanged, then about 60 % at 200 m, about 30 % at 500 m, and a **far "imposter" LOD of about 8–10 % at 1000 m** with its mesh groups merged per material where the materials match, as vanilla does. Calibrate the percentages against the vanilla `western_*` / `roman_*` buildings (scan their ratios first).
- **B3 Decimation:** the same `gen_lods.py`, building mode: no bone weights, but keep UVs, normals/tangents and decal/alpha groups (material types 86, 87, 95 etc.). Drop small detail groups (decals) from the far LOD only if vanilla does the same.
- **B4 Never generated or changed:** `*_tech.cs2.parsed`, `.meta_data`, textures, the `battlefield_buildings` tables. Only the `.rigid_model_v2` files change, at their original paths.
- **B5 Checks:** open them in RPFM / AssetEditor. In a custom siege battle on a 1212 map with `mk_` buildings (e.g. a Custom Cities settlement), check: no holes or pop-in at 200 / 500 / 1000 m, destruction (`destruct02`) still swaps in, FPS before and after from the same replay. Then an MP battle on the rig, then two PCs. Geometry differs per pack version, so every player needs the same pack.
- **B6 (optional):** the 84 other 1-LOD 1212 buildings, same scheme.
- **B7:** merge into the Rebirth build (`--with src-building-lods`) and deploy.

### Phase 1: Decimator
4. **`tools/gen_lods.py`**: for each target, keep LOD0 untouched and build LOD1/2/3 at 55/28/12 % of the indices, with distances 100/200/400/500. Rules:
   - Never collapse across material groups. Preserve UV seams and borders. **Bone indices and weights must stay valid** (only collapse to existing vertices, no interpolated weights).
   - Use the vertex format and material blocks of LOD0 for each level.
   - **Deterministic output:** sorted input, no randomness. Two runs must give byte-identical packs, because every MP player needs the identical file.
   - Library: `meshoptimizer` (MIT, `pip install meshoptimizer`), whose `simplify` collapses to existing vertices, in a venv under `tools/` (git-ignored). Fallback: our own quadric edge-collapse on numpy.
   - Output goes to `src-lods/` (git-ignored, generated, like `startpos.esf`). `build` refuses to run if it is missing or stale (a hash of `lod_targets.tsv` + the generator version).
5. **Tests** (`tools/test_gen_lods.py`): triangle budget per level, the bounding box stays within tolerance, no NaN, weights sum to 1, bone indices stay in range, LOD0 stays byte-identical, two runs are identical.
6. **Hard cases list:** the 983k-triangle model, ships, and buildings with alpha/decal materials. These get reviewed by hand or skipped with a reason in `lod_targets.tsv`.

### Phase 2: First pack and visual check (small batch)
7. Build `!!1212ad_mp_lods.pack` with **about 200 models** (shields, helmets, armour; the same kind Sol did) and check in RPFM / AssetEditor that they open.
8. Custom battle in game: no crashes, no missing or exploded meshes, no visible popping at 100–500 m. Fix and repeat.

### Phase 3: Full LOD pack, benchmark, MP check
9. Generate all 5,408. Expected size: 0.3–0.6 GB (Sol's 14.7k models are about 1.2 GB).
10. **Benchmark:** one fixed custom battle saved as a replay. Measure FPS (avg / 1 % low) for: 1212 + Sol, then + our pack. Record in `notes/performance/benchmarks.md`.
11. **MP:** a battle on the rig (2 instances, 1 PC), then two real PCs. LODs are render-only and should not affect the simulation, but battles are lockstep, so prove it.
12. Merge into the Rebirth build and deploy (changelog: "every MP player must update").

### Phase 4: Unit `imposter_model` meshes (gated; research first; not the building request)
13. **Research I1:** what the engine does with `imposter_model` (vanilla Attila `data.pack` definitions: how CA uses it, and with which meshes). **I2:** why the duplicate imposters caused a desync (ask Sol). Until I2 is answered, phase 4 does not ship.
14. If it is safe: the imposter mesh = a very low LOD (about 5 %) saved as `<name>_imp.rigid_model_v2`. Point `imposter_model` at it **only** on parts that already have one (never add imposters to small parts, which is exactly what Sol removed).
15. Its own pack. Test on the rig, then two PCs, before any merge. Benchmark again.

## Rules

- Never edit `source-packs/` or 1212's packs. Generated models and packs are never committed.
- Sol's files are inputs to read only. Our packs contain only files we generated.
- Every 1212 Models update: re-run `scan_lods.py` + `gen_lods.py` before release, as with `gen_mp_victory.py`.
- Every MP player needs the identical LOD/imposter pack version; a mismatch is a new desync risk.

## Open questions

- **I1** What does `imposter_model` actually do in Attila's renderer? **Count (2026-11-08, `.variantmeshdefinition` files with Sol's `!1212ad_mp_fixes` winning over 1212's packs):** 15,262 definition files; 217,516 `VARIANT_MESH` entries still have `imposter_model` equal to `model` (186,052 of them in files Sol already edited), 15,157 point at another mesh. Vanilla Attila's own packs do the same: 192,086 entries with `imposter_model` equal to `model`, 18,471 different, 297,047 without one. So `imposter_model` = `model` is CA's normal pattern (most likely "draw this part in the far unit render"), not a 1212 duplication error, and the remaining entries are not a bug to fix. What Sol removed (small parts) and why it desynced is still I2.
- **I2** What made Sol's duplicate imposters desync? (ask Sol)
- **I3** Can our imposter pack ship Sol-edited `.variantmeshdefinition` files, or must Sol/1212 fold the change in themselves?
- **I4** ~~Merge into one Rebirth pack or keep the LODs as a separate item?~~ **Decided 2026-11-07 (user): both.** Each LOD set stays buildable as its own pack, and goes into Rebirth once it passes in game (`unit_lods.md`, "Release").
- **I5** Can Sol share how their LODs were made (tool, settings), so ours match exactly?
- **I6** Does "mk_xxx buildings" mean only the 133 `rigidmodels/buildings/mk_*` models, or also the 84 other 1-LOD buildings on 1212 maps? Which battle maps does the team use to check them (benchmark map)?

## Track F: campaign-map forest panning (asked 2026-11-07)

"Reducing the performance decreases when panning past forests on the campaign map." First look (2026-11-07):

- 1212 does **not** ship campaign trees. The map's tree placement is vanilla's `campaign_maps/main_attila_map/display/trees/trees.campaign_tree_list` (`data.pack`, 1.85 MB). The tree models are vanilla's `rigidmodels/campaign/vegetation/*` (`models.pack`: clumps such as `dense/tree_clump_1`, `mediterranean_dense/*`, `spruce_dense/*`, 3–15 KB each, so a few hundred triangles). 1212 only overrides `campaign_maps/main_attila_map/map_data.esf`.
- So the cost is most likely the **number of tree instances** drawn (and streamed in while panning), not heavy meshes. RPFM's notes say tree vertices (format 6) blend between `position` and a second LOD position in the shader, so the clumps already have a built-in LOD.
- Next steps: **F1** decode `.campaign_tree_list` (instances, model per instance, any density/LOD fields) and count instances per region of the 1212 map. **F2** measure FPS while panning a fixed camera path over a dense forest (e.g. Germany/Poland). **F3** try fewer instances (thin the list), or cheaper clumps at a distance, and compare. A thinned list is a render-only change, but MP players should still all use the same packs.

**Order of work:** Phase 0 → Phase 1 (decimator) → **Phase B (buildings, release)** → Phases 2–3 (units) → Phase 4 (gated).
