# Campaign-map forests (Track F)

Asked by the 1212 team (2026-11-07): "Reducing the performance decreases when panning past forests on the campaign map." The plan this belongs to is `LOD_PLAN.md`, Track F. This note covers step **F1** (what the forests are and what they cost, read-only) and a first look at **F3** (levers). Nothing has been changed or built yet, and nothing has been measured in game (F2).

The analysis scripts are throwaway and were not added to the repo (`tlib.py` decodes the tree list; `dist.py`, `regions2.py`, `dense.py`, `slottrees.py`, `mdl.py`, `lodcount.py`). Sources: the game's `data.pack`, `models.pack`, `terrain.pack` and `empire.retail.dll` (Steam install), and `source-packs/`.

## FOR-1: where the forests come from (confirmed)

- **One file places every tree:** `campaign_maps/main_attila_map/display/trees/trees.campaign_tree_list` in vanilla `data.pack` (1,848,866 bytes). `empire.retail.dll` loads it by the pattern `%s/display/Trees/trees.campaign_tree_list`.
- **1212 does not override it, and neither does Sol.** None of the 14 packs in `source-packs/` (1212's 12 and Sol's three `!1212ad_*`) has a `.campaign_tree_list` or anything under `rigidmodels/campaign/vegetation/`. In the game's `data/` folder only `data.pack` has the main map's list. The Dawnless Days packs installed there have their own list, but only for `rom_third_age_map`.
- **The models are vanilla:** 43 `rigidmodels/campaign/vegetation/*/*.rigid_model_v2` in `models.pack`, 39 of them used by the list. Their textures are in `rigidmodels/campaign/vegetation/textures/`, with season variants (`_au`, `_sp`, `_wi`, `_sn`, `_br`).
- **What 1212 does change on the campaign map:**
  - `1212compbuild_v2.pack`: `map_data.esf`, `main_attila_map.png` and `terrain/campaigns/main_attila_map/lf_sea_colour.dds`.
  - `1-1212scripts.pack`: the map's lighting, `environment_collection.xml`, two snow masks, and `prop_marker.markers` (8 KB smaller than vanilla's, 256 strings instead of 268). The props are rocks, cliffs, birds and resource models, no vegetation.
  - 1212 does not touch the terrain itself: `lf_height_map.*`, `terrain.tile_list` and the campaign tiles stay vanilla's (`terrain.pack`, `tiles.pack`).

### Does the vanilla list fit 1212's map? Yes, apart from one small effect

I compared vanilla's and 1212's `map_data.esf` with `tools/attila_esf.py`:

- Both have the same map bounds (0, 0) to (678.5, 556.144) and the same 224 region records with identical bounding boxes. The theatre and hex-map data have identical contents; only the width of one size field differs.
- The only difference that matters is in the 186 land regions' `SETTLEMENT_INFO`. 1212 adds building slots: 797 vanilla slots become 1,792. In 223 of the 224 regions, vanilla's slots come first and are unchanged.
- Since the heightmap is vanilla's too, the trees sit on the same terrain they were placed on.
- **The small effect:** CA cleared trees around vanilla's slots, but not around 1212's extra slots. 3.4 % of vanilla slots have a tree within 1 map unit, against 9.0 % of 1212's added slots; within 2 units it is 18 % against 34 %. So a few of 1212's extra settlement buildings may stand in tree clumps. This is a looks issue only. Confidence LOW: the conversion from logical slot position to map units (about x × 0.668, y × 0.772) is my fit to the region bounds, not a known constant.

## FOR-2: the `.campaign_tree_list` format (decoded; record count × size matches the file exactly)

All values are little-endian.

| part | layout | main map |
|---|---|---|
| header | u32 version; f32 min x; f32 min z; f32 max x; f32 max z; u32 model count | 3; 0; 0; 678.5; 556.144; 39 |
| per model | u16 path length; ASCII path (e.g. `RigidModels/campaign/vegetation/light\tree_clump_light_02.rigid_model_v2`); u32 instance count; then the instances | |
| per instance (15 bytes) | f32 x; f32 y (height); f32 z; u8 a; u8 b; u8 c | |

