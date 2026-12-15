'**************************************
'**                                  **
'**         M A T H T E S T          **
'**                                  **
'**      Freeware Version 3.60       **
'**                                  **
'**        By Kenneth Perrine        **
'**                                  **
'** Copyr. (C) Kenneth Perrine, 2000 **
'**                                  **
'**************************************

	DECLARE SUB helpscr (sq%, s%)
	DECLARE SUB speedkeys (s%, os%)
	DECLARE SUB subselect (num%, var%)
	DECLARE SUB screenplot (scr%)
	DECLARE SUB waitnote ()
	DECLARE SUB errordlg (num%)
	DECLARE SUB cmdlinehelp ()
	DECLARE SUB screenoff (s%)
	DECLARE SUB commonstrings (num%, ypos%)
	DECLARE SUB gameone (s%, drill%, ec%, x%, y%, sc%, ms%, p1%, ft%)
	DECLARE SUB gamethree (sc%, ms%, ret%, s%, drill%)
	DECLARE SUB strprocess (B$, a$, f%)
	DECLARE SUB putsh (n%, x%, y%, t%)
	DECLARE SUB quickload (file$, potr%, offs AS LONG, ff AS LONG, bytes AS LONG)
	DECLARE SUB prnt (r1%, c%, s$)
	DECLARE SUB putdialog (x1%, y1%, x2%, y2%, t$)
	DECLARE SUB blockmove CDECL (BYVAL segval%, BYVAL offval%, BYVAL segval2%, BYVAL offval2%, BYVAL num%)
	DECLARE SUB bplay (a$)
	DECLARE SUB bsound CDECL ALIAS "_bsound" (BYVAL pitch!, BYVAL duration!)
	DECLARE SUB mplay CDECL ALIAS "_bplay" (BYVAL a%, BYVAL B%)
	DECLARE SUB cgatoega CDECL (BYVAL segval%, BYVAL offval%, BYVAL segval2%, BYVAL offval2%, BYVAL cl0%, BYVAL cl1%, BYVAL cl2%, BYVAL cl3%)
	DECLARE SUB clearnote CDECL
	DECLARE SUB screenflash (s%, ss%, x%, y%)
	DECLARE SUB keyentry (fielddat() AS ANY, fields%, number() AS SINGLE, carrydat() AS INTEGER, operation%, o2%, o3%, p1%, mt%, p2%, cs%, ga%, gameadjust%, s%, m%, ret%, posx%, deci%)
	DECLARE SUB horizontal (fielddat AS ANY, number() AS SINGLE, nr%, o2%, p1%, operation%)
	DECLARE SUB vertaddsub (fielddat() AS ANY, number() AS SINGLE, carrydat() AS INTEGER, nr%, p1%, o2%, x%, fields%, operation%)
	DECLARE SUB vertdiv (fielddat() AS ANY, number() AS SINGLE, carrydat%(), nr%, p1%, o2%, x%, fields%)
	DECLARE SUB vertmult (fielddat() AS ANY, number() AS SINGLE, carrydat%(), nr%, p1%, o2%, x%, fields%)
	DECLARE SUB drillsound (s%)
	DECLARE FUNCTION proboptsub% (holdopt%, hold%, holdoptnum%, sp%, s%, o3sw%, o3opt%, defsel%, practopt%)
	DECLARE FUNCTION optionalsub% (o2opt%, o3opt%, compopt%, deciopt%, csopt%, sp%, s%, defsel%)
	DECLARE FUNCTION rand% (lo%, hi%)
	DECLARE FUNCTION trunc8$ (f$)
	DECLARE FUNCTION parsestr$ (s$, n$)
	DECLARE FUNCTION parsecmd% (c$, m$)
	DECLARE FUNCTION stradd$ (n AS SINGLE, m AS INTEGER)
	DECLARE FUNCTION stradd2$ (n$, m AS INTEGER)
	DECLARE FUNCTION poll% (tm%, wt%)
	DECLARE FUNCTION showgoal% (os%, s%, ga%, gameadjust%, gl%, drill%, sc%, drillmax%, maxscore%, ms%, drillmaxopt%, practice%, pmisstot%, prevtot%)
	DECLARE FUNCTION checknote% CDECL
	DECLARE FUNCTION timing% CDECL (BYVAL x%)
	DECLARE FUNCTION addc! (n1!, n2!)
	DECLARE FUNCTION mulc! (n1!, n2!)
	DECLARE FUNCTION decleft! (n1!, rep%)
	DECLARE FUNCTION decplaces% (num AS SINGLE)
	DECLARE FUNCTION decrightdbl# (n#, rep%)
	DECLARE FUNCTION decleftdbl# (n#, rep%)
	DECLARE FUNCTION decright! (n!, rep%)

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
	COMMON SHARED EGA AS INTEGER, pref AS preftype

	DIM fielddat(15) AS fielddattype, carrydat(15, 1)
	DIM number(1 TO 3) AS SINGLE, truenum AS SINGLE, n3 AS SINGLE
	DIM revlog(9, 5) AS SINGLE

	CONST cfgfilehead$ = "Mathtest 3.60 Configuration File"
	CONST cfgaltfilehead$ = "Mathtest 3.00 Configuration File"
	CONST cfgaltfilehead2$ = "Mathtest 3.50 Configuration File"
	CONST datfilehead$ = "Mathtest 3.60 Data File"

80 ON ERROR GOTO preoops
	IF parsecmd(COMMAND$, "?") OR parsecmd(COMMAND$, "H") THEN
		cmdlinehelp
		END
	END IF
	i = timing(1)
	clearnote
	RANDOMIZE TIMER
  
	pref.carryvisible = 1

	IF parsecmd(COMMAND$, "C") THEN GOTO scrcorrect
	ON ERROR GOTO scrcorrecterr
	SCREEN 7, 0, 1, 1
	SCREEN 7, 0, 0, 0
	EGA = 1
	ON ERROR GOTO preoops
	GOTO afterscrtest
scrcorrecterr:
	RESUME scrcorrect
scrcorrect:
	ON ERROR GOTO preoops
	SCREEN 1, 0, 0, 0
	EGA = 0

afterscrtest:
	SCREEN 0
	WIDTH 80
	CLS
	LOCATE , , 0
	i = 8001
	o2 = 9
	o3 = 32
	ga = 30
	IF EGA THEN
		i = 16002
		o2 = 19
		o3 = 64
		ga = 60
	END IF

	DIM sc(i), hl(o2), s2(o3), trg(ga), mo(6), mi$(6)
variables:
	t! = 0
	tc! = 0
	a$ = ""
variabinit:
	bplay "mb"
	s = -1: sl = 32767: sp = 2: ga = 0: mt = 0
finalsetup:
81 DATA 0,10,12,15,4,2,6,7,8,9,1,11,3,4,14,15
	IF EGA THEN
		SCREEN 7
		RESTORE finalsetup
		FOR i = 0 TO 15
			READ sc(i)
		NEXT i
		PALETTE USING sc(0)
	ELSE
		SCREEN 1
		COLOR 0, 0, 0
	END IF
bocctitl:
2  LINE (0, 0)-(7, 7), 3, BF
	GET (0, 0)-(7, 7), hl

	f$ = "MATHTEST.DAT"
  
	OPEN f$ FOR INPUT AS #1
	CLOSE #1

	OPEN f$ FOR BINARY AS #1 LEN = 1
	a$ = ""
	B$ = " "
	FOR i = 1 TO 23
		GET #1, , B$
		a$ = a$ + B$
	NEXT i
	IF a$ <> datfilehead$ THEN ERROR 254
	CLOSE #1
	
	putsh -1, 0, 0, 0

	prnt -255, 1, f$

	i = rand(0, 0)
	LINE (0, 0)-(7, 7), 0, BF

3  ON ERROR GOTO oops
	eo = 0

	p1 = 0
	IF parsecmd(COMMAND$, "I") OR parsecmd(COMMAND$, "J") THEN
		GOSUB integtest
		p1 = 2
	END IF

	holdopt = 0
	IF parsecmd(COMMAND$, "A") THEN
		B$ = parsestr$(COMMAND$, "A")
		j = VAL(B$)
		IF j > 100 OR j < 0 THEN
			errordlg 1
		ELSE
			holdoptval = j
			holdopt = -1
		END IF
	END IF

	drillopt = 0
	IF parsecmd(COMMAND$, "D") THEN
		B$ = parsestr$(COMMAND$, "D")
		j = VAL(B$)
		IF B$ = "D" OR B$ = "d" THEN j = 998
		IF B$ = "0" THEN j = 999
		IF j = 999 OR j = 998 OR j = 1 OR j = 2 OR j = 5 OR j = 10 OR j = 20 OR j = 30 OR j = 60 THEN
			drillmaxopt = j
			drillopt = -1
			IF j = 999 THEN drillopt = 0: drillmaxopt = 0
			IF j = 998 THEN drillopt = 2: drillmaxopt = 1
		ELSE
			errordlg 2
		END IF
	END IF

	' New 3.60 feature: review option
	reviewopt = 1
	IF parsecmd(COMMAND$, "E") THEN
		B$ = parsestr$(COMMAND$, "E")
		j = VAL(B$)
		IF j >= 1 AND j <= 3 THEN reviewopt = j ELSE errordlg 5
	END IF

	gameadjust = 0
	IF parsecmd(COMMAND$, "G") THEN
		B$ = parsestr$(COMMAND$, "G")
		j = VAL(B$)
		IF j < 1 OR j > 3 THEN errordlg 4 ELSE gameadjust = j - 1
	END IF

	cfgfile$ = parsestr$(COMMAND$, "F")
	IF cfgfile$ = "" THEN
		cfgfile$ = "MATHTEST.CFG"
		IF p1 <> 2 THEN p1 = 3 ELSE p1 = 0
	END IF
	j = 0
