.intel_syntax noprefix
.globl _start

.equ BUFSZ, 8192
.equ OUTSZ, 65536
.equ DENTSZ, 32768

.section .rodata
r400:   .asciz "HTTP/1.0 400 Bad Request\r\nContent-Type: text/plain\r\nContent-Length: 12\r\nConnection: close\r\n\r\nBad Request\n"
r403:   .asciz "HTTP/1.0 403 Forbidden\r\nContent-Type: text/plain\r\nContent-Length: 10\r\nConnection: close\r\n\r\nForbidden\n"
r404:   .asciz "HTTP/1.0 404 Not Found\r\nContent-Type: text/plain\r\nContent-Length: 10\r\nConnection: close\r\n\r\nNot Found\n"
r405:   .asciz "HTTP/1.0 405 Method Not Allowed\r\nAllow: GET\r\nContent-Type: text/plain\r\nContent-Length: 19\r\nConnection: close\r\n\r\nMethod Not Allowed\n"
h301:   .asciz "HTTP/1.0 301 Moved Permanently\r\nLocation: "
h301b:  .asciz "/\r\nContent-Length: 0\r\nConnection: close\r\n\r\n"
h200:   .asciz "HTTP/1.0 200 OK\r\nContent-Type: "
hlen:   .asciz "\r\nContent-Length: "
hend:   .asciz "\r\nConnection: close\r\n\r\n"
hdir:   .asciz "HTTP/1.0 200 OK\r\nContent-Type: text/html; charset=utf-8\r\nConnection: close\r\n\r\n<!doctype html><meta charset=utf-8><meta name=viewport content=\"width=device-width,initial-scale=1\"><style>body{font:16px/1.6 system-ui,sans-serif;max-width:46rem;margin:2rem auto;padding:0 1rem}a{display:block;padding:.4rem 0;color:#c2410c;text-decoration:none;border-bottom:1px solid #8883}a:hover{text-decoration:underline}</style><title>"
hdir2:  .asciz "</title><h1>"
hdir3:  .asciz "</h1>\n"
hup:    .asciz "<a href=\"../\">../</a>\n"
ahref:  .asciz "<a href=\""
aclose: .asciz "\">"
aend:   .asciz "</a>\n"
index:  .asciz "index.html"
amp:    .asciz "&amp;"
s_lt:     .asciz "&lt;"
s_gt:     .asciz "&gt;"
quot:   .asciz "&quot;"
apos:   .asciz "&#39;"
safe:   .asciz "-._~/"
hexd:   .ascii "0123456789ABCDEF"
ban1:   .asciz "megoszt: http://0.0.0.0:"
ban2:   .asciz "  (leallitas: Ctrl+C)\n"
usage:  .asciz "hasznalat: megoszt [port] [mappa]\n"
eport:  .asciz "hiba: a port foglalt vagy nem elerheto\n"
edir:   .asciz "hiba: a mappa nem nyithato meg\n"
octet:  .asciz "application/octet-stream"
mimes:
    .asciz "html", "text/html; charset=utf-8"
    .asciz "htm", "text/html; charset=utf-8"
    .asciz "css", "text/css"
    .asciz "js", "text/javascript"
    .asciz "mjs", "text/javascript"
    .asciz "json", "application/json"
    .asciz "txt", "text/plain; charset=utf-8"
    .asciz "md", "text/plain; charset=utf-8"
    .asciz "log", "text/plain; charset=utf-8"
    .asciz "png", "image/png"
    .asciz "jpg", "image/jpeg"
    .asciz "jpeg", "image/jpeg"
    .asciz "gif", "image/gif"
    .asciz "webp", "image/webp"
    .asciz "svg", "image/svg+xml"
    .asciz "ico", "image/x-icon"
    .asciz "pdf", "application/pdf"
    .asciz "mp4", "video/mp4"
    .asciz "webm", "video/webm"
    .asciz "mkv", "video/x-matroska"
    .asciz "mp3", "audio/mpeg"
    .asciz "ogg", "audio/ogg"
    .asciz "flac", "audio/flac"
    .asciz "wav", "audio/wav"
    .asciz "wasm", "application/wasm"
    .asciz "zip", "application/zip"
    .byte 0

.section .data
one:    .long 1
tmo:    .quad 15, 0
sigign: .quad 1, 0, 0, 0

