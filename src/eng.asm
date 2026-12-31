; Uranai Sensation (Konami 1988) - text engine for the English translation
; Compressed text in mapper segments 4-7 (page 1), virtual text chunks
; instead of the Japanese sectors, and unpacking into a 256-byte buffer.
; Assemble with sjasmplus. The constants that depend on the data come from gen.inc.

	include "gen.inc"

BUF	equ 0DB00h		; buffer for unpacked text (free in all scenes)
BUF2	equ 0DC00h		; buffer of the UI printer (ends at DCAFh)
DICT	equ 4000h		; pair dictionary, at the start of each segment
CTABP	equ 41FEh		; pointer to the table of virtual chunks (segment 4)
PIDX	equ 4200h		; index of parts: segment, address (segment 4)
TOK0	equ 5Eh			; first token of the compression
LOADRD	equ 8928h		; sector read of the game (A = BDOS function)
BOOTRD	equ 0C04Fh		; sector read of the boot sector

; ---------------------------------------------------------------------------
; Boot sector extension: loads the initializer and runs it
	output "boot.bin"
	org 0C060h
boot:	ld de,0A000h
	ld bc,INITSEC
	ld hl,INITLEN*256
	call BOOTRD
	call 0A000h
	jp 8200h

; ---------------------------------------------------------------------------
; Initializer (loaded at A000h; uses B000h-BFFFh as disk buffer)
	output "init.bin"
	org 0A000h
init:	ld hl,resimg		; resident code to 8003h
	ld de,8003h
	ld bc,resend-res
	ldir
	in a,(0A8h)		; is the slot of the page 2 RAM expanded?
	rrca
	rrca
	rrca
	rrca
	and 3
	ld e,a
	ld d,0
	ld hl,0FCC1h
	add hl,de
	ld a,(hl)
	and 80h
	ld (EXPF),a
	ld a,4			; is there 128 KB? with 64 KB, segment 4 is segment 0 (page 3)
	call map_on
	ld a,(0C1F0h)
	cpl
	ld (41F0h),a
	ld b,a
	ld a,(0C1F0h)
	cp b
	push af
	call map_off
	pop af
	jr z,noram
	ld hl,runs		; disk blocks -> mapper
.lp:	ld c,(hl)
	inc hl
	ld b,(hl)
	inc hl
	ld a,b
	and c
	inc a
	ret z
	ld a,(hl)		; sectors
	inc hl
	push hl
	ld h,a
	ld l,0
	ld de,0B000h
	push hl
	call BOOTRD
	pop bc			; B = sectors
	pop hl
	ld a,(hl)		; segment
	inc hl
	ld e,(hl)
	inc hl
	ld d,(hl)
	inc hl
	push hl
	call map_on
	ld hl,0B000h
	ld c,0
	sla b			; B*512 bytes
	ldir
	call map_off
	pop hl
	jr .lp
noram:	ld hl,msg
.m:	ld a,(hl)
	or a
.h:	jr z,.h
	call 00A2h
	inc hl
	jr .m
msg:	db 12,"Uranai Sensation in English",13,10,13,10
	db "Sorry: 128 KB of RAM needed",13,10,"(MSX2 with memory mapper).",0
runs:	include "runs.inc"
	dw 0FFFFh

; ---------------------------------------------------------------------------
; Resident code: 8003h-81FFh
resimg:
	disp 8003h
res:
EXPF:	db 0
SAVA8:	db 0
SAVSUB:	db 0
SAVIFF:	db 0

; map_on: A = segment. Puts RAM in page 1 with that segment; interrupts off.
; Preserves BC, DE, HL.
map_on:	push bc
	push de
	ld b,a
	ld a,i
	di
	ld a,0
	jp po,.f
	inc a
.f:	ld (SAVIFF),a
	in a,(0A8h)
	ld (SAVA8),a
	ld c,a
	rrca
	rrca
	and 0Ch
	ld d,a
	ld a,c
	and 0F3h
	or d
	out (0A8h),a
	ld a,(EXPF)
	or a
	jr z,.ns
	ld a,(0FFFFh)
	cpl
	ld (SAVSUB),a
	ld c,a
	rrca
	rrca
	and 0Ch
	ld d,a
	ld a,c
	and 0F3h
	or d
	ld (0FFFFh),a
.ns:	ld a,b
	out (0FDh),a
	pop de
	pop bc
	ret

; map_off: restores page 1
map_off:
	ld a,2
	out (0FDh),a
	ld a,(EXPF)
	or a
	jr z,.ns
	ld a,(SAVSUB)
	ld (0FFFFh),a
