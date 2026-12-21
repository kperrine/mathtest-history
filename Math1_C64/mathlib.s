; MATHLIB: machine language for the C64 port of Mathtest 1.
;
; Loaded at $9000; charset A follows at $A000 and data at $A800 (see
; PLAN.md, "Memory map"). The jump table keeps each entry at a fixed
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
;
; Locations BASIC may read or set:
;   36912 ($9030)  text color for SYS 36870 (C64 color RAM value)
;   36913 ($9031)  $D018 for rows 0-8 (the strip), set each frame
;   36914 ($9032)  $D018 for rows 9-24; equal to 36913 when the split is off
;   36915 ($9033)  frame counter, counts up every frame
;
; Waits count frames: 6/300 second on PAL (50 a second), 5/300 on NTSC
; (60 a second), so a wait is exact to a frame on either.
;
; Built by tools/build.py with ../Math1_Apple2/tools/asm6502.py.

        .org $9000

; Memory (PLAN.md, "Memory map")
SCREEN  = $8000         ; screen in bank 2
COLRAM  = $D800         ; color RAM
D018_A  = $08           ; $D018: screen $8000, charset A at $A000
ARTDAT  = $A800         ; art steps, in RAM under BASIC ROM

; Characters (tools/art.py)
SOLID   = 95            ; hi-res $FF

; Colors (PLAN.md, "Colors")
BLACK   = 0
WHITE   = 1             ; IBM brown
RED     = 2
GREEN   = 5

; VIC-II, CIAs and the processor port
BORDER  = $D020
BGCOL0  = $D021         ; pattern 00, every cell's background
BGCOL1  = $D022         ; multicolor pattern 01
BGCOL2  = $D023         ; multicolor pattern 10
VMCSB   = $D018         ; screen and charset addresses
SCROLX  = $D016         ; bit 4: multicolor mode
SCROLY  = $D011         ; bit 7: bit 8 of the raster compare
RASTER  = $D012         ; raster line; raster compare when written
VICIRQ  = $D019         ; interrupt flags, cleared by writing 1s
IRQMSK  = $D01A         ; interrupt enables
CI1ICR  = $DC0D         ; CIA 1 interrupt control
CI2PRA  = $DD00         ; bits 0-1: video bank, inverted
R6510   = $01           ; bit 0: BASIC ROM in

; KERNAL and BASIC ROM
CINV    = $0314         ; IRQ vector
IRQKEY  = $EA31         ; the KERNAL's IRQ: clock, keyboard, then IRQEND
IRQEND  = $EA81         ; restore registers and RTI
HIBASE  = $0288         ; high byte of the screen the KERNAL prints to
MODE    = $0291         ; $80: SHIFT + C= may not switch charsets
CLRSCR  = $E544         ; clear the screen at HIBASE
CHKCOM  = $AEFD         ; require a comma and step past it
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

; Raster lines (PLAN.md, "The raster interrupt")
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
        JMP NONE        ; 36885, and on: reserved for later steps
        JMP NONE
        JMP NONE
        JMP NONE
        JMP NONE
        JMP NONE
        JMP NONE
        JMP NONE
        JMP NONE        ; 36909
TXTCOL: .byte WHITE     ; 36912
TOPCS:  .byte D018_A    ; 36913
BOTCS:  .byte D018_A    ; 36914
FRAMES: .byte 0         ; 36915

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

EXIT:   SEI
        LDA #0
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
        JMP IRQEND
IRQBOT: LDA TOPCS       ; rows 0-8 of the next frame
        STA VMCSB
        LDA #LINETOP
        STA RASTER
        INC FRAMES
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
        LDA ROW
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
FLROW:  LDA ROW
        JSR SETPTR
        LDY LEN
FLCELL: LDA CODE
        STA (PTR),Y
        LDA COLOR
        STA (CPTR),Y
        DEY
        BPL FLCELL
        LDA ROW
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

; ---------------------------------------------------------------- Tables

ROWLO:  .byte 0, 40, 80, 120, 160, 200, 240, 24, 64, 104, 144, 184, 224
        .byte 8, 48, 88, 128, 168, 208, 248, 32, 72, 112, 152, 192
ROWHI:  .byte 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1
        .byte 2, 2, 2, 2, 2, 2, 2, 3, 3, 3, 3, 3
