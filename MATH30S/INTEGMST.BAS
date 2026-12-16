DEFINT A-Z

DECLARE SUB blockmove CDECL (BYVAL segval%, BYVAL offval%, BYVAL segval2%, BYVAL offval2%, BYVAL num%)
DECLARE SUB quickload (file$, potr%, offs AS LONG, ff AS LONG, bytes AS LONG)
DECLARE SUB integrity ()
DECLARE SUB integocheck CDECL ALIAS "_integocheck" (BYVAL segval%, BYVAL offval%, BYVAL length, BYVAL segval2%, BYVAL offval2%)
DECLARE SUB integoasci CDECL ALIAS "_integoasci" (BYVAL segval%, BYVAL offval%, BYVAL length, BYVAL segval2%, BYVAL offval2%)

SCREEN 8
PRINT "Integrity creator."
INPUT "Press any key. ", a$


integrity

SUB integrity

   DIM scrbuf(8000)
   DIM filesize AS LONG, curptr AS LONG, endptr AS LONG, sums(7) AS INTEGER
   DIM keys(4) AS INTEGER, testvar AS LONG, w1 AS INTEGER, w2 AS INTEGER

   ok = -1
   serious = 0
   aufail = 0

   FOR i = 1 TO 5
      FOR j = 0 TO 7
         sums(j) = 0
      NEXT j
      sums(7) = 1
      LINE (100, 110)-(220, 120), 3, B
      LINE (101, 121)-(221, 121), 8
      LINE -(221, 111), 8
    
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
      LOCATE 1, 1
      PRINT "File: " + f$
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
        
IF i = 44 THEN
         FOR j = 0 TO 7799
      testvar = 0
      DEF SEG = VARSEG(scrbuf(j))
      w1 = PEEK(VARPTR(scrbuf(j)))
      w2 = PEEK(VARPTR(scrbuf(j)) + 1)
      DEF SEG = VARSEG(testvar)
      POKE VARPTR(testvar), w1
      POKE VARPTR(testvar) + 1, w2
           
            PRINT CHR$(testvar AND &HFF);
            PRINT CHR$((testvar AND &HFF00) / 256);
         NEXT j
         WHILE INKEY$ = "": WEND
END IF

         IF i > 3 THEN
            integoasci VARPTR(scrbuf(0)), VARSEG(scrbuf(0)), endptr - curptr, VARPTR(sums(0)), VARSEG(sums(0))
         ELSE
            integocheck VARPTR(scrbuf(0)), VARSEG(scrbuf(0)), endptr - curptr, VARPTR(sums(0)), VARSEG(sums(0))
         END IF
         curptr = curptr + 15600
         IF INKEY$ = CHR$(27) THEN
            EXIT SUB
         END IF
      LOOP WHILE endptr < filesize

      FOR j = 0 TO 4
         IF keys(j) <> sums(j) THEN aufail = -1
      NEXT j

      OPEN "MATHTEST.DAT" FOR BINARY AS #1
         SEEK #1, 9868 + (i - 1) * 10
         GET #1, , keys(0)
         GET #1, , keys(1)
         GET #1, , keys(2)
         GET #1, , keys(3)
         GET #1, , keys(4)
         SEEK #1, 9868 + (i - 1) * 10
         PUT #1, , sums(0)
         PUT #1, , sums(1)
         PUT #1, , sums(2)
         PUT #1, , sums(3)
         PUT #1, , sums(4)
      CLOSE #1

   NEXT i

 
END SUB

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