.ns:	ld a,(SAVA8)
	out (0A8h),a
	ld a,(SAVIFF)
	or a
	ret z
	ei
	ret

; chk: if HL points to F0 nn nn, unpacks that part into BUF and returns HL = BUF.
; chku does the same in BUF2 (UI printer texts, which can be in use with the others).
; Both preserve BC and DE.
chk:	ld a,(hl)
	cp 0F0h
	ret nz
	push bc
	push de
	ld bc,BUF
	jr chkc
chku:	ld a,(hl)
	cp 0F0h
	ret nz
	push bc
	push de
	ld bc,BUF2
chkc:	ld (DST),bc
	inc hl
	ld e,(hl)
	inc hl
	ld d,(hl)
	ld a,4
	call map_on
	ld h,d
	ld l,e
	add hl,hl
	add hl,de
	ld de,PIDX
	add hl,de
	ld a,(hl)
	inc hl
	ld e,(hl)
	inc hl
	ld d,(hl)
	out (0FDh),a
	ex de,hl
	ld de,(DST)
.lp:	ld a,(hl)
	inc hl
	cp 0FFh
	jr z,.fin
	cp 0F0h
	jr z,.sig
	cp 0F3h
	jr z,.raw
	call emit
	jr .lp
.raw:	ldi			; F3 xx: raw byte (UI coordinates)
	jr .lp
.sig:	ld (de),a		; F0 and number of the next part
	inc de
	ldi
	ldi
	jr .ok
.fin:	ld (de),a
.ok:	call map_off
	ld hl,(DST)
	pop de
	pop bc
	ret
DST:	dw 0

; uixy: reads [x][y] of the UI printer (8B4Eh) and checks if compressed text follows
uixy:	ld d,(hl)
	inc hl
	ld e,(hl)
	inc hl
	jr chku

; emit: writes code A to (DE); expands tokens and gender marks
emit:	cp TOK0
	jr c,.lit
	cp 0F0h
	jr nc,.ctl
	push hl
	sub TOK0
	ld l,a
	ld h,0
	add hl,hl
	ld bc,DICT
	add hl,bc
	ld a,(hl)
	inc hl
	push hl
	call emit
	pop hl
	ld a,(hl)
	call emit
	pop hl
	ret
.ctl:	cp 0F1h
	jr z,.go
	cp 0F2h
	jr z,.ga
.lit:	ld (de),a
	inc de
	ret
.go:	call GENDER		; {o}: o / a (not used in English)
	ld a,0Fh
	jr z,.lit
	ld a,01h
	jr .lit
.ga:	call GENDER		; {a}: nothing / a (not used in English)
	ret z
	ld a,01h
	jr .lit

GENDER	equ 7FA0h		; gender.asm, at the end of each mapper segment with text

; vload: replaces the sector read (8908h). BC = sector, DE = destination, H = sectors
vload:	push hl
	push de
	ld a,4
	call map_on
	ld hl,(CTABP)
.lp:	ld e,(hl)
	inc hl
	ld d,(hl)
	inc hl
	ld a,d
	and e
	inc a
	jr z,.no
	ld a,e
	cp c
	jr nz,.nx
	ld a,d
	cp b
	jr z,.si
.nx:	ld de,6
	add hl,de
	jr .lp
.no:	call map_off
	pop de
	pop hl
	ld a,2Fh
	jp LOADRD
.si:	ld a,(hl)
	out (0FDh),a
	inc hl
	ld e,(hl)
	inc hl
	ld d,(hl)
	inc hl
	ld c,(hl)
	inc hl
	ld b,(hl)
	inc hl
	ld a,(hl)		; mode: 0 copy, 1 32-byte slots
	ex de,hl
	pop de
	push de
	or a
	jr nz,.hu
	ldir
	jr .ok
.hu:	push bc
	ld bc,4
	ldir
	ld b,28
	xor a
.z:	ld (de),a
	inc de
	djnz .z
	pop bc
	dec bc
	ld a,b
	or c
	jr nz,.hu
.ok:	call map_off
	pop de
	pop hl
	xor a
	ret

; 6-pixel advance for the Latin font
adv6:	ld a,d
	add a,6
	ld d,a
	ret

	include "thunks.inc"

; omikuji: line feed (12 px down, back to the margin)
omi_newline:
	ld a,e
	add a,12
	ld e,a
	ld d,8Ah
	ret

; nlen: length of the name (D218h, up to 8 letters, FF = end). A = length (1 at least), HL = D218h
nlen:	push bc
	ld hl,0D218h
	ld bc,0800h
.l:	ld a,(hl)
	inc a
	jr z,.f
	inc c
	inc hl
	djnz .l
