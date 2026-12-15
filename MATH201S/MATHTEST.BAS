'***************************************
'**                                   **
'**          M A T H T E S T          **
'**                                   **
'**           Version 2.01            **
'**                                   **
'**        By Kenneth Perrine         **
'**                                   **
'** Copyright (C) 1991, BOCC Software **
'**                                   **
'***************************************
'
'THIS PROGRAM IS NOT TO BE VIEWED IN ANY FORM (PRINTED, ON-SCREEN, ETC.)
'WITHOUT WRITTEN PERMISSION FROM BOCC SOFTWARE!
'
initialization:
1  defint a-z
	on error goto preoops
	randomize timer
	screen 0
	width 80
	cls
	locate ,,0
	dim SHARED s1(716),s2(880),s3(240),s9(2998)
	dim SHARED s6(630),s7(890),s8(500)
	dim SHARED cl(94),el(77),cc(94,9),ec(77,9),temp(9)
	dim SHARED rc(110),rt(7),ex(113),ts(34),tl(447)
	dim SHARED va(34),vb(34),vc(35),vd(58),ve(69),vf(98),vg(132),vh(50),vi(74)
	dim SHARED vj(72),vk(38),vl(78),vm(72),vn(34),vo(34),vp(50),vq(50),vr(50)
	dim SHARED vs(50),vt(27),vu(27),vv(14),vw(39),vx(9),vy(18),vz(44),v1(90)
	dim SHARED v2(197),v3(366),v4(36),v5(56),v6(88)
	dim SHARED sc(8001),hl(9),mi$(6)
variables:
	a=0:ap=0:bq=0:c=0:ci=0:cn=0:cp=0:cs=0:d=0:di=0:dj=0:dl=0:dr=0:eo=0:ft=0
	gl=0:hm=0:hp=0:hx=0:i=0:iu=0:j=0:ln=0:lo=0:ls=0:lt=0:l1=0:l2=0:l3=0:mde=0
	ms=0:na=0:nb=0:nc=0:nr=0:n1=0:n2=0:n3=0:o=0:oh=0:op=0:os=0:o2=0:o3=0:pf=0
	p1=0:p2=0:qa=0:qm=0:qn=0:qs=0:r=0:s=0:sc=0:sl=0:sp=0:sq=0:ss=0:sx=0:sy=0
	t=0:ti=0:tn=0:tr=0:tu=0:u=0:uc=0:ud=0:x=0:x1=0:x2=0:y=0:yh=0:zx=0
	t!=0:tc!=0:a$="":ah$="":an$="":bh$="":ch$="":ns$="":ta$="":ds$="D0001"
variabinit:
	play"mb"
	s=-1:sl=32767:o2=0:o3=0:sp=2:ga=0:mt=0
	gosub plead
finalsetup:
	screen 1
	color 0,0,0
bocctitl:
2  line (0,0)-(7,7),3,bf
	get (0,0)-(7,7),hl
	bload"mathtest.dat",varptr(s1(0))
	line (0,0)-(7,7),0,bf
bocctitl2:
	line(0,0)-(319,199),2,b
	put(12,110),s9
	put(106,12),s1
	put(88,48),s2
	put(111,84),s3
	t!=int(timer)
	gosub readinpc
3  on error goto oops
	eo=0
	f$="MATHTEST.CFG"
	open f$ for input as #1
	if eo=253 then eo=0:os=0:goto jmpovrli
	input #1,os
	close #1
jmpovrli:
	f$=""
	while int(timer)<t!+4
		a$=inkey$
		if a$<>"" then goto titlclr
	wend
titlclr:
	n1=160
	for i=160 to 0 step -10
		line(i,0)-(i-10,199),0,bf
		line(n1,0)-(n1+10,199),0,bf
		n1=n1+10:for d=1 to os:next d
	next i
	if os=0 then goto nospeed
begin:
4  qs=1:sq=1
	line(0,0)-(7,199),1,bf
	line(0,0)-(90,20),1,bf
	line(230,0)-(319,20),1,bf
	line(313,0)-(319,199),1,bf
	line(0,193)-(319,199),1,bf
	line(0,173)-(319,166),1,bf
	line(91,1)-(91,21),2
	line-(8,21),2
	line-(8,165),2
	line(8,192)-(8,174),2
	line-(312,174),2
	line(231,21)-(312,21),2
	put(96,0),tl
	call prnt(45,-1,"By Kenneth Perrine",0)
	call prnt(54,-1,"and Thomas Stein",0)
	call prnt(30,-1,"Version 2.01",0)
	call prnt(144,-1,"Press F1 anytime for help.",0)
	call prnt(154,-1,"Copyright (C) 1991, BOCC Software",0)
	call prnt(176,10,"Press",0)
	call prnt(176,-1,"I for The Information Screen, or",0)
	call prnt(184,-1,"K for The SpeedKeys Practice Program",0)
	line(88,140)-(230,140),3
	put(40,50),ts
	put(272,50),ts
	x1=145:x2=146
	for i=1 to 30
		put(x1,109),rc
		for d=1 to 60*os
			a$=inkey$
			if a$="I" or a$="i" then goto demo
			if a$="K" or a$="k" then goto speedkey
			if right$(a$,1)=";" then gosub help:a$=""
			if a$=chr$(27) then goto quit
			if a$=chr$(16) then gosub speedcontrol:a$=""
			if a$=chr$(5) then error(2)        'Force Error Test
			if a$=chr$(6) then gosub frespc
			if a$=chr$(1) then gosub autospeed:a$=""
			if a$=" " then goto scrn2:
		next d
		put(x1,109),rc
		swap x1,x2
	next i
	for y=109 to 1 step -3
		put(145,y),rc
		put(150+int(rnd(1)*6)+1,y+26),rt
		for d=1 to 160*os:next d
		a$=inkey$
		if a$="I" or a$="i" then goto demo
		if a$="K" or a$="k" then goto speedkey
		if right$(a$,1)=";" then gosub help:a$=""
		if a$=chr$(27) then goto quit
		if a$=" " then goto scrn2:
		put(145,y),rc
	next y
	put(145,1),ex
	color 4
	for i=1 to 50
		if s then sound int(rnd(1)*50)+39,.1 else sound sl,.1
		if s then sound 0,.08 else sound sl,.08
		if s then sound int(rnd(1)*50)+39,.08 else sound sl,.08
	next i
	x=150:y=20:ft=19
	color 0
testexplode:
	if x<22 then x=22
	for i=1 to 6
		if i=1 then put(x,y),vx,pset
		if i=2 then put(x-2,y-2),vy,pset
		if i=3 then put(x-6,y-4),vz,pset
		if i=4 then put(x-10,y-7),v1,pset
		if i=5 then put(x-16,y-14),v2,pset
		if i=6 then
			put(x-22,y-20),v3,pset
			get(x+2,y+20)-(x+12,y+20),sc
			put(x+2,y+32),sc,pset
			get(x+5,y+17)-(x+10,y+17),sc
			put(x+5,y+33),sc,pset
		end if
		for d=1 to 5
			if s then sound 39,.08 else sound sl,.08
			if s then sound 0,.1 else sound sl,.1
			if s then sound int(rnd(1)*100)+39,.08 else sound sl,.08
		next d
	next i
	if ft=5 then ft=0:goto notherprob
	if ft=19 then ft=0:goto scrn2 else goto retfromexp
scrn2:
5  gosub scflash
	call prnt(192,-1,"Press ESC to exit, or K for SpeedKeys",0)
	x1=160
	for x=160 to 0 step -8
		line(x,0)-(x-8,190),1,bf
		line(x1,0)-(x1+8,190),1,bf
		for d=1 to 18*os:next d
		x1=x1+8
	next x
	line(0,0)-(319,190),1,bf
s1:
6  qs=1:sq=5
	line(0,0)-(319,190),2,b
	line(1,1)-(318,189),2,b
	line(90,8)-(230,46),0,bf
	line(90,8)-(230,46),2,b
	line(89,7)-(231,47),2,b
	put(96,14),tl,pset
	line(19,54)-(299,183),0,bf
	line(19,54)-(299,183),2,b
	line(20,55)-(298,182),2,b
	line(20,8)-(33,46),0,bf
	line(20,8)-(33,46),2,b
	line(19,7)-(34,47),2,b
	put(23,11),ts
	line(295,8)-(283,46),0,bf
	line(295,8)-(283,46),2,b
	line(296,7)-(282,47),2,b
	put(286,11),ts
	o=10
	call prnt(61,-1,"  MATHTEST MAIN MENU  ",0)
	mi$(0)=" Addition ":s1(0)=78
	mi$(1)=" Subtraction ":s1(1)=s1(0)+o
	mi$(2)=" Multiplication ":s1(2)=s1(1)+o
	mi$(3)=" Division ":s1(3)=s1(2)+o
	mi$(4)=" Mixed Addition and Subtraction ":s1(4)=s1(3)+o
	mi$(5)=" Mixed Multiplication and Division ":s1(5)=s1(4)+o
	mi$(6)=" Mixed Operations ":s1(6)=s1(5)+o
	for i=0 to 6
		r=s1(i)
		call prnt(r,-1,mi$(i),0)
	next i
	call prnt(160,30,"Use > and ? to highlight, €:; to select.",0)
	call prnt(172,-1,"Press I for the Information Screen",0)
	hp=0
menuloop:
	a$=inkey$:if a$<>"" then goto menuloop
	r=s1(hp)
	for c=48 to 268 step 8
		put(c,r),hl,xor
	next c
menuloop2:
	t!=timer:tc!=t!
menuloop2a:
	a$=inkey$
	if a$="" then
		tc!=timer
		if tc!-t!>10 then goto neat2ndtitle
		goto menuloop2a
	end if
	a=0
	oh=hp
	if a$="K" or a$="k" then goto speedkey
	if a$="I" or a$="i" then goto demo
	if right$(a$,1)=";" then gosub help:a$="":goto menuloop2
	if a$=chr$(27) then goto quit
	if a$=chr$(13) then mde=hp:goto aftmenu
	if a$=chr$(16) then gosub speedcontrol:goto menuloop2
	if a$=chr$(5) then error(2)        'Force Error Test
	if a$=chr$(1) then gosub autospeed:a$="":goto menuloop2
	if len(a$)=2 then a=asc(right$(a$,1))
	if a>70 and a<74 then hp=hp-1:goto menuok
	if a>78 and a<82 then hp=hp+1:goto menuok
	if s then sound 600,1 else sound sl,1
	goto menuloop2
