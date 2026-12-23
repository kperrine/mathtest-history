; MATHLIB: machine language for the C64 port of Mathtest 1.
;
; Loaded at $9000; charset A follows at $A000 and data at $A800 (see
; README.md, "Memory map"). The jump table keeps each entry at a fixed
; address for SYS. Arguments after SYS are read with the BASIC ROM's own
; parser, so any expressions work.
;
;   SYS 36864           Init: video bank 2, screen at $8000, charset A,
;                       multicolor mode, the game's colors, a clear screen,
;                       and the raster interrupts
;   SYS 36867           Exit: back to the normal C64 screen and interrupt
;   SYS 36870,R,C,S$    Text: S$ at row R (1-25), column C (1-40), as the
;                       IBM's GOSUB 9000. Codes are ASCII - 32; spaces write
;                       blank cells; other characters are skipped. Color RAM
;                       gets the text color (location 36912, white). Runs on
;                       into the next row; stops at the end of the screen
;   SYS 36873,X1,Y1,X2,Y2,C
;                       Fill: the IBM's LINE (X1,Y1)-(X2,Y2),C,BF on cells:
;                       every cell the rectangle touches becomes solid in
;                       IBM color C (1 green, 2 red, 3 white) or blank (0)
;   SYS 36876,N         Art: replay step N of the screens' line art
;                       (tools/art.py)
;   SYS 36879,T         Wait: T hundredths of a second (0-65535), or until a
;                       key is waiting (left for GET: PEEK(198) > 0 tells)
;   SYS 36882           Wait on: go on with a wait a key cut short, for the
;                       time it had left
;   SYS 36885,X,Y0,M[,S]
;                       Sprites: set up Mathtest 2.01's rocket (sprites
;                       0-4) with its left edge at IBM x X (154 game, 146
;                       title) and its top starting at IBM y Y0, and the TEST
;                       target (5-6), and clear the rocket's smoke trail; M
;                       is the enable mask for $D015 (127 game, 31 title, 0
;                       none). With S, the rocket roars once it leaves Y0:
;                       noise on voice 3 through the low-pass filter, duller
;                       and quieter the higher it is (36934-36938); S = 1 at
;                       full volume, 2 at half, 3 at a quarter
;   SYS 36888,L,BY      Game frame: wait for the next frame tick (location
;                       36916), then put the target at IBM x L and the
;                       rocket's top at IBM y BY, and puff smoke below it for
;                       each 3 pixels it has climbed, as 2.01 does
;   SYS 36891           Split on: rows 0-8 become the strip, in charset B,
;                       showing what was drawn there: window cells (rows
;                       1-8, columns 6-34) as pixels, the rest as static
;                       codes. Text, fill and the trail then draw into it
;   SYS 36894           Split off: blank the strip, charset A everywhere
;   SYS 36897,X0,Y0,X1,Y1,C
;                       Line: the IBM's LINE (X0,Y0)-(X1,Y1),C in fat
;                       pixels (2 wide), into the window; the rest is cut
;   SYS 36900,N         Sound effect N (1-4: the IBM's SOUND 700,5; 37,14;
;                       37,4; 37,8), waiting until it's done
;   SYS 36903,N         Tune N (1-4, the IBM's PLAY strings): tunes 1 and 4
;                       (MF) are waited for, 2 and 3 (MB) play on while the
;                       program goes on. A key that's waiting stops a tune
;                       after the note playing, and is left for GET. Tune 1
;                       is Mathtest 3.0's version while 36939 is 1 (Trill)
;   SYS 36906[,T]       Click (the IBM's SOUND 0,...): a light thump, a drum's:
;                       noise on voice 3 through the low-pass filter, and a
;                       low tone on voice 2 falling in pitch (36917-36925).
;                       With T = 1, the countdown's tick instead, a
;                       metronome's, from the same kind of settings at
;                       36943-36951
;   SYS 36909,S[,X,Y[,W]]
;                       Flash: Mathtest 3.0's screen flash, the background
;                       and border through dark gray, light gray, white,
;                       light gray, dark gray and back, about 0.6 second;
;                       with S = 1, its rumble on voice 1 (36928-36931).
;                       With X and Y, also 3.0's jagged explosion (shape 9,
;                       2.01's ex) in sprites 0-1, its left edge at IBM x X
;                       (0-228) and its top at y Y, flickering on and off a
;                       frame at a time, a pixel or two off each time, for
;                       36932 frames; then it goes off. With W
;                       (1-199), the smoke trail is wiped from IBM y W (its
;                       lowest line) up to the split, then above it at once.
;                       Returns at once: the interrupt runs it
;
; Locations BASIC may read or set:
;   36912 ($9030)  text color for SYS 36870 (C64 color RAM value)
;   36913 ($9031)  $D018 for rows 0-8 (the strip), set each frame
;   36914 ($9032)  $D018 for rows 9-24; equal to 36913 when the split is off
;   36915 ($9033)  frame counter, counts up every frame
;   36916 ($9034)  game frame length for SYS 36888, in 1/300 second
;   36917 ($9035)  click: filter cutoff (high byte, $D416)
;   36918 ($9036)  click: voice 3's frequency (high byte; for noise, its color)
;   36919 ($9037)  click: voice 3's attack and decay (sustain 0: it fades)
;   36920 ($9038)  click: voice 3's waveform ($80 noise, $10 triangle, ...)
;   36921 ($9039)  click: $D417, resonance (high nibble) and which voices are
;                  filtered (4 voice 3, 2 voice 2)
;   36922 ($903A)  click: voice 2's waveform ($10 triangle, ...; 0 silent)
;   36923 ($903B)  click: voice 2's starting frequency (high byte)
;   36924 ($903C)  click: voice 2's attack and decay (its release the same)
;   36925 ($903D)  click: voice 2's fall, taken off its frequency (high
;                  byte) each frame until it would reach 0
;   36926 ($903E)  added to the rocket's x: 0 or 1 shakes it on the title's
;                  pad, as 2.01 does
;   36927 ($903F)  the smoke trail's color, 0-7 (3, cyan): a hi-res cell's
;                  color RAM, so its dots stay one pixel wide
;   36928 ($9040)  rumble: voice 1's waveform at each frame's update ($40
;                  pulse, $80 noise, $20 sawtooth, $10 triangle)
;   36929 ($9041)  rumble: its waveform at the mid-frame update (0: the same)
;   36930 ($9042)  rumble: pulse width, high nibble (0-15; 8 is square)
;   36931 ($9043)  rumble: sustain and release, as $D406 (the release is
;                  its tail once the flash ends)
;   36932 ($9044)  the explosion's length in frames (12): on, off, on, ...
;   36933 ($9045)  the smoke wipe's speed, pixel lines a frame (12)
;   36934 ($9046)  launch: voice 3's noise frequency (high byte)
;   36935 ($9047)  launch: the filter cutoff at liftoff (high byte); it
;                  falls 1 for each 2 pixels climbed, to 4 at least
;   36936 ($9048)  launch: resonance (high nibble of $D417)
;   36937 ($9049)  launch: voice 3's attack and decay (the decay smooths
;                  each step down in volume)
;   36938 ($904A)  launch: pixels climbed for each step down in volume,
;                  from 15 (0: none)
;   36939 ($904B)  tune 1: 1 plays Mathtest 3.0's "Prepare for the TEST!",
;                  its two notes taking turns a frame each on voices 1 and
;                  2; 0 plays Version 1's PLAY tune
;   36940 ($904C)  tune 1 by way of 3.0: the release of each note (0-15),
;                  sounding under the next: 0 chops as the PC speaker did;
;                  the attack is at the same rate
;   36941 ($904D)  tune 1 by way of 3.0: each new pair of notes struck at
;                  full volume, then fading a step each this many 1/300 s
;                  (21: 70 ms; 0: no fade) ...
;   36942 ($904E)  ... down to this volume (8: half)
;   36943-36951 ($904F-$9057)  the tick's settings, as 36917-36925
;
; Waits count frames: 6/300 second on PAL (50 a second), 5/300 on NTSC
; (60 a second), so a wait is exact to a frame on either.
;
; Built by tools/build.py with ../Math1_Apple2/tools/asm6502.py.

        .org $9000

; Memory (README.md, "Memory map")
SCREEN  = $8000         ; screen in bank 2
COLRAM  = $D800         ; color RAM
D018_A  = $08           ; $D018: screen $8000, charset A at $A000
SPRDAT  = $A800         ; sprite images and the note table (tools/build.py),
                        ; under BASIC ROM: 4 pages, copied to SPRITES
ARTDAT  = $AC00         ; art steps, in RAM under BASIC ROM
SPRITES = $8400         ; sprite images in bank 2: pointers 16-22
TUNES   = $8640         ; the note table (tools/tunes.py), copied with them
TRDAT   = $87A0         ; tune 1's trill (tools/tunes.py), the same way
TRCNT   = TRDAT         ;   its segments,
TRUN    = TRDAT+1       ;   each one's pairs,
TRFRQ   = TRDAT+16      ;   each one's frequencies: bass, treble; PAL, NTSC
TRUNIT  = 66            ; a pair, 8 of 3.0's notes: 66/300 second
HICODE  = $C400         ; the flash, explosion, wipe and trill code: 4 pages,
HIDAT   = $B200         ;   kept at HIDAT under BASIC ROM, copied up at set-up
EXPTR   = SPRIMG + 7    ; the explosion's two images: pointers 23-24
CHARB   = $8800         ; charset B: the window, codes 0-231, then static
CHARA   = $A000         ; charset A, under BASIC ROM
D018_B  = $02           ; $D018: screen $8000, charset B at $8800
STATIC  = 232           ; charset B's static codes: 232-255
NSTAT   = 24
STATB   = $8F40         ; glyph of static code 232: $8800 + 232 * 8
WINCOL  = 6             ; the window's first column; it runs to 34
WINFX0  = 24            ; the window in fat pixels: 24 (x 48) to
WINFX1  = 140           ;   139 (x 279), past the end
CODEBUF = $C000         ; the strip's new codes while the split comes on
MCRED   = $0A           ; color RAM: multicolor, red for pattern 11
SPRPTR  = SCREEN + $3F8 ; sprite pointers
SPRIMG  = 16            ; pointer to $8400: ($8400 - $8000) / 64

; Characters (tools/art.py)
SOLID   = 95            ; hi-res $FF
TRAIL   = 224           ; smoke trail: 32 codes, 2 columns of rows 9-24
TRAILG  = $A700         ; their glyphs: CHARA + TRAIL * 8

; Colors (README.md, "The screen")
BLACK   = 0
WHITE   = 1             ; IBM brown
RED     = 2
GREEN   = 5
CYAN    = 3
DKGRAY  = 11
LTRED   = 10
LTGRAY  = 15

