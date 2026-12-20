; HRCG: Hi-res character generator for the Apple II port of Mathtest 1.
;
; Draws one 7x8 character cell on hi-res page 1 using the Mathtest font
; converted from ../MATH1/SMCHARST.DAT. The cell is overwritten (like
; GW-BASIC's PUT ... PSET), so drawing also erases what was there.
;
; From Applesoft:  POKE 6,ASC(c$): POKE 7,col: POKE 8,row: CALL 3072
;   col = 0-39, row = 0-23. Codes 32-127 are drawn; others are ignored.
;
; Built by tools/build.py with its small built-in assembler.

        .org $0C00

CHAR    = $06           ; character code (high bit ignored)
COL     = $07           ; text column 0-39
ROW     = $08           ; text row 0-23
SCR     = $FA           ; pointer into hi-res screen
FNT     = $FC           ; pointer into font

DRAWCH: LDX ROW
        CPX #24
        BCS DONE
        LDA COL
        CMP #40
        BCS DONE
        CLC
        ADC ROWLO,X     ; low bytes max out at $D0, so col never carries
        STA SCR
        LDA ROWHI,X
        STA SCR+1

        LDA #0          ; FNT = FONT + (CHAR - 32) * 8
        STA FNT+1
        LDA CHAR
        AND #$7F
        SEC
        SBC #32
        BCC DONE
        ASL A
        ROL FNT+1
        ASL A
        ROL FNT+1
        ASL A
        ROL FNT+1
        CLC
        ADC #<FONT
        STA FNT
        LDA FNT+1
        ADC #>FONT
        STA FNT+1

        LDY #0          ; Y walks the 8 glyph rows
        LDX #0          ; X stays 0 so (SCR,X) is a plain indirect store
LOOP:   LDA (FNT),Y
        STA (SCR,X)
        LDA SCR+1       ; next scanline of a text cell is $400 further
        CLC
        ADC #4
        STA SCR+1
        INY
        CPY #8
        BNE LOOP
DONE:   RTS

; Address of the top scanline of each text row:
; $2000 + (row AND 7) * $80 + INT(row / 8) * $28
ROWLO:  .byte $00,$80,$00,$80,$00,$80,$00,$80
        .byte $28,$A8,$28,$A8,$28,$A8,$28,$A8
        .byte $50,$D0,$50,$D0,$50,$D0,$50,$D0
ROWHI:  .byte $20,$20,$21,$21,$22,$22,$23,$23
        .byte $20,$20,$21,$21,$22,$22,$23,$23
        .byte $20,$20,$21,$21,$22,$22,$23,$23

; 96 glyphs (codes 32-127), 8 bytes each, top row first.
; Bit 0 is the leftmost pixel; bit 7 (color group) is left clear.
FONT:   .incbin "build/font.bin"