trytofindcfg:
43 IF parsecmd(COMMAND$, "R") THEN GOTO cfgfileerrd
	ON ERROR GOTO cfgfileerr
	f$ = cfgfile$
	OPEN cfgfile$ FOR INPUT AS #1
	CLOSE #1
  
	ON ERROR GOTO oops
	OPEN cfgfile$ FOR BINARY AS #1 LEN = 1
	a$ = ""
	FOR i = 1 TO 32
		B$ = " "
		GET #1, , B$
		a$ = a$ + B$
	NEXT i
	j = 0
	IF a$ = altcfgfilehead$ THEN j = -1
	IF a$ = altcfgfilehead2$ THEN j = -2
	IF a$ <> cfgfilehead$ AND j = 0 THEN
		CLOSE #1
		IF cfgfile$ = "MATHTEST.CFG" THEN
			LINE (0, 0)-(7, 7), 0, BF
			prnt 0, 0, "Mathtest 3.60: Rewriting .CFG file"
			LINE (0, 8)-(7, 15), 3, BF
			d = timing(4)
			DO
			LOOP WHILE poll(d, 200)
			GOTO cfgfileerrd2
		END IF
		ERROR 254
	END IF
	IF j THEN prnt 0, 0, "Updating configuration file to 3.60"
	B$ = " "
	GET #1, , B$
	GET #1, , csopt
	GET #1, , osp
	GET #1, , o2opt
	GET #1, , o3opt
	GET #1, , deciopt
	GET #1, , compopt
	GET #1, , mde
	GET #1, , s
	IF NOT parsecmd(COMMAND$, "D") THEN
		GET #1, , drillopt
		GET #1, , drillmaxopt
	ELSE
		GET #1, , i
		GET #1, , i
	END IF
	IF j = 0 OR j = -2 THEN
		FOR i = 0 TO 6
			GET #1, , mo(i)
			mo(i) = mo(i) + 1
		NEXT i
	ELSE
		FOR i = 0 TO 6
			GET #1, , j
			mo(i) = 1
		NEXT i
		drillmaxopt = 1
		drillopt = 2
	END IF
	GET #1, , holdoptnum
	IF holdoptnum < 1 OR holdoptnum > 12 THEN holdoptnum = 2
  
	' New 3.60 feature: Review option
	IF NOT parsecmd(COMMAND$, "E") THEN
		GET #1, , reviewopt
		IF reviewopt < 1 OR reviewopt > 3 THEN reviewopt = 1
	ELSE
		GET #1, , i
	END IF
	GET #1, , practopt
	IF practopt <> 0 AND practopt <> 1 THEN practopt = 0
	CLOSE #1
	GOTO begin

cfgfileerr:
	i = ERR
	RESUME cfgfileerrpd
cfgfileerrpd:
45 ON ERROR GOTO oops
	IF p1 = 3 THEN GOSUB integtest
cfgfileerrd:
44 ON ERROR GOTO oops
	IF (i = 64 OR i = 75 OR i = 76) AND j = 0 THEN
		j = 1
		IF RIGHT$(cfgfile$, 1) <> "\" THEN cfgfile$ = cfgfile$ + "\"
		cfgfile$ = cfgfile$ + "MATHTEST.CFG"
		GOTO trytofindcfg
	END IF
	LINE (0, 0)-(7, 7)
	IF parsecmd(COMMAND$, "N") THEN
		prnt 0, 0, "Using default configuration"
	ELSE
		prnt 0, 0, "Writing new configuration file"
	END IF
	LINE (0, 8)-(7, 15), 3, BF
	d = timing(4)
	DO
	LOOP WHILE poll(d, 200)
cfgfileerrd2:
	csopt = 2
	osp = 3
	o2opt = 0
	o3opt = -1
	deciopt = 0
	compopt = 0
	mde = 0
	s = -1
	FOR i = 0 TO 6
		mo(i) = 1
	NEXT i
	drillmaxopt = 1
	drillopt = 2
	holdoptnum = 2
	reviewopt = 1
	GOSUB writecfg

begin:
4  qs = 1: sq = 1
	p1 = 1
	p2 = 2
	IF EGA THEN p1 = 9: p2 = 10: PALETTE 13, 10
  
	LINE (0, 0)-(319, 40), 0, BF
	LINE (0, 0)-(7, 198), p1, BF
	LINE (0, 0)-(90, 20), p1, BF
	LINE (230, 0)-(318, 20), p1, BF
	LINE (312, 0)-(318, 198), p1, BF
	LINE (0, 191)-(318, 198), p1, BF
	LINE (91, 1)-(91, 21), p2
	LINE -(8, 21), p2
	LINE -(8, 190), p2
	LINE (1, 199)-(319, 199), p2
	LINE -(319, 1), p2
	LINE (231, 21)-(311, 21), p2
	LINE (8, 167)-(311, 167), p2

	putsh 11, 96, 0, 1
	CALL prnt(34, -1, "Version 3.60")
	CALL prnt(171, -1, "@YPress <F1> any time for help.")
	prnt 181, -1, "@YPress <ENTER> to begin!"

	CALL prnt(44, -1, "@x'@r Free Educational Software @x'")
	'CALL prnt(137, -1, "@ZCopyright (C) 2000, Kenneth Perrine")
	CALL prnt(137, -1, "Copyright@a (C) 2000, Kenneth Perrine")
	prnt 147, -1, "kenperrine@@yahoo.com"
  
	p2 = 3
	IF EGA THEN p2 = 13
	LINE (88, 130)-(230, 130), p2
	putsh 10, 40, 50, 1
	putsh 10, 272, 50, 1
	WHILE INKEY$ <> ""
	WEND
	x1 = 145: x2 = 146
	FOR i = 1 TO 38
		putsh 7, x1, 99, 1
		d = timing(4)
		DO
			a$ = INKEY$
			IF a$ = "I" OR a$ = "i" THEN GOTO demo
			IF a$ = "K" OR a$ = "k" THEN GOTO speedkey
			IF RIGHT$(a$, 1) = ";" THEN GOSUB help: a$ = ""
			IF a$ = CHR$(27) THEN GOTO quit
			IF a$ = CHR$(4) THEN GOSUB drillmenu
			IF a$ = CHR$(18) THEN GOSUB reviewmenu
			'IF a$ = CHR$(5) THEN prnt 5, 5, "FORCED ERROR TEST.": ERROR 2
			IF a$ = " " OR a$ = CHR$(13) OR a$ = "0" OR a$ = "5" THEN GOTO scrn2
		LOOP WHILE poll(d, 80)
		putsh 7, x1, 99, 1
		SWAP x1, x2
	NEXT i
	FOR y = 99 TO 1 STEP -5
		d = timing(7)
		putsh 7, 145, y, 1
		putsh 8, 150 + rand(1, 7), y + 26, 1
		WHILE poll(d, 6)
		WEND
		a$ = INKEY$
		IF a$ = "I" OR a$ = "i" THEN GOTO demo
		IF a$ = "K" OR a$ = "k" THEN GOTO speedkey
		IF RIGHT$(a$, 1) = ";" THEN GOSUB help: a$ = ""
		IF a$ = CHR$(27) THEN GOTO quit
		IF a$ = CHR$(4) THEN GOSUB drillmenu
		IF a$ = CHR$(18) THEN GOSUB reviewmenu
		IF a$ = " " OR a$ = CHR$(13) THEN GOTO scrn2
		putsh 7, 145, y, 1
	NEXT y
	IF EGA THEN PALETTE 1, 12
	putsh 9, 145, 1, 1
	IF EGA THEN PALETTE 0, 4 ELSE COLOR 4
	d = timing(4)
	DO
		IF s THEN
			bsound rand(0, 50) + 39, .1
			bsound 0, .08
			bsound rand(0, 50) + 39, .1
		ELSE
			bsound sl, .1
			bsound sl, .08
			bsound sl, .08
		END IF
	LOOP WHILE poll(d, 216)
	waitnote
	x = 150: y = 20: ft = 19
	IF EGA THEN PALETTE 0, 0: PALETTE 1, 14 ELSE COLOR 0
	GOTO scrn2

drillmenu:
	SELECT CASE drillmaxopt
		CASE 1: i = 2
		CASE 2: i = 3
		CASE 5: i = 4
		CASE 10: i = 5
		CASE 20: i = 6
		CASE 30: i = 7
		CASE 60: i = 8
	END SELECT
	IF drillopt = 0 THEN i = 1 ' This is the Mathtest 2.0 mode
	IF drillopt = 2 THEN i = 1
	subselect 5, i
	'drillopt = 0
	IF i > 0 THEN
		drillopt = -1
		SELECT CASE i
			CASE 1:
				drillmaxopt = 1
				drillopt = 2
			CASE 2: drillmaxopt = 1
			CASE 3: drillmaxopt = 2
			CASE 4: drillmaxopt = 5
			CASE 5: drillmaxopt = 10
			CASE 6: drillmaxopt = 20
			CASE 7: drillmaxopt = 30
			CASE 8: drillmaxopt = 60
		END SELECT
	END IF
	RETURN

reviewmenu:
	i = reviewopt
	subselect 8, i
	IF i > 0 AND i < 4 THEN reviewopt = i
	RETURN

testexplode:
	IF x < 22 THEN x = 22
	IF y < 20 THEN y = 20
	IF p1 = 9998 THEN p1 = 0: p2 = 1 ELSE p2 = 0
	IF s THEN
		bsound 200, .08
		bsound 32767, .08
		bsound 150, .08
		bsound 32767, .08
	END IF
	FOR i = 1 TO 6
		IF i = 1 THEN
			IF p1 = 9999 THEN putsh 35, x, y, 2: p1 = 0 ELSE putsh 35, x, y, 0 + p2
		END IF
		IF i = 2 THEN putsh 36, x - 2, y - 2, 0 + p2
		IF i = 3 THEN putsh 37, x - 6, y - 4, 0 + p2
		IF i = 4 THEN putsh 38, x - 10, y - 7, 0 + p2
		IF i = 5 THEN putsh 39, x - 16, y - 14, 0 + p2
		IF i = 6 THEN
			putsh 40, x - 22, y - 20, 0 + p2
			GET (x + 2, y + 20)-(x + 12, y + 20), sc
			PUT (x + 2, y + 32), sc, PSET
			GET (x + 5, y + 17)-(x + 10, y + 17), sc
			PUT (x + 5, y + 33), sc, PSET
		END IF
		WHILE checknote > 12
		WEND
		d = timing(4)
		DO
			IF s THEN
				bsound 39, .08
				bsound 0, .1
				bsound rand(0, 100) + 39, .08
			ELSE
				bsound sl, .08
				bsound sl, .1
				bsound sl, .08
			END IF
		LOOP WHILE poll(d, 7)
		IF p2 <> 0 THEN
			IF i = 1 THEN putsh 35, x, y, 0 + p2
			IF i = 2 THEN putsh 36, x - 2, y - 2, 0 + p2
			IF i = 3 THEN putsh 37, x - 6, y - 4, 0 + p2
			IF i = 4 THEN putsh 38, x - 10, y - 7, 0 + p2
			IF i = 5 THEN putsh 39, x - 16, y - 14, 0 + p2
		END IF
	NEXT i
	IF ft = 5 THEN ft = 0: GOTO notherprob
	IF ft = 7 THEN GOTO retfromexplate
	IF ft = 19 THEN ft = 0: GOTO scrn2 ELSE GOTO retfromexp