; VIC-II, CIAs and the processor port
BORDER  = $D020
BGCOL0  = $D021         ; pattern 00, every cell's background
BGCOL1  = $D022         ; multicolor pattern 01
BGCOL2  = $D023         ; multicolor pattern 10
VMCSB   = $D018         ; screen and charset addresses
SP0X    = $D000         ; sprite N: X at $D000 + 2N, Y at $D001 + 2N
MSIGX   = $D010         ; bit 8 of each sprite's X
SPENA   = $D015         ; sprite enables
YXPAND  = $D017
SPBGPR  = $D01B         ; sprite behind characters
SPMC    = $D01C         ; sprite multicolor
XXPAND  = $D01D
SP0COL  = $D027         ; sprite N's color at $D027 + N
SCROLX  = $D016         ; bit 4: multicolor mode
SCROLY  = $D011         ; bit 7: bit 8 of the raster compare
RASTER  = $D012         ; raster line; raster compare when written
VICIRQ  = $D019         ; interrupt flags, cleared by writing 1s
IRQMSK  = $D01A         ; interrupt enables
CI1ICR  = $DC0D         ; CIA 1 interrupt control
CI2PRA  = $DD00         ; bits 0-1: video bank, inverted
R6510   = $01           ; bit 0: BASIC ROM in
SID     = $D400         ; voice 1: tunes and effects; voice 3: clicks
FRELO1  = SID
FRELO2  = SID+7
FREHI1  = SID+1
PWLO1   = SID+2
PWHI1   = SID+3
VCREG1  = SID+4         ; $41 pulse with the gate on, $40 off
ATDCY1  = SID+5
SUREL1  = SID+6
FREHI2  = SID+8
PWHI2   = SID+10
VCREG2  = SID+11        ; the click's second voice
ATDCY2  = SID+12
SUREL2  = SID+13
FRELO3  = SID+14
FREHI3  = SID+15
VCREG3  = SID+18        ; $81 noise with the gate on, $80 off
ATDCY3  = SID+19
SUREL3  = SID+20
PWLO3   = SID+16
PWHI3   = SID+17
CUTLO   = SID+21        ; filter cutoff, low 3 bits
CUTHI   = SID+22        ; filter cutoff, high 8 bits
RESFLT  = SID+23        ; resonance, and which voices are filtered
SIGVOL  = SID+24        ; volume; bit 4: low-pass

; KERNAL and BASIC ROM
CINV    = $0314         ; IRQ vector
IRQKEY  = $EA31         ; the KERNAL's IRQ: clock, keyboard, then IRQEND
IRQEND  = $EA81         ; restore registers and RTI
HIBASE  = $0288         ; high byte of the screen the KERNAL prints to
MODE    = $0291         ; $80: SHIFT + C= may not switch charsets
CLRSCR  = $E544         ; clear the screen at HIBASE
CHKCOM  = $AEFD         ; require a comma and step past it
CHRGOT  = $0079         ; the character BASIC's text pointer is at
FRMNUM  = $AD8A         ; evaluate a numeric expression into FAC
GETADR  = $B7F7         ; FAC to 0-65535 in LINNUM
GETBYT  = $B79E         ; evaluate an expression 0-255 into X
FRMEVL  = $AD9E         ; evaluate any expression
FRESTR  = $B6A3         ; FAC string: A = length, INDEX = address
LINNUM  = $14
INDEX   = $22           ; BASIC temporary pointer, also ours during a SYS

; Zero page ($FB-$FE are free under BASIC)
NDX     = $C6           ; keys waiting in the keyboard buffer
PALNTS  = $02A6         ; 1 on PAL, 0 on NTSC
PTR     = $FB           ; into the screen
CPTR    = $FD           ; into color RAM
GPTR    = $57           ; a glyph to copy (BASIC's math work space, free
BPTR    = $59           ;   during a SYS once its arguments are read);
BUFP    = $5B           ;   into charset B; into CODEBUF

; Raster lines (README.md, "The top strip and the raster split")
LINEBOT = 251           ; below the last text row: top charset, KERNAL work
LINETOP = 120           ; two lines before the switch at the end of line 122
LINESW  = 122           ; last pixel line of row 8

        JMP INIT        ; 36864
        JMP EXIT        ; 36867
        JMP TEXT        ; 36870
        JMP FILL        ; 36873
        JMP ART         ; 36876
        JMP WAIT        ; 36879
        JMP WAITON      ; 36882
        JMP SPRSET      ; 36885
        JMP FRAME       ; 36888
        JMP SPLITON     ; 36891
        JMP SPLITOFF    ; 36894
        JMP LINE        ; 36897
        JMP EFFECT      ; 36900
        JMP TUNE        ; 36903
        JMP CLICK       ; 36906
        JMP FLASH       ; 36909
