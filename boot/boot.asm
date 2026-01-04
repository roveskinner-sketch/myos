[BITS 16]
[ORG 0x7C00]

; --------------------
; Simple bootloader - loads kernel
; --------------------
mov si, msg
call print

; Set load address for kernel
mov ax,0x0000
mov es,ax
mov bx,0x0600        ; load kernel at 0x0000:0x0600

mov ah,0x02          ; BIOS read sector
mov al,0x01          ; 1 sector
mov ch,0x00          ; cylinder
mov cl,0x02          ; sector 2 (kernel)
mov dh,0x00          ; head
mov dl,0x80          ; drive (floppy or first disk)
int 0x13

; Jump to kernel
jmp 0x0000:0x0600

; --------------------
; Print string routine
; --------------------
print:
    mov ah,0x0E
.next_char:
    lodsb
    cmp al,0
    je .done
    int 0x10
    jmp .next_char
.done:
    ret

; --------------------
; Data
; --------------------
msg db "Booting MyOS...",0

; Pad to 510 bytes
times 510-($-$$) db 0
dw 0xAA55
