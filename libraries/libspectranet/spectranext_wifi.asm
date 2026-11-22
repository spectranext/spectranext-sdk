; process
; Wi-Fi scan and connection wrappers for F_spectranext_op.
; Separate archive objects keep unrelated services out of 4 KiB ROM modules.
	include "spectranet.asm"

CMD_WIFI_SCAN equ 1
CMD_WIFI_GET_AP equ 2
CMD_WIFI_CONNECT equ 3
CMD_WIFI_DISCONNECT equ 4

PUBLIC spectranext_wifi_scan_access_points
PUBLIC spectranext_wifi_get_access_point
PUBLIC spectranext_wifi_connect_access_point
PUBLIC spectranext_wifi_disconnect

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
