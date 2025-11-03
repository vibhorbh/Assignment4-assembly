; //****************************************************************************************************************************
; //Program name: "display_array". This program receives a pointer to an array of 64-bit floats
; //              and a count. It iterates through the array, converting each float to a string
; //              using 'ftoa' and printing it to stdout, followed by a newline.
; //
; //This file is part of the software program "Sum of Values".
; //****************************************************************************************************************************
; //=======1=========2=========3=========4=========5=========6=========7=========8=========9=========0=========1=========2=========3**//
;
; //Author information
; //  Author name: Vibhor Bhargava
; //  Author email: vibhor.b@csu.fullerton.edu
; //  CWID: 885160317
; //  Class: 240-13 Section 13
; //
; //Program information
; //  Program name: Sum of Values
; //  Programming languages: X86 Assembly (NASM)
; //
; //Purpose
; //  The purpose of this file is to print the contents of the float array to the console,
; //  with each number on a new line, for user verification.
; //
; //This file
; //   File name: display_array.asm
; //   Language: x86 (NASM syntax)
; //   Compile: nasm -f elf64 -o outputarray.o -l outputarray.lis outputarray.asm
; //
; //=======1=========2=========3=========4=========5=========6=========7=========8=========9=========0=========1=========2=========3**
; //
; //
; //===== Begin code area ===========================================================================================================

global display_array
extern ftoa

segment .data
    newline: db 0x0A, 0

segment .text
display_array:
    ; Prologue
    push rbp
    mov  rbp, rsp
    push r12
    push r13
    push r14
    push rbx

    ; rdi = array pointer
    ; rsi = count
    mov r12, rdi                ; array
    mov r13, rsi                ; count
    mov r14, 0                  ; index

;this loop compares array and count if count<array then jump to ending loop
display_loop:
    cmp r14, r13
    jge end_display_loop

    ; 1) convert element to a string
    movsd xmm0, [r12 + r14*8]
    call ftoa
    mov   rbx, rax              ; save pointer

    ; 2) compute length
    mov rdi, rbx
    call strlen_local
    mov rdx, rax

    ; 3) write string using syscall to print it as an array
    mov rax, 1 ;sys_write
    mov rdi, 1 ;stdout
    mov rsi, rbx
    syscall

    ; 4) call to newline
    mov rax, 1
    mov rdi, 1
    lea rsi, [rel newline]
    mov rdx, 1
    syscall

    inc r14
    jmp display_loop

;end_display loop is also the epilogue of this file. so epilogue finishes this program.
end_display_loop:
    pop rbx
    pop r14
    pop r13
    pop r12
    pop rbp
    ret

; Local strlen function
strlen_local:
    push rdi
    mov  rax, 0
.Lloop:
    cmp byte [rdi+rax], 0
    je  .Lend
    inc rax
    jmp .Lloop
.Lend: 
    pop rdi
    ret