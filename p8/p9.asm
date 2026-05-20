%include "./pc_io.inc"
section .data
    txt00 db 10,'Tamanio del arreglo: ',0
    txt01 db 10,'Ingresar valor decimal de tres digitos: ',0
    
    ;cad db '0000000001100100' ; -> 064h
    ;arr db '89534',0

section .bss
    hexbuf resb 9
    decimal resb 10  
    cad resd 100
    arr resd 100

section .text
global _start
_start:

    ;call .capturarDecimal
    ;call .printDecimal
    call .capturarArreglo
    call .imprimirArreglo
    call .salida


;////////////////////////////////////////
;1.
 .capturarDecimal:
    ;captura valores en decimal de tres digitos

    ;Los siguientes son los registros con los que etaremos trabajando.
    ;Lo que sea que contengan se guardará y se recuperará al final de la función.
    ;Menos EAX, que guardará el número que estamos capturando
    push esi
    push ecx
    push edx

    mov esi, 0
    mov eax, 0
    mov cl, 100

    .forCapturarDecimal:
        cmp esi, 3
        je .endforCapturarDecimal

            ;Primer digito se multiplica por 100 (cl)
            ;Segundo digito se multiplica por 10 (cl)
            ;Tercer digito se multiplica por 1   (cl)
            call getche
            sub al, '0'
            mul cl
            push eax
            
            ;tenemos que ir reduciendo de centena a decena y de decena a unidad.
            ;para eso estaremos dividiendo entre 10. 
            movzx eax, cl
            mov cl, 10
            div cl
            mov cl, al

        inc esi
        jmp .forCapturarDecimal
    .endforCapturarDecimal:

    mov eax, 0
    pop edx
    add eax, edx
    pop edx
    add eax, edx
    pop edx
    add eax, edx

    mov cl, 0   ;si quieres comprobar, pon 1
    cmp cl, 1
    je .comprobacionCapturarDecimal

    ;regresamos los valores originales de estos registros
    
    pop edx
    pop ecx
    pop esi
    ret

    .comprobacionCapturarDecimal:
        
        ;---------------
        push eax
        mov al, 10
        call putchar
        pop eax

        push esi
        mov esi, hexbuf
        call printHex
        pop esi

        push eax
        mov al, 10
        call putchar
        pop eax

        ;regresamos los valores originales de estos registros
        pop esi
        pop ecx
        pop edx

        ret
        ;---------------

;////////////////////////////////////////
;2.
 .printDecimal:
    ;imprime valores en decimal de tres digitos

    ;Registros utilizados:
    push eax
    push ecx
    push esi
    ;Guardamos el contenido original de estos registros en la pila

    ;mov ax, 065h     ; 539d <- valor de prueba
    mov cl, 100
    mov esi, 0
    .forPrintDecimal:
        cmp esi, 3
        je .endforPrintDecimal

        div cl
        cmp esi, 2              ; ya está en el últimos digito, por lo tanto, el cociente (AL) dará cero
        jne .sigPrintDecimal
            xchg al, ah         ; y como lo que nos interesa ahora es el residuo (AH), hacemos xchg
        .sigPrintDecimal:
        add al, '0'
        call putchar
        mov al, 0
        xchg al, ah             ;movemos el residuo (AH) a (AL), ya que es nuestro nuevo valor
        push eax

        movzx ax, cl            ;CL ahora es igual al valor anterior entre diez
        mov cl, 10
        div cl
        mov ax, cx
        
        pop eax
        inc esi
        jmp .forPrintDecimal
    .endforPrintDecimal:

    pop esi
    pop ecx
    pop eax
    ;Recuperamos el contenido original de estos registros
    
    ret

;////////////////////////////////////////
;4.
 .capturarArreglo:
    ;capturar un arreglo de numeros de 3 digitos
    push eax
    push ebx
    push ecx
    push edx
    push edi

    mov edx, txt00
    call puts
    call getche
    sub al, '0'

    movzx esi, al
    mov ebx, arr
    mov edi, 0
    .forCapturarArreglo:
        cmp edi, esi
        je .endforCapturarArreglo
        
            mov edx, txt01
            call puts
            call .capturarDecimal
            mov dword[ebx+edi], eax

        inc edi
        jmp .forCapturarArreglo
    .endforCapturarArreglo:
    
    ;ESI queda alterada al final, para conocer el tamaño del arreglo
    pop edi
    pop edx
    pop ecx
    pop ebx
    pop eax

    ret

;////////////////////////////////////////
;5.
 .imprimirArreglo:
    ;Imprime un arreglo de numeros de tres digitos
    ;El tamaño de dicho arreglo ya debe estar guardado en ESI

    mov al, 10
    call putchar
    mov al, '['
    call putchar

    mov ebx, arr
    mov edi, 0
    .forImprimirArreglo:
        cmp edi, esi
        je .endforImprimirArreglo

            mov ax, [ebx+edi]
            call .printDecimal
            mov al, ','
            call putchar

        inc edi
        jmp .forImprimirArreglo
    .endforImprimirArreglo:

    mov al, 8
    call putchar
    mov al, ']'
    call putchar
    mov al, 10
    call putchar

    ret

;////////////////////////////////////////

.salida:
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
