[BITS 16]
[ORG 0x0600]

; --------------------
; Clear screen
; --------------------
mov ax,0x0003
int 0x10

; --------------------
; Welcome message
; --------------------
mov si, msg
call print

; --------------------
; Shell buffer
; --------------------
mov bx,0

shell_loop:
    mov ah,0
    int 0x16        ; wait for key
    cmp al,13
    je check_command

    cmp al,8        ; backspace
    je backspace

    mov ah,0x0E
    int 0x10

    mov [buffer+bx], al
    inc bx
    jmp shell_loop

backspace:
    cmp bx,0
    je shell_loop
    dec bx
    mov ah,0x0E
    mov al,8
    int 0x10
    mov al,' '
    int 0x10
    mov al,8
    int 0x10
    jmp shell_loop

check_command:
    mov byte [buffer+bx],0  ; null terminate

    ; check help
    mov si, buffer
    mov di, help_cmd
    call simple_cmp
    cmp al,1
    je do_help

    ; check clear
    mov si, buffer
    mov di, clear_cmd
    call simple_cmp
    cmp al,1
    je do_clear

    ; check version
    mov si, buffer
    mov di, version_cmd
    call simple_cmp
    cmp al,1
    je do_version

    ; check ls
    mov si, buffer
    mov di, ls_cmd
    call simple_cmp
    cmp al,1
    je do_ls

    ; check search
    mov si, buffer
    mov di, search_cmd
    call starts_with
    cmp al,1
    je do_search

    ; unknown command
    mov si, unknown_text
    call print
    jmp print_prompt

; --------------------
; Commands
; --------------------
do_help:
    mov si, help_text
    call print
    jmp print_prompt

do_clear:
    mov ax,0x0003
    int 0x10
    jmp print_prompt

do_version:
    mov si, version_text
    call print
    jmp print_prompt

do_ls:
    mov si, files_list
    call print
    jmp print_prompt

do_search:
    mov si, buffer
    add si,7           ; skip "search "
    mov di, files_list

search_loop:
    mov al,[si]
    cmp al,0
    je not_found
    mov bx,di
compare_file:
    mov al,[si]
    cmp al,[bx]
    jne next_file
    cmp al,0
    je found
    inc si
    inc bx
    jmp compare_file
next_file:
.next_space:
    inc di
    mov al,[di]
    cmp al,' '
    je search_loop
    cmp al,0
    je not_found
    jmp .next_space
found:
    mov si, file_found_text
    call print
    jmp print_prompt
not_found:
    mov si, file_not_found
    call print
    jmp print_prompt

print_prompt:
    mov bx,0
    mov si, prompt
    call print
    jmp shell_loop

; --------------------
; Print routine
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
; String compare
; --------------------
simple_cmp:
    xor al,al
.next_char_cmp:
    mov bl,[si]
    mov bh,[di]
    cmp bl,bh
    jne .not_equal
    cmp bl,0
    je .equal
    inc si
    inc di
    jmp .next_char_cmp
.not_equal:
    xor al,al
    ret
.equal:
    mov al,1
    ret

starts_with:
    xor al,al
.next_sw:
    mov bl,[di]
    cmp bl,0
    je .equal
    mov bh,[si]
    cmp bl,bh
    jne .done
    inc si
    inc di
    jmp .next_sw
.equal:
    mov al,1
.done:
    ret

; --------------------
; Data
; --------------------
msg db "Welcome to MyOS!",0
prompt db "myos> ",0
buffer db 32 dup(0)

help_cmd db 'help',0
help_text db 'Commands: help, clear, version, ls, search',0

clear_cmd db 'clear',0
version_cmd db 'version',0
version_text db 'MyOS v0.1',0

ls_cmd db 'ls',0
search_cmd db 'search',0
files_list db 'file1.txt file2.doc readme.md',0
file_found_text db 'File found!',0
file_not_found db 'File not found!',0

unknown_text db 'Unknown command',0
