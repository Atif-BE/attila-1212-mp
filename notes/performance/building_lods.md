# Building LODs for the `mk_` battle-map buildings (BLOD)

Asked by a 1212 dev (2026-11-07): "get the mk_xxx buildings on battlemaps to all display imposter models (LOD's) to help with performance". The plan this belongs to is `LOD_PLAN.md`, phase B. Scope for now: only the 133 `rigidmodels/buildings/mk_*` models (user, 2026-11-07).

## BLOD-1: every `mk_` building draws its full mesh at every distance

- **Status:** VERIFIED (2026-11-07, SP and 2 instances on 1 PC); merged into the fixes pack (Rebirth), Unreleased | Confidence: MEDIUM
- **Fix:** `tools/gen_building_lods.py` writes 128 of the 133 models to `src-building-lods/`, each with 5 LODs (LOD0 untouched). Since 2026-11-07 the fixes pack carries them (`packtool build src ... --with src-building-lods`; the build refuses to leave them out). The standalone `!!1212ad_mp_building_lods.pack` is for tests only. The 128 models add about 200 MB to the pack.
- **Proof:** `tools/test_attila_rmv2.py`: all 444 building models in `Custom cities beta.pack` read and write back byte for byte. `tools/test_rmv2_lod.py`: LOD0's geometry unchanged; closed shapes stay closed with their volume; uv seams and open borders stay whole in strict levels; planar texture mapping stays put; only free levels drop small pieces; a free level retries edges a strict level refused; no bowtie in free levels; a collapse that flips only uv set 2 is refused; a changed model always gets all 5 LODs, a level that saves nothing repeats the one before, and a model whose last level saves under 10 % is left alone; bad indices refused; output reproducible. `tools/test_gen_building_lods.py`: only `mk_` models that gain a level are written; LOD0 is 1212's own; output reproducible; a sample of 12 real `mk_` models gets valid levels (indices in range, no degenerate triangles, finite uvs, distances rising).
- **Confidence reason:** the format and geometry are tested, and how the game picks a LOD is now known from a game test (BLOD-2). Seen in game: no gaps up close, about 10 % more FPS. Still open: that visual LODs don't touch the battle simulation (collision and destruction come from each building's `*_tech.cs2.parsed`, which we don't ship). Raising it needs the in-game checks below.
- **In-game:** 2026-11-07, 1 PC (SP custom battles). First pack (variable LOD count): gaps between pieces up close on Krakau, none without the pack (BLOD-2). **5-LOD pack: no gaps up close on Krakau, nothing vanishing, zoomed out fine. FPS average about 120 without the pack, 130–135 with it (+8–12 %),** read from an overlay, not a fixed replay. **MP siege on the rig (2 instances, 1 PC), pack on both: everything worked, no desync.** Not yet seen on two PCs.

### How the game picks a LOD (BLOD-2, found in game 2026-11-07)

The game ignores the distance stored in each model's LOD table. It picks the level from the DB table `warscape_rigid_lod_range`, whose rows are keyed `<LOD count>_<LOD number>` (the value is where that LOD ends; 0 means no end). Sol Invictus' `!1212ad_performance_lods_1.pack` overrides vanilla's table (`!mk1212_lod_range`), and 1212 sessions run it:

| LODs in the model | vanilla (`data.pack`) | Sol's (1212) |
|---|---|---|
| 1 | always LOD0 | always LOD0 |
| 2 | 600 m | 600 m |
| 3 | 600 / 1200 m | 600 / 1200 m |
| 4 | 200 / 400 / 750 m | **40 / 80 / 160 m** |
| 5 | 200 / 400 / 750 / 1500 m | **50 / 100 / 200 / 400 m** |

How it was found: the first pack (levels made for 100 / 200 / 400 / 500 / 1000 m, with levels saving under 10 % left out, so most models had 4 LODs) showed gaps between pieces up close in the Krakau siege, and none without the pack. A diagnostic copy that lifted LOD *k* by 2*k* m showed the gappy buildings about 4 m up at deployment (LOD2) and jumping to about 8 m farther out. Under Sol's table, LOD2 of a 4-LOD model shows from 40–80 m, but it had been made for 400 m or more.

Since 2026-11-07 every changed model has exactly 5 LODs, and the levels are made for Sol's 5-LOD ranges (one pixel at 50 / 100 / 200 / 400 m). Sol's table drives his unit LODs, so we leave it alone. Under vanilla's table the same models switch later, which is safer still.

### What 1212 has (read from `source-packs/`)

- 133 `mk_` models in 116 folders, all in `Custom cities beta.pack`, all with **one LOD** (visibility distance 100). About 918k triangles at LOD0. 116 are `piece01_destruct01` (intact) and 17 are `destruct02` (damaged).
- They are uniform: RMV2 version 6, no skeleton, materials 68 (default, 407 groups) and 63 (tiled dirtmap, 124 groups), 32-byte static vertices, no extra indices, all flags 0, at most 47,837 vertices per group.
- The meshes are unwrapped face by face: 676k distinct positions carry 1.26M distinct position+uv records. 1,164 of `mk_gho_mosque_03`'s 16,040 positions have one record, 11,473 have three. Many parts are open panels: 11,447 of the timbered 3-storey house's 19,738 positions lie on an open border.

### What vanilla does (Attila `models.pack`, `models2.pack`, `models3.pack`)

