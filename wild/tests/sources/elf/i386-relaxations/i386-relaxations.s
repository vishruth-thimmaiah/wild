/*
//#AbstractConfig:base
//#Arch: i386
//#ReferenceLinkers:bfd,lld
// ld.bfd relaxes addl @gotntpoff(%ebx) to addl $imm instead of leal imm(%reg), %reg (wild matches lld).
//#DiffIgnore:rel.different-opt.R_386_TLS_GOTIE.*
//#ExpectInstructions:.text 0x0c mov $-4, %eax
//#ExpectInstructions:.text 0x11 .byte 0xc7, 0xc2; .long -4
//#ExpectInstructions:.text 0x17 .byte 0x81, 0xc2; .long -4
//#ExpectInstructions:.text 0x1d .byte 0xc7, 0xc0; .long -4
// 0x23 (R_386_TLS_GOTIE addl): wild/lld emit `lea -4(%eax), %eax`, ld.bfd emits `add $-4, %eax`.
//#ExpectInstructions:.text 0x29 mov %gs:0, %eax; .byte 0x81, 0xe8; .long 4
//#ExpectInstructions:.text 0x35 mov %gs:0, %eax; nop; .byte 0x8d, 0x74, 0x26, 0x00
//#ExpectInstructions:.text 0x40 mov %gs:0, %eax; .byte 0x8d, 0xb6; .long 0
//#ExpectInstructions:.text 0x4c .byte 0x8d, 0x05; .long -4; xchg %ax, %ax

//#Config:default:base
//#Mode:static
//#LinkArgs: --no-gc-sections

//#Config:pie:base
//#Mode:dynamic
//#LinkArgs: -pie --no-gc-sections
*/

.section .text
.global _start
.global tls_var
.global ___tls_get_addr

_start:
    mov $1, %eax
    mov $42, %ebx
    int $0x80

relaxation_tests:
    # R_386_TLS_IE (movl %eax)
    .byte 0xa1
.Ltls_ie_mov_eax:
    .long 0

    # R_386_TLS_IE (movl %edx)
    .byte 0x8b, 0x15
.Ltls_ie_mov_edx:
    .long 0

    # R_386_TLS_IE (addl %edx)
    .byte 0x03, 0x15
.Ltls_ie_add_edx:
    .long 0

    # R_386_TLS_GOTIE (movl %eax)
    .byte 0x8b, 0x83
.Ltls_gotie_mov:
    .long 0

    # R_386_TLS_GOTIE (addl %eax)
    .byte 0x03, 0x83
.Ltls_gotie_add:
    .long 0

    # R_386_TLS_GD
    .byte 0x8d, 0x04, 0x1d
.Ltls_gd:
    .long 0
    .byte 0xe8
.Ltls_gd_call:
    .long -4

    # R_386_TLS_LDM (PLT call)
    .byte 0x8d, 0x83
.Ltls_ldm_plt:
    .long 0
    .byte 0xe8
.Ltls_ldm_plt_call:
    .long -4

    # R_386_TLS_LDM (GOT call)
    .byte 0x8d, 0x83
.Ltls_ldm_got:
    .long 0
    .byte 0xff, 0x93
.Ltls_ldm_got_call:
    .long 0

    # R_386_TLS_GOTDESC + R_386_TLS_DESC_CALL
    .byte 0x8d, 0x83
.Ltls_gotdesc:
    .long 0
.Ltls_desc_call:
    .byte 0xff, 0x10

___tls_get_addr:
    ret

.section .tdata,"awT",@progbits
tls_var:
    .long 7

.reloc .Ltls_ie_mov_eax, R_386_TLS_IE, tls_var
.reloc .Ltls_ie_mov_edx, R_386_TLS_IE, tls_var
.reloc .Ltls_ie_add_edx, R_386_TLS_IE, tls_var
.reloc .Ltls_gotie_mov, R_386_TLS_GOTIE, tls_var
.reloc .Ltls_gotie_add, R_386_TLS_GOTIE, tls_var
.reloc .Ltls_gd, R_386_TLS_GD, tls_var
.reloc .Ltls_gd_call, R_386_PLT32, ___tls_get_addr
.reloc .Ltls_ldm_plt, R_386_TLS_LDM, tls_var
.reloc .Ltls_ldm_plt_call, R_386_PLT32, ___tls_get_addr
.reloc .Ltls_ldm_got, R_386_TLS_LDM, tls_var
.reloc .Ltls_ldm_got_call, R_386_GOT32, ___tls_get_addr
.reloc .Ltls_gotdesc, R_386_TLS_GOTDESC, tls_var
.reloc .Ltls_desc_call, R_386_TLS_DESC_CALL, tls_var