menuok:
	if hp<0 then hp=6
	if hp>6 then hp=0
	r=s1(oh)
	for c=48 to 268 step 8
		put(c,r),hl,xor
	next c
	goto menuloop
aftmenu:
7  line(20,55)-(298,182),0,bf:sq=6
	line(20,55)-(298,182),2,b
	call prnt(61,-1,mi$(mde),1)
	call prnt(172,-1,"Press B to go back.",0)
	call prnt(78,-1,"Select your speed: ",0)
	call prnt(88,-1,"1 is the fastest, 9 is the slowest.",0)
s2:
	call prnt(78,216," '",0)
s2loop:
	a$=inkey$:if a$="" then goto s2loop
	if a$="S" or a$="s" then goto speedkey
	if right$(a$,1)=";" then gosub help:a$="":goto s2loop
	if a$="K" or a$="k" then goto speedkey
	if a$=chr$(27) then goto quit
	if a$="B" or a$="b" then goto s1
	if a$<"1" or a$>"9" then sound 600,1*(-s):goto s2loop
	call prnt(78,216," "+a$+" ",0)
	sp=val(a$):sp=sp+int(sp*.4)
	call prnt(104,-1,"Do you want sound? ",0)
	call prnt(114,-1,"Enter Y or N.",0)
s3:
	call prnt(104,224," '",0)
s3loop:
	a$=inkey$:if a$="" then goto s3loop
	if a$="S" or a$="s" then goto speedkey
	if a$=chr$(13) then goto scrn3
	if right$(a$,1)=";" then gosub help:a$="":goto s3loop
	if a$=chr$(27) then goto quit
	if a$="B" or a$="b" then line(224,104)-(244,113),0,bf:goto s2
	if a$="K" or a$="k" then goto speedkey
	if a$<>"Y" and a$<>"y" and a$<>"N" and a$<>"n" then sound 600,1*(-s):_
		goto s3loop
	if a$="Y" or a$="y" then s=-1 else s=0
scrn3:
8  line (0,0)-(319,6),1,bf:sq=7
	line (313,0)-(319,199),1,bf
	line (319,192)-(0,199),1,bf
	line (6,199)-(0,0),1,bf
	line(7,7)-(312,191),2,b
	line(8,8)-(311,192),2,b
	line(9,9)-(310,190),0,bf
	call prnt(18,-1,mi$(mde),1)
	call prnt(34,-1,"Select numbers 1 through 4 for the level",0)
	call prnt(44,-1,"of difficulty, and select 5 or 6 if you want",0)
	call prnt(54,20,"those options.  Pressing <€:;> will continue.",0)
	line(20,65)-(300,65),1
	call prnt(68,30,"6 1. Beginner",0)
	call prnt(78,30,"6 2. Basic",0)
	call prnt(88,30,"6 3. Hard",0)
	call prnt(98,30,"6 4. Harder",0)
	line(20,109)-(300,109),2
	call prnt(112,30,"2 5. Use negative numbers",0)
	call prnt(122,30,"2 6. Solve problems in vertical form.",0)
	call prnt(173,-1,"Press ESC to exit, M for the menu, or",0)
	call prnt(182,-1,"K for The SpeedKeys Program.",0)
	if cs=0 then cs=2
	call prnt(58+(10*cs),30,"8",0)
	if o2 then call prnt(112,30,"4",0)
	if o3 then call prnt(122,30,"4",0)
s4loop:
	a$=inkey$
	if a$="" then goto s4loop
	if right$(a$,1)=";" then gosub help:a$="":goto s4loop
	if a$="5" then
		o2=not o2
		if o2 then call prnt(112,30,"4",0):goto s4loop
		if not o2 then call prnt(112,30,"2",0):goto s4loop
	end if
	if a$="6" then
		o3=not o3
		if o3 then call prnt(122,30,"4",0):goto s4loop
		if not o3 then call prnt(122,30,"2",0):goto s4loop
	end if
	if a$=chr$(13) then goto s4okay
	if a$=chr$(6) then gosub frespc
	if a$="M" or a$="m" then goto scrn2
	if a$="K" or a$="k" then goto speedkey
	if a$=chr$(27) then goto quit
	if a$>"4" or a$<"1" then sound 600,1*(-s):goto s4loop
	a=val(a$)
	call prnt(cs*10+58,30,"6",0)
	cs=a
	call prnt(cs*10+58,30,"8",0)
	goto s4loop
s4okay:
	goto skipovrnc
neatclear:
	for i=0 to 198 step 3
		line (0,i)-(319,i),0
		for d=1 to 60*os:next d
	next i
	for i=199 to 1 step -3
		line (0,i)-(319,i),0
		for d=1 to 60*os:next d
	next i
	for i=2 to 198 step 3
		line (0,i)-(319,i),0
		for d=1 to 60*os:next d
	next i:a=fre(a$)
	return
skipovrnc:
9  gosub neatclear:call prnt(0,0,"Prepare for the TEST!",0):sq=8
	restore databank1
	play"mf"
	for i=1 to 15
		if i=1 then put(156,80),ts,pset
		if i=12 then put(156,80),v4,pset
		if i=13 then put(155,80),v5,pset
		if i=14 then put(155,81),v6,pset
		read p1,p2
		for j=1 to 4
			if s then sound p1,.5 else sound sl,.5
			if s then sound p2,.5 else sound sl,.5
		next j
	a$=inkey$:if right$(a$,1)=";" then gosub help:a$=""
	if a$<>"" then goto readyforaction
	next i
databank1:
	data 130,261,130,261,130,293,116,311,116,311,116,261,116,261,103,369,103
	data 369,103,369,103,369,98,392,98,392,98,392,98,392
readyforaction:
10 sc=0:ms=0:gl=10:tu=0:qs=2:ga=1:mt=0
	gosub scflash
	play"mb"
notherprob:
	line (0,0)-(319,199),0,bf:a=fre(a$)
	line (0,0)-(319,199),2,b
	line (1,1)-(318,198),2,b
	line (3,3)-(316,196),1,b
	call prnt(-24,-1,"Press <ESC> to exit.",0)
generate:
11 if cs=1 then qa=5:qm=5:qn=9
	if cs=2 then qa=12:qm=9:qn=9
	if cs=3 then qa=100:qm=100:qn=10
	if cs=4 then qa=1000:qm=100:qn=100
	na=int(rnd(1)*2)+1:nb=int(rnd(1)*2)+1
	di=int(rnd(1)*2)+1:dj=int(rnd(1)*2)+1
	if mde=6 and dj>1 then goto multanddiv
addandsub:
	if mde=0 or mde=1 or mde=4 or mde=6 then
		n1=int(rnd(1)*qa):if o2 and na=2 then n1=(-n1)
		n2=int(rnd(1)*qa):if o2 and nb=2 then n2=(-n2)
		n3=n1+n2
		op=0
		if mde=1 or (mde=4 and di=2) or (mde=6 and di=2) then
			swap n3,n1
			op=1
		end if
		goto gendone
	end if
multanddiv:
	if mde=2 or mde=3 or mde=5 or mde=6 then
		n1=int(rnd(1)*qm):if o2 and na=2 then n1=(-n1)
		n2=int(rnd(1)*qn):if o2 and nb=2 then n2=(-n2)
		n3=n1*n2
		op=2
		if mde=3 or (mde=5 and di=1) or (mde=6 and di=1) then
			swap n3,n1
			op=3
chkdivzero:
12       if n2=0 then
				n1=int(rnd(1)*qm)
				n2=int(rnd(1)*qn)
				n1=n3*n2
				goto chkdivzero
			end if
		end if
		goto gendone
	end if
gendone:
	ns$="":sq=9
	if op=0 then call prnt(10,14,"Add.",0)
	if op=1 then call prnt(10,14,"Subtract.",0)
	if op=2 then call prnt(10,14,"Multiply.",0)
	if op=3 then call prnt(10,14,"Divide.",0)
	call prnt(30,-1,"TIME:",0)
	c=0
	for i=15 to 25 step 2
		call prnt(60,-(i),str$(c),0)
		line(i*8+3,54)-(i*8+3,58),1
		c=c+1
	next i
	line (122,41)-(204,53),3,b
	line (123,42)-(203-mt*16,52),2,bf
	if o3 then goto format2
	nr=80:nc=110:u=1
	if cs=1 or cs=2 then nc=nc+6
bildnextf1:
13 if u=1 then n=n1 else if u=2 then n=n2 else if u=3 then n=n3
	if n<>abs(n) then pf=1 else pf=2
	for i=pf to len(str$(n))
		a$=mid$(str$(n),i,1)
		if u=3 then t=15:gosub makenumstr:goto skipovraddf1
		t=val(a$):if a$="-" then t=16
		gosub makenumstr
	next i
	ns$=ns$+chr$(32)
	if u=1 then
		if op=0 then t=13 else if op=1 then t=14
		if op=2 then t=11 else if op=3 then t=10
		gosub makenumstr
		ns$=ns$+chr$(32)
	end if
	if u=2 then t=12:gosub makenumstr:ns$=ns$+chr$(32)
	u=u+1
	if u<4 then goto bildnextf1
skipovraddf1:
	gosub bignumbers
	ur=nr
	dr=1:sx=nc-8:sy=nr
	goto answer
format2:
	nr=80:nc=150:u=1
	if op=3 then goto format2div
	if op=0 or op=2 and o2=0 then if n2>n1 then swap n2,n1
	if n1<>abs(n1) then p1=0 else p1=1
	if n2<>abs(n2) then p2=0 else p2=1
	if n3<>abs(n3) then hp=0 else hp=1
	l1=len(str$(n1))-p1:l2=len(str$(n2))-p2:l3=len(str$(n3))-hp
	if l1>=l2 and l1>=l3 then ln=l1
	if l2>=l1 and l2>=l3 then ln=l2
	if l3>=l1 and l3>=l2 then ln=l3
	ln=ln+1
