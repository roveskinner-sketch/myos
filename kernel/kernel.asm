[BITS 16]
[ORG 0x7C00]

; Clear screen
mov ax, 0x0003
int 0x10

; Print prompt
mov si, prompt
call print

main_loop:
    mov ah, 0x00
    int 0x16          ; wait for key

    cmp al, 13        ; Enter?
    je new_prompt

    ; Echo key
    mov ah, 0x0E
    int 0x10
    jmp main_loop

new_prompt:
    ; New line
    mov ah, 0x0E
    mov al, 0x0D
    int 0x10
    mov al, 0x0A
    int 0x10

    ; Print prompt again
    mov si, prompt
    call print
    jmp main_loop

print:
    mov ah, 0x0E
.next_char:
    lodsb
    cmp al, 0
    je .done
    int 0x10
    jmp .next_char
.done:
    ret

prompt db "myos> ",0

times 1024-($-$$) db 0   ; pad bootloader + kernel
dw 0xAA55

