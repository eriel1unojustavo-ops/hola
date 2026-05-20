%include "./pc_io.inc"
;experimentos con xlat

section .data:
    txt0 db 'cantidad: ',0
    tabla1 db 'hace frio afuera',10,0
    separador db 10,'=========================',10,0

section .bss
    cad resb 100
    dirs resd 50
    tam resb 50
    simbolos  resb 100


section .text:
global _start:
_start:

call capturar
;mov eax, cad
;add eax, 4

call palabras
call recorrer
call salida

;|||||||||||||||||||||||||||||||||||||||||||||||||||||||||
capturar:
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

mov edx, cad
call puts

mov ebx, cad
mov esi, 0
mov cl, '1'
mov al, 1
for10:
    push eax
    xlat

    cmp al, ' '
    jne seguir

    cmp al, [ebx+esi]
    je seguir
        add cl, 1

    seguir:

    cmp al, 0
    je endfor10

    pop eax
    add al, 1
    inc esi
    jmp for10
endfor10:

mov edx, txt0
call puts

pop eax
xchg al, cl
call putchar

;------------
mov edx, separador
call puts
ret

;|||||||||||||||||||||||||||||||||||||||||||||||||||||||||
recorrer:
mov ebx, cad
mov esi, 0
mov edi, 0
mov cl, '0'

for1:
    cmp byte[ebx + esi], 10
    je endfor1

    cmp byte[ebx + esi], ' '
    jne next0

        mov ebx, tam
        mov byte[ebx+edi], cl
        mov ebx, cad
    
        mov ebx, cad
        mov al, byte[ebx+esi]

        mov ebx, dirs
        mov byte[ebx+esi], al

        pop esi
        mov ebx, cad
        inc edi
        mov cl, '/'

    next0:
        add cl, 1

    mov edx, cad
    call puts
    next1:

    next2:

    inc esi
    jmp for1
endfor1:


mov ebx, tam
mov byte[ebx+edi], cl
mov edx, tam
call puts

;------------
mov edx, separador
call puts
ret

;|||||||||||||||||||||||||||||||||||||||||||||||||||||||||
salida:
;------------

mov al, 10
call putchar

mov eax, 1
mov ebx, 0
int 80h

;|||||||||||||||||||||||||||||||||||||||||||||||||||||||||
;en eax el valor a convertir mostrar en hexadecimal
printHex:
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

blabla:

          push esi
        mov esi, 0
        mov al, 0
        forr:
            cmp cl, al
            je endforr
            inc esi
            jmp forr
        endforr:
        pop esi
ret