bildnextf2:
14 nc=150:ns=150
	ns$=""
	if u=1 then n=n1 else if u=2 then n=n2
	ls=len(str$(n))-1
	if n<>abs(n) then ls=ls+1
	ap=ln-ls
	for i=0 to ap
		if u=2 and i=0 then
			if op=0 then t=13 else if op=1 then t=14
			if op=2 then t=11 else if op=3 then t=10
			gosub makenumstr
			goto skipovrsp2
		end if
		ns$=ns$+chr$(32)
skipovrsp2:
	next i
	p1=1:hp=0:if n<>abs(n) then p1=0
	for i=1 to ls+hp
		a$=mid$(str$(n),i+p1,1)
		t=val(a$):if a$="-" then t=16
		gosub makenumstr
	next i
	gosub bignumbers
	nr=nr+20
	if u=2 then
		line(ns,nr)-(ns+len(ns$)*8,nr),3
		line(ns,nr+1)-(ns+len(ns$)*8,nr+1),3
		nr=nr+4
	end if
	u=u+1
	if u<3 then goto bildnextf2
	if op=2 then
		lt=len(str$(n3))-1
		nc=nc-lt*8:sx=nc:ns$="_":gosub bignumbers:dr=1:sy=nr
		goto answer
	end if
	lt=nc-7:ns$="_":nc=lt:gosub bignumbers
	dr=-1:sx=lt:sy=nr
	goto answer
format2div:
15 nc=130:rn=nr:cn=nc
	l1=len(str$(n1))-1
	if n2<>abs(n2) then p2=0 else p2=1
	l2=len(str$(n2))-p2
	l3=len(str$(n3))-1
	nr=nr+22:u=1
format2divb:
	if u=1 then n=n2 else if u=2 then n=n1
	if n<>abs(n) then pf=1 else pf=2
	for i=pf to len(str$(n))
		a$=mid$(str$(n),i,1)
		t=val(a$):if a$="-" then t=16
		gosub makenumstr
	next i
	if u=1 then ns$=ns$+chr$(32)+chr$(32)
	u=u+1
	if u<3 then goto format2divb
	gosub bignumbers
	nr=nr-22:ns$=""
	ns$="_"
	lt=nc:nc=lt-len(str$(n3))*8+8
	gosub bignumbers
	x=l2*7+cn+7:y=rn+18
	line(x,y)-(x,y+18),3:line(x+1,y)-(x+1,y+18),3
	line(x,y)-(lt,y),3:line(x,y+1)-(lt,y+1),3
	dr=1:sx=lt-8*len(str$(n3))+8:sy=nr
answer:
16 while inkey$<>""
	wend
	cp=0:ln=len(str$(n3))-1:ta$="":ti=5-mt:d=3:x=203-mt*16:cn=0:hm=0:ud=16:tn=0
	y=0:if o3=0 and n3<>abs(n3) then ln=ln+1
anskeyipt:
	a$=inkey$
	ns$=""
	cn=cn+1
	if cn=d then hm=hm+1:cn=0
	if hm=sp*3*os then hm=0:line(x,42)-(x,52),0:x=x-1:ud=ud-1
	if ud=0 then ud=16:sound 800,.1*(-s):sound 1000,.1*(-s):sound 800,.1*(-s):_
		ti=ti-1
	if ti=0 then goto ranoutoftime
	if a$=chr$(27) then goto quit
	if right$(a$,1)=";" then gosub help:a$=""
	if a$=chr$(13) then an$=ta$:goto checkinp
	if a$=chr$(17) then
		if s then sound 400,1
		if ga=2 then ga=1 else ga=2
		a$=""
	end if
	if a$=chr$(20) then y=1
	if a$=chr$(11) and y=1 then y=0:gosub tomandken
	if a$=chr$(16) then gosub speedcontrol:goto anskeyipt
	if a$=chr$(8) then gosub ansbcksp
	if a$="" then goto anskeyipt
	if a$="-" and ta$="" then
		if op=3 and o2 and o3 then
			zx=sx-8:tn=not tn
			if tn then line(zx,nr+2)-(zx+5,nr+3),3,b
			if not tn then line(zx,nr+2)-(zx+5,nr+3),0,b
			goto anskeyipt
		end if
		if o2 and o3 then
			zx=150:tn=not tn
			if tn then line(zx,nr+2)-(zx+5,nr+3),3,b
			if not tn then line(zx,nr+2)-(zx+5,nr+3),0,b
			goto anskeyipt
		end if
		ta$="-":t=16
		line((cp*8)*dr+sx,sy+14)-((cp*8)*dr+sx+7,sy+15),0,b
		nc=oc
		goto skipovransprt
	end if
	if a$<chr$(48) or a$>chr$(57) then sound 100,.1*(-s):goto anskeyipt
	if cp=ln then goto anskeyipt
	ta$=ta$+a$
	line((cp*8)*dr+sx,sy+14)-((cp*8)*dr+sx+7,sy+15),0,b
	t=val(a$)
skipovransprt:
	nc=(cp*8)*dr+sx:nr=sy
	gosub makenumstr:gosub bignumbers
	sound 0,.1*(-s):cp=cp+1
	line((cp*8)*dr+sx,sy+14)-((cp*8)*dr+sx+7,sy+15),3,b
	goto anskeyipt
ansbcksp:
17 if ta$="" then sound 100,.1*(-s):goto anskeyipt
	line((cp*8)*dr+sx,sy+14)-((cp*8)*dr+sx+7,sy+15),0,b
	bl=len(ta$)
	ta$=left$(ta$,bl-1)
	cp=cp-1:sound 0,.1*(-s)
	line((cp*8)*dr+sx,sy)-((cp*8)*dr+sx+7,sy+16),0,bf
	line((cp*8)*dr+sx,sy+14)-((cp*8)*dr+sx+7,sy+15),3,b
	goto anskeyipt
checkinp:
	if ta$="" then goto didntanswr
	ln=len(an$)
	if ln=1 then goto skipovrrvrs
	if dr<>-1 then goto skipovrrvrs
	ah$=""
	for i=ln to 1 step -1
		a$=mid$(an$,i,1):ah$=ah$+a$
	next i
	an$=ah$
skipovrrvrs:
18 if o2 and o3 and tn then an$="-"+an$
	d=val(an$)
	on op+1 goto pluschk,minuschk,multchk,divchk
pluschk:
	if n1+n2=d then goto correct
	goto wrong
minuschk:
	if n1-n2=d then goto correct
	goto wrong
multchk:
	if n1*n2=d then goto correct
	goto wrong
divchk:
	if n1/n2=d then goto correct
	goto wrong
didntanswr:
wrong:
	play"mf"
	for i=200 to 38 step -1
		if s then sound i,.1 else sound sl,.1
	next i
	play"mb"
	call prnt(-19,-1,"Incorrect answer!",0)
	goto rdo
understand:
19 get(14,18)-(306,92),sc
	call putdialog(14,18,306,92,"Why This One Was Wrong")
	call prnt(-5,-1,"You answered this problem from left",0)
	call prnt(-6,-1,"to right, not right to left.  When solving",0)
	call prnt(-7,-1,"vertical addition and subtraction problems,",0)
	call prnt(-8,-1,"work out the "+chr$(34)+"one's"+chr$(34)+" or "+chr$(34)+"unit's"+chr$(34)+" digit",0)
	call prnt(-9,-1,"first.  Then, move on to the "+chr$(34)+"ten's"+chr$(34)+" digit.",0)
	call prnt(80,-1,"Press any key to continue.",0)
	while inkey$="":wend
	put(14,18),sc,pset
	goto rotloop
ranoutoftime:
	play"mf"
	line(123,42)-(123,52),0
	for i=1 to 3
		if s then sound 120,4 else sound sl,4
		sound sl,2
	next i
	play"mb"
	call prnt(-19,-1,"You ran out of time...",0)
rdo:
20 if n3<>abs(n3) then a$=" " else a$=""
	call prnt(-21,-1,"The correct answer was"+a$+str$(n3)+".",0)
	call prnt(-22,-1,"Press <ENTER> to continue.",0)
	if (op=0 or op=1) and o3 and len(an$)>1 and tu=0 then
		ln=len(an$)
		a$=""
		for i=ln to 1 step -1
			b$=mid$(an$,i,1)
			if b$<>"-" then a$=a$+b$
		next i
		ln=val(a$):if val(an$)<>abs(val(an$)) then ln=-(ln)
		if ln=n3 then tu=1:goto understand
	end if
	while inkey$<>""
	wend
rotloop:
	a$=inkey$
	if a$="" then goto rotloop
	if right$(a$,1)=";" then gosub help:a$="":goto rotloop
	if a$=chr$(27) then goto quit
	if a$<>chr$(13) then sound 600,1*(-s):goto rotloop
	goto notherprob
correct:
21 call prnt(-20,-1,"Correct!!!",0)
	call prnt(-21,-1,"Prepare to pass the test...",0)
	play"mf"
	for i=1 to 3
		if s then sound 700,1 else sound sl,1
		if s then sound 800,1 else sound sl,1
		if s then sound 900,1 else sound sl,1
	next i
	if s then sound 500,2 else sound sl,1
	play"mb"
	for n1=1 to 4
	for d=1 to 10000:next d
	if n1=1 then line(0,0)-(160,100),0,bf
	if n1=2 then line(160,100)-(319,199),0,bf
	if n1=3 then line(0,100)-(160,199),0,bf
	if n1=4 then line(160,0)-(319,100),0,bf
	next n1
	if ga=2 then goto gametwo
	line (0,161)-(319,190),1,bf
	line (0,190)-(319,190),2
	call prnt(-25,-1,"Score:"+str$(sc)+" - Misses:"+str$(ms),0)
	y=130:tr=0:dl=3
	put(145,y),rc,pset
	while inkey$<>""
	wend