TXTCOL: .byte WHITE     ; 36912
TOPCS:  .byte D018_A    ; 36913
BOTCS:  .byte D018_A    ; 36914
FRAMES: .byte 0         ; 36915
PERIOD: .byte 12        ; 36916: a game frame, in 1/300 second (25 a second)
CLKFC:  .byte $10       ; 36917: the click's cutoff (low: a thump)
CLKNF:  .byte $30       ; 36918: its frequency
CLKAD:  .byte $01       ; 36919: attack 2 ms, decay 24 ms
CLKWV:  .byte $80       ; 36920: noise
CLKFR:  .byte $04       ; 36921: no resonance; voice 3 filtered
CLK2W:  .byte $10       ; 36922: voice 2 a triangle, the drum's body
CLK2F:  .byte $0A       ; 36923: from $0A00, 147 Hz on PAL
CLK2A:  .byte $03       ; 36924: attack 2 ms, decay 72 ms
CLK2S:  .byte $02       ; 36925: falling $0200 (29 Hz) a frame
RDX:    .byte 0         ; 36926: added to the rocket's x (the title's shake)
SMOKE:  .byte CYAN      ; 36927: the smoke trail's color (0-7)
RMWVA:  .byte $40       ; 36928: rumble: a pulse at the frame's update,
RMWVB:  .byte $80       ; 36929: noise at the mid-frame one
RMPW:   .byte $02       ; 36930: a narrow pulse (1/8), buzzy as a speaker's
RMSR:   .byte $F8       ; 36931: full sustain, a 300 ms tail
EXFRMS: .byte 12        ; 36932: the explosion's frames, half of them shown
WPSPD:  .byte 12        ; 36933: the wipe's pixel lines a frame
LNFRQ:  .byte $28       ; 36934: launch: the noise's frequency
LNCUT:  .byte $50       ; 36935: its cutoff at liftoff
LNRES:  .byte $40       ; 36936: resonance
LNAD:   .byte $58       ; 36937: attack 56 ms, decay 300 ms
LNFADE: .byte 10        ; 36938: pixels a volume step
TRMODE: .byte 1         ; 36939: tune 1 as 3.0's trill
TRREL:  .byte 3         ; 36940: its rate: attack 24 ms, release 72 ms
TRVSTP: .byte 21        ; 36941: its fade: 1/300 s a volume step (0: none)
TRVLOW: .byte 8         ; 36942: the volume it fades to, from 15
TCKFC:  .byte $10       ; 36943-36951: the tick (SYS 36906,1), as 36917-
TCKNF:  .byte $E0       ;   36925: high noise, unfiltered, 6 ms, for its
TCKAD:  .byte $00       ;   edge; a 1.8 kHz triangle, 8 ms up, 24 down, for its tone
TCKWV:  .byte $80
TCKFR:  .byte $00
TCK2W:  .byte $10
TCK2F:  .byte $78
TCK2A:  .byte $11       ;   (attack at the decay's rate: no ADSR delay)
TCK2S:  .byte $00

; Work space
ROW:    .byte 0
COL:    .byte 0
LEN:    .byte 0
ROW2:   .byte 0
COL2:   .byte 0
CODE:   .byte 0
COLOR:  .byte 0
VERT:   .byte 0
LEFT:   .byte 0, 0, 0       ; wait time left, in 1/300 second
LASTF:  .byte 0             ; FRAMES when last counted
FRAMET: .byte 6             ; 1/300 seconds a frame: 6 PAL, 5 NTSC
PACEL:  .byte 0, 0          ; time to the next game frame, 1/300 s, signed
LASTP:  .byte 0             ; FRAMES at the last game frame
RX:     .byte 0, 0          ; the rocket's left edge, IBM x
TX:     .byte 0, 0          ; target's sprite x
BYV:    .byte 0             ; the rocket's top, IBM y
TRCOL:  .byte 0             ; the smoke trail's left column (it has two)
PUFFY:  .byte 0             ; the rocket's top at the next puff
PUFON:  .byte 0             ; 1 while there are puffs to come
SEED:   .byte 1             ; random puff offsets
PFX:    .byte 0             ; the puff's left and top
PFY:    .byte 0
PFI:    .byte 0             ; its dot
PX2:    .byte 0             ; a dot: IBM x, y, its bit, its trail code
PY2:    .byte 0
PFBIT:  .byte 0
PFCODE: .byte 0
SPLIT:  .byte 0             ; 1 while the split is on
SCOUNT: .byte 0             ; static codes given out
SMAP:   .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ; charset A code each
        .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ;   static code shows
ACODE:  .byte 0
NEWC:   .byte 0
TMP:    .byte 0
TMP2:   .byte 0
TMP3:   .byte 0
PX:     .byte 0             ; line: fat-pixel x (0-159), y, pattern bits
PY:     .byte 0
PATB:   .byte 0
LX1:    .byte 0
LY1:    .byte 0
DX:     .byte 0
DY:     .byte 0
SX:     .byte 0
SY:     .byte 0
ERR:    .byte 0
CNT:    .byte 0
LASTR:  .byte 0             ; the cell PLOT last made ready
LASTC:  .byte 0
PLAYNG: .byte 0             ; 1 while a tune or effect plays
PIDX:   .byte 0             ; its note playing (a note number)
PEND:   .byte 0             ; the number after its last note
PPHASE: .byte 0             ; 1 while the note sounds, 0 in the gap after it
PLEFT:  .byte 0, 0          ; time left in the note or gap, 1/300 s, signed
FOFF:   .byte 0             ; 0 on PAL, 2 on NTSC: which frequency to use
CLICKT: .byte 0             ; frames left in a click
PCTRL:  .byte $40           ; voice 1 waveform for the entry playing (gate off)
P2CTRL: .byte 0             ; voice 2's waveform with it, 0 if voice 2 rests
PAD1:   .byte 0             ; its attack/decay at each fresh gate
PAD2:   .byte 0             ; its decay from the knee on
PKNEE:  .byte 0             ; time from a fresh gate to the knee, 1/300 s; 0 none
KLEFT:  .byte 0             ; time left to the knee, 0 when past or none
C2FREQ: .byte 0             ; the click's voice 2 frequency (high byte)
C2SWP:  .byte 0             ; its fall a frame, 0 when done
CKFC:   .byte 0             ; the settings playing: the click's or the tick's
CKNF:   .byte 0
CKAD:   .byte 0
CKWV:   .byte 0
CKFR:   .byte 0
CK2W:   .byte 0
CK2F:   .byte 0
CK2A:   .byte 0
CK2S:   .byte 0
FXACT:  .byte 0             ; 1 while the screen flashes
FXSTEP: .byte 0             ; its step, 0-4
FXLEFT: .byte 0             ; time left in the step, 1/300 s
FXWANT: .byte 0             ; 1: the rumble starts with step 0
FXSND:  .byte 0             ; 1 while the rumble sounds
FXSAVB: .byte 0             ; the border and background to come back to
FXSAVG: .byte 0
RMF:    .byte 0, 0          ; the rumble's frequency before its randomness
RMW:    .byte 0             ; the waveform of this update
RSEED:  .byte $A5           ; the interrupt's own random numbers
EXLEFT: .byte 0             ; frames left in the explosion, 0 when none
LNEN:   .byte 0             ; the rocket roars when it climbs: 1 full, 2 half
LNON:   .byte 0             ; 1 while it roars
LNY0:   .byte 0             ; its top on the pad, IBM y
LNH:    .byte 0             ; pixels climbed
TRON:   .byte 0             ; 1 while the trill plays
TRSEG:  .byte 0             ; its segment
TRPH:   .byte 0             ; 1 when the bass sounded last
TRLEFT: .byte 0, 0          ; time left in the segment, 1/300 s
TRT:    .byte 0
TRVOL:  .byte 0             ; its volume, fading
TRVT:   .byte 0             ; time toward the next step, 1/300 s
EXX:    .byte 0             ; its left edge and top, IBM x and y
EXY:    .byte 0

NONE:   RTS

; ---------------------------------------------------------------- Init/Exit

INIT:   LDA #$80        ; SHIFT + C= would rewrite $D018: lock it
        STA MODE
        LDA CI2PRA      ; video bank 2: $8000-$BFFF (bits %01)
        AND #$FC
        ORA #$01
        STA CI2PRA
        LDA #>SCREEN
        STA HIBASE
        LDA #D018_A
        STA VMCSB
        STA TOPCS
        STA BOTCS
        LDA SCROLX
        ORA #$10
        STA SCROLX
        LDA #BLACK
        STA BORDER
        STA BGCOL0
        LDA #GREEN
        STA BGCOL1
        LDA #WHITE
        STA BGCOL2
        STA TXTCOL
        LDA #5          ; 1/300 second in a frame: 5 on NTSC, 6 on PAL
        CLC
        ADC PALNTS
        STA FRAMET
        LDA PALNTS      ; NTSC: the second frequency of each note
        EOR #1
        ASL A
        STA FOFF
        LDA #0
        STA SPENA
        STA SPLIT
        STA PLAYNG
        STA CLICKT
        STA FXACT
        STA FXSND
        STA EXLEFT
        STA WPON
        STA LNON
        STA LNEN
        STA TRON
        ; SID: voice 1 a 50% pulse, as the PC speaker's square wave, full
        ; sustain and the fastest attack and release (each entry sets its
        ; own); voices 3 and 2 the click, through the low-pass filter.
        STA PWLO1
        STA PWLO3
        STA ATDCY1
        STA FRELO3
        STA SUREL3
        STA SUREL2
        STA CUTLO
        LDA #$08
        STA PWHI1
        STA PWHI2
        STA PWHI3
        LDA #$F0
        STA SUREL1
        LDA #$40
        STA VCREG1
        STA PCTRL
        LDA #$80
        STA VCREG2
        STA VCREG3
        LDA #$1F
        STA SIGVOL
        ; Copy the sprite images and the note table to $8400-$87FF, BASIC
        ; ROM out while reading. The interrupt plays the table, so it can't
        ; stay under the ROM.
        LDA R6510
        PHA
        AND #$FE
        STA R6510
        LDX #0          ; 9 images and the table in 4 pages; the code
                        ; for $C400 in 4
SPCOPY: LDA SPRDAT,X
        STA SPRITES,X
        LDA SPRDAT+256,X
        STA SPRITES+256,X
        LDA SPRDAT+512,X
        STA SPRITES+512,X
        LDA SPRDAT+768,X
        STA SPRITES+768,X
        LDA HIDAT,X
        STA HICODE,X
        LDA HIDAT+256,X
        STA HICODE+256,X
        LDA HIDAT+512,X
        STA HICODE+512,X
        LDA HIDAT+768,X
        STA HICODE+768,X
        INX
        BNE SPCOPY
        PLA
        STA R6510
        ; Clear the screen to code 0 (the space) and color RAM to white,
        ; hi-res: 4 pages each ($8000-$83FF also clears the sprite pointers).
        LDA #<SCREEN
        STA PTR
        LDA #>SCREEN
        STA PTR+1
        LDA #<COLRAM
        STA CPTR
        LDA #>COLRAM
        STA CPTR+1
        LDX #4
        LDY #0
CLRLP:  LDA #0
        STA (PTR),Y
        LDA #WHITE
        STA (CPTR),Y
        INY
        BNE CLRLP
        INC PTR+1
        INC CPTR+1
        DEX
        BNE CLRLP
        ; Raster interrupts take over from CIA 1's timer: the one at
        ; LINEBOT runs the KERNAL's clock and keyboard once a frame.
        SEI
        LDA #$7F
        STA CI1ICR
        LDA CI1ICR      ; clear any CIA interrupt already waiting
        LDA #<IRQ
        STA CINV
        LDA #>IRQ
        STA CINV+1
        LDA #LINEBOT
        STA RASTER
        LDA SCROLY
        AND #$7F
        STA SCROLY
        LDA #$01
        STA IRQMSK
        STA VICIRQ
        CLI
        RTS

EXIT:   JSR SPLITOFF
        SEI
        LDA #0          ; silence
        STA PLAYNG
        STA SIGVOL
        STA RESFLT
        LDA #$40
        STA VCREG1
        LDA #$80
        STA VCREG2
        STA VCREG3
        LDA #0
        STA SPENA
        STA IRQMSK
        LDA #$01
        STA VICIRQ
        LDA #<IRQKEY
        STA CINV
        LDA #>IRQKEY
        STA CINV+1
        LDA #$81        ; CIA 1 timer A interrupt back on
        STA CI1ICR
        CLI
        LDA CI2PRA      ; video bank 0 (bits %11)
        ORA #$03
        STA CI2PRA
        LDA #$04        ; KERNAL screen back at $0400
        STA HIBASE
        LDA #$15        ; screen $0400, uppercase/graphics ROM charset
        STA VMCSB
        LDA SCROLX
        AND #$EF
        STA SCROLX
        LDA #14         ; light blue border on blue, as at power-up
        STA BORDER
        LDA #6
        STA BGCOL0
        LDA #0
        STA MODE
        LDA #14
        STA $0286       ; light blue text
        JMP CLRSCR

; ---------------------------------------------------------------- Interrupt
; The KERNAL has saved A, X and Y before jumping through CINV.

IRQ:    LDA VICIRQ
        AND #$01
        BNE IRQRAS
        JMP IRQEND      ; not ours (nothing else is enabled)
IRQRAS: STA VICIRQ
        LDA RASTER
        CMP #LINEBOT
        BCS IRQBOT
        ; Line LINETOP: wait for line LINESW to begin, then put charset A
        ; under rows 9-24 in that line's right border. The wait loop sees
        ; the new line within 7 cycles; the write lands 54-60 cycles into
        ; the line, after the last character fetch (cycle 54) and before
        ; row 9's first (line 123), on PAL (63 cycles) and NTSC (65).
        LDY #LINESW
        CPY RASTER
        LDA BOTCS
        BCC SWLATE      ; already past it (a late interrupt): switch now
SWWAIT: CPY RASTER
        BNE SWWAIT
        LDX #9          ; 2 + 9 * 5 - 1 = 46 cycles
SWDLY:  DEX
        BNE SWDLY
        NOP             ; 48
SWLATE: STA VMCSB
        LDA #LINEBOT
        STA RASTER
        LDA FXSND       ; the rumble's second update of the frame
        BEQ SWEND
        LDA RMWVB
        BNE SWRUM
        LDA RMWVA
SWRUM:  JSR RMUPD
SWEND:  JMP IRQEND
IRQBOT: LDA TOPCS       ; rows 0-8 of the next frame
        STA VMCSB
        LDA #LINETOP
        STA RASTER
        INC FRAMES
        JSR PLAYER
        JSR TRSTEP
        JSR FXFRM
        JSR EXSTEP
        JSR WPSTEP
        JMP IRQKEY

; ---------------------------------------------------------------- Arguments

ARGB:   JSR CHKCOM      ; ,expression 0-255: into A (and X)
        JSR GETBYT
        TXA
        RTS

ARGW:   JSR CHKCOM      ; ,expression 0-65535: into LINNUM
        JSR FRMNUM
        JMP GETADR

; PTR and CPTR at row A (0-24), column COL
SETPTR: TAX
        LDA COL
        CLC
        ADC ROWLO,X
        STA PTR
        STA CPTR
        LDA ROWHI,X
        ADC #0
        STA CPTR+1
        CLC
        ADC #>SCREEN
        STA PTR+1
        LDA CPTR+1
        ADC #>COLRAM
        STA CPTR+1
        RTS

; ---------------------------------------------------------------- Text

TEXT:   JSR ARGB
        STA ROW
        JSR ARGB
        STA COL
        JSR CHKCOM
        JSR FRMEVL
        JSR FRESTR      ; TYPE MISMATCH ERROR if not a string
        STA LEN
        DEC ROW         ; 1-based to 0-based; 0 becomes 255 and fails
        DEC COL
        LDA ROW
        CMP #25
        BCS TXDONE
        LDA COL
        CMP #40
        BCS TXDONE
        LDA SPLIT       ; in the strip: cell by cell (PUTA)
        BEQ TXFAST
        LDA ROW
        CMP #9
        BCC TXSTRIP
TXFAST: LDA ROW
        JSR SETPTR
        ; Cells left on the screen from here: 1000 - (PTR - SCREEN). Cut
        ; LEN to fit, so Y can index the string, screen and color RAM alike.
        SEC
        LDA #<1000
        SBC PTR
        TAX
        LDA #>1000
        SBC PTR+1
        CLC
        ADC #>SCREEN    ; high byte of 1000 - offset
        BNE TXLONG      ; 256 or more left: any string fits
        CPX LEN
        BCS TXLONG
        STX LEN
TXLONG: LDY #0
TXLP:   CPY LEN
        BEQ TXDONE
        LDA (INDEX),Y
        CMP #32
        BCC TXSKIP
        CMP #127
        BCS TXSKIP
        SBC #31         ; carry is clear here: A - 32
        STA (PTR),Y
        LDA TXTCOL
        STA (CPTR),Y
TXSKIP: INY
        BNE TXLP
TXDONE: RTS

; Text in the strip, which stops at its end (row 8, column 39).
TXSTRIP: LDA TXTCOL
        STA COLOR
        LDY #0
TSLP:   CPY LEN
        BEQ TXDONE
        LDA (INDEX),Y
        CMP #32
        BCC TSNEXT
        CMP #127
        BCS TSNEXT
        SBC #31         ; carry is clear: A - 32
        STA CODE
        TYA
        PHA
        JSR PUTA
        PLA
        TAY
TSNEXT: INY
        INC COL
        LDA COL
        CMP #40
        BCC TSLP
        LDA #0
        STA COL
        INC ROW
        LDA ROW
        CMP #9
        BCC TSLP
        RTS

; ---------------------------------------------------------------- Fill

FILL:   JSR ARGW        ; X1
        JSR X2COL
        STA COL
        JSR ARGW        ; Y1
        JSR Y2ROW
        STA ROW
        JSR ARGW        ; X2
        JSR X2COL
        STA COL2
        JSR ARGW        ; Y2
        JSR Y2ROW
        STA ROW2
        JSR ARGB        ; IBM color
        AND #3
        TAX
        LDA IBMCOL,X
        STA COLOR
        LDA #0
        CPX #0
        BEQ FLCODE
        LDA #SOLID
FLCODE: STA CODE
        LDA COL2        ; nothing to do if X2 < X1 or Y2 < Y1
        CMP COL
        BCC FLDONE
        SBC COL
        STA LEN         ; cells across, less one
        LDA ROW2
        CMP ROW
        BCC FLDONE
FLROW:  LDA SPLIT       ; in the strip: cell by cell (PUTA)
        BEQ FLFAST
        LDA ROW
        CMP #9
        BCS FLFAST
        LDA COL
        PHA
FLSCEL: JSR PUTA
        LDA COL
        CMP COL2
        BEQ FLSEND
        INC COL
        BNE FLSCEL
FLSEND: PLA
        STA COL
        JMP FLNEXT
FLFAST: LDA ROW
        JSR SETPTR
        LDY LEN
FLCELL: LDA CODE
        STA (PTR),Y
        LDA COLOR
        STA (CPTR),Y
        DEY
        BPL FLCELL
FLNEXT: LDA ROW
        CMP ROW2
        BEQ FLDONE
        INC ROW
        BNE FLROW
FLDONE: RTS

; LINNUM (0-65535) / 8, at most 39
X2COL:  LDA LINNUM+1
        LSR A
        STA LINNUM+1
        LDA LINNUM
        ROR A
        LSR LINNUM+1
        ROR A
        LSR LINNUM+1
        ROR A
        LDX LINNUM+1
        BNE X2MAX
        CMP #40
        BCC X2OK
X2MAX:  LDA #39
X2OK:   RTS

; LINNUM / 8, at most 24
Y2ROW:  JSR X2COL
        CMP #25
        BCC Y2OK
        LDA #24
Y2OK:   RTS

IBMCOL: .byte WHITE, GREEN, RED, WHITE  ; IBM 0 (blank cells), 1, 2, 3

; ---------------------------------------------------------------- Art
; Step N's runs: offset high (bit 6: down a column), offset low, length,
; code, color RAM; $80 ends the step. The data sits under BASIC ROM, so
; BASIC ROM is switched out while it's read (the interrupt only uses the
; KERNAL and this code).

