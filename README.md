# tűz

Terminálos tűz-effekt tiszta x86-64 Linux assemblyben. Nincs libc, csak syscallok; a bináris ~9 KB.

- 256 színű ANSI paletta, csak színváltáskor ír escape-kódot
- xorshift32 véletlen, rdtsc-ből indítva
- nyers terminálmód (ioctl TCGETS/TCSETS), alternatív képernyő, átméretezés követése

## Fordítás, futtatás

```sh
make
./tuz      # kilépés: q, Esc vagy Ctrl+C
```

Csak GNU `as` és `ld` kell (binutils).
