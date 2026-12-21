; CHORUS: the "Correct!" beep for the Apple II port of Mathtest 1, a
; classic two-voice beep.
;
; From Applesoft:
;   CALL 4992       Sound the beep, about 0.27 second.
;
; Two counters, one reloaded every $30 passes of the loop and the other
; every $31, both toggle the speaker. The two slightly different pitches
; beat against each other, which gives the beep its thick, rich sound. As
; in the routines this is modeled on, passes that toggle take a little
; longer than ones that don't; that unevenness is part of the sound.
; The loop runs 256 passes OUTER times, setting the beep's length.
;
; Built by tools/build.py with its small built-in assembler.

        .org $1380

SPKR    = $C030         ; touching it toggles the speaker
C2      = $FA           ; voice 2 counter (shared scratch with HRCG and FILL)
LENGTH  = 60            ; times through the 256-pass loop

CHORUS: LDA #LENGTH
        STA OUTER
        LDY #$FF        ; passes in the first time through
        LDX #$30        ; voice 1 period
        LDA #$31        ; voice 2 period, slightly detuned
        STA C2

TICK:   DEX             ; voice 1
        BNE CHECK2
        BIT SPKR
        LDX #$30
CHECK2: DEC C2          ; voice 2
        BNE NEXT
        BIT SPKR
        LDA #$31
        STA C2
NEXT:   DEY
        BNE TICK
        DEC OUTER       ; Y is 0 now, so each further time is 256 passes
        BNE TICK
        RTS

OUTER:  .byte 0
