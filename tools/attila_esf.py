"""Reader and writer for CA's CAAB .esf files (start positions).

Layout: 16-byte header (magic, 8 unknown bytes, offset of the tables), one root record, then the record-name table and
the UTF-16 and ASCII string tables. String values are u32 indexes into those tables.

Records are parsed one level at a time and an untouched record writes back its original bytes, so only the path to an
edit costs anything and everything else stays byte-identical. Sizes are relative, so an edit only changes the size
fields of its ancestors. CA pads some size fields with leading 0x80 bytes; each field keeps its width unless the new
value needs more.

COMPRESSED_DATA holds a second, complete ESF as LZMA1, with no end marker.
"""
import lzma
import struct

# Byte size of each fixed-size value, by tag. 0x12-0x15, 0x19 and 0x1d store their value in the tag itself.
VALUE_SIZES = {
    0x01: 1, 0x02: 1, 0x03: 2, 0x04: 4, 0x05: 8, 0x06: 1, 0x07: 2, 0x08: 4, 0x09: 8, 0x0a: 4, 0x0b: 8, 0x0c: 8, 0x0d: 12,
    0x0e: 4, 0x0f: 4, 0x10: 2, 0x12: 0, 0x13: 0, 0x14: 0, 0x15: 0, 0x16: 1, 0x17: 2, 0x18: 3, 0x19: 0, 0x1a: 1, 0x1b: 2,
    0x1c: 3, 0x1d: 0,
}
TAG_UTF16, TAG_ASCII, TAG_BYTES, TAG_ASCII_ARRAY = 0x0e, 0x0f, 0x46, 0x4f
UINT_TAGS = {0x06: "<B", 0x07: "<H", 0x08: "<I", 0x09: "<Q", 0x16: "<B", 0x17: "<H"}


def read_cauleb(data, p):
    value = 0
    while True:
        byte = data[p]
        p += 1
        value = (value << 7) | (byte & 0x7f)
        if not byte & 0x80:
            return value, p


def cauleb(value, width=1):
    out = [value & 0x7f]
    value >>= 7
    while value or len(out) < width:
        out.append(0x80 | (value & 0x7f))
        value >>= 7
    return bytes(reversed(out))


class Value:
    """A leaf: the raw bytes, tag included."""
    name = None

    def __init__(self, raw):
        self.raw = raw
        self.tag = raw[0]

    def to_bytes(self):
        return self.raw

    def payload(self):
        """The bytes of an array value."""
        return self.raw[read_cauleb(self.raw, 1)[1]:]


def string_value(index):
    return Value(bytes([TAG_ASCII]) + struct.pack("<I", index))


def uint_value(value):
    if value == 0:
        return Value(b"\x14")
    return Value(b"\x16" + struct.pack("<B", value) if value < 256 else b"\x17" + struct.pack("<H", value))


def array_value(tag, payload, width=1):
    return Value(bytes([tag]) + cauleb(len(payload), width) + payload)


def string_array(indexes):
    return array_value(TAG_ASCII_ARRAY, struct.pack(f"<{len(indexes)}I", *indexes))


class Entry:
    """One element of a block record."""

    def __init__(self, width, nodes):
        self.width = width
        self.nodes = nodes

    def to_bytes(self):
        body = b"".join(n.to_bytes() for n in self.nodes)
        return cauleb(len(body), self.width) + body


class Record:
    """A named record. A block record (entries()) repeats its contents; a plain one (nodes()) holds them once."""

    def __init__(self, names, data, start, root=False):
        self.names, self.data, self.start = names, data, start
        tag = data[start]
        self.is_block = bool(tag & 0x40)
        if root or tag & 0x20:
            name = struct.unpack_from("<H", data, start + 1)[0]
            p = start + 4
        else:
            name = ((tag & 1) << 8) | data[start + 1]
            p = start + 2
        self.name = names[name]
        self.head = data[start:p]
        size, q = read_cauleb(data, p)
        self.size_width = q - p
        self.count_width = 0
        self.count = 0
        if self.is_block:
            self.count, r = read_cauleb(data, q)
            self.count_width = r - q
            q = r
        self.body_start, self.end = q, q + size
        self.children = None

    def nodes(self):
        assert not self.is_block, self.name
        if self.children is None:
            self.children = parse_nodes(self.names, self.data, self.body_start, self.end)
        return self.children

    def entries(self):
        assert self.is_block, self.name
        if self.children is None:
            self.children = []
            p = self.body_start
            for _ in range(self.count):
                size, q = read_cauleb(self.data, p)
                self.children.append(Entry(q - p, parse_nodes(self.names, self.data, q, q + size)))
                p = q + size
            assert p == self.end, self.name
        return self.children

    def child(self, name):
        found = [n for n in self.nodes() if n.name == name]
        assert len(found) == 1, (name, len(found))
        return found[0]

    def to_bytes(self):
        if self.children is None:
            return self.data[self.start:self.end]
        body = b"".join(c.to_bytes() for c in self.children)
        count = cauleb(len(self.children), self.count_width) if self.is_block else b""
        return self.head + cauleb(len(body), self.size_width) + count + body


