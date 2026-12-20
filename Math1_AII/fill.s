; FILL: filled rectangles in hi-res color, for the Apple II port of Mathtest 1.
; Stands in for GW-BASIC's LINE (X1,Y1)-(X2,Y2),C,BF and for the PUT-drawn
; missile.
;
; From Applesoft:
;   CALL 4096,X1,Y1,X2,Y2,C   Fill X1-X2 (0-279), Y1-Y2 (0-191), corners
;                             included, in HCOLOR C (0-7).
; Draws on the page Applesoft's HPLOT uses (location 230), and nothing if
; that is not 32 or 64. X2 and Y2 are clipped to the screen; a rectangle
; with X1 > X2 or Y1 > Y2 draws nothing.
;
; Colors work as with HPLOT: green and orange show on odd columns, violet
; and blue on even ones, and each screen byte (7 pixels) has one palette.
;
; Built by tools/build.py with its small built-in assembler.

        .org $1000

CHKCOM  = $DEBE         ; require a comma at TXTPTR and step past it
FRMNUM  = $DD67         ; evaluate a numeric expression into FAC
GETADR  = $E752         ; FAC to a 16-bit number in LINNUM
GETBYT  = $E6F8         ; evaluate an expression 0-255 into X
LINNUM  = $50
HPAG    = $E6           ; hi-res page being drawn: $20 or $40
SCR     = $FA           ; screen row pointer (shared with HRCG)

        JMP FILL

NOFILL: RTS             ; early exits branch here

FILL:   JSR CHKCOM
        JSR FRMNUM
        JSR GETADR
        LDA LINNUM
        STA X1L
        LDA LINNUM+1
        STA X1H
        JSR CHKCOM
        JSR GETBYT
        STX Y1
        JSR CHKCOM
        JSR FRMNUM
        JSR GETADR
        LDA LINNUM
        STA X2L
        LDA LINNUM+1
        STA X2H
        JSR CHKCOM
        JSR GETBYT
        STX Y2
        JSR CHKCOM
        JSR GETBYT
        TXA
        AND #7
        ASL A
        TAX
        LDA PATTAB,X
        STA PAT
        LDA PATTAB+1,X
        STA PAT+1

        LDA HPAG        ; only draw on a real hi-res page
        CMP #$20
        BEQ PAGEOK
        CMP #$40
        BNE NOFILL
PAGEOK: LDA Y2          ; clip Y2 to 191
        CMP #192
        BCC Y2OK
        LDA #191
        STA Y2
Y2OK:   LDA Y2
        CMP Y1
        BCC NOFILL      ; Y2 < Y1
        LDA X2H         ; clip X2 to 279 ($0117)
        BEQ X2OK
        CMP #2
        BCS X2CLIP
        LDA X2L
        CMP #$18
        BCC X2OK
X2CLIP: LDA #$17
        STA X2L
        LDA #1
        STA X2H
X2OK:   LDA X2L         ; X2 < X1 draws nothing
        CMP X1L
        LDA X2H
        SBC X1H
        BCS XORDER
        RTS
XORDER:

        LDA X1L         ; first byte column and its mask
        LDX X1H
        JSR DIV7
        STY B1
        TAX
        LDA LMASKS,X
        STA LMASK
        LDA X2L         ; last byte column and its mask
        LDX X2H
        JSR DIV7
        STY B2
        TAX
        LDA RMASKS,X
        STA RMASK

        LDA Y1
        STA YC
ROWLP:  LDA YC
        JSR ROWADR
        LDY B1
BYTLP:  LDA #$7F        ; pixels of this byte inside the rectangle
        CPY B1
        BNE NOTL
        AND LMASK
NOTL:   CPY B2
        BNE NOTR
        AND RMASK
NOTR:   STA MASK
        EOR #$7F        ; keep the pixels outside it
        AND (SCR),Y
        STA KEEP
        TYA             ; color pattern for an even or odd byte column
        AND #1
        TAX
        LDA PAT,X
        AND MASK
        ORA KEEP
        STA KEEP
        LDA PAT,X       ; the byte takes the pattern's palette bit
        AND #$80
        ORA KEEP
        STA (SCR),Y
        INY
        CPY B2
        BCC BYTLP
        BEQ BYTLP
        INC YC
        LDA Y2
        CMP YC
        BCS ROWLP
FDONE:  RTS

; Divide A (low) / X (high), a number 0-279, by 7.
; Returns the quotient in Y and the remainder in A.
DIV7:   LDY #0
D7LP:   CPX #0
        BNE D7SUB
        CMP #7
        BCC D7DONE
D7SUB:  SEC
        SBC #7
        BCS D7NB
        DEX
D7NB:   INY
        BNE D7LP        ; always taken
D7DONE: RTS

; Point SCR at the start of screen line A (0-191) on page HPAG:
; HPAG*256 + (y AND 7)*$400 + ((y/8) AND 7)*$80 + INT(y/64)*$28
ROWADR: STA TMP
        LSR A
        LSR A
        LSR A
        STA TMP2        ; y/8
        AND #1          ; odd (y/8) adds $80 to the low byte
        BEQ RA0
        LDA #$80
RA0:    STA SCR
        LDA TMP         ; plus INT(y/64)*$28
        LSR A
        LSR A
        LSR A
        LSR A
        LSR A
        LSR A
        TAX
        LDA SCR
        CLC
        ADC THIRDS,X
        STA SCR
        LDA TMP2        ; high byte: ((y/8) AND 7)/2 + (y AND 7)*4 + page
        AND #7
        LSR A
        STA TMP2
        LDA TMP
        AND #7
        ASL A
        ASL A
        CLC
        ADC TMP2
        ADC HPAG
        STA SCR+1
        RTS

THIRDS: .byte $00,$28,$50
LMASKS: .byte $7F,$7E,$7C,$78,$70,$60,$40   ; pixels from column R on
RMASKS: .byte $01,$03,$07,$0F,$1F,$3F,$7F   ; pixels up to column R
; Even and odd byte column patterns for HCOLOR 0-7
PATTAB: .byte $00,$00, $2A,$55, $55,$2A, $7F,$7F
        .byte $80,$80, $AA,$D5, $D5,$AA, $FF,$FF

X1L:    .byte 0
X1H:    .byte 0
X2L:    .byte 0
X2H:    .byte 0
Y1:     .byte 0
Y2:     .byte 0
YC:     .byte 0
B1:     .byte 0
B2:     .byte 0
LMASK:  .byte 0
RMASK:  .byte 0
MASK:   .byte 0
KEEP:   .byte 0
PAT:    .byte 0,0
TMP:    .byte 0
TMP2:   .byte 0
