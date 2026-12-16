DECLARE SUB commonstrings (num%, ypos%)
'MATHSUPP.BAS - Mathtest 3.10-S support routines
'Copyr. (C) Kenneth Perrine, 1998

DECLARE SUB gamethree (sc%, ms%, ret%, s%)
DECLARE SUB putdialog (x1%, y1%, x2%, y2%, t$)
DECLARE SUB helpscr (sq%, s%)
DECLARE SUB screenflash (s%, ss%, x%, y%)
DECLARE SUB center (l%, s$, c1%, c2%, c3%)
DECLARE SUB makenumst (t%, ns$)
DECLARE SUB bignumber (nc%, nr%, ns$)
DECLARE SUB quickload (file$, potr%, offs AS LONG, ff AS LONG, bytes AS LONG)
DECLARE SUB bplay (a$)
DECLARE SUB putsh (n%, x%, y%, t%)
DECLARE SUB waitnote ()
DECLARE SUB bsound CDECL ALIAS "_bsound" (BYVAL pitch!, BYVAL duration!)
DECLARE SUB prnt (r%, c%, s$)
DECLARE SUB blockmove CDECL (BYVAL segval%, BYVAL offval%, BYVAL segval2%, BYVAL offval2%, BYVAL num%)
DECLARE SUB clearnote CDECL
DECLARE SUB clearbuf CDECL (BYVAL offval%, BYVAL segval%)
DECLARE SUB placebuf CDECL (BYVAL offval%, BYVAL segval%, BYVAL offval2%, BYVAL offseg2%, BYVAL x%)
DECLARE SUB mplay CDECL ALIAS "_bplay" (BYVAL a AS INTEGER, BYVAL B AS INTEGER)
DECLARE SUB cgatoega CDECL (BYVAL segval%, BYVAL offval%, BYVAL segval2%, BYVAL offval2%, BYVAL cl0%, BYVAL cl1%, BYVAL cl2%, BYVAL cl3%)
DECLARE SUB integocheck CDECL ALIAS "_integocheck" (BYVAL segval%, BYVAL offval%, BYVAL length%, BYVAL segval2%, BYVAL offval2%)
DECLARE SUB integoasci CDECL ALIAS "_integoasci" (BYVAL segval%, BYVAL offval%, BYVAL length%, BYVAL segval2%, BYVAL offval2%)
DECLARE SUB bplay (a$)
DECLARE SUB screenflash (s%, ss%, x%, y%)
DECLARE FUNCTION integrity% (p%)
DECLARE FUNCTION prntcga% CDECL ALIAS "_prntcga" (BYVAL c%, BYVAL a AS INTEGER, BYVAL B AS INTEGER, BYVAL offval%, BYVAL segval%, BYVAL offval2%, BYVAL segval2%, BYVAL offval3%, BYVAL segval3%)
DECLARE FUNCTION checknote% CDECL
DECLARE FUNCTION rand% (lo%, hi%)
DECLARE FUNCTION showgoal% (os%, s%, ga%, gameadjust%, gl%, drill%, sc%, drillmax%, maxscore%)
DECLARE FUNCTION poll% (tm%, wt%)
DECLARE FUNCTION timing% CDECL (BYVAL x%)

   TYPE preftype
      carryvisible AS INTEGER
   END TYPE
  
   DEFINT A-Z
   COMMON SHARED EGA, pref AS preftype

   REM $STATIC
   DIM scrbuf(8001), cl(99), helpocc AS INTEGER

   REM $DYNAMIC

shapedata:
   DATA 0,-1,-1,-1,-1,-1,-1,-1,110,7,113,34,447,34,34,35,58,69,98,132
   DATA 50,74,72,38,78,72,34,34,50,50,50,50,27,27,14,39,9,18,44,90,197,366,36
   DATA 56,88,24,29,24,29,17,34,5,5,5,5,5,5,5,5,5,5,999

colordata:
   DATA 0,7,4,2,0,11,12,7,0,2,2,14
   DATA 0,12,1,11,0,11,2,3,0,3,1,11,0,12,1,11,0,12,1,11,0,12,1,11,0,12,1,11
   DATA 0,12,1,11,0,12,1,11,0,12,1,11,0,12,1,11,0,12,1,11,0,12,1,11,0,12,1,11
   DATA 0,12,1,11,0,12,1,11,0,12,1,11,0,12,1,11,0,12,1,11,0,12,1,11,0,12,1,11
   DATA 0,5,2,3,0,5,2,3,0,5,2,3,0,5,2,3,0,11,2,14,0,11,2,14,0,11,2,14
   DATA 0,11,2,14,0,11,2,14,0,11,2,14,0,12,1,11,0,8,1,12,0,8,1,8
   DATA 0,1,2,3,0,1,2,3,0,1,2,3,0,1,2,3,0,1,2,3,0,1,2,3

goaldata:
   DATA 261,130,261,130,196,130,261,130,261,130,293,130
   DATA 293,130,392,130,392,130,0,0,440,98,440,98,349,98
   DATA 349,98,440,98,440,98,523,130,523,130,523,130
   DATA 32767,32767,293,174,293,174,246,174,246,174,293,174,293,174
   DATA 261,164,261,164,261,146,261,146,261,164,261,164

flydata:
   DATA -3,-1,-2,-2,-1,-3,1,-3,2,-2,3,-1,3,1,2,2,1,3,-1,3,-2,2,-3,1

databanke3:
   DATA 156,2,156,5,156,9,158,18,160,30,162,36,165,48,168,58

REM $STATIC
SUB bignumber (nc, nr, ns$)
  
   uc = 0
   FOR iu = 1 TO LEN(ns$)
      ci = ASC(MID$(ns$, iu, 1))
      IF ci = 32 THEN nc = nc + 7: GOTO bgnbsp
      IF ci = ASC("|") THEN
         LINE (nc, nr + 2)-(nc + 5, nr + 2), 3: LINE (nc, nr + 3)-(nc + 5, nr + 3), 3
         nc = nc + 7: GOTO bgnbsp
      END IF
      IF ci = ASC("+") OR ci = ASC("-") THEN
         LINE (nc, nr + 7)-(nc + 5, nr + 7), 3
         LINE (nc, nr + 8)-(nc + 5, nr + 8), 3
         IF ci = ASC("-") THEN GOTO plusnend
         LINE (nc + 2, nr + 4)-(nc + 2, nr + 11), 3
         LINE (nc + 3, nr + 4)-(nc + 3, nr + 11), 3
plusnend:
         nc = nc + 7
         GOTO bgnbsp
      END IF
      IF ci = ASC("_") THEN
         IF uc = 0 THEN uc = nc
         LINE (nc, nr + 14)-(nc + 7, nr + 14), 3
         LINE (nc, nr + 15)-(nc + 7, nr + 15), 3
         GOTO plusnend
      END IF
      p1 = nr: p2 = nc
      CALL prnt(p1, p2, "@Z@x" + CHR$(ci))
      nr = nr + 8
      ci = ci + 1
      p1 = nr: p2 = nc
      CALL prnt(p1, p2, "@Z@x" + CHR$(ci))
      nr = nr - 8
      nc = nc + 8
bgnbsp:
   NEXT iu

END SUB

SUB bplay (a$)

   a$ = a$ + CHR$(0)
   mplay SADD(a$), VARSEG(a$)


END SUB

SUB center (l, s$, c1, c2, c3)
   FOR i = 1 TO LEN(s$)
      t = t + 1
      IF t = 1 THEN e = e + ASC(MID$(s$, i, 1))
      IF t = 2 THEN f = f + ASC(MID$(s$, i, 1))
      IF t = 3 THEN t = 0: g = g + ASC(MID$(s$, i, 1))
   NEXT i
   IF e <> c1 AND c1 <> 925 THEN o = -1
   IF f <> c2 AND c2 <> 791 THEN o = -1
   IF g <> c3 AND c3 <> 1427 THEN o = -1

   IF o THEN
      i = timing(2)
      PRINT CHR$(7)
      END
   END IF
 
   LOCATE l, 41 - LEN(s$) \ 2
   PRINT s$;

END SUB

SUB commonstrings (num, ypos)
   SELECT CASE num
      CASE 1:
         prnt ypos, -1, "@ZIn the next game, try to throw a"
         prnt ypos + 11, -1, "@Zball at the flying box.  Use the"
         prnt ypos + 22, -1, "@Z@x<@r and @x=@r keys to aim, and press the"
         prnt ypos + 33, -1, "@Zspace bar to throw a ball."
      CASE 2:
         prnt ypos, -1, "@ZIn the next game, try to hit the ball"
         prnt ypos + 11, -1, "@Zwith the light-beam.  Aim the beam by"
         prnt ypos + 22, -1, "@Zusing the @x>@r and @x?@r keys, and send"
         prnt ypos + 33, -1, "@Zthe beam by pressing the space bar."
         prnt ypos + 44, -1, "@ZGood luck!"
      CASE 3:
         prnt ypos, -1, "@ZYou will be launching the rocket at"
         prnt ypos + 11, -1, "@Zthe " + CHR$(34) + "TEST" + CHR$(34) + "."
   END SELECT
END SUB

SUB drillsound (s)
   ti = INT(RND(1) * 6) + 1
   SELECT CASE ti
      CASE 1
         FOR i = 1 TO 6
            IF s THEN
               bsound 392, .3
               bsound 493, .3
            ELSE
               bsound 0, .6
            END IF
         NEXT i
         FOR i = 1 TO 8
            IF s THEN
               bsound 523, .3
               bsound 330, .3
            ELSE
               bsound 0, .6
            END IF
         NEXT i

      CASE 2
         FOR i = 100 TO 800 STEP 130
            FOR j = 10 TO 100 STEP 20
               IF s THEN bsound j + i, .3 ELSE bsound 0, .3
            NEXT j
         NEXT i

      CASE 3
         IF s THEN
            bsound 300, 2
            bsound 400, 4
         ELSE
            bsound 0, 6
         END IF

      CASE 4
         IF s THEN
            bsound 600, 2
            bsound 800, 4
         ELSE
            bsound 0, 6
         END IF

      CASE 5
         IF s THEN bplay "mfo3<g32>c32e32g16e32g16"

      CASE 6
         IF s THEN
            'FOR d! = 1 TO .1 STEP -.2
            '   bsound 500, d!
            '   bsound 250, d!
            '   bsound 32765, d!
            'NEXT d!
            bplay "mfo3c16e16g16>c16"
         ELSE
            bsound 0, 6
         END IF

   END SELECT

END SUB

SUB gameone (s, drill, ec, x, y, sc, ms, p1, ft)

   SHARED scrbuf()

   IF EGA THEN p1 = 5: p2 = 6 ELSE p1 = 1: p2 = 2
   LINE (0, 161)-(319, 190), p1, BF
   LINE (0, 190)-(319, 190), p2
   CALL prnt(-25, -1, "Score:@FB" + STR$(sc) + "@FD - Misses:@FB" + STR$(ms))
   y = 130: tr = 0: dl = 2
   putsh 7, 145, y, 0
   WHILE INKEY$ <> ""
   WEND
   IF EGA THEN
      PALETTE 15, 11
      PALETTE 9, 14
   END IF
