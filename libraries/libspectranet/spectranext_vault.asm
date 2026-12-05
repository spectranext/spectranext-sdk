; process
; Named key API. The caller owns both pointers in Spectrum RAM.
PUBLIC read_key, write_key, request_key, key_exists, delete_key
defc MODULECALL = $3ff8
defc MODULECALL_NOPAGE = $28
defc KEY_MODULE = $da
defc KEY_READ = 25
defc KEY_WRITE = 26

defc KEY_DELETE = 28
defc KEY_EXISTS = 29
defc KEY_REQUEST = 31
request_key:
    pop hl                      ; return address
    pop bc                      ; capacity
    pop de                      ; destination
    push ix
    push hl
    ld ix,4
    add ix,sp                   ; descriptor on caller stack: description, name
    ld h,KEY_MODULE
    ld l,$80+KEY_REQUEST
    MODULECALL
    pop bc
    pop ix
    inc sp
    inc sp
    inc sp
    inc sp
    push bc
    jr key_result
delete_key:
    ld a,KEY_DELETE
    jr name_only
key_exists:
    ld a,KEY_EXISTS
name_only:
    pop de
    pop hl                      ; name
    push de
    ld de,$4000                 ; valid empty range for older ROMs
    ld bc,0
    jr named_key_call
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
named_key_call:
    push ix
    push hl
    pop ix
    ld h,KEY_MODULE
    ld l,a
    MODULECALL
    pop ix
key_result:
    ret nc
    cp $ff                      ; dispatcher could not find the vault module
    ret nz                      ; signed module already returned a negative code
    ld hl,-5
    ret
