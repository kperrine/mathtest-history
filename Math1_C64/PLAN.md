# Mathtest 1 for the Commodore 64: port plan

A plan for porting [Version 1](../MATH1) to the C64.

**Progress:** steps 1-6 of [Order of work](#order-of-work) are done:
the build tools; charset A with the font and every screen's line art;
MATHLIB's init, text, fill, art, wait, sprite, game-frame, split, line and
sound routines with the raster interrupt; and `mathtest.bas`, which plays the whole
game in VICE on PAL and NTSC: the title's missile flashing on the pad and
lifting off, the options, questions, the TEST target and missile with its
trail, the starbursts in the top strip, hits, misses, the passed, goal,
demonstration and quit screens, with the IBM's sound effects, clicks and
tunes on the SID. Still to come: play-testing and the README (step 7). Three
test programs are also on the disk: `CHARTEST` (the character set),
`ARTTEST` (each screen's line art and text, and the split's timing) and
`SNDTEST` (each tune, effect and the click).
`python3 tools/build.py` makes `Math1_C64.d64`.

The [Apple II port](../Math1_Apple2) is the model for tools, conventions and
this document's layout.

## In short

- **Text mode, not bitmap.** The C64's 40x25 grid of 8x8 characters is the
  IBM's own grid: the original draws text at `C*8, R*8` on a 320x200 CGA
  screen, and the C64 screen is 320x200. Coordinates carry over unscaled.
- **Multicolor character mode** is on everywhere. Each cell is either hi-res
  (text, one color) or multicolor (4x8 double-wide pixels, background plus
  three colors), chosen per cell by bit 3 of color RAM. Line art (borders,
  logo, missile trail, starburst) uses multicolor cells, so red, green and
  white can share a cell.
- **Two character sets with a raster split.** Charset A holds the Mathtest
  font and fixed line-art pieces and serves the whole screen on most screens.
  On the title and the TEST screens, a raster interrupt gives rows 0-8 their
  own charset B, most of which is a small bitmap ("the window") that the
  starburst is plotted into.
- **Sprites** for the TEST target and the missile. No page flipping, no XOR
  redraws.
- **SID** for `SOUND` and `PLAY`, with `PLAY "MB"` tunes played in the
  background from the interrupt, as the IBM did.
- **Start from the Apple port's BASIC**, not from GW-BASIC. Applesoft and
  Commodore BASIC V2 are both Microsoft BASIC: no `ELSE`, two significant
  letters in variable names, keywords not allowed inside names. The Apple
  port has already dealt with all of that. Take the program flow from
  `../Math1_Apple2/mathtest.bas` and the coordinates from
  `../MATH1/MATH.BAS`, since the C64 needs no 7/8 scaling. The flow brings
  the changes made while playing the Apple port (see
  [From the Apple port](#from-the-apple-port)); what the Apple left out or
  moved only for its smaller screen comes back.
- Circles at the ends of the starburst lines are left out, as on the Apple.

## Screen model

### Colors

| IBM (CGA palette 0) | C64 | Where it comes from |
|---|---|---|
| 0 black | 0 black | `$D021`, background of every cell |
| 1 green | 5 green | `$D022` (multicolor pattern `01`); color RAM 5 in hi-res cells |
| 2 red | 2 red | color RAM 2 (multicolor pattern `11` when color RAM is 10) |
| 3 brown | 1 white | `$D023` (multicolor pattern `10`); color RAM 1 in hi-res cells |

IBM brown is white everywhere: text, the logo, brown lines and the target,
as on the Apple port. (With multicolor mode on, a hi-res cell's color is
color RAM bits 0-2, so text could only have used colors 0-7 anyway.)

Multicolor cells are set to color RAM 10 (multicolor, red), so every one can
show all three IBM colors. Text cells are color RAM 1 (hi-res, white).

### Snapping to cells

Most IBM boxes and fills sit within a pixel of the 8-pixel grid. Snap them to
cell edges, as the Apple port snapped to screen bytes:

- The thick red boxes on the options screen (`GOSUB 740`) at
  (87,0)-(231,39), (47,47)-(279,87), (7,95)-(311,135) and (63,143)-(255,190)
  become (88,0)-(231,39), (48,48)-(279,87), (8,96)-(311,135) and
  (64,144)-(255,191). Their 8-pixel borders are then whole cells: solid and
  blank characters only.
- The options screen's red outline (650) and the black below it (830) come
  down from y=190 to 191, flush with the bottom of the snapped level box.
- The logo on the options screen moves from y=9 to y=10, so it uses the same
  characters as the logo at y=2 one row lower.
- Everything else is drawn where the IBM drew it (below).

In multicolor cells, vertical lines are 2 pixels wide and snap to even X.
Where the IBM has two 1-pixel vertical lines of different colors side by side
(x=6 and x=7 on the goal screen), one fat pixel has to show one of them.
Horizontal lines keep full resolution, and so does any cell with only one
color in it.

### Charset A (the whole screen, or rows 9-24 under the split)

Lay it out in ASCII order, code = ASCII - 32, so code 0 is the space. The
text routine (below) does its own conversion, so the KERNAL's PETSCII-to-
screen-code mapping doesn't matter; `PRINT` isn't used for game text.

| Codes | What | Count |
|---|---|---|
| 0-94 | Font from `SMCHARST.DAT`, ASCII 32-126, all 8 columns (the font only uses colors 0 and 3, so it converts to one bit per pixel) | 95 |
| 95 | Solid block (hi-res `$FF`, colored by color RAM) | 1 |
| 96-202 | Line art of every screen: borders, the logo, the options screen's boxes, markers and lines, the title's blocks and launch pad (`tools/art.py`) | 107 |
| 224-255 | Missile trail: the two columns under the game's missile (x 162-171) and the title's (x 156-165), each full height and with 1-7 rows blank at the top (`tools/build.py`) | 32 |
| | **Total** | **235 of 256** |

**Line art from the IBM's own commands.** `tools/art.py` holds each screen's
`LINE` commands from `MATH.BAS` (with the snapping above) as a list of steps
in the order the IBM drew them. The build replays each step on a model of
the 320x200 CGA screen and turns every cell it changed into a character:

- black only: the space;
- one color: a hi-res character in that color, so 1-pixel lines keep their
  exact place (the logo, the launch pad, solid blocks);
- two or more colors: a multicolor character. Where the two pixels of a fat
  pixel differ, the color with fewer pixels in the cell wins (a thin line
  over a fill), then white, red, green.

Identical characters share a code. MATHLIB's art routine replays a step as
runs of cells, across a row or down a column, 1.4 KB in all. Steps are
numbered in the order of `tools/art.py`; the build prints them:

| Screen | Steps |
|---|---|
| Title (150-390) | 0 |
| Options (640-1060) | 1 frame, boxes, logo; 2/3 sound marker on/off; 4 M/D box; 5/6 its marker on/off; 7 level box and lines; 8 its marker |
| Question, and the demo's game (1190-1210, 4260-4280) | 9 |
| Ground of the TEST screen (1470, 4470) | 10 |
| Passed (1770) | 11 |
| Goal (3040-3050) | 12 |
| Demonstration (4010-4050) | 13 |
| Quit (8010-8030) | 14 |

Where the IBM `PUT` the logo (options, demonstration) it drew the black of
its `GET` rectangle too, cutting a gap in the border; the steps do the same.

The two "TEST" stacks on the title and the diagonal "TEST" on the options
screen use font letters. The IBM printed them in the ROM font; the Apple port
also used the Mathtest font.

### Charset B and the top strip (rows 0-8, title and TEST screens only)

Rows and columns in this section count from 0, as screen memory does
(`GOSUB 9000`'s row 4 is row 3 here).

The starburst runs from the missile tip, (160,18) in the game and demo and
(155,10) on the title, to random points with x 50-275, y 10-69. That's cells
6-34 of rows 1-8: 29x8 = 232 cells.

| Codes | What |
|---|---|
| 0-231 | **The window**: rows 1-8, columns 6-34, numbered column by column: code = (column - 6) * 8 + (row - 1) |
| 232-255 | **Static codes** for strip cells outside the window, given out as they're needed (232 blank, 233 solid, then the rest in the order met): the title uses 16 (green blocks and slivers, logo row 0, the "T"s), the TEST screen 7 ("Missed!") |

Numbering by columns makes the window an ordinary bitmap. For a pixel at
(x,y), with 48 <= x <= 279 and 8 <= y <= 71:

    byte = $8800 + (x >> 3 - 6) * 64 + (y - 8)

Each 8-pixel column is 64 consecutive bytes. In a multicolor cell the pixel
pair is `(x >> 1) & 3`.

**What goes in the strip on each screen**

| Screen | Window | Static codes |
|---|---|---|
| Title | Logo row 1, the green blocks' row 1, "By Kenneth Perrine" (row 3), "The C64 Version" (row 5, columns 12-26), missile trail as it climbs | Blank, solid (green blocks of row 0, side bars), the 1-pixel slivers at x=231, 239 and 311, logo row 0 (16 cells), "T" at row 8 columns 3 and 36 (top of each TEST stack). About 21 |
| Game and demo TEST screens | Starts empty; missile trail as it climbs | Blank, plus font letters for "Missed!" at row 4, columns 0-5 |
| Every other screen | Split off: charset A everywhere | none |

**Text and fills in the strip** (`PS`, `FI`) go cell by cell while the
split is on: inside the window the character's glyph is copied into the
window's bytes and the cell takes the text color; outside, the cell gets the
static code holding that glyph, given out if it's new. "Missed!" is six
static codes and a window cell; the wipe after a hit blanks the strip's
cells in its bands.

**Plotting** writes a fat pixel's 2-bit pattern (AND out the pair, OR in the
pattern) rather than ORing, so a green burst line crossing the white logo
stays green instead of turning red (`01` OR `10` = `11`). A hi-res cell
(text, the logo, the green blocks) is made multicolor the first time a line
or the trail reaches it: each pixel pair with either pixel set takes the
pattern of the cell's color. Its letters go chunky in that cell, but every
color stays right: a green line crossing "By Kenneth Perrine" is green.

**Entering and leaving the split without a glitch** (`SYS SB`, `SYS SL`)

Screens are drawn as usual in charset A; `SYS SB` then turns rows 0-8 into
the strip showing the same picture. Each window cell's character is copied
into its window bytes (blank cells become multicolor, ready for lines), each
other cell gets a static code, and the new codes go to a buffer at `$C000`.
At the next frame tick (line 251, 60 or more lines before row 0) the strip
switches to charset B and the 360 codes are copied in, faster than the beam
shows them. Code 0 is blank in both sets once window cell (6,1) is cleared,
so `SYS SL` clears that cell, sets rows 0-8 to code 0 and switches back:
`GOSUB 20` (`CLS`) calls it, and the hit calls it after the wipe.

### The raster interrupt

- Disable CIA 1's timer interrupt (`$DC0D` = `$7F`) and drive everything
  from two raster interrupts per frame, through the IRQ vector at `$0314`:
  - **Line 251** (bottom border, on PAL and NTSC): set `$D018` to the top
    charset, step the background tune and clicks, then jump to the KERNAL's
    `$EA31` (keyboard scan, `TI`, `GET` all keep working).
  - **Line 120**: spin until `$D012` = 122, wait 48 cycles so the write
    lands 54-60 cycles into line 122, then set `$D018` to charset A and leave
    through `$EA81`. (Line 121 was too late: the KERNAL's entry and the
    handler's start take most of a line.) If the interrupt comes late and
    line 122 has passed, it switches at once.
- Line 122 is the last pixel line of row 8; row 9 starts at line 123 (first
  text row at line 51, with the default vertical scroll of 3). The safe span
  for the write runs from the last character fetch of line 122 (cycle 54)
  to about cycle 11 of line 123, before row 9's first: about 20 cycles on
  PAL (63 a line) and more on NTSC (65). The same delay serves both.
- **Checked in VICE** without sprites (`ARTTEST`, key 9: charset B filled
  with solid blocks over the options screen): the switch falls exactly
  between rows 8 and 9 on PAL and NTSC, with no stray line. Checked again in
  step 5 with the missile's sprites on lines 120-123 as it climbs past: no
  stray line, and still none with the switch moved 10 cycles later (a 30
  cycle delay does show one, so the check sees it).
- Running the KERNAL handler from line 251 matters: a CIA interrupt in
  progress at line 121 would delay the split by many lines.
- The handler reads two bytes, top charset and bottom charset; BASIC turns
  the split on or off by setting them (`$02`/`$08`, or `$08`/`$08`).
- `TI` then counts frames: 50 a second on PAL, 60 on NTSC. Read the PAL flag
  at `$02A6` (678) once and scale delays by it.

## Sprites

| Sprite | What | Notes |
|---|---|---|
| Target (two sprites) | "TEST", 9x33, one letter above another: 21 rows plus 12 | White. X = L + 24, Y = 1 + 50; X over 255 sets `$D010` |
| Missile (two sprites) | 10x27 solid block (the IBM's is 11 wide; see the trail below): 21 rows plus 6 | X = 162 + 24 (156 + 24 on the title; 155 on the IBM), Y = BY + 50. Flashes red and green each frame by writing its color registers, as `PSET`/`PRESET` did. (One sprite Y-expanded would be 28 rows and cover the launch pad's line.) |

Sprites 0-3 point at `$8400-$85FF`; init copies the images there from
MATHLIB's data (`$A800`), which the build makes from the font's T, E, S, T
(the IBM's `GET` of the title's TEST stack, with its blank row and column).

The missile trail isn't a sprite: it's red from the missile's bottom
(`BY + 27`) down, as the IBM's `PSET`/`PRESET` order leaves it: characters
in rows 9-24, window pixels in rows 1-8. The window's fat pixels start on
even x, so an 11-wide trail (the IBM's) came out 12 wide there, bulging a
pixel past the rest just above the split. The missile and trail are 10 wide
from an even x instead, x 162-171 in the game and 156-165 on the title
(inside the IBM's 162-172 and 155-165), and draw the same in both zones. Each frame draws
only the window rows it hasn't drawn yet. The hit test stays on coordinates
(`BY < 18`, `155 < L < 175`). `SYS GF,L,BY` moves all four sprites, flips the
missile's color and draws the trail, so BASIC spends no time on `$D010`.

## Sound

- `SOUND F,D`: voice 1, pulse wave at 50% (closest to the PC speaker),
  frequency register = F * 16777216 / clock (985248 Hz on PAL, 1022727 on
  NTSC), D/18.2 seconds long. Plays in the foreground: `SYS SN,SE` (the
  Apple's effect numbers: 1 `SOUND 700,5`, 2 `37,14`, 3 `37,4`, 4 `37,8`).
- The square-wave sounds (the tunes and effects 2-4) strike at full volume
  at once and then fall to two-thirds (sustain 10 of 15) over about 2/3
  second (asked for). No single SID decay rate takes that long for that
  third: the envelope's 255 to 170 is all in its straight part, which rate
  12 covers in 0.34 s and 13 in 1.01 s. So each fresh gate decays at 12,
  and the interrupt switches it to 13 at a knee 0.15 s later. That's
  0.69 s to two-thirds on PAL (measured in VICE on voice 3, whose envelope
  can be read back: 170 at 0.70 s) and 0.67 on NTSC. Going from the faster
  rate to the slower keeps the SID's rate counter from having to wrap.
  Legato notes keep falling through the note changes; a note after a gap
  starts afresh. Release is the fastest, as before.
- "Correct!" (effect 1, the IBM's `SOUND 700,5` beep) is a ding instead:
  a bell, from a classic C64 example (Ken's pick) taken up an octave:
  voice 1's triangle at 3848 Hz (`$FFFF` on PAL, the SID's top, 27 cents
  flat of the octave), ring-modulated by voice 3's oscillator at `$3B00`
  (887 Hz on PAL), which gives struck metal's clashing overtones.
  Attack 0 and decay 9, sustain 0 and release 9 (each about 750 ms), so it
  strikes and rings away. The gate is on for the IBM's 5/18.2 second and
  the release rings on past it. To make it louder (asked for: 1.5 times;
  the volume is already full), voice 2 plays a plain triangle at the same
  pitch and envelope. A second bell can't be made: ring modulation is
  wired voice 3 into 1, 1 into 2 and 2 into 3, so two bells would need two
  modulators. The triangle's 3848 Hz is a frequency the bell leaves out, so
  the two add in power the same way every time: about 1.4 times as loud.
- Each table entry carries its own waveform, attack/decay, sustain/release,
  voice 3 frequency for ring modulation, voice 2 waveform to play along,
  and knee (the decay after it and its time). Voice 2 is touched only by an
  entry that uses it, since a background tune may play while a burst
  clicks; a click resets the sustain the bell gives voice 2. A click
  borrows voice 3's frequency, which the ring needs, but none comes during
  a ding.
- `PLAY`: `tools/tunes.py` turns the four `PLAY` strings (tempo 120;
  `MN` sounds 7/8 of a note, `ML` all of it, `MS` 3/4) and the four effects
  into one note table, `build/tunes.bin`, which `mathlib.s` includes: for
  each note a SID frequency for PAL and for NTSC, and its time on and the gap
  after it in 1/300 second, counted off by the frame as the waits are.
  Nothing is parsed at start-up: the Apple port first parsed them in BASIC
  and it took seconds, so it moved to tables worked out ahead of time (its
  `DATA` 9520-9561). The line-251 interrupt plays the table. `MB` tunes (the
  two after a hit) play on while the game goes on, as on the IBM; `MF` tunes
  (the new game's and the goal's) make `SYS PT,TU` wait until they finish.
  `ML` notes change pitch without releasing the gate, so they run together.
- A key pressed during a tune stops it after the current note and is left
  for the screen to act on, as on the Apple port. On the hit screen ("MATHTEST
  passed!") the tune plays once, and any key continues. It starts once the
  screen is drawn: the C64 draws it in a moment, so this sounds the same as
  the IBM, whose tune played in the background while it drew.
- `SOUND 0,...` clicks: a light thump built like a SID drum (`SYS CL`).
  Voice 3 is its snap: noise (frequency `$30`) through the SID's lowpass
  filter (cutoff `$10` of `$FF`, keeping only the low rumble), attack 0,
  decay 1 (about 24 ms) and sustain 0, so it fades by itself. Voice 2 is
  its body, asked for to make it louder: a triangle, unfiltered, from
  `$0A00` (147 Hz on PAL) falling `$0200` (29 Hz) every frame until it
  would reach 0, with decay 3 (72 ms) and its release the same, so the
  gate's end after 2 frames doesn't cut its tail. A tone at a low pitch
  puts all its power where the ear and the filter keep it, so it's far
  punchier than a second noise (which gave only about 1.4 times). The
  settings are in memory (36917-36925, below), chosen by ear in `SNDTEST`.
  An entry that uses voice 2 (the bell) stops the drum's fall.
- Checked in VICE with watchpoints on the SID's frequency and gate
  registers, logging the cycle count: tune 1's notes and gaps (0.426, 0.060,
  0.140, 0.020, 0.279, 0.040, 0.439 s against 0.438, 0.062, 0.125, 0.018,
  0.292, 0.042, 0.438) come within a frame, tune 4 takes 4.47 s (4.5), tune
  2 1.08 s (1.083). A background tune isn't stopped by a key the program
  reads straight away, since the player only sees keys still waiting.

## Keyboard

- `INKEY$` becomes `GET A$`. Shifted letters come back as 193-218: subtract
  128 to fold them to 65-90, as the Apple port's `GOSUB 30` uppercases.
- The C64 has no ESC key. Use the **<-** key (top left of the keyboard,
  where ESC sits on a PC; `GET` returns `CHR$(95)`). Prompts spell it `<-`
  in the font, as in "Press <- to quit." The Apple port left its "Press ESC"
  prompts out for room; the C64 has the IBM's 25 rows, so they come back.
- As on the Apple port: any key but <- fires the missile (the IBM used the
  space bar), and on the title D starts the demonstration, Q quits and any
  other key goes to the options menu.
- Optionally disable RUN/STOP in the release (`POKE 808,239`). RUN/STOP plus
  RESTORE resets the VIC and the IRQ vector, which ends the game.

## Timing

- Delays: `SYS` wait for T hundredths of a second, counted in frames from
  `TI`, ending early on a key (keyboard buffer count at `$C6`), like the
  Apple's `CALL 4614`. Counting frames is exact; counting cycles isn't on
  the C64, because the VIC steals cycles on badlines and for sprites.
- Keep the Apple port's conventions: an IBM `FOR D = 1 TO N` delay is about
  N milliseconds; the answer timer gives 1 second a count when fast and 2
  when slow.
- The game loop: `SYS GF` starts each of the IBM's three frames per target
  step on a frame tick, 12/300 second after the last (location 36916): 2
  frames on PAL, 2 or 3 on NTSC, 25 game frames a second on both. Sprites
  then move in the bottom border, unseen. Measured in VICE: the game, title
  and demo loops hold that pace (2.0-2.1 frames on PAL, 2.3-2.5 on NTSC). The
  BASIC between frames must stay under about a frame: `GOSUB 30` (`GET` and
  its string work) every frame took two, so the loops `PEEK` the keyboard
  buffer first and only `GET` when a key is there. Tune 36916 by playing.
- Start from the Apple port's play-tested pace: the fired missile climbs 5
  pixels a frame (`MS`, the IBM's was 3); on the title it sits on the pad
  for about 10 seconds (250 game frames), flashing red and green every frame
  as the IBM's loop did (the Apple flashed every quarter second; changed in
  play-testing), then rises 4 pixels a frame; the pause after "Correct!" is 0.8 seconds. The Apple's limit of
  `MS` <= 6 came from its page flipping and doesn't apply here.
- A miss comes one step higher than on the IBM (`BY > 9 - MS`), as on the
  Apple port.
- `RANDOMIZE TIMER`: `X = RND(-TI)` after the first key wait.

## Memory map

The VIC uses bank 2 (`$8000-$BFFF`): `POKE 56576,(PEEK(56576) AND 252) OR 1`.

| Address | Use |
|---|---|
| `$0801-$7FFF` | `MATHTEST` (BASIC) with its variables and strings; MEMTOP set to `$8000` (`POKE 55,0: POKE 56,128: CLR`) |
| `$8000-$83E7` | Screen; sprite pointers at `$83F8-$83FF` (`POKE 648,128` points the KERNAL at it) |
| `$8400-$85FF` | Sprite images |
| `$8800-$8FFF` | Charset B (`$D018` = `$02`) |
| `$9000-$9FFF` | MATHLIB code and the note table (3192 bytes). The interrupt reads the table, so it's here rather than under BASIC ROM. The CPU sees RAM here; the VIC sees the character ROM, which it never shows in this layout |
| `$A000-$A7FF` | Charset A (`$D018` = `$08`), in RAM under BASIC ROM. It's loaded there and never read back by the CPU |
| `$A800-$BFFF` | MATHLIB data, in RAM under BASIC ROM: the sprite images (`$A800`, 256 bytes), the art steps (`$A900`, 1.4 KB). MATHLIB switches BASIC ROM out while it reads them (bit 0 of location 1); the interrupt only uses the KERNAL and MATHLIB, so it's safe meanwhile |
| `$C000-$C167` | The strip's codes while `SYS SB` makes them |
| `$C168-$CFFF` | Free |

`MATHLIB` is one file loaded from `$9000` to the end of its data (now
`$AE86`, 31 blocks). The game loads it itself in
its first line with the usual idiom,
`1 IF LD = 0 THEN LD = 1: LOAD "MATHLIB",8,1`: a `LOAD` from a running
program restarts it from the top with variables kept. MEMTOP must drop to
`$8000` before any string is made, since `$9000` is inside the default string
area. (`CHARTEST` does this and has been run.)

A real 1541 takes several seconds over `MATHLIB`'s 25 blocks, so show a
LOADING message with a bar first, on the normal screen, as the Apple port's
`HELLO` does: filled when `MATHTEST` starts, after `MATHLIB` loads, and when
set-up is done.

## Machine-language routines (MATHLIB)

Arguments are read after `SYS` with the BASIC ROM's own parser, as the
Apple port does with `CALL`: `CHKCOM` `$AEFD`, `FRMNUM` `$AD8A`, `GETADR`
`$B7F7`, `GETBYT` `$B79E`, `FRMEVL` `$AD9E`, `FRESTR` `$B6A3`. A jump table
at `$9000` keeps the addresses fixed.

`mathtest.bas` calls them through variables made at set-up, as the Apple
port does (`CALL PS,6,3,"Correct!"`): `SYS PS,6,3,"Correct!"` reads better
than `SYS 36870,...`, and BASIC finds a variable faster than it reads a
number. Keep the Apple's names where the routine is the same (`PS` text,
`FI` fill, `SN` sound, `WT` wait).

| Call | Name | Does |
|---|---|---|
| `SYS 36864` | | Init: bank 2, multicolor mode, colors, a clear screen, the raster interrupts (split off). Done |
| `SYS 36867` | | Exit: the normal screen and interrupt back, for `END`. Done |
| `SYS 36870,R,C,S$` | `PS` | Text at row R, column C (1-based, as `GOSUB 9000`): code = ASCII - 32, color RAM from location 36912 (white). Never scrolls; stops at the end of the screen. Spaces write blank cells, as the Apple's `PS` does (the IBM skipped them); the score line uses that, with a space at each end to frame it in black on the green ground. In the strip while the split is on: cell by cell, see "Charset B". Done |
| `SYS 36873,X1,Y1,X2,Y2,C` | `FI` | Fill: the IBM's `LINE (X1,Y1)-(X2,Y2),C,BF` on whole cells, solid in IBM color C or blank for 0. `CLS` is `SYS FI,0,0,319,199,0`; the wipe after a hit is the IBM's own bands. Done |
| `SYS 36876,N` | `AR` | Art: replay line-art step N (above). Done |
| `SYS 36879,T` | `WT` | Wait T hundredths of a second, or until a key is waiting (`$C6`). It counts frames: 6/300 s each on PAL, 5/300 on NTSC, set by init from location `$02A6`. Done |
| `SYS 36882` | `WO` | Go on with the last wait for the time it has left, after a key that doesn't end it (the answer timer reads a wrong digit and keeps counting, as the IBM does). Done |
| `SYS 36891` | `SB` | Split on: rows 0-8 become the strip, showing what was drawn there (see "Charset B"). The title, game and demo TEST screens call it once drawn. Done |
| `SYS 36894` | `SL` | Split off: the strip blank, charset A everywhere. Done |
| `SYS 36885,X,YB,M` | `GS` | Sprites: pointers and colors for the target (0-1) and missile (2-3), the missile at IBM x X (162 in the game, 156 on the title) with its trail down to IBM y YB, then `$D015` = M (15 game, 12 title). Done |
| `SYS 36888,L,BY` | `GF` | Game frame: wait for the next frame tick (above), then the target to IBM x L, the missile to IBM y BY, its color flipped, its trail drawn down from BY + 27, in the window in rows 1-8 while the split is on. Done |
| `SYS 36897,X0,Y0,X1,Y1,C` | `LN` | Line: the IBM's `LINE (X0,Y0)-(X1,Y1),C` in fat pixels (Bresenham), into the window, clipped to it. The starbursts (`GOSUB 80`) are 30 of these. Done |
| `SYS 36900,N` | `SN` | Sound effect N (1-4), waited for. Done |
| `SYS 36903,N` | `PT` | Tune N (1-4): 1 and 4 waited for, 2 and 3 in the background; a key waiting stops it after the note. Done |
| `SYS 36906` | `CL` | Click: a thump, a drum's: lowpassed noise on voice 3, a falling low triangle on voice 2 (settings at 36917-36925). Done |

The jump table has room for 16 entries (`$9000-$902F`); after it, BASIC can
`PEEK` and `POKE`:

| Location | Holds |
|---|---|
| 36912 (`$9030`) | Text color for `PS` (a color RAM value) |
| 36913 (`$9031`) | `$D018` for rows 0-8, written every frame |
| 36914 (`$9032`) | `$D018` for rows 9-24; equal to 36913 while the split is off |
| 36915 (`$9033`) | Frame counter, one count a frame |
| 36916 (`$9034`) | Length of a game frame for `GF`, in 1/300 second (12) |
| 36917 (`$9035`) | Click: filter cutoff, `$D416` (16) |
| 36918 (`$9036`) | Click: noise frequency, `$D40F` (48) |
| 36919 (`$9037`) | Click: attack/decay, `$D413` (1) |
| 36920 (`$9038`) | Click: waveform, `$D412` without the gate (128, noise) |
| 36921 (`$9039`) | Click: resonance and filter routing, `$D417` (4: voice 3 filtered, no resonance; add 2 to filter voice 2) |
| 36922 (`$903A`) | Click: voice 2's waveform (16, triangle; 0 silent) |
| 36923 (`$903B`) | Click: voice 2's starting frequency, high byte (10) |
| 36924 (`$903C`) | Click: voice 2's attack/decay, its release the same (3) |
| 36925 (`$903D`) | Click: voice 2's fall a frame, high byte (2) |

## IBM to C64

| IBM (GW-BASIC, CGA 320x200) | C64 |
|---|---|
| X and Y coordinates | Unchanged; snapped to cells where within a pixel or two |
| Text rows 1-25, `GOSUB 9000` | Rows 1-25; `SYS PS,R,C,S$` |
| Font from `SMCHARST.DAT` | Charset A, all 8 columns |
| `LINE ... ,BF` | Fixed art: art steps. At run time (`CLS`, the wipe): `SYS FI,X1,Y1,X2,Y2,C` with solid or blank characters |
| `LINE ... ,B` and other line art | Art steps, `SYS AR,N`: the IBM's commands drawn at build time and cut into characters |
| Logo, lines 190-270 and `GET`/`PUT ... LG` | Hi-res characters in A, part of the art steps; on the title, B's static codes and window once the split is on |
| `PUT ... ,T,XOR` (target) | Two sprites |
| `PUT ... ,BM` (missile) | Two sprites, color flashing; trail in characters and window |
| Starburst lines | Line `SYS` into the window, under the raster split |
| `CIRCLE` | Left out |
| `COLOR C` flashes (3010-3030) | `$D021` |
| Goal border cycling (3150) | `$D023` for that screen's inner box |
| `CLS` | `SYS FI,0,0,319,199,0`; split off |
| `INKEY$` | `GET A$`, uppercased |
| ESC | The <- key |
| `SOUND`, `PLAY` | SID; `MB` tunes in the background |
| `RANDOMIZE TIMER` | `RND(-TI)` |
| `STR$` leading space | Same on the C64; no change needed (the Apple port had to add it back) |
| `ON ERROR` (font file missing) | Dropped: the font is in MATHLIB |

## Build

Python 3 only, as for the Apple port: `python3 tools/build.py` writes
`Math1_C64.d64`. It holds `MATHTEST` (first, so autostart finds it),
`CHARTEST`, `ARTTEST`, `SNDTEST` and `MATHLIB`.

| Tool | Status |
|---|---|
| `asm6502.py` | Done: the Apple port's, imported from `../Math1_Apple2/tools`. Note `>A-B` is the high byte of A-B; `>A - >B` isn't understood |
| Font conversion | Done: `convert_font` in `tools/build.py`, all 8 columns, code = ASCII - 32 |
| `tools/cbmbasic.py` | Done: BASIC V2 tokenizer, following the ROM's rules (spaces kept, keywords found inside names); `detokenize` lists a program back and checks its line links |
| `tools/d64.py` | Done: D64 writer, and a reader the build uses to check the image. `c1541 -validate` passes |
| `tools/art.py` | Done: each screen's line art from the IBM's `LINE` commands, as charset A codes and MATHLIB's art steps (see "Charset A"); `tools/build.py` adds the trail characters and the sprite images. The strip needs no build work: `SYS SB` makes it from what's on the screen |
| `tools/tunes.py` | Done: the four `PLAY` strings and four `SOUND` effects as MATHLIB's note table, PAL and NTSC (`python3 tools/tunes.py` lists the notes) |
| Name check | Done: `cbmbasic.variables` lists a program's variables; the build stops on two names BASIC would take as one (`TR` and `TRY`) or a name starting with the reserved `TI` or `ST` |

Source rules for the tokenizer: keywords and variable names in uppercase;
text in quotes, after `REM` and after `DATA` is stored as written, so
strings keep ASCII lowercase for MATHLIB's text, which draws ASCII.

### Testing in VICE

`brew install vice` gives `x64sc`, `c1541` and `petcat`. To run a build
and save a screenshot without touching it:

    x64sc -default -pal -warp -limitcycles 40000000 \
          -exitscreenshot shot.png -autostart Math1_C64.d64

To play it at normal speed with quick disk loading, turn the drive's
hardware emulation off and VICE's own disk device on (without
`-trapdevice8`, the game's `LOAD "MATHLIB"` says DEVICE NOT PRESENT):

    x64sc -default -pal +drive8truedrive -trapdevice8 -autostart Math1_C64.d64

Use `-ntsc` for NTSC. To type into a program, attach the disk and use the
keyboard buffer instead of autostart. Keys go in lowercase (uppercase types
shifted keys), `\n` is RETURN and `_` is the <- key:

    x64sc -default -ntsc -warp -limitcycles 60000000 -exitscreenshot shot.png \
          -8 Math1_C64.d64 -keybuf 'load"chartest",8\nrun\na'

VICE won't overwrite an existing screenshot: delete it first, or a stale
image is easy to mistake for a new result. `-limitcycles` ends the run with
an error status, so don't chain runs with `&&`. Run one VICE at a time on
the same disk image.

To play through the game, start VICE with `-remotemonitor` and drive it over
127.0.0.1:6510: `keybuf x` types (no quotes; a lone space is trimmed, so use
another key for "any key"), `m 0039 003a` reads the BASIC line running, `m
8000 83e7` reads the screen, `screenshot "name.png" 2` saves one, and `warp
off` gives real time after a warped load. Wait until the program reaches its
key loop before typing: the screens flush the buffer (`POKE KB,0`) once they're
drawn, so a key typed while one draws is lost, as on the real machine. The
emulator runs on between connections, so do a timed sequence in one session.
Turn warp off as soon as the program is past its loader (`m 0039 003a` gives
65280 in direct mode, before `RUN`), or warp runs through the title's 10
seconds before a poll sees it. The monitor stops the emulator while it
answers, so measure speeds against `TI` (`m 00a0 00a2`), not the wall clock.

`ARTTEST` keys: 1-8 show the title, options, question, TEST ground, passed,
goal (cycling its border), demonstration and quit screens; 9 is the split
test; any key returns to the menu, which shows the frame counter; <- quits.

`SNDTEST` keys: 1-4 play the tunes, 5-8 the effects, C clicks; <- quits.
It lists the click's nine settings with the keys beside each: Q/A cutoff,
W/S noise frequency, E/D noise decay, R noise waveform, T/G resonance, V
drum waveform (off, triangle, saw, pulse, noise), Y/H drum pitch, U/J drum
decay, I/K drum fall; F puts voice 2 through the filter or not. Each change
clicks, and the values shown are the `POKE`s to bake into `mathlib.s`.
Load it with `LOAD "SNDTEST",8` and `RUN`, or autostart
`Math1_C64.d64:sndtest`.

## Order of work

1. Tools: tokenizer, D64 writer, font conversion. A test program that
   installs MATHLIB and shows the character set (like `HRCGTEST`). Done.
2. MATHLIB core: init, text, fill, art; interrupts with the split off;
   `tools/art.py`. A test program, `ARTTEST`, that shows each screen. Done.
3. The still screens: options, question, passed, goal, quit, demo text.
   Done: `mathtest.bas`, with stubs for the sound (step 6) and a TEST
   placeholder (step 4).
4. Sprites and the game loop: target, missile, trail in rows 9-24, timing,
   keys. Done.
5. The split: TEST screen first (empty strip, burst, "Missed!"), then the
   title (logo, author line, TEST stacks). Done. The burst takes about 1.6
   seconds (30 lines, mostly BASIC's `RND` and argument parsing).
6. Sound: SID, `PLAY` tables, background tunes. Done.
7. Play and tune in VICE on PAL and NTSC; write `README.md` in the Apple
   port's style, replacing this plan, with a "How this port came about"
   section like the Apple README's.

## Risks and open questions

- **Split timing** is the one cycle-sensitive part. If sprite DMA on lines
  121-122 pushes the write out of its window, fall back to a stable-raster
  (double-interrupt) handler.
- **Charset B is full on the title**: 232 window codes plus about 21 static
  codes. Anything more in rows 0-8 there has to go in the window.
- **BASIC speed**: C64 BASIC is about as fast as Applesoft, but sprites
  remove the Apple's `XDRAW`s and page flips, so the game loop should have
  room. Measure early (step 4). Apply what the Apple port learned: make the
  game loop's variables first (BASIC searches variables in the order they
  were made), pass variables rather than number constants to `SYS`, and
  skip the key and hit checks when they can't apply.
- **BASIC's traps**: only the first two letters of a variable name count
  (the IBM's `TR` and `TRY` would be the same variable), and keywords are
  found inside names. The Apple port's names already avoid both, but the C64
  has keywords Applesoft lacks (`GO`, and `TI` and `ST` are reserved), so
  add a check to `cbmbasic.py` that lists every variable name and flags
  clashes.

## From the Apple port

Changes made while playing the Apple port, after this plan was first
written, that the C64 takes too (most come with its BASIC):

| Apple change | On the C64 |
|---|---|
| Any key but ESC fires the missile | Any key but <- |
| Title: any key other than D and Q goes to the options | Same |
| Missile climbs one more step before a miss (`BY > 9 - MS`) | Same |
| Pause after "Correct!" cut from 1.8 to 0.8 seconds | Same |
| Score line padded with a space at each end | Same; spaces write blank cells |
| Hit screen drawn before its tune; the tune plays once; any key continues | The tune plays in the background as the screen is drawn, as on the IBM; once; any key continues |
| A key stops a tune after the current note, and is left for the screen | Same, in MATHLIB's tune player |
| Tunes worked out ahead of time into `DATA`, not parsed at start-up | Worked out by the build into MATHLIB tables |
| Routines called through variables (`PS`, `FI`, `SN`, `RS`, `WT`, `CL`); game loop variables made first | Same, with `SYS` |
| `HELLO` shows a LOADING bar | `MATHTEST` shows one while `MATHLIB` loads |
| Pages cleared before they're shown, so an old game page doesn't flash | Not needed: no page flipping. The split's enter and leave order does the same job for the strip |

## Decisions

- IBM brown is white (text and line art).
- The <- key stands in for ESC.
- The title adds "The C64 Version" under the author line, as the Apple port
  adds "The Apple II Version" (`GOSUB 9000` row 6, column 13).
- Both PAL and NTSC are supported: delays, the game's pace, the split's cycle
  timing and SID frequencies all read the PAL flag at `$02A6`.
- The hit screen's tune starts once the screen is drawn (it draws fast
  enough that this matches the IBM's background tune).
