BITS 32

section .text
global _start

_start:
    ; Set up stack
    mov esp, stack_top

    ; Load GDT (required for 64-bit mode)
    call enable_a20
    call setup_gdt

    ; Enable PAE
    mov eax, cr4
    or eax, 1 << 5
    mov cr4, eax

    ; Enable long mode
    mov ecx, 0xC0000080
    rdmsr
    or eax, 1 << 8
    wrmsr

    ; Enable paging
    mov eax, page_table
    mov cr3, eax

    mov eax, cr0
    or eax, 1 << 31
    mov cr0, eax

    ; Jump to 64-bit mode
    lgdt [gdt64.pointer]
    jmp gdt64.code:long_mode_start

; -------------------------
; 64-bit mode starts here
BITS 64
long_mode_start:
    extern kernel_main
    call kernel_main

halt:
    hlt
    jmp halt

; -------------------------
; Stack
section .bss
align 16
stack_bottom:
    resb 4096
stack_top:

; -------------------------
; (Simplified placeholders below)
enable_a20:
    ret

setup_gdt:
    ret

; Fake page table (placeholder)
section .data
align 4096
page_table:
    dq 0