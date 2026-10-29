#!/usr/bin/env python3
"""Minimal reader and writer for Total War: Attila PFH4 .pack files.

Usage:
  packtool.py list <pack> [prefix]
  packtool.py extract <pack> <out_dir> [prefix ...]
  packtool.py build <src_root> <out.pack>
Paths inside packs use backslashes; prefixes are matched case-insensitively with forward slashes.
`build` packs every .lua file under src_root (hidden files skipped) at its path relative to src_root,
as a PFH4 Mod pack (type 3, no flags, no dependencies, timestamp 0, index sorted), the same
layout RPFM writes for Attila mod packs.
"""
import struct, sys, os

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
PACKED_EXTENSIONS = (".lua",)  # only scripts ship; editor backups or notes under src/ never do

def build(src_root, out_path):
    files = []
    for dirpath, dirnames, filenames in os.walk(src_root):
        dirnames[:] = [d for d in dirnames if not d.startswith(".")]
        for fn in filenames:
            if fn.startswith(".") or not fn.lower().endswith(PACKED_EXTENSIONS):
                continue
            full = os.path.join(dirpath, fn)
            rel = os.path.relpath(full, src_root).replace(os.sep, "\\")
            files.append((rel, full))
    files.sort(key=lambda f: f[0].lower())
    index, blobs = bytearray(), []
    for rel, full in files:
        with open(full, "rb") as f:
            data = f.read()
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

if __name__ == "__main__":
    main()