Checks:
- Parsing ends at byte 1,848,866, the file's exact size.
- The same parser reads the other two vanilla maps' lists (`bel_attila_map`: 139,349 instances; `cha_attila_map`: 164,655) to their exact ends.
- x and z match `map_data.esf`'s coordinates: x is east, z is north, and the header bounds are the map bounds. Palms lie at z 12–231 (south), spruce at z 284–555 (north).
- Heights run from -0.5 to 4.9.
- No two instances share a position. The median distance to the nearest instance is 0.60 units (p10 0.47, p90 0.75), the same for every family. That is about one hex of the logical grid, so the placement is roughly one clump per hex.

The three bytes are not identified (working assumptions):
- **c** is always 15 (0x0F), in all three maps. It may be a 4-bit mask, for example of seasons.
- **b** takes the values 0–5, evenly spread in every model. It may be a rotation in 60° steps or a variant seed.
- **a** is 0 or 1. It is mostly 1 only for the `light/` clumps (5,582 of 5,713), and 1 on 5,133 instances in `bel_attila_map` and 16 in `cha_attila_map`.
- There is **no per-instance scale, density or LOD field**. The models are about ±2–3 units across, while instances are 0.6 apart, so the engine must scale them somewhere (most likely by a global factor, or through byte c). Not verified.

## FOR-3: instances, models and triangles (confirmed)

**123,029 instances**, 39 models in 10 families. Triangles are per instance. "LOD1" and "last" are the triangles if every instance used that LOD.

| family | instances | LODs | triangles at LOD0 | total LOD0 | total LOD1 | total last LOD |
|---|---|---|---|---|---|---|
| `northern_grass` | 30,581 | 1 | 64–80 (mean 72.0) | 2,202,432 | – | – |
| `spruce_dense` | 20,391 | 1 | 34–36 | 720,894 | – | – |
| `light_spruce_deciduous_mix` | 19,869 | 1 | 12–28 | 428,190 | – | – |
| `mediterranean_medium` | 13,018 | 3 | 56–76 | 878,314 | 656,880 | 143,088 |
| `mediterranean_dense` | 12,162 | 3 | 64–76 | 875,698 | 706,274 | 164,648 |
| `medium` | 10,216 | 3 | 56–76 | 688,284 | 491,494 | 115,062 |
| `dense` | 7,554 | 3 | 64–76 | 544,362 | 442,416 | 98,144 |
| `light` | 5,713 | 3 | 20–70 | 231,584 | 145,614 | 37,252 |
| `palm_light` | 1,942 | 1 | 24–54 | 84,984 | – | – |
| `desert_acacia_dense` | 1,583 | 1 | 24–54 | 61,800 | – | – |
| **all** | **123,029** | | mean 54.6 | **6,716,542** | 5,940,978 | 4,056,494 |

The models themselves:
- RMV2 version 6, one mesh group each, no skeleton.
- Material **94** (`campaign_vegetation`, drawn by `RigidCampaignVegetation.hlsl`) with **vertex format 12** (16 bytes per vertex).
- **Not** tree materials 74/75 or vertex format 6, so the "second LOD position" blend from RPFM's notes does not apply to these models.
- The 3-LOD models store the distances 100 / 200 / 400. Their LOD1 has 50–87 % of LOD0's triangles, LOD2 10–22 %.
- The most common families in Poland, the Baltic and Russia (spruce, the spruce mix, northern grass) have **one LOD only**. They make up 70,841 instances, 58 % of the total.
- The files are 3–15 KB because each material block takes 2,168 bytes (texture paths), not because the meshes are large.

`tools/attila_rmv2.py` reads all 43 models and writes them back byte for byte. One caveat for any future edit: `Group.position()` scales xyz by w. In format 12, w runs 0.01–1.0 and is not a scale (the group bounds match the unscaled xyz), so a format-12 position must be read without it. RPFM 5.3.3 calls format 12 `Uk12` and reads it, for v6, as two raw half-float vec4s.

## FOR-4: where the forests are

These are coarse 50 × 50-unit cells, north at the top. Columns are x from 0 (Ireland and Iberia in the west) to 650 (the Caspian in the east).