animtest:
22 sq = 10
   FOR x = 1 TO 200 STEP INT(RND(1) * 3) + 4
      putsh 10, x, 2, 1
      FOR d = 1 TO dl
      p1 = timing(4)
         a$ = INKEY$
         IF a$ = CHR$(27) THEN
            IF EGA THEN
               PALETTE 15, 15
               PALETTE 9, 9
            END IF
            ec = 5
            EXIT SUB
         END IF
         IF RIGHT$(a$, 1) = ";" THEN helpscr sq, s: a$ = ""
         IF a$ <> "" AND tr = 0 THEN
            tr = 1
            IF s THEN bsound 300, .2 ELSE bsound sl, .2
            IF s THEN bsound 200, .1 ELSE bsound sl, .1
         END IF
         IF y < 24 AND x > 146 AND x < 162 THEN GOTO gotthetest
         IF y < 5 THEN GOTO nope
         IF tr = 1 THEN y = y - 5
         IF y < 130 THEN putsh 7, 145, y + 5, 1: putsh 8, 150 + rand(1, 7), y + 26, 1
         IF y = 130 THEN putsh 7, 145, y, 0
         IF y < 130 THEN putsh 7, 145, y, 1
         IF y = 130 THEN putsh 7, 145, y, 0
      WHILE poll(p1, 7)
      WEND

      NEXT d
      putsh 10, x, 2, 1: NEXT x
   GOTO didntget
nope:
23 ms = ms + 1
   bplay "mf"
   FOR t! = .1 TO .9 STEP .1
      IF s THEN bsound 100, t! ELSE bsound sl, t!
      IF s THEN bsound 200, .1 ELSE bsound sl, .1
      IF s THEN bsound 0, .1 ELSE bsound sl, .1
   NEXT t!
   PLAY "mb"
   ec = 2
   EXIT SUB

didntget:
   ms = ms + 1
   FOR i = 600 TO 1000 STEP 100: IF s THEN bsound i, 2 ELSE bsound sl, 2
   NEXT i
   IF s THEN bsound 100, 5 ELSE bsound sl, 5
   prnt 90, -1, "Missed..."
   IF y = 130 THEN
      prnt 106, -1, "Next time, hit a key to launch"
      prnt 115, -1, "the rocket!"
      WHILE INKEY$ <> ""
      WEND
      WHILE INKEY$ = ""
      WEND
   ELSE
      t! = TIMER
      WHILE TIMER < t! + 2
      WEND
   END IF
   ec = 2
   EXIT SUB

gotthetest:
24 ss = 1: screenflash s, ss, x, y
   sc = sc + 1: tr = x - 8
   putsh 7, 145, y, 1
   putsh 9, tr, 1, 1
   IF EGA THEN PALETTE 0, 8 ELSE COLOR 8
   FOR i = 1 TO 10
      d = timing(4)
      IF s THEN bsound rand(0, 70) + 39, .1 ELSE bsound sl, .1
      IF s THEN bsound 0, .1 ELSE bsound sl, .1
      x = rand(0, 4) - 2: y = rand(0, 3) + 1
      putsh 9, tr + x, 1 + y, 1: IF s THEN bsound rand(0, 50) + 39, .08 ELSE bsound sl, .08
      putsh 9, tr + x, 1 + y, 1
      IF s THEN bsound rand(0, 80) + 39, .1 ELSE bsound sl, .1
      j = 160 - i * 14
      IF j < 34 THEN j = 34
      LINE (150, j)-(180, j + 14), 0, BF
      WHILE poll(d, 4)
      WEND
   NEXT i
   IF EGA THEN PALETTE 0, 0 ELSE COLOR 0
   LINE (130, 0)-(190, 50), 0, BF
   ft = 0
   j = INT(RND(1) * 6) + 1
   ON j GOTO effect1, effect2, effect3, effect4, effect5, effect6
effect6:
97 bplay "mf"
   d = 0
   FOR j = 0 TO 89: scrbuf(j) = 0: NEXT j
   FOR j = 0 TO 83 STEP 6
      scrbuf(j) = rand(0, 14) + 151
      scrbuf(j + 1) = rand(0, 32) + 3
      scrbuf(j + 2) = rand(0, 24) - 12
      scrbuf(j + 3) = 1
      scrbuf(j + 4) = 0
      scrbuf(j + 5) = 0
   NEXT j
effect6loop:
   i = 0
   FOR j = 0 TO 89
      scrbuf(j + 60) = scrbuf(j)
   NEXT j
   FOR j = 0 TO 83 STEP 6
      m = 0
      LINE (scrbuf(j + 90), scrbuf(j + 91))-(scrbuf(j + 90) + 1, scrbuf(j + 91) + 1), 0, BF
      scrbuf(j + 5) = scrbuf(j + 5) + 1
      scrbuf(j + 3) = scrbuf(j + 3) + scrbuf(j + 5)
      scrbuf(j + 1) = scrbuf(j + 1) + scrbuf(j + 3)
      IF scrbuf(j + 1) >= 159 THEN
         IF scrbuf(j + 91) < 160 THEN
            m = 1
            IF s THEN bsound 200, .1 ELSE bsound sl, .1
         END IF
         scrbuf(j + 1) = 160: i = i + 1
      ELSE
         scrbuf(j) = scrbuf(j) + scrbuf(j + 2)
      END IF
      LINE (scrbuf(j), scrbuf(j + 1))-(scrbuf(j) + 1, scrbuf(j + 1) + 1), 3, BF
      IF m = 0 THEN
         IF d THEN
            IF s THEN bsound 1200 - scrbuf(j + 1) * 4, .1 ELSE bsound sl, .1
         END IF
      END IF
   NEXT j
   IF i < 8 THEN d = -1: GOTO effect6loop
   ec = 3
   EXIT SUB

effect5:
25 bplay "mf"
   FOR i = 12 TO 1 STEP -1
      putsh 10, 156, 2, 1: GOSUB effect5sup
      IF s THEN bsound 400, .04 ELSE bsound sl, .04
      putsh 10, 156, 2, 1
      putsh 10, 154, 2, 1: GOSUB effect5sup
      IF s THEN bsound 400, .04 ELSE bsound sl, .04
      putsh 10, 154, 2, 1
      IF INKEY$ = CHR$(27) THEN ec = 3: EXIT SUB
   NEXT i
   putsh 10, 156, 2, 1
   bplay "mb"
   IF s THEN bsound 400, .8 ELSE bsound sl, .8
   IF s THEN bsound 200, .8 ELSE bsound sl, .8
   IF s THEN bsound 500, .8 ELSE bsound sl, .8
   IF s THEN bsound 700, .8 ELSE bsound sl, .8
   IF s THEN bsound 1000, 1 ELSE bsound sl, 1
   putsh 10, 156, 2, 1
   x = 162
   FOR x1 = 150 TO 0 STEP -7
      d = timing(4)
      putsh 13, x, 2, 1: putsh 12, x1, 2, 1
      WHILE poll(d, 5)
      WEND
      putsh 13, x, 2, 1: putsh 12, x1, 2, 1
      IF INKEY$ = CHR$(27) THEN ec = 3: EXIT SUB
      x = x + 6: IF x > 310 THEN ec = 3: EXIT SUB
   NEXT x1
   ec = 3
   EXIT SUB
  
effect5sup:
   d = timing(4)
   WHILE poll(d, i * 3)
   WEND
   IF s THEN bsound 400, .01 ELSE bsound sl, .01
   RETURN

effect4:
   bplay "mb"
26 FOR i = 100 TO 1000 STEP 10
      IF i = 100 THEN putsh 10, 156, 2, 0
      IF i = 330 THEN putsh 41, 156, 2, 0
      IF i = 550 THEN putsh 42, 155, 2, 0
      IF i = 780 THEN putsh 43, 155, 2, 0
      x = rand(0, 100): x = x - 50
      IF s THEN bsound i + x, .08 ELSE bsound sl, .08
      IF s THEN bsound 0, .1 ELSE bsound sl, .1
   NEXT i
   ec = 3
   EXIT SUB

effect3:
27 RESTORE databanke3
   bplay "mf"
   FOR i = 1 TO 8
      READ x, y
      FOR j = 1 TO 2
         IF i = 1 THEN putsh 10, x, y, 1
         IF i = 2 THEN putsh 19, x, y, 1
         IF i = 3 THEN putsh 20, x, y, 1
         IF i = 4 THEN putsh 21, x, y, 1
         IF i = 5 THEN putsh 22, x, y, 1
         IF i = 6 THEN putsh 23, x, y, 1
         IF i = 7 THEN putsh 24, x, y, 1
         IF i = 8 THEN putsh 25, x, y, 1
         IF j = 1 THEN
            bsound sl, 1.2
            IF s THEN bsound 1000 - i * 100, .5 ELSE bsound sl, .5
            IF s THEN bsound 100 - i * 2, .6 ELSE bsound sl, .6
         END IF
      NEXT j
      IF INKEY$ = CHR$(27) THEN ec = 3: EXIT SUB
   NEXT i
   FOR i = 66 TO 127 STEP 8
      putsh 25, 168, i, 0
      LINE (168, i - 8)-(176, i - 1), 0, BF
      bsound sl, 1.6
      IF s THEN bsound 200 - i, .09 ELSE bsound sl, .09
      IF INKEY$ = CHR$(27) THEN ec = 3: EXIT SUB
   NEXT i
   bplay "mb"
   putsh 25, 168, i, 1
   putsh 25, 168, 136, 0
   putsh 31, 164, 161, 0
   x = 167: y = i + 8
   ec = 1
   EXIT SUB

effect2:
   bplay "mb"
28 FOR m = 1 TO 3
      FOR i = 1 TO 11
         FOR j = 1 TO 2
            IF j = 1 THEN t = timing(4)
            IF i = 1 OR i = 7 OR i = 11 THEN putsh 10, 156, 2, 1
            IF i = 2 OR i = 6 THEN putsh 26, 156, 2, 1
            IF i = 3 OR i = 5 THEN putsh 27, 156, 2, 1
            IF i = 4 THEN putsh 27, 156, 2, 1
            IF i = 8 OR i = 10 THEN putsh 29, 152, 2, 1
            IF i = 9 THEN putsh 30, 150, 2, 1
            IF j = 1 THEN
               bplay "mf"
               bsound sl, .1
            END IF
            IF j = 1 THEN
               IF s THEN bsound i * 100, .1 ELSE bsound sl, .1
               IF s THEN bsound 0, .1 ELSE bsound sl, .1
               WHILE poll(t, 5)
               WEND
            END IF
         NEXT j
      NEXT i
      IF INKEY$ = CHR$(27) THEN ec = 3: EXIT SUB
   NEXT m
   x = 150: y = 20
   ec = 1
   EXIT SUB

effect1:
29 putsh 10, 156, 2, 0
   posx = 1: cn = 1: p1 = 1000
   bplay "mb"
   FOR i = 2 TO 74 STEP 2
      IF posx = 1 THEN putsh 10, 156, i, 0
      IF posx = 2 THEN putsh 14, 156, i, 0
      IF posx = 3 THEN putsh 15, 155, i, 0
      IF posx = 4 THEN putsh 16, 155, i, 0
      IF posx = 5 THEN putsh 17, 155, i, 0
      IF posx = 6 THEN putsh 18, 154, i, 0
      LINE (154, i - 2)-(165, i - 1), 0, B
      WHILE checknote > 1
      WEND
      IF s THEN bsound p1, .7 ELSE bsound sl, .7
      p1 = p1 - 10
      cn = cn + 1
      IF cn = 6 THEN cn = 0: posx = posx + 1
      IF INKEY$ = CHR$(27) THEN ec = 3: EXIT SUB
   NEXT i
   bplay "mb"
   FOR i = 76 TO 72 STEP 2
      putsh 18, 154, i, 0
      LINE (154, i - 2)-(165, i - 1), 0, B
      IF s THEN bsound p1, .03 ELSE bsound sl, .03
      p1 = p1 - 10
   NEXT i
   putsh 31, 151, 161, 0
   y1 = i - 2': bplay "mb"
   p1 = i \ 2
   sq = -1
   d = 1
   ec = 0
   WHILE d <= i \ 2
      j = timing(4)
      IF s THEN bsound rand(0, 100) + 39, .05 ELSE bsound sl, .05
      IF s THEN bsound 0, .08 ELSE bsound sl, .08
      GET (154, y1)-(166, 158), scrbuf
      IF sq THEN
         DO
            posy = rand(0, 2)
            x = 145 + rand(0, 10) + 1 + posy * 4
            y = 142 + rand(0, 10) + 1 + posy * 4
            IF posy = 1 THEN putsh 33, x, y, 1 ELSE putsh 34, x, y, 1
         LOOP WHILE poll(j, 8)
      END IF
      sq = NOT sq
      IF d = 5 THEN putsh 32, 151, 161, 0
      IF ec THEN
         d = d + 1
         PUT (154, y1 + 4), scrbuf, PSET
      ELSE
         PUT (154, y1 + 2), scrbuf, PSET
      END IF
      IF d > 5 AND d < 9 AND timing(4) > j + 10 THEN ec = -1
      IF INKEY$ = CHR$(27) THEN ec = 3: EXIT SUB
      d = d + 1
   WEND
   putsh 40, 136, 140, 0
   ec = 4
   EXIT SUB

