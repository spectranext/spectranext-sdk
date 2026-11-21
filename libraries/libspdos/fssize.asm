; process
; long fssize(int mount_point): KiB in DEHL, -1L on error.
PUBLIC fssize
	include "spectranet.asm"
.fssize
	pop bc
	pop hl
	push hl
	push bc
	ld a,h
	or a
	jr nz,fssize_error
	ld a,l
	cp 4
	jr nc,fssize_error
	push ix
	IXCALL SIZE
	pop ix
	ret nc
fssize_error:
	ld hl,65535
	ld de,65535
	ret
