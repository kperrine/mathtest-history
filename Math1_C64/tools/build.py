#!/usr/bin/env python3
"""Build Math1_C64.d64, a 1541 disk with the C64 port of Mathtest 1.
Needs only Python 3.

    python3 tools/build.py

The disk holds:
  MATHTEST  the game (mathtest.bas); first, so autostart runs it
  CHARTEST  character set test (chartest.bas)
  ARTTEST   line art and text test (arttest.bas)
  SNDTEST   sound test: the tunes, effects and click (sndtest.bas)
  MATHLIB   machine language at $9000, charset A at $A000, sprites and the
            note table at $A800 (copied to $8400 and $8640), art steps at $AC00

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
MATH201_DATA = os.path.join(HERE, "..", "MATH201S", "MATHTEST.DAT")

LIB_START = 0x9000      # MATHLIB: code, CPU-only RAM in bank 2
CHARSET_A = 0xA000      # charset A, in RAM under BASIC ROM
SPRITE_DATA = 0xA800    # sprite images and the note table (mathlib.s SPRDAT),
                        # 1 KB copied to $8400-$87FF
TUNE_TABLE = 0x8640     # the note table there, after 9 sprites (mathlib.s TUNES)
TRILL_TABLE = 0x87A0    # then tune 1's trill (mathlib.s TRDAT), to $87FF
ART_DATA = 0xAC00       # art steps (mathlib.s ARTDAT), under BASIC ROM
HI_DATA = 0xB200        # the code run at $C400, kept here (mathlib.s HIDAT)
HI_CODE = 0xC400        # where set-up copies it (mathlib.s HICODE), 4 pages
TRAIL = 224             # smoke trail characters (mathlib.s TRAIL)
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


def math201_images():
    """Mathtest 2.01's rocket (rc), smoke puff (rt) and explosion (ex, 3.0's
    shape 9) as rows of CGA colors
    (0 black, 1 green, 2 red, 3 brown). MATHTEST.DAT is a BLOAD image of
    the program's integer arrays, laid end to end in the order its DIM
    statements give them, from s1(0); rc, rt and ex come after these. Each is
    a GET image: width in bits, height, then rows of 2-bit pixels."""
    before = [717, 881, 241, 2999, 631, 891, 501, 95, 78, 95 * 10, 78 * 10, 10]
    with open(MATH201_DATA, "rb") as f:
        data = f.read()
    if data[0] != 0xFD:
        raise SystemExit(f"{MATH201_DATA} is not a BLOAD image")

    def image(offset):
        width = int.from_bytes(data[offset:offset + 2], "little") // 2
        height = int.from_bytes(data[offset + 2:offset + 4], "little")
        stride = (width * 2 + 7) // 8
        rows = []
        for y in range(height):
            row = data[offset + 4 + y * stride:offset + 4 + (y + 1) * stride]
            rows.append([(row[x // 4] >> (6 - 2 * (x % 4))) & 3 for x in range(width)])
        return rows
    rc = 7 + 2 * sum(before)
    rt = rc + 2 * 111
    ex = rt + 2 * 8
    return image(rc), image(rt), image(ex)


def explosion_sprites(ex):
    """Two 64-byte sprites from the 25x32 explosion, one color: its columns
    1-24 (column 0 holds a single pixel), rows 0-20 and 21-31."""
    if (len(ex[0]), len(ex)) != (25, 32):
        raise SystemExit("2.01's explosion isn't 25x32")
    if sum(1 for row in ex if row[0]) > 1:
        raise SystemExit("2.01's explosion has more than a pixel in column 0")

    def sprite(rows):
        out = b""
        for row in rows:
            bits = sum(1 << (23 - x) for x in range(24) if row[x + 1])
            out += bits.to_bytes(3, "big")
        return out.ljust(64, b"\0")
    return sprite(ex[:21]) + sprite(ex[21:])


def rocket_sprites(rocket):
    """Five 64-byte sprites from 2.01's 26x31 rocket, one color each, its
    columns 1-24 (columns 0 and 25 hold only the two end pixels of its base
    line), in mathlib.s's sprite order: rows 21-30's brown stripe and nozzle
    (light red here), green fins (light gray) and red body, then rows 0-20's stripe and
    body."""
    if (len(rocket[0]), len(rocket)) != (26, 31):
        raise SystemExit("2.01's rocket isn't 26x31")
    if [(y, x) for y, r in enumerate(rocket) for x in (0, 25) if r[x]] != [(29, 0), (29, 25)]:
        raise SystemExit("2.01's rocket has more outside columns 1-24 than expected")

    def layer(color, top, bottom):
        lines = []
        for y in range(top, bottom):
            bits = sum(1 << (23 - x) for x in range(24) if rocket[y][x + 1] == color)
            lines.append(bits.to_bytes(3, "big"))
        return b"".join(lines).ljust(64, b"\0")
    return (layer(3, 21, 31) + layer(1, 21, 31) + layer(2, 21, 31)
            + layer(3, 0, 21) + layer(2, 0, 21))


def puff_dots(puff):
    """2.01's smoke puff as (x, y) dots, which mathlib.s's PUFDX and PUFDY
    must match."""
    return [(x, y) for y, r in enumerate(puff) for x, p in enumerate(r) if p]


def sprite_images(font, rocket, ex):
    """Nine 64-byte sprites: 2.01's rocket in five, the TEST target (the
    IBM's GET (23,63)-(31,95) of the title's TEST stack: a blank row and
    column, then T, E, S, T in the font, 9x33) as 21 rows and 12, then the
    explosion in two."""
    rows = [0] + [font[(ord(c) - 32) * 8 + r] for c in "TEST" for r in range(8)]
    target = [bytes([g >> 1, (g & 1) << 7, 0]) for g in rows]

    def sprite(lines):
        return b"".join(lines).ljust(64, b"\0")
    return (rocket_sprites(rocket) + sprite(target[:21])
            + sprite(target[21:]) + explosion_sprites(ex))


def build_library():
    """Assemble mathlib.s and pack it with charset A and the art steps into
    one image from LIB_START. Returns (image, {segment: (start, end)},
    {screen: [art step numbers]}, codes used in charset A)."""
    notes, _ = tunes.table()  # after the sprites, copied with them to TUNES
    if len(notes) > 512:
        raise SystemExit("the note table is over 512 bytes")
    origin, code, symbols = asm6502.assemble(os.path.join(HERE, "mathlib.s"))
    if origin != LIB_START:
        raise SystemExit(f"mathlib.s starts at ${origin:04X}, not ${LIB_START:04X}")
    if (symbols["HIDAT"], symbols["HICODE"]) != (HI_DATA, HI_CODE):
        raise SystemExit("mathlib.s and the build disagree on HIDAT or HICODE")
    split = symbols["MAINEND"] - origin  # after it, the code assembled for $C400
    code, high = code[:split], code[split:]
    if len(high) != symbols["HIEND"] - HI_CODE or len(high) > 1024:
        raise SystemExit(f"the code at ${HI_CODE:04X} is {len(high)} bytes, over 4 pages")
    if origin + len(code) > CHARSET_A:
        raise SystemExit(f"mathlib.s runs into charset A at ${CHARSET_A:04X}")
    if (symbols["ARTDAT"], symbols["SPRDAT"], symbols["TRAIL"], symbols["SOLID"],
            symbols["TUNES"], symbols["TRDAT"]) != (ART_DATA, SPRITE_DATA, TRAIL, art.SOLID,
                                                     TUNE_TABLE, TRILL_TABLE):
        raise SystemExit("mathlib.s and the build disagree on ARTDAT, SPRDAT, TRAIL, "
                         "SOLID, TUNES or TRDAT")
    font = convert_font(CGA_FONT)
    charset, screens, steps, codes_used = art.build(font)
    if codes_used > TRAIL:
        raise SystemExit(f"line art runs into the trail's characters at code {TRAIL}")
    charset = charset[:TRAIL * 8] + bytes(32 * 8)  # the smoke trail's, blank
    rocket, puff, ex = math201_images()
    sprites = sprite_images(font, rocket, ex)
    if len(sprites) != TUNE_TABLE - 0x8400:  # images from $8400, then the table
        raise SystemExit("the sprite images don't end where the note table starts")
    if TUNE_TABLE + len(notes) > TRILL_TABLE:
        raise SystemExit("the note table runs into the trill table")
    trill = tunes.trill()
    if TRILL_TABLE + len(trill) > 0x8800:
        raise SystemExit("the trill table runs past $87FF")
    sprites = (sprites + notes).ljust(TRILL_TABLE - 0x8400, b"\0") + trill
    sprites = sprites.ljust(1024, b"\0")
    if len(sprites) > 1024:
        raise SystemExit("the sprite images and note table are over 1 KB")
    if SPRITE_DATA + len(sprites) > ART_DATA:
        raise SystemExit("sprite images run into the art steps")
    dots = puff_dots(puff)
    table = code[symbols["PUFDX"] - origin:symbols["PUFDX"] - origin + 12]
    if sorted(dots) != sorted(zip(table[:6], table[6:])):
        raise SystemExit(f"mathlib.s's PUFDX and PUFDY aren't 2.01's puff {dots}")
    data = art.encode(steps)
    if ART_DATA + len(data) > HI_DATA:
        raise SystemExit(f"art data runs into ${HI_DATA:04X}")
    image = (code + bytes(CHARSET_A - LIB_START - len(code)) + charset
             + sprites + data + bytes(HI_DATA - ART_DATA - len(data)) + high)
    spans = {"code": (origin, origin + len(code) - 1),
             "charset A": (CHARSET_A, CHARSET_A + len(charset) - 1),
             "sprites, notes": (SPRITE_DATA, SPRITE_DATA + len(sprites) - 1),
             "art steps": (ART_DATA, ART_DATA + len(data) - 1),
             f"code at ${HI_CODE:04X}": (HI_DATA, HI_DATA + len(high) - 1)}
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
        print(f"  {name:14} ${start:04X}-${end:04X} ({end - start + 1} bytes)")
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
