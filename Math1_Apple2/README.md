# Mathtest 1 for the Apple II

A port of [Version 1](../MATH1) to the Apple II. The whole game is ported
to Applesoft: title screen, options, multiplication and division problems,
blasting the TEST, the demonstration and the quit screens. It has been
played and tuned in an emulator along the way.

## How this port came about

Kenneth Perrine started Mathtest in middle school on an IBM PC, and had
wanted to bring it to the Apple II since around 1989. It took 37 years: the
port was finally made in 2026, with the help of
[Claude Code](https://claude.com/claude-code), Anthropic's AI coding
assistant.

The work was a conversation over many rounds. Kenneth set the direction and
made the design calls:
- keep his own Mathtest font, through a hi-res character generator written
  for it, with text on the character grid;
- load the game above both hi-res pages so it can use them both;
- draw screens while the player watches, as the IBM version does;
- later, structure the page flipping so the game ran as quickly as before.

He ran each build in an emulator and reported what he saw and heard:
misaligned borders, flashes slower than intended, a block that didn't climb
high enough, a tune that played twice. Each report drove the next round of
changes.

Claude Code wrote the code and the tools: the Applesoft port of `MATH.BAS`,
the machine-language routines (character generator, fill, tone and wait),
and the Python tools that build the disk, since the Mac it was made on had
none of the usual Apple II development tools installed. It couldn't run an
Apple II itself, so it checked its work in other ways:
- it ran the machine-language routines in a 6502 simulator
  ([py65](https://github.com/mnaberez/py65)), with stand-ins for the
  Applesoft ROM routines they call;
- it compared what they drew against a model of the screen, pixel by pixel;
- it counted the machine cycles behind each tone and delay;
- it checked the Applesoft for the language's traps: only the first two
  letters of a variable name count, and keywords are found even inside
  names;
- it simulated the game frame by frame to check each page as it was shown.

What only playing could show, such as speed, color fringes and how the game
felt, came from Kenneth's runs in the emulator.

## Files

| File | What it is |
|---|---|
| `mathtest.bas` | The game, in Applesoft. Line numbers follow `../MATH1/MATH.BAS` where they can |
| `hello.bas` | Loader: loads `MATHLIB`, then runs `MATHTEST` above both hi-res pages, with a loading bar that `MATHTEST` finishes as it sets up |
| `hrcg.s` | Hi-res character generator: draws text in the Mathtest font |
| `fill.s` | Filled rectangles in any hi-res color (for `LINE ... BF` and the missile) |
| `tone.s` | Speaker tones and rests (for `SOUND` and `PLAY`) |
| `chorus.s` | The two-voice "Correct!" beep |
| `hrcgtest.bas` | Character generator test: the character set on both pages |
| `tools/build.py` | Builds everything into `Math1_Apple2.dsk` |
| `tools/asm6502.py` | Small 6502 assembler |
| `tools/applesoft.py` | Applesoft tokenizer |
| `tools/dos33.py` | DOS 3.3 disk image writer |
| `tools/shapes.py` | Shape table maker (the TEST target for `XDRAW`) |
| `Math1_Apple2.dsk` | The built disk: `HELLO`, `MATHTEST`, `MATHLIB`, `HRCGTEST` |

The build needs only Python 3:

    python3 tools/build.py

The font comes straight from `../MATH1/SMCHARST.DAT`. Apple hi-res bytes hold
7 pixels, so the 8th pixel column is dropped; only `$ % / \ _ m w` used it.
The `XDRAW` target is made from the same font. The disk copy of `MATHTEST`
leaves out the text of `REM` comments to save memory; `mathtest.bas` keeps it.

## Running it

The disk holds files only, because DOS 3.3 itself is Apple's and isn't
included. In an emulator, either:

- Boot a DOS 3.3 System Master in drive 1, put `Math1_Apple2.dsk` in drive 2,
  and type `RUN HELLO,D2`; or
- Make the disk bootable by copying DOS from a DOS 3.3 disk image you have
  (DOS-order `.dsk`, not `.po`, `.nib` or `.woz`):

      python3 tools/build.py --boot path/to/dos33-master.dsk

## How the port maps the IBM version

| IBM (GW-BASIC, CGA 320x200) | Apple II (Applesoft, hi-res 280x192) |
|---|---|
| X coordinates | Scaled by 7/8, so the 8-pixel text grid lands on the 7-pixel one |
| Text rows 1-25 | Rows 1-24; bottom-row prompts move up a row where borders need it |
| Colors 1, 2, 3 (green, red, brown) | `HCOLOR` 1, 5, 3 (green, orange, white) |
| Font from `SMCHARST.DAT`, `GOSUB 9000` | `CALL PS,R,C,S$` (`CALL 3075`) |
| `LINE ... ,BF` | `CALL FI,X1,Y1,X2,Y2,C` (`CALL 4096`) |
| `LINE ... ,B` | `GOSUB 45`: `HPLOT` box with 2-pixel sides so colors show |
| `PUT ... ,T,XOR` (the target) | `XDRAW 1 AT X,Y` |
| `PUT ... ,BM` (the missile) | Fills in orange and green, as `PSET` and `PRESET` drew it; in the game it flickers between them on the pad and in flight, over an orange trail |
| `GET`/`PUT` of the logo and titles | Redrawn with `HPLOT` and the character generator |
| `CLS` | `GOSUB 20` clears page 1, then shows it, so the game's old page isn't seen; screens are drawn while you watch, as on the IBM |
| Target animation | Page flipping: each time the target moves, the game and demo erase and draw it on the hidden page, then show that page |
| `INKEY$` | `GOSUB 30` (keyboard at -16384, uppercased) |
| `SOUND F,D` / `PLAY` | `CALL SN,N,C` (`CALL 4608`); the `PLAY` tunes were worked out ahead of time into `DATA` lines (9520-9561, each under a remark with its `PLAY` string), and a key pressed during a tune stops it after the current note |
| `SOUND 0,...` (clicks) | `PEEK(-16336)` |
| `SOUND 700,5` on "Correct!" | `CALL CH`: a two-voice chorus beep instead, about 818 Hz, the same 0.27 s long |
| Pause after "Correct!" (`FOR D = 1 TO 1800`) | `CALL WT,80`: a second shorter, 0.8 s |
| `RANDOMIZE TIMER` | Seeded from how long the sound question waits |
| `STR$` leading space | Added back where the layout needs it |
| `CIRCLE`, background color flashes | Left out |
| Nested green and red boxes | Kept on separate screen bytes (see below) |
| "Press ESC" prompts | Left out for room; ESC still works everywhere |

Each screen byte holds 7 pixels and one palette bit, and green and orange
sit on different palettes, so a byte can't show both. Box edges are kept on
byte boundaries (x = 7*n to 7*n+6) wherever green and orange meet; where
nested borders 2 pixels apart can't fit that, the outer orange box keeps
only its top and bottom lines. On the goal screen the color-cycling border
shares bytes with the green one, so the green border changes color with it.
Where green and orange areas touch side by side, the TV signal blends the
two colors into a thin yellow or dark olive line. No choice of bytes
avoids it; only a black gap between the colors would.

The game and demo use both hi-res pages, flipping once per target step as
the IBM moved the target once every three missile frames. Before each flip
only what changed is drawn on the hidden page: its own old copy of the
target erased (`TX()` keeps where each page has it), the new one drawn, and
the missile filled in orange. The other two missile frames, green and then
orange, go straight onto the shown page, since solid fills don't flicker.
So a step costs two `XDRAW`s and three fills, as before page flipping. A
page is four missile frames behind when it is shown again, so its new
27-row orange block only meets the trail if `MS` is 6 or less. The title's
launch also flashes, each orange frame covering the green one before it.
The game loop's variables are made first (line 9005), and its fill
arguments are variables, since Applesoft finds early variables quickest
and parses number constants slowly.

Delays and timers use `CALL WT` (`CALL 4614`, below), which counts machine cycles, so
they don't depend on how fast the BASIC around them runs. The IBM's
`FOR D = 1 TO N` delays are taken as about a millisecond a count. The
answer timer gives 1 second a count when fast and 2 seconds when slow (`F1`
and `F2`, line 9016). On the title the missile sits on the pad for about 10
seconds, flashing every quarter second, then rises 4 pixels a frame,
still flashing. D starts the demonstration, Q quits, and any other key
goes straight to the options menu. In the game the fired missile climbs
`MS` pixels a frame (5, line 9020; at most 6) so it keeps pace with the
title's launch, since each game frame also draws the target; the demo
works out where to fire from `MS` so it still hits.

## Machine-language routines

All are in `MATHLIB`, loaded at `$0C00`. They read their arguments after
`CALL` with the Applesoft ROM's own parser (`CHKCOM`, `FRMNUM`, `GETADR`,
`GETBYT`, `FRMEVL`, `FRESTR`), so any expressions work as arguments.

`mathtest.bas` calls them through variables set up at lines 9006-9011, so
its code reads `CALL PS,6,3,"Correct!"` rather than `CALL 3075,...`. A
variable is also quicker for Applesoft than a number it has to read.

| Call | Name in `mathtest.bas` | Does |
|---|---|---|
| `CALL 3075,R,C,S$` | `PS` | Draw string `S$` at row `R` (1-24), column `C` (1-40). Each character overwrites its cell, so spaces black out what is under them. Wraps at column 40; nothing is drawn if `R` or `C` is out of range |
| `CALL 3072` | | Draw one character: `POKE 6,code: POKE 7,col 0-39: POKE 8,row 0-23` first |
| `CALL 4096,X1,Y1,X2,Y2,C` | `FI` | Fill a rectangle, corners included, in `HCOLOR` `C` (0-7) |
| `CALL 4608,N,C` | `SN` | Sound `C` half-waves of `5.02*N+36` cycles each: frequency `510250/(5.02*N+36)` Hz |
| `CALL 4611,N,C` | `RS` | Rest for as long as `CALL 4608,N,C` would sound |
| `CALL 4992` | `CH` | The "Correct!" beep, about 0.27 s at about 818 Hz: two counters, reloaded every $44 and $45 passes, both toggle the speaker, and the two pitches beat against each other. Modeled on the two-voice beeps of other Apple II games |
| `CALL 4614,T` | `WT`; `WL` = 4617 | Wait `T` hundredths of a second, or until a key is pressed (the key is left to read). `PEEK(4617) + 256 * PEEK(4618)` is the time left |
| `XDRAW 1 AT X,Y` | | The TEST target, after `POKE 232,0: POKE 233,19` (shape table at `$1300`) |

Text and fills go to the page that `HPLOT` and `XDRAW` draw on, and draw
nothing if location 230 doesn't hold a hi-res page:

| To | Use |
|---|---|
| Draw on page 1 / page 2 | `POKE 230,32` / `POKE 230,64` |
| Show page 1 / page 2 | `POKE -16300,0` / `POKE -16299,0` |
| Full screen, no text window | `POKE -16302,0` |
| Clear the page being drawn on | `CALL 62450` (ROM; `CL` in `mathtest.bas`) |

The routines use zero page `$06-$09` and `$FA-$FD`, which Applesoft and DOS
leave free, and Applesoft's `$5E-$5F` temporary pointer.

Rough speeds: text about 380 cycles (0.4 ms) a character; the missile fill
about 9 ms; a full-screen fill about 0.6 s.

## Memory map

| Address | Use |
|---|---|
| `$0801-` | `HELLO` (or `HRCGTEST`) |
| `$0C00-$0FE2` | Character generator, row tables and font |
| `$1000-$119A` | Fill |
| `$1200-$12A9` | Tone and wait |
| `$1300-$136F` | Shape table |
| `$1380-$13A9` | "Correct!" beep |
| `$2000-$3FFF` | Hi-res page 1 |
| `$4000-$5FFF` | Hi-res page 2 |
| `$6001-$95FF` | `MATHTEST` (about 9.5 KB), then variables and strings |

`HELLO` starts the game with
`POKE 103,1: POKE 104,96: POKE 24576,0: PRINT CHR$(4);"RUN MATHTEST"`,
all on one line: after the `POKE`s Applesoft no longer finds `HELLO`'s own
lines. `HRCGTEST` stays at `$0801` and moves its variables up with
`LOMEM: 24576` instead.