animtest:
22 sq=10
	for x=1 to 200 step int(rnd(1)*7)+2
		put(x,2),ts
		for d=1 to dl
			if os>2 then for n1=1 to (os-2)*1000:next n1
			a$=inkey$
			if a$=chr$(27) then goto quit
			if right$(a$,1)=";" then gosub help:a$=""
			if a$<>"" and tr=0 then
				tr=1
				if s then sound 300,.2 else sound sl,.2
				if s then sound 200,.1 else sound sl,.1
			end if
			if y<24 and x>148 and x<160 then goto gotthetest
			if y<5 then goto nope
			if tr=1 then y=y-3
			if y<130 then put(145,y+3),rc:put(150+int(rnd(1)*6)+1,y+26),rt
			if y=130 then put(145,y),rc,pset
			if y<130 then put(145,y),rc
			if y=130 then put(145,y),rc,pset
		next d
		put(x,2),ts:next x
	goto didntget
nope:
23 ms=ms+1
	play"mf"
	for t!=.1 to .9 step .1
		if s then sound 100,t! else sound sl,t!
		if s then sound 200,.1 else sound sl,.1
		if s then sound 0,.1 else sound sl,.1
	next t!
	play"mb"
	goto notherprob
didntget:
	ms=ms+1
	for i=600 to 1000 step 100:if s then sound i,2 else sound sl,2
	next i
	if s then sound 100,5 else sound sl,5
	call prnt(-11,-1," Missed... ",1)
	t!=timer
	while timer<t!+2
	wend
	goto notherprob
gotthetest:
24 ss=1:gosub scflash
	sc=sc+1:tr=x-8
	put(145,y),rc
	put(tr,1),ex
	color 8
	for i=1 to 10
		if s then sound int(rnd(1)*70)+39,.1 else sound sl,.1
		if s then sound 0,.08 else sound sl,.08
		x=int(rnd(1)*4)-2:y=int(rnd(1)*3)+1
		put(tr+x,1+y),ex:if s then sound int(rnd(1)*50)+39,.08 else _
			sound sl,.08
		put(tr+x,1+y),ex
	if s then sound int(rnd(1)*80)+39,.1 else sound sl,.1
	j=160-i*14
	if j<34 then j=34
	line(150,j)-(180,j+14),0,bf
	next i
	color 0
	line(130,0)-(190,50),0,bf
	j=int(rnd(1)*5)+1
	on j goto effect1,effect2,effect3,effect4,effect5
effect5:
25 play"mf"
	for i=12 to 1 step -1
		put(156,2),ts:gosub effect5sup
		if s then sound 400,.04 else sound sl,.04
		put(156,2),ts
		put(154,2),ts:gosub effect5sup
		if s then sound 400,.04 else sound sl,.04
		put(154,2),ts
	next i
	put(156,2),ts
	play"mb"
	if s then sound 400,.8 else sound sl,.8
	if s then sound 200,.8 else sound sl,.8
	if s then sound 500,.8 else sound sl,.8
	if s then sound 700,.8 else sound sl,.8
	if s then sound 1000,1 else sound sl,1
	put(156,2),ts
	x=162
	for x1=150 to 0 step -6
		put(x,2),vb:put(x1,2),va
		for d=1 to 1000:next d
		put(x,2),vb:put(x1,2),va
		x=x+6:if x>310 then goto finalgotit
	next x1
	goto finalgotit
effect5sup:
	for d=1 to i
		sound sl,.1
	next d
	if s then sound 400,.01 else sound sl,.01
	return
effect4:
26 for i=100 to 1000 step 10
		if i=100 then put(156,2),ts,pset
		if i=330 then put(156,2),v4,pset
		if i=550 then put(155,2),v5,pset
		if i=780 then put(155,2),v6,pset
		x=int(rnd(1)*100):x=x-50
		if s then sound i+x,.08 else sound sl,.08
		if s then sound 0,.1 else sound sl,.1
	next i
	goto finalgotit
effect3:
27 restore databanke3
	play"mf"
	for i=1 to 8
		read x,y
		for j=1 to 2
			if i=1 then put(x,y),ts
			if i=2 then put(x,y),vh
			if i=3 then put(x,y),vi
			if i=4 then put(x,y),vj
			if i=5 then put(x,y),vk
			if i=6 then put(x,y),vl
			if i=7 then put(x,y),vm
			if i=8 then put(x,y),vn
			if j=1 then
				sound sl,1.5
				if s then sound 1000-i*100,.5 else sound sl,.5
				if s then sound 100-i*2,.6 else sound sl,.6
			end if
		next j
	next i
	for i=66 to 159-vn(1) step 8
		put(168,i),vn,pset
		line(168,i-8)-(176,i-1),0,bf
		sound sl,2
		if s then sound 200-i,.09 else sound sl,.09
	next i
	play"mb"
	put(168,i),vn,xor
	put(168,136),vn,pset
	put(164,161),vt,pset
	x=167:y=i+8
	goto testexplode
databanke3:
	data 156,2,156,5,156,9,158,18,160,30,162,36,165,48,168,58
effect2:
28 for m=1 to 3
		for i=1 to 11
			for j=1 to 2
				if i=1 or i=7 or i=11 then put(156,2),ts
				if i=2 or i=6 then put(156,2),vo
				if i=3 or i=5 then put(156,2),vp
				if i=4 then put(156,2),vp
				if i=8 or i=10 then put(152,2),vr
				if i=9 then put(150,2),vs
				if j=1 then
					play"mf"
					sound sl,.1
				end if
			next j
			play"mb"
			if s then sound i*100,.05 else sound sl,.05
			if s then sound 0,.1 else sound sl,.1
		next i
	next m
	x=150:y=20
	goto testexplode
effect1:
29 put(156,2),ts,pset
	n1=1:cn=1:p1=1000
	play"mf"
	for i=2 to 74 step 2
		if n1=1 then put(156,i),ts,pset
		if n1=2 then put(156,i),vc,pset
		if n1=3 then put(155,i),vd,pset
		if n1=4 then put(155,i),ve,pset
		if n1=5 then put(155,i),vf,pset
		if n1=6 then put(154,i),vg,pset
		line(154,i-2)-(165,i-1),0,b
		if s then sound p1,.7 else sound sl,.7
		p1=p1-10
		cn=cn+1
		if cn=6 then cn=0:n1=n1+1
	next i
	play"mb"
	for i=76 to 159-vg(1) step 2
		put(154,i),vg,pset
		line(154,i-2)-(165,i-1),0,b
		if s then sound p1,.03 else sound sl,.03
		p1=p1-10:next i
	put(151,161),vt,pset
	y1=i-2:play"mb"
	for d=1 to i/2
	if s then sound int(rnd(1)*100)+39,.05 else sound sl,.05
	if s then sound 0,.08 else sound sl,.08
		get(154,y1)-(166,158),sc
		for j=1 to 5
			n2=int(rnd(1)*2)+1-1
			x=145+int(rnd(1)*10)+1+n2*4
			y=142+int(rnd(1)*10)+1+n2*4
			if n2=1 then put(x,y),vv else put(x,y),vw
		next j
		if d=5 then put(151,161),vu,pset
		put(154,y1+2),sc,pset
	next d
	put(136,140),v3,pset
	goto retfromexp
gametwo:
	data 0,130,70,172,132,162,202,175,251,134,264,92,290,92,290,42,280,24,267,0
	play"mb":sq=14
	restore gametwo
	read x,y
	pset(x,y),1
	for i=1 to 9
		read x,y
		line-(x,y),1
	next i
	line(272,128)-(310,166),1,b
	call prnt(-25,-1,"Score:"+str$(sc)+" - Misses:"+str$(ms),0)
	call prnt(130,274,"Shots",0)
	ns$="":t=ti:gosub makenumstr:nc=287:nr=143:gosub bignumbers
	line(0,190)-(319,190),1
	paint(319,0),chr$(&hcc)+chr$(&h44),1
	line(270,91)-(289,70),2,bf:line(272,69)-(287,69),2
	line(271,71)-(288,90),0,b:line(274,73)-(285,76),0,b
	line(274,79)-(277,82),0,b:line(279,79)-(285,82),0,b
	line(279,85)-(285,85),0:line(279,87)-(285,87),0:line(274,85)-(276,87),0,bf
	data 253,61,200,0,246,68,121,0,245,73,0,0,244,77,0,48,244,82,0,96,245,87
	data 48,144,249,95,171,152
	for i=0 to 27
		read x:s2(i)=x
	next i
	n1=3:n2=3:gosub gunplot:gosub randotest
	x1=x:x2=y:gosub randotest:gosub setcourse:ft=12
gametwol:
	put(t!,ti!),ts
	for p2=1 to p1*os
		a$=inkey$
		if right$(a$,1)=";" then gosub help:a$=""
		if right$(a$,1)=chr$(72) then
			if n1=0 then goto gametwosk
			n2=0:gosub gunplot
			n1=n1-1:n2=3:gosub gunplot
		end if
		if right$(a$,1)=chr$(80) then
			if n1=6 then goto gametwosk
			n2=0:gosub gunplot
			n1=n1+1:n2=3:gosub gunplot
		end if
gametwosk:
		if a$=chr$(27) then goto quit
		if a$=" " then goto gametwosh
	next p2
	if ft=0 then call prnt(3,172," Time Up! ",1):goto failedgame2
	put(t!,ti!),ts
	i=i+1:t!=t!+xi!:ti!=ti!+yi!
	if i=j then x1=x:x2=y:gosub randotest:gosub setcourse:ft=ft-1
	goto gametwol
gametwosh:
	l3=s2((n1*4)+2):n3=s2((n1*4)+3)
	put(t!,ti!),ts
	line(l1,l2)-(l3,n3),1
	sound 1000,1*(-s):sound 800,1*(-s):sound 1000,1*(-s):sound 1200,1*(-s)
	a=int(t!):c=int(ti!)
	put(a,c),ts,pset
	x1=l1:x2=l2:x=l3:y=n3
	gosub setcourse
