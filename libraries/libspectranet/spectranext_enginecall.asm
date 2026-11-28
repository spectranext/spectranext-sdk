; process
; Synchronous engine call wrappers for F_spectranext_op.
; Separate archive objects keep unrelated services out of 4 KiB ROM modules.
	include "spectranet.asm"

CMD_ENGINECALL equ 22

PUBLIC spectranext_enginecall

; int8_t spectranext_enginecall(const char *input, const char *output, const char *operation);
; sccz80: top after ret = operation, then output, then input. ROM: HL=input, DE=output, BC=operation.
spectranext_enginecall:
	pop		af
	pop		de		; operation (3rd / top)
	push		de
	pop		bc		; BC = operation
	pop		de		; output (2nd)
	pop		hl		; input (1st)
	push		af

	push		ix
	ld		a, CMD_ENGINECALL
	IXCALL		SPECTRANEXT
	pop		ix
	jr		c, spectranext_enginecall_fail
	ld		hl, 0
	ret
spectranext_enginecall_fail:
	ld		l, a
	ld		h, 0
	bit		7, a
	jr		z, spectranext_enginecall_ret
	dec		h
spectranext_enginecall_ret:
	ret
