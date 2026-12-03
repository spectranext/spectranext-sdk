; process
; Named key API. The caller owns both pointers in Spectrum RAM.
PUBLIC read_key, write_key
defc MODULECALL = $3ff8
defc MODULECALL_NOPAGE = $28
defc KEY_MODULE = $da
defc KEY_READ = 25
defc KEY_WRITE = 26

read_key:
    ld a,KEY_READ
    jr key_call
write_key:
    ld a,KEY_WRITE
key_call:
    pop hl                      ; return address
    pop bc                      ; capacity or length
    pop de                      ; data pointer
    ex (sp),hl                  ; HL = name, return address restored
    push ix
    push hl
    pop ix
    ld h,KEY_MODULE
    ld l,a
    MODULECALL
    pop ix
    ret nc
    cp $ff                      ; dispatcher could not find the vault module
    ret nz                      ; signed module already returned a negative code
    ld hl,-5
    ret
