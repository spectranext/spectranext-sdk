; process
; Stubs for F_spectranext_op (spectranet-firmware/rom/spectranext.asm).
; push/pop ix to preserve the caller's frame pointer.
	include "spectranet.asm"

CMD_GET_STATUS		equ 0
CMD_WIFI_SCAN		equ 1
CMD_WIFI_GET_AP	    equ 2
CMD_WIFI_CONNECT	equ 3
CMD_WIFI_DISCONNECT	equ 4
CMD_DNS			    equ 5
CMD_ENGINECALL		equ 6
CMD_GET_MESSAGE		equ 7
CMD_XFS_READ		equ 8
CMD_GET_VERSION		equ 15
CMD_GET_STRING          equ 21

PUBLIC spectranext_get_controller_status
PUBLIC spectranext_get_version
PUBLIC spectranext_get_string
PUBLIC spectranext_wifi_scan_access_points
PUBLIC spectranext_wifi_get_access_point
PUBLIC spectranext_wifi_connect_access_point
PUBLIC spectranext_wifi_disconnect
PUBLIC spectranext_gethostbyname
PUBLIC spectranext_enginecall
PUBLIC spectranext_enginecall_async
PUBLIC spectranext_enginecall_result
PUBLIC spectranext_xfs_read

se_fail:
	pop		ix
	ld		hl, -1
	ret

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

; int8_t spectranext_wifi_scan_access_points(void); success: H=0, L=count. Error: H=0, L=255 (-1), not ld hl,-1.
spectranext_wifi_scan_access_points:
	push	ix
	ld		a, CMD_WIFI_SCAN
	IXCALL	SPECTRANEXT
	pop		ix
	jr		c, spectranext_wifi_scan_access_points_fail
	ld		h, 0
	ld		l, a
	ret
spectranext_wifi_scan_access_points_fail:
	ld		h, 0
	ld		l, 255		; -1
	ret

; int8_t spectranext_wifi_get_access_point(uint8_t ap, spectranext_wifi_scan_result_t *result);
; success: 0, error: -1. Result is SSID[64], BSSID[6], signed RSSI.
; sccz80: char pushed as word; top after ret = result, then ap word (C = index).
; ROM: C = index, DE = result (ROM fills from device staging).
spectranext_wifi_get_access_point:
	pop		hl
	pop		de		; result_name (2nd param)
	pop		bc		; ap (1st param; C = index)
	push	hl

	push	ix
	ld		a, CMD_WIFI_GET_AP
	IXCALL	SPECTRANEXT
	pop		ix
	jr		c, spectranext_wifi_get_access_point_fail
	ld		hl, 0
	ret
spectranext_wifi_get_access_point_fail:
	ld		hl, -1
	ret

; int8_t spectranext_wifi_connect_access_point(const char* ssid, const char* password,
;     const uint8_t* bssid); success: 0, error: -1.
; sccz80 LTR: top after ret = bssid, password, ssid.
; ROM: HL = ssid, DE = password, BC = bssid (NULL means unavailable).
spectranext_wifi_connect_access_point:
	pop		af
	pop		bc		; bssid (3rd param)
	pop		de		; password (2nd param)
	pop		hl		; ssid (1st param)
	push	af

	push	ix
	ld		a, CMD_WIFI_CONNECT
	IXCALL	SPECTRANEXT
	pop		ix
	jr		c, spectranext_wifi_connect_access_point_fail
	ld		hl, 0
	ret
spectranext_wifi_connect_access_point_fail:
	ld		hl, -1
	ret

; int8_t spectranext_wifi_disconnect(void); success: 0, error: -1.
spectranext_wifi_disconnect:
	push	ix
	ld		a, CMD_WIFI_DISCONNECT
	IXCALL	SPECTRANEXT
	pop		ix
	jr		c, spectranext_wifi_disconnect_fail
	ld		hl, 0
	ret
spectranext_wifi_disconnect_fail:
	ld		hl, -1
	ret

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

; Async channels 0/1. Host code, stack and strings must be >=0x4000.
; The gateway preserves the paged/no-page convention; restore page B and IY.
spectranext_enginecall_async:
    push ix
    ld ix, 0
    add ix, sp
    ld c, (ix+4)
    ld b, (ix+5)
    ld e, (ix+6)
    ld d, (ix+7)
    ld l, (ix+8)
    ld h, (ix+9)
    ld a, (ix+10)
    pop ix
    exx
    pop hl
    pop bc
    pop bc
    pop bc
    pop bc
    push hl
    exx
    push ix
    push iy
	IXCALL engine_async_submit
    pop iy
    pop ix
    ret

