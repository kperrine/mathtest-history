'MATHPROB.BAS - Mathtest 3.60 math problem support routines
'Copyr. (C) Kenneth Perrine, 2000

   DECLARE SUB printfield (fielddat AS ANY, i%, m%, dp%, cb() AS INTEGER)
   DECLARE SUB putsh (n%, x%, y%, t%)
   DECLARE SUB prnt (r%, c%, t$)
   DECLARE SUB strprocess (B$, a$, f%)
   DECLARE SUB bsound CDECL ALIAS "_bsound" (BYVAL pitch!, BYVAL duration!)
   DECLARE SUB putdialog (x1%, y1%, x2%, y2%, t$)
   DECLARE SUB subselect (num%, var%)
   DECLARE SUB helpscr (sq%, s%)
   DECLARE FUNCTION proboptsub% (holdopt%, hold%, holdoptnum%, sp%, s%, o3sw%, o3opt%, defsel%, practopt%)
   DECLARE FUNCTION optionalsub% (o2opt%, o3opt%, compopt%, deciopt%, csopt%, sp%, s%, defsel%)
   DECLARE FUNCTION checknote% CDECL
   DECLARE FUNCTION rand% (lo%, hi%)
   DECLARE FUNCTION decwhere% (a$)
   DECLARE FUNCTION parsestr$ (s$, n$)
   DECLARE FUNCTION parsecmd% (c$, m$)
   DECLARE FUNCTION trunc8$ (f$)
   DECLARE FUNCTION rev1str2$ (a$)
   DECLARE FUNCTION realstring$ (a$)
   DECLARE FUNCTION revstr$ (a$, operation%)
   DECLARE FUNCTION stradd$ (n AS SINGLE, m AS INTEGER)
   DECLARE FUNCTION stradd2$ (n$, m AS INTEGER)
   DECLARE FUNCTION addc! (n1!, n2!)
   DECLARE FUNCTION mulc! (n1!, n2!)
   DECLARE FUNCTION decleft! (n!, rep%)
   DECLARE FUNCTION decplaces% (num AS SINGLE)
   DECLARE FUNCTION decrightdbl# (n#, rep%)
   DECLARE FUNCTION decleftdbl# (n#, rep%)
   DECLARE FUNCTION decright! (n!, rep%)
   DECLARE FUNCTION timing% CDECL (BYVAL x%)
   DECLARE FUNCTION poll% (tm%, wt%)

   TYPE fielddattype
      x AS INTEGER
      y AS INTEGER
      length AS INTEGER
      attr AS INTEGER
      str AS STRING * 10
   END TYPE
  
   TYPE preftype
      carryvisible AS INTEGER
   END TYPE

   DEFINT A-Z
   COMMON SHARED EGA, pref AS preftype

   DIM sc(14) AS INTEGER