END SUB

SUB gamethree (sc, ms, ret, s)

   DIM qs(18) AS SINGLE, qc(18) AS SINGLE, ts(96) AS INTEGER, gr(4) AS INTEGER
   DIM x5 AS SINGLE, x6 AS SINGLE

   bplay "mb"
   special = 0
   IF ret = 42 THEN
      special = 1
      quit = 2
      prox = INT(RND(1) * 260) + 30
      proy = INT(RND(1) * 100) + 85
      GOTO specialcase
   END IF
   IF EGA THEN p1 = 5: p2 = 6 ELSE p1 = 1: p2 = 2
   LINE (0, 0)-(319, 199), 0, BF
   LINE (0, 161)-(319, 190), p1, BF
   LINE (0, 190)-(319, 190), p2
   qs(1) = .34202
   qs(2) = .64279
   qs(3) = .86603
   qs(4) = .98481
   FOR i = 0 TO 4
      qs(9 - i) = qs(i)
   NEXT i
   FOR i = 0 TO 8
      qs(i + 10) = -qs(i)
   NEXT i

   qc(0) = 1
   qc(1) = .93969
   qc(2) = .76604
   qc(3) = .5
   qc(4) = .17365
   FOR i = 0 TO 4
      qc(18 - i) = qc(i)
   NEXT i
   FOR i = 0 TO 4
      qc(i + 9) = -qc(i)
      qc(9 - i) = -qc(i)
   NEXT i

   prnt -25, -1, "Score:@FB" + STR$(sc) + "@FD - Misses:@FB" + STR$(ms)

'********************** May need to adjust this...
   df = FIX(sc / 25)
   i = INT(RND(1) * 3) + 1
   SELECT CASE i
      CASE 1
         xs = -10
         ys = INT(RND(1) * 70) + 40
         xe = 330
         ye = INT(RND(1) * 90) + 30
         sp = INT(RND(1) * (2 + df)) + 2
         gp = INT(RND(1) * 3) + 5
      CASE 2
         xs = INT(RND(1) * 280) + 20
         ys = -10
         DO
            xe = INT(RND(1) * 280) + 20
         LOOP WHILE xe > 70 AND xe < 250
         ye = 160
         sp = INT(RND(1) * (1 + df)) + 1
         gp = INT(RND(1) * 3) + 4
      CASE 3
         xs = 330
         ys = INT(RND(1) * 70) + 40
         xe = -10
         ye = INT(RND(1) * 90) + 30
         sp = INT(RND(1) * (2 + df)) + 2
         gp = INT(RND(1) * 3) + 2
   END SELECT
   xeb! = xe - xs
   xeb! = xeb! * xeb!
   yeb! = ye - ys
   yeb! = yeb! * yeb!
   dist = SQR(xeb! + yeb!)
  
   xc = (xe - xs) * sp / dist
   yc = (ye - ys) * sp / dist

   IF EGA THEN p1 = 12 ELSE p1 = 2
   gc = p1
   GOSUB gunplot

   quit = 0
   waitstate = 0

   DO
      t = timing(4)
     
      LINE (xs - 6, ys - 6)-(xs + 6, ys + 6), 0, BF
      xs = xs + xc
      ys = ys + yc
     
      IF fire = 2 THEN
         LINE (proxb, proyb)-(proxb + 1, proyb + 1), 0, B
         LINE (prox, proy)-(prox + 1, proy + 1), 3, B
         IF waitstate THEN
            waitstate = waitstate - 1
            IF waitstate = 0 THEN
               LINE (155, 140)-(165, 159), 0, BF
               gc = p1
               GOSUB gunplot
            END IF
         END IF
      END IF
      IF fire = 3 THEN
         LINE (proxb, proyb)-(proxb + 1, proyb + 1), 0, B
         fire = 0
      END IF
      IF fire = 1 THEN
         LINE (prox, proy)-(prox + 1, proy + 1), 3, B
         fire = 2
      END IF
     
      LINE (xs - 5, ys - 6)-(xs + 5, ys - 6), 2
      LINE (xs + 6, ys - 5)-(xs + 6, ys + 5), 2
      LINE (xs - 5, ys + 6)-(xs + 5, ys + 6), 2
      LINE (xs - 6, ys - 5)-(xs - 6, ys + 5), 2
      LINE (xs - 5, ys - 5)-(xs + 5, ys + 5), 2, B

      IF fire = 2 THEN
         flag = 0
         IF prox > xs - 7 AND prox < xs + 7 AND proy > ys - 7 AND proy < ys + 7 THEN flag = 1
         testx = prox - procx
         testy = proy - procy
         testx = testx + testprocx
         testy = testy + testprocy
         IF testx > xs - 7 AND testx < xs + 7 AND testy > ys - 7 AND testy < ys + 7 THEN flag = 1
         testx = prox - testprocx
         testy = proy - testprocy
         IF prox > xs - 7 AND prox < xs + 7 AND proy > ys - 7 AND proy < ys + 7 THEN flag = 1
         IF flag = 1 THEN
            fire = 3
            flag = 0
            quit = 2
         END IF
      END IF

      IF xs < -9 OR xs > 330 OR ys < -9 OR ys >= 155 THEN quit = 1
      IF ys > 115 AND xs > 120 AND xs < 200 THEN
         IF xs < 130 THEN xc = -xc
         IF xc > 190 THEN xc = -xc
         IF ys < 125 THEN yc = -yc
      END IF
      a$ = INKEY$
      IF a$ = CHR$(27) THEN ret = 3: EXIT SUB
      IF RIGHT$(a$, 1) = ";" THEN helpscr 16, s
      IF RIGHT$(a$, 1) = "H" THEN a$ = " "
      IF (a$ = " " OR a$ = "0" OR a$ = "5" OR a$ = "8" OR a$ = CHR$(13)) AND fire = 0 THEN
         LINE (153, 140)-(168, 160), 0, BF
         IF gp < 5 THEN putsh 47, 160, 144, 0
         IF gp > 4 THEN putsh 45, 157, 144, 0
         IF s THEN
            FOR i = 200 TO 500 STEP 80
               bsound i, .2
            NEXT i
         END IF
         gc = 0
         GOSUB gunplot
         waitstate = 8
         fire = 1
         procx = FIX(qc(gp) * 7)
         procxt = INT((qc(gp) * 7 - procx) * 1000)
         procy = FIX(-qs(gp) * 7)
         procyt = INT((-qs(gp) * 7 - procy) * 1000)
         prox = FIX(x5)
         proxt = INT((x5 - prox) * 1000)
         proy = FIX(x6)
         proyt = INT((x6 - proy) * 1000)
         testprocx = qc(gp) * 2
         testprocy = -qs(gp) * 2
      END IF
      IF a$ = "4" THEN a$ = " K"
      IF a$ = "6" THEN a$ = " M"
      IF LEN(a$) = 2 AND waitstate = 0 THEN
         a = ASC(RIGHT$(a$, 1))
         IF a = 75 THEN
            IF gp < 8 THEN gc = 0: GOSUB gunplot
            gp = gp + 1
            IF gp > 8 THEN gp = 8
            gc = p1: GOSUB gunplot
         END IF
         IF a = 77 THEN
            IF gp > 1 THEN gc = 0: GOSUB gunplot
            gp = gp - 1
            IF gp < 1 THEN gp = 1
            gc = p1: GOSUB gunplot
         END IF
      END IF

      IF fire = 1 OR fire = 2 THEN
         proxb = prox
         proyb = proy
         prox = prox + procx
         proxt = proxt + procxt
         IF proxt >= 1000 THEN proxt = proxt - 1000: prox = prox + 1
         IF proxt < 0 THEN proxt = proxt + 1000: prox = prox - 1
         proy = proy + procy
         proyt = proyt + procyt
         IF proyt >= 1000 THEN proyt = proyt - 1000: proy = proy + 1
         IF proyt < 0 THEN proyt = proyt + 1000: proy = proy - 1
         IF proy < 2 THEN fire = 3
         IF prox < 2 OR prox > 317 THEN fire = 3
      END IF

      WHILE poll(t, 12)
      WEND

   LOOP UNTIL quit

   bplay "mf"
   LINE (prox, proy)-(prox + 1, proy + 1), 0, B
  
   LINE (xs - 5, ys - 6)-(xs + 5, ys - 6), 2
   LINE (xs + 6, ys - 5)-(xs + 6, ys + 5), 2
   LINE (xs - 5, ys + 6)-(xs + 5, ys + 6), 2
   LINE (xs - 6, ys - 5)-(xs - 6, ys + 5), 2
   LINE (xs - 5, ys - 5)-(xs + 5, ys + 5), 2, B

   gc = 0
   GOSUB gunplot
  
   IF quit = 1 THEN
      ms = ms + 1
      ret = 2
      LINE (153, 140)-(168, 160), 0, BF
      putsh 48, 158, 147, 0
      LINE (proxb, proyb)-(proxb + 1, proyb + 1), 0, B
   END IF
  
   IF ys >= 155 THEN
      IF EGA THEN PALETTE 0, 4 ELSE COLOR 4
      IF s THEN
         FOR i = 200 TO 50 STEP -50
            bsound i + 600, .2
            bsound i, .2
         NEXT i
      ELSE
         FOR i = 200 TO 50 STEP -50
            bsound 0, .4
         NEXT i
      END IF
      IF EGA THEN PALETTE 0, 0 ELSE COLOR 0
   END IF
  