; Select workspace and command/status registers, preserving BC/DE/HL.
engine_async_select:
    ld iy, 0x2800
    ld ix, 0x2ffe
    or a
    ret z
    ld iy, 0x2c00
    ld ix, 0x2ffc
    ret
engine_async_submit:
    cp 2
    jr nc, engine_async_bad_channel
    call engine_async_select
    ld a, (0x3f07)
    push af
    ld a, 0x48
    call SETPAGEB_ROM
    ld a, (ix+1)
    cp 255
    jr nz, engine_async_copy
    ld hl, -16
    jp engine_async_restore
engine_async_copy:
    push bc
    push de
    push iy
    pop de
    ld bc, 128
    call engine_async_string
    jr nc, engine_async_output
    pop de
    pop bc
    jr engine_async_invalid
engine_async_output:
    pop hl
    push iy
    pop de
    set 7, e
    ld bc, 128
    call engine_async_string
    jr nc, engine_async_operation
    pop bc
    jr engine_async_invalid
engine_async_operation:
    pop hl
    push iy
    pop de
    inc d
    ld bc, 256
    call engine_async_string
    jr c, engine_async_invalid
    push iy
    pop hl
    bit 2, h
    ld hl, engine_async_valid
    jr z, engine_async_mark
    inc hl
engine_async_mark:
    ld (hl), 1
    ld (ix+1), 255
    ld (ix+0), CMD_ENGINECALL
    ld hl, 0
    jr engine_async_restore
engine_async_invalid:
    ld hl, -3
engine_async_restore:
    pop af
    call SETPAGEB_ROM
    ret
engine_async_bad_channel:
    ld hl, -3
    ret

; Copy through NUL without reading beyond the bound or wrapping host RAM.
engine_async_string:
    ld a, h
    cp 0x40
    ret c
engine_async_string_loop:
    ld a, (hl)
    ld (de), a
    or a
    ret z
    inc hl
    inc de
    dec bc
    ld a, b
    or c
    jr z, engine_async_string_bad
    ld a, h
    or l
    jr nz, engine_async_string_loop
engine_async_string_bad:
    scf
    ret

spectranext_enginecall_result:
    ld a, l
    push ix
    push iy
	IXCALL engine_async_poll
    pop iy
    pop ix
    ret
engine_async_poll:
    cp 2
    jp nc, engine_async_bad_channel
    ld c, a
    ld e, a
    ld d, 0
    ld hl, engine_async_valid
    add hl, de
    ld a, (hl)
    or a
    ld hl, -1
    ret z
    ld a, c
    call engine_async_select
    ld a, (0x3f07)
    push af
    ld a, 0x48
    call SETPAGEB_ROM
    ld a, (ix+1)
    cp 255
    ld hl, 0
    jp z, engine_async_restore
    or a
    ld hl, 1
    jp z, engine_async_restore
    push iy
    pop de
    inc d
    inc d
    ld a, (de)
    ld hl, -1
    bit 7, a
    jp z, engine_async_restore
    ld l, a
    jp engine_async_restore
engine_async_valid:
    defb 0, 0

; int32_t spectranext_xfs_read(const spectranext_xfs_read_request_t *request);
; __FASTCALL__: HL points to the packed 139-byte request. ROM returns the
; actual byte count in DEHL, which is also z88dk's 32-bit return convention.
spectranext_xfs_read:
	push	ix
	ld		a, CMD_XFS_READ
	IXCALL	SPECTRANEXT
	pop	ix
	jr	c, spectranext_xfs_read_fail
	ret
spectranext_xfs_read_fail:
	ld	de, -1
	ld		hl, -1
	ret

; Generic protected settings operations, source for both generated variants.
PUBLIC spectranext_settings_read
PUBLIC spectranext_settings_write
PUBLIC spectranext_get_diagnostics
PUBLIC spectranext_upgrade
spectranext_settings_read:
    pop de
    pop bc
    pop hl
    push de
    push ix
    ld a, 9
	IXCALL SPECTRANEXT
    pop ix
    jr c, settings_api_error
    ld h, b
    ld l, c
    ret
spectranext_settings_write:
    pop de
    pop bc
    pop hl
    push de
    push ix
    ld a, 10
	IXCALL SPECTRANEXT
    pop ix
    jr c, settings_api_error
    ld hl, 0
    ret
spectranext_get_diagnostics:
    push ix
    ld a, 11
	IXCALL SPECTRANEXT
    pop ix
    jr c, settings_api_error
    ld hl, 0
    ret
spectranext_upgrade:
    push ix
    ld a, 12
	IXCALL SPECTRANEXT
    pop ix
    jr c, settings_api_error
    ld hl, 0
    ret
settings_api_error:
    neg
    ld l, a
    ld h, 255
    ret
