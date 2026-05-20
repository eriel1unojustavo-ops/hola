%include "./pc_io.inc"
section .data:


section .bss
    cad resb 100
    dirs resd 50
    tam resb 50
    simbolos  resb 100

    

section .text:
global _start:
_start:

call capturar
call palabras
call salida

;|||||||||||||||||||||||||||||||||||||||||||||||||||||||||
capturar:
;captura cadenas

    mov ebx, cad
    mov esi, 0

    for0:
        call getche
        mov [ebx+esi], al 

        cmp al, 10
        je endfor0

        inc esi
        jmp for0
    endfor0:

ret
;|||||||||||||||||||||||||||||||||||||||||||||||||||||||||
palabras:

    mov ebx, cad
    mov esi, 0
    mov al, '0'

    for1:
        cmp byte[ebx+esi], 10
        je endfor1

        add al, 1

        inc esi
        jmp for1
    endfor1:

    call putchar

ret
;|||||||||||||||||||||||||||||||||||||||||||||||||||||||||
recorrer:
ret

;|||||||||||||||||||||||||||||||||||||||||||||||||||||||||
salida:
;------------

mov al, 10
call putchar

mov eax, 1
mov ebx, 0
int 80h