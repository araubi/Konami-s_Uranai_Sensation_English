; Uranai Sensation - sex of the person for {o}/{a}. It goes at 7FA0h of each mapper segment with
; text (the one in page 1 while it unpacks). The English texts have no gender marks. Assemble with sjasmplus.
	output "gender.bin"
	org 7FA0h
; gender: Z = male. Looks in the list (D700h, 48-byte records, sex at +16h) for the person whose
; name is at D218h (the one shown for {N}); if it is not there, the active person (DAF0h-DAF2h).
gender:	push bc
	push de
	push hl
	ld a,(0D218h)
	inc a
	jr z,.idx
	ld hl,0D700h
	ld b,21
.lp:	push hl
	ld de,0D218h
	ld c,8
.cmp:	ld a,(de)
	cp (hl)
	jr nz,.nx
	inc hl
	inc de
	dec c
	jr nz,.cmp
	pop hl
	ld de,16h
	add hl,de
	jr .res
.nx:	pop hl
	ld de,30h
	add hl,de
	djnz .lp
.idx:	ld hl,0DAF0h
	ld b,3
.il:	ld a,(hl)
	cp 21
	jr c,.got
	inc hl
	djnz .il
	xor a
	jr .fin
.got:	ld l,a
	ld h,0
	add hl,hl
	add hl,hl
	add hl,hl
	add hl,hl
	ld d,h
	ld e,l
	add hl,hl
	add hl,de
	ld de,0D716h
	add hl,de
.res:	ld a,(hl)
	cp 2
	jr c,.fin
	xor a
.fin:	and 1
	pop hl
	pop de
	pop bc
	ret

	assert $ <= 8000h
