"""Make Applesoft shape tables (for DRAW and XDRAW) from bitmaps."""

UP, RIGHT, DOWN, LEFT = 0, 1, 2, 3
PLOT = 4


def bitmap_vectors(rows, width):
    """Trace a bitmap (list of rows, bit x = pixel x) as shape vectors.
    The path snakes across each row in turn, plotting the lit pixels, so it
    never moves up (a vector of 0 can end a shape early). The shape's origin,
    where XDRAW ... AT puts it, is the top-left pixel."""
    vectors = []
    for y, row in enumerate(rows):
        xs = range(width) if y % 2 == 0 else range(width - 1, -1, -1)
        along = RIGHT if y % 2 == 0 else LEFT
        for i, x in enumerate(xs):
            lit = PLOT if (row >> x) & 1 else 0
            last_in_row = i == width - 1
            vectors.append(lit | (DOWN if last_in_row else along))
    # Drop trailing moves that plot nothing.
    while vectors and not vectors[-1] & PLOT:
        vectors.pop()
    return vectors


def pack(vectors):
    """Pack vectors two to a byte (fields A and B), ending with a 0 byte."""
    out = bytearray()
    for i in range(0, len(vectors), 2):
        a = vectors[i]
        b = vectors[i + 1] if i + 1 < len(vectors) else 0
        if a == 0 or (b == 0 and i + 1 < len(vectors)):
            raise ValueError("an unplotted move up cannot be packed here")
        out.append(a | b << 3)
    out.append(0)
    return bytes(out)


def shape_table(shapes):
    """Build a shape table from a list of packed shapes."""
    header = bytearray([len(shapes), 0])
    offset = 2 + 2 * len(shapes)
    body = bytearray()
    for data in shapes:
        header += (offset + len(body)).to_bytes(2, "little")
        body += data
    return bytes(header + body)


def text_column(font, text):
    """Bitmap rows for text stacked one character per 8 rows, from a font of
    8 bytes per character starting at code 32."""
    rows = []
    for ch in text:
        base = (ord(ch) - 32) * 8
        rows += list(font[base:base + 8])
    return rows