def parse_value(data, p):
    tag = data[p]
    if tag in VALUE_SIZES:
        end = p + 1 + VALUE_SIZES[tag]
    elif 0x40 <= tag < 0x60:
        size, q = read_cauleb(data, p + 1)
        end = q + size
    else:
        raise ValueError(f"unknown ESF value tag {tag:#x} at {p}")
    return Value(data[p:end]), end


def parse_nodes(names, data, p, end):
    nodes = []
    while p < end:
        if data[p] & 0x80:
            node = Record(names, data, p)
            p = node.end
        else:
            node, p = parse_value(data, p)
        nodes.append(node)
    assert p == end
    return nodes


def copy_record(names, record):
    return Record(names, record.to_bytes(), 0)


class Esf:
    def __init__(self, data):
        self.data = data
        assert data[:4] == b"\xca\xab\x00\x00", "not a CAAB file"
        tables = struct.unpack_from("<I", data, 12)[0]
        p = tables
        count = struct.unpack_from("<H", data, p)[0]
        p += 2
        self.names = []
        for _ in range(count):
            size = struct.unpack_from("<H", data, p)[0]
            self.names.append(data[p + 2:p + 2 + size].decode("ascii"))
            p += 2 + size
        count = struct.unpack_from("<I", data, p)[0]
        p += 4
        self.utf16 = {}
        for _ in range(count):
            size = struct.unpack_from("<H", data, p)[0] * 2
            self.utf16[struct.unpack_from("<I", data, p + 2 + size)[0]] = data[p + 2:p + 2 + size].decode("utf-16-le")
            p += 6 + size
        self.ascii_at = p
        count = struct.unpack_from("<I", data, p)[0]
        p += 4
        self.ascii = {}
        for _ in range(count):
            size = struct.unpack_from("<H", data, p)[0]
            self.ascii[struct.unpack_from("<I", data, p + 2 + size)[0]] = data[p + 2:p + 2 + size].decode("latin-1")
            p += 6 + size
        assert p == len(data), "bytes after the string tables"
        self.tables = tables
        self.ascii_count = count
        self.lookup = {}
        for index, text in self.ascii.items():
            self.lookup.setdefault(text, index)
        self.root = Record(self.names, data, 16, root=True)
        assert self.root.end == tables

    def ascii_index(self, text):
        """The index of a string, adding it to the table if it's new."""
        if text not in self.lookup:
            index = max(self.ascii, default=-1) + 1
            self.ascii[index] = text
            self.lookup[text] = index
        return self.lookup[text]

    def string(self, value):
        assert value.tag == TAG_ASCII, value.tag
        return self.ascii[struct.unpack("<I", value.raw[1:])[0]]

    def strings(self, value):
        payload = value.payload()
        return [self.ascii[i] for i in struct.unpack(f"<{len(payload) // 4}I", payload)]

    def uint(self, value):
        if value.tag == 0x14:
            return 0
        if value.tag == 0x15:
            return 1
        return struct.unpack(UINT_TAGS[value.tag], value.raw[1:])[0]

    def render(self, node):
        """A comparable view of a node: names and strings, never table indexes, which differ per file."""
        if isinstance(node, Record):
            if node.is_block:
                return (node.name, [[self.render(n) for n in e.nodes] for e in node.entries()])
            return (node.name, [self.render(n) for n in node.nodes()])
        if node.tag == TAG_ASCII:
            return self.string(node)
        if node.tag == TAG_UTF16:
            return self.utf16[struct.unpack("<I", node.raw[1:])[0]]
        if node.tag == TAG_ASCII_ARRAY:
            return self.strings(node)
        return node.raw

    def to_bytes(self):
        root = self.root.to_bytes()
        new = list(self.ascii.items())[self.ascii_count:]
        ascii_table = struct.pack("<I", len(self.ascii)) + self.data[self.ascii_at + 4:]
        for index, text in new:
            raw = text.encode("latin-1")
            ascii_table += struct.pack("<H", len(raw)) + raw + struct.pack("<I", index)
        return self.data[:12] + struct.pack("<I", 16 + len(root)) + root + self.data[self.tables:self.ascii_at] + ascii_table