.f:	ld a,c
	or a
	jr nz,.ok
	inc a
.ok:	ld hl,0D218h
	pop bc
	ret

; year of the record in DISPLAY (module 7Dh): BCD Showa -> last two digits of the year (9E51h)
yr2:	ld a,(hl)
	push af
	add a,25h
	daa
	ld (hl),a
	call 9E5Dh
	dec hl
	pop af
	ld (hl),a
	inc hl
	ret

; affname: name of record A at DE (x,y), colour C; leaves D after the name and one space (module AAh, blood type)
affname:
	push bc
	push de
	call 98F7h		; HL = record
	pop de
	push de
	call 98AEh		; name, 6 px per letter
	pop hl			; H = first x, L = y
	pop bc
	ld a,d
	sub h
	ld b,a			; width of the colour
	ld a,l
	sub 8
	ld l,a
	push de
	ld e,c
	ld c,10h
	ld d,14
	call 0A003h
	pop de
	ld a,d
	add a,6
	ld d,a
	ret

resend:
	ent
	assert resend-res <= 01FDh
	assert $ <= 0B000h
; ---------------------------------------------------------------------------
; Routines of the registration module (6Fh, loaded at 9C00h), in the gaps of EE14h and EE91h (after the stubs)
	output "m6f_a.bin"
	org 0AC1Ah
; cursor (sprite) of the name box: 8 positions of 6 pixels
curtab:
	dup 8, i
	db 42h, 10h+6*i, 0Ch, 08h
	edup

	output "m6f_b.bin"
	org 0AC97h
; year: in the registration, the year (BCD of the Showa era) shows as 19xx (called from A96Bh)
year:	ld a,b
	cp 3
	jp nz,0A977h
	push hl
	push de
	ld hl,TMPY
	ld (hl),19h
	ld a,d
	sub 16
	ld d,a
	call 0A977h
	pop de
	pop hl
	ld a,(hl)
	add a,25h
	daa
	push hl
	ld hl,TMPY
	ld (hl),a
	call 0A977h
	pop hl
	ret
TMPY:	db 0

	output "m6f_c.bin"
	org 0AC66h		; gap after the stub of EE5Fh (the blood type menu is at ACE5h)
; sea: on the birthplace map, the sea shows "Sea" (it was two letters, うみ);
; the three digits are printed with 36h added to each byte (called from AEF7h)
sea:	push hl
	ld (hl),2Dh-36h		; S
	inc hl
	ld (hl),05h-36h		; e
	inc hl
	ld (hl),01h-36h		; a
	pop hl
	ret
	assert $ <= 0AC89h


; ---------------------------------------------------------------------------
; Blood type (module AAh, at 9800h): "James & Maria / Are you a match?" on two lines,
; with the "&" and the second name after the first
	output "maa.bin"
	org 9872h
	ld hl,9A39h
	call 8275h
	ld de,4072h
	ld bc,(0DAF2h)
	push bc
	ld a,c
	ld c,2
	call affname
	ld a,46h		; &
	call 827Eh
	ld a,d
	add a,12
	ld d,a
	pop bc
	ld a,b
	ld c,9
	call affname
	call 8203h
	jp 984Fh
	assert $ <= 98AEh

; ---------------------------------------------------------------------------
; Horoscope (module B8h, at 9800h): "James: ascendant Capricorn" instead of "ああああの上昇宮は はくよう宮です"
; The name goes at x=20h and the rest after it, 6 pixels per letter. Wider box (987Dh and 988Bh, in build.py).
	output "mb8_a.bin"
	org 985Eh
	jp hasc
HSASC:	include "horo_a.inc"	; ": ascendant " FF
hcol:	pop af			; colour of the name (width in A)
	ld b,a
	ld hl,20A0h
	ld de,0E04h
	ld c,10h
	jp 9E48h
	assert $ <= 987Dh
	output "mb8_b.bin"
	org 9894h
hasc:	ex de,hl		; HL = record
	ld de,20A8h
	call 9C53h		; name, D = x after the name
	ld a,d
	sub 20h
	push af			; width of the colour of the name
	ld bc,00FFh		; C = FFh: the printer does AND C with each code
	ld a,b
	ld (0D1CCh),a
	ld hl,HSASC
	call 8278h
	ld a,(9232h)		; sign: names in a row, each ended by FF
	ld hl,HSIGN
	or a
	jr z,.p
	ld b,a
.l:	ld a,(hl)
	inc hl
	inc a
	jr nz,.l
	djnz .l
.p:	ld c,0FFh
	call 8278h
	jp hcol
HSIGN:	include "horo_b.inc"
	assert $ <= 9925h