scrn2:
	p1 = 1: p2 = 2
	IF EGA THEN p1 = 9: p2 = 10
5  GOSUB scflash
	x1 = 160
	LINE (0, 0)-(319, 0), 0
	FOR x = 160 TO 0 STEP -8
		d = timing(4)
		LINE (x, 1)-(x - 8, 190), p1, BF
		LINE (x1, 1)-(x1 + 8, 190), p1, BF
		x1 = x1 + 8
		WHILE poll(d, 4)
		WEND
	NEXT x
scrn2ab:
	LINE (0, 1)-(319, 190), p1, BF
s1:
6  qs = 1: sq = 5
	IF EGA THEN PALETTE 13, 4: PALETTE 1, 10
	screenplot 1
s1b:
	LINE (20, 55)-(297, 181), 0, BF
	o = 10
	prnt 60, -1, "@YMATHTEST MAIN MENU"

	prnt 192, -1, "Use <@x=@r>, <@x?@r>, <ENTER> to choose, <F1> help."

	hp = mde + 1
	subselect 17, hp

	IF hp = -5 THEN GOTO neat2ndtitle
	IF hp = 8 OR hp = -2 THEN GOTO speedkey
	IF hp = 9 OR hp = -3 THEN GOTO demo
	IF hp = 10 OR hp = -6 THEN GOTO quit
	IF hp = -7 THEN
		GOSUB drillmenu
		GOTO s1b
	END IF
	IF hp = -8 THEN
		GOSUB reviewmenu
		GOTO s1b
	END IF

	IF hp > 0 AND hp < 8 THEN mde = hp - 1

aftmenu:
88 LINE (20, 55)-(297, 181), 0, BF
  
	cs = 2
	o2 = 0
	o3 = -1
	o3sw = 0
	deci = 0
	comp = 0
	hold = 0
	practice = 0
	SELECT CASE mde
		CASE 0
			prnt 60, -1, "@Y+ ADDITION Games +"
			x = mo(0)
			subselect 10, x
			IF x > 0 AND x < 8 THEN
				mo(0) = x
				SELECT CASE x
					CASE 1
						o3sw = -1
					CASE 2
						o3sw = -1
						comp = -1
					CASE 3
						o3sw = -1
						o2 = -1
					CASE 4
						cs = 3
					CASE 5
						cs = 4
					CASE 6
						cs = 4
						deci = -1
					CASE 7
						GOTO optional
				END SELECT
			END IF

			IF x = 8 THEN GOTO s1b
			IF x = 9 THEN GOTO quit
		CASE 1
			prnt 60, -1, "@Y- SUBTRACTION Games -"
			x = mo(1)
			subselect 11, x
			IF x > 0 AND x < 8 THEN
				mo(1) = x
				SELECT CASE x
					CASE 1
						o3sw = -1
					CASE 2
						o3sw = -1
						comp = -1
					CASE 3
						o3sw = -1
						o2 = -1
					CASE 4
						cs = 3
					CASE 5
						cs = 4
					CASE 6
						cs = 4
						deci = -1
					CASE 7
						GOTO optional
				END SELECT
			END IF
			IF x = 8 THEN GOTO s1b
			IF x = 9 THEN GOTO quit
		CASE 2
			prnt 60, -1, "@Y@x*@r MULTIPLICATION Games @x*"
			x = mo(2)
			subselect 12, x
			IF x > 0 AND x < 9 THEN
				mo(2) = x
				SELECT CASE x
					CASE 1
						o3sw = -1
					CASE 2
						hold = -1
						o3sw = -1
					CASE 3
						o3sw = -1
						comp = -1
					CASE 4
						o3sw = -1
						o2 = -1
					CASE 5
						o3sw = -1
						deci = -1
					CASE 6
						cs = 3
					CASE 7
						cs = 5
					CASE 8
						GOTO optional
				END SELECT
			END IF

			IF x = 9 THEN GOTO s1b
			IF x = 10 THEN GOTO quit
		CASE 3
			prnt 60, -1, "@Y@x+@r DIVISION Games @x+"
			x = mo(3)
			subselect 13, x
			IF x > 0 AND x < 9 THEN
				mo(3) = x
				SELECT CASE x
					CASE 1
						o3sw = -1
					CASE 2
						hold = -1
						o3sw = -1
					CASE 3
						o3sw = -1
						comp = -1
					CASE 4
						o3sw = -1
						o2 = -1
					CASE 5
						o3sw = -1
						deci = -1
					CASE 6
						cs = 3
					CASE 7
						cs = 4
					CASE 8
						GOTO optional
				END SELECT
			END IF
			IF x = 9 THEN GOTO s1b
			IF x = 10 THEN GOTO quit
		CASE 4
			prnt 60, -1, "@Y ADDING and SUBTRACTING Games "
			x = mo(4)
			subselect 14, x
			IF x > 0 AND x < 8 THEN
				mo(4) = x
				SELECT CASE x
					CASE 1
						o3sw = -1
					CASE 2
						o3sw = -1
						comp = -1
					CASE 3
						o3sw = -1
						o2 = -1
					CASE 4
						cs = 3
					CASE 5
						cs = 4
					CASE 6
						cs = 4
						deci = -1
					CASE 7
						GOTO optional
				END SELECT
			END IF
			IF x = 8 THEN GOTO s1b
			IF x = 9 THEN GOTO quit
		CASE 5
			prnt 60, -1, "@Y MULTIPLYING and DIVIDING Games "
			x = mo(5)
			subselect 15, x
			IF x > 0 AND x < 9 THEN
				mo(5) = x
				SELECT CASE x
					CASE 1
						o3sw = -1
					CASE 2
						hold = -1
						o3sw = -1
					CASE 3
						o3sw = -1
						comp = -1
					CASE 4
						o3sw = -1
						o2 = -1
					CASE 5
						o3sw = -1
						deci = -1
					CASE 6
						cs = 3
					CASE 7
						cs = 4
' No long multiplication here!
					CASE 8
						GOTO optional
				END SELECT
			END IF
			IF x = 9 THEN GOTO s1b
			IF x = 10 THEN GOTO quit
		CASE 6
			prnt 60, -1, "@Y ALL OPERATIONS Games "
			x = mo(6)
			subselect 16, x
			IF x > 0 AND x < 7 THEN
				mo(6) = x
				SELECT CASE x
					CASE 1
						o3sw = -1
					CASE 2
						o3sw = -1
						comp = -1
					CASE 3
						o3sw = -1
						o2 = -1
					CASE 4
						cs = 3
					CASE 5
						cs = 4
					CASE 6
						GOTO optional
				END SELECT
			END IF
			IF x = 7 THEN GOTO s1b
			IF x = 8 THEN GOTO quit
  
	END SELECT

	IF x = -2 THEN GOTO speedkey
	IF x = -3 THEN GOTO demo
	IF x = -6 OR x = -4 THEN GOTO s1b
	IF x = -7 THEN
		GOSUB drillmenu
		GOTO aftmenu
	END IF
	IF x = -8 THEN
		GOSUB reviewmenu
		GOTO aftmenu
	END IF

	'WHILE INKEY$ = ""
	'WEND

probopt:
	defsel = -1
	' Last minute addition:
	IF cs > 2 THEN sp = 6 ELSE sp = osp
	DO
		j = proboptsub(holdopt, hold, holdoptnum, sp, s, o3sw, o3opt, defsel, practopt)
		IF j = 6 THEN GOSUB drillmenu
		IF j = 7 THEN GOSUB reviewmenu
	LOOP UNTIL j < 6
	IF cs <= 2 THEN osp = sp
	IF o3sw THEN o3 = o3opt
	SELECT CASE j
		CASE 2: GOTO speedkey
		CASE 3: GOTO demo
		CASE 4: GOTO aftmenu
		CASE 5: GOTO quit
	END SELECT

	drill = drillopt
	drillmax = drillmaxopt
	practice = 0
	IF j = 0 THEN drill = 2: practice = -1
	GOTO skipovrnc

optional:
	defsel = -1
	DO
		j = optionalsub(o2opt, o3opt, compopt, deciopt, csopt, osp, s, defsel)
		sp = osp
		IF j = 6 THEN GOSUB drillmenu
		IF j = 7 THEN GOSUB reviewmenu
		IF j = 1 THEN
			d = 0
			IF (mde = 2 OR mde = 3 OR mde > 4) AND csopt > 2 AND (compopt OR o2opt OR deciopt) THEN d = -1
			IF compopt THEN d = -1
			IF o2opt THEN d = -1
			IF NOT o3opt THEN d = -1
			IF d AND csopt > 2 THEN
				GET (10, 54)-(310, 180), sc
				LINE (22, 159)-(297, 180), 0, BF
				putdialog 10, 54, 310, 164, "@ZQuick Question"
				IF o3opt THEN
					prnt 72, -1, "Scratchwork boxes @S3 @S1 won't always appear"
					LINE (149, 70)-(157, 79), 1, B
					IF compopt THEN
						prnt 82, -1, "when @FB'Complete the Answer'@FD is used."
					ELSE
						a$ = ""
						IF o2opt THEN a$ = "when @FBnegative"
						IF deciopt AND mde > 1 AND mde <> 4 THEN a$ = "when @FBdecimal"
						IF o2opt AND deciopt AND mde > 1 AND mde <> 4 THEN
							a$ = "when @FBnegatives@FD and @FBdecimals@FD are used with"
						ELSE
							a$ = a$ + "@FD numbers are used with"
						END IF
						prnt 82, -1, a$
						IF mde = 0 OR 1 THEN a$ = "addition or subtraction"
						IF mde = 2 THEN a$ = "multiplication"
						IF mde = 3 THEN a$ = "division"
						IF mde > 4 THEN a$ = "multiplication and division"
						a$ = a$ + " problems."
						prnt 92, -1, a$
					END IF
					prnt 112, -1, "Is this okay? If not, press the <ESC> key"
					prnt 122, -1, "to go back and make changes."
					prnt 142, -1, "Otherwise, press any key to begin!"
					ga = 1
				ELSE
					commonstrings 4, 0
					ga = 2
				END IF
				DO
					a$ = INKEY$
					IF RIGHT$(a$, 1) = ";" THEN helpscr 17, s: a$ = ""
				LOOP UNTIL a$ <> ""
				IF a$ = CHR$(27) AND ga = 1 THEN j = 99
				IF a$ <> "n" AND a$ <> "N" AND ga = 2 THEN j = 99
				PUT (10, 54), sc, PSET
			END IF
		END IF
	LOOP UNTIL j < 6
	cs = csopt
	deci = deciopt
	o2 = o2opt
	o3 = o3opt
	comp = compopt

	SELECT CASE j
		CASE 2: GOTO speedkey
		CASE 3: GOTO demo
		CASE 4: GOTO aftmenu
		CASE 5: GOTO quit
	END SELECT
  
	drill = drillopt
	drillmax = drillmaxopt
	GOTO skipovrnc

