%include "./pc_io.inc"
section .data:
    cad db '0110111100011000' ; -> 6F18

section .bss
    hexbuf resb 9  

section .text:
global _start:
_start:

    mov ax, 0
    mov ebx, cad
    
    mov esi, 0
    for:
        cmp esi, 16
        je endfor

            mov cl, '0'
            sub cl, byte[ebx+esi]
            rcl ax, 1

        inc esi
        jmp for
    endfor:
        
    mov esi, hexbuf     ; 12h
    call printHex

;////////////////////////////////////////
; Hacer un código que convierta un numero a otro usando máscaras
;////////////////////////////////////////
salida:
;------------

    mov al, 10
    call putchar

    mov eax, 1
    mov ebx, 0
    int 80h

;////////////////////////////////////////
printHex:
    ;en eax el valor a convertir mostrar en hexadecimal
    pushad
    mov edx, eax
    mov ebx, 0fh
    mov cl, 28
    .nxt: shr eax,cl
    .msk: and eax,ebx
    cmp al, 9
    jbe .menor
    add al,7
    .menor:add al,'0'
    mov byte [esi],al
    inc esi
    mov eax, edx
    cmp cl, 0
    je .print
    sub cl, 4
    cmp cl, 0
    ja .nxt
    je .msk
    .print: mov eax, 4
    mov ebx, 1
    sub esi, 8
    mov ecx, esi
    mov edx, 8
    int 80h
    popad
    ret
