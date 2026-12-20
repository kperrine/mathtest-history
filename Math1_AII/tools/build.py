#!/usr/bin/env python3
"""Build Math1_AII.dsk, a DOS 3.3 disk with the hi-res character generator
and its test program. Needs only Python 3.

    python3 tools/build.py [--boot DOS33.dsk]

--boot copies DOS (tracks 0-2) from a DOS 3.3 disk image you supply, such
as the DOS 3.3 System Master, so the disk boots straight into HELLO.
Without it the disk holds files only: boot DOS 3.3 in drive 1 first.
"""

import argparse
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import applesoft  # noqa: E402
import asm6502  # noqa: E402
import dos33  # noqa: E402

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CGA_FONT = os.path.join(HERE, "..", "MATH1", "SMCHARST.DAT")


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


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--boot", metavar="DOS33.dsk",
                        help="DOS 3.3 disk image to copy DOS from")
    parser.add_argument("-o", "--output", default=os.path.join(HERE, "Math1_AII.dsk"))
    args = parser.parse_args()

    build = os.path.join(HERE, "build")
    os.makedirs(build, exist_ok=True)
    with open(os.path.join(build, "font.bin"), "wb") as f:
        f.write(convert_font(CGA_FONT))

    origin, code, symbols = asm6502.assemble(os.path.join(HERE, "hrcg.s"))
    with open(os.path.join(build, "hrcg.bin"), "wb") as f:
        f.write(code)

    with open(os.path.join(HERE, "hello.bas")) as f:
        program = applesoft.tokenize(f.read())

    boot = None
    if args.boot:
        with open(args.boot, "rb") as f:
            boot = f.read()[:3 * 16 * 256]
    disk = dos33.Disk(boot_tracks=boot)
    disk.add_applesoft("HELLO", program)
    disk.add_binary("HRCG", origin, code)
    with open(args.output, "wb") as f:
        f.write(disk.build())

    print(f"HRCG   ${origin:04X}-${origin + len(code) - 1:04X} ({len(code)} bytes,"
          f" code {symbols['ROWLO'] - origin} bytes)")
    print(f"HELLO  {len(program)} bytes, ends ${0x0801 + len(program) - 1:04X}")
    print(f"Wrote {os.path.relpath(args.output)} ({'bootable' if boot else 'files only'})")


if __name__ == "__main__":
    main()
