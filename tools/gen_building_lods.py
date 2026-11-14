#!/usr/bin/env python3
"""Generate lower LODs for 1212's mk_ battle-map buildings.

Usage: python tools/gen_building_lods.py [path to "Custom cities beta.pack"]

Reads every rigidmodels/buildings/mk_*.rigid_model_v2 (all of them have one LOD), adds lower LODs with
rmv2_lod.make_lods and writes the models that gained a level to src-building-lods/ at their pack paths
(generated, git-ignored), replacing what was there. Models that gain nothing are left out, so 1212's file stays
in use. A summary goes to notes/performance/building_lods.tsv.

Then: python tools/packtool.py build src-building-lods "build/!!1212ad_mp_building_lods.pack"
"""
import os
import shutil
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import attila_rmv2 as rmv2  # noqa: E402
import packtool  # noqa: E402
import rmv2_lod  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DEFAULT_PACK = os.path.join(ROOT, "source-packs", "Custom cities beta.pack")
OUT_DIR = os.path.join(ROOT, "src-building-lods")
REPORT = os.path.join(ROOT, "notes", "performance", "building_lods.tsv")
PREFIX = "rigidmodels/buildings/mk_"

L = rmv2_lod.Level
# The game picks a LOD by the model's LOD count (warscape_rigid_lod_range), not by the distances stored in it.
# 1212 runs Sol Invictus' table, where 5 LODs switch at 50 / 100 / 200 / 400 m (vanilla: 200 / 400 / 750 / 1500),
# so every changed model gets exactly 5. Error limits are about one pixel where each level starts under Sol's
# table, for 1080p at a 45 degree field of view (0.00077 m per metre). 1212's meshes are unwrapped in islands of a
# few triangles, so LOD1-3 free their uv seams (BLOD-3); only the last level may move open borders and drop pieces.
# The stored distances are vanilla building values and only informative.
BUILDING_LEVELS = [
    L(200.0, 0.66, 0.04, False, True),
    L(400.0, 0.38, 0.08, False, True),
    L(500.0, 0.18, 0.15, False, True),
    L(1000.0, 0.037, 0.30, True),
]


def targets(pack):
    with open(pack, "rb") as f:
        for name, offset, size in packtool.read_index(pack):
            n = name.lower()
            if n.startswith(PREFIX) and n.endswith(".rigid_model_v2"):
                f.seek(offset)
                yield name, f.read(size)


def generate(pack, out_dir, levels=BUILDING_LEVELS):
    """Writes the new models under out_dir; returns report rows (path, triangles per level, distances)."""
    rows = []
    found = list(targets(pack))
    for name, data in sorted(found, key=lambda x: x[0].lower()):
        model = rmv2.read(data)
        if len(model.lods) != 1:
            rows.append((name, "skipped: already has %d LODs" % len(model.lods), ""))
            continue
        out = rmv2_lod.make_lods(model, levels)
        tris = [sum(len(g.indices) // 3 for g in lod.groups) for lod in out.lods]
        rows.append((name, " ".join(map(str, tris)), " ".join("%g" % lod.distance for lod in out.lods)))
        if len(out.lods) == 1:
            continue
        dest = os.path.join(out_dir, *name.split("/"))
        os.makedirs(os.path.dirname(dest), exist_ok=True)
        with open(dest, "wb") as o:
            o.write(rmv2.write(out))
    if not found:
        raise SystemExit(f"{pack}: no {PREFIX}* models found")
    return rows


def main():
    pack = sys.argv[1] if len(sys.argv) > 1 else DEFAULT_PACK
    if not os.path.exists(pack):
        sys.exit(f"{pack} not found")
    if os.path.isdir(OUT_DIR):
        shutil.rmtree(OUT_DIR)
    rows = generate(pack, OUT_DIR)
    os.makedirs(os.path.dirname(REPORT), exist_ok=True)
    with open(REPORT, "w", encoding="utf-8", newline="\n") as r:
        r.write("model\ttriangles per LOD\tdistances\n")
        for row in rows:
            r.write("\t".join(row) + "\n")
    written = sum(1 for _, tris, _ in rows if tris[:1].isdigit() and " " in tris)
    before = sum(int(t.split()[0]) for _, t, _ in rows if t[:1].isdigit())
    far = sum(int(t.split()[-1]) for _, t, _ in rows if t[:1].isdigit())
    print(f"{len(rows)} mk_ models, {written} with new LODs in {os.path.relpath(OUT_DIR, ROOT)}; "
          f"triangles {before} at LOD0, {far} at the last LOD ({far / before:.1%})")


if __name__ == "__main__":
    main()