.section .bss
req:    .space BUFSZ + 1
path:   .space BUFSZ + 32
stbuf:     .space 144
dents:  .space DENTSZ
out:    .space OUTSZ
sa:     .space 16

.section .text
_start:
    mov rbx, rsp
    mov r13d, 8080
    cmp qword ptr [rbx], 2
    jb .Lnodir
    mov rsi, [rbx + 16]
    call atoi
    test eax, eax
    jle .Lusage
    cmp eax, 65535
    ja .Lusage
    mov r13d, eax
    cmp qword ptr [rbx], 3
    jb .Lnodir
    mov eax, 80
    mov rdi, [rbx + 24]
    syscall
    test rax, rax
    js .Ledir
.Lnodir:
    mov eax, 13
    mov edi, 17
    lea rsi, [rip + sigign]
    xor edx, edx
    mov r10d, 8
    syscall
    mov eax, 13
    mov edi, 13
    lea rsi, [rip + sigign]
    xor edx, edx
    mov r10d, 8
    syscall

    mov eax, 41
    mov edi, 2
    mov esi, 1
    xor edx, edx
    syscall
    test rax, rax
    js .Leport
    mov r15, rax
    mov eax, 54
    mov rdi, r15
    mov esi, 1
    mov edx, 2
    lea r10, [rip + one]
    mov r8d, 4
    syscall
    mov word ptr [rip + sa], 2
    mov eax, r13d
    xchg al, ah
    mov word ptr [rip + sa + 2], ax
    mov eax, 49
    mov rdi, r15
    lea rsi, [rip + sa]
    mov edx, 16
    syscall
    test rax, rax
    js .Leport
    mov eax, 50
    mov rdi, r15
    mov esi, 64
    syscall

    mov r12d, 1
    lea r14, [rip + out]
    lea rsi, [rip + ban1]
    call puts
    mov eax, r13d
    call utoa
    lea rsi, [rip + ban2]
    call puts
    call flush

.Laccept:
    mov eax, 43
    mov rdi, r15
    xor esi, esi
    xor edx, edx
    syscall
    test rax, rax
    js .Laccept
    mov r12, rax
    mov eax, 57
    syscall
    test rax, rax
    jnz .Lparent
    mov eax, 3
    mov rdi, r15
    syscall
    mov eax, 54
    mov rdi, r12
    mov esi, 1
    mov edx, 20
    lea r10, [rip + tmo]
    mov r8d, 16
    syscall
    lea r14, [rip + out]
    call handle
    call flush
    mov eax, 3
    mov rdi, r12
    syscall
    mov eax, 60
    xor edi, edi
    syscall
.Lparent:
    mov eax, 3
    mov rdi, r12
    syscall
    jmp .Laccept

.Lusage:
    lea rsi, [rip + usage]
    jmp .Ldie
.Leport:
    lea rsi, [rip + eport]
    jmp .Ldie
.Ledir:
    lea rsi, [rip + edir]
.Ldie:
    mov r12d, 2
    lea r14, [rip + out]
    call puts
    call flush
    mov eax, 60
    mov edi, 1
    syscall

handle:
    xor eax, eax
    mov rdi, r12
    lea rsi, [rip + req]
    mov edx, BUFSZ
    syscall
    test rax, rax
    jle .Lret
    lea rsi, [rip + req]
    mov byte ptr [rsi + rax], 0
    cmp dword ptr [rsi], 0x20544547
    jne .L405
    add rsi, 4
    lea rdi, [rip + path]
    mov byte ptr [rdi], '.'
    inc rdi
.Lp:
    mov al, [rsi]
    cmp al, ' '
    je .Lpend
    cmp al, '?'
    je .Lpend
    cmp al, '#'
    je .Lpend
    cmp al, 13
    je .Lpend
    cmp al, 10
    je .Lpend
    test al, al
    je .L400
    cmp al, '%'
    jne .Lpstore
    mov al, [rsi + 1]
    call hexval
    js .L400
    mov ecx, eax
    shl ecx, 4
    mov al, [rsi + 2]
    call hexval
    js .L400
    or eax, ecx
    jz .L400
    add rsi, 2
.Lpstore:
    mov [rdi], al
    inc rdi
    inc rsi
    jmp .Lp
.Lpend:
    mov byte ptr [rdi], 0
    mov r15, rdi
    lea rsi, [rip + path]
    cmp byte ptr [rsi + 1], '/'
    jne .L400