ART:    JSR ARGB
        ASL A           ; table of 2-byte offsets from ARTDAT
        TAY
        LDA R6510
        PHA
        AND #$FE
        STA R6510
        LDA ARTDAT,Y
        CLC
        ADC #<ARTDAT
        STA INDEX
        LDA ARTDAT+1,Y
        ADC #>ARTDAT
        STA INDEX+1
ARRUN:  LDY #0
        LDA (INDEX),Y
        BMI ARDONE
        TAX             ; offset high and flag
        AND #$40
        STA VERT
        TXA
        AND #$03
        CLC
        ADC #>SCREEN
        STA PTR+1
        INY
        LDA (INDEX),Y
        STA PTR
        STA CPTR
        LDA PTR+1
        CLC
        ADC #>COLRAM-SCREEN
        STA CPTR+1
        INY
        LDA (INDEX),Y
        STA LEN
        INY
        LDA (INDEX),Y
        STA CODE
        INY
        LDA (INDEX),Y
        STA COLOR
        LDA INDEX       ; on to the next run
        CLC
        ADC #5
        STA INDEX
        BCC ARGO
        INC INDEX+1
ARGO:   LDA VERT
        BNE ARDOWN
        LDY LEN         ; across: cells LEN-1 down to 0
ARACR:  DEY
        LDA CODE
        STA (PTR),Y
        LDA COLOR
        STA (CPTR),Y
        CPY #0
        BNE ARACR
        BEQ ARRUN
ARDOWN: LDY #0          ; down a column: LEN cells, 40 apart
ARDLP:  LDA CODE
        STA (PTR),Y
        LDA COLOR
        STA (CPTR),Y
        LDA PTR
        CLC
        ADC #40
        STA PTR
        STA CPTR
        BCC ARDNXT
        INC PTR+1
        INC CPTR+1
ARDNXT: DEC LEN
        BNE ARDLP
        BEQ ARRUN
ARDONE: PLA
        STA R6510
        RTS

; ---------------------------------------------------------------- Wait

WAIT:   JSR ARGW        ; T hundredths: LEFT = 3 * T, in 1/300 second
        LDA LINNUM
        STA LEFT
        LDA LINNUM+1
        STA LEFT+1
        LDA #0
        STA LEFT+2
        LDX #2
WTMUL:  CLC
        LDA LEFT
        ADC LINNUM
        STA LEFT
        LDA LEFT+1
        ADC LINNUM+1
        STA LEFT+1
        LDA LEFT+2
        ADC #0
        STA LEFT+2
        DEX
        BNE WTMUL
WAITON: LDA FRAMES
        STA LASTF
WTLP:   LDA NDX         ; a key is waiting: stop, leave it for GET
        BNE WTDONE
        LDA LEFT
        ORA LEFT+1
        ORA LEFT+2
        BEQ WTDONE      ; time is up
        LDA FRAMES
        CMP LASTF
        BEQ WTLP
        STA LASTF       ; a frame has passed: count it off
        SEC
        LDA LEFT
        SBC FRAMET
        STA LEFT
        LDA LEFT+1
        SBC #0
        STA LEFT+1
        LDA LEFT+2
        SBC #0
        STA LEFT+2
        BCS WTLP
        LDA #0          ; less than a frame was left: done
        STA LEFT
        STA LEFT+1
        STA LEFT+2
WTDONE: RTS

; ---------------------------------------------------------------- Sprites

SPRSET: JSR LNSTOP
        LDA #0
        STA LNEN
        JSR ARGW        ; X: the rocket's left edge
        LDA LINNUM
        STA RX
        LDA LINNUM+1
        STA RX+1
        CLC             ; the smoke lands 6-20 pixels right of it: two
        LDA LINNUM      ; columns when X is 2 more than a multiple of 8
        ADC #6
        STA LINNUM
        LDA LINNUM+1
        ADC #0
        STA LINNUM+1
        JSR X2COL
        STA TRCOL
        JSR ARGB        ; Y0: the first puff comes 3 pixels up, as on 2.01
        STA LNY0
        SEC
        SBC #3
        STA PUFFY
        LDA #0
        ROL A           ; (none if Y0 < 3)
        STA PUFON
        JSR ARGB        ; M: enable mask, set last
        PHA
        LDA #0
        STA SPENA
        STA YXPAND
        STA XXPAND
        STA SPMC
        STA SPBGPR
        STA RDX
        STA WPON        ; (a wipe still going stops)
        TAX             ; the trail's characters blank (writes reach the
SCLR:   STA TRAILG,X    ; RAM under BASIC ROM)
        INX
        BNE SCLR
        LDA RASTER      ; a seed for the puffs
        ORA #1
        STA SEED
        LDX #6          ; pointers 16-22 ($8400-$85BF); off screen (y 0)
SSLP:   TXA
        CLC
        ADC #SPRIMG
        STA SPRPTR,X
        LDA SPRCOL,X
        STA SP0COL,X
        TXA
        ASL A
        TAY
        LDA #0
        STA SP0X+1,Y
        DEX
        BPL SSLP
        PLA
        STA SPENA
        JSR CHRGOT      ; S: the launch's sound
        CMP #$2C        ; ,
        BNE SSRTS
        JSR ARGB
        STA LNEN
SSRTS:  RTS

; Sprite colors: the rocket's lower 10 rows (stripe, fins, body), its upper
; 21 (stripe, body), then the target. The rocket's are Mathtest 3.0's EGA
; ones: 2.01's brown stripe light red, green fins light gray, body red. Lower
; numbers are in front, so the stripe and fins show over the body: each
; layer is hi-res, so the rocket is exactly 2.01's, less the two end pixels
; of its base (tools/build.py).
;
; The numbers matter at the split. The video chip reads sprites 0-2 at the
; end of a line and 3-7 at the start, stopping the CPU meanwhile. The
; switch to charset A has to land between the end of line 122 and row 9's
; first character fetch early in line 123. With the rocket's lower layers
; in 3-7, crossing the split, their reads at the start of lines 122 and 123
; made it land too late (a stray pixel line, seen in VICE). In 0-2 they're
; read at the end of line 122 and the switch follows at the start of 123;
; the upper layers (3-4) never share line 123 with them.
SPRCOL: .byte LTRED, LTGRAY, RED, LTRED, RED, WHITE, WHITE  ; 3.0's EGA rocket
SPRDY:  .byte 21, 21, 21, 0, 0  ; sprites 0-4: rows below the rocket's top

FRAME:  JSR ARGW        ; L: target sprite x = L + 24
        CLC
        LDA LINNUM
        ADC #24
        STA TX
        LDA LINNUM+1
        ADC #0
        STA TX+1
        JSR ARGB        ; BY
        STA BYV
        JSR PACE        ; now just past line 251: move sprites unseen
        LDA TX          ; the target (5-6) is at IBM y 1, 21 + 12 rows
        STA SP0X+10
        STA SP0X+12
        LDA #1+50
        STA SP0X+11
        LDA #1+50+21
        STA SP0X+13
        CLC             ; the rocket: its sprites hold its columns 1-24,
        LDA RX          ; so sprite x = X + shake + 1 + 24
        ADC RDX
        STA TMP2
        LDA RX+1
        ADC #0
        STA TMP
        CLC
        LDA TMP2
        ADC #25
        STA TMP2
        LDA TMP
        ADC #0
        STA TMP         ; bit 8
        LDX #0