```
 z \ x   0    50   100   150   200   250   300   350   400   450   500   550   600   650
 550     0     0     8    92    22    94   112     0     0     0     0     0     0     0
 500    42   632     7  1328  2638   771  1466     0     0   214   282     0     0     0
 450   936  1189   157  1293  1645  1782  2753  2334  2217  2387  2345  1613     0     0
 400   675  1229  1516  2815  2993  3189  2865  2228  2034  1739  1784  2082    53     0
 350     0  1173  3172  2870  3066  2855  2538  2036  1341  1806  1412   706   193     0
 300   225   782  2461  1772  1413  2165  1928   282   518  2349   576   820   149     0
 250  1466  2380   966   401   634  1043   851  1801  1749  2272  1125   475   613    70
 200   295  1434   412   375   373   195   157   987   868  1395  1315  1269  1315    59
 150   335   390    39   252    80    57    65   112   116   287   382    46   111    31
 100     0     0     0     0     8    21    60   388    41     0   106   281   116     0
  50     0     0     0     0     0     0     0   284   156    37    53     0     0     0
   0    25   129   146     0     0     0     0   144   190    77     0     0     0     0
```

**Density in 10 × 10-unit cells:** 1,864 cells have trees. The median cell has 57 instances (about 3,200 LOD0 triangles), p90 has 139 (7,800 triangles), and the maximum is 195 (13,250 triangles). The 185 cells with 140 or more instances hold 29,472 instances (24 %). Most of them lie in Ryazan (11), Terra Incognita (10), Lodose (8), Vilnius, Chernigov and Bilyar (7 each), Krakow (6), and Orléans, Lyon, Prague, Poznan, Esztergom and Halych (5 each). Their instances are mostly `spruce_dense` (7,276), `light_spruce_deciduous_mix` (6,367), `medium` (4,576), `dense` (3,744) and `northern_grass` (3,107).

**Instances per region.** Each instance is counted in the smallest land-region bounding box that contains it. This is approximate, because bounding boxes overlap and `att_reg_terra_incognita`'s box is huge. Names are 1212's (`text/db/regions.loc`).

| region | key | instances | LOD0 triangles | main families |
|---|---|---|---|---|
| Terra Incognita | `att_reg_terra_incognita` | 6,182 | 269,936 | spruce_dense, spruce mix |
| Ryazan | `att_reg_hyperborea_moramar` | 3,820 | 159,970 | spruce mix, northern_grass |
| Bilyar | `att_reg_scythia_bolghar` | 3,786 | 175,662 | spruce_dense, northern_grass |
| Kursk | `att_reg_hyperborea_sylis` | 3,156 | 163,030 | northern_grass, spruce mix |
| Chernigov | `att_reg_hyperborea_kariskos` | 3,086 | 123,636 | spruce mix, northern_grass |
| Gardinas | `att_reg_germano_sarmatia_oium` | 2,480 | 101,294 | spruce mix, northern_grass |
| Riga | `att_reg_germano_sarmatia_duna` | 2,314 | 87,734 | spruce_dense, spruce mix |
| Lodose | `att_reg_scandza_hrefnesholt` | 2,221 | 80,036 | spruce_dense, spruce mix |
| Krakow | `att_reg_transcarpathia_belz` | 2,221 | 81,048 | spruce mix, spruce_dense |
| Vilnius | `att_reg_germano_sarmatia_palteskja` | 2,161 | 67,318 | spruce mix, spruce_dense |
| Esztergom | `att_reg_hercynia_nitrahwa` | 2,103 | 126,184 | dense, medium |
| Kiev | `att_reg_transcarpathia_arheimar` | 1,861 | 70,216 | spruce mix, spruce_dense |
| Dublin | `att_reg_caledonia_et_hibernia_eblana` | 1,748 | 117,267 | dense, medium |
| Wittenberg | `att_reg_germania_aregelia` | 1,486 | 88,123 | medium, dense |
| Brandenburg / Prague / Lyon / Stralsund / Rouen / Orléans | | 1,100–1,320 each | 70–78k each | medium, dense |