gametwoch:
	i=i+1:t!=t!+xi!:ti!=ti!+yi!
	if t!>a and t!<a+8 and ti!>c+8 and ti!<c+20 then sc=sc+1:goto game2got
	if i<j then goto gametwoch
	ti=ti-1:line(287,143)-(295,159),0,bf
	line(l1,l2)-(l3,n3),0:gosub gunplot
	ns$="":t=ti:gosub makenumstr:nc=287:nr=143:gosub bignumbers
	line(a,c)-(a+8,c+32),0,bf
	x1=a:x2=c:gosub randotest:gosub setcourse
	if ti=0 then ms=ms+1:put(t!,ti!),ts:goto failedgame2
	goto gametwol
randotest:
	zx=180-gl*2:if zx<40 then zx=40
	if zx<120 then i=0 else i=1
	x=int(rnd(1)*zx)+6:y=int(rnd(1)*94)+1:p1=int(rnd(1)*4)+i
	return
setcourse:
	sx=x-x1:sy=y-x2
	j=abs(sx):if abs(sy)>j then j=abs(sy)
	if j>0 then xi!=sx/j:yi!=sy/j
	t!=x1+.5:ti!=x2+.5
	i=0:return
gunplot:
	l1=s2(n1*4):l2=s2((n1*4)+1)
	line(269,80)-(l1,l2),n2:line(269,79)-(l1,l2-1),n2:line(269,81)-(l1,l2+1),n2
	return
failedgame2:
	put(t!,ti!),ts
	x1=int(t!):x2=int(ti!):x=270:y=54:gosub setcourse
failedgamel:
	put(t!,ti!),ts
	for d=1 to 200*os:next d
	put(t!,ti!),ts
	i=i+1:t!=t!+xi!:ti!=ti!+yi!
	if i<>j then goto failedgamel
	x=272:y=82:ft=5:goto testexplode
game2got:
	ss=1:gosub scflash:ss=0:line(l1,l2)-(l3,n3),0
	ft=0:x=int(t!):y=int(ti!)
	goto testexplode
retfromexp:
	ss=1:gosub scflash
	goto finalgotit
finalgotit:
	ss=0
	for y=0 to 175 step 25
	line(0,y)-(319,y+25),0,bf
	for d=1 to 3000:next d
	next y
	if sc=gl then goto goal
song1:
	data 523,0,523,0,587,0,587,0,659,0,659,0,783,0,783,0,783,0,659,0,783,0
	data 783,0,783,0
song2:
	data 261,130,261,130,329,116,329,116,349,110,349,110,392,98,261,130,261,130
song3:
	data 440,174,440,174,493,196,493,196,523,220,523,220,523,220,493,146,440
	data 174,440,174,493,196,493,196,523,164,523,164,523,164
playsong:
30 line(0,0)-(319,199),0,bf
	line(4,4)-(319,199),1,b:line(5,5)-(318,198),1,b
	line(0,0)-(315,195),2,b:line(1,1)-(314,194),2,b
	call prnt(-3,-1," You Got the Test!! ",1)
	call prnt(50,-1,"** Scoreboard: **",0)
	call prnt(65,-1,"Score:"+str$(sc),0)
	call prnt(75,-1,"Misses:"+str$(ms),0)
	call prnt(85,-1,"Goal:"+str$(gl),0)
	line(50,60)-(270,98),2,b
	call prnt(-24,-1,"Press <ESC> to quit.",0)
	call prnt(-22,-1,"Press <ENTER> to go on.",0)
	play"mf":sq=11
	n1=int(rnd(1)*3)+1
	if n1=1 then restore song1:ln=13
	if n1=2 then restore song2:ln=9
	if n1=3 then restore song3:ln=15
	for i=1 to ln
		read p1,p2
		for j=1 to 3
			if s then sound p1,.5 else sound sl,.5
			if s then sound p2,.5 else sound sl,.5
		next j
	a$=inkey$
	if a$<>"" then play"mb":goto gottink
	next i
	play"mb"
gottstlp:
	a$=inkey$:if a$="" then goto gottstlp
gottink:
	if a$=chr$(13) then goto notherprob
	if right$(a$,1)=";" then gosub help:a$="":goto gottstlp
	if a$=chr$(27) then goto quit
	sound 600,1*(-s):goto gottstlp
goal:
31 data 261,130,261,130,196,130,261,130,261,130,293,130
	data 293,130,392,130,392,130,0,0,440,98,440,98,349,98
	data 349,98,440,98,440,98,523,130,523,130,523,130
	data 32767,32767,293,174,293,174,246,174,246,174,293,174,293,174
	data 261,164,261,164,261,146,261,146,261,164,261,164
	restore goal
	play"mb":ln=19:c=1:sq=12:if gl=60 then ln=32
	for i=1 to ln
		read p1,p2
		for j=1 to 3
			if s then sound p1,.5 else sound sl,.5
			if s then sound p2,.5 else sound sl,.5
		next j
		if i=20 then
			call prnt(10,-1," C O N G R A T U L A T I O N S ! ",1)
			call prnt(30,-1,"You have beaten Mathtest.",0)
		end if
		if i<20 then color c:c=c+1 else color 0
		if c=16 then c=1
	next i
	play"mb"
	color 0
	if gl=60 then goto wonmathtest
	n1=1:n2=2:n3=3
	gosub goalborder
	call prnt(-24,-1,"Press <ESC> to exit.",0)
	call prnt(20,-1," Congratulations! ",1)
	call prnt(40,-1,"Your score has reached your goal of",0)
	call prnt(54,-1,str$(gl)+" points.",0)
	call prnt(170,-1,"Press <ENTER> to continue...",0)
	gl=gl+10:if gl=30 or gl=50 then mt=mt+1
	if ga=1 then ga=2 else if ga=2 then ga=1
	if ga=2 then
		call prnt(80,-1,"You will be shooting the "+chr$(34)+"TEST"+chr$(34),0)
		call prnt(90,-1,"from a hillside using the up and down",0)
		call prnt(100,-1,"arrow keys to aim the blaster and the",0)
		call prnt(110,-1,"space bar to fire. The amount of time",0)
		call prnt(120,-1,"it takes for you to answer the problems",0)
		call prnt(130,-1,"is how many shots you have. You must",0)
		call prnt(140,-1,"shoot the 'E' or the 'S' on the "+chr$(34)+"TEST"+_
			chr$(34)+".",0)
		call prnt(150,-1,"Good luck!",0)
	end if
	if ga=1 then
		call prnt(100,-1,"You will be launching the rocket at",0)
		call prnt(110,-1,"the "+chr$(34)+"TEST"+chr$(34)+".",0)
	end if
goalloop:
	n1=n1+1:n2=n2+1:n3=n3+1
	if n1>3 then n1=1 else if n2>3 then n2=1 else if n3>3 then n3=1
	gosub goalborder
	a$=inkey$
	if a$=chr$(27) then goto quit
	if a$<>chr$(13) then goto goalloop
	goto notherprob
goalborder:
	line(0,0)-(319,199),n1,b:line(1,1)-(318,198),n2,b:line(2,2)-(317,197),n3,b
	line(3,3)-(316,196),n1,b:line(4,4)-(315,195),n2,b:line(5,5)-(314,194),n3,b
	for d=1 to 1000*os:next d
	return
wonmathtest:
	line(0,0)-(319,199),1,b
	line(2,2)-(317,197),2,b
	call prnt(60,-1,"Your score has reached 60 points.",0)
	call prnt(70,-1,"That means that you have officialy",0)
	call prnt(80,-1,"won Mathtest. Good job!",0)
	call prnt(90,-1,"From now on, when you are answering",0)
	call prnt(100,-1,"a math problem, you can press CTRL-Q",0)
	call prnt(110,-1,"to switch the game when you",0)
	call prnt(120,-1,"successfully answer math problems.",0)
	call prnt(140,-1,"Remember, there's room for improvement.",0)
	call prnt(150,-1,"Next time, try a harder type of math",0)
	call prnt(160,-1,"problem, or increase the speed.",0)
	call prnt(180,-1," Press any key... ",1)
	while inkey$<>""
	wend
	while inkey$=""
	wend
	gosub neatclear:goto scrn2

makenumstr:
	if t=1 then ns$=ns$+"T"
	if t=2 then ns$=ns$+"V"
	if t=3 then ns$=ns$+"X"
	if t=4 then ns$=ns$+"Z"
	if t=5 then ns$=ns$+"\"
	if t=6 then ns$=ns$+"^"
	if t=7 then ns$=ns$+"`"
	if t=8 then ns$=ns$+"b"
	if t=9 then ns$=ns$+"d"
	if t=0 then ns$=ns$+"f"
	if t=10 then ns$=ns$+"h"
	if t=11 then ns$=ns$+"j"
	if t=12 then ns$=ns$+"l"
	if t=13 then ns$=ns$+"+"
	if t=14 then ns$=ns$+"-"
	if t=15 then ns$=ns$+"_"
	if t=16 then ns$=ns$+"|"
	return

bignumbers:
	uc=0
	for iu=1 to len(ns$)
		ci=asc(mid$(ns$,iu,1))
		if ci=32 then nc=nc+7:goto bgnbsp
		if ci=asc("|") then
			line(nc,nr+2)-(nc+5,nr+2),3:line(nc,nr+3)-(nc+5,nr+3),3
			nc=nc+7:goto bgnbsp
		end if
		if ci=asc("+") or ci=asc("-") then
			line(nc,nr+7)-(nc+5,nr+7),3
			line(nc,nr+8)-(nc+5,nr+8),3
			if ci=asc("-") then goto plusnend
			line(nc+2,nr+4)-(nc+2,nr+11),3
			line(nc+3,nr+4)-(nc+3,nr+11),3
plusnend:
			nc=nc+7
			goto bgnbsp
		end if
		if ci=asc("_") then
			if uc=0 then uc=nc
			line(nc,nr+14)-(nc+7,nr+14),3
			line(nc,nr+15)-(nc+7,nr+15),3
			goto plusnend
		end if
		p1=nr:p2=nc
		call prnt(p1,p2,chr$(ci),2)
		nr=nr+8
		ci=ci+1
		p1=nr:p2=nc
		call prnt(p1,p2,chr$(ci),2)
		nr=nr-8
		nc=nc+8
bgnbsp:
	next iu
	return