.Ldots:
    mov al, [rsi]
    test al, al
    jz .Llog
    cmp al, '/'
    jne 1f
    cmp byte ptr [rsi + 1], '.'
    je .L403
1:  inc rsi
    jmp .Ldots

.Llog:
    mov byte ptr [r15], 10
    lea rsi, [rip + path + 1]
    lea rdx, [r15 + 1]
    sub rdx, rsi
    mov eax, 1
    mov edi, 1
    syscall
    mov byte ptr [r15], 0

    mov eax, 2
    lea rdi, [rip + path]
    mov esi, 0x80000
    syscall
    test rax, rax
    js .L404
    mov rbx, rax
    call dostat
    cmp eax, 0x4000
    je .Ldir
    cmp eax, 0x8000
    jne .L403c

.Lfile:
    mov rbp, [rip + stbuf + 48]
    lea rsi, [rip + h200]
    call puts
    call mime
    call puts
    lea rsi, [rip + hlen]
    call puts
    mov rax, rbp
    call utoa
    lea rsi, [rip + hend]
    call puts
    call flush
.Lsend:
    test rbp, rbp
    jz .Lclose
    mov eax, 40
    mov rdi, r12
    mov rsi, rbx
    xor edx, edx
    mov r10, rbp
    mov r8d, 0x7ffff000
    cmp r10, r8
    cmova r10, r8
    syscall
    test rax, rax
    jle .Lclose
    sub rbp, rax
    jmp .Lsend
.Lclose:
    mov eax, 3
    mov rdi, rbx
    syscall
.Lret:
    ret

.Ldir:
    cmp byte ptr [r15 - 1], '/'
    je .Lindex
    lea rsi, [rip + h301]
    call puts
    lea rsi, [rip + path + 1]
    call urlenc
    lea rsi, [rip + h301b]
    call puts
    jmp .Lclose
.Lindex:
    mov eax, 257
    mov rdi, rbx
    lea rsi, [rip + index]
    mov edx, 0x80000
    syscall
    test rax, rax
    js .Llist
    push rax
    mov eax, 3
    mov rdi, rbx
    syscall
    pop rbx
    lea rsi, [rip + index]
    mov rdi, r15
1:  mov al, [rsi]
    mov [rdi], al
    inc rsi
    inc rdi
    test al, al
    jnz 1b
    lea r15, [rdi - 1]
    call dostat
    cmp eax, 0x8000
    je .Lfile
    jmp .L403c

.Llist:
    lea rsi, [rip + hdir]
    call puts
    lea rsi, [rip + path + 1]
    call htmlesc
    lea rsi, [rip + hdir2]
    call puts
    lea rsi, [rip + path + 1]
    call htmlesc
    lea rsi, [rip + hdir3]
    call puts
    cmp byte ptr [rip + path + 2], 0
    je .Lgd
    lea rsi, [rip + hup]
    call puts
.Lgd:
    mov eax, 217
    mov rdi, rbx
    lea rsi, [rip + dents]
    mov edx, DENTSZ
    syscall
    test rax, rax
    jle .Lclose
    lea r13, [rip + dents]
    lea rbp, [r13 + rax]
.Lent:
    cmp r13, rbp
    jae .Lgd
    cmp byte ptr [r13 + 19], '.'
    je .Lnext
    lea rsi, [rip + ahref]
    call puts
    lea rsi, [r13 + 19]
    call urlenc
    call dirslash
    lea rsi, [rip + aclose]
    call puts
    lea rsi, [r13 + 19]
    call htmlesc
    call dirslash
    lea rsi, [rip + aend]
    call puts
.Lnext:
    movzx eax, word ptr [r13 + 16]
    add r13, rax
    jmp .Lent

.L403c:
    mov eax, 3
    mov rdi, rbx
    syscall
.L403:
    lea rsi, [rip + r403]
    jmp puts
.L400:
    lea rsi, [rip + r400]
    jmp puts
.L404:
    lea rsi, [rip + r404]
    jmp puts
.L405:
    lea rsi, [rip + r405]
    jmp puts

dirslash:
    cmp byte ptr [r13 + 18], 4
    jne 1f
    mov al, '/'
    call putc
1:  ret

dostat:
    mov eax, 5
    mov rdi, rbx
    lea rsi, [rip + stbuf]
    syscall
    mov eax, [rip + stbuf + 24]
    and eax, 0xF000
    ret

mime:
    mov rdi, r15
