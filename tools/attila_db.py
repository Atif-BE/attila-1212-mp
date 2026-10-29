"""Total War: Attila DB tables and .loc files: binary <-> TSV text.

The fixes pack keeps its own DB rows (dilemmas and their choices/payloads) as TSV text in src/, and
packtool.py turns them into the game's binary format at build time. Only tables listed in
attila_db_schema.json (an extract of RPFM's MIT-licensed Attila schema) are supported.

Binary table: [FD FE FC FF, u16 n, GUID as n UTF-16 chars] [FC FD FE FF, u32 version] (only for
version > 0), u8 1, u32 row count, rows. Field encodings: Boolean u8; I32/I64/F32 little-endian;
StringU8 u16 byte length + UTF-8; StringU16 u16 char length + UTF-16LE; Optional* u8 flag + string.

Binary .loc: FF FE, "LOC" 00, u32 1, u32 count, then per entry key and text (StringU16) and u8 tooltip.

TSV table text:
  #guid<TAB>...           (omitted when the table has no GUID)
  #version<TAB>N
  <column names, tab separated; a repeated schema name gets a _2 suffix>
  <one row per line>
Cells: booleans are true/false; an absent optional string is \\N; in strings \\, tab, newline and CR
are written as \\\\, \\t, \\n, \\r.

TSV loc text: a "key<TAB>text<TAB>tooltip" header, then one entry per line, same escaping.

Reading TSV accepts a UTF-8 BOM and CRLF line ends; .gitattributes keeps *.tsv as LF in the repo.
"""
import json, os, struct

with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "attila_db_schema.json"), encoding="utf-8") as _f:
    SCHEMA = json.load(_f)["tables"]

GUID_MARKER = b"\xfd\xfe\xfc\xff"
VERSION_MARKER = b"\xfc\xfd\xfe\xff"
LOC_MAGIC = b"\xff\xfeLOC\x00"
NONE_CELL = "\\N"


def fields(table, version):
    versions = SCHEMA.get(table)
    if versions is None:
        raise ValueError(f"{table}: no schema (add it to attila_db_schema.json)")
    defs = versions.get(str(version))
    if defs is None:
        raise ValueError(f"{table}: no schema for version {version} (known: {', '.join(sorted(versions))})")
    return defs


def column_names(table, version):
    seen, names = {}, []
    for name, _ in fields(table, version):
        seen[name] = seen.get(name, 0) + 1
        names.append(name if seen[name] == 1 else f"{name}_{seen[name]}")
    return names


# ---------------------------------------------------------------- binary

class _Reader:
    def __init__(self, data):
        self.data, self.pos = data, 0

    def take(self, n):
        if self.pos + n > len(self.data):
            raise ValueError(f"truncated data at byte {self.pos}")
        out = self.data[self.pos:self.pos + n]
        self.pos += n
        return out

    def unpack(self, fmt):
        return struct.unpack(fmt, self.take(struct.calcsize(fmt)))[0]

    def string_u8(self):
        return self.take(self.unpack("<H")).decode("utf-8")

    def string_u16(self):
        return self.take(2 * self.unpack("<H")).decode("utf-16-le")


def _write_string_u8(s):
    raw = s.encode("utf-8")
    return struct.pack("<H", len(raw)) + raw


