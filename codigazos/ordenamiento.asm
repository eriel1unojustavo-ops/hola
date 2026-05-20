%include "./pc_io.inc"

section .data
    txt_interrupcion db 10, 'Continuar (Enter): ', 0
    txt00 db 10,'Cociente: ',0
    txt01 db 10,'Residuo:  ',0

    cad_data db '233411111178', 0

section .bss
    hexbuf resb 9
    cad_bss resb 100

section .text
global _start
_start:

;Inicialización
 ;/////////////////////
    ;mov ebx, cad_data
    ;call medirArreglo
    ;mov edx, cad_data
    ;call puts

    ;mov ebx, cad_bss
    ;call capturarArreglo
    ;call medirArreglo
    ;dec esi
 ;/////////////////////

;call metodoSeleccion
;call metodoInsercion
;call metodoBurbuja
call radixSort

mov al, 10
call putchar
;mov edx, cad_data
;call puts
call salida

;/////////////////////
metodoSeleccion:

    ;ESI tiene actualmente el tamaño del arreglo
    dec esi

    mov edi, 0
    .whileSeleccion:
        cmp edi, esi
        jg .endwhileSeleccion

            push edi                  ;guardamos la posición de la primera AH 
            mov ah, [ebx+edi]         ;AH contiene el numero más chico

            inc edi
            .forSeleccion:
                cmp edi, esi
                jg .endforSeleccion
            
                    mov al, [ebx+edi]       ;AL contiene el valor con el que se estará comparando AH
                    cmp ah, al
                    jng .esMenorSeleccion   ;Si Ah no es más grande que AL 'tonces omite la parte de abajo
                        xchg ah, al         ;AL es menor a AH, por lo tanto, cambian de valor
                        mov ecx, edi        ;y se guarda la posición de este en ECX
                    .esMenorSeleccion:

                inc edi
                jmp .forSeleccion
            .endforSeleccion:
        

            pop edi                 ;recuperamos la posición original de la primera AH
            mov al, [ebx+edi]       ;guardamos el contenido de [ebx+edi] en AL, que habia sido el primer valor de referencia
            
            cmp ah, al              ;nos aseguramos de que AH y AL no sean el mismo valor
            je .endcycleSeleccion

            mov byte[ebx+edi], ah   ;y cargamos [ebx+edi] con el valor más chico (AH)
            mov byte[ebx+ecx], al   ;mandamos AL a su nueva posición

        .endcycleSeleccion:
        inc edi
        jmp .whileSeleccion
    .endwhileSeleccion:

    mov al, 10
    call putchar

    ret
;/////////////////////
metodoInsercion:
    
    ;ESI tiene actualmente el tamaño del arreglo
    dec esi

    mov edi, 1
    .forInsercion:
        cmp edi, esi
        jg .endforInsercion

            push edi
            .whileInsercion:

                cmp edi, 0
                je .endwhileInsercion

                mov al, [ebx+edi] 
                mov ah, [ebx+edi-1]

                cmp al, ah
                jnl .endwhileInsercion

                    mov byte[ebx+edi-1], al
                    mov byte[ebx+edi], ah

                dec edi
                jmp .whileInsercion
            .endwhileInsercion:
            pop edi

        inc edi
        jmp .forInsercion
    .endforInsercion:
    

    ret
;/////////////////////
metodoBurbuja:

    ;ESI tiene actualmente el tamaño del arreglo
    dec esi

    .for1Burbuja:
        cmp esi, 0
        je .endfor1Burbuja

            mov edi, 0
            .for2Burbuja:
                cmp edi, esi
                je .endfor2Burbuja

                    mov al, [ebx+edi]
                    mov ah, [ebx+edi+1]

                    cmp al, ah
                    jng .endcyclefor2Burbuja

                        mov byte[ebx+edi], ah
                        mov byte[ebx+edi+1], al

                .endcyclefor2Burbuja:
                inc edi
                jmp .for2Burbuja
            .endfor2Burbuja:

        dec esi
        jmp .for1Burbuja
    .endfor1Burbuja:


    ret
;/////////////////////
radixSort:

    mov cl, 100
    mov eax, 100
    mov esi, hexbuf
    call printHex

    mov al, 10
    calll putchar

    div cx

    ret

;/////////////////////
;FUNCIONES AUXILIARES:
    medirArreglo:
        ;mide la cantidad de elementos de un arreglo siempre que el último de ellos se un diez o un cero
        ;La variable/constante de arreglo debe ser movida a ebx antes de usar esta función
        ;Altera el contenido de esi

        mov esi, 0
        .forMedirArreglo:
            cmp byte[ebx+esi], 10
            je .endforMedirArreglo
            cmp byte[ebx+esi], 0
            je .endforMedirArreglo
                inc esi
            jmp .forMedirArreglo
        .endforMedirArreglo:

        ret

    capturarArreglo:
        ;La variable de arreglo debe ser movida a ebx antes de usar esta función.
        ;Altera el contenido de arreglo_bss y esi
        ;  Nota Importante: esta función agrega dos valores extra al arreglo, un enter y un cero
        ;al final del arreglo.

        mov esi, 0
        .whileCapturarArreglo:
            
            call getche
            mov byte[ebx+esi], al
            cmp al, 10
            je .endwhileCapturarArreglo

            inc esi
            jmp .whileCapturarArreglo
        .endwhileCapturarArreglo:

        inc esi
        mov byte[ebx+esi], 0

        ret

    interrupcion:
        ;función para detener o continuar con la ejecución de un programa.
        ;Importante: Esta función altera EAX y EDX.

        mov eax, 0
        push eax
        mov edx, txt_interrupcion
        call puts
        call getche
        cmp al, 10
        je .continuar
            ret
        .continuar:
        pop eax
        ret

    salida:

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