Battle buildings mostly have 5 LODs at **100 / 200 / 400 / 500 / 1000 m** (179 of 349 multi-LOD `destruct01` models). Median triangle shares: **1 / 0.66 / 0.38 / 0.18 / 0.037**. The last LOD is the "imposter" the dev means: a very low mesh, mostly with the same group count and the same material types as LOD0.

### Method (`tools/rmv2_lod.py`)

Quadric edge collapse onto existing positions:

- A collapse moves every vertex record of a position to the neighbour's exact position bytes. Records are never merged across positions, so seams and the line where two material groups meet cannot open.
- Each record's uvs (both sets) come from the partner record across the collapsed edge. Where there is none (free levels only), they are extrapolated from the record's own triangles, and refused if those disagree.
- Normals and tangents are byte-copied. Bounds, shader parameters and material blocks are copied from LOD0's group.
- Refused: triangles that flip in space or in either uv set; collapses failing the link condition; in free levels, joining two border points across an interior edge (a bowtie). Edges shared by three or more triangles lock their ends.
- When the first free level starts, every live edge goes back on the queue, so edges the strict levels refused get another try.
- Every changed model gets all 5 LODs, because the LOD count decides the switch distances. A level that saved nothing repeats the one before. A model whose last level saves less than 10 % is left as 1212 made it.

The levels are in `gen_building_lods.BUILDING_LEVELS` (since 2026-11-07, after BLOD-2):

| level | shows (Sol's table) | min share | error limit | rules |
|---|---|---|---|---|
| LOD1 | 50–100 m | 0.66 | 0.04 m | strict: seams and open borders stay on their lines |
| LOD2 | 100–200 m | 0.38 | 0.08 m | strict |
| LOD3 | 200–400 m | 0.18 | 0.15 m | strict |
| LOD4 | 400 m and beyond | 0.037 | 0.30 m | free: seams/borders may move; pieces < 0.6 m dropped |

The distances stored in the models (200 / 400 / 500 / 1000) are vanilla building values and only informative.

Error limits are about one pixel at the distance where a level starts showing under Sol's table, assuming 1080p and a 45° field of view (0.00077 m per metre). The error is the root of the summed squared distances to the surfaces merged into a position, so it is never less than the largest single distance. Averaging (the RMS) was tried first and dropped: it let a 2 m box collapse into a wedge at the far level.

### Result (2026-11-07, after BLOD-2)

- **128 of 133** models change, each with 5 LODs. The 5 that don't change are 12-triangle boxes. Per model: `building_lods.tsv`.
- Triangles across all 133 models (unchanged ones counted at LOD0): 917,557 / 760,885 / 743,909 / 694,575 / **288,296**, so **100 / 83 / 81 / 76 / 31 %** for 0–50 / 50–100 / 100–200 / 200–400 / 400+ m.
- The near levels gain little: under Sol's table they show close up, and one pixel there leaves little room. Most of the gain is beyond 400 m. Raising LOD1–3's limits is the lever if the FPS gain is too small, but it brings back the risk of visible gaps.
- First run (superseded): levels for 100–1000 m and a variable LOD count gave 14 % at the last LOD, and visible gaps up close (BLOD-2).
- Review (2026-11-07, separate reviewer) found: free levels never retried edges refused by strict levels; a skipped level's distance was lost; possible bowties in free levels; uv set 2 flips unchecked; no index range check. All fixed before the first commit. A second review found the bowtie test vacuous and the uv set 2 check untested; both now have tests that fail without their fix (checked by removing each fix from a scratch copy).
- Vanilla's own buildings reach about 4 % at their last level.

### Test map

Map choice is from counting `mk_gho_*` references in each battle map's `building_list` and `.xml` (Custom Cities). The game lists a map by the `display_name` in its `map_info.xml`, not by its folder, and large and small versions share a name. Only 7 large maps have `<type>siege</type>`: Krakau, Prag, Wien, Frankfurt, Riga, Lubeck (`oslo large`) and Danzig (`roskilde large`). The rest, Nuremberg among them, have an empty type, and may not be offered as siege maps in custom battle (unconfirmed).

| use | folder | shown as | type | `mk_` models / references |
|---|---|---|---|---|
| visual coverage | `krakau large` | **Krakau** | siege | 56 / 1,375 |
| FPS benchmark | `prag large` | **Prag** | siege | 51 / 1,513 |
| (benchmark if selectable) | `nuremberg large` | Nuremberg | empty | 51 / 1,769 |
| other | `wien large` | Wien | siege | 47 / 1,228 |

### In-game checks (to raise confidence)

1. **Load:** both rig `used_mods.txt` files have `mod "!!1212ad_mp_building_lods.pack";` above `mod "Custom cities beta.pack";` (added 2026-11-07; the old lists are `used_mods.txt.bak`). For the without-pack FPS run, comment that line out in both. A custom battle siege on **Krakau** (folder `krakau large`) must load with no crash.
2. **Look:** on Krakau, zoom out slowly from a street to the whole city. Buildings must not vanish, get holes, or have textures slide. At the 200 / 400 / 500 / 1000 m switches there should be no obvious pop. Fire on a building: the damaged state (`destruct02`) still swaps in.
3. **FPS:** siege on **Prag** (folder `prag large`), the same army sizes, a saved replay played back twice (without our pack, then with it). Note average FPS and 1 % lows at a fixed camera, close and zoomed out.
4. **MP:** one siege on the rig (2 instances, 1 PC) with the pack on both instances. No desync expected (render only), but battles are lockstep, so it needs proving. Then two real PCs.
5. **Merge into Rebirth:** done 2026-11-07 after 1–4 (changelog Unreleased).
