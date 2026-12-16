; MATHCGA.ASM - CGA routines for quickly putting CGA characters on the screen

		.MODEL  large,C

pointer         EQU     dword ptr [bp+6]
dest            EQU     dword ptr [bp+10]
inx             EQU     word ptr [bp+14]
wdth            EQU     word ptr [bp+16]

temp            EQU     byte ptr [bp-2]

y               EQU     word ptr [bp-2]
x               EQU     word ptr [bp-4]
rc              EQU     word ptr [bp-6]
sm              EQU     word ptr [bp-8]

		.CODE

; *** CLEARBUF clears a CGA graphics array
; void clearbuf (char _far *destptr);
clearbuf        PROC    far

		push    bp
		mov     bp,sp
		sub     sp,4
		push    di

		les     di,pointer
		mov     cx,word ptr es:[di]
		add     di,4
		add     cx,16
		cmp     cx,639
		jl      okay
		mov     cx,638
okay:           xor     al,al
		rep     stosb
		pop     di
		mov     sp,bp
		pop     bp

		ret

clearbuf        ENDP

; *** PLACEBUF puts CGA shapes into a CGA graphics array
; void placebuf (char _far *srcptr, char _far *destptr, int x);
placebuf        PROC    far

		push    bp
		mov     bp,sp
		sub     sp,16
		push    ds
		push    si
		push    di

		lds     si,pointer
		les     di,dest
		mov     bx,word ptr es:[di]     ;Width of dest buffer
		add     di,4
		test    bl,7
		jz      placebuf05
		add     bx,8
placebuf05:     shr     bx,1
		shr     bx,1
		shr     bx,1
		mov     ax,inx
		shr     ax,1
		shr     ax,1
		add     di,ax

		lodsw
		add     si,2
		test    ax,7
		jnz     placebuf06
		sub     ax,8
placebuf06:     shr     ax,1
		shr     ax,1
		shr     ax,1

		mov     cx,inx
		and     cx,3
		test    cl,3
		jz      quickpaste

		mov     dl,0FFh
		shl     cl,1
		shr     dl,cl
		mov     dh,dl
		not     dh
		inc     ax
		sub     bx,ax
		mov     temp,al

		mov     bh,8
placebuf03:     push    bx
		mov     bh,temp
		xor     ch,ch

placebuf04:     lodsb
		ror     al,cl
		mov     ah,al
		and     ax,dx
		xchg    ah,ch
		or      al,ah
		or      byte ptr es:[di],al
		inc     di
		dec     bh
		cmp     bh,0
		jne     placebuf04

		or      byte ptr es:[di],ch
		add     di,bx
		pop     bx
		dec     bh
		cmp     bh,0
		jne     placebuf03

		pop     di
		pop     si
		pop     ds
		mov     sp,bp
		pop     bp

		ret

quickpaste:     inc     ax
		sub     bx,ax
		mov     cx,8
		xor     dh,dh
		mov     temp,al
placebuf01:     mov     dl,temp

placebuf02:     lodsb
		or      byte ptr es:[di],al
		inc     di
		dec     dx
		cmp     dx,0
		jne     placebuf02
		add     di,bx
		loop    placebuf01

		pop     di
		pop     si
		pop     ds
		mov     sp,bp
		pop     bp

		ret

placebuf        ENDP

; *** PLACEANDBUF puts CGA shapes into a CGA graphics array, ANDING out regions
; void placeandbuf (char _far *srcptr, char _far *destptr, int x);
placeandbuf     PROC    far

		push    bp
		mov     bp,sp
		sub     sp,16
		push    ds
		push    si
		push    di

		lds     si,pointer
		les     di,dest
		mov     bx,word ptr es:[di]     ;Width of dest buffer
		add     di,4
		test    bl,7
		jz      placeandbuf05
		add     bx,8
placeandbuf05:  shr     bx,1
		shr     bx,1
		shr     bx,1
		mov     ax,inx
		shr     ax,1
		shr     ax,1
		add     di,ax

		lodsw
		add     si,2
		test    ax,7
		jnz     placeandbuf06
		sub     ax,8
placeandbuf06:  shr     ax,1
		shr     ax,1
		shr     ax,1

		mov     cx,inx
		and     cx,3
		test    cl,3
		jz      quickandpaste

		mov     dl,0FFh
		shl     cl,1
		shr     dl,cl
		mov     dh,dl
		not     dh
		inc     ax
		sub     bx,ax
		mov     temp,al

		mov     bh,8
placeandbuf03:  push    bx
		and     byte ptr es:[di],dh
		mov     bh,temp
		xor     ch,ch

placeandbuf04:  lodsb
		ror     al,cl
		mov     ah,al
		and     ax,dx
		xchg    ah,ch
		or      al,ah
		or      byte ptr es:[di],al
		inc     di
		dec     bh
		cmp     bh,0
		jne     placeandbuf04

		or      byte ptr es:[di],ch
		add     di,bx
		pop     bx
		dec     bh
		cmp     bh,0
		jne     placeandbuf03

		pop     di
		pop     si
		pop     ds
		mov     sp,bp
		pop     bp

		ret

quickandpaste:  inc     ax
		sub     bx,ax
		mov     cx,8
		xor     dh,dh
		mov     temp,al
placeandbuf01:  mov     dl,temp

placeandbuf02:  lodsb
		mov      byte ptr es:[di],al
		inc     di
		dec     dx
		cmp     dx,0
		jne     placeandbuf02
		add     di,bx
		loop    placeandbuf01

		pop     di
		pop     si
		pop     ds
		mov     sp,bp
		pop     bp

		ret

