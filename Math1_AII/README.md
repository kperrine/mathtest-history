# Mathtest 1 for the Apple II (work in progress)

A port of [Version 1](../MATH1) to the Apple II. So far this holds the
hi-res character generator (HRCG) that draws the original Mathtest font, and
a test program for it. The game itself is not ported yet.

## Files

| File | What it is |
|---|---|
| `hrcg.s` | 6502 source for the character generator (77 bytes of code, plus row tables and font) |
| `hello.bas` | Applesoft test program that draws the whole character set |
| `tools/build.py` | Builds everything into `Math1_AII.dsk` |
| `tools/asm6502.py` | Small 6502 assembler used by the build |
| `tools/applesoft.py` | Applesoft BASIC tokenizer |
| `tools/dos33.py` | DOS 3.3 disk image writer |
| `Math1_AII.dsk` | The built 140K DOS 3.3 disk: `HELLO` and `HRCG` |

The build needs only Python 3:

    python3 tools/build.py

The font comes straight from `../MATH1/SMCHARST.DAT`. Apple hi-res bytes hold
7 pixels, so the 8th pixel column is dropped; only `$ % / \ _ m w` used it.

## Running it

The disk holds files only, because DOS 3.3 itself is Apple's and isn't
included. In an emulator, either:

- Boot a DOS 3.3 System Master in drive 1, put `Math1_AII.dsk` in drive 2,
  and type `RUN HELLO,D2`; or
- Make the disk bootable by copying DOS from a DOS 3.3 disk image you have
  (DOS-order `.dsk`, not `.po`, `.nib` or `.woz`):

      python3 tools/build.py --boot path/to/dos33-master.dsk

## Using HRCG from Applesoft

    PRINT CHR$(4);"BLOAD HRCG"
    POKE 6,ASC(C$): POKE 7,COL: POKE 8,ROW: CALL 3072

Columns are 0-39 and rows 0-23 on hi-res page 1. Each call overwrites one
7x8 cell, like `PUT ... PSET` in the IBM version. Codes 32-127 are drawn;
anything else, or a position off the screen, is ignored. It uses zero page
`$06-$08` and `$FA-$FD`, which Applesoft and DOS leave free.

## Memory map

| Address | Use |
|---|---|
| `$0801-` | Applesoft program |
| `$0C00-$0F7C` | HRCG code, row tables and font |
| `$2000-$3FFF` | Hi-res page 1 |
| `$4000-` | Variables (`LOMEM: 16384`) |

The ported game will be too big to stay below `$0C00`, so it will need to
load above the hi-res page (`POKE 103,1: POKE 104,64: POKE 16384,0` before
running it) instead.
