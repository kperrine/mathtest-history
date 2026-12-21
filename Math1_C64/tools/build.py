#!/usr/bin/env python3
"""Build Math1_C64.d64, a 1541 disk with the C64 port of Mathtest 1.
Needs only Python 3.

    python3 tools/build.py

The disk holds:
  MATHTEST  the game (mathtest.bas); first, so autostart runs it
  CHARTEST  character set test (chartest.bas)
  ARTTEST   line art and text test (arttest.bas)
  SNDTEST   sound test: the tunes, effects and click (sndtest.bas)
  MATHLIB   machine language and the tunes at $9000, charset A at $A000, sprites at $A800,
            art steps at $A900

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
import art  # noqa: E402
import asm6502  # noqa: E402
import cbmbasic  # noqa: E402
import d64  # noqa: E402
import tunes  # noqa: E402

CGA_FONT = os.path.join(HERE, "..", "MATH1", "SMCHARST.DAT")

LIB_START = 0x9000      # MATHLIB: code, CPU-only RAM in bank 2
CHARSET_A = 0xA000      # charset A, in RAM under BASIC ROM
SPRITE_DATA = 0xA800    # sprite images (mathlib.s SPRDAT), copied to $8400
ART_DATA = 0xA900       # art steps (mathlib.s ARTDAT), under BASIC ROM
TRAIL = 224             # missile trail characters (mathlib.s TRAIL)
DATA_END = 0xC000       # end of the RAM under BASIC ROM
BASIC_START = 0x0801
BASIC_TOP = 0x8000      # MEMTOP, set by each program: POKE 55,0: POKE 56,128


def convert_font(path):
    """Turn SMCHARST.DAT (GW-BASIC GET arrays for ASCII 33-127, CGA 2 bits
    per pixel) into C64 glyphs for ASCII 32-126 at codes 0-94, 8 bytes each,
    bit 7 leftmost. The font uses colors 0 and 3 only, so any nonzero pixel
    is set. ASCII 127 (blank) is left out: codes 95-255 are for line art
    (tools/art.py)."""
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


def trail_glyphs():
    """The missile trail's characters, 8 per shape from code TRAIL: shape
    byte in every row, then with 1-7 rows blank at the top (the trail's top
    cell). Shapes: the game's missile, x 162-171 (cells at 160 and 168),
    then the title's, x 156-165 (cells at 152 and 160). The IBM's is 11
    wide; 10 from an even x lets the split's fat pixels (rows 1-8) draw it
    exactly as these do, instead of a pixel wider. mathlib.s's TRMASK has
    the same bytes."""
    glyphs = bytearray()
    for shape in (0x3F, 0xF0, 0x0F, 0xFC):
        for blank in range(8):
            glyphs += bytes([0] * blank + [shape] * (8 - blank))
    return bytes(glyphs)


def sprite_images(font):
    """Four 64-byte sprites: the TEST target (the IBM's GET (23,63)-(31,95)
    of the title's TEST stack: a blank row and column, then T, E, S, T in
    the font, 9x33) as 21 rows and 12, and the missile (10x27 solid) as 21
    rows and 6."""
    rows = [0] + [font[(ord(c) - 32) * 8 + r] for c in "TEST" for r in range(8)]
    target = [bytes([g >> 1, (g & 1) << 7, 0]) for g in rows]
    missile = [bytes([0xFF, 0xC0, 0])] * 27

    def sprite(lines):
        return b"".join(lines).ljust(64, b"\0")
    return (sprite(target[:21]) + sprite(target[21:]) + sprite(missile[:21])
            + sprite(missile[21:]))


def build_library():
    """Assemble mathlib.s and pack it with charset A and the art steps into
    one image from LIB_START. Returns (image, {segment: (start, end)},
    {screen: [art step numbers]}, codes used in charset A)."""
    notes, _ = tunes.table()  # mathlib.s includes build/tunes.bin
    os.makedirs(os.path.join(HERE, "build"), exist_ok=True)
    with open(os.path.join(HERE, "build", "tunes.bin"), "wb") as f:
        f.write(notes)
    origin, code, symbols = asm6502.assemble(os.path.join(HERE, "mathlib.s"))
    if origin != LIB_START:
        raise SystemExit(f"mathlib.s starts at ${origin:04X}, not ${LIB_START:04X}")
    if origin + len(code) > CHARSET_A:
        raise SystemExit(f"mathlib.s runs into charset A at ${CHARSET_A:04X}")
    if (symbols["ARTDAT"], symbols["SPRDAT"], symbols["TRAIL"], symbols["SOLID"]) \
            != (ART_DATA, SPRITE_DATA, TRAIL, art.SOLID):
        raise SystemExit("mathlib.s and the build disagree on ARTDAT, SPRDAT, TRAIL or SOLID")
    font = convert_font(CGA_FONT)
    charset, screens, steps, codes_used = art.build(font)
    if codes_used > TRAIL:
        raise SystemExit(f"line art runs into the trail's characters at code {TRAIL}")
    charset = charset[:TRAIL * 8] + trail_glyphs()
    sprites = sprite_images(font)
    data = art.encode(steps)
    if ART_DATA + len(data) > DATA_END:
        raise SystemExit("art data runs past $BFFF")
    image = (code + bytes(CHARSET_A - LIB_START - len(code)) + charset
             + sprites + data)
    spans = {"code": (origin, origin + len(code) - 1),
             "charset A": (CHARSET_A, CHARSET_A + len(charset) - 1),
             "sprites": (SPRITE_DATA, SPRITE_DATA + len(sprites) - 1),
             "art steps": (ART_DATA, ART_DATA + len(data) - 1)}
    return image, spans, screens, codes_used


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("-o", "--output", default=os.path.join(HERE, "Math1_C64.d64"))
    args = parser.parse_args()

    build = os.path.join(HERE, "build")
    os.makedirs(build, exist_ok=True)

    library, spans, screens, codes_used = build_library()
    with open(os.path.join(build, "mathlib.bin"), "wb") as f:
        f.write(library)

    def basic(name, strip_rems=False):
        with open(os.path.join(HERE, name)) as f:
            program = cbmbasic.tokenize(f.read(), BASIC_START, strip_rems)
        if BASIC_START + len(program) > BASIC_TOP:
            raise SystemExit(f"{name} runs past ${BASIC_TOP:04X}")
        return program

    game = basic("mathtest.bas")
    chartest = basic("chartest.bas")
    arttest = basic("arttest.bas")
    sndtest = basic("sndtest.bas")
    files = [("MATHTEST", cbmbasic.prg(game, BASIC_START)),
             ("CHARTEST", cbmbasic.prg(chartest, BASIC_START)),
             ("ARTTEST", cbmbasic.prg(arttest, BASIC_START)),
             ("SNDTEST", cbmbasic.prg(sndtest, BASIC_START)),
             ("MATHLIB", cbmbasic.prg(library, LIB_START))]

    disk = d64.Disk(name="MATHTEST C64", disk_id="64")
    for name, data in files:
        disk.add_prg(name, data)
    image = disk.build()

    # Read the image back: every file must come out as it went in.
    if [(n, d) for n, _, d in d64.read(image)] != files:
        raise SystemExit("disk image does not read back as written")
    for name, program in (("mathtest.bas", game), ("chartest.bas", chartest),
                          ("arttest.bas", arttest), ("sndtest.bas", sndtest)):
        cbmbasic.detokenize(program)  # checks the line links
        _, problems = cbmbasic.variables(program)
        if problems:
            raise SystemExit(f"{name}: " + "; ".join(problems))

    with open(args.output, "wb") as f:
        f.write(image)

    for name, (start, end) in spans.items():
        print(f"  {name:9} ${start:04X}-${end:04X} ({end - start + 1} bytes)")
    print(f"  charset A uses {codes_used} codes for text and art, {256 - TRAIL} for the trail")
    print("  art steps: " + ", ".join(f"{n} {ids[0]}" + (f"-{ids[-1]}" if len(ids) > 1 else "")
                                     for n, ids in screens.items()))
    for name, program in (("MATHTEST", game), ("CHARTEST", chartest), ("ARTTEST", arttest),
                          ("SNDTEST", sndtest)):
        end = BASIC_START + len(program) - 1
        print(f"  {name:9} ${BASIC_START:04X}-${end:04X} ({len(program)} bytes)")
    print(f"Wrote {os.path.relpath(args.output)}")


if __name__ == "__main__":
    main()