neatclear:
	FOR i = 0 TO 198 STEP 3
		d = timing(4)
		LINE (0, i)-(319, i), 0
		WHILE poll(d, 1)
		WEND
	NEXT i
	FOR i = 199 TO 1 STEP -3
		d = timing(4)
		LINE (0, i)-(319, i), 0
		WHILE poll(d, 1)
		WEND
	NEXT i
	FOR i = 2 TO 198 STEP 3
		d = timing(4)
		LINE (0, i)-(319, i), 0
		WHILE poll(d, 1)
		WEND
	NEXT i
	RETURN

skipovrnc:
9  GOSUB neatclear
  
	' Set up game parameters:
	problems = 0
	IF drill THEN drillcount = 1
	IF drill = 2 THEN
		drillmax = 1
		IF cs < 4 THEN drillmax = 5 ELSE drillmax = 2
		'IF cs = 5 THEN drillmax = 2
	END IF

	IF cs > 2 THEN maxscore = 30 ELSE maxscore = 60
	IF cs = 3 THEN maxscore = 40
'???????????????
	IF practice THEN drillmax = maxscore
	IF drillmax > maxscore THEN drillmax = maxscore
  
	IF practice THEN
		prnt 10, -1, "Get ready for the first problem..."
'maxscore = 3
'drillmax = 3
	ELSE
		CALL prnt(10, -1, "Prepare for the TEST!")
	END IF
	prnt 20, -1, "(@FB" + RIGHT$(STR$(maxscore), LEN(STR$(maxscore)) - 1) + "@FD problems)"
	sq = 8

	RESTORE databank1
	bplay "mb"
	FOR i = 1 TO 15
		IF i = 1 THEN putsh 10, 156, 80, 0
		IF i = 12 THEN putsh 41, 156, 80, 0
		IF i = 13 THEN putsh 42, 155, 80, 0
		IF i = 14 THEN putsh 43, 155, 80, 0
		READ p1, p2
		FOR j = 1 TO 4
			IF s THEN bsound p1, .45 ELSE bsound sl, .45
			IF s THEN bsound p2, .45 ELSE bsound sl, .45
		NEXT j
	a$ = INKEY$: IF RIGHT$(a$, 1) = ";" THEN GOSUB help: a$ = ""
	IF a$ <> "" THEN clearnote: GOTO readyforaction
	NEXT i
	WHILE checknote > 0
		a$ = INKEY$: IF RIGHT$(a$, 1) = ";" THEN GOSUB help: a$ = ""
		IF a$ <> "" THEN clearnote: GOTO readyforaction
	WEND
databank1:
	DATA 130,261,130,261,130,293,116,311,116,311,116,261,116,261,103,369,103
	DATA 369,103,369,103,369,98,392,98,392,98,392,98,392
readyforaction:
10 sc = 0: ms = 0: gl = 10: tu = 0: qs = 2: ga = 1: mt = 0
	revcnt = 0
	revmode = 0
	revptr = 0
	pmisstot = 0
	prevtot = 0

	IF reviewopt = 1 OR reviewopt = 2 THEN
		reviewoptdo = -1
	ELSE
		reviewoptdo = 0
	END IF
	p1 = 0

	GOSUB scflash
	bplay "mb"

'problems = 55

notherprob:
	FOR i = 0 TO 15' ******************** Fifteen?
		carrydat(i, 0) = 0
		carrydat(i, 1) = 0
	NEXT i
	revmiss = 0
  
	PLAY "mb"
	IF p1 = -1 THEN
		LINE (4, 4)-(315, 184), 0, BF
	ELSE
		LINE (0, 0)-(319, 199), 0, BF
	END IF
	p1 = 1
	p2 = 2
	IF EGA THEN
		PALETTE 15, 15
		PALETTE 9, 9
		p1 = 10
		p2 = 9
	END IF
	LINE (0, 0)-(319, 188), p2, B
	LINE (1, 1)-(318, 187), p2, B
	LINE (3, 3)-(316, 185), p1, B
	prnt 191, -1, "Press <ESC> to exit, <F1> for help."

	IF NOT revmode THEN
		bposx = 0
		p1 = INT(RND(1) * 4) + 1
		SELECT CASE mde
			CASE IS < 4:
				operation = mde + 1
			CASE 4:
				IF p1 <= 2 THEN operation = 1 ELSE operation = 2
			CASE 5:
				IF p1 <= 2 THEN operation = 3 ELSE operation = 4
			CASE 6:
				operation = p1
		END SELECT

		SELECT CASE cs
			CASE 1:
				posx = 5
				posy = 5
			CASE 2:
				posx = 10
				posy = 10
				IF deci THEN posx = 11
			CASE 3:
				posx = 101
				posy = 11'100
				IF operation = 3 OR operation = 4 THEN
					IF operation = 4 THEN posx = 21: bposx = 8
					posy = 10
				END IF
'**** If horizontal problems, then make these easier.
				IF NOT o3 AND operation = 2 THEN
					
				END IF
			CASE 4:
				posx = 1000
				posy = 100
				IF operation = 3 THEN
					posx = 1000
					posy = 10
				END IF
				IF operation = 4 THEN
					posx = 100
					posy = 10
				END IF
			CASE 5:
				posx = 10000
				posy = 1000
				IF operation = 3 THEN
					posy = 100
					posx = 100
				END IF
				IF operation = 4 THEN
					posx = 100
					posy = 10
				END IF
		END SELECT
  
		DO
			number(1) = INT(RND(1) * posx)
			IF bposx THEN
				number(1) = INT(RND(1) * (posx - bposx)) + bposx
			END IF
			IF hold THEN number(1) = holdoptnum
			IF holdopt THEN number(1) = holdoptval
			number(2) = INT(RND(1) * posy)
			IF LEN(STR$(number(2))) > LEN(STR$(number(1))) THEN SWAP number(1), number(2)

			IF o2 AND INT(RND(1) * 2) THEN number(1) = -number(1)
			IF o2 AND INT(RND(1) * 2) THEN number(2) = -number(2)

'*** Wise idea?
			IF NOT o3 AND NOT hold AND NOT holdopt AND operation < 3 AND INT(RND(1) * 2) = 1 THEN SWAP number(1), number(2)

			IF deci THEN
				p1 = cs
				IF cs > 2 THEN
					k = INT(RND(1) * 6)
				ELSE
					k = INT(RND(1) * 2)
				END IF
				IF cs > 2 THEN p1 = 2
				i = LEN(STR$(number(1)))
				IF i < 2 THEN i = 2
				IF cs > 1 AND k = 0 THEN j = 1 ELSE j = 0
IF cs > 1 AND k > 1 THEN j = 1
				posx = INT(RND(1) * (i - j)) + j
IF operation = 2 AND cs < 3 AND posx = 0 THEN posx = 1
				p1 = posx
				WHILE NOT hold AND NOT holdopt AND posx > 0
					number(1) = decleft!(number(1), 1)
					IF cs = 1 THEN
						number(2) = decleft!(number(2), 1)
					ELSEIF cs < 3 AND operation = 2 THEN
						number(2) = decleft!(number(2), 1)
					END IF
					posx = posx - 1
				WEND
				IF NOT (cs < 3 AND operation = 2) THEN
					IF cs > 1 THEN
						i = LEN(STR$(number(2)))
						IF i < 2 THEN i = 2
						IF operation = 2 THEN
							posx = p1 + INT(RND(1) * 3) - 1
						ELSE
							IF cs > 1 AND k > 0 THEN j = 1 ELSE j = 0
							posx = INT(RND(1) * (i - j)) + j
						END IF
						WHILE posx > 0
							number(2) = decleft!(number(2), 1)
							posx = posx - 1
						WEND
					END IF
				END IF
			END IF
'Forced Numbers
'number(1) =
'number(2) = 39
'number(2) = 136.2
'number(1) = 15.45

			IF operation < 3 THEN number(3) = addc!(number(1), number(2)) ELSE number(3) = mulc!(number(1), number(2))
			IF number(3) = 1111111 THEN nr = -1 ELSE nr = 0
				' Error condition: float type can't handle big number
			IF operation = 2 THEN
				SWAP number(1), number(3)
				IF hold OR holdopt OR INT(RND(1) * 2) THEN SWAP number(2), number(3)
			END IF
			IF operation = 4 THEN
				SWAP number(1), number(3)
				i = INT(RND(1) * 2)
				IF cs < 5 AND number(2) > 2 THEN i = 0
				IF hold OR holdopt OR i THEN SWAP number(2), number(3)
				IF o3 AND cs > 2 THEN
					j = 0
					a$ = STR$(number(3))
					FOR i = 2 TO LEN(a$)
						IF j > 0 AND MID$(a$, i, 1) = "0" THEN
							j = j + 1
						ELSEIF MID$(a$, i, 1) >= "1" AND MID$(a$, i, 1) <= "9" THEN
							j = j + 1
						END IF
					NEXT i
					IF j > 2 THEN SWAP number(2), number(3)
				END IF
			END IF

			i = 0
			IF nr THEN i = -1
			IF operation = 4 AND number(2) = 0 THEN i = -1
	  
			p1 = 3
			IF comp THEN
				p1 = INT(RND(1) * 3) + 1
				IF p1 = 3 THEN
					IF INT(RND(1) * 2) = 0 THEN p1 = INT(RND(1) * 2) + 1
				END IF
			END IF
			IF operation = 4 AND comp AND number(1) = 0 AND number(3) = 0 AND p1 = 2 THEN i = -1

