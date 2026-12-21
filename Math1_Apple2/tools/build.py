#!/usr/bin/env python3
"""Build Math1_Apple2.dsk, a DOS 3.3 disk with the Apple II port of Mathtest 1.
Needs only Python 3.

    python3 tools/build.py [--boot DOS33.dsk]

--boot copies DOS (tracks 0-2) from a DOS 3.3 disk image you supply, such
as the DOS 3.3 System Master, so the disk boots straight into HELLO.
Without it the disk holds files only: boot DOS 3.3 in drive 1 first.

The disk holds:
  HELLO     loader: loads MATHLIB, then runs MATHTEST at $6001
  MATHTEST  the game (mathtest.bas)
  MATHLIB   machine language and data at $0C00: HRCG, FILL, TONE, shapes, CHORUS
  HRCGTEST  character generator test (hrcgtest.bas)
"""

import argparse
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import applesoft  # noqa: E402
import asm6502  # noqa: E402
import dos33  # noqa: E402
import shapes  # noqa: E402

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CGA_FONT = os.path.join(HERE, "..", "MATH1", "SMCHARST.DAT")

LIB_START = 0x0C00
SHAPES_AT = 0x1300      # mathtest.bas: POKE 232,0: POKE 233,19
PROGRAM_AT = 0x6001     # above both hi-res pages; set by the loader
LIB_SOURCES = ["hrcg.s", "fill.s", "tone.s", "chorus.s"]


def convert_font(path):
    """Turn SMCHARST.DAT (GW-BASIC GET arrays for ASCII 33-127, CGA 2 bits per
    pixel) into 96 Apple glyphs for codes 32-127, 8 bytes each, bit 0 leftmost.
    The 8th pixel column is dropped: Apple hi-res bytes hold 7 pixels."""
    with open(path, "rb") as f:
        text = f.read().replace(b"\x1a", b"").decode("ascii")
    values = [int(v) for v in re.split(r"[\s,]+", text.strip())]
    if len(values) != 95 * 10:
        raise ValueError(f"expected 950 numbers in {path}, found {len(values)}")
    font = bytearray(8)  # code 32: space
    for glyph in range(95):
        width, height = values[glyph * 10:glyph * 10 + 2]
        if (width, height) != (16, 8):
            raise ValueError(f"glyph {glyph + 33} is not an 8x8 CGA image")
        for row in values[glyph * 10 + 2:glyph * 10 + 10]:
            raw = (row & 0xFFFF).to_bytes(2, "little")  # screen byte order
            pixels = [(b >> (6 - 2 * i)) & 3 for b in raw for i in range(4)]
            font.append(sum(1 << x for x in range(7) if pixels[x]))
    return bytes(font)


def make_shapes(font):
    """Shape 1: the "TEST" target, one letter above another (was GET ... T)."""
    test = shapes.bitmap_vectors(shapes.text_column(font, "TEST"), 7)
    return shapes.shape_table([shapes.pack(test)])


def build_library(build):
    """Assemble the routines and pack them, with the shapes, into one image
    starting at LIB_START. Returns (image, {segment: (start, end)})."""
    segments = []
    for source in LIB_SOURCES:
        origin, code, _ = asm6502.assemble(os.path.join(HERE, source))
        segments.append((source, origin, code))
    with open(os.path.join(build, "font.bin"), "rb") as f:
        font = f.read()
    segments.append(("shapes", SHAPES_AT, make_shapes(font)))

    segments.sort(key=lambda s: s[1])
    image = bytearray()
    spans = {}
    for name, origin, code in segments:
        offset = origin - LIB_START
        if offset < len(image):
            raise SystemExit(f"{name} at ${origin:04X} overlaps the segment before it")
        image += bytes(offset - len(image)) + code
        spans[name] = (origin, origin + len(code) - 1)
    return bytes(image), spans


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--boot", metavar="DOS33.dsk",
                        help="DOS 3.3 disk image to copy DOS from")
    parser.add_argument("-o", "--output", default=os.path.join(HERE, "Math1_Apple2.dsk"))
    args = parser.parse_args()

    build = os.path.join(HERE, "build")
    os.makedirs(build, exist_ok=True)
    with open(os.path.join(build, "font.bin"), "wb") as f:
        f.write(convert_font(CGA_FONT))

    library, spans = build_library(build)
    with open(os.path.join(build, "mathlib.bin"), "wb") as f:
        f.write(library)

    def basic(name, start=0x0801, strip_rems=False):
        with open(os.path.join(HERE, name)) as f:
            return applesoft.tokenize(f.read(), start, strip_rems)

    loader = basic("hello.bas")
    # Comments stay in mathtest.bas; the disk copy drops them for memory.
    game = basic("mathtest.bas", PROGRAM_AT, strip_rems=True)
    test = basic("hrcgtest.bas")

    boot = None
    if args.boot:
        with open(args.boot, "rb") as f:
            boot = f.read()[:3 * 16 * 256]
    disk = dos33.Disk(boot_tracks=boot)
    disk.add_applesoft("HELLO", loader)
    disk.add_applesoft("MATHTEST", game)
    disk.add_binary("MATHLIB", LIB_START, library)
    disk.add_applesoft("HRCGTEST", test)
    with open(args.output, "wb") as f:
        f.write(disk.build())

    for name, (start, end) in spans.items():
        print(f"  {name:8} ${start:04X}-${end:04X} ({end - start + 1} bytes)")
    end = PROGRAM_AT + len(game) - 1
    print(f"  MATHTEST ${PROGRAM_AT:04X}-${end:04X} ({len(game)} bytes);"
          f" {0x9600 - end - 1} bytes left below DOS for variables and strings")
    print(f"Wrote {os.path.relpath(args.output)} ({'bootable' if boot else 'files only'})")


if __name__ == "__main__":
    main()