FRSP:   TXA
        ASL A
        TAY
        LDA TMP2
        STA SP0X,Y
        CLC
        LDA BYV
        ADC #50
        ADC SPRDY,X
        STA SP0X+1,Y
        INX
        CPX #5
        BNE FRSP
        LDA #0
        LDX TX+1
        BEQ FRMX
        ORA #$60
FRMX:   LDX TMP
        BEQ FRMSB
        ORA #$1F
FRMSB:  STA MSIGX
        ; Smoke: 2.01 puffs each time the rocket climbs 3 pixels; this
        ; climbs 4 or 5 a frame, so it puffs for each 3 passed.
FRPUF:  LDA PUFON
        BEQ FRDONE
        LDA PUFFY
        CMP BYV
        BCC FRDONE      ; not up to the next puff yet
        JSR PUFF
        SEC
        LDA PUFFY
        SBC #3
        STA PUFFY
        BCS FRPUF
        LDA #0          ; past the top
        STA PUFON
FRDONE: JMP LNUPD       ; and the roar

; The launch's roar, each game frame: from liftoff, noise on voice 3
; through the low-pass filter, the cutoff falling 1 for each 2 pixels
; climbed and the sustain level 1 for each LNFADE: lowering the sustain
; while the gate is on fades to it at the decay rate.
LNUPD:  LDA LNEN
        BEQ LNNO
        LDA LNY0
        SEC
        SBC BYV
        BEQ LNNO        ; still on the pad
        BCS LNUP
LNNO:   RTS
LNUP:
        STA LNH
        LDA LNON
        BNE LNGO
        LDA #$80        ; ignition: voice 3's gate off, its settings, on
        STA VCREG3
        LDA #0
        STA FRELO3
        STA CUTLO
        LDA LNFRQ
        STA FREHI3
        LDA LNAD
        STA ATDCY3
        LDA #$F8        ; full, and a 300 ms tail when it stops
        STA SUREL3
        LDA LNRES
        AND #$F0
        ORA #$04        ; voice 3 filtered
        STA RESFLT
        LDA #$81
        STA VCREG3
        LDA #1
        STA LNON
LNGO:   LDA LNH
        LSR A
        STA TMP
        LDA LNCUT
        SEC
        SBC TMP
        BCC LNCMIN
        CMP #4
        BCS LNCUT1
LNCMIN: LDA #4
LNCUT1: STA CUTHI
        LDX #15
        LDA LNFADE
        BEQ LNSUS
        LDA LNH
LNDIV:  SEC
        SBC LNFADE
        BCC LNSUS
        DEX
        BNE LNDIV
LNSUS:  LDY LNEN        ; halved for each step of LNEN past 1
LNSH:   DEY
        BEQ LNSET
        TXA
        LSR A
        TAX
        BPL LNSH        ; always
LNSET:  TXA
        ASL A
        ASL A
        ASL A
        ASL A
        ORA #$08
        STA SUREL3
LNRTS:  RTS

; The roar stops (its tail sounds on): at an explosion, a new screen, the
; next launch's set-up, a tune or effect. Keeps X and Y.
LNSTOP: LDA LNON
        BEQ LNSR
        LDA #$80
        STA VCREG3
        LDA #0
        STA LNON
LNSR:   RTS

; A puff of smoke: 2.01's rt, XORed in at x X + 5 + (1 to 6), y PUFFY + 26
; (behind the rocket's fins, seen as it climbs away). Its dots go into the
; trail's characters in rows 9-24, and into the window above while the
; split is on, so they're single pixels everywhere.
PUFF:   JSR RAND
        CLC
        ADC #5
        ADC RX          ; (the rocket is left of x 256)
        STA PFX
        CLC
        LDA PUFFY
        ADC #26
        STA PFY
        LDA R6510       ; BASIC ROM out: the trail's glyphs are read
        PHA
        AND #$FE
        STA R6510
        LDX #5
PFLP:   STX PFI
        CLC
        LDA PFX
        ADC PUFDX,X
        STA PX2
        CLC
        LDA PFY
        ADC PUFDY,X
        STA PY2
        JSR XDOT
        LDX PFI
        DEX
        BPL PFLP
        PLA
        STA R6510
        LDA #$FF        ; PLOT's cell is no longer ready
        STA LASTR
        RTS

; 2.01's puff (rt), 11x4: its six dots (tools/build.py checks them).
PUFDX:  .byte 0, 6, 3, 9, 7, 1
PUFDY:  .byte 0, 0, 1, 1, 2, 3

; XOR the dot at IBM (PX2, PY2).
XDOT:   LDA PY2
        CMP #200
        BCC XDROW
        RTS
XDROW:  LSR A
        LSR A
        LSR A
        STA ROW
        LDA PX2
        LSR A
        LSR A
        LSR A
        STA COL
        LDA PX2
        AND #7
        TAX
        LDA BITTAB,X
        STA PFBIT
        LDA ROW
        CMP #9
        BCS XDA         ; rows 9-24: the trail's own characters
        LDA SPLIT       ; rows 1-8: the window, while the split is on
        BEQ XDNO
        LDA ROW
        BEQ XDNO
        LDA COL
        CMP #WINCOL
        BCC XDNO
        CMP #WINCOL+29
        BCS XDNO
        JSR WINPTR      ; BPTR: the cell's bytes
        LDA ROW
        JSR SETPTR      ; CPTR: its color
        LDY #0
        LDA (CPTR),Y
        AND #$08
        BEQ XDDOT       ; hi-res (text, the logo): XOR into it, as 2.01 did
        LDY #7          ; multicolor: if blank, make it hi-res smoke
        LDA #0
XDBL:   ORA (BPTR),Y
        DEY
        BPL XDBL
        TAX
        BNE XDDOT       ; (not blank: XOR the bit as it is)
        LDY #0
        LDA SMOKE
        STA (CPTR),Y
        JMP XDDOT
XDNO:   RTS
XDA:    LDA COL
        SEC
        SBC TRCOL
        CMP #2
        BCS XDNO       ; outside the trail's two columns
        ASL A
        ASL A
        ASL A
        ASL A
        STA TMP2
        LDA ROW
        SEC
        SBC #9
        ORA TMP2
        CLC
        ADC #TRAIL
        STA PFCODE
        LDA ROW
        JSR SETPTR
        LDY #0
        LDA (PTR),Y
        CMP PFCODE
        BEQ XDOLD
        STA GPTR        ; first dot in this cell: copy what it shows into
        LDA #0          ; the trail's character, hi-res in the smoke's color
        STA GPTR+1
        ASL GPTR
        ROL GPTR+1
        ASL GPTR
        ROL GPTR+1
        ASL GPTR
        ROL GPTR+1
        CLC
        LDA GPTR+1
        ADC #>CHARA
        STA GPTR+1
        JSR TRGPTR
        LDY #7
XDCP:   LDA (GPTR),Y
        STA (BPTR),Y
        DEY
        BPL XDCP
        INY
        LDA PFCODE
        STA (PTR),Y
        LDA SMOKE
        STA (CPTR),Y
XDOLD:  JSR TRGPTR
XDDOT:  LDA PY2
        AND #7
        TAY
        LDA (BPTR),Y
        EOR PFBIT
        STA (BPTR),Y
XDRTS:  RTS

; BPTR = the glyph of trail code PFCODE.
TRGPTR: LDA PFCODE
        SEC
        SBC #TRAIL
        ASL A
        ASL A
        ASL A
        STA BPTR
        LDA #>TRAILG
        STA BPTR+1
        RTS

; A = 1 to 6, from an 8-bit shift register.
RAND:   LDA SEED
        ASL A
        BCC RNOX
        EOR #$1D
RNOX:   STA SEED
RMOD:   CMP #6
        BCC ROK
        SBC #6
        BCS RMOD        ; always
ROK:    CLC
        ADC #1
        RTS

BITTAB: .byte $80, $40, $20, $10, $08, $04, $02, $01

; Wait for the next game frame: PERIOD after the last one, on a frame tick
; (so sprites move in the bottom border). If BASIC ran late, catch up.
PACE:   LDA FRAMES
        SEC
        SBC LASTP
        TAY             ; frames since the last game frame
        BEQ PCWAIT
PCSUB:  JSR PCTICK
        DEY
        BNE PCSUB
PCWAIT: LDA FRAMES
PCLP:   CMP FRAMES
        BEQ PCLP
        JSR PCTICK
        LDA PACEL+1
        BMI PCGO
        ORA PACEL
        BNE PCWAIT
PCGO:   LDA FRAMES
        STA LASTP
        CLC
        LDA PACEL
        ADC PERIOD
        STA PACEL
        LDA PACEL+1
        ADC #0
        STA PACEL+1
        BMI PCSYNC      ; more than a game frame behind: start over
        ORA PACEL
        BNE PCOK
PCSYNC: LDA PERIOD
        STA PACEL
        LDA #0
        STA PACEL+1
PCOK:   RTS

PCTICK: SEC             ; a frame has passed
        LDA PACEL
        SBC FRAMET
        STA PACEL
        LDA PACEL+1
        SBC #0
        STA PACEL+1
        RTS

; ---------------------------------------------------------------- Split

; Split on. Rows 0-8 are converted to charset B while it's still hidden
; (codes go to CODEBUF), then at a frame tick the strip switches charsets
; and takes its new codes, ahead of the beam.
SPLITON: LDA SPLIT
        BEQ SBGO
        RTS
SBGO:   LDA #0
        STA SCOUNT
        STA ROW
        JSR ALLOC       ; static 232: blank
        LDA #SOLID
        JSR ALLOC       ; static 233: solid
SBROW:  LDA #0
        STA COL
SBCELL: LDA ROW
        JSR SETPTR
        LDY #0
        LDA (PTR),Y
        STA CODE
        JSR INWIN
        BCC SBSTAT
        JSR WINPTR      ; a window cell: copy its glyph in
        STA NEWC
        LDA CODE
        JSR GLYCPY
        LDA CODE
        BNE SBPUT
        LDA #MCRED      ; blank: multicolor, ready for lines and trail
        LDY #0
        STA (CPTR),Y
        BEQ SBPUT
SBSTAT: LDA CODE
        JSR ALLOC
        STA NEWC
SBPUT:  LDA PTR         ; CODEBUF + (PTR - SCREEN)
        STA BUFP
        LDA PTR+1
        SEC
        SBC #>SCREEN
        CLC
        ADC #>CODEBUF
        STA BUFP+1
        LDY #0
        LDA NEWC
        STA (BUFP),Y
        INC COL
        LDA COL
        CMP #40
        BNE SBCELL
        INC ROW
        LDA ROW
        CMP #9
        BNE SBROW
        LDA FRAMES      ; just past line 251: rows 0-8 are 60 or more
SBWAIT: CMP FRAMES      ;   lines away, and each row is copied in less
        BEQ SBWAIT      ;   time than the beam takes to show it
        LDA #D018_B
        STA VMCSB
        STA TOPCS
        LDX #0
SBCOPY: LDA CODEBUF,X
        STA SCREEN,X
        LDA CODEBUF+180,X
        STA SCREEN+180,X
        INX
        CPX #180
        BNE SBCOPY
        LDA #1
        STA SPLIT
        RTS

; Split off: code 0 (window cell 6,1) is made blank, so code 0 in every
; strip cell is blank in either charset; then charset A.
SPLITOFF: JSR LNSTOP
        LDA SPLIT
        BNE SLGO
        RTS
SLGO:   LDA #0
        LDY #7
SLGLY:  STA CHARB,Y
        DEY
        BPL SLGLY
        LDX #0
SLCODE: STA SCREEN,X
        STA SCREEN+180,X
        INX
        CPX #180
        BNE SLCODE
        LDA #D018_A
        STA TOPCS
        STA VMCSB
        LDA #0
        STA SPLIT
        RTS

; Carry set if ROW, COL is in the window (rows 1-8, columns 6-34).
INWIN:  LDA ROW
        BEQ INNO
        CMP #9
        BCS INNO
        LDA COL
        CMP #WINCOL
        BCC INNO
        CMP #WINCOL+29
        BCS INNO
        SEC
        RTS
INNO:   CLC
        RTS

; Window cell ROW, COL: BPTR = its 8 bytes, A = its code.
WINPTR: LDA COL
        SEC
        SBC #WINCOL
        STA TMP         ; column in the window, 0-28: 64 bytes each
        LSR A
        LSR A
        CLC
        ADC #>CHARB
        STA BPTR+1
        LDX ROW
        DEX
        STX TMP3        ; row in the window, 0-7
        TXA
        ASL A
        ASL A
        ASL A
        STA TMP2
        LDA TMP
        ASL A
        ASL A
        ASL A
        ASL A
        ASL A
        ASL A
        ORA TMP2
        STA BPTR
        LDA TMP
        ASL A
        ASL A
        ASL A
        ORA TMP3
        RTS

; Copy charset A's glyph A to BPTR (BASIC ROM out while reading).
GLYCPY: LDX #0
        STX GPTR+1
        ASL A
        ROL GPTR+1
        ASL A
        ROL GPTR+1
        ASL A
        ROL GPTR+1
        STA GPTR
        LDA GPTR+1
        CLC
        ADC #>CHARA
        STA GPTR+1
        LDA R6510
        PHA
        AND #$FE
        STA R6510
        LDY #7
GCLP:   LDA (GPTR),Y
        STA (BPTR),Y
        DEY
        BPL GCLP
        PLA
        STA R6510
        RTS

; The static code showing charset A's code A: found, or given out (its
; glyph copied in); blank once all 24 are out.
ALLOC:  STA ACODE
        LDX #0
