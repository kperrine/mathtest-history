; MATHLIB: machine language for the C64 port of Mathtest 1.
;
; Loaded at $9000 with charset A at $A000 (see PLAN.md, "Memory map").
; The jump table keeps each entry at a fixed address for SYS.
;
;   SYS 36864   Init: video bank 2, screen at $8000, charset A,
;               multicolor mode, the game's colors, a clear screen
;   SYS 36867   Exit: back to the normal C64 screen, for a clean END
;
; Built by tools/build.py with ../Math1_Apple2/tools/asm6502.py.

        .org $9000

; Memory (PLAN.md, "Memory map")
SCREEN  = $8000         ; screen in bank 2
COLRAM  = $D800         ; color RAM
D018_A  = $08           ; $D018: screen $8000, charset A at $A000

; Colors (PLAN.md, "Colors")
BLACK   = 0
WHITE   = 1             ; IBM brown, in hi-res text cells
GREEN   = 5             ; IBM green: $D022, multicolor pattern 01

; VIC-II and CIA 2
BORDER  = $D020
BGCOL0  = $D021         ; pattern 00, every cell's background
BGCOL1  = $D022         ; multicolor pattern 01
BGCOL2  = $D023         ; multicolor pattern 10
VMCSB   = $D018         ; screen and charset addresses
SCROLX  = $D016         ; bit 4: multicolor mode
CI2PRA  = $DD00         ; bits 0-1: video bank, inverted

; KERNAL
HIBASE  = $0288         ; high byte of the screen the KERNAL prints to
MODE    = $0291         ; $80: SHIFT + C= may not switch charsets
CLRSCR  = $E544         ; clear the screen at HIBASE

PTR     = $FB           ; zero page pointer ($FB-$FE are free in BASIC)

        JMP INIT        ; SYS 36864
        JMP EXIT        ; SYS 36867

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
        ; Clear the screen to code 0 (the space) and color RAM to white,
        ; hi-res. 4 pages each: $8000-$83FF also clears the sprite
        ; pointers, which nothing uses yet.
        LDA #<SCREEN
        STA PTR
        LDA #>SCREEN
        STA PTR+1
        LDA #<COLRAM
        STA PTR+2
        LDA #>COLRAM
        STA PTR+3
        LDX #4
        LDY #0
CLRLP:  LDA #0
        STA (PTR),Y
        LDA #WHITE
        STA (PTR+2),Y
        INY
        BNE CLRLP
        INC PTR+1
        INC PTR+3
        DEX
        BNE CLRLP
        RTS

EXIT:   LDA CI2PRA      ; video bank 0 (bits %11)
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