FUNCTION addc! (n1!, n2!)

   a$ = STR$(n1!)
   n = LEN(a$)
   flag = 0
   i = 1
   WHILE i <= n AND NOT flag
      IF MID$(a$, i, 1) = "." THEN flag = -1
      i = i + 1
   WEND
   d1 = 0
   IF flag THEN d1 = n - i + 1

   a$ = STR$(n2!)
   n = LEN(a$)
   flag = 0
   i = 1
   WHILE i <= n AND NOT flag
      IF MID$(a$, i, 1) = "." THEN flag = -1
      i = i + 1
   WEND
   d2 = 0
   IF flag THEN d2 = n - i + 1

   IF d1 > d2 THEN d = d1 ELSE d = d2

   a$ = STR$(n1!)
   num1# = VAL(a$)
   a$ = STR$(n2!)
   num2# = VAL(a$)
   IF d THEN
      num1# = decrightdbl#(num1#, d)
      num2# = decrightdbl#(num2#, d)
   END IF

   num3# = num1# + num2#
   num3# = decleftdbl#(num3#, d)
   a$ = STR$(num3#)
   t! = VAL(a$)
   addc! = t!
   IF LEN(a$) > 8 THEN addc! = 1111111

END FUNCTION

SUB cmdlinehelp
   PRINT "MATHTEST Freeware Version 3.60: Copyright (C) 2000, Kenneth Perrine"
   PRINT
   PRINT "Command-line switches-- Please refer to MATHTEST.TXT for more information."
   PRINT "  /A=number  Assigns the top number in math problems as a certain value."
   PRINT "  /C         Causes Mathtest to run in CGA four-color mode."
   PRINT "  /D=value   Sets the Mathtest drill mode.  Valid values: D, 0, 1, 2, 5, 10,"
   PRINT "               20, 30, and 60.  Use /D=D for default, /D=0 to base scoring on"
   PRINT "               won games, /D=1.../D=60 to set number of problems before a game"
   PRINT "               appears.  /D=60 turns the games off.  Changes are saved."
   PRINT "  /E=value   Sets the problem review mode.  /E=1, the default, displays review"
   PRINT "               problems with no timer.  /E=2 displays review problems with a"
   PRINT "               slow timer, and /E=3 turns them off.  This setting is saved."
   PRINT "  /F=[path]filename"
   PRINT "               Changes the default configuration file and path.  If a path with-"
   PRINT "               out a filename is given, Mathtest uses the name MATHTEST.CFG in"
   PRINT "               the location of the path."
   PRINT "  /G=number  Changes the first game that appears when a math problem is answered"
   PRINT "               correctly.  Valid numbers are 1 (default), 2, or 3."
   PRINT "  /H or /?   Displays command-line switch help (which has been done)."
   PRINT "  /N         Changes in the program are not written to the configuration file."
   PRINT "  /R         Clears and resets the configuration file."
END SUB

FUNCTION decleft! (n!, rep)
 
   a$ = STR$(n!)
   FOR r = 1 TO rep
      j = 0
      e = LEN(a$)
      FOR i = 1 TO e
         IF MID$(a$, i, 1) = "." THEN j = i - 1
      NEXT i
      e = LEN(a$)
      IF j THEN
         IF j = 1 THEN
            a$ = LEFT$(a$, 1) + "0" + RIGHT$(a$, e - 1)
            j = j + 1
            e = e + 1
         END IF
         a$ = LEFT$(a$, j - 1) + "." + MID$(a$, j, 1) + RIGHT$(a$, e - j - 1)
         j = j - 1
      ELSE
         a$ = LEFT$(a$, e - 1) + "." + RIGHT$(a$, 1)
         j = LEN(a$) - 1
      END IF
   NEXT r
   decleft! = VAL(a$)

END FUNCTION

FUNCTION decleftdbl# (n#, rep)

   a$ = STR$(n#)
   FOR r = 1 TO rep
      j = 0
      e = LEN(a$)
      FOR i = 1 TO e
         IF MID$(a$, i, 1) = "." THEN j = i - 1
      NEXT i
      e = LEN(a$)
      IF j THEN
         IF j = 1 THEN
            a$ = LEFT$(a$, 1) + "0" + RIGHT$(a$, e - 1)
            j = j + 1
            e = e + 1
         END IF
         a$ = LEFT$(a$, j - 1) + "." + MID$(a$, j, 1) + RIGHT$(a$, e - j - 1)
         j = j - 1
      ELSE
         a$ = LEFT$(a$, e - 1) + "." + RIGHT$(a$, 1)
         j = LEN(a$) - 1
      END IF
   NEXT r
   decleftdbl# = VAL(a$)

END FUNCTION

FUNCTION decplaces (num AS SINGLE)

   n = 0
   f = 0
   a$ = STR$(num)
   FOR i = 1 TO LEN(a$)
      IF f THEN n = n + 1
      IF MID$(a$, i, 1) = "." THEN f = -1
   NEXT i
   decplaces = n
 
END FUNCTION

FUNCTION decright! (n!, rep)
 
   a$ = STR$(n!)
   FOR r = 1 TO rep
      j = 0
      e = LEN(a$)
      FOR i = 1 TO e
         IF MID$(a$, i, 1) = "." THEN j = i
      NEXT i
      e = LEN(a$)
      IF j THEN
         IF j = e - 1 THEN
            a$ = LEFT$(a$, e - 2) + RIGHT$(a$, 1)
            j = 0
         ELSE
            a$ = LEFT$(a$, j - 1) + MID$(a$, j + 1, 1) + "." + RIGHT$(a$, e - j - 1)
            j = j + 1
         END IF
      ELSE
         a$ = a$ + "0"
         j = j + 1
      END IF
   NEXT r
   decright! = VAL(a$)

END FUNCTION

FUNCTION decrightdbl# (n#, rep)
 
   a$ = STR$(n#)
   FOR r = 1 TO rep
      j = 0
      e = LEN(a$)
      FOR i = 1 TO e
         IF MID$(a$, i, 1) = "." THEN j = i
      NEXT i
      e = LEN(a$)
      IF j THEN
         IF j = e - 1 THEN
            a$ = LEFT$(a$, e - 2) + RIGHT$(a$, 1)
            j = 0
         ELSE
            a$ = LEFT$(a$, j - 1) + MID$(a$, j + 1, 1) + "." + RIGHT$(a$, e - j - 1)
            j = j + 1
         END IF
      ELSE
         a$ = a$ + "0"
         j = j + 1
      END IF
   NEXT r
   decrightdbl# = VAL(a$)

END FUNCTION

FUNCTION decwhere (a$)
   m = 0
   FOR i = 1 TO LEN(a$)
      IF MID$(a$, i, 1) = "." THEN m = i
   NEXT i
   decwhere = m

END FUNCTION

SUB errordlg (num)

   SELECT CASE num
      CASE 1
         putdialog 30, 57, 290, 133, "@Z'Assign' Value Error"
         prnt 73, -1, "Valid values for the 'assign' (/A)"
         prnt 83, -1, "option are from zero to 100. All"
         prnt 93, -1, "other values are invalid."
         prnt 103, -1, "Exit Mathtest to try again."
         prnt 118, -1, "Press any key to continue."
         WHILE INKEY$ <> ""
         WEND
         WHILE INKEY$ = ""
         WEND
         LINE (30, 57)-(291, 134), 0, BF

      CASE 2
         putdialog 30, 57, 290, 133, "@ZDrill Value Error"
         prnt 73, -1, "When using the drill (/D) option,"
         prnt 83, -1, "give a value, such as /D=5. Valid"
         prnt 93, -1, "values are D, 0, 1, 2, 5, 10, 20, 30,"
         prnt 103, -1, "or 60. Exit Mathtest to try again."
         prnt 118, -1, "Press any key to continue."
         WHILE INKEY$ <> ""
         WEND
         WHILE INKEY$ = ""
         WEND
         LINE (30, 57)-(291, 134), 0, BF

      CASE 3

      CASE 4
         putdialog 30, 57, 290, 133, "@ZGame Selector Error"
         prnt 73, -1, "When using the /G option, specify a"
         prnt 83, -1, "value, such as /G=1. Valid values are"
         prnt 93, -1, "1, 2, or 3. These numbers determine"
         prnt 103, -1, "which game appears first."
         prnt 118, -1, "Press any key to continue."
         WHILE INKEY$ <> ""
         WEND
         WHILE INKEY$ = ""
         WEND
         LINE (30, 57)-(291, 134), 0, BF

      CASE 5
         putdialog 30, 57, 290, 133, "@ZReview Value Error"
         prnt 73, -1, "When using the review (/E) option,"
         prnt 83, -1, "give a value, such as /R=1. Valid"
         prnt 93, -1, "values are 1, 2, or 3.  Exit"
         prnt 103, -1, "Mathtest to try again."
         prnt 118, -1, "Press any key to continue."
         WHILE INKEY$ <> ""
         WEND
         WHILE INKEY$ = ""
         WEND
         LINE (30, 57)-(291, 134), 0, BF



   END SELECT
END SUB

SUB horizontal (fielddat AS fielddattype, number() AS SINGLE, nrb, o2, p1, operation)

   'DIM xda(1 TO 3) AS INTEGER, sc(50) AS INTEGER
 
   top$ = "@Z@S0@x"
   low$ = top$
   nr = nrb
   xp = -1
   nrp = -1
   tworow = 0
  
   a$ = STR$(number(p1))
   d = 0
   'IF LEN(a$) > 2 THEN IF MID$(a$, 2, 1) = "." THEN d = 1
   IF o2 THEN d = d + 1
   IF LEFT$(a$, 1) = "-" THEN d = d - 1 ' Already counted for.
  
   x = (LEN(stradd$(number(1), 0)) + LEN(stradd$(number(2), 0)) + LEN(stradd$(number(3), 0)) + 8 + (d * 2)) * 8
   IF x > 284 THEN
      tworow = -1
      x = (LEN(stradd$(number(1), 0)) + LEN(stradd$(number(2), 0)) + 4) * 8
   END IF
 
   FOR i = 1 TO 3
      IF p1 <> i THEN
         top$ = top$ + stradd$(number(i), 0)
         low$ = low$ + stradd$(number(i), 1)
      ELSE
         p2 = LEN(top$) - 7
         wdth = LEN(stradd$(number(i), 0)) + (d * 2)
         'top$ = top$ + STRING$(LEN(stradd$(number(i), 0)) + d, " ")
         'low$ = low$ + STRING$(LEN(stradd$(number(i), 0)) + d, " ")
         top$ = top$ + STRING$(wdth, " ")
         low$ = low$ + STRING$(wdth, " ")
      END IF
      IF i = 1 THEN
         SELECT CASE operation
            CASE 1
               top$ = top$ + stradd2$("!+!", 0)
               low$ = low$ + stradd2$("!+!", 1)
            CASE 2
               top$ = top$ + stradd2$("!'!", 0)
               low$ = low$ + stradd2$("!'!", 1)
            CASE 3
               top$ = top$ + stradd2$("!*!", 0)
               low$ = low$ + stradd2$("!*!", 1)
            CASE 4
               top$ = top$ + stradd2$("!/!", 0)
               low$ = low$ + stradd2$("!/!", 1)
         END SELECT
         'xda(2) = LEN(top$) - 7
      END IF
      IF (tworow AND i = 2) OR i = 3 THEN
         x = 160 - x \ 2
         prnt nr, x, top$
         prnt nr + 8, x, low$

         IF tworow AND i = 2 THEN
            IF p1 < 3 THEN
               nrp = nr
               xp = x
            END IF
            nr = nr + 18
            x = (LEN(stradd$(number(3), 0)) + 4) * 8
            top$ = "@Z@S0@x"
            low$ = top$
         END IF
      END IF

      IF i = 2 THEN
         top$ = top$ + stradd2$("!=!", 0)
         low$ = low$ + stradd2$("!=!", 1)
      END IF
   NEXT i

   IF nrp = -1 THEN nrp = nr
   IF xp = -1 THEN xp = x

   fielddat.x = p2 * 8 + xp
   fielddat.y = nrp
   'fielddat.length = LEN(stradd$(number(p1), 0)) \ 2
   fielddat.length = wdth \ 2
   fielddat.attr = 1
   fielddat.str = ""

END SUB

SUB keyentry (fielddat() AS fielddattype, fields, number() AS SINGLE, carrydat(), operation, o2, o3, sp, mt, theans, cs, ga, gameadjust, s, dp, ret, bv, deci)

   ' mt: How many blocks of 20 problems have been solved.

   SHARED sc() AS INTEGER
   DIM cb(56), cd(16), ans AS SINGLE, temp AS SINGLE
 
   SELECT CASE operation
      CASE 1: prnt 10, 14, "@ZAdd."
      CASE 2: prnt 10, 14, "@ZSubtract."
      CASE 3: prnt 10, 14, "@ZMultiply."
      CASE 4: prnt 10, 14, "@ZDivide."
   END SELECT

   IF sp <> 6 THEN
      prnt 27, -1, "TIME:"
      af = 200
      d = 5
      cr = 0
      FOR i = 25 TO 15 STEP -2
         prnt 59, af - 11, "@Z" + STR$(d)
         LINE (af, 54)-(af, 57), 1'p1
         d = d - 1
         af = af - 16
      NEXT i
      LINE (119, 41)-(201, 53), 3, B
      LINE (120, 42)-(200, 52), 2, BF
   END IF

   delx = 0
   delsubinc = 15
   timernum = 5

   p1 = -1
   top$ = "@Z@S0@x"
   low$ = top$
   B$ = ""
   posx = 0' Current field.
   redo = 0
   i = 0
   ret = 0
   af = 0
   WHILE i < fields
      IF fielddat(i).attr = 1 OR fielddat(i).attr = 2 THEN
         LINE (fielddat(i).x - 3, fielddat(i).y - 2)-(fielddat(i).x + fielddat(i).length * 16, fielddat(i).y + 17), 2, B
         af = i
      END IF
      IF fielddat(i).attr = 3 OR fielddat(i).attr = 4 THEN LINE (fielddat(i).x - 3, fielddat(i).y - 2)-(fielddat(i).x + fielddat(i).length * 16, fielddat(i).y + 17), 1, B
      i = i + 1
   WEND

   SELECT CASE sp
      CASE 1: d = 9
      CASE 2: d = 13
      CASE 3: d = 18
      CASE 4: d = 28
      CASE 5: d = 50
      CASE 6: d = 0
   END SELECT

   IF mt AND d <> 0 THEN d = d - mt * d / 8
   IF cs > 2 THEN
      m! = cs - 1
      IF operation = 3 THEN
         'm! = m! + .3
         IF cs = 4 THEN m! = m! + 1
         IF cs = 5 THEN m! = m! + 2
      END IF
      IF operation = 4 THEN m! = m! + 1.5
      d = d * m!
   END IF
'LOCATE 1, 1
'PRINT "d = "; d


'      m = cs - 1
'This has been remarked out because I think it would be better.
'      IF operation = 4 THEN
'         IF cs > 2 THEN d = d * 2
'         m = m + 1
      'IF operation = 3 AND cs = 5 THEN m = m + 1
'      IF operation = 3 THEN d = d * 1.5 * cs - 1
      'IF m < 4 THEN m = m + 1
      'd = d * m
'   END IF

   IF deci THEN
      IF operation > 2 THEN d = d * 1.5 ELSE d = d * 1.2
   END IF

   m = LEN(B$)
   om = -1
   j = 1
   curcarry = -1
   switch = -1
   oldposx = -1

   t = timing(4)
   DO
      a$ = INKEY$
      IF a$ <> "" THEN
         IF operation = 3 AND posx = 0 AND fields > 2 AND fielddat(0).attr = 4 THEN
            IF LEFT$(B$, 1) <> "-" AND a$ = "-" OR a$ = "." OR a$ >= "0" AND a$ <= "9" THEN
               a = 0
               IF a$ = "." THEN
                  FOR i = 1 TO LEN(B$)
                     IF MID$(B$, i, 1) = "." THEN a = -1
                  NEXT i
               END IF
               IF LEN(B$) = fielddat(posx).length AND LEN(B$) < fielddat(2).length AND a = 0 THEN
                  fielddat(posx).length = fielddat(posx).length + 1
                  LINE (fielddat(posx).x - 3, fielddat(posx).y - 1)-(fielddat(posx).x - 3, fielddat(posx).y + 16), 0
                  fielddat(posx).x = fielddat(posx).x - 16
                  LINE (fielddat(posx).x - 3, fielddat(posx).y - 2)-(fielddat(posx).x + fielddat(posx).length * 16, fielddat(posx).y + 17), 1, B
               END IF
            END IF
         END IF
         IF (a$ = "+" OR a$ = "-") AND LEFT$(B$, 1) = "-" THEN
            strprocess B$, "-", 2
            j = 1
         ELSEIF a$ = "-" AND LEN(B$) < fielddat(posx).length THEN
            strprocess B$, "-", 1
            j = 1
         END IF
         IF a$ = "." AND LEN(B$) < fielddat(posx).length THEN
            IF fielddat(posx).attr <> 9 THEN
               j = 1
               IF LEN(B$) > 0 THEN
                  FOR i = 1 TO LEN(B$)
                     IF MID$(B$, i, 1) = "." THEN j = 0
                  NEXT i
               ELSE
                  j = 1
               END IF
               IF j = 1 THEN
                  SELECT CASE fielddat(posx).attr
                     CASE 1, 3, 9: i = 1
                     CASE 2, 4: i = 3
                  END SELECT
                  strprocess B$, ".", i
               END IF
            END IF
         END IF
         IF a$ >= "0" AND a$ <= "9" AND LEN(B$) < fielddat(posx).length THEN
            SELECT CASE fielddat(posx).attr
               CASE 1, 3, 9: i = 1
               CASE 2, 4: i = 3
            END SELECT
            strprocess B$, a$, i
            j = 1
         END IF
         
         IF LEN(a$) = 2 THEN
            IF (fielddat(posx).attr = 1 OR fielddat(posx).attr = 3 OR fielddat(posx).attr = 9) AND RIGHT$(a$, 1) = CHR$(75) THEN
               a$ = CHR$(8)
            ELSEIF (fielddat(posx).attr = 2 OR fielddat(posx).attr = 4) AND RIGHT$(a$, 1) = CHR$(77) THEN
               a$ = CHR$(8)
            END IF
         END IF
         IF a$ = CHR$(8) AND LEN(B$) > 0 THEN
            SELECT CASE fielddat(posx).attr
               CASE 1, 3, 9: i = 2
               CASE 2, 4: i = 4
            END SELECT
            strprocess B$, " ", i
            j = 1
         END IF
         
         IF a$ = CHR$(9) OR a$ = "/" OR a$ = CHR$(32) THEN
            switch = curcarry
            IF posx = curcarry THEN switch = oldposx
            IF operation = 3 THEN
               IF fielddat(posx).attr = 4 AND curcarry = -1 THEN
                  switch = posx + 1
               END IF
               IF posx = 2 AND curcarry = -1 THEN switch = 0
               om = -1
            END IF
            IF operation = 4 THEN
               IF fielddat(posx).attr = 1 AND fields > 1 THEN
                  IF LEN(B$) < 2 THEN switch = 1
                  'a = 1
                  'IF LEN(B$) > 1 THEN a = posx
                  'switch = a
               END IF
               IF posx = 1 AND curcarry = -1 THEN
                  IF LEN(B$) < 1 THEN switch = 0 ELSE switch = 2
               END IF
               IF posx = 2 AND curcarry = -1 THEN
                  IF LEN(B$) < 1 THEN switch = 1 ELSE switch = 0
               END IF
               'IF posx = 3 AND curcarry = -1 THEN switch = 0
               om = -1
            END IF
         END IF
         
         IF a$ = CHR$(17) THEN
            p1 = ga + gameadjust
            IF p1 > 3 THEN p1 = p1 - 3
            subselect 4, p1
            IF p1 > 0 AND p1 < 4 THEN
               ga = p1 - gameadjust
               IF ga < 1 THEN ga = ga + 3
            END IF
         END IF

         IF LEN(a$) > 1 THEN
            IF RIGHT$(a$, 1) = ";" THEN helpscr 9, s
            a = ASC(RIGHT$(a$, 1))
            IF a > 70 AND a < 74 THEN
               IF operation < 3 THEN
                  IF posx = 0 THEN switch = curcarry
               END IF
               IF operation = 3 THEN
                  IF curcarry = -1 AND (fielddat(posx).attr = 2 OR fielddat(posx).attr = 4) AND posx > 0 THEN switch = posx - 1
                  IF fielddat(posx).attr > 8 AND oldposx > 0 THEN switch = oldposx - 1
                  IF curcarry > -1 AND fielddat(posx).attr < 8 THEN switch = curcarry
                  om = -1
               END IF
               IF operation = 4 THEN
                  IF curcarry > -1 AND fielddat(posx).attr < 8 THEN switch = curcarry
                  IF fielddat(posx).attr > 8 THEN
                     IF oldposx > 0 THEN switch = oldposx - 1
                  ELSEIF curcarry = -1 THEN
                     IF posx > 0 THEN switch = posx - 1
                  END IF
                  om = -1
               END IF
            END IF
            IF a > 78 AND a < 82 THEN
               IF operation < 3 THEN
                  IF posx > 0 THEN switch = oldposx
               END IF
               IF operation = 3 THEN
                  IF (fielddat(posx).attr = 2 OR fielddat(posx).attr = 4) THEN
                     IF fielddat(posx + 1).attr = 2 OR fielddat(posx + 1).attr = 4 THEN
                        switch = posx + 1
                     END IF
                  END IF
                  IF fielddat(posx).attr > 8 THEN switch = oldposx
                  om = -1
               END IF
               IF operation = 4 THEN
                  IF fielddat(posx).attr < 5 AND posx < fields - 1 THEN
                     IF fielddat(posx + 1).attr < 5 THEN switch = posx + 1
                  END IF
                  IF fielddat(posx).attr > 8 THEN switch = oldposx
                  om = -1
               END IF
            END IF
         END IF

         IF a$ = CHR$(13) THEN
            'i = timing(2)
            IF fielddat(posx).attr > 4 THEN
               switch = oldposx
               a$ = ""
            END IF
            IF operation = 3 AND fielddat(posx).attr = 4 AND posx = 0 THEN
               IF VAL(fielddat(posx).str) = number(3) THEN
                  fielddat(2).str = fielddat(0).str
                  ret = 2
               ELSEIF VAL(revstr$(realstring$(fielddat(0).str), operation)) = number(3) THEN
                  fielddat(2).str = fielddat(0).str
                  ret = 2
               ELSEIF VAL(rev1str2$(realstring$(fielddat(0).str))) = number(3) THEN
                  fielddat(2).str = fielddat(0).str
                  ret = 2
               END IF
            END IF
            IF fielddat(posx).attr = 2 OR fielddat(posx).attr = 1 THEN
               IF operation <= 3 THEN
                  ret = 2
               END IF
               IF operation = 4 THEN
                  IF fielddat(2).attr < 5 AND fields > 2 THEN
                     IF LEN(B$) < fielddat(posx).length THEN
                        switch = 1
                        om = -1
                     ELSE
                        ret = 2
                     END IF
                  ELSE
                     ret = 2
                  END IF
               END IF
            END IF

            IF ret <> 2 THEN
               IF operation = 3 THEN
                  IF fielddat(posx).attr = 4 THEN
'*** IF OPERATION = 2 then Compare the answer, then proceed.
                     switch = posx + 1
                     om = -1
                  END IF
               END IF
               IF operation = 4 AND fielddat(posx).attr < 5 THEN
                  IF posx = 1 THEN
                     IF fields > 2 AND fielddat(2).attr < 5 THEN
                        switch = 2
                     ELSE
                        switch = 0
                     END IF
                  END IF
                  IF posx = 2 THEN switch = 0
                     'IF LEN(B$) < 1 THEN switch = 3 ELSE switch = 0
                  'END IF
                  'IF posx = 3 THEN switch = 0
                  om = -1
               END IF
               'compile answer.  If = then correct_ans.  If red-border...
            END IF
         END IF

         IF a$ = CHR$(27) THEN ret = 1: EXIT SUB
         '****************

      END IF

      IF operation = 3 AND fielddat(0).attr = 4 AND posx < 2 AND switch > -1 AND switch < 3 THEN
         ans = VAL(MID$(STR$(number(2)), 3 - posx, 1)) * number(1)
         IF VAL(rev1str2$(B$)) = ans AND ans <> 0 THEN
            B$ = rev1str2$(realstring$(fielddat(posx).str))
            fielddat(posx).str = B$
            printfield fielddat(posx), i, m, 0, cd()
         ELSEIF VAL(revstr$(B$, operation)) = ans AND ans <> 0 THEN
            B$ = revstr$(realstring$(fielddat(posx).str), operation)
            fielddat(posx).str = B$
            printfield fielddat(posx), i, m, 0, cd()
         END IF
      END IF
      IF operation = 4 AND posx = 1 AND switch > -1 AND fielddat(2).attr = 4 THEN
         cr = 0
         IF dp = 2 THEN cr = -1
         IF VAL(fielddat(0).str) >= 1 THEN
            IF VAL(revstr$(realstring$(fielddat(1).str), operation)) = VAL(LEFT$(fielddat(0).str, 1)) * number(2) THEN
               B$ = revstr$(realstring$(fielddat(1).str), operation)
               fielddat(1).str = B$
               printfield fielddat(1), i, m, cr, cd()
'************************************
            ELSEIF VAL(rev1str2$(realstring$(fielddat(1).str))) = VAL(LEFT$(fielddat(0).str, 1)) * number(2) THEN
               B$ = rev1str2$(realstring$(fielddat(1).str))
               fielddat(1).str = B$
               printfield fielddat(1), i, m, cr, cd()
            END IF
         END IF
      END IF
     
      IF switch <> -1 THEN
         GOSUB cursorgone
         j = 1
         oldposx = posx
         posx = switch
         B$ = ""
         FOR a = 1 TO 10
            IF MID$(fielddat(posx).str, a, 1) <> " " THEN B$ = B$ + MID$(fielddat(posx).str, a, 1)
         NEXT a
         m = LEN(B$)
         'redo = 0
         switch = -1
      ELSE
'**************************
'Carry-box spring-back: A bad thing?
         IF j AND fielddat(posx).attr = 9 AND LEN(B$) = fielddat(posx).length THEN switch = oldposx
      END IF

      IF j = 1 THEN
         cr = 0
         IF operation = 4 AND dp = 2 AND o3 THEN cr = -1
         bsound 100, .1 * (-s)
         fielddat(posx).str = B$
         IF om <> -1 THEN om = m
         printfield fielddat(posx), i, m, cr, cd()
         carrymode = 1

         IF fielddat(posx).attr < 8 AND i <> om THEN
            n = 1
            a = 0
            IF LEN(STR$(number(3))) > i AND sc(13) > 0 THEN
               IF operation = 1 AND i = sc(13) - 1 THEN carrymode = 2
               IF operation = 2 AND i = sc(13) - 1 THEN carrymode = 2
            END IF
            DO
               IF fields > 1 AND carrydat(n, 0) = posx AND carrydat(n, 1) = i + carrymode THEN a = -1
               IF NOT a THEN n = n + 1
            LOOP UNTIL a OR n > 15
            IF n > 15 THEN
               n = 0
               IF curcarry > 0 THEN
                  curcarry = -1
                  IF redo THEN PUT (fielddat(redo).x - 2, fielddat(redo).y - 2), cb, PSET
                  redo = 0
               END IF
            END IF
            IF redo = n THEN n = 0
         END IF

         var3 = fielddat(posx).x + (fielddat(posx).length - i) * 16
         SELECT CASE fielddat(posx).attr
            CASE 1, 3: LINE (fielddat(posx).x + i * 16, fielddat(posx).y + 14)-(fielddat(posx).x + i * 16 + 13, fielddat(posx).y + 15), 3, B
'Adjust?
            CASE 2, 4: LINE (var3 - 16, fielddat(posx).y + 14)-(var3 - 3, fielddat(posx).y + 15), 3, B
            CASE 9: LINE (fielddat(posx).x + i * 5, fielddat(posx).y + 4)-(fielddat(posx).x + i * 5 + 3, fielddat(posx).y + 4), 3
         END SELECT

         j = 0
      END IF

      IF n AND fields > 1 THEN
         cr = 0
         IF operation = 4 AND dp = 2 THEN cr = -1
         IF redo THEN PUT (fielddat(redo).x - 2, fielddat(redo).y - 2), cb, PSET
         GET (fielddat(n).x - 2, fielddat(n).y - 2)-(fielddat(n).x + fielddat(n).length * 5 + 5, fielddat(n).y + 6), cb
         GET (fielddat(n).x + fielddat(n).length * 5 + 1, fielddat(n).y)-(fielddat(n).x + fielddat(n).length * 5 + 6, fielddat(n).y + 5), cd
         redo = n
         om = 0
         LINE (fielddat(n).x - 2, fielddat(n).y - 2)-(fielddat(n).x + fielddat(n).length * 5, fielddat(n).y + 6), 0, BF
         printfield fielddat(n), i, om, cr, cd()
         IF pref.carryvisible THEN LINE (fielddat(n).x - 2, fielddat(n).y - 2)-(fielddat(n).x + fielddat(n).length * 5, fielddat(n).y + 6), 1, B
         curcarry = n
         n = 0
      END IF

      IF d AND (NOT poll(t, d)) THEN
         LINE (200 - delx, 42)-(200 - delx, 52), 0
         IF delx = 80 THEN ret = 5
         delx = delx + 1
         delsubinc = delsubinc + 1
         IF delsubinc = 16 THEN
            IF timernum < 5 THEN
               IF bv < 3 THEN
                  bsound 800, .1 * (-s)
                  bsound 1000, .1 * (-s)
                  bsound 800, .1 * (-s)
               ELSE
                  bsound 100, .1 * (-s)
                  bsound 1000, .1 * (-s)
               END IF
            END IF
            IF EGA THEN
               prnt 59, 190 - delx, STR$(timernum)
               LINE (201 - delx, 54)-(201 - delx, 57), 5
            END IF
            delsubinc = 0
            timernum = timernum - 1
         END IF
         t = timing(4)
      END IF
   LOOP WHILE ret <> 2 AND ret <> 5

   p1 = 0
   GOSUB cursorgone
   IF redo THEN PUT (fielddat(redo).x - 2, fielddat(redo).y - 2), cb, PSET

   IF ret = 5 AND fields = 1 THEN EXIT SUB

   IF operation < 3 OR operation = 4 THEN
      p1 = 0
      IF LEN(realstring$(fielddat(0).str)) = 0 THEN
         fielddat(0).str = "0"
         printfield fielddat(0), i, m, 0, cd()
      END IF
      IF realstring$(fielddat(0).str) = "-" OR realstring$(fielddat(0).str) = "." THEN
         fielddat(0).str = "0"
         printfield fielddat(0), i, m, 0, cd()
      END IF
      temp = VAL(fielddat(0).str)
      IF temp = number(theans) THEN p1 = -1
      IF NOT p1 THEN
         temp = VAL(revstr$(realstring$(fielddat(0).str), operation))
         IF temp = number(theans) THEN
            fielddat(0).str = revstr$(realstring$(fielddat(0).str), operation)
            printfield fielddat(0), i, m, 0, cd()
            p1 = -1
         END IF
         IF NOT p1 AND (operation = 1 OR operation = 2) THEN
            temp = VAL(rev1str2$(realstring$(fielddat(0).str)))
            IF temp = number(theans) THEN
               fielddat(0).str = rev1str2$(realstring$(fielddat(0).str))
               printfield fielddat(0), i, m, 0, cd()
               p1 = -1
            END IF
         END IF
      END IF
      IF operation = 4 AND fields > 1 AND fielddat(1).attr < 5 THEN
         LINE (20, fielddat(1).y - 2)-(300, 180), 0, BF
      END IF
   END IF
   IF operation = 3 THEN
      IF fields > 2 AND fielddat(2).attr < 3 THEN p2 = 2 ELSE p2 = 0
      temp = VAL(fielddat(p2).str)

      IF LEN(realstring$(fielddat(p2).str)) = 0 THEN
         fielddat(p2).str = "0"
         printfield fielddat(p2), i, m, 0, cd()
      END IF
      IF realstring$(fielddat(p2).str) = "-" OR realstring$(fielddat(0).str) = "." THEN
         fielddat(p2).str = "0"
         printfield fielddat(p2), i, m, 0, cd()
      END IF

      IF temp = number(theans) THEN
         p1 = -1
      ELSE
         temp = VAL(revstr$(realstring$(fielddat(p2).str), operation))
         IF temp = number(theans) THEN
            p1 = -1
            fielddat(p2).str = revstr$(realstring$(fielddat(p2).str), operation)
            printfield fielddat(p2), i, m, 0, cd()
         ELSE
            temp = VAL(rev1str2$(realstring$(fielddat(p2).str)))
            IF temp = number(theans) THEN
               p1 = -1
               fielddat(p2).str = rev1str2$(realstring$(fielddat(p2).str))
               printfield fielddat(p2), i, m, 0, cd()
            ELSE
               temp = VAL(fielddat(theans).str)
               IF theans < 3 AND number(3) = 0 AND temp = 0 THEN
                  p1 = -1
               END IF
            END IF
         END IF
      END IF
      IF p2 = 2 THEN
         fielddat(0).attr = fielddat(2).attr
         fielddat(0).str = fielddat(2).str
         fielddat(0).length = fielddat(2).length
         fielddat(0).x = fielddat(2).x
         LINE (fielddat(0).x - 3, fielddat(0).y - 2)-(fielddat(0).x + fielddat(0).length * 16, fielddat(0).y + 17), 0, BF
         printfield fielddat(0), i, m, 0, cd()
         LINE (fielddat(0).x - 3, fielddat(0).y - 2)-(fielddat(0).x + fielddat(0).length * 16, fielddat(0).y + 17), 2, B
         LINE (20, fielddat(1).y - 1)-(300, 183), 0, BF
      END IF
   END IF
   IF ret <> 5 AND p1 THEN ret = 11 + timernum

   IF ret < 10 AND ret <> 5 AND ret <> 1 THEN
      ' This draws the red X for wrong answers.
      LINE (fielddat(0).x - 3, fielddat(0).y - 2)-(fielddat(0).x + fielddat(0).length * 16, fielddat(0).y + 17), 0, B
      LINE (fielddat(0).x - 5, fielddat(0).y - 2)-(fielddat(0).x + fielddat(0).length * 16 + 2, fielddat(0).y + 17), 2
      LINE (fielddat(0).x - 5, fielddat(0).y + 17)-(fielddat(0).x + fielddat(0).length * 16 + 2, fielddat(0).y - 2), 2
   END IF

   EXIT SUB

cursorgone:
   fielddat(posx).str = B$
   i = LEN(B$)
   var3 = fielddat(posx).x + (fielddat(posx).length - i) * 16
   SELECT CASE fielddat(posx).attr
      CASE 1, 3: LINE (fielddat(posx).x + i * 16, fielddat(posx).y + 14)-(fielddat(posx).x + i * 16 + 14, fielddat(posx).y + 15), 0, B
      'CASE 2, 4: LINE (var3 - 13, fielddat(posx).y + 14)-(var3 - 3, fielddat(posx).y + 15), 0, B
      CASE 2, 4: LINE (var3 - 16, fielddat(posx).y + 14)-(var3 - 3, fielddat(posx).y + 15), 0, B
      CASE 9:
         LINE (fielddat(posx).x + i * 5, fielddat(posx).y + 4)-(fielddat(posx).x + i * 5 + 3, fielddat(posx).y + 4), 0
         IF i = fielddat(posx).length THEN PUT (fielddat(posx).x + fielddat(posx).length * 5 + 1, fielddat(posx).y), cd, PSET
   END SELECT
   IF i = fielddat(posx).length THEN
      SELECT CASE fielddat(posx).attr
         CASE 1: LINE (fielddat(posx).x + i * 16, fielddat(posx).y - 2)-(fielddat(posx).x + i * 16, fielddat(posx).y + 17), 2
            IF operation = 4 AND dp = 2 AND o3 THEN
' Resolve?   
               'LINE (fielddat(posx).x + fielddat(posx).length * 16 + 3, fielddat(posx).y + 14)-(fielddat(posx).x + fielddat(posx).length * 16 + 4, fielddat(posx).y + 15), 3, B
               LINE (fielddat(posx).x + fielddat(posx).length * 16 + 5, fielddat(posy).y + 14)-(fielddat(posx).x + fielddat(posx).length * 16 + 8, fielddat(posx).y + 14), 3
               LINE (fielddat(posx).x + fielddat(posx).length * 16 + 4, fielddat(posy).y + 15)-(fielddat(posx).x + fielddat(posx).length * 16 + 7, fielddat(posx).y + 15), 3
            END IF
         CASE 2: LINE (fielddat(posx).x - 3, fielddat(posx).y - 2)-(fielddat(posx).x - 3, fielddat(posx).y + 17), 2
         CASE 3: LINE (fielddat(posx).x + i * 16, fielddat(posx).y - 2)-(fielddat(posx).x + i * 16, fielddat(posx).y + 17), 1
         CASE 4: LINE (fielddat(posx).x - 3, fielddat(posx).y - 2)-(fielddat(posx).x - 3, fielddat(posx).y + 17), 1
         CASE 9: IF pref.carryvisible THEN LINE (fielddat(posx).x + i * 5, fielddat(posx).y - 1)-(fielddat(posx).x + i * 5, fielddat(posx).y + 6), 1
      END SELECT
   END IF
   RETURN

END SUB

FUNCTION mulc! (n1!, n2!)

   a$ = STR$(n1!)
   n = LEN(a$)
   flag = 0
   i = 1
   WHILE i <= n AND NOT flag
      IF MID$(a$, i, 1) = "." THEN flag = -1
      i = i + 1
   WEND
   d1 = 0
   IF flag THEN d1 = n - i + 1

   a$ = STR$(n2!)
   n = LEN(a$)
   flag = 0
   i = 1
   WHILE i <= n AND NOT flag
      IF MID$(a$, i, 1) = "." THEN flag = -1
      i = i + 1
   WEND
   d2 = 0
   IF flag THEN d2 = n - i + 1

   a$ = STR$(n1!)
   num1# = VAL(a$)
   a$ = STR$(n2!)
   num2# = VAL(a$)
   IF d1 THEN num1# = decrightdbl#(num1#, d1)
   IF d2 THEN num2# = decrightdbl#(num2#, d2)
   num3# = num1# * num2#
   IF d1 + d2 THEN num3# = decleftdbl#(num3#, d1 + d2)
   a$ = STR$(num3#)
   t! = VAL(a$)
   mulc! = t!
   IF LEN(a$) > 8 THEN mulc! = 1111111

END FUNCTION

FUNCTION optionalsub (o2opt, o3opt, compopt, deciopt, csopt, sp, s, defsel)

   DIM trg(9), hl(19)
   trg(0) = 61
   trg(1) = 77
   trg(2) = 87
   trg(3) = 97
   trg(4) = 107
   trg(5) = 123
   trg(6) = 133
   trg(7) = 143
   trg(8) = 158
   trg(9) = 168
   optionalsub = 1

   hl(0) = 16
   hl(1) = 8
   FOR c = 2 TO 19
      hl(c) = -1
   NEXT c
   IF EGA THEN
      hl(0) = 8
      FOR c = 3 TO 19 STEP 2
         hl(c) = 0
      NEXT c
   END IF

   p1 = defsel
   sq = 6

7  IF defsel = -1 THEN
      LINE (20, 55)-(297, 181), 0, BF

      prnt 61, -1, "@ZStart MATHTEST"
      prnt 77, 88, "@ZSolve Horizontal Problems"
      prnt 87, 88, "@ZComplete the Answer"
      prnt 97, 88, "@ZUse Negative Numbers"
      prnt 107, 88, "@ZSolve with Decimals"
      GOSUB opt1assemble
      GOSUB opt2assemble
      GOSUB opt3assemble
      LINE (67, 84)-(80, 84)
      LINE (67, 94)-(80, 94)
      LINE (67, 104)-(80, 104)
      LINE (67, 114)-(80, 114)
      IF NOT o3opt THEN prnt 76, 70, "@x@FB;"
      IF compopt THEN prnt 86, 70, "@x@FB;"
      IF o2opt THEN prnt 96, 70, "@x@FB;"
      IF deciopt THEN prnt 106, 70, "@x@FB;"

      prnt 158, -1, "@ZOops - Go Back"
      prnt 168, -1, "@ZExit Mathtest"
      p1 = 0
   END IF
 
   p2 = 0
   GOSUB barplotopt
   DO
      a$ = INKEY$
      IF a$ = "K" OR a$ = "k" THEN optionalsub = 2: EXIT FUNCTION
      IF a$ = "I" OR a$ = "i" THEN optionalsub = 3: EXIT FUNCTION
      IF a$ = "B" OR a$ = "b" THEN optionalsub = 4: EXIT FUNCTION
      IF RIGHT$(a$, 1) = ";" THEN helpscr sq, s: a$ = ";"
      IF a$ = CHR$(27) THEN optionalsub = 4: EXIT FUNCTION
      IF a$ = CHR$(4) THEN GOSUB barplotopt: optionalsub = 6: EXIT FUNCTION
      IF a$ = CHR$(18) THEN GOSUB barplotopt: optionalsub = 7: EXIT FUNCTION
      IF a$ = CHR$(13) OR a$ = " " THEN
         GOSUB barplotopt
         SELECT CASE p1
            CASE 0: p2 = 1
            CASE 1:
               o3opt = NOT o3opt
               IF NOT o3opt THEN
                  prnt 76, 70, "@x@FB;"
               ELSE
                  LINE (70, 77)-(77, 83), 0, BF
               END IF
            CASE 2:
               compopt = NOT compopt
               IF compopt THEN
                  prnt 86, 70, "@x@FB;"
               ELSE
                  LINE (70, 87)-(77, 93), 0, BF
               END IF
            CASE 3:
               o2opt = NOT o2opt
               IF o2opt THEN
                  prnt 96, 70, "@x@FB;"
               ELSE
                  LINE (70, 97)-(77, 103), 0, BF
               END IF
            CASE 4:
               deciopt = NOT deciopt
               IF deciopt THEN
                  prnt 106, 70, "@x@FB;"
               ELSE
                  LINE (70, 107)-(77, 113), 0, BF
               END IF
            CASE 5:
               d = csopt
               subselect 1, d
               IF d >= 0 THEN
                  csopt = d
               ELSE
                  IF d = -2 THEN optionalsub = 2: EXIT FUNCTION
                  IF d = -3 THEN optionalsub = 3: EXIT FUNCTION
               END IF
               GOSUB opt1assemble
            CASE 6:
               d = sp
               subselect 2, d
               IF d >= 0 THEN
                  sp = d
               ELSE
                  IF d = -2 THEN optionalsub = 2: EXIT FUNCTION
                  IF d = -3 THEN optionalsub = 3: EXIT FUNCTION
               END IF
               GOSUB opt2assemble
            CASE 7:
               IF s THEN d = 1 ELSE d = 2
               subselect 3, d
               IF d >= 0 THEN
                  IF d = 1 THEN s = -1 ELSE s = 0
               ELSE
                  IF d = -2 THEN optionalsub = 2: EXIT FUNCTION
                  IF d = -3 THEN optionalsub = 3: EXIT FUNCTION
               END IF
               GOSUB opt3assemble
            CASE 8:
               optionalsub = 4: EXIT FUNCTION
            CASE 9:
               optionalsub = 5: EXIT FUNCTION
         END SELECT
         GOSUB barplotopt
      END IF
      IF a$ = "8" THEN a$ = " I"
      IF a$ = "2" THEN a$ = " Q"
      IF LEN(a$) = 2 THEN
         a = ASC(RIGHT$(a$, 1))
         IF a > 70 AND a < 74 THEN
            GOSUB barplotopt
            IF p1 > 0 THEN p1 = p1 - 1 ELSE p1 = 9
            GOSUB barplotopt
         END IF
         IF a > 78 AND a < 82 THEN
            GOSUB barplotopt
            IF p1 < 9 THEN p1 = p1 + 1 ELSE p1 = 0
            GOSUB barplotopt
         END IF
      END IF
      IF p2 = 1 THEN
      END IF

   LOOP UNTIL p2 = 1
   EXIT FUNCTION

barplotopt:
   r = trg(p1)
   FOR c = 56 TO 260 STEP 8
      PUT (c, r), hl, XOR
   NEXT c
   RETURN

opt1assemble:
   a$ = "@ZSkill level: "
   SELECT CASE csopt
      CASE 1: a$ = a$ + "@FBBeginning"
      CASE 2: a$ = a$ + "@FBBasic"
      CASE 3: a$ = a$ + "@FBIntermediate"
      CASE 4: a$ = a$ + "@FBComplex"
      CASE 5: a$ = a$ + "@FBAdvanced"
   END SELECT
   LINE (20, 123)-(280, 131), 0, BF
   prnt 123, -1, a$
   RETURN

opt2assemble:
   a$ = "@ZSpeed: "
   SELECT CASE sp
      CASE 1: a$ = a$ + "@FBFastest"
      CASE 2: a$ = a$ + "@FBFast"
      CASE 3: a$ = a$ + "@FBMedium"
      CASE 4: a$ = a$ + "@FBMore Time"
      CASE 5: a$ = a$ + "@FBMost Time"
      CASE 6: a$ = a$ + "@FBNo Time Limit"
   END SELECT
   LINE (20, 133)-(280, 141), 0, BF
   prnt 133, -1, a$
   RETURN

opt3assemble:
   a$ = "@ZSound: "
   IF s = 2 OR s = 0 THEN a$ = a$ + "@FBOff"
   IF s = 1 OR s = -1 THEN a$ = a$ + "@FBOn"
   LINE (20, 143)-(280, 151), 0, BF
   prnt 143, -1, a$
   RETURN

END FUNCTION

FUNCTION parsecmd (c$, m$)
   i = 1
   f = 0
   m = LEN(c$)
   WHILE i <= m
      IF f = 1 THEN
         IF MID$(c$, i, 1) = m$ THEN i = 998
         f = 0
      END IF
      IF MID$(c$, i, 1) = "/" OR MID$(c$, i, 1) = "-" THEN f = 1
      i = i + 1
   WEND
   IF i = 999 THEN parsecmd = -1 ELSE parsecmd = 0
END FUNCTION

FUNCTION parsestr$ (c$, m$)
   a$ = ""
   i = 1
   m = LEN(c$)
   f = 0
   WHILE i <= m
      IF f = 3 AND MID$(c$, i, 1) <> " " AND MID$(c$, i, 1) <> "=" THEN f = 1
      IF f = 1 AND MID$(c$, i, 1) = " " THEN f = 0
      IF f = 1 THEN a$ = a$ + MID$(c$, i, 1)
      IF f = 2 THEN
         IF MID$(c$, i, 1) = m$ THEN f = 3 ELSE f = 0
      END IF
      IF MID$(c$, i, 1) = "/" OR MID$(c$, i, 1) = "-" THEN f = 2
      i = i + 1
   WEND
   parsestr$ = a$

END FUNCTION

SUB printfield (fielddat AS fielddattype, i, m, dp, cd() AS INTEGER)

   B$ = realstring$(fielddat.str)
   'b$ = ""
   'FOR d = 1 TO 10
   '   IF MID$(fielddat.str, d, 1) <> " " THEN b$ = b$ + MID$(fielddat.str, d, 1)
   'NEXT d
   i = LEN(B$)
   var3 = fielddat.x + (fielddat.length - i) * 16
   IF i > m AND i > fielddat.length THEN
      IF fielddat.attr = 1 OR fielddat.attr = 3 THEN
         LINE (fielddat.x + m * 16, fielddat.y)-(fielddat.x + m * 16, fielddat.y + 15), 0
         cl = 2
         IF fielddat.attr = 3 THEN cl = 1
         LINE (fielddat.x - 3, fielddat.y - 2)-(fielddat.x + i * 16, fielddat.y + 17), cl, B
      END IF
      'IF fielddat .attr = 2 THEN
         'LINE (fielddat.x + m * 9, fielddat.y)-(fielddat.x + m * 9, fielddat.y + 15), 0
         'LINE (fielddat.x - 3, fielddat.y - 2)-(fielddat.x + i * 9, fielddat.y + 17), 2, B
      'END IF
   END IF
   'IF (fielddat.attr = 2 OR fielddat.attr = 4) AND i < m THEN LINE (var3 - 18, fielddat.y + 12)-(var3 - 10, fielddat.y + 13), 0, B
   IF (fielddat.attr = 2 OR fielddat.attr = 4) AND i < m THEN LINE (var3 - 33, fielddat.y + 14)-(var3 - 18, fielddat.y + 15), 0, B
   IF i < m AND i >= fielddat.length - 1 THEN
      SELECT CASE fielddat.attr
         CASE 1, 3
            cl = 2
            IF fielddat.attr = 3 THEN cl = 1
            LINE (fielddat.x + m * 16 + 1, fielddat.y + 14)-(fielddat.x + m * 16 + 16, fielddat.y + 15), 0, BF
            LINE (fielddat.x + m * 16, fielddat.y - 2)-(fielddat.x + m * 16, fielddat.y + 17), cl
' Resolve!
            IF dp THEN
               'LINE (fielddat.x + fielddat.length * 16 + 3, fielddat.y + 12)-(fielddat.x + fielddat.length * 16 + 4, fielddat.y + 13), 3, B
               LINE (fielddat.x + fielddat.length * 16 + 5, fielddat.y + 14)-(fielddat.x + fielddat.length * 16 + 8, fielddat.y + 14), 3
               LINE (fielddat.x + fielddat.length * 16 + 4, fielddat.y + 15)-(fielddat.x + fielddat.length * 16 + 7, fielddat.y + 15), 3
            END IF
         CASE 2
            LINE (fielddat.x - 3, fielddat.y - 2)-(fielddat.x - 3, fielddat.y + 17), 2
         CASE 4
            LINE (fielddat.x - 3, fielddat.y - 2)-(fielddat.x - 3, fielddat.y + 17), 1
         CASE 9
            IF i = fielddat.length - 1 THEN
               PUT (fielddat.x + fielddat.length * 5 + 1, fielddat.y), cd, PSET
            ELSE
               LINE (fielddat.x + m * 5 + 1, fielddat.y)-(fielddat.x + m * 5 + 5, fielddat.y + 5), 0, BF
            END IF
            p1 = 0
            IF pref.carryvisible THEN p1 = 1
            LINE (fielddat.x + m * 5, fielddat.y - 1)-(fielddat.x + m * 5, fielddat.y + 6), p1
      END SELECT
   END IF
     
   var1 = 0
   var2 = 0
   IF B$ <> "" THEN
      top$ = "@Z@S0@x"
      low$ = top$

      IF fielddat.attr <> 9 THEN
         top$ = top$ + stradd2$(B$, 0)
         low$ = low$ + stradd2$(B$, 1)
      ELSE
         ' Exceptions for small carrying characters:
         top$ = ""
         FOR j = 1 TO i
            c$ = MID$(B$, j, 1)
            var1 = ASC(c$)
            IF var1 > 47 AND var1 < 58 THEN
               top$ = top$ + c$
            ELSE
               top$ = top$ + ":" ' Little -
            END IF
         NEXT j
      END IF

      SELECT CASE fielddat.attr
         CASE 1, 3
            prnt fielddat.y, fielddat.x, top$
            prnt fielddat.y + 8, fielddat.x, low$
            cl = 2
            IF fielddat.attr = 3 THEN cl = 1
            LINE (fielddat.x - 3, fielddat.y - 2)-(fielddat.x - 3, fielddat.y + 17), cl
         CASE 2, 4
            prnt fielddat.y, var3, top$
            prnt fielddat.y + 8, var3, low$
            cl = 2
            IF fielddat.attr = 4 THEN cl = 1
            LINE (fielddat.x - 3, fielddat.y - 2)-(fielddat.x - 3, fielddat.y + 17), cl
         CASE 9
            p2 = fielddat.x
            top$ = "@Z@x" + top$
'            IF i <> 0 THEN
'               FOR j = 1 TO i
'                  a = ASC(MID$(B$, j, 1))
'                  IF a > 47 AND a < 58 THEN
'                     putsh a + 2, p2, fielddat.y, 0
prnt fielddat.y, p2, top$
LINE (fielddat.x - 2, fielddat.y - 2)-(fielddat.x + fielddat.length * 5, fielddat.y + 6), 1, B
'                  ELSE
'                     LINE (p2, fielddat.y)-(p2 + 4, fielddat.y + 5), 0, BF
'                  END IF
'                  p2 = p2 + 5
'               NEXT j
'            END IF
      END SELECT
   END IF
   IF i < fielddat.length THEN
      SELECT CASE fielddat.attr
         CASE 1, 3: LINE (fielddat.x + i * 16, fielddat.y)-(fielddat.x + fielddat.length * 16 - 1, fielddat.y + 15), 0, BF
         'CASE 2, 4: LINE (var3 - 9, fielddat.y)-(var3 - 1, fielddat.y + 15), 0, BF
         CASE 2, 4: LINE (var3 - 16, fielddat.y)-(var3 - 1, fielddat.y + 15), 0, BF
         CASE 9: LINE (fielddat.x + i * 5, fielddat.y)-(fielddat.x + fielddat.length * 5 - 1, fielddat.y + 5), 0, BF
      END SELECT
   END IF
'   SELECT CASE fielddat.attr
'      CASE 1, 3
'         IF var2 THEN LINE (fielddat.x + (var2 - 1) * 9 + 2, fielddat.y + 12)-(fielddat.x + (var2 - 1) * 9 + 3, fielddat.y + 13), 3, B
'         IF var1 THEN LINE (fielddat.x + (var1 - 1) * 9 + 1, fielddat.y + 5)-(fielddat.x + (var1 - 1) * 9 + 5, fielddat.y + 6), 3, B
'      CASE 2, 4
'         IF var2 THEN LINE (var3 + (var2 - 1) * 9 + 2, fielddat.y + 12)-(var3 + (var2 - 1) * 9 + 3, fielddat.y + 13), 3, B
'         IF var1 THEN LINE (var3 - (var1 - 1) * 9 + 1, fielddat.y + 5)-(var3 - (var1 - 1) * 9 + 5, fielddat.y + 6), 3, B
'      CASE 9
'         IF var2 THEN PSET (fielddat.x + (var2 - 1) * 5 + 1, fielddat.y + 4), 3
'         IF var1 THEN LINE (fielddat.x + (var1 - 1) * 5, fielddat.y + 2)-(fielddat.x + (var1 - 1) * 5 + 3, fielddat.y + 2), 3
'   END SELECT
   m = i

END SUB

FUNCTION proboptsub (holdopt, hold, holdoptnum, sp, s, o3sw, o3opt, defsel, practopt)

   DIM trg(7), hl(19)
   trg(0) = 75
   trg(1) = 85
   trg(6) = 160
   trg(7) = 170
   proboptsub = 1

   hl(0) = 16
   hl(1) = 8
   FOR c = 2 TO 19
      hl(c) = -1
   NEXT c
   IF EGA THEN
      hl(0) = 8
      FOR c = 3 TO 19 STEP 2
         hl(c) = 0
      NEXT c
   END IF
 
   p1 = defsel
   sq = 21

77 'IF defsel = -1 THEN
      LINE (20, 55)-(297, 181), 0, BF

      prnt 60, -1, "@YMATHTEST GAME OPTIONS"
      prnt 75, -1, "@ZStart MATHTEST"
      prnt 85, -1, "@ZPractice Run"

      IF o3sw THEN
         IF hold THEN d = 4 ELSE d = 0
         IF EGA THEN p1 = 9 ELSE p1 = 1
         LINE (29, 100 - d)-(289, 151 + d), p1, B
         IF EGA THEN p1 = 10 ELSE p1 = 1
         LINE (30, 152 + d)-(290, 152 + d), p1
         LINE -(290, 101 - d), p1
         prnt 103 - d, -1, "You can change these options:"
         trg(2) = 118 - d
         prb1p = 118 - d
         GOSUB prb1assemble
         trg(3) = 128 - d
         prb4p = 128 - d
         GOSUB prb4assemble
         trg(4) = 138 - d
         prb3p = 138 - d
         GOSUB prb3assemble
         trg(5) = 0
         IF hold THEN
            IF holdopt THEN
               prnt 144, -1, "(Table set to@FB" + STR$(holdoptnum) + "@FD by /A=" + realstring$(STR$(holdoptnum)) + ")"
            ELSE
               trg(5) = 144
               GOSUB prb2assemble
            END IF
         END IF
      ELSE
         IF EGA THEN p1 = 10 ELSE p1 = 1
         LINE (29, 100)-(289, 100), p1
         prnt 103, -1, "Set the speed for solving problems:"
         prb1p = 113
         GOSUB prb1assemble
         prnt 130, -1, "You can turn the sound on or off:"
         prb3p = 140
         GOSUB prb3assemble
         trg(2) = 113
         trg(3) = 0
         trg(4) = 140
         trg(5) = 0
      END IF
      prnt 160, -1, "@ZOops - Go Back"
      prnt 170, -1, "@ZExit Mathtest"
      defsel = 0
      p1 = practopt
   'END IF

   p2 = 0
   GOSUB barplotprob
   DO
      defsel = p1
      a$ = INKEY$
      IF a$ = "K" OR a$ = "k" THEN proboptsub = 2: EXIT FUNCTION
      IF a$ = "I" OR a$ = "i" THEN proboptsub = 3: EXIT FUNCTION
      IF a$ = "B" OR a$ = "b" THEN proboptsub = 4: EXIT FUNCTION
      IF RIGHT$(a$, 1) = ";" THEN helpscr sq, s: a$ = ";"
      IF a$ = CHR$(27) THEN proboptsub = 4: EXIT FUNCTION
      IF a$ = CHR$(4) THEN GOSUB barplotprob: proboptsub = 6: EXIT FUNCTION
      IF a$ = CHR$(18) THEN GOSUB barplotprob: proboptsub = 7: EXIT FUNCTION
      IF a$ = CHR$(13) OR a$ = " " THEN
         GOSUB barplotprob
         SELECT CASE p1
            CASE 0: p2 = 1: practopt = 0
            CASE 1: p2 = 1: proboptsub = 0: practopt = 1
            CASE 2:
               d = sp
               subselect 2, d
               IF d >= 0 THEN
                  sp = d
               ELSE
                  IF d = -2 THEN proboptsub = 2: EXIT FUNCTION
                  IF d = -3 THEN proboptsub = 3: EXIT FUNCTION
               END IF
               GOSUB prb1assemble
            CASE 3:
               IF o3opt THEN d = 1 ELSE d = 2
               subselect 6, d
               IF d = 1 THEN o3opt = -1
               IF d = 2 THEN o3opt = 0
               IF d = -2 THEN proboptsub = 2: EXIT FUNCTION
               IF d = -3 THEN proboptsub = 3: EXIT FUNCTION
               GOSUB prb4assemble
            CASE 4:
               IF s THEN d = 1 ELSE d = 2
               subselect 3, d
               IF d >= 0 THEN
                  IF d = 1 THEN s = -1 ELSE s = 0
               ELSE
                  IF d = -2 THEN proboptsub = 2: EXIT FUNCTION
                  IF d = -3 THEN proboptsub = 3: EXIT FUNCTION
               END IF
               GOSUB prb3assemble
            CASE 5:
               d = holdoptnum - 1
               subselect 7, d
               IF d >= 0 THEN
                  holdoptnum = d + 1
               ELSE
                  IF d = -2 THEN proboptsub = 2: EXIT FUNCTION
                  IF d = -3 THEN proboptsub = 3: EXIT FUNCTION
               END IF
               GOSUB prb2assemble
            CASE 6:
               proboptsub = 4: EXIT FUNCTION
            CASE 7:
               proboptsub = 5: EXIT FUNCTION
         END SELECT
         GOSUB barplotprob
      END IF
      IF a$ = "8" THEN a$ = " I"
      IF a$ = "2" THEN a$ = " Q"
      IF LEN(a$) = 2 THEN
         a = ASC(RIGHT$(a$, 1))
         IF a > 70 AND a < 74 THEN
            GOSUB barplotprob
            DO
               IF p1 > 0 THEN p1 = p1 - 1 ELSE p1 = 7
            LOOP WHILE trg(p1) = 0
            GOSUB barplotprob
         END IF
         IF a > 78 AND a < 82 THEN
            GOSUB barplotprob
            DO
               IF p1 < 7 THEN p1 = p1 + 1 ELSE p1 = 0
            LOOP WHILE trg(p1) = 0
            GOSUB barplotprob
         END IF
      END IF

   LOOP UNTIL p2 = 1
   EXIT FUNCTION

barplotprob:
   r = trg(p1)
   FOR c = 56 TO 260 STEP 8
      PUT (c, r), hl, XOR
   NEXT c
   RETURN

prb1assemble:
   a$ = "@ZSpeed: "
   SELECT CASE sp
      CASE 1: a$ = a$ + "@FBFastest"
      CASE 2: a$ = a$ + "@FBFast"
      CASE 3: a$ = a$ + "@FBMedium"
      CASE 4: a$ = a$ + "@FBMore Time"
      CASE 5: a$ = a$ + "@FBMost Time"
      CASE 6: a$ = a$ + "@FBNo Time Limit"
   END SELECT
   LINE (40, prb1p)-(280, prb1p + 8), 0, BF
   prnt prb1p, -1, a$
   RETURN

prb2assemble:
   a$ = "@ZMultiplication Table:@FB" + STR$(holdoptnum)
   LINE (40, 144)-(280, 152), 0, BF
   prnt 144, -1, a$
   RETURN

prb3assemble:
   a$ = "@ZSound: "
   IF s = 2 OR s = 0 THEN a$ = a$ + "@FBOff"
   IF s = 1 OR s = -1 THEN a$ = a$ + "@FBOn"
   LINE (40, prb3p)-(280, prb3p + 8), 0, BF
   prnt prb3p, -1, a$
   RETURN

prb4assemble:
   a$ = "@ZProblem Type: "
   IF o3opt THEN
      a$ = a$ + "@FBVertical"
   ELSE
      a$ = a$ + "@FBHorizontal"
   END IF
   LINE (40, prb4p)-(280, prb4p + 8), 0, BF
   prnt prb4p, -1, a$
   RETURN

END FUNCTION

FUNCTION rand (lo, hi) STATIC

   DIM calc AS LONG, seedlong AS LONG

   IF lo = 0 AND hi = 0 THEN
      seed = INT(RND(1) * 1000)
      inc = INT(RND(1) * 1000)
      ctr1 = INT(RND(1) * 2000) - 1000
      ctr2 = INT(RND(1) * 2000) - 1000
      ctr3 = INT(RND(1) * 2000) - 1000
      ctr4 = INT(RND(1) * 2000) - 1000
      nr = INT(RND(1) * 50) + 40
      th = INT(RND(1) * 10)
      thc = th
   ELSE
      seed = seed + inc
      nr = nr - 1
      thc = thc - 1
      IF thc <= 0 THEN
         thc = th
         t = ctr1
         ctr1 = ctr3
         ctr3 = t
         t = ctr2
         ctr2 = ctr4
         ctr4 = t
      END IF
      IF seed > 500 THEN inc = inc + ctr1 ELSE inc = inc + ctr2
      IF inc >= 1000 THEN inc = inc - 1000
      IF inc <= 0 THEN inc = inc + 1000
      IF seed >= 1000 THEN seed = seed - 1000
      IF seed <= 0 THEN seed = seed + 1000
      IF nr <= 0 THEN
         nr = INT(RND(1) * 50) + 40
         th = INT(RND(1) * 10)
         ctr1 = INT(RND(1) * 2000) - 1000
         ctr2 = INT(RND(1) * 2000) - 1000
         ctr3 = INT(RND(1) * 2000) - 1000
         ctr4 = INT(RND(1) * 2000) - 1000
      END IF
   END IF
   seedlong = seed
   rand = (seedlong * (hi - lo) \ 1000) + lo

END FUNCTION

FUNCTION realstring$ (a$)
   B$ = ""
   FOR d = 1 TO 10
      IF MID$(a$, d, 1) <> " " THEN B$ = B$ + MID$(a$, d, 1)
   NEXT d
   realstring$ = B$

END FUNCTION

FUNCTION rev1str2$ (a$)
   d = decwhere(a$)
   B$ = ""
   i = 0
   IF LEFT$(a$, 1) <> "-" AND LEN(a$) > 1 THEN i = 2
   IF LEFT$(a$, 1) = "-" AND LEN(a$) > 2 THEN i = 3: B$ = "-"
   IF i > 0 THEN
      B$ = B$ + MID$(a$, i, 1)
      i = i - 1
      B$ = B$ + MID$(a$, i, 1)
      IF LEN(a$) > i + 1 THEN
         B$ = B$ + RIGHT$(a$, LEN(a$) - i - 1)
      END IF
      rev1str2$ = B$
      IF d <> decwhere(B$) THEN rev1str2$ = a$
   ELSE
      rev1str2$ = a$
   END IF

END FUNCTION

FUNCTION revstr$ (a$, operation)
   'IF operation > 2 THEN d = decwhere(a$)
   B$ = ""
   m = 1
   IF LEFT$(a$, 1) = "-" THEN m = 2: B$ = "-"
   i = LEN(a$)
   WHILE i >= m
      B$ = B$ + MID$(a$, i, 1)
      i = i - 1
   WEND
   revstr$ = B$
   'IF operation > 2 THEN IF decwhere(B$) <> d THEN revstr$ = a$

END FUNCTION

FUNCTION stradd$ (n AS SINGLE, m AS INTEGER)

   ' Specify number in n, and m as follows: 0 for top, 1 for bottom.

   B$ = STR$(n)
   IF LEFT$(B$, 1) = " " THEN B$ = RIGHT$(B$, LEN(B$) - 1)
   IF LEFT$(B$, 1) = "." THEN B$ = "0" + B$
   IF LEFT$(B$, 2) = "-." THEN B$ = "-0" + RIGHT$(B$, LEN(B$) - 1)

   stradd$ = stradd2$(B$, m)

END FUNCTION

FUNCTION stradd2$ (n$, m AS INTEGER)

   ' Specify n$, and m as follows: 0 for top, 1 for bottom.

   e$ = ""
   FOR i = 1 TO LEN(n$)
      r = -1
      a = ASC(MID$(n$, i, 1))
      SELECT CASE a
         CASE 32 ' Space
            e$ = e$ + "  "
         CASE 33 ' Narrow space
            e$ = e$ + " "
         CASE 39 ' ', which is standing in for "minus"
            r = 109
         CASE 41 ' )
            IF m = 0 THEN e$ = e$ + "-" ELSE e$ = e$ + "."
         CASE 42 ' *
            r = 113
         CASE 43 ' +
            r = 105
         CASE 45 ' -, which is "negative"
            IF m = 0 THEN r = 125 ELSE e$ = e$ + "  "
         CASE 46 ' .
            IF m = 0 THEN e$ = e$ + "  " ELSE e$ = e$ + "," + CHR$(127)
         CASE 47 ' /
            r = 117
         CASE 48 ' 0
            r = 101
         CASE 49 TO 58 ' 1 to 9
            r = 65 + (a - 49) * 4
         CASE 61 ' =
            r = 121
      END SELECT

      IF r > -1 THEN
         IF m = 0 THEN
            e$ = e$ + CHR$(r) + CHR$(r + 1)
         ELSE
            e$ = e$ + CHR$(r + 2) + CHR$(r + 3)
         END IF
      END IF
   NEXT i
   stradd2$ = e$

END FUNCTION

SUB strprocess (B$, a$, f)

   'Functions: 1. Add character on right
   '           2. Delete character on right
   '           3. Add character on left
   '           4. Delete character on left
   '           Minuses are special.

   IF f = 1 AND a$ = "-" THEN
      IF B$ <> "" THEN IF LEFT$(B$, 1) <> "-" THEN B$ = a$ + B$
      IF B$ = "" THEN B$ = "-"
   ELSE
      IF f = 1 THEN B$ = B$ + a$
   END IF

   IF f = 2 THEN
      IF a$ = "-" THEN
         IF B$ = "-" THEN
            B$ = ""
         ELSE
            IF B$ <> "" THEN
               IF LEFT$(B$, 1) = "-" AND LEN(B$) > 1 THEN
                  B$ = RIGHT$(B$, LEN(B$) - 1)
               END IF
            END IF
         END IF
      ELSE
         IF LEN(B$) = 1 THEN B$ = ""
         IF LEN(B$) > 1 THEN B$ = LEFT$(B$, LEN(B$) - 1)
      END IF
   END IF

   IF f = 3 THEN
      IF LEN(B$) > 0 THEN
         IF LEFT$(B$, 1) = "-" THEN
            IF B$ <> "-" THEN
               B$ = "-" + a$ + RIGHT$(B$, LEN(B$) - 1)
            ELSE
               B$ = "-" + a$
            END IF
         ELSE
            B$ = a$ + B$
         END IF
      ELSE
         B$ = a$ + B$
      END IF
   END IF
   IF f = 4 THEN
      IF LEN(B$) = 1 THEN B$ = "" ELSE B$ = RIGHT$(B$, LEN(B$) - 1)
   END IF

END SUB

FUNCTION trunc8$ (f$)
   IF LEN(f$) > 12 THEN
      trunc8$ = "..." + RIGHT$(f$, 12)
   ELSE
      trunc8$ = f$
   END IF

END FUNCTION

SUB vertaddsub (fielddat() AS fielddattype, number() AS SINGLE, carrydat(), nr, p1, o2, x, fields, operation)

   SHARED sc() AS INTEGER

   top$ = "@Z@S0@x"
   sc(9) = 0
   sc(10) = 20
   sc(11) = 44
   intwidth = 0
   decwidth = 0
   FOR i = 1 TO 3
      sc(i - 1) = LEN(STR$(number(i)))
      IF NOT o2 THEN sc(i - 1) = sc(i - 1) - 1
      sc(i + 2) = decplaces(number(i))
      sc(i + 5) = sc(i - 1) + (sc(i + 2) <> 0) - sc(i + 2)
      IF MID$(STR$(number(i)), 2, 1) = "." THEN sc(i + 5) = sc(i + 5) + 1
      IF sc(i + 5) > intwidth THEN intwidth = sc(i + 5)
      IF sc(i + 2) > decwidth THEN decwidth = sc(i + 2)
   NEXT i
   IF decwidth THEN decwidth = decwidth + 1
   x = 174 - (intwidth + decwidth) * 8
   sc(12) = intwidth
   sc(13) = decwidth
   FOR i = 1 TO 3
      IF p1 <> i THEN
         IF number(i) >= 0 AND o2 THEN sc(i + 5) = sc(i + 5) - 1
         prnt nr + sc(i + 8), x + (intwidth - sc(i + 5)) * 16, top$ + stradd$(number(i), 0)
         prnt nr + sc(i + 8) + 8, x + (intwidth - sc(i + 5)) * 16, top$ + stradd$(number(i), 1)
'         IF number(i) < 0 THEN LINE (x + (intwidth - sc(i + 5)) * 16 + 1, nr + sc(i + 8) + 5)-(x + (intwidth - sc(i + 5)) * 16 + 5, nr + sc(i + 8) + 6), 3, B
'         IF decplaces(number(i)) THEN LINE (x + intwidth * 9 + 2, nr + sc(i + 8) + 12)-(x + intwidth * 9 + 3, nr + sc(i + 8) + 13), 3, B
      END IF
   NEXT i
   IF operation = 1 THEN a$ = "+" ELSE a$ = "'"
   prnt nr + 20, x - 22, top$ + stradd2$(a$, 0)
   prnt nr + 28, x - 22, top$ + stradd2$(a$, 1)
   'LINE (x - 14, nr + 26)-(x - 7, nr + 27), 3, B
   'IF operation = 1 THEN LINE (x - 11, nr + 21)-(x - 10, nr + 28), 3, B
   LINE (x - 23, nr + 39)-(x + (intwidth + decwidth) * 16, nr + 40), 3, B
   fields = 1
   fielddat(0).length = decwidth + sc(p1 + 5)
   fielddat(0).attr = 2
   fielddat(0).str = ""
   fielddat(0).x = x + (intwidth - sc(p1 + 5)) * 16
   fielddat(0).y = nr + sc(p1 + 8)

   IF p1 = 3 AND o2 = 0 THEN
      IF operation = 1 THEN
         v1 = 1
         v2 = 1
         IF sc(3) > sc(4) THEN
            v1 = v1 + sc(3) - sc(4)
            'IF sc(3) <> 0 THEN v1 = v1 + 1: v2 = v2 + 1
            IF sc(4) = 0 AND sc(3) <> 0 THEN v1 = v1 + 1
         ELSE
            v2 = v2 + sc(4) - sc(3)
            'IF sc(4) <> 0 THEN v2 = v2 + 1: v2 = v2 + 1
            IF sc(3) = 0 AND sc(4) <> 0 THEN v2 = v2 + 1
         END IF
         digit = v1
         IF v2 > v1 THEN digit = v2
         l1 = LEN(STR$(number(1))) + 1
         l2 = LEN(STR$(number(2))) + 1
'Automatic carry for beginners?
         c = 0
         i = 1
         j = 1
         WHILE v1 <= l1 - 2 AND v2 <= l2 - 2
            IF MID$(STR$(number(1)), l1 - v1, 1) <> "." THEN
               IF j = 0 THEN
                  carrydat(i, 0) = 0
                  carrydat(i, 1) = digit
                  fielddat(i).length = 1
                  fielddat(i).attr = 9
                  fielddat(i).str = ""
                  fielddat(i).x = x + (intwidth + decwidth - digit) * 16 + 4
                  fielddat(i).y = nr - 9
                  i = i + 1
               END IF
               c = (VAL(MID$(STR$(number(1)), l1 - v1, 1)) + VAL(MID$(STR$(number(2)), l2 - v2, 1))) + FIX(c / 10)
            END IF
            IF j THEN j = j - 1
            v1 = v1 + 1
            v2 = v2 + 1
            digit = digit + 1
         WEND
         IF c >= 10 AND (sc(6) <> sc(7) OR (sc(6) = 1 AND sc(7) = 1 AND sc(5) > 0)) THEN
            sw = 1
            IF v1 > l1 - 2 THEN v1 = v2: l1 = l2: sw = 2
            WHILE v1 <= l1 - 1 AND c >= 10
               IF MID$(STR$(number(sw)), l1 - v1, 1) <> "." AND j = 0 THEN
                  carrydat(i, 0) = 0
                  carrydat(i, 1) = digit
                  fielddat(i).length = 1
                  fielddat(i).attr = 9
                  fielddat(i).str = ""
                  fielddat(i).x = x + (intwidth + decwidth - digit) * 16 + 4
                  fielddat(i).y = nr - 9
                  i = i + 1
                  c = VAL(MID$(STR$(number(sw)), l1 - v1, 1)) + FIX(c / 10)
               END IF
               IF j THEN j = j - 1
               v1 = v1 + 1
               digit = digit + 1
            WEND
         END IF
      ELSE
'Should this be number(2) or decwidth+intwidth, instead? ***************
         IF NOT (intwidth = 1 AND decwidth = 0) THEN
         l1 = decwidth + sc(8) + 1
         digit = 1
         i = 1
         WHILE digit <= decwidth + intwidth'sc(8)
            a = -1
            IF digit = decwidth AND decwidth > 0 THEN a = 0
            IF a THEN
               carrydat(i, 0) = 0
               carrydat(i, 1) = digit
               fielddat(i).length = 2
               fielddat(i).attr = 9
               fielddat(i).str = ""
               fielddat(i).x = x + (intwidth + decwidth - digit) * 16
               fielddat(i).y = nr - 9
               i = i + 1
            END IF
            digit = digit + 1
         WEND
         'IF decwidth + sc(6) > decwidth + sc(7) THEN
         '   carrydat(i, 0) = 0
         '   carrydat(i, 1) = digit
         '   fielddat(i).length = 2
         '   fielddat(i).attr = 9
         '   fielddat(i).str = ""
         '   fielddat(i).x = x + (intwidth + decwidth - digit) * 9
         '   fielddat(i).y = nr - 8
         '   i = i + 1
         'END IF
         END IF
      END IF
      fields = i
   END IF

END SUB

SUB vertdiv (fielddat() AS fielddattype, number() AS SINGLE, carrydat(), nr, p1, o2, x, fields)

   SHARED sc() AS INTEGER
  
   top$ = "@Z@S0@x"
   sc(0) = 0
   sc(1) = 0
   sc(2) = 23
   sc(3) = 41
   sc(4) = 65
   sc(5) = 85
   'sc(3) = 39
   'sc(4) = 61
   'sc(5) = 78
   deci = 0
   FOR i = 1 TO 3
      sc(5 + i) = LEN(STR$(number(i)))
      IF LEFT$(STR$(number(i)), 1) <> "-" THEN
         sc(5 + i) = sc(5 + i) - 1
         'IF i = p1 AND number(p1) < 0 THEN sc(5 + i) = sc(5 + i) + 1
         IF i = p1 AND o2 THEN sc(5 + i) = sc(5 + i) + 1
      END IF
      IF MID$(STR$(number(i)), 2, 1) = "." THEN sc(5 + i) = sc(5 + i) + 1
   NEXT i
   rjust = (sc(6) + 1 + sc(7)) * 16
   x = 160 - rjust \ 2
   rjust = rjust + x
   sc(9) = rjust - sc(6) * 16 + 2
   sc(10) = nr + sc(2)
   sc(11) = x
   sc(12) = nr + sc(2)
   sc(13) = rjust - sc(8) * 16 + 2
   sc(14) = nr
   FOR i = 1 TO 3
      IF p1 <> i THEN
         prnt sc(8 + i * 2), sc(7 + i * 2), top$ + stradd$(number(i), 0)
         prnt sc(8 + i * 2) + 8, sc(7 + i * 2), top$ + stradd$(number(i), 1)
         'IF number(i) < 0 THEN LINE (sc(7 + i * 2) + 1, sc(8 + i * 2) + 5)-(sc(7 + i * 2) + 5, sc(8 + i * 2) + 6), 3, B
         IF decplaces(number(i)) THEN
            'LINE (sc(7 + i * 2) + (sc(5 + i) - decplaces(number(i))) * 9 - 7, sc(8 + i * 2) + 12)-(sc(7 + i * 2) + (sc(5 + i) - decplaces(number(i))) * 9 - 6, sc(8 + i * 2) + 13), 3, B
            deci = -1
         END IF
      END IF
   NEXT i
   LINE (x + sc(7) * 16 + 5, nr + 21)-(x + sc(7) * 16 + 8, nr + 22), 3, B
   prnt nr + 23, x + sc(7) * 16 + 4, top$ + stradd2$(")", 0)
   prnt nr + 31, x + sc(7) * 16 + 4, top$ + stradd2$(")", 1)
   LINE (x + sc(7) * 16 + 4, nr + 19)-(rjust + 2, nr + 20), 3, B
   'LINE (x + sc(7) * 9 + 3, nr + 19)-(x + sc(7) * 9 + 4, nr + 37), 3, B
   'LINE (x + sc(7) * 9 + 3, nr + 19)-(rjust + 2, nr + 20), 3, B
   'IF o2 OR deci OR p1 <> 3 OR number(3) < 12 AND number(2) < 12 THEN
   fields = 1
   fielddat(0).length = sc(5 + p1)
   fielddat(0).attr = 1
   fielddat(0).str = ""
   fielddat(0).x = sc(7 + p1 * 2)
   fielddat(0).y = sc(8 + p1 * 2)
   IF NOT o2 AND NOT deci AND p1 = 3 AND (number(3) > 11 OR number(2) > 11) THEN
      IF number(3) < 10 THEN
         fielddat(1).length = sc(6)
         fielddat(1).attr = 4
         fielddat(1).str = ""
         fielddat(1).x = sc(9)
         fielddat(1).y = nr + sc(3)
         d = 2
         i = sc(7) - 1
         WHILE i > 0
            carrydat(d, 0) = 1
            carrydat(d, 1) = d
            fielddat(d).length = 1
            fielddat(d).attr = 9
            fielddat(d).str = ""
            fielddat(d).x = sc(11) + (i - 1) * 16 + 4
            fielddat(d).y = nr + sc(2) - 9
            d = d + 1
            i = i - 1
         WEND
         fields = d
      ELSE
         fielddat(1).length = sc(6) - 1
         fielddat(1).attr = 4
         fielddat(1).str = ""
         fielddat(1).x = sc(9)
IF LEN(STR$(number(2))) = 2 THEN
   fielddat(1).attr = 3
   IF VAL(MID$(STR$(number(3)), 2, 1)) * VAL(STR$(number(2))) < 10 THEN
      fielddat(1).attr = 4
      'fielddat(1).length = 1
      'fielddat(1).x = fielddat(1).x + 9
   END IF
END IF
         fielddat(1).y = nr + sc(3)
         'LINE (sc(9) - 15, nr + sc(3) + 18)-(sc(9) + (sc(6) - 1) * 9, nr + sc(3) + 19), 3, B
         LINE (sc(9) - 17, nr + sc(3) + 19)-(sc(9) + (sc(6) - 1) * 16, nr + sc(3) + 20), 3, B
         'LINE (sc(9) - 14, nr + sc(3) + 7)-(sc(9) - 7, nr + sc(3) + 8), 3, B
         prnt nr + sc(3) + 2, sc(9) - 20, top$ + stradd2$("-", 0)
         prnt nr + sc(3) + 10, sc(9) - 20, top$ + stradd2$("-", 1)
         x = VAL(LEFT$(STR$(number(1)), LEN(STR$(number(1))) - 1))
         x = x - VAL(LEFT$(STR$(number(3)), 2)) * number(2)
         x1 = sc(9) + sc(6) * 16 - LEN(STR$(x)) * 16
         fielddat(2).length = LEN(STR$(x))
         fielddat(2).attr = 4
         fielddat(2).str = ""
         fielddat(2).x = x1
         fielddat(2).y = nr + sc(4)
         'fielddat(3).length = LEN(STR$(x))
         'fielddat(3).attr = 3'4
         'fielddat(3).str = ""
         'fielddat(3).x = x1
         'fielddat(3).y = nr + sc(5)
         d = 3
         i = sc(7) - 1
         WHILE i > 0
            carrydat(d, 0) = 1
            carrydat(d, 1) = d - 2
            fielddat(d).length = 1
            fielddat(d).attr = 9
            fielddat(d).str = ""
            fielddat(d).x = sc(11) + (i - 1) * 16
            fielddat(d).y = nr + sc(2) - 9
            d = d + 1
            i = i - 1
         WEND
         i = sc(7) - 1'fielddat(2).length - 1
         x2 = d - 2
         WHILE i > 0
            carrydat(d, 0) = 3
            carrydat(d, 1) = d - x2
            fielddat(d).length = 1
            fielddat(d).attr = 9
            fielddat(d).str = ""
            fielddat(d).x = sc(11) + (i - 1) * 16
            fielddat(d).y = nr + sc(2) - 9
            d = d + 1
            i = i - 1
         WEND
         i = LEN(STR$(x)) - 1
         x2 = d - 2
         WHILE i > 0
            carrydat(d, 0) = 2
            carrydat(d, 1) = d - x2
            fielddat(d).length = 2
            fielddat(d).attr = 9
            fielddat(d).str = ""
            fielddat(d).x = rjust - (LEN(STR$(x)) - i + 1) * 16 + 4
            fielddat(d).y = nr + sc(2) - 9
            d = d + 1
            i = i - 1
         WEND
         fields = d
      END IF
   END IF

END SUB

SUB vertmult (fielddat() AS fielddattype, number() AS SINGLE, carrydat(), nr, p1, o2, x, fields)

   SHARED sc() AS INTEGER
   DIM subnum(2) AS SINGLE
  
   top$ = "@Z@S0@x"
   sc(1) = 0
   sc(2) = 20
   sc(3) = 44
   maxwidth = 0
   deci = 0

   subnum(1) = -1
   subnum(2) = -1
   IF NOT deci AND NOT o2 AND p1 = 3 THEN
      d = 0
      c$ = STR$(number(2))
      FOR i = 1 TO LEN(c$)
         IF MID$(c$, i, 1) >= "0" AND MID$(c$, i, 1) <= "9" THEN
            d = d + 1
            IF d < 3 THEN subnum(d) = VAL(MID$(c$, i, 1)) * number(1)
         END IF
      NEXT i
   END IF
   IF subnum(2) <> -1 THEN nr = nr - 4

   FOR i = 1 TO 3
      sc(3 + i) = LEN(STR$(number(i)))
      IF LEFT$(STR$(number(i)), 1) <> "-" THEN
         sc(3 + i) = sc(3 + i) - 1
         IF i = p1 AND o2 THEN sc(3 + i) = sc(3 + i) + 1
      END IF
      IF MID$(STR$(number(i)), 2, 1) = "." THEN sc(3 + i) = sc(3 + i) + 1
      IF sc(3 + i) > maxwidth THEN maxwidth = sc(3 + i)
   NEXT i
   'maxwidth = maxwidth + 1
   'IF o2 THEN maxwidth = maxwidth + 1
   'x = 168 - maxwidth * 8
   x = 174 - maxwidth * 8
   rjust = x + maxwidth * 16
   FOR i = 1 TO 3
      IF p1 <> i THEN
         prnt nr + sc(i), rjust - sc(3 + i) * 16, top$ + stradd$(number(i), 0)
         prnt nr + sc(i) + 8, rjust - sc(3 + i) * 16, top$ + stradd$(number(i), 1)
         'IF number(i) < 0 THEN LINE (rjust - sc(3 + i) * 16 + 1, nr + sc(i) + 5)-(rjust - sc(3 + i) * 9 + 5, nr + sc(i) + 6), 3, B
         IF decplaces(number(i)) THEN
         '   LINE (rjust - decplaces(number(i)) * 9 - 7, nr + sc(i) + 12)-(rjust - decplaces(number(i)) * 9 - 6, nr + sc(i) + 13), 3, B
            deci = -1
         END IF
      END IF
   NEXT i
   IF decplaces(number(p1)) THEN deci = -1
   LINE (x - 23, nr + 39)-(rjust, nr + 40), 3, B
   'LINE (x - 15, nr + 35)-(rjust, nr + 36), 3, B
   prnt nr + 21, x - 22, top$ + stradd2$("*", 0)
   prnt nr + 29, x - 22, top$ + stradd2$("*", 1)
   'IF NOT o2 THEN sc(3 + p1) = sc(3 + p1) - 1
   'IF MID$(STR$(number(p1)), 2, 1) = "." THEN sc(3 + p1) = sc(3 + p1) + 1
   fields = 1

   d = 2
   IF (ABS(number(1)) + decplaces(number(1)) * 10) < 12 AND (ABS(number(2)) + decplaces(number(2)) * 10) < 12 THEN deci = -1: d = 1
   IF p1 <> 3 THEN d = 1
   IF sc(6) = 1 THEN deci = -1
   IF subnum(2) = -1 THEN
      fielddat(0).length = sc(3 + p1)
      fielddat(0).attr = d
      fielddat(0).str = ""
      fielddat(0).x = rjust - sc(3 + p1) * 16
      fielddat(0).y = nr + sc(p1)
   ELSE
      fielddat(0).length = LEN(STR$(subnum(2))) - 1
      fielddat(0).attr = 4
      fielddat(0).str = ""
      fielddat(0).x = rjust - (LEN(STR$(subnum(2))) - 1) * 16
      fielddat(0).y = nr + sc(3)

      fielddat(1).length = LEN(STR$(subnum(1))) - 1
      fielddat(1).attr = 4
      fielddat(1).str = ""
      fielddat(1).x = rjust - 16 - (LEN(STR$(subnum(1))) - 1) * 16
      fielddat(1).y = nr + sc(3) + 19
      prnt nr + sc(3) + 19, x - 22, top$ + stradd2$("+", 0)
      prnt nr + sc(3) + 27, x - 22, top$ + stradd2$("+", 1)
      LINE (x - 23, nr + sc(3) + 38)-(rjust, nr + sc(3) + 39), 3, B

      'LINE (x - 14, nr + sc(3) + 24)-(x - 7, nr + sc(3) + 25), 3, B
      'LINE (x - 11, nr + sc(3) + 21)-(x - 10, nr + sc(3) + 28), 3, B
      'LINE (x - 15, nr + sc(3) + 35)-(rjust, nr + sc(3) + 36), 3, B

      fielddat(2).length = sc(3 + p1)
      fielddat(2).attr = 2
      fielddat(2).str = ""
      fielddat(2).x = rjust - sc(3 + p1) * 16
      'fielddat(2).y = nr + sc(3) + 39
      fielddat(2).y = nr + sc(3) + 43
   END IF

   IF NOT deci AND NOT o2 AND p1 = 3 THEN
      IF subnum(2) = -1 THEN d = 1 ELSE d = 3
      FOR i = 2 TO sc(4)
         carrydat(d, 0) = 0
         carrydat(d, 1) = i
         fielddat(d).length = 1
         fielddat(d).attr = 9
         fielddat(d).str = ""
         fielddat(d).x = rjust - i * 16 + 4
         fielddat(d).y = nr - 9
         d = d + 1
      NEXT i
      IF subnum(2) <> -1 THEN
         FOR i = 2 TO sc(4)
            carrydat(d, 0) = 1
            carrydat(d, 1) = i
            fielddat(d).length = 1
            fielddat(d).attr = 9
            fielddat(d).str = ""
            fielddat(d).x = rjust - i * 16 + 4
            fielddat(d).y = nr - 9
            d = d + 1
         NEXT i
         i = 3
         WHILE i <= fielddat(0).length + 1 AND i <= fielddat(1).length + 1
            carrydat(d, 0) = 2
            carrydat(d, 1) = i
            fielddat(d).length = 1
            fielddat(d).attr = 9
            fielddat(d).str = ""
            fielddat(d).x = rjust - i * 16 + 4
            fielddat(d).y = nr + sc(3) - 8
            i = i + 1
            d = d + 1
         WEND
      END IF
      fields = d
' Check to see that fields doesn't exceed allowable space!
   END IF

END SUB

