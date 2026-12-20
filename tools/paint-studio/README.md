# Paint 64

A painting tool that saves PETSCII .seq and .bmp pictures.

A Commodore 64 BASIC V2 application.

## How to use

A 40 by 24 character canvas in 16 colours, using the whole PETSCII set.

| Key | Action |
|---|---|
| cursor keys | move |
| space / DEL | paint / erase |
| D | pen down: paint as you move |
| 1-8, + / -, B | pick a brush (B takes any key, with SHIFT or the C= key) |
| F1 / F3 | next / previous colour |
| F5 | background colour |
| F | flood fill (up to 2 minutes for the whole screen) |
| C | clear |
| S / L | save and load PETSCII (.seq) |
| X | export a 320x192, 16 colour .bmp |
| H / Q | help / quit |

The .bmp export writes 30838 bytes and can take about 10 minutes on a real C64. VICE's warp mode makes it quick. The .seq file holds characters and colours; the background colour is not stored in it.

## Getting your files onto a computer

Files are saved to the disk in drive 8. With `./build-and-run.sh` that is `tools/build/paint-studio/paint-studio.d64`. Quit VICE, then from the `tools` folder:

```bash
./export.sh paint-studio
```

The files land in `tools/build/paint-studio/files/`.

## To run

```bash
./build-and-run.sh
```

Needs VICE. On a real C64, load the `.prg` from `../build/` and type `RUN`.

The LICENSE file in the root of the project applies.

## AI Disclosure

Written with Claude.