scflash:
	if ss=0 then dl=250*os else dl=14
	if ss=2 then dl=200*os
	color 8:for d=1 to dl
	if ss=1 then
		if s then sound 40+d,.1 else sound sl,.1
		if s then sound 0,.1 else sound sl,.1
	end if
	next d
	color 7:for d=1 to dl
	if ss=1 then
		if s then sound int(rnd(1)*100)+40,.1 else sound sl,.1
		if s then sound 0,.1 else sound sl,.1
	end if
	next d
	color 15:for d=1 to dl
	if ss=1 then
		if s then sound 40+d,.1 else sound sl,.1
		if s then sound 0,.1 else sound sl,.1
	end if
	next d
	if ss=0 then line(0,0)-(319,199),0,bf
	color 7:for d=1 to dl
	if ss=1 then if s then sound 40,.1:sound 0,.1 else sound sl,.1:sound sl,.1
	next d
	color 8:for d=1 to dl
	if ss=1 then if s then sound 60-d,.1:sound 0,.1 else sound sl,.1:_
		sound sl,.1
	next d
	color 0:return

speedcontrol:
	get(50,28)-(270,166),sc:if os>10 then os=1
	call putdialog(50,28,270,166,"Program Speed")
	call prnt(50,-1,"This adjusts the speed",0)
	call prnt(59,-1,"of the program, so it will",0)
	call prnt(68,-1,"be compatible with faster",0)
	call prnt(77,-1,"or slower computers.",0)
	call prnt(90,111,"< ",2):call prnt(90,202,"= ",2)
	line(109,89)-(210,98),3,b:line(119,89)-(200,98),3,b
	call prnt(99,97,"min.",0):call prnt(99,202,"max.",0)
	a$=string$(os,"&"):qy=os
	call prnt(90,120,a$,2)
	call prnt(112,-1,"Use the arrow keys to adjust",0)
	call prnt(121,-1,"the delay value.  The minimum",0)
	call prnt(130,-1,"delay speeds up the program,",0)
	call prnt(139,-1,"and the maximum delay slows it",0)
	call prnt(148,-1,"down. Press <ENTER> when done.",0)
spcnlp:
	a$=inkey$
	if a$="" then goto spcnlp
	if a$=chr$(27) then os=qy:goto retfromspcn
	ah$=right$(a$,1)
	if ah$=chr$(80) or ah$=chr$(75) then goto spcnmin
	if ah$=chr$(72) or ah$=chr$(77) then goto spcnmax
	if a$<>chr$(13) then sound 600,1*(-s):goto spcnlp
	gosub writecfg:qy=0:goto retfromspcn
spcnmin:
	if os=1 then sound 600,1*(-s):goto spcnlp
	line(os*8+112,90)-(os*8+119,97),0,bf
	os=os-1:goto spcnlp
spcnmax:
	if os=10 then sound 600,1*(-s):goto spcnlp
	yx=os*8+120:call prnt(90,yx,"&"+chr$(200),2)
	os=os+1:goto spcnlp
writecfg:
	open "MATHTEST.CFG" for output as #1
	print #1,os
	close #1
	return
retfromspcn:
	put(50,28),sc,pset:return

nospeed:
37 os=0
	call prnt(0,-1,"Before you can begin using Mathtest, you",0)
	call prnt(9,-1,"need to let Mathtest find out how fast",0)
	call prnt(18,-1,"your system runs. Press <ENTER> now.",0)
	call prnt(170,-1,"Note that on the main menu you can press",0)
	call prnt(179,-1,"<CTRL-A> to run this option again, or",0)
	call prnt(188,-1,"<CTRL-P> to manually adjust the speed.",0)
	gosub autospeed
	if os<>0 then line(0,0)-(319,199),0,bf:goto begin
	line(0,0)-(319,199),0,bf
	call prnt(0,-1,"You must have Mathtest configure its",0)
	call prnt(9,-1,"operating speed. If you want to, you",0)
	call prnt(18,-1,"can press <CTRL-P> to manually configure",0)
	call prnt(27,-1,"the speed. Otherwise, press <ESC>.",0)
nospeedl:
	a$=inkey$:if a$="" then goto nospeedl
	if a$=chr$(16) then os=1:gosub speedcontrol:gosub neatclear:run
	if a$<>chr$(27) then sound 600,1:goto nospeedl
	goto quitforgood

autospeed:
	get(50,28)-(270,166),sc
	call putdialog(50,28,270,166,"Automatic Speed Selector")
	call prnt(50,-1,"This automatically adjusts",0)
	call prnt(59,-1,"the speed of Mathtest so it",0)
	call prnt(68,-1,"will run properly on faster",0)
	call prnt(77,-1,"or slower computers.",0)
autospeedis:
	line(99,89)-(221,99),3,b
	call prnt(103,-1,"   Test: 0   ",0)
	call prnt(116,-1,"To start the automatic",0)
	call prnt(125,-1,"system speed selector,",0)
	call prnt(134,-1,"press <ENTER>.  Otherwise,",0)
	call prnt(143,-1,"press <ESC> to close",0)
	call prnt(152,-1,"this window.",0)
autospeedl1:
	a$=inkey$:if a$="" then goto autospeedl1
	if a$=chr$(27) then goto retfromautosp
	if a$<>chr$(13) then sound 600,1*(-s):goto autospeedl1
	line(53,116)-(267,163),0,bf
	call prnt(128,-1," Please wait... ",1)
	for n=1 to 10
		line(100,90)-(220,98),0,bf
		call prnt(103,-1,"  Test:"+str$(n)+"  ",0)
		t!=fix(timer)
autospeedl2:
		t1!=fix(timer)
		if t1!<fix(t!)+1 then goto autospeedl2
		t!=fix(timer)
		for n1=100 to 220
			line(n1,90)-(n1,98),2
			for n2=1 to 570*n
			next n2
		next n1
		t1!=fix(timer)
		n3=(t1!-t!)*100
		if n3>=100 then sound 400,1*(-s):goto autospeedot
	next n
	line(53,116)-(267,163),0,bf
	call prnt(116,-1,"Your computer is too",0)
	call prnt(125,-1,"fast! Slow down your",0)
	call prnt(134,-1,"system and start the",0)
	call prnt(143,-1,"automatic speed selector",0)
	call prnt(152,-1,"again. Press any key.",0)
	while inkey$<>"":wend
	while inkey$="":wend
	line(53,116)-(267,163),0,bf
	os=10
	goto autospeedis
autospeedot:
	os=n
	call prnt(128,-1,"Saving information...",0)
	gosub writecfg
retfromautosp:
	put(50,28),sc,pset
	n=fre(a$)
	return

frespc:
	a=fre(a$)
	get(110,80)-(210,110),sc
	call putdialog(110,80,210,110,"Free Bytes")
	call prnt(96,-1,str$(fre(0)),0)
	while inkey$=""
	wend
	put(110,80),sc,pset
	return

help:
32 get(0,0)-(319,199),sc
	call putdialog(0,0,319,199,"Help"):line(0,187)-(319,187),3
	a=fre(a$)     'Housecleaning
	f$="MATHTEST.HLP"
	open f$ for input as #1
helpimport:
	line input #1,ch$
	bh$=left$(ch$,3)
	if bh$="**H" then
		ah$=right$(ch$,len(ch$)-3)
		h=val(ah$)
		if h=sq then yh=16:goto helpscreen
	end if
	if eof(1) then goto helperror
	goto helpimport
helperror:
	put(0,0),sc,pset:if s then sound 400,3
	call putdialog(70,60,250,140,"Help Data Error")
	call prnt(80,-1,"File MATHTEST.HLP is",0)
	call prnt(90,-1,"faulty. Help cannot be",0)
	call prnt(100,-1,"invoked on this screen.",0)
	call prnt(114,-1,"Press <ESC>.",0)
	while inkey$<>chr$(27)
	wend
	put(0,0),sc,pset:goto helpret
helpscreen:
	line input #1,ch$:if len(ch$)>255 then sound 400,2
	if left$(ch$,3)="**H" then goto helpnxtjh
	hx=10:ah$=""
	if len(ch$)<3 then yh=yh+9:goto helpscreen
	for iu=1 to len(ch$)
		if yh=178 then goto helpnxtscr
retfrmhnsr:
		bh$=mid$(ch$,iu,1)
		hx=hx+cl(asc(bh$)-32)+1:ah$=ah$+bh$
		if iu=len(ch$) then
			if mid$(ah$,1,1)=" " then ah$=right$(ah$,len(ah$)-1)
			call prnt(yh,10,ah$,0):yh=yh+9:hx=10:ah$=""
			goto helpscreen
		end if
		if hx>310 then
helpsc2il1:
			bh$=mid$(ch$,iu,1)
			if bh$<>" " then iu=iu-1:ah$=left$(ah$,len(ah$)-1):goto helpsc2il1
			if mid$(ah$,1,1)=" " then ah$=right$(ah$,len(ah$)-1)
			call prnt(yh,10,ah$,0):yh=yh+9:hx=10:ah$=""
		end if
	next iu
	goto helpscreen
helpnxtjh:
	call prnt(189,-1,"Press: <ESC>",0)
helpendlp:
	a$=inkey$:if a$="" then goto helpendlp
	if a$=chr$(27) then goto helpret
	if right$(a$,1)=";" and sq<>3 then goto helponhelp
	goto helpendlp
helpnxtscr:
	call prnt(189,-1,"Press: <PG DN> or <ESC>.",0)
helpnxtscr1:
	a$=inkey$:if a$="" then goto helpnxtscr1
	if a$=chr$(13) or right$(a$,1)="Q" then
		line(10,16)-(316,186),0,bf:line(10,188)-(316,197),0,bf
		yh=16:goto retfrmhnsr
	end if
	if a$=chr$(27) then goto helpret
helponhelp:
	if right$(a$,1)=";" and sq<>3 then
		put(0,0),sc,pset
		bq=sq:sq=3:close #1
		gosub help
		sq=bq:goto helpret
	end if
	goto helpnxtscr1
helpret:
	put(0,0),sc,pset
	close #1
	ah$="":bh$="":ch$="":f$="":a=fre(a$)  'Housecleaning
	return

