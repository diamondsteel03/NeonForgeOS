; NeonForgeOS Bootloader
; 16-bit real mode bootloader that loads the kernel into memory

[ORG 0x7C00]
[BITS 16]

; Jump over data section
jmp start

; ===== Data Section =====
disk_error_msg db "Disk Error!", 0
kernel_not_found_msg db "Kernel Not Found!", 0

; ===== Code Section =====
start:
    ; Setup real mode environment
    cli                           ; Clear interrupts
    mov ax, 0x0000                ; Setup segment registers
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x9C00                ; Stack pointer below bootloader
    sti                           ; Enable interrupts
    
    ; Save boot drive number
    mov byte [boot_drive], dl
    
    ; Load kernel from disk
    call load_kernel
    
    ; Switch to protected mode
    call enable_a20
    call load_gdt
    call switch_to_protected_mode
    
    ; Jump to kernel entry point (at 0x1000)
    jmp 0x08:0x1000

; ===== Functions =====

; Load kernel from disk (LBA 1, 64 sectors)
load_kernel:
    mov ah, 0x02                  ; BIOS disk read function
    mov al, 64                    ; Read 64 sectors
    mov ch, 0                     ; Cylinder 0
    mov cl, 2                     ; Sector 2 (LBA 1)
    mov dh, 0                     ; Head 0
    mov dl, byte [boot_drive]     ; Drive number
    mov bx, 0x1000                ; Load to 0x1000
    mov es, bx
    xor bx, bx
    int 0x13
    
    jc .disk_error
    ret
    
.disk_error:
    mov si, disk_error_msg
    call print_string
    jmp halt

; Enable A20 line for full 1MB+ address space
enable_a20:
    in al, 0x92
    or al, 0x02
    out 0x92, al
    ret

; Load Global Descriptor Table
load_gdt:
    lgdt [gdt_descriptor]
    ret

; Switch to protected mode
switch_to_protected_mode:
    mov eax, cr0
    or eax, 0x00000001
    mov cr0, eax
    ret

; Print string (real mode)
print_string:
    mov ah, 0x0E
.loop:
    lodsb
    cmp al, 0
    je .done
    int 0x10
    jmp .loop
.done:
    ret

halt:
    hlt
    jmp halt

; ===== Data =====
boot_drive db 0

; Simple GDT
gdt_start:
    ; Null descriptor
    dq 0x0
    
    ; Code segment
    dw 0xFFFF                     ; Limit
    dw 0x0000                     ; Base low
    db 0x00                       ; Base mid
    db 10011010b                  ; Flags
    db 11001111b                  ; Granularity
    db 0x00                       ; Base high
    
    ; Data segment
    dw 0xFFFF
    dw 0x0000
    db 0x00
    db 10010010b
    db 11001111b
    db 0x00

gdt_end:

gdt_descriptor:
    dw gdt_end - gdt_start - 1
    dd gdt_start

; Boot signature
times 510 - ($ - $$) db 0
db 0x55, 0xAA