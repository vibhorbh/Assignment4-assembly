; //****************************************************************************************************************************
; //Program name: "stringtof". This program will be called from _start.asm and will receive a char array. The program will then
; //               take that char array and convert it into a float number. It will then be returned to _start.asm as a float number (xmm)
; //               Copyright (C) 2022 Timothy Vu.
; //                                                                                                                           *
; //This file is part of the software program "stringtof".                                                                   *
; //stringtof is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License   *
; //version 3 as published by the Free Software Foundation.                                                                    *
; //stringtof is distributed in the hope that it will be useful, but WITHOUT ANY WARRANTY; without even the implied          *
; //warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU General Public License for more details.     *

; //A copy of the GNU General Public License v3 is available here:  <https:;www.gnu.org/licenses/>.                            *


; //****************************************************************************************************************************
; //=======1=========2=========3=========4=========5=========6=========7=========8=========9=========0=========1=========2=========3**//

; //Author information
; //  Author name: Timothy Vu
; //  Author email: timothy.vu@csu.fullerton.edu
; //  Author Section: M/W 2:00pm-3:50pm
; //
; //Program information
; //  Program name: stringtof
; //  Programming languages: seven modules in X86
; //  Date program began: 2022 October 23
; //  Date of last update: 2022 October 26
; //  Date of reorganization of comments: 2022 October 27
; //  Files in this program: _start.asm, _math.asm, cosine.asm, ftoa.asm, itoa.asm, stringtof.asm strlen.asm
; //  Status: Finished.  The program was tested extensively with no errors in Tuffix 2020 Edition.
; //
; //Purpose
; //  The purpose of this file is to receive a char array, convert that array into a float number, and
; //  return the result as a float number (xmm)
; //
; //This file
; //   File name: stringtof.asm
; //   Language: x86
; //   Max page width: 139 columns
; //   Compile: nasm -f elf64 -o stringtof.o -l stringtof.lis stringtof.asm
; //   Linker: ld -o final.out _start.o strlen.o cosine.o itoa.o _math.o ftoa.o stringtof.o 
; //
; //=======1=========2=========3=========4=========5=========6=========7=========8=========9=========0=========1=========2=========3**
; //
; //
; //===== Begin code area ===========================================================================================================

;Assembler directives
base_number    equ 10                      ; 10 base of the decimal number system
ascii_zero     equ 48                      ; 48 is the ascii value of '0'
null           equ 0
minus          equ '-'
decimal_point  equ '.'

global stringtof, atof                           ; exported symbol

segment .data
    ; (none)

segment .bss
    ; (none)

segment .text

; -------------------------------------------------------------------------------------------------
; double stringtof(const char* s)
;   - Accepts a C-string in RDI
;   - Returns the parsed IEEE-754 double in XMM0
;   - Only handles optional leading '+' or '-', digits, optional '.', digits
; -------------------------------------------------------------------------------------------------
stringtof:
atof:
    ; Prologue
    push rbp
    mov  rbp, rsp
    push rbx
    push rcx
    push rdx
    push rdi
    push rsi
    push r8
    push r9
    push r10
    push r11
    push r12
    push r13
    push r14
    push r15
    pushf

    ; r8 = input pointer, r9 = index, r10 = integer accumulator, r11 = num_decimal_places
    mov  r8,  rdi
    xor  r9,  r9
    xor  r10, r10
    xor  r11, r11
    xor  r12, r12           ; r12 = is_negative flag (0/1)
    xorps xmm15, xmm15      ; final result (as double) will be in xmm15 (use xorpd to zero)
    xorpd xmm15, xmm15

    ; ----- optional leading sign -----
    cmp  byte [r8+0], '+'
    jne  .check_minus
    mov  r9, 1
    jmp  .parse_start

.check_minus:
    cmp  byte [r8+0], '-'
    jne  .parse_start
    mov  r12, 1             ; remember negative
    mov  r9, 1

    ; ----- main parse loop -----
.parse_start:
    xor  r13, r13           ; r13 = seen_decimal flag (0/1)

.parse_loop:
    cmp  byte [r8+r9], null
    je   .end_parse

    ; decimal point?
    cmp  byte [r8+r9], decimal_point
    je   .saw_decimal

    ; digit path:
    ; r10 = r10 * 10 + (ch - '0')
    mov  rax, base_number
    mul  r10                 ; rdx:rax = r10 * 10 (we only use rax here; r10 is small)
    mov  r10, rax

    mov  al,  byte [r8+r9]   ; load character
    cbw
    cwde
    cdqe                     ; rax = zero-extended char
    add  r10, rax
    sub  r10, ascii_zero

    ; if we've already seen the decimal point, count this digit
    cmp  r13, 1
    jne  .after_digit
    inc  r11                 ; count of digits after '.'

.after_digit:
    inc  r9
    jmp  .parse_loop

.saw_decimal:
    ; only the first '.' toggles the flag; extra '.' will be treated as non-digit and end parse
    cmp  r13, 0
    jne  .end_parse
    mov  r13, 1
    inc  r9
    jmp  .parse_loop

.end_parse:
    ; r10 holds the integer formed by stripping the '.', r11 = digits after '.'

    ; convert integer accumulator to double in xmm15
    cvtsi2sd xmm15, r10

    ; divide by 10^r11
    mov  rax, 10
    cvtsi2sd xmm14, rax      ; xmm14 = 10.0
    xor  r10, r10            ; loop counter i = 0

.pow10_loop:
    cmp  r10, r11
    je   .pow10_done
    divsd xmm15, xmm14
    inc  r10
    jmp  .pow10_loop

.pow10_done:
    ; apply sign if needed: xmm15 = -xmm15 when r12 == 1
    cmp  r12, 1
    jne  .set_ret
    ; negate via 0 - value (only uses allowed ops)
    xorpd xmm13, xmm13       ; xmm13 = 0.0
    subsd xmm13, xmm15       ; xmm13 = -xmm15
    movsd xmm15, xmm13

.set_ret:
    ; return value in xmm0
    movsd xmm0, xmm15

    ; Epilogue
    popf
    pop  r15
    pop  r14
    pop  r13
    pop  r12
    pop  r11
    pop  r10
    pop  r9
    pop  r8
    pop  rsi
    pop  rdi
    pop  rdx
    pop  rcx
    pop  rbx
    pop  rbp
    ret                 ;Pop a qword from the stack into rip, and continue executing..
;========== End of module atol.asm ================================================================================================; //****************************************************************************************************************************