neat2ndtitle:
	gosub neatclear:sq=1
	put(96,70),tl,pset:line(0,0)-(319,1),2,b
	call prnt(-24,0,"Press",0)
	call prnt(-24,-1,"I for The Information Screen, or",0)
	call prnt(-25,-1,"K for The SpeedKeys Practice Program",0)
	t!=timer:tc!=t!
n2tlp:
	a$=inkey$
	tc!=timer
	if tc!-t!>6 then gosub neatclear:goto begin
	if a$="I" or a$="i" then goto demo
	if right$(a$,1)=";" then gosub help:a$=""
	if a$="K" or a$="k" then goto speedkey
	if a$<>"" then goto scrn2
	goto n2tlp

demo:
33 gosub neatclear:sq=4
	line(0,0)-(319,199),2,b:line(1,1)-(318,198),2,b
	line(4,4)-(315,195),1,b:line(6,6)-(313,193),1,b
	line(90,0)-(230,6),0,bf:put(96,0),tl,pset
	call prnt(30,-1," The Information Screen ",1)
	f$="MATHTEST.HLP"
	open f$ for input as #1
demoloop1:
	line input #1,ch$
	if ch$<>"**H15" then goto demoloop1
	line input #1,ch$
	call prnt(-24,-1,"Press any key to continue...",0)
	for i=1 to 3
		if i=1 or i=2 then n1=14 else n1=12
		for j=1 to n1
			input #1,x:line input #1,ch$
			call prnt(x,-1,ch$,0)
		next j
demoloop3:
		a$=inkey$:if a$="" then goto demoloop3
		if a$=chr$(27) then close:line(0,0)-(319,199),0,bf:goto begin
		line(7,48)-(312,183),0,bf
	next i
	close:line(0,0)-(319,199),0,bf:goto begin

speedkey:
34 line(0,0)-(319,199),0,bf:sq=2:x1=0
	line(0,0)-(319,199),2,b
	line(1,1)-(318,198),2,b
	line(4,4)-(315,195),1,b
	call prnt(10,-1," The Speedkeys Practice Program ",1)
	call prnt(30,-1,"The object of this program is to let users",0)
	call prnt(39,-1,"get used to the numbers on the keyboard.",0)
	t=1
	for i=60 to 240 step 20
		line(i,70)-(i+20,90),1,b
		line(i+1,71)-(i+19,89),2,b
		ns$=""
		gosub makenumstr
		nc=i+7
		nr=72
		gosub bignumbers
		ss=2
		t=t+1:if t>9 then t=0
	next i
	line (150,100)-(168,118),1,bf
	get (150,100)-(168,118),s9
	line (150,100)-(168,118),0,bf
spkylp:
	line(6,98)-(313,149),0,bf
	if x1=0 then goto newkeygame
	call prnt(48,-1,"  Best time so far:"+str$(x1)+" seconds.  ",0)
newkeygame:
	call prnt(188,-1,"Press ESC to exit SpeedKeys",0)
	call prnt(100,-1,"When a box flashes, press the number key",0)
	call prnt(109,-1,"as fast as you can. You will have 12 chances.",0)
	call prnt(129,-1," Press any key to start!! ",1)
skbkl:
	a$=inkey$:if a$="" then goto skbkl
	if right$(a$,1)=";" then gosub help:a$="":goto skbkl
	if a$=chr$(27) then goto exspeedkey
	ms=0
	t!=timer
	line(60,175)-(200,184),0,bf
	call prnt(165,60,"Misses: "+str$(ms)+" ",0)
	line(6,98)-(313,149),0,bf
	for i=1 to 12
skgklp:
		a$=inkey$:if a$<>"" then goto skgklp
		sound 800,1
		call prnt(155,60,"Chance: "+str$(i)+" ",0)
		a=int(rnd(1)*10)+1
		x2=40+a*20
		if a=10 then a=0
jllop:
		put(x2+1,71),s9,xor
		for n2=1 to 50*os:next n2
		a$=inkey$
		if a$=chr$(27) then goto exspeedkey
		if a$<>"" then if asc(a$)=a+48 then goto gotitrt
		if a$<>"" then if asc(a$)>=48 and asc(a$)=<57 then goto skwrong
		put(x2+1,71),s9,xor
		goto jllop
skwrong:
		color 4
		play"mb"
		sound 100,4
		play"mf"
		color 0
		ms=ms+1
		call prnt(165,60,"Misses: "+str$(ms)+" ",0)
		for d=1 to 5
			for n2=1 to 5000*os:next n2
			sound 100,2
		next d
		for d=100 to 40 step -1
			sound 0,.1:sound d,.2
		next d
		put(x2+1,71),s9,xor
		goto sknxt
gotitrt:
		play"o3mb<g16>c8"
		gosub scflash
		put(x2+1,71),s9,xor
sknxt:
	next i
	call prnt(175,60,"Time:"+str$(int(timer-t!))+" seconds.",0)
	if timer-t!<x1 then x1=timer-t!:play "mfo3<g32>c32e32g16e32g16"
	if x1=0 then x1=timer-t!
	play"mb"
	if ms=0 then for i=100 to 1200 step 10:sound i,.1:sound i-50,.1:next i
	goto spkylp
exspeedkey:
	ss=0
	line (0,0)-(319,199),0,bf:a=fre(a$)
	goto begin

quit:
35 line(0,0)-(319,199),0,bf:sq=13:a=fre(a$)  'Housecleaning
	line(0,0)-(319,199),1,b
	line(1,1)-(318,198),1,b
	line(4,4)-(315,195),2,b
	call prnt(-2,-1," Quit Screen ",1)
	call prnt(28,-1,"These are your options.",0)
	call prnt(42,-1,"Type in the number of the option that",0)
	call prnt(52,-1,"you want to select.",0)
	call prnt(-24,-1,"Press <ESC> to exit Mathtest",0)
	if qs<>1 then goto quitscrn2
	call prnt(72,80,"1. Restart Mathtest",0)
	call prnt(82,80,"2. <ESC> - Quit Mathtest",0)
quitscrnl1:
	a$=inkey$
	if a$="" then goto quitscrnl1
	if a$=chr$(27) or a$="2" then goto quitforgood
	if right$(a$,1)=";" then gosub help:a$="":goto quitscrnl1
	if a$<>"1" then sound 600,1*(-s):goto quitscrnl1
	line(0,0)-(319,199),0,bf:goto begin
quitscrn2:
	call prnt(72,80,"1. Go to the Main Menu",0)
	call prnt(82,80,"2. Restart game",0)
	call prnt(92,80,"3. Continue game",0)
	call prnt(102,80,"4. <ESC> - Quit Mathtest",0)
quitscrnl2:
	a$=inkey$
	if a$="" then goto quitscrnl2
	if a$=chr$(27) or a$="4" then goto quitforgood
	if a$="1" then goto scrn2
	if right$(a$,1)=";" then gosub help:a$="":goto quitscrnl2
	if a$="2" then goto s4okay
	if a$="3" then goto notherprob
	sound 600,1*(-s):goto quitscrnl2
quitforgood:
	line (0,0)-(319,199),0,bf:line (0,0)-(319,199),1,b:line (1,1)-(318,198),1,b
	line (3,3)-(316,196),1,b:put (20,17),s6:put (22,57),s7:put (220,7),s8
	line (3,90)-(316,90),1:line (0,92)-(319,93),1,b:line (3,95)-(316,95),1
	pset (3,91),0:pset (3,94),0:pset (316,91),0:pset (316,94),0
	call prnt(-14,-1,"This program is a User Supported Software",0)
	call prnt(-15,-1,"product, also known as Shareware. With",0)
	call prnt(-16,-1,"Shareware software, you can try it, keep it,",0)
	call prnt(-17,-1,"and freely copy and give it out to anyone.",0)
	call prnt(-19,-1,"But, if you continue to use the software,",0)
	call prnt(-20,-1,"you are expected to pay the author a",0)
	call prnt(-21,-1,"contribution or a registration fee.",0)
	call prnt(-22,-1,"User Supported Software is a great idea, and",0)
	call prnt(-23,-1,"it is up to you to keep it working.",0)
	call prnt(-25,-1," Press any key. ",1)
	while inkey$=""
	wend
	line (5,96)-(313,184),0,bf
	gosub plead
	end
plead:
	on error goto preoops
	screen 0
	width 80
	color 7,0
	cls
	b$="Ú"+string$(78,"Ä")+"·"
	locate 1,1:print b$;
	for i=2 to 24
		locate i,1:print "³";
		locate i,80:print "º";
	next i
	b$="Ô"+string$(78,"Í")+"¼"
	locate 25,1:print b$;
	a$=""
	a=fre(a$)
	f$="MATHTEST.HLP"
	open f$ for input as #1
pleadloop:
	line input #1,a$
	if a$<>"%%SH" then goto pleadloop
pleadloop3:
	input #1,n1:input #1,n2:line input #1,a$
	color n1,0
	call tcntr(n2,a$)
	if n2=8 then color 15,0:print:c=33:gosub address
	if n2=23 then goto pleadloop2
	goto pleadloop3
pleadloop2:
	close
	color 15,0
	call tcntr(24,"DISTRIBUTION NUMBER: "+ds$+"  --  Press any key.")
	color 7,0
	while inkey$=""
	wend
	cls
	return

sub tcntr(r,s$) STATIC
	ln=len(s$)
	c=41-(ln/2)
	locate r,c
	print s$;
end sub

end

readinpc:
36 restore databankpc
	for i=0 to 236
		read s3(i)
	next i
	return