placeandbuf     ENDP

; *** CGATOEGA converts a CGA image to EGA plane form.
;     Specify the four new color values.
; void cgatoega (char _far *source, char _far *dest, int cl0, int cl1,
;                int cl2, int cl3);
cgatoega        PROC    far

		push    bp
		mov     bp,sp
		sub     sp,4
		push    ds
		push    si
		push    di

		cld
		lds     si,dword ptr [bp+6]     ; Parameter 1
		les     di,dword ptr [bp+10]    ; Parameter 2
		lodsw
		shr     ax,1
		stosw
		mov     bx,ax
		mov     dx,ax
		shr     bx,1
		shr     bx,1

		push    bx
		test    dl,3
		jz      cgatoegaL0
		inc     bl
cgatoegaL0:     mov     byte ptr [bp-2],bl

		lodsw
		stosw
		mov     cx,ax
		pop     ax
		shr     ax,1

		test    dx,7
		jz      cgatoegaL1
		inc     ax

cgatoegaL1:     push    cx
		push    ax
		mov     bx,400h
		xor     cx,cx
		xor     dx,dx

cgatoegaL1b:    lodsb

cgatoegaL2:     shl     cx,1
		shl     dx,1
		push    bx
		rol     al,1
		rol     al,1
		mov     bl,al
		and     bl,3
		shl     bl,1
		add     bl,14
		xor     bh,bh
		add     bp,bx
		mov     ah,byte ptr [bp]
		sub     bp,bx
		rcr     ah,1
		adc     cl,bh
		rcr     ah,1
		adc     ch,bh
		rcr     ah,1
		adc     dl,bh
		rcr     ah,1
		adc     dh,bh
		pop     bx
		dec     bh
		jnz     cgatoegaL2
		mov     bh,4
		inc     bl
		cmp     bl,byte ptr [bp-2]
		jz      cgatoegaL3
		test    bl,1
		jnz     cgatoegaL1b
		pop     ax
		push    di
		mov     es:[di],cl
		add     di,ax
		mov     es:[di],ch
		add     di,ax
		mov     es:[di],dl
		add     di,ax
		mov     es:[di],dh
		pop     di
		inc     di
		push    ax
		xor     cx,cx
		xor     dx,dx
		jmp     short cgatoegaL1b

cgatoegaL3:     pop     ax
		test    bl,1

		jz      cgatoegaL4
		mov     bx,cx
		mov     cl,4
		shl     bl,cl
		shl     bh,cl
		shl     dl,cl
		shl     dh,cl
		mov     cx,bx
cgatoegaL4:     push    di
		mov     es:[di],cl
		add     di,ax
		mov     es:[di],ch
		add     di,ax
		mov     es:[di],dl
		add     di,ax
		mov     es:[di],dh
		pop     di
		inc     di

		pop     cx
		add     di,ax
		add     di,ax
		add     di,ax
		dec     cx
		jz      cgatoegaL5
		jmp     cgatoegaL1

cgatoegaL5:     pop     di
		pop     si
		pop     ds
		mov     sp,bp
		pop     bp

		ret

cgatoega        ENDP

; *** PLACEEGA puts CGA shapes into an EGA plane graphics array
; void placeega (char _far *srcptr, char _far *destptr, int x);
placeega        PROC    far

		push    bp
		mov     bp,sp
		sub     sp,16
		push    ds
		push    si
		push    di

		lds     si,pointer
		les     di,dest
		mov     bx,word ptr es:[di]     ;Width of dest buffer
		add     di,4
		test    bl,7
		jz      placeebuf05
		add     bx,8
placeebuf05:    shr     bx,1
		shr     bx,1
		shr     bx,1
		mov     ax,inx
		shr     ax,1
		shr     ax,1
		add     di,ax

		lodsw
		add     si,2
		test    ax,7
		jnz     placeebuf06
		sub     ax,8
placeebuf06:    shr     ax,1
		shr     ax,1
		shr     ax,1

		mov     cx,inx
		and     cx,3
		test    cl,3
		jz      quickpastee

		mov     dl,0FFh
		shl     cl,1
		shr     dl,cl
		mov     dh,dl
		not     dh
		inc     ax
		sub     bx,ax
		mov     temp,al

		mov     bh,8
placeebuf03:    push    bx
		mov     bh,temp
		xor     ch,ch

placeebuf04:    lodsb
		ror     al,cl
		mov     ah,al
		and     ax,dx
		xchg    ah,ch
		or      al,ah
		or      byte ptr es:[di],al
		inc     di
		dec     bh
		cmp     bh,0
		jne     placeebuf04

		or      byte ptr es:[di],ch
		add     di,bx
		pop     bx
		dec     bh
		cmp     bh,0
		jne     placeebuf03

		pop     di
		pop     si
		pop     ds
		mov     sp,bp
		pop     bp

		ret

quickpastee:    inc     ax
		sub     bx,ax
		mov     cx,8
		xor     dh,dh
		mov     temp,al
placeebuf01:    mov     dl,temp

placeebuf02:    lodsb
		or      byte ptr es:[di],al
		inc     di
		dec     dx
		cmp     dx,0
		jne     placeebuf02
		add     di,bx
		loop    placeebuf01

		pop     di
		pop     si
		pop     ds
		mov     sp,bp
		pop     bp

		ret

placeega        ENDP

		END