So the forests are thickest exactly where 1212 players pan most: Poland and Lithuania, Rus', Volga Bulgaria and Scandinavia. Germany and Bohemia come next, then northern France. Iberia and the Mediterranean are lighter, except Lisbon, which has the cell with the most triangles (13,250).

## FOR-5: what the triangles add up to on screen (estimate)

- **Every instance at LOD0** is 6.7 M triangles over the whole map. Within one view, a p90 10 × 10 cell is about 7,800 triangles.
- **A dense view:** say the camera shows about 30 such cells. That count is my illustration, not a measurement (F2 should measure how many map units the default camera shows). Then forest geometry is about 4,200 instances and about 235k triangles. That is very little for current GPUs (this PC has an RX 6800 XT at 3440 × 1440).
- **Working assumption: the cost is not triangles.** Things that do scale with forests:
  - **Instance count.** The engine has a "campaign vegetation instances sort" pass and a `rigid_min_number_instances_for_async_tbb` setting, so visible instances are sorted and submitted on the CPU every frame. Panning changes the visible set every frame.
  - **Fill and overdraw.** The vegetation pixel shaders sample a diffuse and a dissolve map and alpha-test overlapping leaf cards. There are `zprefill`, `gbuffer` and `shadow` variants (`fxc/dx11_sm_*_rigidcampaignvegetation.hlsl_*`), so each visible clump is drawn in up to three passes.
- Which of the two limits FPS is unknown. F2 can tell them apart: if FPS over forests improves at a lower resolution, fill is the limit; if not, the CPU is.

## FOR-6: what controls campaign vegetation

- **No DB table places or scales campaign trees.**
  - `trees`, `warscape_trees` and `small_vegetation_climates_jct` are three-row battle SpeedTree leftovers.
  - `campaign_settlement_display_building_trees` points at `TestData\...\tree.rigid_model_v2`.
  - `warscape_rigid` / `warscape_rigid_lod` have one legacy row, `RigidModels/Vegetation/CampaignTrees/trees.rigid_model`, which is not one of the clump paths the list uses.
