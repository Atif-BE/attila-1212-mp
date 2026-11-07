#!/usr/bin/env python3
"""Generate lower LODs for 1212's unit models (soldiers, horses and their gear) that Sol Invictus' packs don't cover.

Usage: python tools/gen_unit_lods.py [source packs folder]

Reads every variantmeshes/**.rigid_model_v2 in 1212's model packs (Models 1-9, Custom Cities, Base). A model is a
target when it has one LOD, or only copies of LOD0 ("fake" LODs), its materials have a layout rmv2_lod knows, and
no Sol pack overrides it. Models that two 1212 packs carry with different contents are left out, since it is not
certain which copy the game loads. Each target gets 4 LODs built from LOD0 (back faces follow their front faces)
and is written to src-unit-lods/ at its pack path in lower case (the game matches paths in any case; on Windows
mixed-case folder names would merge), generated and git-ignored, replacing what was there. A summary
goes to notes/performance/unit_lods.tsv.

Then: python tools/packtool.py build src-unit-lods "build/!!1212ad_mp_unit_lods.pack"
"""
import hashlib
import os
import shutil
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import attila_rmv2 as rmv2  # noqa: E402
import packtool  # noqa: E402
import rmv2_lod  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DEFAULT_SOURCE = os.path.join(ROOT, "source-packs")
OUT_DIR = os.path.join(ROOT, "src-unit-lods")
REPORT = os.path.join(ROOT, "notes", "performance", "unit_lods.tsv")
PREFIX = "variantmeshes/"
PACKS_1212 = (["1212models1_v2.pack"] + [f"1212models{i}.pack" for i in range(2, 10)]
              + ["Custom cities beta.pack", "1212compbuild_v2.pack"])
SOL_PACKS = ["!1212ad_mp_fixes.pack", "!1212ad_performance_lods_1.pack", "!1212ad_performance_lods_2.pack"]

L = rmv2_lod.Level
# Sol's warscape_rigid_lod_range switches 4 LODs at 40 / 80 / 160 m. Error limits are about one pixel there
# (1080p, 45 degree field of view: 0.00077 m per metre); shares are Sol's 55 / 28 / 12 %. Only the last level may
# move seams and open borders. The stored distances are Sol's unit values and only informative.
UNIT_LEVELS = [
    L(200.0, 0.55, 0.031, False),
    L(400.0, 0.28, 0.062, False),
    L(500.0, 0.12, 0.123, True),
]


def _models(pack):
    with open(pack, "rb") as f:
        for name, offset, size in packtool.read_index(pack):
            n = name.lower()
            if n.startswith(PREFIX) and n.endswith(".rigid_model_v2"):
                f.seek(offset)
                yield name, f.read(size)


def targets(packs, sol_packs):
    """[(name, data)] of the 1212 models no Sol pack overrides, plus [(name, reason)] of those left out."""
    sol = {name.lower() for p in sol_packs for name, _, _ in packtool.read_index(p)}
    found = {}
    for pack in packs:
        for name, data in _models(pack):
            found.setdefault(name.lower(), (name, {}))[1].setdefault(hashlib.sha1(data).digest(), data)
    keep, left_out = [], []
    for key in sorted(found):
        name, copies = found[key]
        if key in sol:
            continue
        if len(copies) > 1:
            left_out.append((name, "skipped: different copies in two 1212 packs", ""))
            continue
        keep.append((name, next(iter(copies.values()))))
    return keep, left_out


def base_model(data):
    """The model cut to LOD0 when its other LODs are copies of LOD0, else a reason it is not a target."""
    try:
        model = rmv2.read(data)
    except (ValueError, struct.error) as e:
        return f"skipped: {e}"
    if not model.lods or not model.lods[0].groups:
        return "skipped: no geometry"
    lod0 = [g.to_bytes() for g in model.lods[0].groups]
    if any([g.to_bytes() for g in lod.groups] != lod0 for lod in model.lods[1:]):
        return f"skipped: already has {len(model.lods)} LODs"
    model.lods = model.lods[:1]
    return model


def generate(packs, sol_packs, out_dir, levels=UNIT_LEVELS):
    """Writes the new models under out_dir; returns report rows (path, triangles per LOD or a reason, distances)."""
    found, rows = targets(packs, sol_packs)
    if not found and not rows:
        raise SystemExit(f"no {PREFIX}* models found in {', '.join(packs)}")
    for name, data in found:
        model = base_model(data)
        if isinstance(model, str):
            rows.append((name, model, ""))
            continue
        try:
            out = rmv2_lod.make_lods(model, levels, double_sided=True)
        except ValueError as e:
            rows.append((name, f"skipped: {e}", ""))
            continue
        tris = [sum(len(g.indices) // 3 for g in lod.groups) for lod in out.lods]
        rows.append((name, " ".join(map(str, tris)), " ".join("%g" % lod.distance for lod in out.lods)))
        if out is model:
            continue
        dest = os.path.join(out_dir, *name.lower().split("/"))
        os.makedirs(os.path.dirname(dest), exist_ok=True)
        with open(dest, "wb") as o:
            o.write(rmv2.write(out))
    return sorted(rows, key=lambda r: r[0].lower())


def main():
    source = sys.argv[1] if len(sys.argv) > 1 else DEFAULT_SOURCE
    packs = [os.path.join(source, p) for p in PACKS_1212]
    sols = [os.path.join(source, p) for p in SOL_PACKS]
    missing = [p for p in packs + sols if not os.path.exists(p)]
    if missing:
        sys.exit("not found: " + ", ".join(missing))
    if os.path.isdir(OUT_DIR):
        shutil.rmtree(OUT_DIR)
    rows = generate(packs, sols, OUT_DIR)
    os.makedirs(os.path.dirname(REPORT), exist_ok=True)
    with open(REPORT, "w", encoding="utf-8", newline="\n") as r:
        r.write("model\ttriangles per LOD\tdistances\n")
        for row in rows:
            r.write("\t".join(row) + "\n")
    done = [t for _, t, _ in rows if t[:1].isdigit() and " " in t]
    before = sum(int(t.split()[0]) for t in done)
    far = sum(int(t.split()[-1]) for t in done)
    print(f"{len(rows)} unit models looked at, {len(done)} with new LODs in {os.path.relpath(OUT_DIR, ROOT)}; "
          f"triangles {before} at LOD0, {far} at the last LOD ({far / max(before, 1):.1%})")


if __name__ == "__main__":
    main()
