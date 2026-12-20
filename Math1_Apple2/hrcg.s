; HRCG: Hi-res character generator for the Apple II port of Mathtest 1.
;
; Draws text in 7x8 cells (40 columns x 24 rows) using the Mathtest font
; converted from ../MATH1/SMCHARST.DAT. Each cell is overwritten, like
; GW-BASIC's PUT ... PSET, so spaces black out whatever was there.
;
; Drawing goes to the hi-res page Applesoft's HPLOT and XDRAW use
; (location 230: 32 for page 1, 64 for page 2), so POKE 230 selects it.
;
; From Applesoft:
;   CALL 3075,R,C,S$   Draw string S$ (any string expression) starting at
;                      row R (1-24), column C (1-40), like VTAB/HTAB.
;                      Text wraps from column 40 to the next row. If R or
;                      C is out of range, nothing is drawn.
;   CALL 3072          Draw one character: POKE 6,code: POKE 7,column 0-39:
;                      POKE 8,row 0-23 first.
; Codes 32-127 are drawn; other codes and cells off the screen are skipped.
;
; Built by tools/build.py with its small built-in assembler.

        .org $0C00

; Zero page (locations Applesoft and DOS leave free)
CHAR    = $06           ; character code (high bit ignored)
COL     = $07           ; text column 0-39
ROW     = $08           ; text row 0-23
LEN     = $09           ; characters left to draw in the string
SCR     = $FA           ; pointer into hi-res screen
FNT     = $FC           ; pointer into font

; Applesoft
INDEX   = $5E           ; ROM temporary pointer, used here for the string
HPAG    = $E6           ; hi-res page being drawn: $20 or $40
CHKCOM  = $DEBE         ; require a comma at TXTPTR and step past it
FRMEVL  = $DD7B         ; evaluate an expression into FAC
FRESTR  = $E5FD         ; check FAC is a string, free it if temporary:
                        ; returns A = length, X/Y = address low/high
GETBYT  = $E6F8         ; evaluate an expression 0-255 into X

        JMP DRAWCH      ; CALL 3072
        JMP DRAWSTR     ; CALL 3075,R,C,S$

; CALL leaves TXTPTR just past its address, so the arguments that follow
; can be read with the same ROM routines Applesoft uses itself.
DRAWSTR: JSR CHKCOM
        JSR GETBYT      ; row, 1-based
        DEX
        STX ROW
        JSR CHKCOM
        JSR GETBYT      ; column, 1-based
        DEX
        STX COL
        JSR CHKCOM
        JSR FRMEVL
        JSR FRESTR      ; TYPE MISMATCH ERROR if not a string
        STA LEN
        STX INDEX
        STY INDEX+1
        LDA ROW         ; a start off the screen draws nothing
        CMP #24         ; (a 0 became $FF at DEX, so it fails too)
        BCS STRDONE
        LDA COL
        CMP #40
        BCS STRDONE
STRLP:  LDA LEN
        BEQ STRDONE
        LDY #0
        LDA (INDEX),Y
        STA CHAR
        JSR DRAWCH
        INC INDEX
        BNE STRNXT
        INC INDEX+1
STRNXT: DEC LEN
        INC COL
        LDA COL
        CMP #40
        BCC STRLP
        LDA #0          ; wrap to the start of the next row
        STA COL
        INC ROW
        BCS STRLP       ; carry still set from CMP: always taken
STRDONE: RTS

DRAWCH: LDA HPAG        ; draw only on a real hi-res page, so a stray
        CMP #$20        ; value in 230 can't overwrite the program
        BEQ PAGEOK
        CMP #$40
        BNE DONE
PAGEOK: LDX ROW
        CPX #24
        BCS DONE
        LDA COL
        CMP #40
        BCS DONE
        CLC
        ADC ROWLO,X     ; low bytes max out at $D0, so col never carries
        STA SCR
        LDA ROWHI,X
        CLC
        ADC HPAG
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

; Offset from the page start of the top scanline of each text row:
; (row AND 7) * $80 + INT(row / 8) * $28
ROWLO:  .byte $00,$80,$00,$80,$00,$80,$00,$80
        .byte $28,$A8,$28,$A8,$28,$A8,$28,$A8
        .byte $50,$D0,$50,$D0,$50,$D0,$50,$D0
ROWHI:  .byte $00,$00,$01,$01,$02,$02,$03,$03
        .byte $00,$00,$01,$01,$02,$02,$03,$03
        .byte $00,$00,$01,$01,$02,$02,$03,$03

; 96 glyphs (codes 32-127), 8 bytes each, top row first.
; Bit 0 is the leftmost pixel; bit 7 (color group) is left clear.
FONT:   .incbin "build/font.bin"
