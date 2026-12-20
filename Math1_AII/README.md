# Mathtest 1 for the Apple II (work in progress)

A port of [Version 1](../MATH1) to the Apple II. So far this holds the
hi-res character generator (HRCG) that draws the original Mathtest font, and
a test program for it. The game itself is not ported yet.

## Files

| File | What it is |
|---|---|
| `hrcg.s` | 6502 source for the character generator (179 bytes of code, plus row tables and font) |
| `hello.bas` | Applesoft test program: draws the character set on both pages and flips between them |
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
    CALL 3075,R,C,S$

draws any string expression at row `R` (1-24), column `C` (1-40), counting
like `VTAB`/`HTAB` and the IBM version's `R`/`C`. Text wraps from column 40
to the next row. If the starting row or column is out of range, nothing is
drawn. Each character overwrites its whole 7x8 cell, like `PUT ... PSET` in
the IBM version, so spaces black out whatever was underneath.

`CALL` leaves Applesoft's text pointer just after its address, so the
routine reads `,R,C,S$` itself using the same ROM routines Applesoft uses
(`CHKCOM`, `GETBYT`, `FRMEVL`, `FRESTR`). `FRESTR` hands back the string's
length and address, which is how the routine finds the characters, whether
`S$` is a variable, a literal or something like `"Score:" + STR$(SC)`.

Text goes to the page that `HPLOT` and `XDRAW` draw on:

| To | Use |
|---|---|
| Draw on page 1 / page 2 | `POKE 230,32` / `POKE 230,64` |
| Show page 1 / page 2 | `POKE -16300,0` / `POKE -16299,0` |
| Full screen, no text window | `POKE -16302,0` |

For a single character there is also `POKE 6,code: POKE 7,col: POKE 8,row:
CALL 3072`, with column 0-39 and row 0-23. HRCG uses zero page `$06-$09`,
`$FA-$FD` and Applesoft's `$5E-$5F` temporary pointer.

The string call spends about 380 cycles (0.4 ms) per character, so a full
line takes around 15 ms.

## Memory map

The game will use both hi-res pages, so it loads above them:

| Address | Use |
|---|---|
| `$0801-` | Loader (the test program runs here for now) |
| `$0C00-$0FE2` | HRCG code, row tables and font |
| `$0FE3-$1FFF` | Free: sound routine, shape table, page copy |
| `$2000-$3FFF` | Hi-res page 1 |
| `$4000-$5FFF` | Hi-res page 2 |
| `$6001-$95FF` | Game, variables and strings (about 13.5 KB) |

The loader will start the game with
`POKE 103,1: POKE 104,96: POKE 24576,0: PRINT CHR$(4);"RUN MATHTEST"`,
all on one line. The test program stays at `$0801` and moves its variables
up with `LOMEM: 24576` instead.
