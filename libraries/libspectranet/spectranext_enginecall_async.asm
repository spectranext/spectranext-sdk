; process
; Asynchronous engine channels wrappers for F_spectranext_op.
; Separate archive objects keep unrelated services out of 4 KiB ROM modules.
	include "spectranet.asm"

CMD_ENGINECALL equ 22

PUBLIC spectranext_enginecall_async
PUBLIC spectranext_enginecall_result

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
    ld bc, 512
    call engine_async_string
    jr nc, engine_async_output
    pop de
    pop bc
    jr engine_async_invalid
engine_async_output:
    pop hl
    push iy
    pop de
    inc d
    inc d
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
    inc d
    set 7, e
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
    inc d
    set 7, e
    ld a, (de)
    ld hl, -1
    bit 7, a
    jp z, engine_async_restore
    ld l, a
    jp engine_async_restore
engine_async_valid:
    defb 0, 0