specialcase:
   IF quit = 2 THEN
      proyt = 1
      sc = sc + 1
      ret = 1
      PLAY "mb"
      IF special = 0 THEN
         LINE (xs - 6, ys - 6)-(xs + 6, ys + 6), 3, BF
         LINE (153, 140)-(168, 160), 0, BF
         putsh 49, 157, 146, 0
         t = timing(4)
         IF s THEN
            FOR i = 50 TO 68 STEP 2
               bsound i, .1
               bsound i * 2, .1
               bsound rand(0, 40) + 38, .1
            NEXT i
         END IF
         screenflash 0, 2, 0, 0
         p2 = rand(0, 5)
         IF p2 = 3 THEN p2 = 2
         IF p2 = 4 THEN p2 = 2
      ELSE
         p2 = 2
         IF s THEN
            FOR i = 100 TO 40 STEP -5
               bsound i, .1
               bsound rand(0, 200) + 38, .1
            NEXT i
         END IF
      END IF
      IF EGA THEN
         i = INT(RND(1) * 6)
         SELECT CASE i
            CASE 0: p1 = 1
            CASE 1: p1 = 2
            CASE 2: p1 = 3
            CASE 3: p1 = 11
            CASE 4: p1 = 13
            CASE 5: p1 = 14
         END SELECT
      ELSE
         p1 = 3
         IF special THEN
            p1 = INT(RND(1) * 3) + 1
         END IF
      END IF
      RESTORE flydata
      testprocx = INT(RND(1) * 5)
      FOR i = 0 TO 23
         READ flag
         flag = flag * 2
         IF testprocx = 1 OR testprocx = 4 THEN flag = flag + rand(0, 3) - 1
         IF testprocx = 2 OR testprocx = 4 THEN flag = flag + rand(0, 7) - 3
         ts(i) = flag
      NEXT i
      FOR i = 24 TO 35
         ts(i) = prox + ts((i - 24) * 2)
         ts(i + 12) = proy + ts((i - 24) * 2 + 1)
      NEXT i
      WHILE poll(t, 15)
      WEND
      IF special = 0 THEN LINE (xs - 6, ys - 6)-(xs + 6, ys + 6), 0, BF
      LINE (prox, proy)-(prox + 1, proy), p1
      GET (prox, proy)-(prox + 1, proy), gr
      PUT (prox, proy), gr
      flag = 0
      testprocx = 80
      testprocy = rand(0, 4)
      IF p2 = 1 AND (testprocy = 1 OR testprocy = 2) THEN procxt = 2 ELSE procxt = 0
      IF p2 = 1 AND testprocy = 3 THEN procxt = 1
      procyt = 0
      IF procxt <> 2 AND p2 = 1 THEN procyt = rand(0, 2)
      fire = rand(0, 3)
      IF p2 = 2 THEN testprocx = 20
      FOR i = 1 TO testprocx
         t = timing(4)
         IF p2 = 2 AND s THEN
            IF fire = 0 THEN
               bsound 2000 - i * 30, .1
               bsound 1800 - i * 29, .1
            END IF
            IF fire = 1 THEN
               bsound 40 + i * 3, .1
               bsound rand(0, 40) + 36, .1
            END IF
            IF fire = 2 THEN
               bsound 120 + i * 3, .1
               bsound rand(0, 80) + 36, .1
            END IF
         END IF
         FOR j = 0 TO 11
            IF ts(j + 36) <> 199 THEN
               IF ts(j + 36) = 200 THEN
                  ts(j + 36) = 199
                  IF flag THEN PUT (ts(j + 48), ts(j + 60)), gr
                  IF flag = 2 THEN PUT (ts(j + 72), ts(j + 84)), gr
                  GOTO donehere
               END IF
               IF flag = 2 THEN PUT (ts(j + 72), ts(j + 84)), gr
               ts(j + 72) = ts(j + 48)
               ts(j + 84) = ts(j + 60)
               ts(j + 48) = ts(j + 24)
               ts(j + 60) = ts(j + 36)
               PUT (ts(j + 24), ts(j + 36)), gr
               ts(j + 24) = ts(j + 24) + ts(j * 2)
               ts(j + 36) = ts(j + 36) + ts(j * 2 + 1)
               IF p2 = 2 THEN
                  IF testprocy = 1 THEN
                     ts(j * 2) = ts(j * 2) + rand(0, 3) - 1
                     ts(j * 2 + 1) = ts(j * 2 + 1) + rand(0, 3) - 1
                  END IF
                  IF testprocy = 2 THEN ts(j * 2 + 1) = ts(j * 2 + 1) - 1
                  IF testprocy = 3 THEN ts(j * 2 + 1) = ts(j * 2 + 1) + 1
               END IF
               IF procxt = 2 THEN
                  ts(j * 2 + 1) = ts(j * 2 + 1) + 1
                  IF ts(j + 36) >= 160 THEN
                     ts(j + 36) = 160
                     ts(j * 2 + 1) = rand(0, 18) - 20
                     IF s THEN bsound 250, .2
                  END IF
               END IF
               IF special = 0 AND ts(j + 36) > 160 THEN
                  ts(j + 36) = 160
                  ts(j * 2 + 1) = -10 * p2
                  IF p2 = 2 THEN ts(j + 36) = 200
                  IF p2 = 0 THEN ts(j + 36) = 200
                  IF s THEN bsound 200, .2
               END IF
               IF special AND ts(j + 36) > 190 THEN
                     IF p2 = 2 THEN ts(j + 36) = 200
               END IF
               IF ts(j + 36) < 0 THEN
                  ts(j + 36) = 0
                  ts(j * 2 + 1) = -ts(j * 2 + 1)
                  IF p2 = 2 OR procyt THEN ts(j + 36) = 200 ELSE IF s THEN bsound 800, .1
               END IF
               IF ts(j + 24) > 318 THEN
                  ts(j + 24) = 318
                  ts(j * 2) = -ts(j * 2)
                  IF p2 = 2 OR procxt THEN ts(j + 36) = 200 ELSE IF s THEN bsound 700, .1
               END IF
               IF ts(j + 24) < 0 THEN
                  ts(j + 24) = 0
                  ts(j * 2) = -ts(j * 2)
                  IF p2 = 2 OR procxt THEN ts(j + 36) = 200 ELSE IF s THEN bsound 600, .1
               END IF
donehere:   END IF
         NEXT j
         WHILE poll(t, 10)
         WEND
         IF flag < 2 THEN flag = flag + 1
         IF INKEY$ = CHR$(27) THEN ret = 4: EXIT SUB
      NEXT i
      FOR j = 0 TO 11
         IF ts(j + 36) <> 199 THEN
            PUT (ts(j + 48), ts(j + 60)), gr
            IF flag = 2 THEN PUT (ts(j + 72), ts(j + 84)), gr
         END IF
      NEXT j
   END IF

   IF quit = 1 THEN
      t = timing(4)
      WHILE poll(t, 140)
      WEND
   END IF
  
   EXIT SUB

gunplot:
   x5 = 160 + qc(gp) * 19
   x6 = 160 - qs(gp) * 19
   LINE (160 + qc(gp) * 17, 160 - qs(gp) * 17)-(160 + qc(gp) * 34, 160 - qs(gp) * 34), gc, , &H7777
   IF gc = 0 THEN RETURN
   IF gp < 5 THEN putsh 46, 157, 147, 0
   IF gp > 4 THEN putsh 44, 157, 147, 0
   RETURN

END SUB

SUB helpscr (sq, s)

   SHARED scrbuf(), cl(), helpocc AS INTEGER
  
32 IF helpocc = 1 THEN GOTO helpret
   helpocc = 1
   IF EGA THEN
      PCOPY 0, 1
   ELSE
      GET (0, 0)-(319, 199), scrbuf
   END IF
  
   putdialog 0, 0, 319, 199, "@ZHelp"
   LINE (0, 187)-(318, 187), 3
   f$ = "MATHTEST.HLP"
   OPEN f$ FOR INPUT AS #1
   INPUT #1, ch$
   IF ch$ <> "Mathtest 3.10 Help File" THEN GOTO helperror
helpimport:
   LINE INPUT #1, ch$
   bh$ = LEFT$(ch$, 3)
   IF bh$ = "**H" THEN
      ah$ = RIGHT$(ch$, LEN(ch$) - 3)
      h = VAL(ah$)
      IF h = sq THEN yh = 16: GOTO helpscreen
   END IF
   IF EOF(1) THEN GOTO helperror
   GOTO helpimport
helperror:
   IF EGA THEN PCOPY 1, 0 ELSE PUT (0, 0), scrbuf, PSET
   'IF s THEN bsound 400, 3
   CALL putdialog(70, 60, 250, 140, "@ZHelp Data Error")
   CALL prnt(80, -1, "File MATHTEST.HLP is")
   CALL prnt(90, -1, "faulty. Help cannot be")
   CALL prnt(100, -1, "invoked on this screen.")
   CALL prnt(114, -1, "Press <ESC>.")
   WHILE INKEY$ <> CHR$(27)
   WEND
   IF EGA THEN PCOPY 1, 0 ELSE PUT (0, 0), scrbuf, PSET
   GOTO helpret
helpscreen:
   LINE INPUT #1, ch$
   IF LEFT$(ch$, 3) = "**H" THEN GOTO helpnxtjh
   hx = 10: ah$ = ""
   IF LEN(ch$) < 3 THEN
      yh = yh + 9
      IF yh > 178 THEN GOTO helpnxtscr
      GOTO helpscreen
   END IF
   FOR iu = 1 TO LEN(ch$)
      IF yh >= 178 THEN GOTO helpnxtscr
retfrmhnsr:
      IF LEN(ch$) < 3 THEN GOTO helpscreen
      bh$ = MID$(ch$, iu, 1)
      hx = hx + cl(ASC(bh$) - 32) + 1: ah$ = ah$ + bh$
      IF iu = LEN(ch$) THEN
         IF MID$(ah$, 1, 1) = " " THEN ah$ = RIGHT$(ah$, LEN(ah$) - 1)
         CALL prnt(yh, 10, ah$): yh = yh + 9: hx = 10: ah$ = ""
         GOTO helpscreen
      END IF
      IF hx > 310 THEN
helpsc2il1:
         bh$ = MID$(ch$, iu, 1)
         IF bh$ <> " " THEN iu = iu - 1: ah$ = LEFT$(ah$, LEN(ah$) - 1): GOTO helpsc2il1
         IF MID$(ah$, 1, 1) = " " THEN ah$ = RIGHT$(ah$, LEN(ah$) - 1)
         CALL prnt(yh, 10, ah$): yh = yh + 9: hx = 10: ah$ = ""
      END IF
   NEXT iu
   GOTO helpscreen
helpnxtjh:
   CALL prnt(189, -1, "@ZPress: <ESC>")
helpendlp:
   a$ = INKEY$: IF a$ = "" THEN GOTO helpendlp
   IF a$ = CHR$(27) THEN GOTO helpret
   IF RIGHT$(a$, 1) = ";" AND sq <> 3 THEN GOTO helponhelp
   GOTO helpendlp
helpnxtscr:
   CALL prnt(189, -1, "@ZPress: <PG DN> for more, or <ESC>.")
helpnxtscr1:
   a$ = INKEY$: IF a$ = "" THEN GOTO helpnxtscr1
   IF a$ = CHR$(13) OR RIGHT$(a$, 1) = "Q" OR a$ = "3" OR a$ = "2" THEN
      LINE (10, 16)-(316, 186), 0, BF: LINE (10, 188)-(316, 197), 0, BF
      yh = 16: GOTO retfrmhnsr
   END IF
   IF a$ = CHR$(27) THEN GOTO helpret
helponhelp:
   IF RIGHT$(a$, 1) = ";" AND sq <> 3 THEN
      IF EGA THEN PCOPY 1, 0 ELSE PUT (0, 0), scrbuf, PSET
      bq = sq: sq = 3: CLOSE #1
      helpocc = 0
      helpscr sq, s
      sq = bq: GOTO helpret
   END IF
   GOTO helpnxtscr1

helpret:
   IF EGA THEN PCOPY 1, 0 ELSE PUT (0, 0), scrbuf, PSET
   CLOSE #1
   helpocc = 0

END SUB

