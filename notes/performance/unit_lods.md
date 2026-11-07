# Unit LODs for the 1212 models Sol's packs don't cover (ULOD)

Phases 1–3 of `LOD_PLAN.md`, started 2026-11-07 after the building LODs (user: "let's work on the Units"). Campaign-map forests are paused (`campaign_forests.md`).

## ULOD-1: about 3,800 unit models draw their full mesh at every distance

- **Status:** FIXED (generated, standalone test pack only; not in the fixes pack) | Confidence: MEDIUM
- **Fix:** `tools/gen_unit_lods.py` reads every `variantmeshes/**.rigid_model_v2` in 1212's model packs (Models 1–9, Custom Cities, Base) and gives 4 LODs to each model that has one LOD or only copies of LOD0, that no Sol pack overrides, and whose materials the simplifier knows. Output: 3,789 models in `src-unit-lods/` (491 MB), built as `!!1212ad_mp_unit_lods.pack` (504 MB). Triangles: 6.31 M at LOD0, 0.82 M at the last LOD (13.1 %). Per-model results: `unit_lods.tsv`.
- **Proof:** `tools/test_rmv2_lod.py`: WeightedTest (a skinned sphere stays closed in any pose, every record keeps an original position with its own skin, its own normal and tangents; strict levels keep the joint ring; planar uv mapping stays put; reproducible; mixed layouts refused), SkinTest (coincident records with different skins stay separate nodes and keep their skin; strict levels never queue a collapse between different skins), DoubleSidedTest (a double-sided sheet is left alone without pairing and reduces with it; every front face keeps its back face; both sides keep their area and uv mapping), TwinPairingTest (only opposite winding pairs). `tools/test_gen_unit_lods.py`: target selection (Sol overrides, conflicting copies, fake LODs, real LODs, unsupported materials, non-unit paths), 4 LODs with LOD0 unchanged, reproducible, a sample of real models from `1212models2.pack` gets valid levels. The three tests added after review were each shown to fail with their fix removed (scratch copies).
- **Confidence reason:** geometry and format are tested, and an SP battle showed the far levels look right on moving soldiers. Not yet measured (FPS) or run in MP.
- **In-game:** SP custom battle, 2026-11-07 (user): Aragon vs Makuria, 20 units each of different types, zoomed in and out: everything looked right (no holes, stretched cloth, missing gear or flicker). FPS, main install, 2026-11-08 (user): overlays did not work in the Sandboxie rig, so measured on the main install. Small battle about 290 FPS without the pack; 4 full armies about 220 FPS without and about the same with it. No gain on the dev PC (a fast GPU at 220+ FPS is not limited by unit triangles); a gain, if any, would be on weaker GPUs, not yet measured.

### What 1212's unit models are (read from `source-packs/`, 2026-11-07)

- 10,281 `variantmeshes` models that Sol doesn't override. 6,181 already have real LODs. The targets are mostly material 65 (weighted, 28-byte vertices: armour, helmets, cloth, horse gear) and material 68 (static 32-byte: shields, banners, weapons).
- **Weighted vertex (material 65, stride 28):** position 4 × f16 (w = 0), bone indices 2 × u8, weight u8 (the second weight is 255 minus it), a pad byte (always 0), normal 4 × u8, uv 2 × f16, tangent 4 × u8, bitangent 4 × u8. Checked on sampled helmets, caparisons and armour: weights and pad as described, normals unit length.
- **Double-sided cloth:** surcoats, kaftans and similar draw both sides with a back triangle on the same positions in opposite winding, with records of their own (normal flipped). Every edge is then used by 4 triangles, which the simplifier treats as non-manifold and locks (a surcoat went only from 7,703 to 5,368 triangles). `double_sided=True` pairs each back face with its front face, simplifies the front surface and makes the back follow every collapse with its own uvs: the surcoat now goes to 886.
- **Left out:** 128 models with other materials (79/82/70/72 etc., terrain-like 97, cinematic 65 with 32-byte vertices), 83 models that two 1212 packs carry with different contents (which copy the game loads is not certain), about 20 that don't read (version 5, broken files), and terrain tiles (`terrain/tiles/battle/**`, about 37 M triangles: not units, not touched).

### Method

The building simplifier (`rmv2_lod.py`, see `building_lods.md`) with a vertex layout per material:

- A node is a position plus, for weighted vertices, its bone indices and weight. A moved record takes all of those from its target, so records that were together stay together when the model animates.
- Strict levels only collapse between nodes with the same skin; the last (free) level may collapse across bones.
- Levels (`gen_unit_lods.UNIT_LEVELS`): Sol's 4-LOD table switches at 40 / 80 / 160 m, so the error limits are about one pixel there (0.031 / 0.062 / 0.123 m); shares are Sol's 55 / 28 / 12 %. Stored distances 100 / 200 / 400 / 500 (Sol's).
- Output paths are lower case: the game matches paths in any case (Sol's packs mix cases and still override 1212's), while Windows merges folder names that differ only in case.

### Known limits

- Where two pieces meet at the same positions with different skins (rare: 10 positions in 2 of 822 sampled weighted models, e.g. `man/armour/lightarmor5`), each side is a border and may slide on its own, so a tiny gap could open at the far level. Not fixed (review, 2026-11-07).
- The last level drops separate pieces smaller than about 0.25 m (two pixels at 160 m).

### In-game checks (to raise confidence)

1. **Passed 2026-11-07.** Custom battle with lots of 1212 infantry and cavalry, pack enabled: up close nothing changes; zoom out past 40, 80 and 160 m and look for holes, stretched cloth, missing shields or helmets, flickering back faces.
2. FPS with and without the pack, same battle and camera. **Done 2026-11-08: no difference on the dev PC** (about 220 FPS, 4 full armies). Open: a weaker PC.
3. MP battle on the rig, then two PCs.
4. Then merge into the fixes pack (decided below).

### Release (decided by the user, 2026-11-07)

Both: the unit LODs stay buildable as their own pack (`!!1212ad_mp_unit_lods.pack`), and once the in-game checks pass they also go into the fixes pack (Rebirth), as the building LODs did. The fixes pack then grows by about 500 MB, to about 700 MB. Until then the fixes pack is built without them. The merge: build with `--with src-building-lods --with src-unit-lods`, make the build require `src-unit-lods` as it requires `src-building-lods`, add a changelog line (every MP player must update), and update the load-order note (the pack overrides 1212's Models packs, so it must load above them too). The standalone pack must not be loaded next to a fixes pack that already carries the models.
