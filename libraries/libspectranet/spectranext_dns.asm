; process
; DNS lookup wrappers for F_spectranext_op.
; Separate archive objects keep unrelated services out of 4 KiB ROM modules.
	include "spectranet.asm"

CMD_DNS equ 5

PUBLIC spectranext_gethostbyname

; int8_t spectranext_gethostbyname(const char* hostname, uint32_t* result_ipv4); success: 0, error: -1.
; sccz80 LTR: top after ret = result_ipv4, then hostname. ROM: HL = hostname, DE = result_ipv4.
spectranext_gethostbyname:
	pop		bc
	pop		de		; result_ipv4 (2nd param)
	pop		hl		; hostname (1st param)
	push	bc

	push	ix
	ld		a, CMD_DNS
	IXCALL	SPECTRANEXT
	pop		ix
	jr		c, spectranext_gethostbyname_fail
	ld		hl, 0
	ret
spectranext_gethostbyname_fail:
	ld		hl, -1
	ret
