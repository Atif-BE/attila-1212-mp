#!/usr/bin/env python3
"""Minimal reader and writer for Total War: Attila PFH4 .pack files.

Usage:
  packtool.py list <pack> [prefix]
  packtool.py extract <pack> <out_dir> [prefix ...]
  packtool.py build <src_root> <out.pack>
  packtool.py totext <pack> <out_dir> [prefix ...]   DB tables and .loc files as editable .tsv text
Paths inside packs use backslashes; prefixes are matched case-insensitively with forward slashes.
`build` packs every .lua, .tsv and .esf file under src_root (hidden files skipped) at its path relative to src_root,
as a PFH4 Mod pack (type 3, no flags, no dependencies, timestamp 0, index sorted), the same
layout RPFM writes for Attila mod packs. DB tables and .loc files are kept as text and converted
(see attila_db.py): db/<table>/<name>.tsv -> db/<table>/<name>, text/db/<name>.loc.tsv -> text/db/<name>.loc.
"""
import struct, sys, os

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import attila_db

def read_index(path):
    with open(path, "rb") as f:
        magic = f.read(4)
        if magic != b"PFH4":
            raise ValueError(f"{path}: unsupported format {magic!r}")
        ptype, pf_count, pf_size, file_count, index_size, _ts = struct.unpack("<6I", f.read(24))
        flags = ptype & ~0xF
        if flags & 0x90:
            raise ValueError(f"{path}: encrypted packs are not supported")
        has_ts = bool(flags & 0x40)
        if flags & 0x100:
            raise ValueError(f"{path}: extended header not supported")
        f.seek(pf_size, 1)  # skip dependency pack names
        raw = f.read(index_size)
        data_start = 28 + pf_size + index_size
    entries, pos, offset = [], 0, data_start
    for _ in range(file_count):
        size = struct.unpack_from("<I", raw, pos)[0]; pos += 4
        if has_ts:
            pos += 4
        end = raw.index(b"\0", pos)
        name = raw[pos:end].decode("latin-1").replace("\\", "/"); pos = end + 1
        entries.append((name, offset, size))
        offset += size
    return entries

PACK_TYPE_MOD = 3
PACKED_EXTENSIONS = (".lua", ".tsv", ".esf")  # scripts, DB/loc text, the start position; editor backups or notes under src/ never do
GENERATED_STARTPOS = os.path.join("campaigns", "main_attila", "startpos.esf")  # VICT-1


def packed_file(rel, full):
    """(path in pack, bytes) for a source file; DB/loc text is converted to the game's binary format."""
    with open(full, "rb") as f:
        data = f.read()
    parts = rel.split("\\")
    if rel.lower().endswith(".loc.tsv") and parts[:2] == ["text", "db"]:
        return rel[:-len(".tsv")], attila_db.write_loc(attila_db.tsv_to_loc(data.decode("utf-8")))
    if rel.lower().endswith(".tsv"):
        if len(parts) != 3 or parts[0] != "db":
            raise ValueError(f"{rel}: .tsv files must be db/<table>/<name>.tsv or text/db/<name>.loc.tsv")
        table = attila_db.tsv_to_table(parts[1], data.decode("utf-8"))
        return rel[:-len(".tsv")], attila_db.write_table(parts[1], table)
    return rel, data

def build(src_root, out_path):
    files = []
    for dirpath, dirnames, filenames in os.walk(src_root):
        dirnames[:] = [d for d in dirnames if not d.startswith(".")]
        for fn in filenames:
            if fn.startswith(".") or not fn.lower().endswith(PACKED_EXTENSIONS):
                continue
            full = os.path.join(dirpath, fn)
            rel = os.path.relpath(full, src_root).replace(os.sep, "\\")
            files.append(packed_file(rel, full))
    files.sort(key=lambda f: f[0].lower())
    index, blobs = bytearray(), []
    for rel, data in files:
        index += struct.pack("<I", len(data)) + rel.encode("latin-1") + b"\0"
        blobs.append(data)
    os.makedirs(os.path.dirname(out_path) or ".", exist_ok=True)
    with open(out_path, "wb") as o:
        o.write(b"PFH4")
        o.write(struct.pack("<6I", PACK_TYPE_MOD, 0, 0, len(files), len(index), 0))
        o.write(index)
        for data in blobs:
            o.write(data)
    return len(files)

def match(name, prefixes):
    n = name.lower()
    return not prefixes or any(n.startswith(p.lower()) for p in prefixes)

def main():
    cmd, pack = sys.argv[1], sys.argv[2]
    if cmd == "build":
        src_root, out = sys.argv[2], sys.argv[3]
        if os.path.basename(os.path.normpath(src_root)) == "src" and not os.path.exists(os.path.join(src_root, GENERATED_STARTPOS)):
            sys.exit(f"{GENERATED_STARTPOS} is missing from {src_root}: run python tools/gen_mp_victory.py first")
        count = build(src_root, out)
        print(f"{out}: packed {count} files from {src_root}")
        return
    if cmd == "list":
        prefixes = sys.argv[3:]
        for name, _, size in read_index(pack):
            if match(name, prefixes):
                print(f"{size:>10}  {name}")
    elif cmd == "extract":
        out, prefixes = sys.argv[3], sys.argv[4:]
        count = 0
        with open(pack, "rb") as f:
            for name, offset, size in read_index(pack):
                if not match(name, prefixes):
                    continue
                dest = os.path.join(out, *name.split("/"))
                os.makedirs(os.path.dirname(dest), exist_ok=True)
                f.seek(offset)
                with open(dest, "wb") as o:
                    o.write(f.read(size))
                count += 1
        print(f"{pack}: extracted {count} files")
    elif cmd == "totext":
        out, prefixes = sys.argv[3], sys.argv[4:]
        count = 0
        with open(pack, "rb") as f:
            for name, offset, size in read_index(pack):
                if not match(name, prefixes):
                    continue
                f.seek(offset)
                data = f.read(size)
                parts = name.split("/")
                if name.lower().endswith(".loc"):
                    text = attila_db.loc_to_tsv(attila_db.read_loc(data))
                elif len(parts) == 3 and parts[0] == "db" and parts[1] in attila_db.SCHEMA:
                    text = attila_db.table_to_tsv(parts[1], attila_db.read_table(parts[1], data))
                else:
                    continue
                dest = os.path.join(out, *parts) + ".tsv"
                os.makedirs(os.path.dirname(dest), exist_ok=True)
                with open(dest, "w", encoding="utf-8", newline="\n") as o:
                    o.write(text)
                count += 1
        print(f"{pack}: wrote {count} text files")

if __name__ == "__main__":
    main()
