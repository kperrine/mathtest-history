; BLOCK.ASM - BOCC Blockmove utility

; March 17, 1994

		.MODEL  large,c
		.CODE

		public  blockmove
blockmove       proc    far

		push    bp
		mov     bp,sp
		sub     sp,14

		push    ds
		push    si
		push    di

		lds     si,dword ptr [bp+6]     ; Parameter 1
		les     di,dword ptr [bp+10]    ; Parameter 2
		mov     cx,word ptr [bp+14]     ; Parameter 3
		cld

		rep     movsb

		pop     di
		pop     si
		pop     ds
		mov     sp,bp
		pop     bp

		ret

blockmove       ENDP

		END
