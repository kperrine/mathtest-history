; TIMINGM.ASM - Timer routines for Mathtest 3.0

.MODEL          LARGE,  C

NUMSPACES       EQU     32
NUMBYTES        EQU     64                      ; It's NUMSPACES * 2

_TEXT           SEGMENT byte public 'CODE'
		ASSUME  cs:_TEXT,ds:_TEXT

olddos8         DD      0
tick            DW      0
temptick        DW      0
sync            DW      0
sync2           DW      0
status          DW      0
tonetable       DB      NUMBYTES DUP (?)
durtable        DB      NUMBYTES DUP (?)
tonepos         DW      0
newspace        DW      0
numnotes        DW      0

tempdos8        PROC    far

		inc     cs:temptick
		jmp     cs:olddos8

tempdos8        ENDP

newdos8         PROC    far

		pushf
		push    ds
		push    ax

		push    cs
		pop     ds

		inc     tick
		inc     sync
		jmp     soundpcs

nosoundpcs:     cmp     sync,16
		jne     nocallbios

		mov     sync,0
		pop     ax
		pop     ds
		popf
		jmp     cs:olddos8

nocallbios:     mov     al,20h
		out     20h,al
		pop     ax
		pop     ds
		popf

		iret

soundpcs:       mov     sync2,0
		cmp     numnotes,0
		je      nosoundpcs

		push    bx
		push    cx

begincheck:     mov     bx,tonepos
		mov     cx,word ptr tonetable[bx]
		cmp     cx,0
		jne     newnote

		dec     word ptr durtable[bx]
		cmp     word ptr durtable[bx],0
		je      endnote
		pop     cx
		pop     bx
		jmp     nosoundpcs

endnote:        sub     numnotes,2
		cmp     numnotes,0
		jne     noshutoff
		mov     al,08h
		out     42h,al
		xor     al,al
		out     42h,al
noshutoff:      add     tonepos,2
		cmp     tonepos,NUMBYTES
		jne     realend
		mov     tonepos,0
realend:        ;cmp     numnotes,0
		;jne     begincheck
		pop     cx
		pop     bx
		jmp     soundpcs

newnote:        mov     al,cl
		out     42h,al
		mov     al,ch
		out     42h,al
		mov     word ptr tonetable[bx],0
		pop     cx
		pop     bx
		jmp     nosoundpcs

newdos8         ENDP

; *** ADDNOTE adds a note to the tone queue.  It is called by BSOUND and
;             BPLAY.  It waits until there is room if the queue is full.
;             Do NOT assign 0 for duration!
; void addnote (int precalc, int duration);
		public  addnote
addnote         PROC    far

		push    bp
		mov     bp,sp

		push    ds
		push    cs
		pop     ds
waitformore:    cmp     numnotes,NUMBYTES
		je      waitformore

		cmp     numnotes,0
		jne     noadjust

		;mov     al,0B6h
		;out     43h,al

		;mov     sync2,1
noadjust:       add     numnotes,2
		mov     bx,newspace
		mov     ax,word ptr [bp+6]
		mov     word ptr tonetable[bx],ax
		mov     ax,word ptr [bp+8]
		mov     word ptr durtable[bx],ax
		add     newspace,2
		cmp     newspace,NUMBYTES
		jne     okayfornow
		mov     newspace,0
okayfornow:     pop     ds
		mov     sp,bp
		pop     bp
		ret

addnote         ENDP

; *** CHECKNOTE returns how many notes are waiting in the queue.
; int checknote ();
		public  checknote
checknote       PROC    far

		mov     ax,cs:numnotes
		shr     ax,1
		ret

checknote       ENDP

; *** CLEARNOTE clears the note queue.  Do this as an initialization.
; void clearnote ();
		public  clearnote
clearnote       PROC    far

		push    ds
		push    cs
		pop     ds

		mov     tonepos,0
		mov     newspace,0
		mov     numnotes,0
		mov     sync2,0

		mov     al,0B6h
		out     43h,al
		mov     al,08h
		out     42h,al
		xor     al,al
		out     42h,al
		in      al,61h                          ; Turn on speaker
		or      al,03h
		out     61h,al

		pop     ds

		ret

clearnote       ENDP


; *** TIMING controls the BOCC timer interrupt handler.  Send 1 to turn it on,
;     2 to shut it off, 3 to cloar the counter, and any other value to just
;     return the counter value.
; int timing (int opt);
		public  timing
timing          PROC    far

		push    bp
		mov     bp,sp
		push    si
		push    di
		push    ds

		push    cs
		pop     ds

		cmp     word ptr [bp+6],1
		je      init
		cmp     word ptr [bp+6],2
		je      deinit
		cmp     word ptr [bp+6],3
		je      clear
		jmp     alldone

clear:          ; Fn. 3: Clear the tick counter

		mov     tick,0
		jmp     alldone

init:           ; Fn. 1: Set up interrupt handler

		cmp     status,0
		jne     alldone
		mov     status,1

		mov     sync,0
		mov     tick,0

		mov     ah,35h
		mov     al,8
		int     21h             ; ES:BX = olddos8
		mov     word ptr cs:olddos8,bx
		mov     word ptr cs:olddos8+2,es
		push    ds
		mov     ah,25h
		mov     al,8
		push    cs
		pop     ds
		push    ax
		xor     al,al
		out     40h,al
		mov     al,10h
		out     40h,al
		pop     ax

		mov     dx,offset newdos8
		int     21h
		pop     ds

		mov     al,0B6h
		out     43h,al
		mov     al,08h
		out     42h,al
		xor     al,al
		out     42h,al
		in      al,61h                          ; Turn on speaker
		or      al,03h
		out     61h,al

		jmp     alldone

deinit:         ; Fn. 2: Restore old interrupt handler

		cmp     status,1
		jne     alldone

		mov     status,0
		push    ds
		lds     dx,cs:olddos8
		mov     ah,25h
		mov     al,8

timingloop2:    cmp     cs:sync,0
		jne     timingloop2

		push    ax
		xor     al,al
		out     40h,al
		out     40h,al
		pop     ax

		int     21h
		pop     ds

		in      al,61h                          ; Turn off speaker
		and     al,0FCh
		out     61h,al

alldone:        mov     ax,tick
		pop     ds
		pop     di
		pop     si
		pop     bp
		ret

timing          ENDP

		END
