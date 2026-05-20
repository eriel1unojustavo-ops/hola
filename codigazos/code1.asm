%include "./pc_io.inc"
section .data
    separador db 10,'=========================',10,0
    cantidad db 10,'Cantidad: ',10,0

section .bss
    hexbuf resb 9

    cad resb 200
    palabra resb 200
    num resb 200

section .text
    global _start
    _start:

call .comparaciones
call .salida

;////////////////////////
;1.
.comparaciones:
    call getche
    mov cl, al
    mov al, '|'
    call putchar
    mov ebx, cad
    call .capturar
    mov edi, esi

    mov esi, 0
    .for_comparaciones:
        mov ah, [ebx+esi]
        cmp ah, 10
        je .endfor_comparaciones
    
            cmp cl, ah
            je .igual_que

            cmp cl, ah
            jg .mayor_que

            cmp cl, ah
            jl .menor_que

            .igual_que:
                mov al, '='
                xchg cl, al
                call putchar
                xchg cl, al
                call putchar
                xchg ah, al
                call putchar
                jmp .endcycle_comparaciones

            .mayor_que:
                mov al, '>'
                xchg cl, al
                call putchar
                xchg cl, al
                call putchar
                xchg ah, al
                call putchar
                jmp .endcycle_comparaciones

            .menor_que:
                mov al, '<'
                xchg cl, al
                call putchar
                xchg cl, al
                call putchar
                xchg ah, al
                call putchar

        .endcycle_comparaciones:
        mov al, 10
        call putchar
        inc esi
        jmp .for_comparaciones
    .endfor_comparaciones:
    call putchar

    ret
;////////////////////////
;2.
.ordenar_numeros:
    ;ordena los valores de una cadena del menor al mayor

    mov ebx, cad
    call .capturar
    dec esi
    dec esi

    mov edi, 0
    .for_ordenar_numeros:
        mov cl, [ebx+esi]

        cmp esi, 0
        jge .endfor_ordenar_numeros

        inc edi
        dec esi
        .for_ordenar_numeros
    .endfor_ordenar_numeros:

;////////////////////////
;3.

.salida:
    mov al, 10
    call putchar
    mov eax, 1
    mov ebx, 0
    int 80h

.capturar:
    ;mov ebx, cad
    mov esi, 0
    .for_capturar:
        call getche
        mov byte[ebx+esi], al
        cmp al, 10
        je .endfor_capturar

        inc esi
        jmp .for_capturar
    .endfor_capturar:

    inc esi
    mov byte[ebx+esi], 0
    ret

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
