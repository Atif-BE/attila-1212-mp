# Building LODs for the `mk_` battle-map buildings (BLOD)

Asked by a 1212 dev (2026-11-07): "get the mk_xxx buildings on battlemaps to all display imposter models (LOD's) to help with performance". The plan this belongs to is `LOD_PLAN.md`, phase B. Scope for now: only the 133 `rigidmodels/buildings/mk_*` models (user, 2026-11-07).

## BLOD-1: every `mk_` building draws its full mesh at every distance

- **Status:** GENERATED (2026-11-07), not yet seen in game | Confidence: MEDIUM
- **Fix:** `tools/gen_building_lods.py` writes 128 of the 133 models to `src-building-lods/`, with lower LODs added and LOD0 untouched. The pack is `!!1212ad_mp_building_lods.pack`, built on its own for now and not yet merged into Rebirth.
- **Proof:** `tools/test_attila_rmv2.py`: all 444 building models in `Custom cities beta.pack` read and write back byte for byte. `tools/test_rmv2_lod.py`: LOD0's geometry unchanged; closed shapes stay closed with their volume; uv seams and open borders stay whole in strict levels; planar texture mapping stays put; only free levels drop small pieces; a free level retries edges a strict level refused; no bowtie in free levels; a collapse that flips only uv set 2 is refused; a skipped level's distance passes to the level before; bad indices refused; output reproducible. `tools/test_gen_building_lods.py`: only `mk_` models that gain a level are written; LOD0 is 1212's own; output reproducible; a sample of 12 real `mk_` models gets valid levels (indices in range, no degenerate triangles, finite uvs, distances rising).
- **Confidence reason:** the format and geometry are tested, but two engine behaviours are working assumptions until seen in game. (1) A model's last LOD stays visible beyond its distance (vanilla buildings and Sol's units rely on it too). (2) Visual LODs don't touch the battle simulation, because collision and destruction come from each building's `*_tech.cs2.parsed`, which we don't ship. Raising it needs the in-game checks below.
- **In-game:** not yet tested.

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
- A level that saves less than 10 % on the one before is left out, and the level before takes over its distance. Each level therefore only shows from the distance its error limit was set for: if LOD1 is skipped, LOD0 stays until 200 m.

The levels are in `gen_building_lods.BUILDING_LEVELS`:

| level | distance | min share | error limit | rules |
|---|---|---|---|---|
| LOD1 | 200 | 0.66 | 0.08 m | strict: seams and open borders stay on their lines |
| LOD2 | 400 | 0.38 | 0.15 m | strict |
| LOD3 | 500 | 0.18 | 0.30 m | free: seams/borders may move; pieces < 0.6 m dropped |
| LOD4 | 1000 | 0.037 | 0.77 m | free; pieces < 1.54 m dropped |

Error limits are about one pixel (two for the last level) at the distance where a level starts showing, assuming 1080p and a 45° field of view (0.00077 m per metre). The error is the root of the summed squared distances to the surfaces merged into a position, so it is never less than the largest single distance. Averaging (the RMS) was tried first and dropped: it let a 2 m box collapse into a wedge at the far level.

### Result (2026-11-07)

- **128 of 133** models gain levels; the 5 that don't are 12-triangle boxes. 917,557 triangles at LOD0, **128,825 at the last LOD (14.0 %)**. Per model: `building_lods.tsv`.
- LOD0 still shows to 100 m on 78 models, to 200 m on 23 and to 400 m on 32 (their strict levels saved too little, e.g. `mk_gho_mosque_03`: 31,387 triangles to 400 m, then 13,036 to 500 m, then 8,961).
- Runtime about 60 s for all 133 (pure Python, no dependencies). The pack is 123 MB with 128 files.
- In free levels, borders may move, so open-edge length can change slightly (first run: `mk_gho_tower_round_slender_*_destruct02` 9.2 m to 19.2 m at the last LOD, `mk_gho_rus_tower_02` 115.8 m to 126.5 m). Look for pinholes on those at 500 m and beyond.
- Review (2026-11-07, separate reviewer) found: free levels never retried edges refused by strict levels; a skipped level's distance was lost (55 models showed a 400–500 m level from 100 m); possible bowties in free levels; uv set 2 flips unchecked; no index range check. All fixed before the first commit. A second review found the bowtie test vacuous and the uv set 2 check untested; both now have tests that fail without their fix (checked by removing each fix from a scratch copy).
- Vanilla reaches about 4 % at its last level. We stop at 14 % because of the error limits. Loosening them is the first lever if the FPS gain is too small, once the look is approved.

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
5. **Merge into Rebirth** only after 1–4: `python tools/packtool.py build src "build/!!1212ad_mp_desync_fixes.pack" --with src-building-lods`, plus a changelog line that every MP player must update.