1:  dec rdi
    lea rax, [rip + path]
    cmp rdi, rax
    jbe .Lmdef
    mov al, [rdi]
    cmp al, '/'
    je .Lmdef
    cmp al, '.'
    jne 1b
    inc rdi
    lea rsi, [rip + mimes]
.Lmnext:
    cmp byte ptr [rsi], 0
    je .Lmdef
    xor ecx, ecx
.Lmcmp:
    mov al, [rdi + rcx]
    cmp al, 'A'
    jb 2f
    cmp al, 'Z'
    ja 2f
    or al, 0x20
2:  cmp al, [rsi + rcx]
    jne .Lmskip
    test al, al
    jz .Lmhit
    inc rcx
    jmp .Lmcmp
.Lmhit:
    lea rsi, [rsi + rcx + 1]
    ret
.Lmskip:
    call skipz
    call skipz
    jmp .Lmnext
.Lmdef:
    lea rsi, [rip + octet]
    ret

skipz:
    lodsb
    test al, al
    jnz skipz
    ret

hexval:
    movzx eax, al
    sub eax, '0'
    cmp eax, 9
    jbe 1f
    or eax, 0x20
    sub eax, 'a' - '0'
    cmp eax, 5
    ja 2f
    add eax, 10
1:  test eax, eax
    ret
2:  mov eax, -1
    test eax, eax
    ret

atoi:
    xor eax, eax
1:  movzx ecx, byte ptr [rsi]
    test ecx, ecx
    jz 2f
    sub ecx, '0'
    cmp ecx, 9
    ja 3f
    imul eax, eax, 10
    add eax, ecx
    cmp eax, 70000
    ja 3f
    inc rsi
    jmp 1b
2:  ret
3:  mov eax, -1
    ret

utoa:
    sub rsp, 32
    lea rdi, [rsp + 31]
    mov ecx, 10
1:  xor edx, edx
    div rcx
    add dl, '0'
    dec rdi
    mov [rdi], dl
    test rax, rax
    jnz 1b
    mov byte ptr [rsp + 31], 0
    mov rsi, rdi
    call puts
    add rsp, 32
    ret

puts:
    lodsb
    test al, al
    jz 1f
    call putc
    jmp puts
1:  ret

htmlesc:
    lodsb
    test al, al
    jz 9f
    push rsi
    lea rsi, [rip + amp]
    cmp al, '&'
    je 1f
    lea rsi, [rip + s_lt]
    cmp al, '<'
    je 1f
    lea rsi, [rip + s_gt]
    cmp al, '>'
    je 1f
    lea rsi, [rip + quot]
    cmp al, '"'
    je 1f
    lea rsi, [rip + apos]
    cmp al, 39
    je 1f
    call putc
    pop rsi
    jmp htmlesc
1:  call puts
    pop rsi
    jmp htmlesc
9:  ret

urlenc:
    lodsb
    test al, al
    jz 9f
    mov dl, al
    or dl, 0x20
    cmp dl, 'a'
    jb 1f
    cmp dl, 'z'
    jbe 3f
1:  cmp al, '0'
    jb 2f
    cmp al, '9'
    jbe 3f
2:  push rsi
    lea rsi, [rip + safe]
    mov dl, al
4:  mov ah, [rsi]
    test ah, ah
    jz 5f
    inc rsi
    cmp ah, dl
    jne 4b
    pop rsi
    jmp 3f
5:  pop rsi
    movzx edx, dl
    mov al, '%'
    call putc
    mov ecx, edx
    shr ecx, 4
    lea rax, [rip + hexd]
    mov al, [rax + rcx]
    call putc
    and edx, 15
    lea rax, [rip + hexd]
    mov al, [rax + rdx]
3:  call putc
    jmp urlenc
9:  ret

putc:
    mov [r14], al
    inc r14
    lea rax, [rip + out + OUTSZ - 1]
    cmp r14, rax
    jb 1f
    call flush
1:  ret

flush:
    push rsi
    push rdi
    push rdx
    push rcx
    lea rsi, [rip + out]
    mov rdx, r14
    sub rdx, rsi
1:  test rdx, rdx
    jz 2f
    mov eax, 1
    mov rdi, r12
    syscall
    test rax, rax
    jle 2f
    add rsi, rax
    sub rdx, rax
    jmp 1b
2:  lea r14, [rip + out]
    pop rcx
    pop rdx
    pop rdi
    pop rsi
    ret
