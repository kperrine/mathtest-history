10 REM MATHTEST C64 SOUND TEST
11 REM 1-4 PLAY THE TUNES (SYS 36903,N), 5-8 THE SOUND EFFECTS (SYS 36900,N),
12 REM C CLICKS (SYS 36906). TUNES 2 AND 3 PLAY ON WHILE THE MENU WAITS; A
13 REM KEY STOPS ANY TUNE AFTER ITS NOTE. THE CLICK'S SETTINGS (36917-36922)
14 REM CHANGE WITH Q/A, W/S, E/D, R (NOISE, TRIANGLE, SAW, PULSE), T/G AND V.
15 REM EACH CHANGE CLICKS. <- QUITS.
20 IF LD = 0 THEN LD = 1: LOAD "MATHLIB",8,1
30 POKE 55,0: POKE 56,128: CLR
40 SYS 36864: PS = 36870: FI = 36873:CB = 36917
100 REM MENU
110 SYS FI,0,0,319,199,0
120 SYS PS,2,9,"Mathtest C64 sound test"
130 FOR I = 1 TO 9: READ N$: SYS PS,3 + I,4,N$: NEXT I: RESTORE
140 SYS PS,14,4,"Click settings (POKE 36917-36922):"
150 SYS PS,21,4,"Q/A cutoff  W/S frequency  E/D decay"
160 SYS PS,22,4,"R waveform  T/G resonance  V voice 2"
170 SYS PS,25,10,"<- quits"
200 FOR I = 0 TO 5:V = PEEK(CB + I): SYS PS,15 + I,6,STR$(CB + I) + ": " + MID$("cutoff    frequency decay     waveform  resonance voice 2   ",I * 10 + 1,10) + STR$(V) + "   ": NEXT I
210 GET K$: IF K$ = "" THEN 210
220 IF K$ = CHR$(95) THEN SYS 36867: END
230 IF K$ = "C" OR K$ = CHR$(195) THEN SYS 36906: GOTO 210
240 A = 0:D = 0: IF K$ = "Q" THEN A = 0:D = 1
250 IF K$ = "A" THEN A = 0:D = - 1
260 IF K$ = "W" THEN A = 1:D = 4
270 IF K$ = "S" THEN A = 1:D = - 4
280 IF K$ = "E" THEN A = 2:D = 1
290 IF K$ = "D" THEN A = 2:D = - 1
300 IF K$ = "T" THEN A = 4:D = 16
310 IF K$ = "G" THEN A = 4:D = - 16
315 IF K$ = "V" THEN V = 1 + (PEEK(CB + 5) > 0): POKE CB + 5,V: SYS 36906: GOTO 200
320 IF K$ = "R" THEN V = PEEK(CB + 3) * 2: V = V + 240 * (V > 128): POKE CB + 3,V: SYS 36906: GOTO 200
330 IF D THEN V = PEEK(CB + A) + D: IF V >= 0 AND V <= 255 THEN POKE CB + A,V: SYS 36906: GOTO 200
340 IF D THEN 210
350 K = VAL(K$): IF K < 1 OR K > 8 THEN 210
360 SYS PS,23,4,"Playing " + K$ + "    "
370 IF K < 5 THEN SYS 36903,K
380 IF K > 4 THEN SYS 36900,K - 4
390 SYS PS,23,4,"Done          ": GOTO 210
900 DATA "1  Tune 1: new game (MF)","2  Tune 2: a hit (MB)","3  Tune 3: a hit (MB)"
910 DATA "4  Tune 4: the goal (MF)","5  SOUND 700,5: correct (a ding)"
920 DATA "6  SOUND 37,14: no answer","7  SOUND 37,4: missed at the top"
930 DATA "8  SOUND 37,8: missed","C  Click"