databankpc:
	data 80,47,0,0,0,12,0,0,0,0,3084,12,0,0,0,3084
	data 12,0,0,0,3120,12,0,0,0,816,0,0,0,0,816,0
	data 0,0,2048,0,-16384,0,0,2048,-32768,-16384,0,0,10240,-32766,-16384,0
	data 0,10240,-32766,131,768,0,-24576,-32758,131,12,48,-24576,42,160,13056,3
	data -22528,558,160,48,0,-18432,682,-32544,2572,16298,-18180,2744,-32608,-22528,-32598,-253
	data 11192,-32638,10760,-20565,192,-4097,-32638,-22014,-5205,-3841,16128,-32565,-30176,-1478,-1,-3841
	data 62,-21624,-16721,-125,255,58,-30198,-81,896,255,56,10914,-16470,224,63,56
	data -22006,-21,12524,60,192,-23936,-16470,-16241,60,240,-22006,-1345,-16244,252,252,10272
	data -21842,12300,252,204,-30200,-23638,240,1008,12,-30208,810,816,1008,12,-22016,3232
	data 819,1008,240,16128,0,780,1008,0,-256,252,771,3264,12480,-12541,-769,3840
	data 4032,-16192,-16381,-193,4092,3264,-3901,12291,3840,-1,-3904,-16336,12291,0,-1,255
	data 51,3075,-253,-256,16131,48,3843,252,-16384,-16321,-208,3075,0,-12544,195,12336
	data 3075,0,-16384,16128,-973,3075,0,-16384,-16321,48,-13312,0,-12544,195,48,-13312
	data 0,-16384,0,51,15360,0,-16129,-256,-16192,15360,-253,-15616,255,-4093,16128,252
	data -961,0,-16384,3072,-256,192,0,12288,768,255,0,0,0

address:
	locate csrlin,c:print "BOCC Software"
	locate csrlin,c:print "512 N. "+chr$(34)+"K"+chr$(34)+" st."
	locate csrlin,c:print "Tacoma, WA  98403":return

tomandken:
	get(80,80)-(240,120),sc
	call putdialog(80,80,240,120,"Hi Tom & Ken!")
	call prnt(95,-1,"Enter the password.",0)
	call prnt(105,-1,"Otherwise press <ESC>.",0)
	ch$="Njmmfs(t!Ijmm":x1=len(ch$):x2=1
tomandkenl:
	a$=inkey$:if a$="" then goto tomandkenl
	if a$=chr$(27) then goto tomandkenr
	if asc(a$)=asc(mid$(ch$,x2,1))-1 then x2=x2+1:if x2=x1+1 then sc=gl-1:goto_
		tomandkenr else goto tomandkenl
	x2=1:goto tomandkenl
tomandkenr:
	put(80,80),sc,pset:return

preoops:
	close
	screen 0
	width 80
	cls
	eo=err
	if eo=7 or eo=9 or eo=14 or eo=51 then
		print "This program has run out of memory.":goto preoopsl
	end if
	if eo=5 then
		print "This program requires a CGA card.":goto preoopsl
	end if
	if eo=52 or eo=53 or eo=54 or eo=62 or eo=71 then
		if f$="MATHTEST.HLP" then print f$;" is faulty!":goto preoopsl
		print "File MATHTEST.DAT cannot be found.  Disk error.":goto preoopsl
	end if
	rs=2:print "Fatal error!  Read next screen."
preoopsl:
	print:print "Press any key to return to system."
	while inkey$="":wend
	if rs=2 then ch$="2.01-91,"+str$(eo)+"/"+chr$(erl)+"p":cls:goto replacement
	cls:end

oops:
	close:a=fre(a$)    'Housecleaning
	eo=err:lo=erl
	if f$="MATHTEST.CFG" and lo=3 then eo=253:resume next
	if eo=52 then gosub neatclear:resume begin
	get(29,59)-(291,138),s9
	line(29,59)-(291,138),0,bf
	line(29,59)-(291,138),2,b
	line(31,61)-(289,136),2,b
	put(45,75),s3
	line(40,70)-(90,127),1,b
	line(33,63)-(287,69),3,bf
	line(33,70)-(39,71),3,b
	line(91,70)-(287,71),3,b
	call prnt(-9,-1,"Error!",1)
	if eo=7 then
		call prnt(-11,-13,"Out of memory.",0)
		ro=0
		goto oopshandle
	end if
	if eo=13 then
		call prnt(-11,-13,"File "+f$+" is",0)
		call prnt(-12,-13,"faulty.",0)
		ro=1
		goto oopshandle
	end if
	if eo=51 then
		call prnt(-11,-13," WARNING: ",1)
		call prnt(-12,-13,"Internal error.",0)
		ro=0
		goto oopshandle
	end if
	if eo=53 then
		call prnt(-11,-13,"File "+f$+" not",0)
		call prnt(-12,-13,"found.",0)
		ro=1
		goto oopshandle
	end if
	if eo=57 then
		call prnt(-11,-13,"I/O Error.",0)
		ro=1
		goto oopshandle
	end if
	if eo=61 then
		call prnt(-11,-13,"This disk is full. Try",0)
		call prnt(-12,-13,"another one.",0)
		ro=1
		goto oopshandle
	end if
	if eo=62 then
		call prnt(-11,-13,"File "+f$+" is",0)
		call prnt(-12,-13,"faulty.",0)
		ro=1
		goto oopshandle
	end if
	if eo=67 then
		call prnt(-11,-13,"This disk is full. Try",0)
		call prnt(-12,-13,"another one.",0)
		ro=1
		goto oopshandle
	end if
	if eo=70 then
		call prnt(-11,-13,"Remove the write",0)
		call prnt(-12,-13,"protect tab from the",0)
		call prnt(-13,-13,"disk.",0)
		ro=1
		goto oopshandle
	end if
	if eo=71 then
		call prnt(-11,-13,"Check your disk drive.",0)
		ro=1
		goto oopshandle
	end if
	call prnt(-9,-1,"Fatal Error!",1):ro=2
	call prnt(-11,-13,"Please notify BOCC by",0)
	call prnt(-12,-13,"sending the code below",0)
	call prnt(-13,-13,"to our address. Thanks.",0)
	ch$="2.01-91,"+str$(eo)+"/"+str$(lo)
	call prnt(-14,-13,"CODE: "+ch$,0)
	line(50,148)-(270,194),0,bf
	line(50,148)-(270,194),2,b
	line(52,150)-(268,192),2,b
	call prnt(-19,-1," -- Our Address -- ",1)
	call prnt(-21,-1,"BOCC Software",0)
	call prnt(-22,-1,"512 N. "+chr$(34)+"K"+chr$(34)+" St.",0)
	call prnt(-23,-1,"Tacoma, WA  98403",0)
oopshandle:
	if ro=1 then goto rsyes
	call prnt(-16,-13,"Press <ESC> to exit.",0)
	goto oopsloop
rsyes:
	call prnt(-15,-13,"Press <ENTER> to retry,",0)
	call prnt(-16,-13,"   or <ESC> to quit.",0)
oopsloop:
	a$=inkey$
	if a$="" then goto oopsloop
	if a$=chr$(13) and ro=1 then ro=0:put(29,59),s9,pset:resume
	if a$<>chr$(27) then sound 600,1*(-s):goto oopsloop
	put(29,59),s9,pset
	screen 0
	width 80
	cls
	if ro<>2 then end
replacement:
	print "If you would like a working replacement for Mathtest, send the"
	print "following:":print
	print "  * Your address"
	print "  * $3.00 for shipping and handling"
	print "  * The code: ";ch$
	print "  * The distribution number: ";ds$
	print "  * The format of the disk you want (5 1/4";chr$(34);" or 3 1/2";_
		chr$(34);")"
	print "Send this to...":print:c=10:gosub address
	locate 15,1:print "Press any key to exit."
	while inkey$="":wend
	end

sub putdialog(x1,y1,x2,y2,t$) STATIC
	line(x1,y1)-(x2,y2),0,bf
	line(x1,y1)-(x2-1,y2-1),3,b
	line(x1+1,y2)-(x2,y2),3
	line-(x2,y1+1),3
	line(x1,y1+10)-(x2-1,y1+10),3
	line(x1+11,y1)-(x1+11,y1+10),3
	call prnt(y1+2,x1+2,"€%",0)
	line(x1+11,y1)-(x2-1,y1+10),3,bf
	call prnt(y1+2,-1,t$,1)
end sub

sub prnt(r1,c,s$,sp) STATIC
	defint a-z
	r=r1:oc=c
	if sp=2 then goto extchr
	if c=-1 then gosub center
	if c<-1 then c=((-c)*8)-8
	if r<0 then r=((-r)*8)-8
	oc=c
	for ig=1 to len(s$)
		asci=asc(mid$(s$,ig,1))
		if asci=127 or asci=128 then gosub 1extchr:goto dwc1
		na=asci-32
		for jg=0 to 9
			temp(jg)=cc(na,jg)
		next jg
		if sp=1 then put(c,r),temp,preset:_
			line(c+cl(na),r)-(c+cl(na),r+7),3:goto dwc
		put(c,r),temp,pset:line(c+cl(na),r)-(c+cl(na),r+7),0
		dwc:
		c=c+cl(na)+1
dwc1:
	next ig
	goto back
1extchr:
	cm=asci
	ig=ig+1
	asci=asc(mid$(s$,ig,1))
	na=asci-32
	for jg=0 to 9
		temp(jg)=ec(na,jg)
	next jg
	if sp=1 then put(c,r),temp,preset:if cm=127 then _
		line(c+el(na),r)-(c+el(na),r+7),3:goto dwc3
	if sp=1 and cm=128 then goto dwc3
	put(c,r),temp,pset:if cm=127 then _
		line(c+el(na),r)-(c+el(na),r+7),0
dwc3:
	if cm=127 then c=c+el(na)+1
	if cm=128 then c=c+el(na)
	return
extchr:
	for ig=1 to len(s$)
		asci=asc(mid$(s$,ig,1))
		if asci=200 then goto back          'CHR$(200) used as end
		na=asci-32                          'mark for one-char $'s
		for jg=0 to 9
			temp(jg)=ec(na,jg)
		next jg
		put(c,r),temp,pset
exten:
		c=c+el(na)
	next ig
	goto back
center:
	gk=0
	for ig=1 to len(s$)
		asci=asc(mid$(s$,ig,1))
		na=asci-32
		gk=gk+cl(na)+1
	next ig
	if sp=3 then c=gk:goto back2
	c=160-(gk/2)
	return
back:
	r=r+8
	c=oc
back2:
end sub
