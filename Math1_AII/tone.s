; TONE: speaker tone generator for the Apple II port of Mathtest 1.
;
; From Applesoft:
;   CALL 4608,N,C   Sound C half-waves, each about 5.02*N+36 cycles long
;                   (frequency = 510250 / (5.02*N+36) Hz). N is 1-32767.
;   CALL 4611,N,C   The same length of time in silence: a rest.
; mathtest.bas works N and C out from frequencies and durations.
;
; Built by tools/build.py with its small built-in assembler.

        .org $1200

CHKCOM  = $DEBE         ; require a comma at TXTPTR and step past it
FRMNUM  = $DD67         ; evaluate a numeric expression into FAC
GETADR  = $E752         ; FAC to a 16-bit number in LINNUM
LINNUM  = $50
SPKR    = $C030         ; touching it toggles the speaker
KBD     = $C000         ; read harmlessly instead for a rest

        JMP TONE        ; CALL 4608,N,C
        JMP REST        ; CALL 4611,N,C

TONE:   LDA #<SPKR
        BNE SETUP       ; always taken
REST:   LDA #<KBD
SETUP:  STA CLICK+1     ; point the BIT below at the speaker or keyboard
        JSR CHKCOM
        JSR FRMNUM
        JSR GETADR
        LDA LINNUM
        STA PLO
        LDA LINNUM+1
        STA PHI
        JSR CHKCOM
        JSR FRMNUM
        JSR GETADR
        LDA LINNUM
        STA CLO
        LDA LINNUM+1
        STA CHI
        LDA PLO         ; the delay below counts a low byte of 0 as 256,
        BNE PCOUNT      ; so take that 256 off the high byte
        DEC PHI
PCOUNT: LDA CLO
        ORA CHI
        BEQ TDONE

TLOOP:
CLICK:  BIT SPKR        ; operand low byte patched by SETUP
        LDY PLO
        LDX PHI
DELAY:  DEY             ; 5 cycles per unit of N
        BNE DELAY
        DEX
        BPL DELAY
        LDA CLO         ; count down the half-waves
        BNE DECLO
        DEC CHI
DECLO:  DEC CLO
        LDA CLO
        ORA CHI
        BNE TLOOP
TDONE:  RTS

PLO:    .byte 0
PHI:    .byte 0
CLO:    .byte 0
CHI:    .byte 0