def lzma_filters(props):
    pb, rest = props[0] // 45, props[0] % 45
    lp, lc = rest // 9, rest % 9
    return [{"id": lzma.FILTER_LZMA1, "lc": lc, "lp": lp, "pb": pb, "dict_size": struct.unpack("<I", props[1:])[0]}]


def ends_cleanly(stream, data, props):
    """True if a decoder told the size accepts the stream. These reject an end marker, or a stream cut too short."""
    decoder = lzma.LZMADecompressor(format=lzma.FORMAT_ALONE)
    try:
        return decoder.decompress(props + struct.pack("<Q", len(data)) + stream) == data and decoder.eof
    except lzma.LZMAError:
        return False


def range_coder_end(stream, data, props):
    """Replays an LZMA stream up to the end of data and returns (bytes read, code).

    `code` is how far the stream's value sits above the bottom of the range the data narrowed it to. Standard LZMA
    decoding, except that the output is known, so there is no window to keep and matches only advance the position.
    """
    filters = lzma_filters(props)[0]
    lc, lp, pb = filters["lc"], filters["lp"], filters["pb"]
    code = int.from_bytes(stream[1:5], "big")
    at, width = 5, 0xffffffff

    def bit(probs, i):
        nonlocal code, at, width
        if width < 0x1000000:
            width = (width << 8) & 0xffffffff
            code = ((code << 8) | stream[at]) & 0xffffffff
            at += 1
        p = probs[i]
        bound = (width >> 11) * p
        if code < bound:
            width = bound
            probs[i] = p + ((2048 - p) >> 5)
            return 0
        width -= bound
        code -= bound
        probs[i] = p - (p >> 5)
        return 1

    def tree(probs, base, bits):
        m = 1
        for _ in range(bits):
            m = (m << 1) | bit(probs, base + m)
        return m - (1 << bits)

    def reverse_tree(probs, base, bits):
        m, value = 1, 0
        for i in range(bits):
            b = bit(probs, base + m)
            m = (m << 1) | b
            value |= b << i
        return value

    def direct(count):
        nonlocal code, at, width
        value = 0
        for _ in range(count):
            if width < 0x1000000:
                width = (width << 8) & 0xffffffff
                code = ((code << 8) | stream[at]) & 0xffffffff
                at += 1
            width >>= 1
            if code >= width:
                code -= width
                value = (value << 1) | 1
            else:
                value <<= 1
        return value

    def new_length():
        return {"choice": [1024] * 2, "low": [1024] * (16 << 3), "mid": [1024] * (16 << 3), "high": [1024] * 256}

    def length(coder, pos_state):
        if not bit(coder["choice"], 0):
            return tree(coder["low"], pos_state << 3, 3)
        if not bit(coder["choice"], 1):
            return 8 + tree(coder["mid"], pos_state << 3, 3)
        return 16 + tree(coder["high"], 0, 8)

    is_match, is_rep0_long = [1024] * (12 << 4), [1024] * (12 << 4)
    is_rep, is_rep0, is_rep1, is_rep2 = [1024] * 12, [1024] * 12, [1024] * 12, [1024] * 12
    literals = [1024] * (0x300 << (lc + lp))
    match_length, rep_length = new_length(), new_length()
    slots = [[1024] * 64 for _ in range(4)]
    special, align = [1024] * 128, [1024] * 16
    state, rep0, rep1, rep2, rep3, pos = 0, 0, 0, 0, 0, 0
    pos_mask, lit_mask = (1 << pb) - 1, (1 << lp) - 1
    size = len(data)

    while pos < size:
        pos_state = pos & pos_mask
        if not bit(is_match, (state << 4) + pos_state):
            base = (((pos & lit_mask) << lc) + ((data[pos - 1] if pos else 0) >> (8 - lc))) * 0x300
            symbol = 1
            if state >= 7:
                match_byte = data[pos - rep0 - 1]
                while symbol < 0x100:
                    match_bit = (match_byte >> 7) & 1
                    match_byte = (match_byte << 1) & 0xff
                    b = bit(literals, base + ((1 + match_bit) << 8) + symbol)
                    symbol = (symbol << 1) | b
                    if match_bit != b:
                        break
            while symbol < 0x100:
                symbol = (symbol << 1) | bit(literals, base + symbol)
            state = 0 if state < 4 else state - 3 if state < 10 else state - 6
            pos += 1
            continue
        if bit(is_rep, state):
            if not bit(is_rep0, state):
                if not bit(is_rep0_long, (state << 4) + pos_state):
                    state = 9 if state < 7 else 11
                    pos += 1
                    continue
            else:
                if not bit(is_rep1, state):
                    rep0, rep1 = rep1, rep0
                elif not bit(is_rep2, state):
                    rep0, rep1, rep2 = rep2, rep0, rep1
                else:
                    rep0, rep1, rep2, rep3 = rep3, rep0, rep1, rep2
            pos += length(rep_length, pos_state) + 2
            state = 8 if state < 7 else 11
            continue
        rep3, rep2, rep1 = rep2, rep1, rep0
        run = length(match_length, pos_state)
        slot = tree(slots[min(run, 3)], 0, 6)
        if slot < 4:
            rep0 = slot
        else:
            bits = (slot >> 1) - 1
            rep0 = (2 | (slot & 1)) << bits
            if slot < 14:
                rep0 += reverse_tree(special, rep0 - slot, bits)
            else:
                rep0 += direct(bits - 4) << 4
                rep0 += reverse_tree(align, 0, 4)
        pos += run + 2
        state = 7 if state < 7 else 10
    if width < 0x1000000:
        code = ((code << 8) | stream[at]) & 0xffffffff
        at += 1
    return at, code