'*** Put check for division for zero here and also a check to make sure
'    6 - 0.6 does not get through for the basic skill level.
'    Use fix function for that.


		LOOP WHILE i
		revrep = 0
	ELSE
		number(1) = revlog(revptr, 0)
		number(2) = revlog(revptr, 1)
		number(3) = revlog(revptr, 2)
		operation = revlog(revptr, 3)
		p1 = revlog(revptr, 4)
		revrep = revlog(revptr, 5)
		revptr = revptr + 1

		IF revptr = 1 THEN
			prnt 14, 190, "@FC** REVIEW **"
			IF s THEN bplay "mfo4c16o3c16" ELSE bplay "mfp8"
		END IF
	END IF

	IF NOT o3 THEN
		fields = 1
		nr = 100
		IF sp = 6 THEN nr = 80
		horizontal fielddat(0), number(), nr, o2, p1, operation
	ELSE
		nr = 82
		IF sp = 6 THEN nr = 70
		IF operation < 3 THEN
			vertaddsub fielddat(), number(), carrydat(), nr, p1, o2, x, fields, operation
			IF (operation = 1 OR operation = 2) AND deci = 0 AND cs < 3 THEN fielddat(0).attr = 1
		END IF
		IF operation = 3 THEN vertmult fielddat(), number(), carrydat(), nr, p1, o2, x, fields
		IF operation = 4 THEN vertdiv fielddat(), number(), carrydat(), nr, p1, o2, x, fields
IF cs < 3 AND deci = 0 THEN fields = 1
	END IF

	IF drill AND drillmax > 1 AND NOT revmode THEN prnt 20, 14, "@ZProblem" + STR$(drillcount) + " of" + STR$(drillmax)
	IF revmode THEN
		prnt 20, 14, "@ZProblem" + STR$(revptr) + " of" + STR$(revcnt)
		prnt 14, 190, "@FC** REVIEW **"
	END IF
	WHILE INKEY$ <> ""
	WEND
	IF drill THEN posx = drillmax ELSE posx = 0

	' Review mode timer alteration:
	spset = sp
	IF sp < 6 AND revmode THEN
		spset = spset + 1
		IF reviewopt = 1 THEN spset = 6
	END IF

	keyentry fielddat(), fields, number(), carrydat(), operation, o2, o3, spset, mt, p1, cs, ga, gameadjust, s, p1, i, posx, deci

	' Log review problem if incorrect:
	IF i < 10 AND i <> 1 THEN
		pmisstot = pmisstot + 1
		IF revcnt = 10 THEN revmiss = -1
		IF revcnt < 10 AND revrep < 2 THEN
			revlog(revcnt, 0) = number(1)
			revlog(revcnt, 1) = number(2)
			revlog(revcnt, 2) = number(3)
			revlog(revcnt, 3) = operation
			revlog(revcnt, 4) = p1
			revlog(revcnt, 5) = revrep + 1
			revcnt = revcnt + 1
			IF revrep = 0 THEN prevtot = prevtot + 1
		END IF
		revrep = revrep + 1
	END IF

	IF i = 5 THEN GOTO ranoutoftime
	IF i >= 10 THEN
		ti = i - 10
		GOTO correct
	END IF
	IF i = 1 THEN GOTO quit

wrong:
	bplay "mb"
	FOR i = 200 TO 38 STEP -5
		IF s THEN bsound i, .3 ELSE bsound sl, .3
	NEXT i
	WHILE checknote > 0
	WEND
	CALL prnt(-19, -1, "Incorrect answer!")
	GOTO rdo

ranoutoftime:
	bplay "mf"
	LINE (123, 42)-(123, 52), 0
	FOR i = 1 TO 3
		IF s THEN bsound 120, 4 ELSE bsound sl, 4
		bsound sl, 2
	NEXT i
	bplay "mb"
	CALL prnt(-19, -1, "You ran out of time...")
rdo:
20 i = 0
	IF (p1 = 2 OR p1 = 1) AND operation = 3 AND number(3) = 0 THEN
		B$ = " any number"
	ELSEIF p1 = 2 AND operation = 4 AND number(3) = 0 AND number(2) = 0 THEN
		B$ = " any number"
	ELSE
		IF number(p1) <> ABS(number(p1)) THEN B$ = " " ELSE B$ = ""
		B$ = B$ + STR$(number(p1))
	END IF
	CALL prnt(-21, -1, "The correct answer is@FB" + B$ + "@FD.")
	CALL prnt(170, -1, "Press <ENTER> to continue.")
	WHILE INKEY$ <> ""
	WEND
	p1 = -1
rotloop:
	a$ = INKEY$
	IF a$ = "" THEN GOTO rotloop
	IF RIGHT$(a$, 1) = ";" THEN helpscr 9, s: a$ = "": GOTO rotloop
	IF a$ = CHR$(27) THEN GOTO quit
	IF a$ <> CHR$(13) THEN bsound 600, 1 * (-s): GOTO rotloop
  
	' If last review problem, and it is answered wrong...
	IF revmode AND revptr >= revcnt THEN
		IF drill THEN GOTO preparetest
		' Old Mathtest:
		revmode = 0
		revptr = 0
		revcnt = 0
	END IF
	GOTO notherprob

correct:
21 CALL prnt(159, -1, "@YCorrect!!!")
	IF NOT revmode THEN
		problems = problems + 1
		IF problems = 20 OR problems = 40 THEN mt = mt + 1
	END IF

	p1 = -1
	IF drill AND drillcount < drillmax AND NOT revmode THEN
		IF revmode = 1 THEN revmode = -1
		d = timing(4)
		bplay "mb"
		drillcount = drillcount + 1
		drillsound s
		WHILE poll(d, 150)
		WEND
		GOTO notherprob
	END IF

	' Decide whether or not to go into review mode.
	IF reviewoptdo AND revcnt > 0 AND NOT revmode THEN
		revptr = 0
		revmode = -1
	END IF

	IF revmode AND revptr < revcnt THEN
		d = timing(4)
		bplay "mb"
		drillsound s
		WHILE poll(d, 150)
		WEND
		GOTO notherprob
	END IF

preparetest:
	p1 = revmode
	revcnt = 0
	revmode = 0
	IF (drill AND drillmaxopt = 60) OR practice THEN problems = maxscore: GOTO finalgotit
	IF p1 AND (revrep = 3 OR revmiss) THEN drillcount = -1: GOTO finalgotit
	bplay "mf"
	drillcount = 0

	prnt 169, -1, ">> Get ready! <<"

	'CALL prnt(169, -1, "Prepare to pass the test...")
	FOR i = 1 TO 3
		IF s THEN bsound 700, .8 ELSE bsound sl, .8
		IF s THEN bsound 800, .8 ELSE bsound sl, .8
		IF s THEN bsound 900, .8 ELSE bsound sl, .8
	NEXT i
	IF s THEN bsound 500, 1.8 ELSE bsound sl, 1
	'IF drill AND drillmax >= 5 THEN
	IF drill THEN
		j = 200
		'IF drillmax = 5 THEN j = 100
		IF problems > 10 THEN j = 150
		d = timing(4)
		WHILE poll(d, j) AND INKEY$ = ""
		WEND
	END IF

	bplay "mb"
	FOR posx = 1 TO 4
		d = timing(4)
		WHILE poll(d, 16)
		WEND
		IF posx = 1 THEN LINE (0, 0)-(160, 100), 0, BF
		IF posx = 2 THEN LINE (160, 100)-(319, 199), 0, BF
		IF posx = 3 THEN LINE (0, 100)-(160, 199), 0, BF
		IF posx = 4 THEN LINE (160, 0)-(319, 100), 0, BF
	NEXT posx
	j = ga + gameadjust
	IF j > 3 THEN j = j - 3
	IF j = 3 THEN GOTO gametwo
	IF j = 2 THEN
		IF EGA THEN PALETTE 13, 13
		p1 = 0
		gamethree sc, ms, p1, s, drill
		IF EGA THEN PALETTE 13, 4
		IF p1 = 3 THEN GOTO quit
		IF p1 = 1 OR p1 = 4 THEN GOTO finalgotit
		IF p1 = 2 THEN
			IF drill THEN drillcount = -1: GOTO finalgotit
			p1 = 0
			GOTO notherprob
		END IF
	END IF
	i = 0
	gameone s, drill, i, x, y, sc, ms, p1, ft
	IF i = 1 THEN GOTO testexplode
	IF i = 2 THEN
		IF drill THEN drillcount = -1: GOTO finalgotit
		p1 = 0
		GOTO notherprob
	END IF
	IF i = 3 THEN GOTO finalgotit
	IF i = 4 THEN GOTO retfromexp
	IF i = 5 THEN GOTO quit
	GOTO finalgotit

gametwo:
	DATA 0,130,70,172,132,162,202,175,251,134,264,92,290,92,290,42,280,24,267,0
	bplay "mb": x = 14
	sq = 14
	IF drill = 0 THEN sq = 26
	IF EGA THEN p1 = 6 ELSE p1 = 1
	RESTORE gametwo
	READ x, y
	PSET (x, y), p1
	FOR i = 1 TO 9
		READ x, y
		LINE -(x, y), p1
	NEXT i
	IF drill = 0 THEN
		prnt -25, -1, "Score:@FB" + STR$(sc) + "@FD - Misses:@FB" + STR$(ms)
	ELSE
		prnt -25, -1, "Press <F1> for help."
	END IF
	LINE (272, 128)-(309, 166), p1, B
	prnt 130, 276, "Tries"

IF ti < 3 THEN ti = 3
number(1) = ti
prnt 144, 284, "@Z@S0@x" + stradd$(number(1), 0)
prnt 152, 284, "@Z@S0@x" + stradd$(number(1), 1)
	'ns$ = "": t = ti: GOSUB makenumstr: nc = 287: nr = 143: GOSUB bignumbers
	LINE (0, 190)-(319, 190), p1
	PAINT (319, 0), p1, p1
	IF EGA THEN p1 = 4: p2 = 5 ELSE p1 = 0: p2 = 2
	LINE (270, 91)-(289, 70), p2, BF: LINE (272, 69)-(287, 69), p2
	LINE (271, 71)-(288, 90), 0, B: LINE (274, 73)-(285, 76), 0, B
	LINE (274, 79)-(277, 82), p1, B: LINE (279, 79)-(285, 82), 0, B
	LINE (279, 85)-(285, 85), p1: LINE (279, 87)-(285, 87), 0: LINE (274, 85)-(276, 87), 0, BF
	DATA 249,70,111,0,248,72,48,0,248,75,0,15,247,77,0,45,247,80,0,74,247,82
	DATA 0,103,247,84,3,131,248,86,36,151
	FOR i = 0 TO 31
		READ x: s2(i) = x
	NEXT i
	posx = 3: posy = 7: GOSUB gunplot: GOSUB randotest
	x1 = x: x2 = y: GOSUB randotest: GOSUB setcourse: ft = 12
	DATA 2,3,4,5,5,6,6,6,6,5,5,4,3,2
	FOR i = param1 - 6 TO param1 + 7
		READ d
		LINE (i, param2 - d)-(i, param2 + d), 3
	NEXT i
	i = 0
	GET (param1 - 6, param2 - 6)-(param1 + 7, param2 + 6), trg
	PUT (param1 - 6, param2 - 6), trg

