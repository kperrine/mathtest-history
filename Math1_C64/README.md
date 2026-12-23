# Mathtest 1 for the Commodore 64

A port of [Version 1](../MATH1) to the Commodore 64. The whole game is
ported to Commodore BASIC V2 with a machine-language library: title screen,
options, multiplication and division problems, blasting the TEST, the
demonstration and the quit screens, with sound on the SID. It runs on PAL
and NTSC machines, and has been played and tuned in the
[VICE](https://vice-emu.sourceforge.io/) emulator along the way.

Version 1.1, in progress, keeps Version 1's game and borrows from later
Mathtests: first, [Version 2.01](../MATH201S)'s rocket and its smoke trail
in place of Version 1's flashing block and red trail, the rocket in the
colors of [Version 3.0](../MATH30S)'s EGA art and its smoke in cyan. The
MATHTEST logo is now drawn with double-wide strokes, and the title reads
"Version 1.1". Each starburst comes with 3.0's full-screen flash and its
rumble, and its jagged explosion flickers where the TEST (or, on the
title, the rocket) was, and the smoke trail is wiped away as on 3.0. The
rocket roars as it climbs, the sound dulling and fading with height. "Be
prepared for the TEST" plays 3.0's music for it, two notes taking turns as
3.0 faked a chord on the PC speaker. The starbursts are light red, the
title's launch pad green and its TEST stacks cyan.

## How this port came about

Kenneth Perrine started Mathtest in middle school on an IBM PC. After the
[Apple II port](../Math1_Apple2) was done, he wanted Mathtest on the
Commodore 64 too: a machine that sits at the forefront of retro computing
today, with a large community still playing, building hardware and writing
software for it. The port was made in 2026, with the help of
[Claude Code](https://claude.com/claude-code), Anthropic's AI coding
assistant.

The work was again a conversation over many rounds. It began with a
question of feasibility: how many of the C64's 256 characters would the
Mathtest font leave spare for line art? Kenneth then asked whether
characters could be double-wide and suggested that, with a raster
interrupt, the logo and the starburst could be drawn in double-wide pixels
with no real drawback. That became the port's design: multicolor
characters, with a second character set under a raster split for the top
of the screen. He also made the other design calls:
- white for the IBM's brown, as on the Apple;
- the <- key, top left where a PC has ESC, in place of ESC;
- "The C64 Version" under the author line on the title;
- support for both PAL and NTSC machines.

He played each build in VICE and reported what he saw and heard: the
missile on the pad flashing too slowly, a trail that stopped short of the
top of the screen, a trail a pixel wider above the split than below it, an
outline that should sit flush with the box beside it. The sound was tuned
by ear the same way. The click became a light thump and then a small drum.
The "Correct!" beep became a bell, from a classic ring-modulation example
he brought, taken up an octave and made louder. The square-wave tunes were
given an envelope that eases off after the first strike. Each report drove
the next round of changes.

Claude Code wrote the code and the tools: the BASIC port, by way of the
Apple port's Applesoft, which had already dealt with the traps the two
Microsoft BASICs share; `MATHLIB`, the 6502 library behind it; and the
Python tools that build the disk. Unlike on the Apple port, it could run
the machine itself. It installed VICE and drove it through VICE's remote
monitor to check its work:
- it played through the game by typing into the keyboard buffer, and read
  the screen back from memory to see where the program was;
- it measured screenshots pixel by pixel: the width of the missile's trail
  on every line, and the split for stray lines with sprites crossing it;
- it set watchpoints on the SID's registers and timed each note and gap
  against the machine's cycle counter;
- it read a voice's envelope back from the SID to check how a sound fades;
- it measured the game loop's pace in frames on PAL and NTSC.

Its runs were silent, though. How the sounds actually sounded, and how the
game felt to play, came from Kenneth's runs.

## Files

| File | What it is |
|---|---|
| `mathtest.bas` | The game, in BASIC V2. Line numbers follow `../MATH1/MATH.BAS` where they can |
| `mathlib.s` | `MATHLIB`: text, fill, line art, waits, sprites, the game frame, the raster split, lines, and the SID player (6502 assembly) |
| `chartest.bas` | Character set test: the font in text and multicolor cells, and the codes `GET` returns |
| `arttest.bas` | Line art test: each screen's art and text, and the split's timing |
| `sndtest.bas` | Sound test: each tune and effect, and the click's settings to tune by ear |
| `tools/build.py` | Builds everything into `Math1_C64.d64` |
| `tools/art.py` | Each screen's line art, from the IBM's `LINE` commands, as characters |
| `tools/tunes.py` | The `PLAY` tunes and `SOUND` effects as `MATHLIB`'s note table (`python3 tools/tunes.py` lists the notes) |
| `tools/cbmbasic.py` | BASIC V2 tokenizer, with a check of variable names |
| `tools/d64.py` | D64 disk image writer and reader |
| `Math1_C64.d64` | The built disk: `MATHTEST`, `CHARTEST`, `ARTTEST`, `SNDTEST`, `MATHLIB` |

The build needs only Python 3, and uses the Apple port's 6502 assembler
(`../Math1_Apple2/tools/asm6502.py`):

    python3 tools/build.py

The font comes straight from `../MATH1/SMCHARST.DAT`, all 8 columns of it.
The C64's screen is 320x200 like the IBM's CGA screen, and its 40x25 grid
of 8x8 characters is the grid the IBM drew text on, so the IBM's
coordinates carry over unscaled. `tools/cbmbasic.py` follows the ROM's own
rules (keywords are found even inside names), and the build stops on two
variable names BASIC would take as one, such as `TR` and `TRY`, or on a
name starting with the reserved `TI` or `ST`.

## Running it

`MATHTEST` is the first file on the disk, so `LOAD "*",8` and `RUN` start
it, as does autostarting the disk in an emulator. It shows a loading bar
and loads `MATHLIB` itself. In VICE, for normal speed with quick disk
loading:

    x64sc -default -pal +drive8truedrive -trapdevice8 -autostart Math1_C64.d64

Use `-ntsc` for an NTSC machine. Without `-trapdevice8`, VICE's own disk
device is off and the game's `LOAD "MATHLIB"` says DEVICE NOT PRESENT. In
VICE's usual keymap the <- key is ~ (Shift+`) or End.

## How the port maps the IBM version

| IBM (GW-BASIC, CGA 320x200) | C64 (BASIC V2, multicolor text 320x200) |
|---|---|
| X and Y coordinates | Unchanged; snapped to character cells where within a pixel or two |
| Colors 1, 2, 3 (green, red, brown) | Green, red, white |
| Font from `SMCHARST.DAT`, `GOSUB 9000` | Characters in RAM; `SYS PS,R,C,S$` |
| `LINE ... ,B` and other line art | Drawn by the build from the IBM's own commands and cut into characters; `SYS AR,N` |
| `LINE ... ,BF` at run time (`CLS`, the wipe) | `SYS FI,X1,Y1,X2,Y2,C` on whole cells |
| `PUT ... ,T,XOR` (the target) | Two sprites |
| `PUT ... ,BM` (the missile) | Version 2.01's rocket instead: five sprites, with its smoke trail in characters (below) |
| Starburst lines | `SYS LN,...` into a small bitmap made of characters, under a raster split |
| `CIRCLE` | Left out, as on the Apple |
| `COLOR` flashes, goal border cycling | The background and multicolor registers |
| `CLS` | `GOSUB 20`: sprites and the split off, then a fill |
| `INKEY$` | `GOSUB 30`: `GET`, uppercased |
| ESC | The <- key; "Press <- to quit" |
| `SOUND F,D` / `PLAY` | The SID; the `PLAY` tunes worked out by the build into a note table, played by the interrupt; `MB` tunes play on in the background, as on the IBM |
| `SOUND 0,...` (clicks) | A short drum on the SID; the countdown's, a metronome's tick |
| `RANDOMIZE TIMER` | `RND(-TI)` after the first key wait |
| `STR$` leading space | The same; nothing to change |
| `ON ERROR` (font file missing) | Dropped: the font is in `MATHLIB` |

The program flow comes from the Apple port, with the changes made while
playing it: any key but <- fires the missile, on the title D starts the
demonstration, Q quits and any other key goes to the options; the missile
climbs one step higher before a miss; the pause after "Correct!" is 0.8
seconds; a key stops a tune after its note. What the Apple left out or
moved only for its smaller screen comes back, such as the "Press <- to
quit" prompts on the 25th row.

## The screen

The whole game runs in text mode with multicolor characters on. Each cell
is either hi-res (one color, 8 pixels across) or multicolor (two-wide
pixels in the background and three colors), chosen by its color RAM. Text
is hi-res white. Line art with more than one color in a cell is
multicolor, set up so that every multicolor cell can show the IBM's
green, red and white: pattern `01` is green, `10` white and `11` red.
In Version 1.1 the starbursts take pattern `10` and turn it light red
(`POKE 53283,10`, undone by each new screen): the title and the TEST
ground have no multicolor art in white, and light red (10), like the
grays, can't be a hi-res cell's color, since bit 3 of color RAM marks a
cell multicolor.

**Line art from the IBM's own commands.** `tools/art.py` holds each
screen's `LINE` commands from `MATH.BAS` as steps, in the order the IBM drew
them. The build replays each step on a model of the CGA screen and turns
every cell it changed into a character: blank, a hi-res character where
the cell has one color (so 1-pixel lines keep their place), or a
multicolor one. Identical cells share a character. `MATHLIB` replays a step
as runs of characters. Character set A ends up with the font (95), a solid
block, 108 pieces of line art and 32 for the rocket's smoke trail: 236 of
256. The logo is drawn as on the IBM, then drawn again a pixel to the
right, so its strokes are two pixels wide (Version 1.1).

**Snapping to cells.** Most IBM boxes sit within a pixel of the 8-pixel
grid; those were moved onto it, so the options screen's thick red borders
are whole solid cells, and its outline comes down a pixel to sit flush
with the box beside it. In multicolor cells, vertical lines are two pixels
wide on even x.

### The top strip and the raster split

The starbursts are the one thing characters can't hold: 30 random lines
across the top of the screen. On the title and the TEST screens a raster
interrupt gives rows 0-8 a second character set, B. Most of it, 232
characters, is laid out once on rows 1-8, columns 6-34, numbered column by
column, so the characters' bytes form an ordinary bitmap ("the window")
that lines are plotted into in fat pixels. The other 24 are handed out as
needed for what's already drawn in the strip outside the window (the
logo's top row, the green blocks, the tops of the title's TEST stacks,
"Missed!").

`SYS SB` turns the split on over a screen already drawn: it copies what
rows 0-8 show into set B, so nothing changes on screen, then switches
during the bottom border. Text, fills and the rocket's smoke go into the
window while the split is on. A plotted line writes its pixel's color
rather than ORing it in, so a green line crossing the white logo stays
green.

The interrupt comes twice a frame. Line 251, in the bottom border, sets the
top character set, steps the sound and then runs the KERNAL's usual handler
(keyboard, `TI`). Line 120 waits for line 122 and switches to set A in the
gap between row 8's last character fetch and row 9's first. While sprites
cross the split, the video chip stops the CPU to read them: sprites 0-2 at
the end of each line, 3-7 at the start. So the rocket's lower 10 rows, three
sprites side by side, are sprites 0-2, read at the end of line 122 after
row 8's last fetch. As sprites 3, 4 and 6 they had been read at the start of
lines 122 and 123, and pushed the switch past row 9's first fetch, leaving a
stray pixel line. Checked in VICE on PAL and NTSC with ARTTEST's split test
(set B filled with solid blocks, so a late or early switch shows): no stray
line with the rocket's sprites across the split in every way they can be.

## Sprites and the game loop

The TEST target is two sprites made from the font's T, E, S, T.

**The rocket** is Version 2.01's, read by the build straight from
`../MATH201S/MATHTEST.DAT`. That file is a `BLOAD` image of 2.01's integer
arrays, laid end to end in the order its `DIM` statements give them, so
the rocket (`rc`) and the smoke puff (`rt`) are found by counting the
arrays before them; each is a `GET` image. The rocket is 26x31 pixels in
CGA red, brown and green; here it takes the colors Version 3.0 gave it in
EGA (its `putsh` shape 7): a red body, a light red stripe and nozzle, and
light gray fins. Only the two end pixels of its base
lie outside its middle 24 columns, a sprite's width, so those are dropped.
It's five sprites, one color each, so every pixel is exact: the body, the
stripe and nozzle over it, and the fins, each layer split into
rows 0-20 and 21-30. A single multicolor sprite would have taken only two,
but its double-wide pixels made the small rocket blocky. With the target's
two, that's seven of the eight sprites.

On the title the rocket sits on the pad for about 10 seconds, shaking a
pixel left and right every half second as on 2.01 (`POKE 36926`), then
climbs 4 pixels a frame. In the game it climbs 5.

**The smoke trail.** 2.01 XORs its puff, six dots in 11x4 pixels, just
under the rocket each time it climbs 3 pixels, at a random 1-6 pixels
across. Here `SYS GF` does the same in machine language for each 3 pixels
the rocket has climbed since the last frame. Below the split the dots go
into the trail's 32 characters: two columns of rows 9-24, each cell its own
character, given out the first time a dot lands in it (with what the cell
showed copied in), so the dots are single pixels. They are cyan: 3.0
made the smoke light gray, but the C64's grays (11, 12, 15) would make a
cell multicolor and its dots two pixels wide, since bit 3 of color RAM
marks a multicolor cell; a hi-res cell has only colors 0-7. The color is
`POKE 36927` (0-7). The rocket's left edge is
placed so the trail's 15-pixel width fills exactly those two columns: x 154
in the game, centered where Version 1's block was, and x 146 on the title.
Above the split the dots go into the window, whose cells are made hi-res
for them, so they stay single pixels there too (in cells of white text the
dots are white). A starburst crossing them
later makes those cells multicolor again, but by then the rocket has gone:
its sprites are turned off as the starburst begins (the target's stay on in
the game until the wipe). A hi-res cell a starburst crosses (smoke, text,
the logo) becomes multicolor with its pixels in pattern `11` and its own
color kept in color RAM, so it keeps its color, only in fat pixels.

**The flash.** Version 3.0 flashed the whole screen at each explosion by
changing the EGA palette's background: dark gray, light gray, white, light
gray, dark gray, back to black, in a little over half a second. Here
`SYS FX,S` does the same with the background and border registers
(`$D021`, `$D020`), on the C64's dark gray (11), light gray (15) and white.
The interrupt at line 251 steps through them, below the last text row, so a
color never changes partway down the screen, and `SYS FX` returns at once:
the starburst draws while the screen flashes.

**The explosion.** 3.0 XORed its jagged explosion (shape 9, which is also
2.01's `ex` array, 25x32 in one color) over the TEST when it was hit, then
flashed copies of it 0-2 pixels across and 1-4 down, ten times in about
0.15 second, and erased the area. Here it's two sprites in light red,
built from 2.01's data like the rocket (only its leftmost column, a single
pixel, is dropped), on sprites 0 and 1, free once the rocket is hidden.
`SYS FX,S,X,Y` adds it: the interrupt shows it on alternate frames, each
time a pixel or two off, for 12 frames (`POKE 36932`), then turns its
sprites off. The TEST stays on through the starburst (3.0 erased it), and
goes with the wipe of the screen after. On the title it flickers where the
rocket was, before the starburst at the nose.

**The wipe.** As the TEST explodes, 3.0 blanked the smoke trail from the
bottom up in 14-pixel bands. `SYS FX,S,X,Y,W` does the same: below the
split the trail's own characters lose 12 pixel lines a frame (`POKE
36933`), from its lowest line, y `W` (183 in the game and demo, 131 on the
title), up; at the split, the smoke above goes at once.
There each window cell in the trail's columns still hi-res in the smoke's
color is blanked, and in one a starburst has already crossed, only the
pattern-`11` pairs go: the smoke's, kept in its color when the cell was
made multicolor. The starburst's own pixels are pattern `10`. Dots that
fell in white text went in white, and the wipe can't tell them from the
text, so the title prints its two lines under the logo again as the wipe
begins (the game's trail crosses no text).

`SYS GF,L,BY` is one game frame: it waits for the frame tick 12/300 second
after the last, then moves the target and the rocket and puffs its smoke. That is 25 game frames a second on
PAL and NTSC alike, and the sprites move during the bottom border, unseen.
The BASIC between frames has to stay within about a frame, so the loops
check the keyboard buffer with `PEEK` and only call `GET` when a key is
waiting. Measured in VICE, the game, title and demo loops keep that pace.

Waits count frames (6/300 second on PAL, 5/300 on NTSC), so they're exact
on both. Counting cycles, as the Apple port does, isn't exact on the C64:
the video chip steals cycles for badlines and sprites.

## Sound

`tools/tunes.py` turns the IBM's four `PLAY` strings and four `SOUND`
effects into one note table: for each note a SID frequency for PAL and for
NTSC, and its time on and the gap after it. Nothing is parsed at start-up
(the Apple port learned that parsing in BASIC took seconds). The line-251
interrupt plays the table, so the two tunes after a hit play on while the
game continues, as `PLAY "MB"` did on the IBM; the new game's and the
goal's tunes are waited for. Checked with watchpoints on the SID, the
notes and gaps come within a frame of the table.

The sounds were then tuned by ear:
- **The tunes and low effects** are a square wave, like the PC speaker,
  that strikes at full volume and eases to two-thirds over about 2/3
  second. No single SID decay rate takes that long, so the interrupt
  switches from a faster rate to a slower one 0.15 second in.
- **"Correct!"** is a bell. Voice 1's triangle wave is ring-modulated by
  voice 3, which gives the clashing overtones of struck metal, at 3848 Hz:
  the SID's top note on PAL, a quarter-semitone short of the octave asked
  for. Voice 2 adds a plain triangle at the same pitch to make it louder;
  the volume was already full, and ring modulation can't be doubled, since
  each voice can only be modulated by the one before it.
- **The clicks** of the starbursts (`SOUND 0` on the IBM) are a light drum:
  filtered noise on voice 3 for the snap, and on voice 2 a low triangle
  falling in pitch each frame for the body.
- **The countdown's tick** (Version 1.1) is a clock's or metronome's
  instead: the same routine with its own nine settings (`SYS CL,1`), a
  6 ms snap of high noise, unfiltered, with a 1.8 kHz triangle that rises
  in 8 ms and dies in 24, about 26 ms in all. The triangle's attack goes
  at its decay's rate: at a faster attack the tone came 32 ms after the
  snap (the SID's ADSR delay, below).
- **The rumble** under the flash (Version 1.1) follows 3.0's. Its PC
  speaker played notes 1/291 second long, 40-140 Hz, each followed by an
  inaudible 32767 Hz one: rising through the dark gray, at random through
  the light gray, rising through the white, steady, then falling. Voice 1
  follows the same course, but where a single SID note would hold still,
  the interrupt changes it twice a frame (at the bottom and at the split):
  a new frequency with a random part, a new pulse width, and a waveform
  that can differ between the two updates. By default a narrow pulse
  alternates with noise. A tune stops it, and it stops a tune.
- **The rocket's roar** (Version 1.1, new to this port) is noise on voice 3
  through the low-pass filter, from liftoff. Each game frame (`SYS GF`)
  sets it by the rocket's height: the cutoff falls 1 step for each 2
  pixels climbed, so the roar dulls, and the sustain level 1 for each 10,
  so it fades, to 2/15 of full at the top of a game launch; lowering the
  sustain while a note holds makes the SID fade to it at the decay rate,
  smoothly. Recorded from VICE with a step of 12 (tuned to 10 by ear
  since), a game launch fell about 15 dB and from about 2.5 kHz to 0.5 kHz
  in its 1.1 seconds.
  It plays on the title at half volume (each sustain level halved, `S` =
  2 to `SYS GS`), in the demo, and in the game when sound is on, and stops
  at the explosion, at a tune or effect (a miss), or at a new screen.
- **"Be prepared for the TEST"** (tune 1) is, as an experiment, 3.0's
  "Prepare for the TEST!" music instead of Version 1's four notes. 3.0
  faked a chord on the PC speaker by swapping two notes every 27 ms: a
  bass and a treble (C3 and C4, C3 and D4, B-flat2 and E-flat4, B-flat2
  and C4, A-flat2 and F-sharp4, G2 and G4), each pair for 0.22 to 0.88
  second, 3.3 seconds in all. Here the two notes take turns a frame each
  (20 ms on PAL, 17 on NTSC), the bass on voice 1 and the treble on voice
  2: each is struck for its frame and released through the other's, so it
  keeps the speaker's chop but softer, each note's tail sounding under the
  next. The release (`POKE 36940`, 3: 72 ms) sets how much: 0 chops as
  the speaker did, higher blurs toward a held chord. The attack goes at
  the same rate. With a faster attack than release, notes went missing
  for 100-200 ms at a time: a voice struck again during its release found
  the envelope's rate counter past the attack's period and waited for it
  to count all the way round, up to 33 ms (the SID's ADSR delay), more
  than the note. At one rate that can't happen. Each new pair of notes
  is struck at full volume and fades to half in about half a second, a
  step of the SID's master volume each 70 ms (`POKE 36941`, in 1/300 s;
  0 for none) down to 8 of 15 (`POKE 36942`), so the long pairs settle
  and the next one stands out; the notes, each struck every other frame,
  can't fade by their own envelopes. `POKE 36939,0` brings back
  Version 1's tune.

`SNDTEST` lists the click's nine settings (filter cutoff, noise pitch and
decay, waveforms, resonance, the drum's pitch, decay and fall) and the
rumble's four (its two waveforms, pulse width, sustain and release), with
keys to change each and hear the result; its second page has the roar's
five, with a test launch, and tune 1's four; its third, the tick's nine.
The values it shows are the `POKE`s
below.

## Machine-language routines (MATHLIB)

`MATHLIB` is loaded at `$9000`. Its routines read their arguments after
`SYS` with the BASIC ROM's own parser, as the Apple port's do after `CALL`,
so any expressions work as arguments. A jump table keeps their addresses
fixed. `mathtest.bas` calls them through variables set up at lines
9004-9014, so its code reads `SYS PS,6,3,"Correct!"`; BASIC also finds a
variable faster than it reads a number.

| Call | Name in `mathtest.bas` | Does |
|---|---|---|
| `SYS 36864` | | Set up: video bank 2, multicolor mode, colors, a clear screen, the raster interrupt, the SID |
| `SYS 36867` | `XT` | Back to the normal C64 screen and interrupt, before `END` |
| `SYS 36870,R,C,S$` | `PS` | Text at row `R` (1-25), column `C` (1-40) in the Mathtest font. Spaces blank their cells |
| `SYS 36873,X1,Y1,X2,Y2,C` | `FI` | Fill the cells covering the rectangle, solid in IBM color `C` or blank for 0 |
| `SYS 36876,N` | `AR` | Draw line-art step `N` (the build lists them) |
| `SYS 36879,T` | `WT` | Wait `T` hundredths of a second, or until a key is waiting (it's left to read) |
| `SYS 36882` | `WO` | Go on with the last wait for the time it had left |
| `SYS 36885,X,Y0,M[,S]` | `GS` | Set up the rocket (sprites 0-4) with its left edge at IBM x `X` (154 in the game, 146 on the title) and its top starting at y `Y0`, and the target (5-6); clear the smoke trail. `M` is the sprite enable mask (127 game, 31 title). With `S` the rocket roars once it leaves `Y0`: 1 at full volume, 2 at half |
| `SYS 36888,L,BY` | `GF` | A game frame: the target to x `L`, the rocket's top to y `BY`, smoke puffed for each 3 pixels it has climbed |
| `SYS 36891` | `SB` | Split on: rows 0-8 become the top strip |
| `SYS 36894` | `SL` | Split off |
| `SYS 36897,X0,Y0,X1,Y1,C` | `LN` | The IBM's `LINE (X0,Y0)-(X1,Y1),C`, into the window |
| `SYS 36900,N` | `SN` | Sound effect `N` (1-4), waited for |
| `SYS 36903,N` | `PT` | Tune `N` (1-4): 1 and 4 waited for, 2 and 3 in the background. A key waiting stops it after the note |
| `SYS 36906[,T]` | `CL` | Click; with `T` = 1, the countdown's tick |
| `SYS 36909,S[,X,Y[,W]]` | `FX` | Version 3.0's screen flash, with its rumble if `S` is 1; with `X`, `Y`, its explosion there; with `W`, the smoke trail wiped from y `W` up. Returns at once |

After the jump table, BASIC can `PEEK` and `POKE`:

| Location | Holds |
|---|---|
| 36912 | Text color for `PS` (a color RAM value; 1, white) |
| 36913 | The top character set (`$D018`), written every frame |
| 36914 | The bottom character set; equal to 36913 while the split is off |
| 36915 | Frame counter |
| 36916 | Length of a game frame, in 1/300 second (12) |
| 36917 | Click: filter cutoff (16) |
| 36918 | Click: noise frequency, high byte (48) |
| 36919 | Click: noise attack/decay (1) |
| 36920 | Click: noise waveform (128) |
| 36921 | Click: resonance and filtered voices (4: voice 3; add 2 for voice 2) |
| 36922 | Click: the drum's waveform (16, triangle; 0 for none) |
| 36923 | Click: the drum's starting frequency, high byte (10, 147 Hz on PAL) |
| 36924 | Click: the drum's attack/decay, its release the same (3) |
| 36925 | Click: the drum's fall each frame, high byte (2) |
| 36926 | Added to the rocket's x: the title shakes it with 0 and 1 |
| 36927 | The smoke trail's color, 0-7 (3, cyan) |
| 36928 | Rumble: voice 1's waveform at each frame's update ($40 pulse) |
| 36929 | Rumble: its waveform at the mid-frame update ($80 noise; 0 the same) |
| 36930 | Rumble: pulse width, high nibble (2) |
| 36931 | Rumble: sustain and release ($F8: its tail after the flash) |
| 36932 | The explosion's length in frames (12), shown on every other one |
| 36933 | The smoke wipe's speed, pixel lines a frame (12) |
| 36934 | Launch: the noise's frequency, high byte ($28) |
| 36935 | Launch: the filter cutoff at liftoff, high byte ($50); it falls 1 for each 2 pixels climbed, to 4 |
| 36936 | Launch: resonance, high nibble ($40) |
| 36937 | Launch: attack and decay ($58: 56 ms, 300 ms; the decay smooths the fade) |
| 36938 | Launch: pixels climbed for each step down in volume (10; 0, none) |
| 36939 | Tune 1: 1 plays 3.0's "Prepare for the TEST!" music, 0 Version 1's tune |
| 36940 | Tune 1 by way of 3.0: each note's release (3), sounding under the next; its attack the same |
| 36941 | Tune 1 by way of 3.0: 1/300 s for each step its volume fades (21; 0, none) |
| 36942 | Tune 1 by way of 3.0: the volume it fades to, of 15 (8) |
| 36943-36951 | The tick: as 36917-36925 (16, 224, 0, 128, 0, 16, 120, 17, 0) |

## Memory map

The video chip uses bank 2, `$8000-$BFFF`.

| Address | Use |
|---|---|
| `$0801-$7FFF` | `MATHTEST` (about 11.5 KB) with its variables and strings, kept below `$8000` (`POKE 55,0: POKE 56,128: CLR`) |
| `$8000-$83FF` | Screen and sprite pointers |
| `$8400-$863F` | Sprite images: the rocket (5), the target (2), the explosion (2) |
| `$8640-$87DF` | The note table, then tune 1's trill (`$87A0`). The interrupt plays them, so they can't be under the BASIC ROM |
| `$8800-$8FFF` | Character set B, for the top strip |
| `$9000-$9F0B` | `MATHLIB`'s code |
| `$A000-$A7FF` | Character set A, in the RAM under the BASIC ROM, which the video chip sees and the CPU never reads back |
| `$A800-$B5F9` | `MATHLIB`'s data under the BASIC ROM, read with the ROM switched out: the sprite images and note table (`$A800`, copied to `$8400-$87FF` at set-up), the line-art steps (`$AC00`) and the code for `$C400` (`$B200`) |
| `$C000-$C167` | The strip's characters while `SYS SB` makes them |
| `$C400-$C7F9` | `MATHLIB`'s flash, explosion, wipe and tune 1's trill, copied here at set-up when `$9000-$9FFF` filled up. The interrupt runs them, so they can't be under the BASIC ROM |

`MATHLIB` is one file, `$9000-$B5F9`. The game loads it from its first
lines with `LOAD "MATHLIB",8,1`: a `LOAD` from a running program starts it
again from the top with its variables kept, and `LD` says it's done. The
string area must drop below `$8000` before any string is made, since
`$9000` is inside BASIC's usual memory.

## Testing in VICE

`brew install vice` gives `x64sc`, `c1541` and `petcat`. To run a build and
save a screenshot without touching it:

    x64sc -default -pal -warp -limitcycles 40000000 \
          -exitscreenshot shot.png -autostart Math1_C64.d64

VICE won't overwrite an existing screenshot, so delete it first. To play
through the game from a script, start VICE with `-remotemonitor` and talk
to it on 127.0.0.1:6510: `keybuf x` types, `m 0039 003a` reads the BASIC
line running, `m 8000 83e7` reads the screen, `screenshot "name.png" 2`
saves one, and `warp off` gives real time after a warped load. The screens
clear the keyboard buffer once they're drawn, so wait for a screen's key
loop before typing. With `-sounddev dummy` (silent) the SID's envelope
reads back as 0, so checking how a sound fades needs sound on, sent to a
file: `-sound -sounddev wav -soundarg out.wav`.

The test programs on the disk:
- `CHARTEST`: the character set, and the code of each key pressed.
- `ARTTEST`: keys 1-8 show the title, options, question, TEST ground,
  passed, goal, demonstration and quit screens; 9 tests the split.
- `SNDTEST`: keys 1-4 play the tunes, 5-8 the effects, C clicks. Q/A, W/S,
  E/D, R, T/G, V, Y/H, U/J and I/K change the click's settings and F filters
  the drum or not. X flashes the screen with its rumble; Z, B, O/L and N/M
  change the rumble's settings. P turns to page 2, the launch's roar: Q/A,
  W/S, E/D, R/F and T/G change its settings and L flies a test launch; Y/H
  and U/J set tune 1's (3.0's or Version 1's, and the release), I/K and
  O/L its fade, each change playing it. P again turns to page 3, the tick,
  with the click's keys, each change ticking. Space ticks on any page.

<- quits each of them.