FUNCTION integrity% (p)

   SHARED scrbuf()
   DIM filesize AS LONG, curptr AS LONG, endptr AS LONG, sums(7) AS INTEGER
   DIM keys(4) AS INTEGER

   integrity = 2
   ok = -1
   serious = 0
   aufail = 0
   putdialog 10, 52, 310, 143, "@ZIntegrity Check"
   prnt 67, -1, "This checks the Mathtest files to insure"
   prnt 77, -1, "that they are complete and intact."

   FOR i = 1 TO 5
      FOR j = 0 TO 7
         sums(j) = 0
      NEXT j
      sums(7) = 1
      LINE (100, 110)-(220, 120), 3, B
      IF EGA THEN
         LINE (101, 121)-(221, 121), 8
         LINE -(221, 111), 8
      END IF
      prnt 122, 95, "0%"
      prnt 122, -1, "50%"
      prnt 122, 210, "100%"
     
      LINE (101, 111)-(219, 119), 0, BF
      SELECT CASE i
         CASE 1
            f$ = "MATHTEST.EXE"
            filesize = 225696
         CASE 2
            f$ = "MATHTEST.DAT"
            filesize = 9868
         CASE 3
            f$ = "MATHTEST.HLP"
            filesize = 11651
         CASE 4
            f$ = "MATHTEST.DOC"
            filesize = 25699' 25539
         CASE 5
            f$ = "MATHTEST.FRM"
            filesize = 2992' 2892

      END SELECT
      curptr = 0
      LINE (35, 93)-(285, 101), 0, BF
      prnt 93, -1, "File: @FB" + f$
      OPEN "MATHTEST.DAT" FOR BINARY AS #1
         SEEK #1, 9868 + (i - 1) * 10
         GET #1, , keys(0)
         GET #1, , keys(1)
         GET #1, , keys(2)
         GET #1, , keys(3)
         GET #1, , keys(4)
      CLOSE #1

      DO
         endptr = curptr + 15600
         IF endptr > filesize THEN endptr = filesize
         quickload f$, VARSEG(scrbuf(0)), VARPTR(scrbuf(0)), curptr + 1, 15600
         LINE (101, 111)-(101 + (endptr * 118) \ filesize, 119), 2, BF
         IF i > 3 THEN
            integoasci VARPTR(scrbuf(0)), VARSEG(scrbuf(0)), endptr - curptr, VARPTR(sums(0)), VARSEG(sums(0))
         ELSE
            integocheck VARPTR(scrbuf(0)), VARSEG(scrbuf(0)), endptr - curptr, VARPTR(sums(0)), VARSEG(sums(0))
         END IF
         curptr = curptr + 15600
         IF INKEY$ = CHR$(27) THEN
            integrity = 2
            EXIT FUNCTION
         END IF
      LOOP WHILE endptr < filesize

      FOR j = 0 TO 4
         IF keys(j) <> sums(j) THEN aufail = -1
      NEXT j
     
      IF aufail THEN
         aufail = 0
         bplay "mb"
         FOR j = 1 TO 3
            bsound 1500, 4
            bsound 0, 2
         NEXT j
         LINE (15, 110)-(305, 140), 0, BF
         prnt 115, -1, "@FC@S2Not Authentic"
         t = timing(4)
         WHILE INKEY$ <> "": WEND
         a$ = INKEY$
         WHILE poll(t, 1200) AND a$ = ""
            a$ = INKEY$
         WEND
         ok = ok + 1
         IF i = 1 THEN serious = -1
      END IF
   NEXT i
  
   LINE (35, 87)-(285, 129), 0, BF
   IF p <> 1 AND ok = -1 THEN
      i = 1000
      j = 100
      IF p = 3 THEN i = 2500: j = 92
      prnt j, -1, "All files are:"
      prnt j + 10, -1, "@YOK"
      IF p = 3 THEN
         prnt 118, -1, "(See the documentation for information"
         prnt 128, -1, "on how to check the integrity again.)"
      END IF
      bsound 1000, 2
      bsound 0, 2
      bsound 1000, 2
      d = timing(4)
      WHILE INKEY$ <> ""
      WEND
      WHILE poll(d, i) AND INKEY$ = ""
      WEND
   END IF
   IF ok > -1 THEN
      IF serious THEN
         LINE (0, 0)-(319, 199), 0, BF
         prnt 77, -1, "@Y@S2MATHTEST.EXE IS MODIFIED."
         prnt 90, -1, "This copy should not be used."
         prnt 100, -1, "Press any key to exit."
         WHILE INKEY$ <> ""
         WEND
         WHILE INKEY$ = ""
         WEND
         i = timing(2)
         END
      END IF
      a$ = "@YA file is "
      IF ok > 0 THEN a$ = "@YFiles are "
      a$ = a$ + "not authentic."
      prnt 92, -1, a$
      prnt 108, -1, "This should be replaced with a backup or"
      prnt 118, -1, "a new copy.  Press the <ESC> key to exit"
      prnt 128, -1, "Mathtest now, or <ENTER> to continue."
      WHILE INKEY$ <> ""
      WEND
      DO
         a$ = INKEY$
      LOOP WHILE a$ <> CHR$(13) AND a$ <> CHR$(27)
      IF a$ = CHR$(27) THEN
         i = timing(2)
         SCREEN 0, 0, 0, 0
         WIDTH 80
         END
      END IF
   END IF
  
   LINE (10, 52)-(311, 144), 0, BF
   integrity = -1
  
END FUNCTION

SUB makenumst (t, ns$)
  
   IF t = 1 THEN ns$ = ns$ + "T"
   IF t = 2 THEN ns$ = ns$ + "V"
   IF t = 3 THEN ns$ = ns$ + "X"
   IF t = 4 THEN ns$ = ns$ + "Z"
   IF t = 5 THEN ns$ = ns$ + "\"
   IF t = 6 THEN ns$ = ns$ + "^"
   IF t = 7 THEN ns$ = ns$ + "`"
   IF t = 8 THEN ns$ = ns$ + "b"
   IF t = 9 THEN ns$ = ns$ + "d"
   IF t = 0 THEN ns$ = ns$ + "f"
   IF t = 10 THEN ns$ = ns$ + "h"
   IF t = 11 THEN ns$ = ns$ + "j"
   IF t = 12 THEN ns$ = ns$ + "l"
   IF t = 13 THEN ns$ = ns$ + "+"
   IF t = 14 THEN ns$ = ns$ + "-"
   IF t = 15 THEN ns$ = ns$ + "_"
   IF t = 16 THEN ns$ = ns$ + "|"

END SUB

FUNCTION poll (tm, wt)
  
   i = timing(4)
   l& = i
   IF i < 0 THEN l& = 32768 + (i AND &H7FFF)
   t& = tm
   IF tm < 0 THEN t& = 32768 + (tm AND &H7FFF)
   IF l& < t& THEN l& = l& + 65536
   IF l& < t& + wt THEN poll = -1 ELSE poll = 0

END FUNCTION

SUB prnt (r%, c%, t$) STATIC
  
   SHARED cl()
   DIM cc(9, 94), ec(9, 77), temp(9), tm(2), work(330)
  
   s$ = t$
   IF r = -255 THEN
      IF EGA THEN DIM workega(660)
      OPEN s$ FOR RANDOM AS #1 LEN = 2
      FIELD #1, 2 AS dt$
      c = 13
      FOR i = 0 TO 94
         FOR j = 0 TO 9
            GET #1, c
            cc(j, i) = CVI(dt$)
            c = c + 1
         NEXT j
      NEXT i
      FOR i = 0 TO 77
         FOR j = 0 TO 9
            GET #1, c
            ec(j, i) = CVI(dt$)
            c = c + 1
         NEXT j
      NEXT i
      CLOSE #1

      quickload "MATHTEST.DAT", VARSEG(cl(0)), VARPTR(cl(0)), 3485, 188

      EXIT SUB
   END IF

   s$ = s$ + CHR$(0)

   IF c < -1 AND c > -256 THEN c = -c * 8 - 8
   IF r < 0 AND r > -254 THEN r = -r * 8 - 8
   IF r > 193 THEN r = 192

   column = c
   IF c = -256 THEN column = 0
   IF c < -256 THEN column = ABS(c) - 257
   start = prntcga(column, SADD(s$), VARSEG(s$), VARPTR(cc(0, 0)), VARSEG(cc(0, 0)), VARPTR(ec(0, 0)), VARSEG(ec(0, 0)), VARPTR(work(0)), VARSEG(work(0)))
  
   IF EGA THEN
      i = 7
      IF LEFT$(s$, 2) = "@Y" THEN i = 14
      IF LEFT$(s$, 2) = "@Z" THEN i = 15
      'IF EGA AND LEFT$(s$, 2) = "@W" THEN
      '   j = 10
      '   IF MID$(s$, 3, 2) = "@Z" THEN i = 15
      'ELSE
      '   j = 0
      'END IF
      cgatoega VARPTR(work(0)), VARSEG(work(0)), VARPTR(workega(0)), VARSEG(workega(0)), 0, 14, 2, i
      IF c = -256 THEN
         PUT (160 - INT(work(0) / 4), r), workega, PRESET
         EXIT SUB
      END IF
     
      IF c < -256 THEN
         PUT (start AND &HFFFC, r), workega, PRESET
         EXIT SUB
      END IF

      PUT (start AND &HFFFC, r), workega, PSET
      EXIT SUB
   END IF
  
   IF c = -256 THEN
      PUT (160 - INT(work(0) / 4), r), work, PRESET
      EXIT SUB
   END IF
  
   IF c < -256 THEN
      PUT (start AND &HFFFC, r), work, PRESET
      EXIT SUB
   END IF

   PUT (start AND &HFFFC, r), work, PSET

END SUB

SUB putdialog (x1, y1, x2, y2, t$) STATIC
   LINE (x1, y1)-(x2 - 1, y2 - 1), 0, BF
   LINE (x1, y1)-(x2 - 1, y2 - 1), 3, B
   IF EGA THEN p2 = 7 ELSE p2 = 3
   LINE (x1 + 1, y2)-(x2, y2), p2
   LINE -(x2, y1 + 1), p2
   'LINE (x1, y1 + 10)-(x2 - 1, y1 + 10), 3
   'LINE (x1 + 11, y1)-(x1 + 11, y1 + 10), 3
   'CALL prnt(y1 + 2, x1 + 2, "€%")
   LINE (x1, y1)-(x2 - 1, y1 + 10), 3, BF
   CALL prnt(y1 + 2, -256, t$)
END SUB

SUB putsh (n, x, y, t) STATIC

   REM $DYNAMIC
 
   IF n = -1 THEN
     
      DIM slen(60), block(3110)
      RESTORE shapedata

      READ slen(0)
      FOR i = 1 TO 60
         READ slen(i)
         slen(i) = slen(i - 1) + slen(i) + 1
      NEXT i

      quickload "MATHTEST.DAT", VARSEG(block(0)), VARPTR(block(0)), 3675, 6194
      FOR i = 44 TO 59
         block(slen(i) + 1) = block(slen(i) + 1) - 1
      NEXT i

      IF EGA THEN
         DIM blockega(7594)
         md = 0
         RESTORE colordata
         FOR i = 7 TO 59
            IF i < 50 THEN
               READ c0, c1, c2, c3
            ELSE
               c0 = 0
               c3 = 3
            END IF
            cgatoega VARPTR(block(slen(i))), VARSEG(block(slen(i))), VARPTR(blockega(slen(i) * 2 + md)), VARSEG(blockega(slen(i) * 2 + md)), c0, c1, c2, c3
            c0 = slen(i)
            slen(i) = slen(i) * 2 + md
            md = md + block(c0 + 1)
         NEXT i
         ERASE block
      END IF

   ELSE
      IF EGA THEN
         IF t = 0 THEN PUT (x, y), blockega(slen(n)), PSET
         IF t = 1 THEN PUT (x, y), blockega(slen(n)), XOR
         IF t = 2 THEN PUT (x, y), blockega(slen(n)), OR
      ELSE
         IF t = 0 THEN PUT (x, y), block(slen(n)), PSET
         IF t = 1 THEN PUT (x, y), block(slen(n)), XOR
         IF t = 2 THEN PUT (x, y), block(slen(n)), OR
      END IF
   END IF

END SUB

