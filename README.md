# asm-tuz

Two programs in pure x86-64 Linux assembly (GNU `as`, Intel syntax). No libc, only syscalls. The binaries are 9–11 KB.

```sh
make
```

## megoszt – file sharing web server

```sh
./megoszt 8080 ~/Downloads
```

From a phone or another computer: `http://<computer-IP>:8080/`.

- Directory listing with clickable links, subfolders, names with accents and spaces
- If a folder has an `index.html`, it is served as a web page (handy for testing static sites)
- `sendfile`: large files go out without copying; one `fork` per connection, so downloads run in parallel
- Content-Type from the file extension (html, css, js, images, video, audio, pdf, zip…)
- Every request is printed to the terminal

Protection:

- `..` and every name starting with a dot (`.ssh`, `.env`, `.git`) are blocked, also in encoded form (`%2e%2e`) → 403
- `%00` → 400; only `GET` is allowed, anything else → 405
- File names are HTML- and URL-escaped in the listing, so a file name cannot inject HTML
- 15-second read timeout per connection

**Warning:** it listens on `0.0.0.0`, so anyone who can see the computer on the network can reach it. There is no password and no HTTPS. Run it only on a trusted network and only while you need it.

## tuz – fire effect in the terminal

```sh
./tuz      # quit: q, Esc or Ctrl+C
```

256-colour ANSI palette, xorshift32 random numbers, raw terminal mode, follows window resizing.

## License

See [LICENSE](LICENSE).
