# asm-tuz

Két program tiszta x86-64 Linux assemblyben (GNU `as`, Intel szintaxis). Nincs libc, csak syscallok, a binárisok 9–11 KB-osak.

```sh
make
```

## megoszt – fájlmegosztó webszerver

```sh
./megoszt 8080 ~/Letöltések
```

Telefonról vagy másik gépről: `http://<gép-IP>:8080/`.

- mappalista kattintható linkekkel, almappák, ékezetes és szóközös nevek
- `index.html` egy mappában: weboldalként szolgálja ki (statikus oldalak gyors tesztelése)
- `sendfile` – a nagy fájlok másolás nélkül mennek ki; `fork` kapcsolatonként, párhuzamos letöltés
- Content-Type a kiterjesztés alapján (html, css, js, képek, videó, hang, pdf, zip…)
- minden kérés kiírva a terminálra

Védelem:
- `..` és minden ponttal kezdődő név (`.ssh`, `.env`, `.git`) tiltva, kódolt formában is (`%2e%2e`) → 403
- `%00` → 400, csak `GET` → egyébként 405
- a fájlnevek HTML- és URL-escape-elve a listában (nincs XSS fájlnévből)
- 15 s olvasási időkorlát kapcsolatonként

**Figyelem:** a `0.0.0.0`-n figyel, a hálózaton bárki elérheti, aki látja a gépet. Nincs jelszó és nincs HTTPS: csak megbízható hálózaton, csak arra az időre fusson, amíg kell.

## tuz – tűz-effekt a terminálban

```sh
./tuz      # kilépés: q, Esc vagy Ctrl+C
```

256 színű ANSI paletta, xorshift32 véletlen, nyers terminálmód, átméretezés követése.
