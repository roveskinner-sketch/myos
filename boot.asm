[BITS 16]
[ORG 0x7C00]

; Clear screen
mov ax, 0x0003
int 0x10

; Print welcome message
mov si, msg
call print

; Print prompt
mov si, prompt
call print

; Infinite loop
jmp $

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

msg db "Welcome to MyOS!",0
prompt db "myos> ",0

; Pad to 510 bytes
times 510-($-$$) db 0

; Boot signature
dw 0xAA55