gametwol:
	PUT (param1 - 6, param2 - 6), trg
	p2 = timing(4)
	DO
		a$ = INKEY$
		IF RIGHT$(a$, 1) = ";" THEN GOSUB help: a$ = ""
		IF a$ = "8" THEN a$ = " H"
		IF a$ = "2" THEN a$ = " P"
		IF RIGHT$(a$, 1) = CHR$(72) THEN
			IF posx = 0 THEN GOTO gametwosk
			posy = 0: GOSUB gunplot
			posx = posx - 1: posy = 7: GOSUB gunplot
		END IF
		IF RIGHT$(a$, 1) = CHR$(80) THEN
			IF posx = 7 THEN GOTO gametwosk
			posy = 0: GOSUB gunplot
			posx = posx + 1: posy = 7: GOSUB gunplot
		END IF
gametwosk:
		IF a$ = CHR$(27) THEN GOTO finalgotit
		IF a$ = " " OR a$ = CHR$(13) OR a$ = "0" OR a$ = "5" THEN GOTO gametwosh
	LOOP WHILE poll(p2, 10)
	IF ft = 0 THEN CALL prnt(3, 172, "@FC Time Up! "): GOTO failedgame2
	PUT (param1 - 6, param2 - 6), trg
	i = i + 1
	param1 = param1 + xincint
	param2 = param2 + yincint
	param1t = param1t + xincintt
	IF param1t >= 1000 THEN param1t = param1t - 1000: param1 = param1 + 1
	IF param1t < 0 THEN param1t = param1t + 1000: param1 = param1 - 1
	param2t = param2t + yincintt
	IF param2t >= 1000 THEN param2t = param2t - 1000: param2 = param2 + 1
	IF param2t < 0 THEN param2t = param2t + 1000: param2 = param2 - 1
	IF param2 < 8 THEN param2 = 8
	IF param1 < 8 THEN param1 = 8
	IF i >= j THEN
		x1 = x
		x2 = y
		GOSUB randotest
		GOSUB setcourse
		ft = ft - 1
	END IF
	GOTO gametwol
gametwosh:
	l3 = s2((posx * 4) + 2): n3 = s2((posx * 4) + 3)
	PUT (param1 - 6, param2 - 6), trg
	d = timing(4)
	LINE (l1, l2)-(l3, n3), 1
	bsound 1000, 1 * (-s): bsound 800, 1 * (-s): bsound 1000, 1 * (-s): bsound 1200, 1 * (-s)
	a = INT(param1 - 6): c = INT(param2 - 6)
	PUT (a, c), trg
	x1 = l1: x2 = l2: x = l3: y = n3
	p1 = 4
	GOSUB setcourse
gametwoch:
	i = i + 1
	param1 = param1 + xincint
	param2 = param2 + yincint
	param1t = param1t + xincintt
	IF param1t >= 1000 THEN param1t = param1t - 1000: param1 = param1 + 1
	IF param1t < 0 THEN param1t = param1t + 1000: param1 = param1 - 1
	param2t = param2t + yincintt
	IF param2t >= 1000 THEN param2t = param2t - 1000: param2 = param2 + 1
	IF param2t < 0 THEN param2t = param2t + 1000: param2 = param2 - 1
	IF param1 > a AND param1 < a + 12 AND param2 > c AND param2 < c + 12 THEN sc = sc + 1: GOTO game2got
	IF i < j THEN GOTO gametwoch
	ti = ti - 1: LINE (284, 144)-(298, 160), 0, BF
	WHILE poll(d, 12)
	WEND
	LINE (l1, l2)-(l3, n3), 0: GOSUB gunplot
	number(1) = ti
	prnt 144, 284, "@Z@S0@x" + stradd$(number(1), 0)
	prnt 152, 284, "@Z@S0@x" + stradd$(number(1), 1)
	LINE (a, c)-(a + 13, c + 13), 0, BF
	x1 = a + 6: x2 = c + 6: GOSUB randotest: GOSUB setcourse
	IF ti = 0 THEN
		ms = ms + 1
		PUT (param1 - 6, param2 - 6), trg
		GOTO failedgame2
	END IF
	GOTO gametwol
randotest:
	zx = 180 - gl * 2: IF zx < 60 THEN zx = 60  '***** May need to adjust!
	IF zx < 120 THEN i = 1 ELSE i = 0
randooops:
	x = INT(RND(1) * zx) + 12
	y = INT(RND(1) * 94) + 7
	p1 = INT(RND(1) * 3) + i + 4
	IF x = x1 THEN GOTO randooops
	RETURN
setcourse:
	sx = x - x1: sy = y - x2
	j = ABS(sx): IF ABS(sy) > j THEN j = ABS(sy)
	j = j / (p1 / 2)
	IF j > 0 THEN xi! = sx / j: yi! = sy / j
	xincint = FIX(xi!)
	yincint = FIX(yi!)
	xincintt = INT((xi! - xincint) * 1000)
	yincintt = INT((yi! - yincint) * 1000)
	param1 = x1
	param1t = 500
	param2 = x2
	param2t = 500
	i = 0: RETURN
gunplot:
	l1 = s2(posx * 4): l2 = s2((posx * 4) + 1)
	LINE (269, 80)-(l1, l2), posy
	LINE (269, 79)-(l1, l2 - 1), posy
	LINE (269, 81)-(l1, l2 + 1), posy
	RETURN
failedgame2:
	PUT (param1 - 6, param2 - 6), trg
	p1 = 10
	x1 = param1: x2 = param2: x = 280: y = 79: GOSUB setcourse
failedgamel:
	p1 = param1 - 6: p2 = param2 - 6
	PUT (p1, p2), trg
	i = i + 1
	param1 = param1 + xincint
	param2 = param2 + yincint
	param1t = param1t + xincintt
	IF param1t >= 1000 THEN param1t = param1t - 1000: param1 = param1 + 1
	IF param1t < 0 THEN param1t = param1t + 1000: param1 = param1 - 1
	param2t = param2t + yincintt
	IF param2t >= 1000 THEN param2t = param2t - 1000: param2 = param2 + 1
	IF param2t < 0 THEN param2t = param2t + 1000: param2 = param2 - 1
	d = timing(4)
	WHILE poll(d, 6)
	WEND
	IF i < j THEN PUT (p1, p2), trg: GOTO failedgamel
	IF EGA THEN
		PALETTE 8, 14
		PALETTE 11, 14
		PALETTE 9, 14
		PUT (p1, p2), trg
		LINE (274, 79)-(277, 82), 0, B
		LINE (279, 85)-(285, 85), 0
		p1 = 9998
	END IF
	x = 276: y = 78: ft = 5
	IF drill THEN ft = 7: drillcount = -1
	GOTO testexplode
game2got:
	p2 = INT(RND(1) * 9)
	IF p2 = 4 THEN
		screenoff s
		GOTO finalgotit
	END IF
	ss = 1: GOSUB scflash: ss = 0: LINE (l1, l2)-(l3, n3), 0
	PUT (a, c), trg, PSET
	ft = 0: x = a + 3: y = c + 3
	p1 = 9999
	GOTO testexplode
retfromexp:
	ss = 1
ss = 14'*******************
	j = ga + gameadjust
	IF j > 3 THEN j = j - 3
IF y < 100 AND j = 1 THEN ss = 15
IF j = 2 THEN ss = 16
	GOSUB scflash
	GOTO finalgotit
finalgotit:
	PLAY "mb"
	ss = 0
	FOR y = 0 TO 175 STEP 25
		'LINE (0, y)-(319, y + 25), 0, BF
		d = timing(4)
		WHILE poll(d, 10)
		WEND
	NEXT y
retfromexplate:
	LINE (0, 0)-(319, 199), 0, BF
	IF EGA THEN
		PALETTE 15, 15
		PALETTE 9, 9
		PALETTE 8, 8
		PALETTE 11, 11
	END IF
	d = 0
	IF drill THEN
		IF drillmax <= 2 THEN IF problems >= gl THEN GOTO goal
		'IF drillmax > 2 AND problems = 30 AND ga = 1 THEN ga = 2
		IF drillmax > 2 THEN
			IF problems = 20 OR problems = 40 THEN
				ga = ga + 1
				IF ga > 3 THEN ga = 1
				d = -1
			END IF
		END IF
		IF problems >= maxscore THEN gl = maxscore: GOTO goal' sc = 60 taken out!!!!
		'IF drillcount AND drillmax <= 2 THEN
		'   drillcount = 1
		'   GOTO notherprob
		'END IF
	ELSE
		IF sc = gl THEN GOTO goal
	END IF
song1:
	DATA 523,513,587,577,659,646,783,773,783,773
	DATA 659,649,783,773,783,773,783,773
song2:
	DATA 261,130,261,130,329,116,329,116,349,110,349,110,392,98,261,130,261,130
song3:
	DATA 440,174,440,174,493,196,493,196,523,220,523,220,523,220,493,146,440
	DATA 174,440,174,493,196,493,196,523,164,523,164,523,164
song4:
	DATA 349,174,440,174,493,196,392,196,523,131,392,131,261,131
playsong:
	IF EGA THEN
		IF d THEN
			p1 = 9
			p2 = 11
		ELSE
			p1 = 9
			p2 = 10
		END IF
	ELSE
		p1 = 1
		p2 = 2
	END IF
	c = 0