ALLP:   CPX SCOUNT
        BEQ ALNEW
        LDA SMAP,X
        CMP ACODE
        BEQ ALFND
        INX
        BNE ALLP
ALNEW:  CPX #NSTAT
        BCC ALADD
        LDX #0
        BEQ ALFND
ALADD:  LDA ACODE
        STA SMAP,X
        INC SCOUNT
        TXA
        PHA
        ASL A
        ASL A
        ASL A
        CLC
        ADC #<STATB
        STA BPTR
        LDA #>STATB
        STA BPTR+1      ; (24 glyphs fit in the page from $8F40)
        LDA ACODE
        JSR GLYCPY
        PLA
        TAX
ALFND:  TXA
        CLC
        ADC #STATIC
        RTS

; Put charset A's code CODE, color RAM COLOR, at ROW, COL of the strip.
PUTA:   LDA ROW
        JSR SETPTR
        LDY #0
        LDA COLOR
        STA (CPTR),Y
        JSR INWIN
        BCC PUSTAT
        JSR WINPTR
        LDY #0
        STA (PTR),Y
        LDA CODE
        JMP GLYCPY
PUSTAT: LDA CODE
        JSR ALLOC
        LDY #0
        STA (PTR),Y
        RTS

; Make window cell ROW, COL multicolor if it's hi-res (text, logo, smoke):
; each pair of pixels with either set becomes pattern 11, and color RAM
; keeps the cell's color for it, so the cell looks the same, only fatter.
; (Patterns 01 and 10 are shared colors: 10 is the starburst's.) Leaves
; BPTR at the cell.
MCCELL: JSR WINPTR
        LDA ROW
        JSR SETPTR
        LDY #0
        LDA (CPTR),Y
        AND #$08
        BNE MCDONE
        LDA (CPTR),Y
        ORA #$08        ; multicolor, pattern 11 in the cell's color
        STA PATMC
        LDY #7
MCLP:   LDA (BPTR),Y
        STA TMP
        LDA #0
        STA TMP2
        LDX #3
MCPAIR: LDA TMP
        AND PMASK,X
        BEQ MCSKIP
        LDA PMASK,X     ; pattern 11
        ORA TMP2
        STA TMP2
MCSKIP: DEX
        BPL MCPAIR
        LDA TMP2
        STA (BPTR),Y
        DEY
        BPL MCLP
        LDA PATMC
        LDY #0
        STA (CPTR),Y
MCDONE: RTS

PATMC:  .byte 0             ; the promoted cell's color RAM
PMASK:  .byte $C0, $30, $0C, $03
NMASK:  .byte $3F, $CF, $F3, $FC
PATTAB: .byte $00, $55, $FF, $AA        ; IBM color 0-3: pattern 00/01/11/10

; ---------------------------------------------------------------- Line

LINE:   JSR ARGW        ; X0 / 2
        LSR LINNUM+1
        ROR LINNUM
        LDA LINNUM
        STA PX
        JSR ARGB        ; Y0
        STA PY
        JSR ARGW        ; X1 / 2
        LSR LINNUM+1
        ROR LINNUM
        LDA LINNUM
        STA LX1
        JSR ARGB        ; Y1
        STA LY1
        JSR ARGB        ; IBM color
        AND #3
        TAX
        LDA PATTAB,X
        STA PATB
        LDA #$FF
        STA LASTR
        LDX #1          ; DX = |X1 - X0|, SX = its direction
        LDA LX1
        SEC
        SBC PX
        BCS LNDX
        EOR #$FF
        ADC #1
        LDX #$FF
LNDX:   STA DX
        STX SX
        LDX #1
        LDA LY1
        SEC
        SBC PY
        BCS LNDY
        EOR #$FF
        ADC #1
        LDX #$FF
LNDY:   STA DY
        STX SY
        LDA DX
        CMP DY
        BCC LNSTP
        STA CNT         ; mostly across: a point for each x
        LSR A
        STA ERR
LNXLP:  JSR PLOT
        LDA CNT
        BEQ LNDONE
        DEC CNT
        CLC
        LDA PX
        ADC SX
        STA PX
        LDA ERR
        SEC
        SBC DY
        BCS LNX1
        ADC DX
        STA ERR
        CLC
        LDA PY
        ADC SY
        STA PY
        JMP LNXLP
LNX1:   STA ERR
        JMP LNXLP
LNSTP:  LDA DY          ; mostly down: a point for each y
        STA CNT
        LSR A
        STA ERR
LNYLP:  JSR PLOT
        LDA CNT
        BEQ LNDONE
        DEC CNT
        CLC
        LDA PY
        ADC SY
        STA PY
        LDA ERR
        SEC
        SBC DX
        BCS LNY1
        ADC DY
        STA ERR
        CLC
        LDA PX
        ADC SX
        STA PX
        JMP LNYLP
LNY1:   STA ERR
        JMP LNYLP
LNDONE: RTS

; Plot fat pixel PX, PY in pattern PATB, if it's in the window.
PLOT:   LDA PX
        CMP #WINFX0
        BCC PLRTS
        CMP #WINFX1
        BCS PLRTS
        LDA PY
        CMP #8
        BCC PLRTS
        CMP #72
        BCS PLRTS
        LSR A
        LSR A
        LSR A
        STA ROW
        LDA PX
        LSR A
        LSR A
        STA COL
        CMP LASTC       ; same cell as last time: BPTR is ready
        BNE PLCELL
        LDA ROW
        CMP LASTR
        BEQ PLSET
PLCELL: JSR MCCELL
        LDA ROW
        STA LASTR
        LDA COL
        STA LASTC
PLSET:  LDA PY
        AND #7
        TAY
        LDA PX
        AND #3
        TAX
        LDA (BPTR),Y
        AND NMASK,X
        STA TMP
        LDA PATB
        AND PMASK,X
        ORA TMP
        STA (BPTR),Y
PLRTS:  RTS

; ---------------------------------------------------------------- Sound

; The player, once a frame from the interrupt.
PLAYER: LDA C2SWP       ; the click's drum falls in pitch
        BEQ PLCLK
        LDA C2FREQ
        SEC
        SBC C2SWP
        BCC PLSWE       ; past 0: the fall is done
        BEQ PLSWE
        STA C2FREQ
        STA FREHI2
        BNE PLCLK       ; always
PLSWE:  LDA #0
        STA C2SWP
PLCLK:  LDA CLICKT      ; a click ends after its frame
        BEQ PLTUNE
        DEC CLICKT
        BNE PLTUNE
        LDA CKWV
        STA VCREG3
        LDA CK2W        ; voice 2 releases at its decay's rate
        STA VCREG2
PLTUNE: LDA KLEFT       ; the knee: the second, slower decay
        BEQ PLTUN2
        SEC
        SBC FRAMET
        BEQ PLKNEE
        BCS PLKSET
PLKNEE: LDA PAD2
        STA ATDCY1
        LDY P2CTRL
        BEQ PLKOFF
        STA ATDCY2
PLKOFF: LDA #0
PLKSET: STA KLEFT
PLTUN2: LDA PLAYNG
        BEQ PLRET
        SEC
        LDA PLEFT
        SBC FRAMET
        STA PLEFT
        LDA PLEFT+1
        SBC #0
        STA PLEFT+1
        BMI PLNEXT
        ORA PLEFT
        BNE PLRET       ; still sounding, or still in the gap
PLNEXT: LDA PPHASE
        BEQ PLNOTE      ; the gap is over
        JSR RECX
        LDA NOTES+6,X   ; the note is over: its gap, if it has one
        ORA NOTES+7,X
        BEQ PLNOTE      ; none (legato): straight on, gate still on
        LDA PCTRL
        JSR SETCTL
        LDA #0
        STA PPHASE
        CLC
        LDA PLEFT
        ADC NOTES+6,X
        STA PLEFT
        LDA PLEFT+1
        ADC NOTES+7,X
        STA PLEFT+1
PLRET:  RTS
PLNOTE: INC PIDX
        LDA PIDX
        CMP PEND
        BCS PLSTOP      ; the last note
        LDA NDX
        BNE PLSTOP      ; a key is waiting: stop after the note
        JMP PLLOAD
PLSTOP: LDA #0
        STA PLAYNG
        LDA PCTRL
        JMP SETCTL

; Voice 1's control byte in A (gate in bit 0), and voice 2's with the same
; gate if it plays along. Keeps X.
SETCTL: STA VCREG1
        LDY P2CTRL
        BEQ SETRT
        AND #$01
        ORA P2CTRL
        STA VCREG2
SETRT:  RTS

; X = 8 * PIDX, the note's offset in NOTES.
RECX:   LDA PIDX
        ASL A
        ASL A
        ASL A
        TAX
        RTS

; Sound note PIDX: its frequency, gate on, its time added to PLEFT. After
; a gap (PPHASE 0) the gate is fresh: the first decay, and the knee's timer.
PLLOAD: JSR RECX
        TXA
        CLC
        ADC FOFF
        TAY
        LDA NOTES,Y
        STA FRELO1
        LDA NOTES+1,Y
        STA FREHI1
        LDA P2CTRL      ; voice 2 along (a click may be using it if not)
        BEQ PLLV1
        LDA NOTES,Y
        STA FRELO2
        LDA NOTES+1,Y
        STA FREHI2
PLLV1:  LDA PPHASE
        BNE PLLEG
        LDA PAD1
        STA ATDCY1
        LDY P2CTRL
        BEQ PLLKN
        STA ATDCY2
PLLKN:  LDA PKNEE
        STA KLEFT
PLLEG:  LDA PCTRL
        ORA #$01
        JSR SETCTL
        CLC
        LDA PLEFT
        ADC NOTES+4,X
        STA PLEFT
        LDA PLEFT+1
        ADC NOTES+5,X
        STA PLEFT+1
        LDA #1
        STA PPHASE
        RTS

EFFECT: JSR ARGB        ; 1-4: entries 5-8
        CLC
        ADC #4
        BNE PLAYE
TUNE:   JSR ARGB        ; 1-4
PLAYE:  SEC
        SBC #1
        AND #7
        TAX
        SEI
        JSR LNSTOP
        LDA #0          ; voice 1 is the tune's: a rumble stops, and its
        STA FXSND       ; pulse is square again
        STA FXWANT
        STA TRON
        STA PWLO1
        LDA #$08
        STA PWHI1
        TXA
        BNE PLNTR
        LDA TRMODE      ; tune 1, by way of 3.0
        BEQ PLNTR
        JMP TRPLAY
PLNTR:
        LDA PCTRL       ; gate off first, so the first note starts afresh
        JSR SETCTL
        LDA TUNES+24,X  ; the entry's waveform, envelope and ring partner,
        STA PCTRL       ; voice 2's waveform, and the knee
        LDA TUNES+32,X
        STA PAD1
        LDA TUNES+56,X
        STA P2CTRL
        LDA TUNES+40,X
        STA SUREL1
        LDY P2CTRL
        BEQ PLSR1
        STA SUREL2
        LDY #0          ; voice 2 is the entry's: the click's fall stops
        STY C2SWP
PLSR1:
        LDA TUNES+64,X
        STA PAD2
        LDA TUNES+72,X
        STA PKNEE
        LDA TUNES+48,X
        BEQ PLNORG
        STA FREHI3      ; ring modulation: voice 3's frequency
PLNORG: LDA TUNES,X     ; first note
        STA PIDX
        LDA TUNES+8,X   ; end
        STA PEND
        LDA #0
        STA PLEFT
        STA PLEFT+1
        STA PPHASE      ; a fresh gate
        TXA
        PHA
        JSR PLLOAD
        PLA
        TAX
        LDA #1
        STA PLAYNG
        CLI
        LDA TUNES+16,X  ; MF: wait for it
        BEQ PLGO
PLWAIT: LDA PLAYNG
        BNE PLWAIT
PLGO:   RTS

CLICK:  LDX #0          ; the click's settings, or with ,1 the tick's
        JSR CHRGOT
        CMP #$2C        ; ,
        BNE CLSET
        JSR ARGB
        BEQ CLSET
        LDX #TCKFC-CLKFC
CLSET:  LDY #0
CLCP:   LDA CLKFC,X
        STA CKFC,Y
        INX
        INY
        CPY #9
        BNE CLCP
        LDA CKWV       ; gate off, then the settings, then on: afresh
        STA VCREG3
        LDA CK2W
        STA VCREG2
        LDA CKNF       ; voice 3: noise, the drum's snap
        STA FREHI3
        LDA CKAD
        STA ATDCY3
        LDA #0          ; no sustain (the launch's roar leaves one)
        STA SUREL3
        LDA CKFC
        STA CUTHI
        LDA CKFR
        STA RESFLT
        LDA CKWV
        ORA #$01
        STA VCREG3
        LDA CK2W       ; voice 2: a low tone falling in pitch, its body
        BEQ CLONE
        LDA #0
        STA FRELO2
        LDA CK2F
        STA FREHI2
        STA C2FREQ
        LDA CK2A
        STA ATDCY2
        AND #$0F        ; release as fast as the decay, so the gate's end
        STA SUREL2      ; (after 2 frames) doesn't cut its tail
        LDA CK2S
        STA C2SWP
        LDA CK2W
        ORA #$01
        STA VCREG2
CLONE:  LDA #2          ; gate off at the second frame tick
        STA CLICKT
        RTS

; The note table at TUNES (tools/tunes.py): for entries 1-8 their first
; notes, ends, waits, waveforms, attack/decay, sustain/release and ring
; partners; then 8 bytes a note.
NOTES   = TUNES+80

; ---------------------------------------------------------------- Tables

ROWLO:  .byte 0, 40, 80, 120, 160, 200, 240, 24, 64, 104, 144, 184, 224
        .byte 8, 48, 88, 128, 168, 208, 248, 32, 72, 112, 152, 192
ROWHI:  .byte 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1
        .byte 2, 2, 2, 2, 2, 2, 2, 3, 3, 3, 3, 3

; ---------------------------------------------------------------- At $C400

; The flash, the explosion, the wipe and tune 1's trill run from $C400, in RAM the BASIC
; ROM doesn't cover: the build stores them at HIDAT, under the ROM after the
; art steps, and set-up copies them up (tools/build.py).
MAINEND:
        .org HICODE

; ---------------------------------------------------------------- Flash

; SYS 36909,S: Mathtest 3.0's screenflash. The interrupt at the bottom of
; the frame steps the border and background through FXCOL, so the colors
; change below the last text row, never partway down the screen. With S,
; voice 1 rumbles as 3.0's speaker did: 3.0 queued 1/291-second notes of
; 40-140 Hz, each followed by an inaudible 32767 Hz one, rising, random,
; rising, steady and falling with the flash's steps. Here voice 1's
; frequency follows the same course, updated twice a frame (at the bottom
; and at the split), with a random step on top and a random pulse width;
; the two updates can take different waveforms (36928, 36929).
FLASH:  JSR LNSTOP      ; the rocket's roar ends
        JSR ARGB        ; S
        SEI
        STA FXWANT
        LDA FXACT
        BNE FLRUN       ; flashing already: keep the colors saved then
        LDA BORDER
        AND #$0F
        STA FXSAVB
        LDA BGCOL0
        AND #$0F
        STA FXSAVG
FLRUN:  LDA #1
        STA FXACT
        LDA #$FF        ; step 0 begins at the next frame's bottom
        STA FXSTEP
        LDA #0
        STA FXLEFT
        LDA FXWANT
        BEQ FLGO
        LDA #0          ; voice 1 is the rumble's: a tune stops
        STA PLAYNG
        STA KLEFT
FLGO:   CLI
        JSR CHRGOT      ; X and Y: the explosion too
        CMP #$2C       ; ,
        BNE FLRTS
        JSR ARGB
        STA EXX
        JSR ARGB
        STA EXY
        LDA #EXPTR      ; sprites 0-1: its two halves, light red, from the
        STA SPRPTR      ; next frame
        LDA #EXPTR+1
        STA SPRPTR+1
        LDA #LTRED
        STA SP0COL
        STA SP0COL+1
        LDA MSIGX
        AND #$FC
        STA MSIGX
        LDA EXFRMS
        STA EXLEFT
        JSR CHRGOT      ; W: the smoke trail wiped too
        CMP #$2C        ; ,
        BNE FLRTS
        JSR ARGB        ; its first line, IBM y
        BEQ FLRTS
        STA WPY
        LDA #1
        STA WPON
FLRTS:  RTS

; Once a frame, from the interrupt at the bottom: the explosion shows on
; odd frames left, somewhere within 2 pixels across and 0-3 down of X, Y
; (3.0 flashed copies of it as far off), and hides on even ones; at 0 it
; goes off. The target stays through the starburst (by request; 3.0 erased
; it), until the program turns the sprites off.
EXSTEP: LDA EXLEFT
        BEQ EXRTS
        DEC EXLEFT
        BEQ EXEND
        LDA EXLEFT
        LSR A
        BCC EXHIDE
        JSR RRND
        AND #7
        TAX
        LDA EXX
        CLC
        ADC #25         ; sprite x of the shape's column 1
        ADC EXDX,X
        STA SP0X
        STA SP0X+2
        JSR RRND
        AND #3
        CLC
        ADC EXY
        ADC #50         ; sprite y of IBM y 0
        STA SP0X+1
        ADC #21
        STA SP0X+3
        LDA SPENA
        ORA #$03
        STA SPENA
EXRTS:  RTS
EXHIDE: LDA SPENA
        AND #$FC
        STA SPENA
        RTS
EXEND:  LDA SPENA       ; its sprites off; the target stays
        AND #$FC
        STA SPENA
        RTS

EXDX:   .byte 256-2, 256-1, 0, 1, 2, 256-1, 0, 1

; Once a frame, from the interrupt at the bottom.
FXFRM:  LDA FXACT
        BNE FXGO
        RTS
FXGO:   LDA FXLEFT
        SEC
        SBC FRAMET
        STA FXLEFT
        BEQ FXNEXT
        BCS FXSND1      ; the step goes on
FXNEXT: INC FXSTEP
        LDX FXSTEP
        CPX #5
        BCS FXEND
        LDA FXCOL,X
        STA BORDER
        STA BGCOL0
        LDA FXTIM,X
        STA FXLEFT
        LDA FXF0L,X
        STA RMF
        LDA FXF0H,X
        STA RMF+1
        TXA
        BNE FXSND1
        LDA FXWANT      ; step 0: the rumble starts
        BEQ FXRTS
        LDA #0
        STA ATDCY1
        STA FXWANT
        LDA RMSR
        STA SUREL1
        LDA RMPW
        STA PWHI1
        LDA RMWVA       ; the gate off a moment: a fresh attack
        STA VCREG1
        LDA #1
        STA FXSND
FXSND1: LDA FXSND
        BEQ FXRTS
        LDA RMWVA
        JMP RMUPD
FXEND:  LDA #0
        STA FXACT
        LDA FXSAVB
        STA BORDER
        LDA FXSAVG
        STA BGCOL0
        LDA FXSND
        BEQ FXRTS
        LDA #0
        STA FXSND
        LDA RMW         ; the gate off: the release's tail
        STA VCREG1
FXRTS:  RTS

; One update of the rumble, its waveform in A.
RMUPD:  STA RMW
        LDX FXSTEP
        LDA FXSWP,X     ; the course: a signed step an update
        BPL RMPOS
        DEC RMF+1
RMPOS:  CLC
        ADC RMF
        STA RMF
        BCC RMNC
        INC RMF+1
RMNC:   JSR RRND        ; plus a random part
        AND FXRML,X
        CLC
        ADC RMF
        STA FRELO1
        JSR RRND
        AND FXRMH,X
        ADC RMF+1
        STA FREHI1
        JSR RRND        ; the pulse's width wavers
        STA PWLO1
        LDA RMW
        ORA #$01
        STA VCREG1
        RTS

RRND:   LDA RSEED
        ASL A
        BCC RRNX
        EOR #$1D
RRNX:   STA RSEED
        RTS

; The steps, as 3.0's: EGA dark gray (8), light gray (7), white (15),
; light gray, dark gray, for 17, 33, 40, 40 and 40 of its timer's ticks
; (291 a second), here in 1/300 second. Voice 1's frequency (17 to the Hz
; on PAL, 16.4 on NTSC): from 40 Hz rising, from 40 Hz plus 0-105 Hz at
; random, from 40 Hz rising, 40 Hz, from 60 Hz falling; each with a
; little randomness. A rise of 25 an update is 3.0's 1 Hz a note pair.
FXCOL:  .byte DKGRAY, LTGRAY, WHITE, LTGRAY, DKGRAY
FXTIM:  .byte 18, 34, 41, 41, 41
FXF0L:  .byte <681, <681, <681, <681, <1022
FXF0H:  .byte >681, >681, >681, >681, >1022
FXSWP:  .byte 25, 0, 25, 0, 256-25
FXRML:  .byte $3F, $FF, $3F, $3F, $3F
FXRMH:  .byte $00, $06, $00, $00, $00


