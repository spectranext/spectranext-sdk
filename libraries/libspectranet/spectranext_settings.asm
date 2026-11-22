; process
; Protected controller settings and upgrade wrappers for F_spectranext_op.
; Separate archive objects keep unrelated services out of 4 KiB ROM modules.
	include "spectranet.asm"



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
