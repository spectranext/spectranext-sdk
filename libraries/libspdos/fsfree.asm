; process
; long fsfree(int mount_point): KiB in DEHL, -1L on error.
PUBLIC fsfree
	include "spectranet.asm"
.fsfree
	pop bc
	pop hl
	push hl
	push bc
	ld a,h
	or a
	jr nz,fsfree_error
	ld a,l
	cp 4
	jr nc,fsfree_error
	push ix
	IXCALL FREE
	pop ix
	ret nc
fsfree_error:
	ld hl,65535
	ld de,65535
	ret
