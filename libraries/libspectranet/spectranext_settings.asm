; process
; Protected controller settings and upgrade wrappers for F_spectranext_op.
; Separate archive objects keep unrelated services out of 4 KiB ROM modules.
	include "spectranet.asm"

CMD_SYS_SETTINGS_READ equ 9
CMD_SYS_SETTINGS_WRITE equ 10
CMD_SYS_DIAGNOSTICS equ 11
CMD_SYS_UPGRADE equ 12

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
    ld a, CMD_SYS_SETTINGS_READ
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
    ld a, CMD_SYS_SETTINGS_WRITE
	IXCALL SPECTRANEXT
    pop ix
    jr c, settings_api_error
    ld hl, 0
    ret
spectranext_get_diagnostics:
    push ix
    ld a, CMD_SYS_DIAGNOSTICS
	IXCALL SPECTRANEXT
    pop ix
    jr c, settings_api_error
    ld hl, 0
    ret
spectranext_upgrade:
    push ix
    ld a, CMD_SYS_UPGRADE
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
