; process
; Controller status and identification wrappers for F_spectranext_op.
; Separate archive objects keep unrelated services out of 4 KiB ROM modules.
	include "spectranet.asm"

CMD_GET_STATUS equ 0
CMD_GET_VERSION equ 15
CMD_GET_STRING equ 21

PUBLIC spectranext_get_controller_status
PUBLIC spectranext_get_version
PUBLIC spectranext_get_string

; int8_t spectranext_get_version(char *version_out) __FASTCALL__;
; HL points to a writable 32-byte buffer outside page B.
spectranext_get_version:
	push	ix
	ld		a, CMD_GET_VERSION
	IXCALL	SPECTRANEXT
	pop		ix
	jr		c, spectranext_get_version_fail
	ld		hl, 0
	ret
spectranext_get_version_fail:
	ld		hl, -1
	ret

; int8_t spectranext_get_string(uint8_t string_id, char *out, uint8_t capacity);
; sccz80 pushes byte arguments as words, left to right. ROM takes C=id,
; B=capacity, HL=output; retain the caller's IX across the ROM gateway.
spectranext_get_string:
    pop hl
    pop bc
    ld b, c
    pop de
    ex (sp), hl
    ld c, l
    ex de, hl
    push ix
    ld a, CMD_GET_STRING
	IXCALL	SPECTRANEXT
    pop ix
    ld hl, 0
    ret nc
    dec hl
    ret

; int8_t spectranext_get_controller_status(int8_t *wifi_connection_out, uint32_t *ipv4_out);
; sccz80: args pushed LTR; top of stack after ret = right param (ipv4_out), then left (wifi_connection_out).
; ROM: DE = ipv4_out; HL = wifi_connection_out; returns B = controller_status, C = wifi_connection.
spectranext_get_controller_status:
	pop		bc
	pop		de		; ipv4_out (2nd param)
	pop		hl		; wifi_connection_out (1st param)
	push	bc

	push	ix
	ld		a, CMD_GET_STATUS
	IXCALL	SPECTRANEXT
	pop		ix

	jr		c, spectranext_get_controller_status_fail

	ld		a, c
	ld		(hl), a	; store wifi_connection

	ld		a, b
	ld		h, 0	; return controller_status
	ld		l, a
	ret

spectranext_get_controller_status_fail:
	ld		hl, -1
	ret
