; TONE: speaker tones, rests and timed waits for the Apple II port of
; Mathtest 1.
;
; From Applesoft:
;   CALL 4608,N,C   Sound C half-waves, each about 5.02*N+36 cycles long
;                   (frequency = 510250 / (5.02*N+36) Hz). N is 1-32767.
;   CALL 4611,N,C   The same length of time in silence: a rest.
;   CALL 4614,T     Wait T hundredths of a second (0-65535), or until a
;                   key is pressed: the key is left for BASIC to read.
;                   PEEK(4617) + 256 * PEEK(4618) is then the time left.
;                   Timing counts cycles, so it doesn't depend on how fast
;                   the BASIC around it runs.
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
        JMP WAIT        ; CALL 4614,T
LEFT:   .byte 0,0       ; 4617-4618: hundredths left when WAIT returned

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

; Each hundredth of a second is 4 passes of WY trips round WIN, 11 cycles
; each, with the keyboard read every trip: about 10212 cycles in all, near
; 10205 (a hundredth of 1.0205 MHz).
WY      = 231
WAIT:   JSR CHKCOM
        JSR FRMNUM
        JSR GETADR
        LDA LINNUM
        STA LEFT
        LDA LINNUM+1
        STA LEFT+1
WLOOP:  LDA LEFT
        ORA LEFT+1
        BEQ WDONE
        LDX #4
WPASS:  LDY #WY
WIN:    LDA KBD         ; a key waiting ends the wait
        BMI WDONE
        DEY
        BNE WIN
        DEX
        BNE WPASS
        LDA LEFT        ; one hundredth fewer to go
        BNE WDEC
        DEC LEFT+1
WDEC:   DEC LEFT
        JMP WLOOP
WDONE:  RTS

PLO:    .byte 0
PHI:    .byte 0
CLO:    .byte 0
CHI:    .byte 0