30 LINE (0, 0)-(319, 199), 0, BF
	LINE (4, 4)-(319, 188), p1, B: LINE (5, 5)-(318, 187), p1, B
	LINE (0, 0)-(315, 184), p2, B: LINE (1, 1)-(314, 183), p2, B
	IF NOT ((drill <> 0) AND drillcount) THEN
		prnt -3, -256, "@Z You Got the Test!! "
	END IF

	prnt 50, -1, "@ZScoreboard:"
	IF drill = 0 THEN
		' Old-style Mathtest:
		prnt 65, -1, "Game Score:@FB" + STR$(sc)
		prnt 75, -1, "Game Misses:@FB" + STR$(ms)
		prnt 85, -1, "Goal:@FB" + STR$(gl)
	ELSE
		prnt 65, -1, "Correct problems:@FB" + STR$(problems)
		IF drillmax <= 2 THEN
			prnt 75, -1, "Goal:@FB" + STR$(gl)
		ELSE
			prnt 75, -1, "Goal:@FB" + STR$(maxscore)
		END IF
		prnt 85, -1, "Missed problems:@FB" + STR$(prevtot)
	END IF

	LINE (50, 60)-(270, 98), 2, B
	IF EGA THEN
		LINE (51, 99)-(271, 99), 4
		LINE -(271, 61), 4
	END IF
  
	IF d THEN
		j = ga + gameadjust
		IF j > 3 THEN j = j - 3
		IF j = 2 THEN commonstrings 1, 108
		IF j = 3 THEN commonstrings 2, 108
		IF j = 1 THEN commonstrings 3, 108
	END IF

	WHILE INKEY$ <> ""
	WEND
	CALL prnt(-25, -1, "Press <ESC> to quit.")
	CALL prnt(145 + d * -20, -1, "Press any key to go on...")
	bplay "mb": sq = 11
	posx = INT(RND(1) * 4) + 1
	d = 3
	IF drill THEN
		IF drillcount THEN posx = 2
		drillcount = 1
		IF problems + drillmax > maxscore THEN drillmax = maxscore - problems
	END IF
	IF posx = 1 THEN RESTORE song1: ln = 9
	IF posx = 2 THEN RESTORE song2: ln = 9
	IF posx = 3 THEN RESTORE song3: ln = 15
	IF posx = 4 THEN RESTORE song4: ln = 7: d = 4
	FOR i = 1 TO ln
		READ p1, p2
		FOR j = 1 TO d
			IF s THEN bsound p1, .45
			IF s THEN bsound p2, .45
		NEXT j
		a$ = INKEY$
		IF a$ <> "" THEN bplay "mb": GOTO gottink
	NEXT i
	bplay "mb"
gottstlp:
	a$ = INKEY$: IF a$ = "" THEN GOTO gottstlp
gottink:
	IF RIGHT$(a$, 1) = ";" THEN GOSUB help: a$ = "": GOTO gottstlp
	IF a$ = CHR$(27) THEN GOTO quit
	IF a$ = CHR$(20) AND c = 0 THEN c = 1: a$ = "": GOTO gottstlp
	IF a$ = CHR$(11) THEN
		IF c = 1 THEN
			GOSUB tomandken
			a$ = ""
		END IF
	END IF
	clearnote
	p1 = 0
	GOTO notherprob
goal:
	k = showgoal(os, s, ga, gameadjust, gl, drill, sc, drillmax, maxscore, ms, drillmaxopt, practice, pmisstot, prevtot)
	IF drill THEN
		gl = gl + 10
		drillcount = 1
		IF problems + drillmax > maxscore THEN drillmax = maxscore - problems
	ELSE
		gl = gl + 10
	END IF
	IF k = 27 THEN GOTO quit
	IF gl >= maxscore + 1 THEN GOSUB neatclear: GOTO scrn2
	p1 = 0
	GOTO notherprob

scflash:
	screenflash s, ss, x, y
	RETURN

help:
	f$ = "MATHTEST.HLP"
	helpscr sq, s
	RETURN

neat2ndtitle:
	GOSUB neatclear: sq = 1
	putsh 11, 96, 70, 0: LINE (0, 0)-(319, 1), 2, B
	'prnt 190, -1, "Press <I> for Info., <K> for Speedkeys"
prnt 190, -1, "@YPress <ENTER> to begin!"

	'CALL prnt(-24, 0, "Press")
	'CALL prnt(-24, -1, "I for The Information Screen, or")
	'CALL prnt(-25, -1, "K for The SpeedKeys Practice Program")
	t! = TIMER: tc! = t!
n2tlp:
	a$ = INKEY$
	tc! = TIMER
	IF tc! - t! > 6 THEN GOSUB neatclear: GOTO begin
	IF a$ = "I" OR a$ = "i" THEN GOTO demo
	IF RIGHT$(a$, 1) = ";" THEN GOSUB help: a$ = ""
	IF a$ = "K" OR a$ = "k" THEN GOTO speedkey
	IF a$ <> "" THEN GOTO scrn2
	GOTO n2tlp

demo:
33 GOSUB neatclear: sq = 4
	IF EGA THEN p1 = 10: p2 = 9 ELSE p1 = 1: p2 = 2
	LINE (0, 0)-(319, 199), p2, B: LINE (1, 1)-(318, 198), p2, B
	LINE (4, 4)-(315, 195), p1, B: LINE (5, 5)-(314, 194), p1, B
	LINE (90, 0)-(230, 6), 0, BF: putsh 11, 96, 0, 0
	prnt 30, -256, "@Z The Information Screen "
	GOSUB checkhelp
	IF i THEN
		CLOSE #1
		LINE (0, 0)-(319, 199), 0, BF
		GOTO begin
	END IF

demoloop1:
47 LINE INPUT #1, ch$
	IF ch$ <> "**H15" THEN GOTO demoloop1
	LINE INPUT #1, ch$
	CALL prnt(-24, -1, "@YPress any key to continue...")
	FOR i = 1 TO 2
		IF i = 1 THEN posx = 11
		IF i = 2 THEN posx = 11
		FOR j = 1 TO posx
			INPUT #1, x: LINE INPUT #1, ch$
			CALL prnt(x, -1, ch$)
		NEXT j
demoloop3:
		a$ = INKEY$: IF a$ = "" THEN GOTO demoloop3
		IF a$ = CHR$(27) THEN CLOSE : LINE (0, 0)-(319, 199), 0, BF: GOTO begin
		LINE (7, 48)-(312, 183), 0, BF
	NEXT i
	CLOSE : LINE (0, 0)-(319, 199), 0, BF: GOTO begin

speedkey:
	speedkeys s, os
	GOTO begin

checkhelp:
46 f$ = "MATHTEST.HLP"
	i = 0
	OPEN f$ FOR INPUT AS #1
	INPUT #1, ch$
	IF ch$ <> "Mathtest 3.60 Help File" THEN
		i = -1
		prnt 90, -1, "ERROR: File MATHTEST.HLP is"
		prnt 100, -1, "faulty. It is not the version"
		prnt 110, -1, "3.60 help file."
		prnt 130, -1, "@YPress any key to continue..."
		WHILE INKEY$ = ""
		WEND
	END IF
	RETURN

quit:
35 IF EGA THEN p1 = 10: p2 = 9 ELSE p1 = 1: p2 = 2
	LINE (0, 0)-(319, 199), 0, BF: sq = 13
	LINE (0, 0)-(319, 188), p1, B
	LINE (1, 1)-(318, 187), p1, B
	LINE (4, 4)-(315, 184), p2, B
	clearnote
	prnt 14, -256, "@Z Quit Screen "
	CALL prnt(34, -1, "These are your options.")
	CALL prnt(52, -1, "Use the arrow keys to choose.")
	CALL prnt(62, -1, "Then, press the <ENTER> key.")
	CALL prnt(191, -1, "Press <ESC> to exit Mathtest")
  
	i = 1
	IF qs <> 1 THEN GOTO quitscrn2
	i = 3
	IF EGA THEN j = 9 ELSE j = 3
	LINE (30, 88)-(290, 129), j, B
	IF EGA THEN j = 10
	LINE (31, 130)-(291, 130), j
	LINE -(291, 89), j
	CALL prnt(94, -1, "@ZRestart Mathtest")
	CALL prnt(104, -1, "@ZGo to the Main Menu")
	CALL prnt(114, -1, "@Z<ESC> - Quit Mathtest")
	d = 3
	GOSUB quithlbar
	DO
		a$ = INKEY$
		GOSUB quithlkey
		IF a$ = CHR$(27) THEN GOSUB quithlbar: GOTO quitforgood
	LOOP WHILE a$ <> CHR$(13) AND a$ <> " "
	GOSUB quithlbar
	IF i = 1 THEN LINE (0, 0)-(319, 199), 0, BF: GOTO begin
	IF i = 2 THEN GOTO scrn2a
	GOTO quitforgood
quitscrn2:
	i = 3
	d = 4
	IF EGA THEN j = 9 ELSE j = 3
	LINE (30, 88)-(290, 137), j, B
	IF EGA THEN j = 10
	LINE (31, 138)-(291, 138), j
	LINE -(291, 89), j
	CALL prnt(94, -1, "@ZGo to the Main Menu")
	CALL prnt(104, -1, "@ZRestart game")
	CALL prnt(114, -1, "@ZContinue game")
	CALL prnt(124, -1, "@Z<ESC> - Quit Mathtest")
	GOSUB quithlbar
	DO
		a$ = INKEY$
		GOSUB quithlkey
		IF a$ = CHR$(27) THEN GOSUB quithlbar: GOTO quitforgood
	LOOP WHILE a$ <> CHR$(13) AND a$ <> " "
	GOSUB quithlbar
	IF i = 1 THEN GOTO scrn2a
	IF i = 2 THEN GOTO skipovrnc
	IF i = 3 THEN
		IF drill AND drillcount < 1 THEN drillcount = 1
		IF revmode THEN revptr = revptr - 1
		p1 = 0
		GOTO notherprob
	END IF
quitforgood:
	GOSUB writecfg
  
	i = timing(2)
	SCREEN 0
	WIDTH 80
	END

quithlbar:
	p1 = 84 + i * 10
	FOR j = 57 TO 257 STEP 8
		PUT (j, p1), hl
	NEXT j
	RETURN

quithlkey:
	IF RIGHT$(a$, 1) = ";" THEN GOSUB help: a$ = ""
	IF LEN(a$) = 2 THEN a = ASC(RIGHT$(a$, 1)) ELSE a = 0
	IF a > 70 AND a < 74 OR a$ = "8" THEN
		GOSUB quithlbar
		i = i - 1
		IF i < 1 THEN i = d
		GOSUB quithlbar
	END IF
	IF a > 78 AND a < 82 OR a$ = "2" THEN
		GOSUB quithlbar
		i = i + 1
		IF i > d THEN i = 1
		GOSUB quithlbar
	END IF
	'IF VAL(a$) >= 1 AND VAL(a$) <= d AND VAL(a$) <> i THEN
	'   GOSUB quithlbar
	'   i = VAL(a$)
	'   GOSUB quithlbar
	'END IF
	RETURN

scrn2a:
	p1 = 1: p2 = 2
	IF EGA THEN p1 = 9: p2 = 10
	LINE (0, 0)-(319, 0), 0
	LINE (0, 1)-(319, 190), p1, BF
	LINE (0, 191)-(319, 199), 0, BF
	GOTO scrn2ab

address:
	LOCATE CSRLIN, c: PRINT "kenperrine@yahoo.com"
	RETURN