REM $STATIC
SUB quickload (file$, potr, offs AS LONG, ff AS LONG, bytes AS LONG) STATIC
   DIM a AS STRING * 512, p AS LONG, numb AS LONG, rk AS LONG, wint AS INTEGER
   DIM xint AS INTEGER, w1 AS INTEGER, w2 AS INTEGER

   OPEN file$ FOR BINARY AS #1 LEN = 1
   SEEK #1, ff
   p = 0
   WHILE p < bytes
      GET #1, , a
      p = p + 512
      IF p > bytes THEN numb = 512 - (p - bytes) ELSE numb = 512
      rk = offs + (p - 512)
      DEF SEG = VARSEG(rk)
      w1 = PEEK(VARPTR(rk))
      w2 = PEEK(VARPTR(rk) + 1)
      DEF SEG = VARSEG(wint)
      POKE VARPTR(wint), w1
      POKE VARPTR(wint) + 1, w2

      DEF SEG = VARSEG(numb)
      w1 = PEEK(VARPTR(numb))
      w2 = PEEK(VARPTR(numb) + 1)
      DEF SEG = VARSEG(xint)
      POKE VARPTR(xint), w1
      POKE VARPTR(xint) + 1, w2
      DEF SEG
   
      blockmove VARPTR(a), VARSEG(a), wint, potr, xint
   WEND
   CLOSE
END SUB

SUB screenflash (s, ss, x, y)

   PLAY "mb"
   IF ss = 14 THEN cl = 1: ss = 1
   IF ss = 15 THEN cl = 2: ss = 1
   IF ss = 16 THEN cl = 3: ss = 1

   IF ss = 1 THEN
      p = timing(4)
      d = 1
      IF EGA THEN PALETTE 0, 8 ELSE COLOR 8
      WHILE poll(p, 17)
         IF ss = 1 THEN
            IF s THEN bsound 40 + d, .1 ELSE bsound sl, .1
            IF s THEN bsound 32767, .1 ELSE bsound sl, .1
         END IF
         d = d + 1
      WEND
      waitnote
      p = timing(4)
      d = 1
      IF EGA THEN PALETTE 0, 7 ELSE COLOR 7
      WHILE poll(p, 33)
         IF ss = 1 THEN
            IF s THEN bsound rand(0, 100) + 40, .1 ELSE bsound sl, .1
            IF s THEN bsound 32767, .1 ELSE bsound sl, .1
         END IF
         d = d + 1
      WEND
      waitnote
      p = timing(4)
      d = 1
      IF EGA THEN PALETTE 0, 15 ELSE COLOR 15
      WHILE poll(p, 40)
         IF ss = 1 THEN
            IF s THEN bsound 40 + d, .1 ELSE bsound sl, .1
            IF s THEN bsound 32767, .1 ELSE bsound sl, .1
         END IF
         d = d + 1
      WEND
      waitnote
      p = timing(4)
      IF cl = 2 THEN LINE (0, 0)-(319, 100), 0, BF
      IF cl = 3 THEN LINE (x - 22, y - 20)-(x + 33, y + 33), 0, BF
      IF EGA THEN PALETTE 0, 7 ELSE COLOR 7
      d = 1
      WHILE poll(p, 40)
         IF ss = 1 THEN IF s THEN bsound 40, .1: bsound 32767, .1 ELSE bsound sl, .1: bsound sl, .1
         d = d + 1
      WEND
      waitnote
      p = timing(4)
      IF EGA THEN PALETTE 0, 8 ELSE COLOR 8
      d = 1
      WHILE poll(p, 40)
         IF ss = 1 THEN IF s THEN bsound 60 - d, .1: bsound 32767, .1 ELSE bsound sl, .1: bsound sl, .1
         d = d + 1
      WEND
      waitnote
      IF EGA THEN PALETTE 0, 0 ELSE COLOR 0
   ELSE
      IF EGA THEN
         PALETTE 0, 8
         GOSUB delay
         PALETTE 0, 7
         GOSUB delay
         PALETTE 0, 15
         GOSUB delay
         IF ss = 0 THEN LINE (0, 0)-(319, 199), 0, BF
         PALETTE 0, 7
         GOSUB delay
         PALETTE 0, 8
         GOSUB delay
         PALETTE 0, 0
      ELSE
         COLOR 8
         GOSUB delay
         COLOR 7
         GOSUB delay
         COLOR 15
         GOSUB delay
         IF ss = 0 THEN LINE (0, 0)-(319, 199), 0, BF
         COLOR 7
         GOSUB delay
         COLOR 8
         GOSUB delay
         COLOR 0
      END IF
   END IF

   EXIT SUB

delay:
   d = timing(4)
   WHILE poll(d, 10)
   WEND
   RETURN

END SUB

SUB screenoff (s)
   PLAY "mb"
   prox = 3000
   screenflash 0, 2, 0, 0
   LINE (0, 0)-(319, 199), 3, BF
   i = 27
   j = 22
   fire = 0
   WHILE i < 98
      t = timing(4)
      IF s THEN bsound prox, .2: bsound prox - 2000, .2
      prox = prox - 100
      LINE (0, fire)-(319, i), 0, BF
      LINE (0, 199 - i)-(319, 199 - fire), 0, BF
      fire = i
      i = i + j
      j = j - 3
      WHILE poll(t, 10)
      WEND
   WEND
   i = 30
   j = 30
   fire = 0
   WHILE i < 157
      t = timing(4)
      IF s THEN bsound prox, .2: bsound prox - 2000, .2
      prox = prox - 100
      LINE (fire, 90)-(i, 110), 0, BF
      LINE (319 - i, 90)-(319 - fire, 110), 0, BF
      fire = i
      i = i + j
      j = j - 3
      WHILE poll(t, 10)
      WEND
   WEND
   t = timing(4)
   WHILE poll(t, 30)
   WEND
   IF s THEN bsound 1000, .2
   LINE (150, 90)-(170, 110), 0, BF
   t = timing(4)
   WHILE poll(t, 80)
   WEND

END SUB

SUB screenplot (scr)

   p1 = 1
   p2 = 2
   IF EGA THEN
      p1 = 9
      p2 = 10
   END IF
  
   SELECT CASE scr
      CASE 1:
         LINE (0, 1)-(318, 189), p2, B
         PSET (0, 190), 0
         LINE (1, 190)-(319, 190), p2
         LINE -(319, 2), p2
         PSET (319, 1), 0
        
         LINE (89, 7)-(230, 46), 0, BF
         LINE (89, 7)-(230, 46), p2, B
         LINE (90, 47)-(231, 47), p2
         LINE -(231, 8), p2
         putsh 11, 96, 14, 0
        
         LINE (19, 7)-(34, 46), 0, BF
         LINE (19, 7)-(34, 46), p2, B
         LINE (20, 47)-(35, 47), p2
         LINE -(35, 8), p2
         putsh 10, 23, 11, 1

         LINE (284, 7)-(298, 46), 0, BF
         LINE (284, 7)-(298, 46), p2, B
         LINE (285, 47)-(299, 47), p2
         LINE -(299, 8), p2
         putsh 10, 288, 11, 1

         LINE (19, 54)-(298, 182), 0, BF
         LINE (19, 54)-(298, 182), p2, B
         LINE (20, 183)-(299, 183), p2
         LINE -(299, 55), p2

   END SELECT

END SUB

FUNCTION showgoal% (os, s, ga, gameadjust, gl, drill, sc, drillmax, maxscore)

31 RESTORE goaldata
   bplay "mb": t! = 10 * os: ln = 19: c = 1: sq = 12: IF gl = maxscore THEN ln = 32
   WHILE INKEY$ <> ""
   WEND
   FOR i = 1 TO ln
      READ p1, p2
      FOR j = 1 TO 4
         IF s THEN bsound p1, .3 ELSE bsound sl, .3
         IF s THEN bsound p2, .3 ELSE bsound sl, .3
      NEXT j
      IF i = 20 THEN
         prnt 24, -256, "@Z C O N G R A T U L A T I O N S ! "
      END IF
      IF EGA THEN
         IF i < 20 THEN PALETTE 0, c: c = c + 1 ELSE PALETTE 0, 0
      ELSE
         IF i < 20 THEN COLOR c: c = c + 1 ELSE COLOR 0
      END IF
      IF c = 16 THEN c = 1
   NEXT i
   bplay "mb"
   IF EGA THEN PALETTE 0, 0 ELSE COLOR 0
   IF gl >= maxscore THEN GOTO wonmathtest
   n1 = 1: n2 = 2: n3 = 3
   IF EGA THEN n1 = 9: n2 = 4: n3 = 14
   GOSUB goalborder
   CALL prnt(191, -1, "Press <ESC> to exit.")
   prnt 18, -256, "@Z Congratulations! "
   'IF drill THEN
   '   prnt 40, -1, "You have solved your goal of"
   '   prnt 54, -1, "@FB" + STR$(gl) + "@FD problems."
   'ELSE
   '   CALL prnt(40, -1, "Your score has reached your goal of")
   '   CALL prnt(54, -1, "@FB" + STR$(gl) + "@FD points.")
   'END IF
   IF drill THEN
      prnt 40, -1, "You have solved your goal of"
      prnt 50, -1, "@FB" + STR$(gl) + "@FD problems."
      prnt 65, -1, "Next goal:@FB" + STR$(gl + 10) + "@FD problems."
      prnt 75, -1, "Complete Mathtest:@FB" + STR$(maxscore) + "@FD problems."
   ELSE
      CALL prnt(40, -1, "Your score has reached your goal of")
      CALL prnt(50, -1, "@FB" + STR$(gl) + "@FD points.")
      prnt 65, -1, "Next goal:@FB" + STR$(gl + 10) + "@FD points."
      prnt 75, -1, "Complete Mathtest:@FB" + STR$(maxscore) + "@FD points."
   END IF
  
   LINE (20, 36)-(299, 89), 2, B
   IF EGA THEN
      LINE (21, 90)-(300, 90), 4
      LINE -(300, 37), 4
   END IF
   CALL prnt(164, -1, "@ZPress any key to continue...")
   ga = ga + 1
   IF ga = 4 THEN ga = 1
   j = ga + gameadjust
   IF j > 3 THEN j = j - 3
   IF j = 2 THEN commonstrings 1, 99
      'prnt 90, -1, "In the next game, try to throw a"
      'prnt 101, -1, "ball at the flying box.  Use the"
      'prnt 112, -1, "@x<@r and @x=@r keys to aim, and press the"
      'prnt 123, -1, "space bar to throw a ball."
   'END IF
   IF j = 3 THEN commonstrings 2, 99
      'prnt 90, -1, "In the next game, try to hit the ball"
      'prnt 101, -1, "with the light-beam.  Aim the beam by"
      'prnt 112, -1, "using the @x>@r and @x?@r keys, and send"
      'prnt 123, -1, "the beam by pressing the space bar."
      'prnt 140, -1, "Good luck!"
   'END IF
   IF j = 1 THEN commonstrings 3, 106
      'CALL prnt(100, -1, "You will be launching the rocket at")
      'CALL prnt(111, -1, "the " + CHR$(34) + "TEST" + CHR$(34) + ".")
   'END IF
   WHILE INKEY$ <> ""
   WEND
goalloop:
   k = n1
   n1 = n2
   n2 = n3
   n3 = k
   GOSUB goalborder
   a$ = INKEY$
   IF a$ <> "" THEN k = ASC(a$) ELSE GOTO goalloop
   showgoal = k
   IF k <> 27 THEN k = 13
   clearnote
   EXIT FUNCTION
goalborder:
   LINE (0, 0)-(319, 188), n1, B: LINE (1, 1)-(318, 187), n2, B: LINE (2, 2)-(317, 186), n3, B
   LINE (3, 3)-(316, 185), n1, B: LINE (4, 4)-(315, 184), n2, B: LINE (5, 5)-(314, 183), n3, B
   d = timing(4)
   WHILE poll(d, 16)
   WEND
   RETURN