def _write_string_u16(s):
    raw = s.encode("utf-16-le")
    return struct.pack("<H", len(raw) // 2) + raw


def _read_field(r, ftype):
    if ftype == "Boolean":
        return r.unpack("<B") != 0
    if ftype == "I32":
        return r.unpack("<i")
    if ftype == "I64":
        return r.unpack("<q")
    if ftype == "F32":
        return r.unpack("<f")
    if ftype == "StringU8":
        return r.string_u8()
    if ftype == "StringU16":
        return r.string_u16()
    if ftype == "OptionalStringU8":
        return r.string_u8() if r.unpack("<B") else None
    if ftype == "OptionalStringU16":
        return r.string_u16() if r.unpack("<B") else None
    raise ValueError(f"unsupported field type {ftype}")


def _write_field(value, ftype):
    if ftype == "Boolean":
        return struct.pack("<B", 1 if value else 0)
    if ftype == "I32":
        return struct.pack("<i", value)
    if ftype == "I64":
        return struct.pack("<q", value)
    if ftype == "F32":
        return struct.pack("<f", value)
    if ftype == "StringU8":
        return _write_string_u8(value)
    if ftype == "StringU16":
        return _write_string_u16(value)
    if ftype in ("OptionalStringU8", "OptionalStringU16"):
        if value is None:
            return b"\x00"
        return b"\x01" + (_write_string_u8 if ftype == "OptionalStringU8" else _write_string_u16)(value)
    raise ValueError(f"unsupported field type {ftype}")


def read_table(table, data):
    r = _Reader(data)
    guid, version = None, 0
    if data[r.pos:r.pos + 4] == GUID_MARKER:
        r.take(4)
        guid = r.string_u16()
    if data[r.pos:r.pos + 4] == VERSION_MARKER:
        r.take(4)
        version = r.unpack("<I")
    if r.unpack("<B") != 1:
        raise ValueError(f"{table}: unexpected header byte")
    defs = fields(table, version)
    rows = [[_read_field(r, ftype) for _, ftype in defs] for _ in range(r.unpack("<I"))]
    if r.pos != len(data):
        raise ValueError(f"{table}: {len(data) - r.pos} trailing bytes (schema mismatch?)")
    return {"guid": guid, "version": version, "rows": rows}


def write_table(table, t):
    defs = fields(table, t["version"])
    out = bytearray()
    if t.get("guid") is not None:
        out += GUID_MARKER + _write_string_u16(t["guid"])
    if t["version"] > 0:
        out += VERSION_MARKER + struct.pack("<I", t["version"])
    out += b"\x01" + struct.pack("<I", len(t["rows"]))
    for i, row in enumerate(t["rows"]):
        if len(row) != len(defs):
            raise ValueError(f"{table}: row {i + 1} has {len(row)} values, schema has {len(defs)}")
        for value, (_, ftype) in zip(row, defs):
            out += _write_field(value, ftype)
    return bytes(out)


def read_loc(data):
    if data[:6] != LOC_MAGIC:
        raise ValueError("not a .loc file")
    r = _Reader(data)
    r.take(6)
    if r.unpack("<I") != 1:
        raise ValueError(".loc: unsupported version")
    entries = [(r.string_u16(), r.string_u16(), r.unpack("<B") != 0) for _ in range(r.unpack("<I"))]
    if r.pos != len(data):
        raise ValueError(".loc: trailing bytes")
    return entries


def write_loc(entries):
    out = bytearray(LOC_MAGIC + struct.pack("<II", 1, len(entries)))
    for key, text, tooltip in entries:
        out += _write_string_u16(key) + _write_string_u16(text) + struct.pack("<B", 1 if tooltip else 0)
    return bytes(out)


# ---------------------------------------------------------------- TSV text

def _escape(s):
    return s.replace("\\", "\\\\").replace("\t", "\\t").replace("\n", "\\n").replace("\r", "\\r")


def _unescape(s):
    out, i = [], 0
    while i < len(s):
        c = s[i]
        if c == "\\" and i + 1 < len(s):
            nxt = s[i + 1]
            out.append({"\\": "\\", "t": "\t", "n": "\n", "r": "\r"}.get(nxt, "\\" + nxt))
            i += 2
        else:
            out.append(c)
            i += 1
    return "".join(out)


def _cell(value, ftype):
    if ftype == "Boolean":
        return "true" if value else "false"
    if value is None:
        return NONE_CELL
    if ftype in ("I32", "I64", "F32"):
        return repr(value)
    return _escape(value)


def _parse_cell(cell, ftype, where):
    if ftype == "Boolean":
        if cell not in ("true", "false"):
            raise ValueError(f"{where}: expected true/false, got {cell!r}")
        return cell == "true"
    if cell == NONE_CELL:
        if not ftype.startswith("Optional"):
            raise ValueError(f"{where}: \\N is only allowed in optional columns")
        return None
    if ftype in ("I32", "I64"):
        return int(cell)
    if ftype == "F32":
        return float(cell)
    return _unescape(cell)


def table_to_tsv(table, t):
    defs = fields(table, t["version"])
    lines = []
    if t.get("guid") is not None:
        lines.append("#guid\t" + _escape(t["guid"]))
    lines.append(f"#version\t{t['version']}")
    lines.append("\t".join(column_names(table, t["version"])))
    for row in t["rows"]:
        lines.append("\t".join(_cell(v, ftype) for v, (_, ftype) in zip(row, defs)))
    return "\n".join(lines) + "\n"


def _lines(text, what):
    """Split TSV text into lines. Accepts a UTF-8 BOM and CRLF line ends (Git on Windows, Notepad);
    any other raw carriage return is an error, since real ones are always written escaped."""
    text = text.lstrip("﻿")
    lines = text.split("\n")
    if lines and lines[-1] == "":
        lines.pop()
    out = []
    for i, line in enumerate(lines):
        if line.endswith("\r"):
            line = line[:-1]
        if "\r" in line:
            raise ValueError(f"{what}: line {i + 1}: raw carriage return inside a line (write it as \\r)")
        out.append(line)
    return out


def tsv_to_table(table, text):
    lines = _lines(text, table)
    guid, version, n = None, None, 0
    while n < len(lines) and lines[n].startswith("#"):
        key, _, value = lines[n].partition("\t")
        if key == "#guid":
            guid = _unescape(value)
        elif key == "#version":
            version = int(value)
        else:
            raise ValueError(f"{table}: line {n + 1}: unknown header {key!r}")
        n += 1
    if version is None:
        raise ValueError(f"{table}: missing #version line")
    defs = fields(table, version)
    expected = column_names(table, version)
    if n >= len(lines) or lines[n].split("\t") != expected:
        raise ValueError(f"{table}: line {n + 1}: column header must be: {chr(9).join(expected)}")
    rows = []
    for i in range(n + 1, len(lines)):
        cells = lines[i].split("\t")
        if len(cells) != len(defs):
            raise ValueError(f"{table}: line {i + 1}: {len(cells)} cells, expected {len(defs)}")
        rows.append([_parse_cell(c, ftype, f"{table}: line {i + 1}") for c, (_, ftype) in zip(cells, defs)])
    return {"guid": guid, "version": version, "rows": rows}


LOC_HEADER = "key\ttext\ttooltip"


def loc_to_tsv(entries):
    lines = [LOC_HEADER]
    for key, text, tooltip in entries:
        lines.append("\t".join((_escape(key), _escape(text), "true" if tooltip else "false")))
    return "\n".join(lines) + "\n"


def tsv_to_loc(text):
    lines = _lines(text, ".loc text")
    if not lines or lines[0] != LOC_HEADER:
        raise ValueError(f".loc text: first line must be: {LOC_HEADER}")
    entries = []
    for i in range(1, len(lines)):
        cells = lines[i].split("\t")
        if len(cells) != 3 or cells[2] not in ("true", "false"):
            raise ValueError(f".loc text: line {i + 1}: expected key, text, true/false")
        entries.append((_unescape(cells[0]), _unescape(cells[1]), cells[2] == "true"))
    return entries