tomandken:
	GET (80, 80)-(240, 120), sc
	CALL putdialog(80, 80, 240, 120, "@ZTom & Ken 2000")
	CALL prnt(95, -1, "@x)@r Debug interface @x(")
	CALL prnt(105, -1, "Press <ESC> to exit@x!")
	ch$ = "Njmmfs(t!Ijmm"
	x1 = LEN(ch$)
	x2 = 1
tomandkenl:
	a$ = INKEY$: IF a$ = "" THEN GOTO tomandkenl
	IF a$ = CHR$(27) THEN GOTO tomandkenr
	IF ASC(a$) = ASC(MID$(ch$, x2, 1)) - 1 THEN
		x2 = x2 + 1
		IF x2 = x1 + 1 THEN
			sc = gl - 1
			IF drill THEN problems = problems + 20
			GOTO tomandkenr
		END IF
	ELSE
		x2 = 1
		GOTO tomandkenl
	END IF
	GOTO tomandkenl
tomandkenr:
	PUT (80, 80), sc, PSET: RETURN

writecfg:
40 IF NOT parsecmd(COMMAND$, "N") THEN
		f$ = cfgfile$
		OPEN cfgfile$ FOR BINARY AS #1 LEN = 1
		a$ = cfgfilehead$
		PUT #1, , a$
		a$ = CHR$(26)
		PUT #1, , a$
		PUT #1, , csopt
		PUT #1, , osp
		PUT #1, , o2opt
		PUT #1, , o3opt
		PUT #1, , deciopt
		PUT #1, , compopt
		PUT #1, , mde
		PUT #1, , s

		' Prevent saving Mathtest 2.0 configuration
		IF drillopt = 0 THEN drillopt = 2: drillmaxopt = 1
		PUT #1, , drillopt
		PUT #1, , drillmaxopt
		FOR i = 0 TO 6
			j = mo(i) - 1
			PUT #1, , j
		NEXT i
		PUT #1, , holdoptnum
		PUT #1, , reviewopt
		PUT #1, , practopt
		CLOSE #1
	END IF
	RETURN

integtest:
42 f$ = "MATHTEST.EXE"
	GOSUB integorprep2
	f$ = "MATHTEST.DAT"
	GOSUB integorprep2
	f$ = "MATHTEST.TXT"
	GOSUB integorprep2
	GOSUB checkhelp
	CLOSE #1
	IF i THEN j = timing(2): SCREEN 0: WIDTH 80: END
	RETURN

integorprep2:
	OPEN f$ FOR INPUT AS #1
	CLOSE #1
	RETURN

preoops:
41 CLOSE
	SCREEN 0, 0, 0, 0
	WIDTH 80
	CLS
	clearnote
	eo = ERR
	lo = ERL
	rs = 0
	IF eo = 7 OR eo = 9 OR eo = 14 OR eo = 51 THEN
		PRINT "This program has run out of memory."
		GOTO preoopsl
	END IF
	IF eo = 5 THEN
		PRINT "This program requires a CGA, EGA, or VGA card."
		GOTO preoopsl
	END IF
	IF eo = 254 THEN
		PRINT "File MATHTEST.DAT is not the correct Mathtest 3.60 data file!"
		GOTO preoopsl
	END IF
	IF eo = 52 OR eo = 53 OR eo = 54 OR eo = 62 OR eo = 71 THEN
		IF f$ = "MATHTEST.HLP" THEN PRINT f$; " is faulty or not found!": GOTO preoopsl
		PRINT "File MATHTEST.DAT cannot be found.  Disk error."
		GOTO preoopsl
	END IF
	IF eo <> 0 AND eo <> 5 THEN
		rs = 2
		PRINT "Unexplained fatal error!  Please read the next screen."
		GOTO preoopsl
	END IF
	GOTO fatalerror

preoopsl:
	PRINT : PRINT "Press any key to return to system."
	WHILE INKEY$ = "": WEND
	IF rs = 2 THEN ch$ = "2.01R-94," + STR$(eo) + "/" + CHR$(ERL) + "p": CLS : GOTO replacement
	i = timing(2)
	CLS : END

oops:
	CLOSE
	clearnote
	eo = ERR: lo = ERL
	ch$ = "3.60F-2000," + STR$(eo) + "/" + STR$(lo)
	IF eo = 52 THEN GOSUB neatclear: RESUME begin
	IF eo <> 7 THEN GET (29, 59)-(291, 138), sc
	IF eo = 254 THEN
		putdialog 40, 57, 280, 154, "@ZConfiguration File Error"
		prnt 73, -1, "The filename that was specified"
		prnt 83, -1, "by the /F command line parameter"
		prnt 93, -1, "is not a Mathtest version 3.60"
		prnt 103, -1, "configuration file. If you wish"
		prnt 113, -1, "to use this filename, delete the"
		prnt 123, -1, "file and restart Mathtest."
		prnt 138, -1, "Press <ESC> to exit."
		ro = 0
		GOTO oopsloop
	END IF

	IF eo = 0 OR eo = 5 THEN
		SCREEN 0, 0, 0, 0
		WIDTH 80
		CLS
fatalerror:
		PRINT "** FATAL ERROR! **"
		PRINT
		PRINT "Some internal element of the program or data file may have malfunctioned."
		PRINT "This may be caused by a problem in the data file.  Whatever might be the"
		PRINT "case, this problem should be reported, and this program should be replaced"
		PRINT "with a good copy."
		PRINT
		GOTO replacement
	END IF
	putdialog 29, 59, 290, 137, "@ZError!"
	putsh 7, 48, 80, 1
	putsh 8, 56, 111, 1
	putsh 8, 54, 115, 1
	putsh 8, 58, 119, 1
	putsh 8, 55, 123, 1
	putsh 8, 59, 127, 1
	putsh 8, 57, 131, 1
	IF eo = 7 THEN
		CALL prnt(-11, -13, "Out of memory.")
		ro = 0
		GOTO oopshandle
	END IF
	IF eo = 13 THEN
		CALL prnt(-11, -13, "File " + trunc8$(f$) + " is")
		CALL prnt(-12, -13, "faulty.")
		ro = 1
		GOTO oopshandle
	END IF
	IF eo = 51 THEN
		CALL prnt(-11, -13, "@i WARNING: ")
		CALL prnt(-12, -13, "Internal error.")
		ro = 0
		GOTO oopshandle
	END IF
	IF eo = 53 THEN
		CALL prnt(-11, -13, "File " + trunc8$(f$) + " not")
		CALL prnt(-12, -13, "found.")
		ro = 1
		GOTO oopshandle
	END IF
	IF eo = 57 THEN
		CALL prnt(-11, -13, "I/O Error.")
		ro = 1
		GOTO oopshandle
	END IF
	IF eo = 61 THEN
		CALL prnt(-11, -13, "This disk is full. Try")
		CALL prnt(-12, -13, "another one.")
		ro = 1
		GOTO oopshandle
	END IF
	IF eo = 62 THEN
		CALL prnt(-11, -13, "File " + trunc8$(f$) + " is")
		CALL prnt(-12, -13, "faulty.")
		ro = 1
		GOTO oopshandle
	END IF
	IF eo = 64 OR eo = 75 OR eo = 76 THEN
		ro = 0
		IF lo = 3 OR lo = 40 THEN
			prnt -11, -13, "Invalid filename"
			prnt -12, -13, "specified by the /F"
			prnt -13, -13, "command-line parameter."
			GOTO oopshandle
		ELSE
			prnt -11, -13, "Strange File Error:"
			prnt -12, -13, ".HLP, or .DAT files"
			prnt -13, -13, "are not present!"
			GOTO oopshandle
		END IF
	END IF
	IF eo = 67 THEN
		CALL prnt(-11, -13, "This disk is full. Try")
		CALL prnt(-12, -13, "another one.")
		ro = 1
		GOTO oopshandle
	END IF
	IF eo = 70 THEN
		CALL prnt(-11, -13, "Remove the write")
		CALL prnt(-12, -13, "protect tab from the")
		CALL prnt(-13, -13, "disk.")
		ro = 1
		GOTO oopshandle
	END IF
	IF eo = 71 THEN
		CALL prnt(-11, -13, "Check your disk drive.")
		ro = 1
		GOTO oopshandle
	END IF
  
	prnt 61, -256, "@ZFatal Unexplained Error!"
	ro = 2
	CALL prnt(-11, -13, "Please notify the author by")
	CALL prnt(-12, -13, "sending the code below to")
	CALL prnt(-13, -13, "kenperrine@@yahoo.com.")
	'ch$ = "3.60F-99," + STR$(eo) + "/" + STR$(lo)
	CALL prnt(-14, -13, "CODE: " + ch$)
	LINE (50, 148)-(270, 194), 0, BF
	LINE (50, 148)-(270, 194), 2, B
	LINE (52, 150)-(268, 192), 2, B
	' prnt -19, -256, "@Z -- The Address -- "
	'CALL prnt(-21, -1, "Kenneth Perrine")
	CALL prnt(-22, -1, "Thank-you!")
	'CALL prnt(-23, -1, "Tacoma, WA  98403")
oopshandle:
	IF ro = 1 THEN GOTO rsyes
	CALL prnt(-16, -13, "Press <ESC> to exit.")
	GOTO oopsloop
rsyes:
	CALL prnt(-15, -13, "Press <ENTER> to retry,")
	CALL prnt(-16, -13, "   or <ESC> to quit.")
oopsloop:
	a$ = INKEY$
	IF a$ = "" THEN GOTO oopsloop
	IF a$ = CHR$(13) AND ro = 1 THEN
		ro = 0
		PUT (29, 59), sc, PSET
		'ERASE s9
		RESUME
	END IF
	IF a$ <> CHR$(27) THEN bsound 600, 1 * (-s): GOTO oopsloop
	IF eo <> 7 THEN PUT (29, 59), sc, PSET
	SCREEN 0
	WIDTH 80
	CLS
	IF ro <> 2 THEN i = timing(2): END
replacement:
	PRINT "If you would like a working replacement for Mathtest, please"
	PRINT "send an e-mail with the following information:": PRINT
	PRINT "  * Your e-mail address (must be able to receive file attachments)"
	PRINT "  * The code: "; ch$
	PRINT
	PRINT "Send this to...": PRINT : c = 10: GOSUB address
	PRINT
	PRINT "Press the <ESC> key to exit."
	WHILE INKEY$ <> "": WEND
	DO
	LOOP WHILE INKEY$ <> CHR$(27)
	i = timing(2)
	END