; ---------------------------------------------------------------- Wipe

; Once a frame, from the interrupt at the bottom: 3.0's wipe of the smoke
; trail as the TEST explodes (it blanked x 150-180 in bands, from the
; bottom up). Below the split the trail's own characters lose WPSPD pixel
; lines a frame, from y W up; on reaching the split, the smoke above it
; goes at once: each window cell in the trail's columns still hi-res in the
; smoke's color is blanked, and one a starburst has made multicolor loses
; its pattern-11 pairs (the smoke's; the starburst's are 10). PTR and CPTR
; are borrowed, and put back for the program the interrupt stopped.
WPSTEP: LDA WPON
        BEQ WPRTS
        LDX WPSPD
WPLN:   LDA WPY         ; a pixel line of the trail's characters
        CMP #72
        BCC WPTOPW      ; the split: the window's smoke
        SEC
        SBC #72         ; (row - 9) * 8 + line: each column's 128 bytes
        TAY
        LDA #0
        STA TRAILG,Y
        STA TRAILG+128,Y
        DEC WPY
        DEX
        BNE WPLN
WPRTS:  RTS
WPTOPW: LDA #0
        STA WPON
        LDA PTR
        PHA
        LDA PTR+1
        PHA
        LDA CPTR
        PHA
        LDA CPTR+1
        PHA
        LDA TRCOL
        JSR WPCOL
        LDA TRCOL
        CLC
        ADC #1
        JSR WPCOL
        PLA
        STA CPTR+1
        PLA
        STA CPTR
        PLA
        STA PTR+1
        PLA
        STA PTR
        RTS

