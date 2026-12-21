#!/usr/bin/env python3
"""Build Math1_C64.d64, a 1541 disk with the C64 port of Mathtest 1.
Needs only Python 3.

    python3 tools/build.py

The disk holds:
  CHARTEST  character set test (chartest.bas); first, so autostart runs it
  MATHLIB   machine language and data at $9000-$A7FF, with charset A at $A000

The 6502 assembler is the Apple II port's: ../Math1_Apple2/tools/asm6502.py.
"""

import argparse
import os
import re
import sys

TOOLS = os.path.dirname(os.path.abspath(__file__))
HERE = os.path.dirname(TOOLS)
sys.path.insert(0, TOOLS)
sys.path.insert(1, os.path.join(HERE, "..", "Math1_Apple2", "tools"))
import asm6502  # noqa: E402
import cbmbasic  # noqa: E402
import d64  # noqa: E402

CGA_FONT = os.path.join(HERE, "..", "MATH1", "SMCHARST.DAT")

LIB_START = 0x9000      # MATHLIB: code and data, CPU-only RAM in bank 2
CHARSET_A = 0xA000      # charset A, in RAM under BASIC ROM
LIB_END = 0xA800        # MATHLIB ends with charset A
BASIC_START = 0x0801
BASIC_TOP = 0x8000      # MEMTOP, set by each program: POKE 55,0: POKE 56,128


def convert_font(path):
    """Turn SMCHARST.DAT (GW-BASIC GET arrays for ASCII 33-127, CGA 2 bits
    per pixel) into C64 glyphs for ASCII 32-126 at codes 0-94, 8 bytes each,
    bit 7 leftmost. The font uses colors 0 and 3 only, so any nonzero pixel
    is set. ASCII 127 (blank) is left out: codes 95-255 are for line art."""
    with open(path, "rb") as f:
        text = f.read().replace(b"\x1a", b"").decode("ascii")
    values = [int(v) for v in re.split(r"[\s,]+", text.strip())]
    if len(values) != 95 * 10:
        raise ValueError(f"expected 950 numbers in {path}, found {len(values)}")
    font = bytearray(8)  # code 0: space
    for glyph in range(94):  # ASCII 33-126
        width, height = values[glyph * 10:glyph * 10 + 2]
        if (width, height) != (16, 8):
            raise ValueError(f"glyph {glyph + 33} is not an 8x8 CGA image")
        for row in values[glyph * 10 + 2:glyph * 10 + 10]:
            raw = (row & 0xFFFF).to_bytes(2, "little")  # screen byte order
            pixels = [(b >> (6 - 2 * i)) & 3 for b in raw for i in range(4)]
            if any(p not in (0, 3) for p in pixels):
                raise ValueError(f"glyph {glyph + 33} uses colors other than 0 and 3")
            font.append(sum(0x80 >> x for x in range(8) if pixels[x]))
    return bytes(font)


def build_charset_a():
    charset = bytearray(2048)
    font = convert_font(CGA_FONT)
    charset[:len(font)] = font
    return bytes(charset)


def build_library():
    """Assemble mathlib.s and pack it with charset A into one image from
    LIB_START to LIB_END. Returns (image, {segment: (start, end)})."""
    origin, code, _ = asm6502.assemble(os.path.join(HERE, "mathlib.s"))
    if origin != LIB_START:
        raise SystemExit(f"mathlib.s starts at ${origin:04X}, not ${LIB_START:04X}")
    if origin + len(code) > CHARSET_A:
        raise SystemExit(f"mathlib.s runs into charset A at ${CHARSET_A:04X}")
    charset = build_charset_a()
    image = code + bytes(CHARSET_A - LIB_START - len(code)) + charset
    assert LIB_START + len(image) == LIB_END
    spans = {"code": (origin, origin + len(code) - 1),
             "charset A": (CHARSET_A, LIB_END - 1)}
    return image, spans


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("-o", "--output", default=os.path.join(HERE, "Math1_C64.d64"))
    args = parser.parse_args()

    build = os.path.join(HERE, "build")
    os.makedirs(build, exist_ok=True)

    library, spans = build_library()
    with open(os.path.join(build, "mathlib.bin"), "wb") as f:
        f.write(library)

    def basic(name, strip_rems=False):
        with open(os.path.join(HERE, name)) as f:
            program = cbmbasic.tokenize(f.read(), BASIC_START, strip_rems)
        if BASIC_START + len(program) > BASIC_TOP:
            raise SystemExit(f"{name} runs past ${BASIC_TOP:04X}")
        return program

    chartest = basic("chartest.bas")
    files = [("CHARTEST", cbmbasic.prg(chartest, BASIC_START)),
             ("MATHLIB", cbmbasic.prg(library, LIB_START))]

    disk = d64.Disk(name="MATHTEST C64", disk_id="64")
    for name, data in files:
        disk.add_prg(name, data)
    image = disk.build()

    # Read the image back: every file must come out as it went in.
    if [(n, d) for n, _, d in d64.read(image)] != files:
        raise SystemExit("disk image does not read back as written")
    cbmbasic.detokenize(chartest)  # checks the line links

    with open(args.output, "wb") as f:
        f.write(image)

    for name, (start, end) in spans.items():
        print(f"  {name:9} ${start:04X}-${end:04X} ({end - start + 1} bytes)")
    end = BASIC_START + len(chartest) - 1
    print(f"  CHARTEST  ${BASIC_START:04X}-${end:04X} ({len(chartest)} bytes)")
    print(f"Wrote {os.path.relpath(args.output)}")


if __name__ == "__main__":
    main()
