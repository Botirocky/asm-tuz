.intel_syntax noprefix
.globl _start

.equ MAXC, 400
.equ MAXR, 200
.equ HEATSZ, (MAXC + 2) * (MAXR + 3)

.section .rodata
init:   .ascii "\033[?1049h\033[?25l\033[2J"
.equ INIT_LEN, . - init
fini:   .ascii "\033[0m\033[?25h\033[?1049l"
.equ FINI_LEN, . - fini
pal:    .ascii "\033[48;5;016m\033[48;5;052m\033[48;5;088m\033[48;5;124m"
        .ascii "\033[48;5;160m\033[48;5;196m\033[48;5;202m\033[48;5;208m"
        .ascii "\033[48;5;214m\033[48;5;220m\033[48;5;226m\033[48;5;227m"
        .ascii "\033[48;5;228m\033[48;5;229m\033[48;5;230m\033[48;5;231m"

.section .data
ts:     .quad 0, 33000000

.section .bss
orig:   .space 64
term:   .space 64
ws:     .space 8
keybuf: .space 16
heat:   .space HEATSZ
out:    .space 1000000

.section .text
_start:
    mov eax, 16
    xor edi, edi
    mov esi, 0x5401
    lea rdx, [rip + orig]
    syscall
    lea rsi, [rip + orig]
    lea rdi, [rip + term]
    mov ecx, 64
    rep movsb
    and dword ptr [rip + term + 12], ~0xB
    mov byte ptr [rip + term + 22], 0
    mov byte ptr [rip + term + 23], 0
    mov eax, 16
    xor edi, edi
    mov esi, 0x5402
    lea rdx, [rip + term]
    syscall

    mov eax, 1
    mov edi, 1
    lea rsi, [rip + init]
    mov edx, INIT_LEN
    syscall

    rdtsc
    or eax, 1
    mov r15d, eax
    xor r12d, r12d
    xor r13d, r13d
    lea rbx, [rip + heat]

frame:
    mov eax, 16
    mov edi, 1
    mov esi, 0x5413
    lea rdx, [rip + ws]
    syscall
    test eax, eax
    jnz .Ldefault
    movzx eax, word ptr [rip + ws]
    movzx edx, word ptr [rip + ws + 2]
    test eax, eax
    jz .Ldefault
    test edx, edx
    jnz .Lcap
.Ldefault:
    mov eax, 24
    mov edx, 80
.Lcap:
    cmp eax, MAXR
    jbe 1f
    mov eax, MAXR
1:  cmp edx, MAXC
    jbe 1f
    mov edx, MAXC
1:  dec eax
    jnz 1f
    inc eax
1:  cmp eax, r12d
    jne .Lresize
    cmp edx, r13d
    je .Lseed
.Lresize:
    mov r12d, eax
    mov r13d, edx
    lea r14d, [edx + 2]
    mov rdi, rbx
    xor eax, eax
    mov ecx, HEATSZ
    rep stosb

.Lseed:
    mov eax, r12d
    imul eax, r14d
    lea rsi, [rbx + rax + 1]
    lea rdi, [rsi + r14]
    xor ecx, ecx
.Ls_x:
    cmp ecx, r13d
    jge .Lprop
    call rand
    mov edx, eax
    and edx, 63
    cmp edx, 36
    jb 1f
    mov edx, 63
1:  mov [rsi + rcx], dl
    mov [rdi + rcx], dl
    inc ecx
    jmp .Ls_x

.Lprop:
    xor r8d, r8d
.Lp_y:
    cmp r8d, r12d
    jge .Lrender
    mov eax, r8d
    imul eax, r14d
    lea rsi, [rbx + rax + 1]
    lea rdi, [rsi + r14]
    lea r10, [rdi + r14]
    xor ecx, ecx
.Lp_x:
    cmp ecx, r13d
    jge .Lp_ny
    movzx eax, byte ptr [rdi + rcx - 1]
    movzx edx, byte ptr [rdi + rcx]
    add eax, edx
    movzx edx, byte ptr [rdi + rcx + 1]
    add eax, edx
    movzx edx, byte ptr [r10 + rcx]
    add eax, edx
    shr eax, 2
    jz 1f
    dec eax
1:  mov [rsi + rcx], al
    inc ecx
    jmp .Lp_x
.Lp_ny:
    inc r8d
    jmp .Lp_y

.Lrender:
    lea rdi, [rip + out]
    mov byte ptr [rdi], 27
    mov word ptr [rdi + 1], 0x485B
    add rdi, 3
    mov r9d, -1
    xor r8d, r8d
.Lr_y:
    cmp r8d, r12d
    jge .Lflush
    mov eax, r8d
    imul eax, r14d
    lea rsi, [rbx + rax + 1]
    xor ecx, ecx
.Lr_x:
    cmp ecx, r13d
    jge .Lr_ny
    movzx eax, byte ptr [rsi + rcx]
    shr eax, 2
    cmp eax, r9d
    je 1f
    mov r9d, eax
    imul eax, eax, 11
    lea rdx, [rip + pal]
    add rdx, rax
    mov rax, [rdx]
    mov [rdi], rax
    mov eax, [rdx + 7]
    mov [rdi + 7], eax
    add rdi, 11
1:  mov byte ptr [rdi], ' '
    inc rdi
    inc ecx
    jmp .Lr_x
.Lr_ny:
    inc r8d
    jmp .Lr_y

.Lflush:
    lea rsi, [rip + out]
    mov rdx, rdi
    sub rdx, rsi
.Lw:
    mov eax, 1
    mov edi, 1
    syscall
    test rax, rax
    jle .Lsleep
    add rsi, rax
    sub rdx, rax
    jnz .Lw

.Lsleep:
    mov eax, 35
    lea rdi, [rip + ts]
    xor esi, esi
    syscall

    xor eax, eax
    xor edi, edi
    lea rsi, [rip + keybuf]
    mov edx, 16
    syscall
    test rax, rax
    jle frame
    xor ecx, ecx
.Lk:
    movzx edx, byte ptr [rsi + rcx]
    cmp dl, 'q'
    je quit
    cmp dl, 'Q'
    je quit
    cmp dl, 3
    je quit
    cmp dl, 27
    je quit
    inc rcx
    cmp rcx, rax
    jb .Lk
    jmp frame

quit:
    mov eax, 16
    xor edi, edi
    mov esi, 0x5402
    lea rdx, [rip + orig]
    syscall
    mov eax, 1
    mov edi, 1
    lea rsi, [rip + fini]
    mov edx, FINI_LEN
    syscall
    mov eax, 60
    xor edi, edi
    syscall

rand:
    mov eax, r15d
    mov edx, eax
    shl edx, 13
    xor eax, edx
    mov edx, eax
    shr edx, 17
    xor eax, edx
    mov edx, eax
    shl edx, 5
    xor eax, edx
    mov r15d, eax
    ret
