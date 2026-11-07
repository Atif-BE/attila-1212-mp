#!/usr/bin/env python3
"""Write a thinned copy of the main campaign map's tree list (Track F, notes/performance/campaign_forests.md).

Usage: python tools/gen_tree_thinning.py <out_root> [--default SHARE] [family=SHARE ...] [--data <game data folder>]

Reads vanilla's trees.campaign_tree_list from the game's data.pack (1212 doesn't override it) and writes it to
<out_root>/campaign_maps/main_attila_map/display/trees/, keeping about SHARE of each family's trees (1 = all).
Families are the folders under rigidmodels/campaign/vegetation, e.g. northern_grass, spruce_dense.
Then build it: python tools/packtool.py build <out_root> "build/<name>.pack"
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import attila_trees as trees  # noqa: E402

DEFAULT_DATA = r"D:\SteamLibrary\steamapps\common\Total War Attila\data"


def parse(argv):
    out, default, shares, data = None, 1.0, {}, DEFAULT_DATA
    args = list(argv)
    while args:
        a = args.pop(0)
        if a == "--default":
            default = float(args.pop(0))
        elif a == "--data":
            data = args.pop(0)
        elif "=" in a:
            fam, share = a.split("=", 1)
            shares[fam] = float(share)
        elif out is None:
            out = a
        else:
            raise SystemExit(f"unexpected argument {a!r}\n{__doc__}")
    if out is None:
        raise SystemExit(__doc__)
    return out, default, shares, data


def generate(data_pack, out_root, shares, default=1.0):
    src = trees.read(trees.vanilla_list(data_pack))
    known = {trees.family(m.path) for m in src.models}
    unknown = sorted(set(shares) - known)
    if unknown:
        raise SystemExit(f"unknown families {unknown}; known: {sorted(known)}")
    out = trees.thin(src, shares, default)
    dest = os.path.join(out_root, *trees.MAIN_MAP_LIST.split("/"))
    os.makedirs(os.path.dirname(dest), exist_ok=True)
    with open(dest, "wb") as f:
        f.write(trees.write(out))
    before = sum(len(m.instances) for m in src.models)
    after = sum(len(m.instances) for m in out.models)
    return before, after


def main():
    out, default, shares, data = parse(sys.argv[1:])
    before, after = generate(os.path.join(data, "data.pack"), out, shares, default)
    print(f"{out}: {after} of {before} campaign trees kept ({after / before:.1%})")


if __name__ == "__main__":
    main()
