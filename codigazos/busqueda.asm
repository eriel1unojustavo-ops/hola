%include "./pc_io.inc"

section .data
    txt00 db 10,'Buscar: ',0
    txt01 db 10,'Posicion: ',0
    txt02 db 10,'|x| Numero no encontrado.',0
    txt03 db 10,'Iteraciones',0
    txt04 db 10, 'Continuar (Enter): ', 0
    ;cad_data db '42803', 0
    cad_data db 1,3,4,7,  8,9,15,19, 22,23,24,26, 30,31,40,50, 0

section .bss
    hexbuf resb 9
    cad_bss resb 100

section .text
global _start
_start:

;Inicialización
 ;/////////////////////
    mov ebx, cad_data
    call .medirArreglo
    dec esi
    mov edx, cad_data
    call puts

    ;mov ebx, cad_bss
    ;call .capturarArreglo
    ;call .medirArreglo
    ;dec esi
 ;/////////////////////

;call .busquedaLineal
call .busquedaBinaria

call .salida

;/////////////////////
.medirArreglo:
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

;/////////////////////
.capturarArreglo:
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

;/////////////////////
.busquedaLineal:
    ;Método de busqueda busqueda lineal

        mov edx, txt00
        call puts
        call getche

        mov edi, 0
        .whileBusquedaLineal:
            cmp edi, esi
            jg .noEncontradoBusquedaLineal
            cmp byte[ebx+edi], al
            je .endwhileBusquedaLineal

            inc edi
            jmp .whileBusquedaLineal
        .endwhileBusquedaLineal:

        mov edx, txt01
        call puts
        mov eax, edi
        inc eax
        mov esi, hexbuf
        call printHex
        dec eax
        ret

        .noEncontradoBusquedaLineal:
        mov edx, txt02
        call puts
        ret

;/////////////////////
.busquedaBinaria:
    ; Método de búsqueda busqueda binaria.
    ; El arreglo debe estar ordenado de menor a mayor.
    
    mov ch, 01h         ; <- Número a buscar
    mov edi, 0          ; <- Límite inferior
    .whileBusquedaBinaria:
        
        ;si el limite inferior es mayor al superior,
        ;es porque nunca se encotró el número
        cmp edi, esi
        jg .noEncontradoBusquedaBinaria

        ;sumar limite inferior y superior 
        mov eax, 0
        add eax, edi        ;inferior
        add eax, esi        ;superior
        
        ;dividir la suma entre dos
        mov cl, 2
        div cl
        mov ah, 0
        mov cl, [ebx+eax]
        
          ;imprimir la posición en hedx
          push esi
          mov esi, hexbuf
          call printHex
          pop esi
          push eax

          ;imprimir el contenido en hedx
          push eax
          push esi
          mov al, 10
          call putchar
          mov al, cl
          mov esi, hexbuf          
          call printHex
          call .interrupcion
          pop esi
          pop eax

        ;¿es CL igual al número que buscamos?
        cmp cl, ch
        je .endwhileBusquedaBinaria

        ;¿es CL mayor al número que buscamos?
        cmp cl, ch
        jng .mayorBusquedaBinaria           ;si no es así, saltamos a las otras comparaciones
            movzx esi, ax
            dec esi
        .mayorBusquedaBinaria:

        ;¿es CL menor al número que buscamos?
        cmp cl, ch
        jnl .menorBusquedaBinaria
            movzx edi, ax
            inc edi
        .menorBusquedaBinaria:

        .endcycleBusquedaBinaria:
        pop eax

        jmp .whileBusquedaBinaria
    .endwhileBusquedaBinaria:
    
    mov edx, txt01
    call puts
    pop eax
    mov esi, hexbuf
    call printHex
    ret

    .noEncontradoBusquedaBinaria:
    mov edx, txt02
    call puts
    ret

;/////////////////////

.interrupcion:
    ;función para detener o continuar con la ejecución de un programa.
    ;Importante: Esta función altera EAX y EDX.

    mov eax, 0
    push eax
    mov edx, txt04
    call puts
    call getche
    cmp al, 10
    je .continuar
        ret
    .continuar:
    pop eax
    ret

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