def drop_end_marker(stream, data, props):
    """Python's encoder always ends with an end marker. CA's streams have none, and some decoders call one corrupt.

    A range-coded stream is one number inside the range its symbols narrowed it to, and the marker only narrows it
    further. Ending at the very bottom of the range the data alone gives, in the bytes read so far, is the same data
    with no marker: the decoder's `code` is 0 where the data stops, which is how a marker-free stream ends.
    """
    at, code = range_coder_end(stream, data, props)
    value = int.from_bytes(stream[:at], "big") - code
    stream = value.to_bytes(at, "big")
    assert ends_cleanly(stream, data, props), "could not remove the LZMA end marker"
    return stream


def lzma_compress(data, props):
    return drop_end_marker(lzma.compress(data, format=lzma.FORMAT_RAW, filters=lzma_filters(props)), data, props)


def lzma_decompress(raw, props, size):
    """CA's streams stop where the data does, so the decoder needs the size. A stream with an end marker is only accepted without it."""
    header = struct.pack("<Q", size)
    for sized in (header, b"\xff" * 8):
        decoder = lzma.LZMADecompressor(format=lzma.FORMAT_ALONE)
        try:
            out = decoder.decompress(props + sized + raw)
            break
        except lzma.LZMAError:
            if sized != header:
                raise
    assert len(out) == size and decoder.eof, (len(out), size)
    return out


def compressed_inner(esf):
    """The ESF held in the root's COMPRESSED_DATA record."""
    array, info = esf.root.child("COMPRESSED_DATA").nodes()
    size, props = info.nodes()
    return lzma_decompress(array.payload(), props.payload(), esf.uint(size))


def set_compressed_inner(esf, inner):
    record = esf.root.child("COMPRESSED_DATA")
    array, info = record.nodes()
    size, props = info.nodes()
    width = read_cauleb(array.raw, 1)[1] - 1
    info.nodes()[0] = Value(b"\x08" + struct.pack("<I", len(inner)))
    record.nodes()[0] = array_value(TAG_BYTES, lzma_compress(inner, props.payload()), width)