; Rows 1-8 of window column A.
WPCOL:  STA WPC
        CMP #WINCOL
        BCC WPRTS
        CMP #WINCOL+29
        BCS WPRTS
        LDA #1
        STA WPR
WPCELL: LDX WPR         ; CPTR: the cell's color
        LDA ROWLO,X
        CLC
        ADC WPC
        STA CPTR
        LDA ROWHI,X
        ADC #>COLRAM
        STA CPTR+1
        LDA WPC         ; PTR: its glyph, CHARB + ((col - 6) * 8 + row - 1) * 8
        SEC
        SBC #WINCOL
        ASL A
        ASL A
        ASL A
        CLC
        ADC WPR
        SEC
        SBC #1
        STA PTR
        LDA #0
        STA PTR+1
        ASL PTR
        ROL PTR+1
        ASL PTR
        ROL PTR+1
        ASL PTR
        ROL PTR+1
        LDA PTR+1
        CLC
        ADC #>CHARB
        STA PTR+1
        LDY #0
        LDA (CPTR),Y
        AND #$0F
        CMP SMOKE
        BEQ WPHI
        AND #$07
        CMP SMOKE
        BNE WPNEXT      ; not the smoke's (or hi-res text): left
        LDY #7          ; multicolor: the 11 pairs go
WPMC:   LDA (PTR),Y
        STA WPT
        LSR A
        AND WPT
        AND #$55
        STA WPT2
        ASL A
        ORA WPT2
        EOR WPT
        STA (PTR),Y
        DEY
        BPL WPMC
        BMI WPNEXT      ; always
WPHI:   LDA #MCRED      ; hi-res smoke: a blank window cell again
        STA (CPTR),Y
        LDY #7
        LDA #0
WPZ:    STA (PTR),Y
        DEY
        BPL WPZ
WPNEXT: INC WPR
        LDA WPR
        CMP #9
        BCS WPEND
        JMP WPCELL
WPEND:  RTS

WPON:   .byte 0             ; 1 while the wipe runs
WPY:    .byte 0             ; its next pixel line, IBM y
WPC:    .byte 0             ; the window cell: column, row
WPR:    .byte 0
WPT:    .byte 0
WPT2:   .byte 0
; ---------------------------------------------------------------- Trill

; Tune 1 as Mathtest 3.0's "Prepare for the TEST!": two notes taking turns,
; as 3.0 faked a chord on the PC speaker, here a frame each, the bass on
; voice 1 and the treble on voice 2. Each is struck for its frame and
; released through the other's, at TRREL: so the chop of the speaker, but
; softened, each note's tail under the next. Each new pair struck at full
; volume fades to TRVLOW a step each TRVSTP, by the SID's master volume
; (the notes, struck each other frame, can't fade by their own envelopes).
; Waited for; a key stops it.
TRPLAY: LDA PCTRL       ; (from PLAYE: X is 0, interrupts off)
        STA VCREG1
        LDA #$40
        STA VCREG2
        LDA #0
        STA PLAYNG
        STA KLEFT
        STA C2SWP
        STA TRSEG
        STA TRPH
        LDA TRREL       ; attack, decay and release all at one rate: a
        AND #$0F        ; voice struck again during its release, at a
        STA TRT         ; faster attack, can find the envelope's rate
        ASL A           ; counter already past the attack's period, and
        ASL A           ; then waits for it to count all the way round,
        ASL A           ; up to 33 ms (the SID's ADSR delay): notes went
        ASL A           ; missing. At one rate the counter never is.
        ORA TRT
        STA ATDCY1
        STA ATDCY2
        LDA TRT
        ORA #$F0        ; full while held
        STA SUREL1
        STA SUREL2
        JSR TRLOAD
        LDA #1
        STA TRON
        CLI
TRWAIT: LDA TRON
        BNE TRWAIT
        RTS

; TRLEFT: segment TRSEG's time; full volume.
TRLOAD: LDA #15
        STA TRVOL
        LDA #$1F
        STA SIGVOL
        LDA #0
        STA TRVT
        LDX TRSEG
        LDY TRUN,X
        LDA #0
        STA TRLEFT
        STA TRLEFT+1
TRLLP:  CLC
        LDA TRLEFT
        ADC #TRUNIT
        STA TRLEFT
        BCC TRLNC
        INC TRLEFT+1
TRLNC:  DEY
        BNE TRLLP
        RTS

; Once a frame, from the interrupt: the other note.
TRSTEP: LDA TRON
        BNE TRGO
        RTS
TRGO:
        LDA NDX
        BEQ TRTIME
        JMP TRSTOP      ; a key: it stops (the key is left for GET)
TRTIME:
        SEC
        LDA TRLEFT
        SBC FRAMET
        STA TRLEFT
        LDA TRLEFT+1
        SBC #0
        STA TRLEFT+1
        BMI TRNEXT
        ORA TRLEFT
        BNE TRNOTE
TRNEXT: INC TRSEG
        LDA TRSEG
        CMP TRCNT
        BCS TRSTOP
        JSR TRLOAD
TRNOTE: LDA TRVSTP      ; the fade
        BEQ TRNF
        CLC
        LDA TRVT
        ADC FRAMET
        STA TRVT
        CMP TRVSTP
        BCC TRNF
        SBC TRVSTP
        STA TRVT
        LDA TRVLOW
        CMP TRVOL
        BCS TRNF        ; down to it already
        DEC TRVOL
        LDA TRVOL
        ORA #$10
        STA SIGVOL
TRNF:   LDA TRSEG
        ASL A
        ASL A
        ASL A
        CLC
        ADC FOFF
        TAY
        LDA TRPH
        EOR #1
        STA TRPH
        BEQ TRHIGH
        LDA TRFRQ,Y     ; the bass, voice 1; the treble released
        STA FRELO1
        LDA TRFRQ+1,Y
        STA FREHI1
        LDA #$41
        STA VCREG1
        LDA #$40
        STA VCREG2
TRRTS:  RTS
TRHIGH: LDA TRFRQ+4,Y   ; the treble, voice 2; the bass released
        STA FRELO2
        LDA TRFRQ+5,Y
        STA FREHI2
        LDA #$41
        STA VCREG2
        LDA #$40
        STA VCREG1
        RTS
TRSTOP: LDA #$40
        STA VCREG1
        STA VCREG2
        LDA #$1F        ; full volume again
        STA SIGVOL
        LDA #0
        STA TRON
        RTS

HIEND:
