%include "./pc_io.inc"
section .data
    separador db 10,'=========================',10,0
    cantidad db 10,'Cantidad: ',10,0

section .bss
    hexbuf resb 9

    cad resb 200    ;<- estaba en 10
    palabra resb 200
    num resb 200

section .text
    global _start
    _start:

;call .capturar
;call .contar_palabras
;call .buscar_palabra
;call .palabras_invertidas
;call .compuertas
;call .leer_al_reves
;call .cadena_binario
;call .rotar_cadena
;call .insertar_palabra
;call .eliminar_palabra
call .salida

;////////////////////////////////
;1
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
;////////////////////////////////
;2
.contar_palabras:

    mov ebx, cad
    call .capturar

    mov dh, '1'
    mov ebx, cad
    mov esi, 0
    .for_cont_palbs:
        mov al, [ebx+esi]
        cmp al, 10
        je .endfor_cont_palbs

        cmp al, ' '
        jne .endcycle_cont_palbs

            cmp byte[ebx+esi-1], ' '
            je .endcycle_cont_palbs
                add dh, 1

        .endcycle_cont_palbs:
        inc esi
        jmp .for_cont_palbs
    .endfor_cont_palbs:
    
    cmp esi, 0                  ;no hay ninguna palabra
    jne .fin_contar_palabras
        mov dh, '0'

    ;---- ---- ---- ----
    .fin_contar_palabras:
        mov al, 10
        call putchar
        mov al, dh
        call putchar
        ret
;////////////////////////////////
;3
.buscar_palabra:

    mov ebx, cad
    call .capturar      ;capturamos la cadena
    mov ebx, palabra
    call .capturar      ;capturamos la palabra
    dec esi
    dec esi
    mov ecx, esi        ;guardamos el tamaño de la palabra
    
    mov edx, separador
    call puts
    mov edx, 0
    mov dh, '0'         ;cantidad de palabras
    mov esi, 0          ;recorre cadena
    mov edi, 0
    .for_buscar_palabra:

        mov ebx, cad
        mov al, [ebx+esi]
        call putchar
        
        mov ebx, palabra
        mov ah, [ebx+edi]
        xchg ah, al
        call putchar
        xchg ah, al

        push eax
        mov al, 10
        call putchar
        pop eax

        cmp al, 10
        je .endfor_buscar_palabra

        cmp al, ah
        jne .endcycle_buscar_palabra
            cmp edi, ecx
            je .palabra_completa
                inc edi
                inc esi
                jmp .for_buscar_palabra
            
            .palabra_completa:
                mov ebx, cad
                mov al, [ebx+esi+1]
                cmp al, ' '
                je .sig_palb_complt
                cmp al, 10
                je .sig_palb_complt
                    jmp .endcycle_buscar_palabra
                .sig_palb_complt:

                    add dh, 1
                    mov edi, 0
                    inc esi
                    jmp .for_buscar_palabra

        .endcycle_buscar_palabra:
        mov edi, 0
        inc esi
        jmp .for_buscar_palabra
    .endfor_buscar_palabra:

    push edx
    mov edx, separador
    call puts
    mov edx, cantidad
    call puts
    pop edx
    mov al, dh
    call putchar
    ret
;////////////////////////////////
;4
.palabras_invertidas:
    mov ebx, cad
    call .capturar
    dec esi
    mov byte[ebx+esi], ' '

    mov ecx, 0          ;limpiamos ecx
    mov edi, 0          ;tamaño de la palabra
    mov esi, 0          ;tamaño de la cadena
    .for_palabras_invertidas:

        mov al, [ebx+esi]
        cmp al, 0                           ;final de la cadena
        je .endfor_palabras_invertidas

        cmp al, ' '                         ;cuando se tope con un espacio...
        je .sig_palabra_invertida
        cmp al, 10                          ;... o con un enter...
        je .sig_palabra_invertida
            jmp .endcycle_palabras_invertidas; (no fue ni espacio y enter)
            
            .sig_palabra_invertida:         ;... imprimirá desde la última hasta la primera letra
            mov ebx, cad
            push esi
            dec esi
            .for_invertir_palabra:
                mov al, [ebx+esi]
                call putchar
                cmp edi, 0
                je .endfor_invertir_palabra

                dec esi
                dec edi
                jmp .for_invertir_palabra
            .endfor_invertir_palabra:
            
            mov al, ' '
            call putchar
            pop esi
            inc esi
            mov edi, 0
            jmp .for_palabras_invertidas

        .endcycle_palabras_invertidas:
        inc edi
        inc esi
        jmp .for_palabras_invertidas
    .endfor_palabras_invertidas:
    ret
;////////////////////////////////
;5
.leer_al_reves:
    ;el orden de las palabras está invertido
    
    mov ebx, cad
    call .capturar
    dec esi
    cmp esi, 1
    je .fin_leer_al_reves
    mov byte[ebx+esi], ' '

    mov edi, 0
    .for_leer_al_reves:
        mov eax, [ebx+esi]

        cmp esi, 0
        je .endfor_leer_al_reves        
        cmp al, ' '
        je .sig_leer_al_reves
            push eax
            inc edi
            dec esi
            jmp .for_leer_al_reves

       .sig_leer_al_reves:

            .for_lee_rev:
                cmp edi, 0
                je .endfor_lee_rev
                    pop eax
                    call putchar
                dec edi
                jmp .for_lee_rev
            .endfor_lee_rev:
        
        mov al, ' '
        call putchar
        mov edi, 0
        dec esi
        jmp .for_leer_al_reves
    .endfor_leer_al_reves:

    ;queda una palabra en la pila
    ;la imprimimos manualmente
    
    call putchar
    .for_lee_rev2:
        cmp edi, 0
        je .endfor_lee_rev2
            pop eax
            call putchar
            dec edi
        jmp .for_lee_rev2
    .endfor_lee_rev2:

    .fin_leer_al_reves:
    ret

;////////////////////////////////
;6.
.cadena_binario:
    ;imprime los valores binarios de una cadena
    mov ebx, cad
    call .capturar

    mov esi, 0
    .for_cadena_binario:
        mov cl, [ebx+esi]
        cmp cl, 10
        je .endfor_cadena_binario

            mov edi, 0
            .for_cadbin:
                cmp edi, 8
                je .endfor_cadbin

                mov al, '0'
                rcl cl, 1
                adc al, 0
                call putchar

                inc edi
                jmp .for_cadbin
            .endfor_cadbin:

            mov al, ' '
            call putchar
        
        inc esi
        jmp .for_cadena_binario
    .endfor_cadena_binario:
    ret
;////////////////////////////////
;.7
.rotar_cadena:
    ;rota los caracteres de la cadena de izquierda a derecha o de derecha a izquierda
    mov ebx, cad
    call .capturar
    dec esi
    dec esi

    cmp esi, 0
    je .endwhile_rotar_cadena

    .while_rotar_cadena:
        call getche
        cmp al, 'a'
        je .izquierda_rotar
        cmp al, 'd'
        je .derecha_rotar
        jmp .endwhile_rotar_cadena

        .izquierda_rotar:
            mov al, 8
            call putchar
            mov edi, 0
            mov al, [ebx+edi]
            push eax
            mov edi, 1
            .for_rotar_izq:
                cmp edi, esi
                je .endfor_rotar_izq

                mov al, [ebx+edi]
                mov byte[ebx+edi-1], al

                inc edi
                jmp .for_rotar_izq
            .endfor_rotar_izq:
            
            mov al, [ebx+edi]
            mov byte[ebx+edi-1], al
            pop eax
            mov byte[ebx+edi], al
            mov edx, cad
            call puts
            jmp .while_rotar_cadena

        .derecha_rotar:
            mov al, 8
            call putchar
            mov edi, esi
            mov al, [ebx+edi]
            push eax
            dec edi
            .for_rotar_der:
                cmp edi, 0
                je .endfor_rotar_der

                mov al, [ebx+edi]
                mov byte[ebx+edi+1], al

                dec edi
                jmp .for_rotar_der
            .endfor_rotar_der:
            
            mov al, [ebx+edi]
            mov byte[ebx+edi+1], al
            pop eax
            mov byte[ebx+0], al
            mov edx, cad
            call puts
            jmp .while_rotar_cadena

    .endwhile_rotar_cadena:

    ret
;////////////////////////////////
;.8
.insertar_palabra:
    ;introduce una cadena y después agrega la palabra que desees
    
    mov ebx, cad
    call .capturar
    
    .while_insertar_palabra:
            mov byte[ebx+esi-1], ' '
            push esi
            mov al, 10
            call putchar
            
            mov ebx, palabra
            call .capturar
            mov byte[ebx+esi-1], ' '
            mov ecx, esi
            cmp ecx, 1
            je .endwhile_insertar_palabra

            mov edi, 0
            pop esi
            .for_insertar_palabra:
                mov ebx, palabra
                mov al, [ebx+edi]
                mov ebx, cad
                mov byte[ebx+esi], al
                cmp edi, ecx
                je .endfor_insertar_palabra

                inc edi
                inc esi
                jmp .for_insertar_palabra
            .endfor_insertar_palabra:
            inc esi
            mov byte[ebx+esi], 0
            mov edx, cad
            call puts
        jmp .while_insertar_palabra
    .endwhile_insertar_palabra:
    pop esi
    ret
;////////////////////////////////
;.9
.eliminar_palabra:
    mov ebx, cad
    call .capturar

    mov edx, cad
    .while_eliminar:
        call getche
        cmp al, 's'
        jne .endwhile_eliminar
            mov al, 8
            call putchar

            .for_eliminar_palabra:                
                cmp esi, 0
                je .endfor_eliminar_palabra
                cmp byte[ebx+esi], ' '
                je .endfor_eliminar_palabra

                mov byte[ebx+esi], 0

                dec esi
                jmp .for_eliminar_palabra
            .endfor_eliminar_palabra:
        mov byte[ebx+esi], 10
        call puts
        cmp esi, 0
        je .endwhile_eliminar
        jmp .while_eliminar
    .endwhile_eliminar:
    mov al, 8
    call putchar

    .fin_eliminar_palabra:
    ret
;////////////////////////////////
.compuertas:
    ;AND
    .for_AND:
        mov al, 10
        call putchar
        call getche
        mov bh, al
        mov al, '&'
        call putchar
        call getche
        mov bl, al

        cmp bl, 'f'
        je .for_OR

        cmp bh, bl
        jne .for_AND

            mov al, '@'
            call putchar
        jmp .for_AND

    ;OR
    .for_OR:
        mov al, 10
        call putchar
        call getche
        mov ah, al
        push eax
        mov al, '?'
        call putchar
        call getche
        mov bh, al
        mov al, '|'
        call putchar
        call getche
        mov bl, al

        cmp bl, 'f'
        je .fin_compuertas

        pop eax
        cmp ah, bh
        je .for_OR
        cmp ah, bl
        je .for_OR
            mov al, '#'
            call putchar
            jmp .for_OR

    .fin_compuertas:
    ret
;////////////////////////////////

.salida:
    mov al, 10
    call putchar
    mov eax, 1
    mov ebx, 0
    int 80h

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
