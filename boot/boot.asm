[BITS 16]
[ORG 0x7C00]

start:
    ; Text mode
    mov ax, 0x0003
    int 0x10

    ; Loading text
    mov si, loading1
    call print
    mov si, loading2
    call print

    ; Progress bar (~4 seconds)
    mov cx, 8
.bar:
    mov ah, 0x0E
    mov al, '#'
    int 0x10
    call delay
    call delay
    loop .bar

    ; Clear screen
    mov ax, 0x0003
    int 0x10

    ; Welcome
    mov si, welcome
    call print

shell:
    mov si, prompt
    call print
    mov di, buffer

.read:
    mov ah, 0
    int 0x16

    cmp al, 13
    je .enter

    cmp al, 8
    je .backspace

    stosb
    mov ah, 0x0E
    int 0x10
    jmp .read

.backspace:
    cmp di, buffer
    je .read
    dec di
    mov ah, 0x0E
    mov al, 8
    int 0x10
    mov al, ' '
    int 0x10
    mov al, 8
    int 0x10
    jmp .read

.enter:
    mov al, 0
    stosb
    call newline

    mov si, buffer
    mov di, cmd_help
    call strcmp
    je show_help

    mov di, cmd_version
    call strcmp
    je show_version

    mov di, cmd_ls
    call strcmp
    je show_ls

    mov si, unknown
    call print
    jmp shell

show_help:
    mov si, help
    call print
    jmp shell

show_version:
    mov si, version
    call print
    jmp shell

show_ls:
    mov si, lsout
    call print
    jmp shell

; -------- FUNCTIONS --------

print:
    mov ah, 0x0E
.next:
    lodsb
    cmp al, 0
    je .done
    int 0x10
    jmp .next
.done:
    ret

newline:
    mov ah, 0x0E
    mov al, 13
    int 0x10
    mov al, 10
    int 0x10
    ret

delay:
    push cx          ; 🔑 FIX
    mov cx, 0xFFFF
.wait:
    loop .wait
    pop cx           ; 🔑 FIX
    ret

strcmp:
.loop:
    mov al, [si]
    mov bl, [di]
    cmp al, bl
    jne .no
    cmp al, 0
    je .yes
    inc si
    inc di
    jmp .loop
.yes:
    mov ax, 0
    ret
.no:
    mov ax, 1
    ret

; -------- DATA --------

loading1 db 'MYOS',13,10,0
loading2 db 'Loading system...',13,10,0

welcome db 'Welcome to MYOS',13,10,0
prompt  db 'myos> ',0

help    db 'Commands: help version ls',13,10,0
version db 'MYOS version 0.1',13,10,0
lsout   db 'kernel boot shell',13,10,0
unknown db 'Unknown command',13,10,0

cmd_help    db 'help',0
cmd_version db 'version',0
cmd_ls      db 'ls',0

buffer times 64 db 0

times 510-($-$$) db 0
dw 0xAA55