- **`warscape_rigid_lod_range`:**
  - The clumps have 1 or 3 LODs. Rows `3_1` / `3_2` are 600 / 1200 in vanilla's table, in 1212's copy (`1212compbuild_v2.pack`, byte-identical to vanilla's) and in Sol's `!mk1212_lod_range` (Sol only changes the 4- and 5-LOD rows).
  - **The 3-LOD rows cannot be changed for trees alone.** About 5,200 `variantmeshes/_variantmodels/man` model files in the vanilla and 1212 packs have 3 LODs (a path in two packs is counted twice), plus elephant, horse, ship and building models. The 1-LOD models have no row to change.
  - The map is only 678 units wide, so if the campaign used these rows in map units, trees would never leave LOD0.
- **The engine has its own campaign tree LOD settings** (strings in `empire.retail.dll`, next to `rigid_sort` and `rigid_tree_lod_scalar` in `RigidNode_v2.cpp`):
  - `campaign_tree_lod0_distance` … `campaign_tree_lod4_distance` and `campaign_tree_always_draw_last_lod`.
  - The same set for `campaign_grass_*`.
  - Also `tree_lod_scaler` and `tree_lodding_method`, and the display switch `CAMPAIGN_DISPLAY_TREES_ENABLED`.
  - Working assumption: campaign clumps pick their LOD from these settings, not from `warscape_rigid_lod_range`. Whether they can be set outside a dev build (from `preferences.script.txt`, or through TWASE) is unknown.
- **Player settings** in `preferences.script.txt` (this PC: `%APPDATA%\The Creative Assembly\Attila\scripts\`):
  - `gfx_tree_quality` (0–3, here 1), `gfx_grass_quality` (here 1) and `gfx_shadow_quality` (here 0).
  - Whether tree or grass quality affects the *campaign* map is unknown. The file has no campaign-specific vegetation setting.

## FOR-7: levers, ranked

Anything shipped in a pack goes to every MP player at the same version (project rule). The tree list is very likely display only: movement uses `pathfinding.ppd` and terrain types, so a mismatch would most likely not desync. That is not verified, and the rule stands anyway.

| # | lever | effort | visual risk | same file for all MP players? | how to test |
|---|---|---|---|---|---|
| 0 | **Measure first.** A test-only pack whose tree list has the header and 0 models. This is the upper bound of what any tree lever can gain. | tiny (24-byte file; `packtool` must accept `.campaign_tree_list`) | none (test only) | test only, never shipped | F2 camera path over Krakow / Vilnius / Ryazan, FPS with and without; repeat at a lower resolution to separate CPU from fill |
| 1 | **Settings advice:** `gfx_tree_quality`, `gfx_grass_quality`, `gfx_shadow_quality` | none | per player, their choice | no (local settings) | same F2 path at 0 and 3 for each; record whether campaign trees change at all |
| 2 | **Thin the tree list.** Drop instances by a fixed hash of position (deterministic, so the same file is built on every PC). Options: (a) every second `northern_grass`: −15,290 instances, −1.1 M LOD0 triangles; (b) cap the 185 cells with 140 or more instances at about 100 per cell; (c) thin `att_reg_terra_incognita` and the map edges harder. Clumps overlap, so 30–50 % thinning in dense cells may hardly show. | small: the format is fully known; a writer, a byte-for-byte round-trip test and the `packtool` extension | low–medium (sparser forests; must stay away from cleared settlement areas) | yes, in the fixes pack | a round-trip test on the vanilla file; F2 FPS against lever 0's bound; screenshots of the same views |
| 3 | **Campaign tree LOD settings** (`campaign_tree_lod*_distance`, `campaign_tree_always_draw_last_lod`): switch earlier to the 10–22 % LOD2 | unknown: first find out whether they can be set | low | depends how (a preference is per player; a TWASE call would be in the fixes pack) | try a line in `preferences.script.txt` and see whether it survives a game exit (`write_preferences_at_exit` is on) and changes the look; otherwise look in Ghidra for where they are read |
| 4 | **Cheaper clumps:** give the 1-LOD families (spruce, spruce mix, grass) a lower LOD, or trim LOD0 | medium: the decimator needs format-12 positions (FOR-3 caveat); unclear which LOD the campaign picks | low–medium | yes | only if lever 0 shows the cost follows triangles, which FOR-5 makes unlikely |
| 5 | Changing `warscape_rigid_lod_range` rows | – | – | – | **rejected**: the 3-LOD rows are shared with about 5,200 unit models, and campaign trees probably don't use the table at all (FOR-6) |

## Open questions

- **F2 baseline:** how much FPS do forests cost while panning, and is the limit the CPU (instance count) or fill?
- Which LOD do campaign clumps draw, and from what settings? Can `campaign_tree_*` be set in retail?
- Does `gfx_tree_quality` / `gfx_grass_quality` affect campaign vegetation?
- What are instance bytes a, b and c, and where does the engine scale the clumps?
- Does the tree list affect anything besides drawing (e.g. the "burning trees" audio `AUDIO_CAMPAIGN_TREE_BURNING_*`, ambush or battle-map choice)? It is assumed to be display only.
- Do 1212's extra settlement slots really have clumps under them (FOR-1)? Check in game at a few settlements.

## Recommended next step

Run F2 with lever 0. Make a test-only pack with an empty `trees.campaign_tree_list` (header only), then on one PC fly a fixed campaign camera path over Krakow, Vilnius and Ryazan with and without it, at native and at a lower resolution. That gives the most any tree change can win, and whether the limit is CPU or fill. If the gain is worth it, build lever 2 (deterministic thinning, starting with `northern_grass` and the densest cells) and measure it against that bound.

## FOR-8: no-trees test (lever 0), set up 2026-11-07

- **Test pack:** `!!1212ad_mp_forest_test.pack`, test-only and never for players. It holds one file: vanilla's `trees.campaign_tree_list` with its header and all 39 model paths, but 0 instances each (3,431 bytes instead of 1.85 MB). It was built by a throwaway script from `data.pack`; the script is not in the repo, because the format is in FOR-2 and lever 3 will need a real tool.
- **Rig:** copied to both `data` folders and listed in both `used_mods.txt` files, above `mod "1-1212scripts.pack";`. To measure without it, take that line out of `used_mods.txt` (or ask Claude). Remove it from both after the test.
- **Test:** one PC, an SP campaign, the same campaign camera route over Kraków, Vilnius and Ryazan, with and without the pack. Native resolution, and then a lower one if possible, to tell a CPU limit from overdraw.
- **Result, without trees (2026-11-07, 1 PC, 1280×720, quality settings maxed):** over Vilnius and Ryazan 150+ FPS; over **Kraków it drops to about 80 FPS even with no trees at all**. So the Kraków drop is not the forests. (Played as Kiev, so Kraków was a foreign city, possibly under fog of war.) 1212 ships only 23 small campaign models (Custom Cities walls and gatehouses, 50–1,292 triangles, all 1 LOD), so it isn't heavy 1212 campaign models either. Candidates still open: what stands near Kraków in the starting position (armies, agents, settlement building models), the terrain there (the Carpathians, the Vistula), or a 1212 campaign effect. The run with trees comes next.
- **Result, with trees (2026-11-07, same setup):** about **100 FPS average** on the same route, against 150+ without trees over Vilnius and Ryazan. The forests cost about a third of the frame rate there. Kraków's own drop (about 80 FPS without trees) is a separate cost, still unexplained.

## FOR-9: thinning (lever 3), first variants

*The thinning tools named here (`attila_trees.py`, `gen_tree_thinning.py`, their tests, and `.campaign_tree_list` support in `packtool.py`) were removed on 2026-12-24, because thinning was dropped as a lever. The code is in git history at `aac080b`.*

- **Tools:** `tools/attila_trees.py` reads and writes `.campaign_tree_list` (vanilla's main-map list round-trips byte for byte; tests in `tools/test_attila_trees.py`) and thins it per family. Whether an instance stays depends only on a SHA-1 of its own position bytes, so the output is the same on every PC and every run, and a lower share keeps a subset of a higher one. `tools/gen_tree_thinning.py <out_root> [--default S] [family=S ...]` writes the thinned list at its pack path. `packtool build` now packs `.campaign_tree_list` files.
- **Test variants** (built into the test-only `!!1212ad_mp_forest_test.pack`, swapped between runs on the rig):

| variant | command | trees kept | FPS (route as FOR-8) |
|---|---|---|---|
| half | `--default 0.5` | 61,653 (50.1 %) | **about 105** (all trees: about 100; none: 150+). Forests looked horrible. |
| no grass | `northern_grass=0` | 92,448 (75.1 %) | not yet run |

**Reading (2026-11-07):** halving the trees bought about 5 FPS of the roughly 50 the forests cost. So the cost hardly follows the number of trees. Working assumption: it is per batch, not per tree. Each map chunk with any trees may draw every model it holds as its own batch, so halving the density leaves almost every batch in place. Thinning by share is dropped as a lever: it looks bad and gains little. The no-grass variant was not run.

Rig settings for these runs (both instances' `preferences.script.txt`): 1280×720, `gfx_alpha_blend 0` (alpha test), `gfx_shadow_quality 0`, `gfx_tree_quality 1`, `gfx_grass_quality 1`.

## FOR-10: one model per family (test)

To test the batch assumption, every tree keeps its place, but each family draws with one of its models instead of up to four. That is 10 models in use instead of 39, and all 123,029 trees stay. Built by a throwaway script on `attila_trees` into the test-only `!!1212ad_mp_forest_test.pack`. If FPS rises clearly, the cost is per model per chunk, and fewer variants (or merged clumps) is the lever. If not, the next suspects are the tree quality setting and the vegetation shader itself.

| variant | models in use | trees | FPS (route as FOR-8) |
|---|---|---|---|
| one model per family | 10 | 123,029 | **about 81**: lower than with all 39 models (about 100) |

**Reading (2026-11-07):** fewer models made it slower, not faster, so the batch-per-model assumption is wrong too, at least in that simple form. Three single runs (100, 105, 81) with no fixed path also leave open how much of the spread is run-to-run noise. Next: (1) the same route twice with vanilla trees, to see how much runs differ; (2) the in-game tree quality setting at 0 (`gfx_tree_quality`, now 1), with no test pack. No more tree-list variants until those two are known.