wonmathtest:
   gl = gl + 1
   p1 = 1
   p2 = 2
   IF EGA THEN p1 = 10: p2 = 9
   LINE (0, 0)-(318, 6), p1, BF
   LINE (0, 0)-(6, 198), p1, BF
   LINE (0, 191)-(318, 198), p1, BF
   LINE (311, 0)-(318, 198), p1, BF
   LINE (0, 0)-(318, 198), p2, B
   LINE (1, 199)-(319, 199), p2
   LINE -(319, 1), p2
   LINE (6, 6)-(311, 191), p2, B
   LINE (7, 192)-(312, 192), p2
   LINE -(312, 7), p2

   IF drill THEN
      prnt 60, -1, "@FBYou have solved" + STR$(maxscore) + " problems!"
   ELSE
      prnt 60, -1, "@FBYour score has reached" + STR$(maxscore) + " points!"
   END IF
   screenflash 0, 2, 0, 0
   prnt 74, -1, "@FCYou have won this level of Mathtest!"
   WHILE INKEY$ <> ""
   WEND
   IF EGA THEN PALETTE 13, 13
   FOR i = 1 TO 10
      j = 42
      gamethree 1, 1, j, s
      IF j = 3 OR j = 4 THEN EXIT FUNCTION
   NEXT i
   IF EGA THEN PALETTE 13, 4

   'prnt 100, -1, "Remember, there's room for improvement..."
   'prnt 111, -1, "Next time, try a harder type of math"
   'prnt 122, -1, "problem or increase the speed."
   'prnt 133, -1, "Good luck!"
   's = INT(RND(1) * 2) + 1
   'SELECT CASE s
   '   CASE 1
         prnt 100, -1, "Come back again sometime!"
   '   CASE 2
   '      prnt 100, -1, "Until next time..."
   'END SELECT

   IF drill AND drillmax < 20 THEN
      prnt 150, -1, "Game Score:@FB" + STR$(sc)
      j = INT(maxscore / drillmax)
      IF j > sc THEN
         prnt 161, -1, "Possible game score:@FB" + STR$(j)
      ELSE
         prnt 161, -1, "@ZPERFECT!"
         IF s THEN bplay "mfo3<g32>c32e32g16e32g16"
      END IF
   END IF
  
   prnt 178, -1, "@ZPress any key..."
   WHILE INKEY$ <> ""
   WEND
   WHILE INKEY$ = ""
   WEND

END FUNCTION

SUB speedkeys (s, os)

   t = 62
   IF EGA THEN t = 124
   DIM s9(t)

   IF EGA THEN p1 = 10: p2 = 9 ELSE p1 = 1: p2 = 2
34 LINE (0, 0)-(319, 199), 0, BF: x1 = 0
   LINE (0, 0)-(319, 199), p2, B
   LINE (1, 1)-(318, 198), p2, B
   LINE (4, 4)-(315, 195), p1, B
   prnt 10, -256, "@Z The Speedkeys Practice Program "
   CALL prnt(30, -1, "Speedkeys lets you practice")
   CALL prnt(39, -1, "the number keys.")
   t = 1
   IF EGA THEN p1 = 2: p2 = 4 ELSE p1 = 1: p2 = 2
   FOR i = 60 TO 240 STEP 20
      LINE (i, 70)-(i + 20, 90), p1, B
      LINE (i + 1, 71)-(i + 19, 89), p2, B
      ns$ = ""
      makenumst t, ns$
      nc = i + 7
      nr = 72
      bignumber nc, nr, ns$
      t = t + 1: IF t > 9 THEN t = 0
   NEXT i
   IF EGA THEN p1 = 1 ELSE p1 = 1
   LINE (150, 100)-(168, 118), p1, BF
   GET (150, 100)-(168, 118), s9
   LINE (150, 100)-(168, 118), 0, BF
spkylp:
   LINE (6, 98)-(313, 149), 0, BF
   IF x1 = 0 THEN GOTO newkeygame
   CALL prnt(48, -1, "  Best time so far:@FB" + STR$(x1) + "@FD seconds.  ")
newkeygame:
   CALL prnt(188, -1, "Press <ESC> to exit Speedkeys")
   CALL prnt(100, -1, "When a box flashes, press the number key")
   CALL prnt(109, -1, "as fast as you can. You will have 20")
   CALL prnt(118, -1, "chances.")
   prnt 134, -256, "@Z Press any key to start!! "
skbkl:
   a$ = INKEY$: IF a$ = "" THEN GOTO skbkl
   IF RIGHT$(a$, 1) = ";" THEN helpscr 2, s: a$ = "": GOTO skbkl
   IF a$ = CHR$(27) THEN GOTO exspeedkey
   ms = 0
   t! = TIMER
   LINE (60, 175)-(200, 184), 0, BF
   CALL prnt(165, 60, "Misses:@FB" + STR$(ms) + " ")
   LINE (6, 98)-(313, 149), 0, BF
   FOR i = 1 TO 20
skgklp:
      a$ = INKEY$: IF a$ <> "" THEN GOTO skgklp
      IF s THEN bsound 800, 1
      CALL prnt(155, 60, "Chance:@FB" + STR$(i) + " ")
      a = INT(RND(1) * 10) + 1
      x2 = 40 + a * 20
      IF a = 10 THEN a = 0
jllop:
      PUT (x2 + 1, 71), s9
      t = timing(4)
      WHILE poll(t, 8)
         a$ = INKEY$
         IF a$ = CHR$(27) THEN GOTO exspeedkey
         IF a$ <> "" THEN IF ASC(a$) = a + 48 THEN GOTO gotitrt
         IF a$ <> "" THEN IF ASC(a$) >= 48 AND ASC(a$) <= 57 THEN GOTO skwrong
      WEND
      PUT (x2 + 1, 71), s9
      t = timing(4)
      WHILE poll(t, 6)
      WEND
      GOTO jllop
skwrong:
      IF EGA THEN PALETTE 0, 4 ELSE COLOR 4
      bplay "mb"
      IF s THEN bsound 100, 4
      bplay "mf"
      ms = ms + 1
      CALL prnt(165, 60, "Misses:@FB" + STR$(ms) + " ")
      FOR d = 1 TO 5
         'FOR n2 = 1 TO 5000 * os: NEXT n2

'******* TIMESLICE!
       
         IF s THEN bsound 100, 2 ELSE bsound 0, 2
      NEXT d
      IF EGA THEN PALETTE 0, 0 ELSE COLOR 0
      FOR d = 100 TO 40 STEP -1
         IF s THEN bsound 0, .1: bsound d, .2 ELSE bsound 0, .3
      NEXT d
      PUT (x2 + 1, 71), s9
      GOTO sknxt
gotitrt:
      IF s THEN bplay "o3mb<g16>c8"
      screenflash s, 2, 0, 0
      PUT (x2 + 1, 71), s9
sknxt:
   NEXT i
   t2! = TIMER
   CALL prnt(175, 60, "Time:@FB" + STR$(INT(t2! - t!)) + "@FD seconds.")
   IF INT(t2! - t!) < x1 THEN x1 = INT(t2! - t!): IF s THEN bplay "mfo3<g32>c32e32g16e32g16"
   IF x1 = 0 THEN x1 = INT(t2! - t!)
   bplay "mb"
   IF ms = 0 THEN
      FOR i = 100 TO 1200 STEP 10
         IF s THEN bsound i, .1: bsound i - 50, .1
      NEXT i
   END IF
   GOTO spkylp
exspeedkey:
   LINE (0, 0)-(319, 199), 0, BF

END SUB

SUB subselect (num, var)

   SHARED scrbuf(), helpocc AS INTEGER

   CONST t1$ = "@ZBasic"
   CONST t2$ = "@ZSolving the Parts"
   CONST t3$ = "@ZNegatives"
   CONST t4$ = "@ZAdding and Carrying"
   CONST t5$ = "@ZCarrying: Advanced"
   CONST t6$ = "@ZDecimals"
   CONST t7$ = "@ZCustom"
   CONST t8$ = "@ZSubtracting and Borrowing"
   CONST t9$ = "@ZBorrowing: Advanced"
   CONST t10$ = "@ZPractice a Table"
   CONST t11$ = "@ZCarrying and Multiplying"
   CONST t12$ = "@ZLong Multiplication"
   CONST t13$ = "@ZLong Division"
   CONST t14$ = "@ZAdvanced Long Division"
   CONST t15$ = "@ZUse Carrying/Borrowing"
   CONST t16$ = "@ZCarrying/Borrowing: Advanced"
   CONST t17$ = "@ZLong Problems"
   CONST t18$ = "@ZAdvanced Long Problems"
   CONST t19$ = "@ZIntermediate"
   CONST t20$ = "@ZAdvanced"
   CONST t21$ = "@ZOops - Go Back"
   CONST t22$ = "@ZExit Mathtest"

