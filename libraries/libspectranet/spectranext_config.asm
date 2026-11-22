; process
; Spectranet configuration module calls for the C API.

PUBLIC spectranext_config_copy
PUBLIC spectranext_config_find_section
PUBLIC spectranext_config_create_section
PUBLIC spectranext_config_get_string
PUBLIC spectranext_config_set_string
PUBLIC spectranext_config_commit
PUBLIC spectranext_config_abandon

defc MODULECALL = 0x3FF8
defc MODULECALL_NOPAGE = 0x28
defc CFG_COPYCONFIG = 0xFE01
defc CFG_FINDSECTION = 0xFE02
defc CFG_GETCFSTRING = 0xFE03
defc CFG_CREATESECTION = 0xFE06
defc CFG_COMMITCFG = 0xFE07
defc CFG_SETCFSTRING = 0xFE0A
defc CFG_ABANDONCFG = 0xFE0B

spectranext_config_copy:
    ld hl, CFG_COPYCONFIG
    jr config_call

; FASTCALL supplies the section in HL. The firmware takes it in DE.
spectranext_config_find_section:
    ex de, hl
    ld hl, CFG_FINDSECTION
    jr config_section

spectranext_config_create_section:
    ex de, hl
    ld hl, CFG_CREATESECTION

config_section:
    ld a, d
    and e
    inc a
    jr z, config_invalid   ; 0xFFFF is the end-of-configuration marker.
    jr config_call

; sccz80 pushes arguments left to right and passes the item as a word.
spectranext_config_get_string:
    pop hl
    pop de
    ex (sp), hl
    ld a, l
    cp 0x40
    jr nc, config_invalid
    ld hl, CFG_GETCFSTRING
    jr config_call

spectranext_config_set_string:
    pop hl
    pop de
    ex (sp), hl
    ld a, l
    cp 0x40
    jr nc, config_invalid

    ld h, a
    ld a, (de)
    or a
    jr z, config_invalid   ; The firmware string reader expects a nonempty value.
    ld a, h
    ex de, hl
    push af
    push hl
    ld bc, 255
    xor a
    cpir
    pop de
    jr nz, config_unterminated
    pop af
    ld hl, CFG_SETCFSTRING
    jr config_call

config_unterminated:
    pop af
    jr config_invalid

spectranext_config_commit:
    ld hl, CFG_COMMITCFG
    jr config_call

spectranext_config_abandon:
    ld hl, CFG_ABANDONCFG

config_call:
    push ix
    MODULECALL
    pop ix
    ld hl, 0
    ret nc
    dec hl
    ret

config_invalid:
    ld hl, -1
    scf
    ret