showdbagain:
   IF helpocc = 1 THEN
      IF EGA THEN PCOPY 1, 0 ELSE PUT (0, 0), scrbuf, PSET
      helpocc = 0
   END IF
   scrbuf(7992) = 16
   scrbuf(7993) = 8
   FOR c = 7994 TO 8001
      scrbuf(c) = -1
   NEXT c

   IF EGA THEN
      scrbuf(7984) = 8
      scrbuf(7985) = 8
      FOR c = 7986 TO 8001 STEP 2
         scrbuf(c) = -1
         scrbuf(c + 1) = 0
      NEXT c
   END IF
   sq = 7

   td = 0
   nb = 0
   sep = 0
   escalt = 0
  
   IF num >= 10 AND num <= 17 THEN
      x = 56
      xlen = 260
      ss = 78
      escalt = -1
   END IF
   SELECT CASE num
      CASE 1:
         x1 = 173
         y1 = 121
         x2 = 304
         y2 = 188
         GET (x1, y1)-(x2, y2), scrbuf
         GOSUB dialog
         prnt 123, -437, "@ZSelect Skill Level:"
         prnt 135, 201, "@ZBeginning"
         prnt 145, 201, "@ZBasic"
         prnt 155, 201, "@ZIntermediate"
         prnt 165, 201, "@ZComplex"
         prnt 175, 201, "@ZAdvanced"
         lm = 5
         ss = 135
         x = 183
         xlen = 294
         sq = 6

      CASE 2:
         x1 = 161
         y1 = 117
         x2 = 292
         y2 = 194
         GET (x1, y1)-(x2, y2), scrbuf
         GOSUB dialog
         prnt 119, -442, "@ZSelect Speed:"
         prnt 131, 187, "@ZFastest"
         prnt 141, 187, "@ZFast"
         prnt 151, 187, "@ZMedium"
         prnt 161, 187, "@ZMore Time"
         prnt 171, 187, "@ZMost Time"
         prnt 181, 187, "@ZNo Time Limit"
         lm = 6
         ss = 131
         x = 171
         xlen = 282

      CASE 3:
         'x1 = 171
         'y1 = 141
         'x2 = 276
         'y2 = 178
         'GET (x1, y1)-(x2, y2), scrbuf
         'GOSUB dialog
         'prnt 143, -438, "@ZSelect Sound:"
         'prnt 155, 214, "@ZOn"
         'prnt 165, 214, "@ZOff"
         'lm = 2
         'ss = 155
         'x = 180
         'xlen = 266

         x1 = 171
         y1 = 137
         x2 = 276
         y2 = 174
         GET (x1, y1)-(x2, y2), scrbuf
         GOSUB dialog
         prnt 139, -438, "@ZSelect Sound:"
         prnt 151, 214, "@ZOn"
         prnt 161, 214, "@ZOff"
         lm = 2
         ss = 151
         x = 180
         xlen = 266

      CASE 4:
         x1 = 85
         y1 = 60
         x2 = 235
         y2 = 108
         sq = 19
         GET (x1, y1)-(x2, y2), scrbuf
         GOSUB dialog
         prnt 62, -380, "@ZSelect Game:"
         prnt 74, 110, "@ZRocket Game"
         prnt 84, 110, "@ZThrowing Game"
         prnt 94, 110, "@ZLight-beam Game"
         lm = 3
         ss = 74
         x = 96
         xlen = 218

      CASE 5:
         x1 = 18
         y1 = 65
         x2 = 300
         y2 = 172
         sq = 18
         GET (x1, y1)-(x2, y2), scrbuf
         GOSUB dialog
         prnt 67, -256, "@ZDrill Options"
         prnt 79, 32, "@ZDefault (depends upon problem type)"
         prnt 89, 32, "@ZGames increase the score"
         prnt 99, 32, "@ZGame appears after every problem"
         prnt 109, 32, "@ZGame appears after every 2 problems"
         prnt 119, 32, "@ZGame appears after every 5 problems"
         prnt 129, 32, "@ZGame appears after every 10 problems"
         prnt 139, 32, "@ZGame appears after every 20 problems"
         prnt 149, 32, "@ZGame appears after every 30 problems"
         prnt 159, 32, "@ZNo games appear at all (practice)"
         lm = 9
         ss = 79
         x = 24
         xlen = 290

      CASE 6:
         x1 = 171
         y1 = 127
         x2 = 292
         y2 = 164
         GET (x1, y1)-(x2, y2), scrbuf
         GOSUB dialog
         prnt 129, -445, "@ZProblem Type:"
         prnt 141, 197, "@ZStacked Up"
         prnt 151, 197, "@ZFlat"
         lm = 2
         ss = 141
         x = 180
         xlen = 282
         sq = 21

      CASE 7:
         x1 = 200
         y1 = 61
         x2 = 275
         y2 = 188
         GET (x1, y1)-(x2, y2), scrbuf
         GOSUB dialog
         prnt 63, -477, "@ZTable:"
         FOR i = 2 TO 12
            prnt 55 + i * 10, 226, "@Z" + STR$(i)
         NEXT i
         lm = 11
         ss = 75
         x = 210
         xlen = 261
         sq = 21

      CASE 10: 'Additon
         lm = 9
         sep = 8
         prnt 78, -1, t1$': po(0) = 0: pn(0, 0) = 3: pn(0, 1) = 5
         prnt 88, -1, t2$': po(1) = 0: pn(1, 0) = 3: pn(1, 2) = 7
         prnt 98, -1, t3$': po(2) = 80: pn(2, 0) = 6: pn(2, 1) = 2
         prnt 108, -1, t4$
         prnt 118, -1, t5$
         prnt 128, -1, t6$
         prnt 138, -1, t7$
         prnt 153, -1, t21$
         prnt 163, -1, t22$

      CASE 11: 'Subtraction
         lm = 9
         sep = 8
         prnt 78, -1, t1$
         prnt 88, -1, t2$
         prnt 98, -1, t3$
         prnt 108, -1, t8$
         prnt 118, -1, t9$
         prnt 128, -1, t6$
         prnt 138, -1, t7$
         prnt 153, -1, t21$
         prnt 163, -1, t22$

      CASE 12: 'Multiplication
         lm = 10
         sep = 9
         ss = 75
         prnt 75, -1, t1$
         prnt 85, -1, t10$
         prnt 95, -1, t2$
         prnt 105, -1, t3$
         prnt 115, -1, t6$
         prnt 125, -1, t11$
         prnt 135, -1, t12$
         prnt 145, -1, t7$
         prnt 160, -1, t21$
         prnt 170, -1, t22$

      CASE 13: 'Division
         lm = 10
         sep = 9
         ss = 75
         prnt 75, -1, t1$
         prnt 85, -1, t10$
         prnt 95, -1, t2$
         prnt 105, -1, t3$
         prnt 115, -1, t6$
         prnt 125, -1, t13$
         prnt 135, -1, t14$
         prnt 145, -1, t7$
         prnt 160, -1, t21$
         prnt 170, -1, t22$

      CASE 14: 'Add & Sub.
         lm = 9
         sep = 8
         prnt 78, -1, t1$
         prnt 88, -1, t2$
         prnt 98, -1, t3$
         prnt 108, -1, t15$
         prnt 118, -1, t16$
         prnt 128, -1, t6$
         prnt 138, -1, t7$
         prnt 153, -1, t21$
         prnt 163, -1, t22$

      CASE 15: 'Mult. & Div.
         lm = 10
         sep = 9
         ss = 75
         prnt 75, -1, t1$
         prnt 85, -1, t10$
         prnt 95, -1, t2$
         prnt 105, -1, t3$
         prnt 115, -1, t6$
         prnt 125, -1, t17$
         prnt 135, -1, t18$
         prnt 145, -1, t7$
         prnt 160, -1, t21$
         prnt 170, -1, t22$

      CASE 16: 'All
         lm = 8
         sep = 7
         prnt 78, -1, t1$
         prnt 88, -1, t2$
         prnt 98, -1, t3$
         prnt 108, -1, t19$
         prnt 118, -1, t20$
         prnt 128, -1, t7$
         prnt 143, -1, t21$
         prnt 153, -1, t22$

      CASE 17: 'Main Menu
         lm = 10
         prnt 75, -1, "@ZAdd"
         prnt 85, -1, "@ZSubtract"
         prnt 95, -1, "@ZMultiply"
         prnt 105, -1, "@ZDivide"
         prnt 115, -1, "@ZAdd and Subtract"
         prnt 125, -1, "@ZMultiply and Divide"
         prnt 135, -1, "@ZAll"
         prnt 150, -1, "@ZRun SpeedKeys"
         prnt 160, -1, "@ZInformation Screen"
         prnt 170, -1, "@ZExit Mathtest"
         td = -1
         nb = -1
         sep = 8
         sq = 5
         ss = 75
         escalt = -1
   END SELECT

   d = 0
   t! = TIMER: tc! = t!
   IF sep AND var >= sep THEN ss = ss + 5
   GOSUB barplotsub
   DO
      a$ = INKEY$
      IF a$ = "K" OR a$ = "k" THEN var = -2: d = 1
      IF a$ = "I" OR a$ = "i" THEN var = -3: d = 1
      IF a$ = CHR$(4) AND num > 9 AND num < 18 THEN var = -7: d = 1
      IF (a$ = "B" OR a$ = "b") AND nb = 0 THEN var = -4: d = 1
      IF RIGHT$(a$, 1) = ";" THEN
         IF num < 10 THEN PUT (x1, y1), scrbuf, PSET
         IF num >= 10 AND num <= 16 THEN sq = 20
         helpscr sq, s
         IF num < 10 THEN GOTO showdbagain
      END IF
      IF a$ = CHR$(27) OR a$ = CHR$(13) OR a$ = " " THEN d = 1: GOSUB barplotsub
      IF escalt AND a$ = CHR$(27) THEN var = -6
      IF a$ = "8" THEN a$ = " I"
      IF a$ = "2" THEN a$ = " Q"
      IF LEN(a$) = 2 AND d = 0 THEN
         a = ASC(RIGHT$(a$, 1))
         IF a > 70 AND a < 74 THEN
            GOSUB barplotsub
            IF var > 1 THEN
               IF var = sep THEN ss = ss - 5
               var = var - 1
            ELSE
               var = lm
               IF sep <> 0 THEN ss = ss + 5
            END IF
            GOSUB barplotsub
         END IF
         IF a > 78 AND a < 82 THEN
            GOSUB barplotsub
            IF var < lm THEN
               var = var + 1
               IF var = sep THEN ss = ss + 5
            ELSE
               var = 1
               IF sep <> 0 THEN ss = ss - 5
            END IF
            GOSUB barplotsub
         END IF
      END IF
      IF td THEN
         tc! = TIMER
         IF a$ <> "" THEN t! = TIMER
         IF tc! - t! > 30 THEN var = -5: d = 1
      END IF
   LOOP UNTIL d = 1

   IF num < 10 THEN PUT (x1, y1), scrbuf, PSET
   EXIT SUB
  
dialog:
   LINE (x1 + 1, y1 + 1)-(x2 - 1, y2 - 1), 0, BF
   LINE (x1, y1)-(x2 - 1, y2 - 1), 3, B
   IF EGA THEN c = 7 ELSE c = 3
   LINE (x1 + 1, y2)-(x2, y2), c
   LINE -(x2, y1 + 1), c
   LINE (x1, y1)-(x2 - 1, y1 + 10), 3, BF
   RETURN

barplotsub:
   IF EGA THEN
      FOR c = x TO xlen STEP 8
         PUT (c, ss + (var - 1) * 10), scrbuf(7984), XOR
      NEXT c
   ELSE
      FOR c = x TO xlen STEP 8
         PUT (c, ss + (var - 1) * 10), scrbuf(7992), XOR
      NEXT c
   END IF
   RETURN

END SUB

SUB textshare

   EXIT SUB
  
   SCREEN 0, 0, 0, 0
   WIDTH 80
   COLOR 7, 0
   CLS

   COLOR 14, 1
   center 1, STRING$(21, " ") + ">> MATHTEST, Version 3.10-S <<" + STRING$(21, " "), 1130, 1205, 1106
   center 2, STRING$(19, " ") + "Copyright (C) 1998, Kenneth Perrine" + STRING$(18, " "), 1413, 1307, 1395
   COLOR 11
   center 25, STRING$(22, " ") + "Press any key to continue..." + STRING$(22, " "), 1329, 1367, 1256
   COLOR 12, 0
   center 3, STRING$(72, "Ä"), 925, 791, 1427
   center 24, STRING$(72, "Ä"), 925, 791, 1427

   COLOR 7

   center 4, "Mathtest is a shareware product.  You are encouraged to freely", 2150, 1908, 1754
   center 5, "make copies of Mathtest and pass them on to friends for their", 2107, 1764, 1831
   center 6, "evaluation.  If you make use of this software, you are expected to", 1827, 2032, 2232
   center 7, "pay a registration fee of $20.00 to the author:", 1409, 1354, 1285
   COLOR 15
   center 8, "Kenneth Perrine ", 527, 458, 521
   center 9, "512 N. " + CHR$(34) + "K" + CHR$(34) + " St.  ", 299, 239, 286
   center 10, "Tacoma, WA  98403", 409, 377, 367
   COLOR 7
   center 12, "(If you wish, you may print out the included registration form", 1845, 2015, 1992
   center 13, "file MATHTEST.FRM; see the file MATHTEST.DOC or the registration", 1974, 1720, 1715
   center 14, "form for information on quantity discounts and site licenses.)", 2034, 2099, 1865
   COLOR 15
   center 16, "Upon reciept of your registration fee, you will receive a printed", 1964, 2169, 2067
   center 17, "manual, a registered version of Mathtest which does not display", 2076, 1757, 2186
   center 18, "these messages, notices and discounts for future releases of", 1898, 2071, 1835
   center 19, "Mathtest, and a licence to use the software on one computer and", 1984, 1958, 1908
   center 20, "to make unlimited numbers of copies for backup purposes.", 1971, 1685, 1732
   COLOR 7
   center 22, "Thanks for using Mathtest.  Any suggestions or comments you may", 2139, 1700, 2141
   center 23, "have about this software are very welcome.", 1237, 1284, 1505

   WHILE INKEY$ <> "": WEND
   WHILE INKEY$ = "": WEND
   CLS

END SUB

SUB waitfor (v)

   t = timing(4) AND &H7FFF
   IF 32767 - v < t THEN EXIT SUB
   WHILE (timing(4) AND &H7FFF) > t + v
   WEND

END SUB

SUB waitnote
  
   WHILE checknote > 32
   WEND

END SUB

