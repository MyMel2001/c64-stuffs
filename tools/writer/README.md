# Writer 64

A word processor that saves OpenDocument (.odt) and plain text.

A Commodore 64 BASIC V2 application.

## How to use

Up to 60 paragraphs of up to 240 characters. Each can be normal text, a heading, a bullet or centred (`T` changes it).

| Key | Action |
|---|---|
| A / I | add at the end / insert before a paragraph |
| E / K / T | edit / delete / change style |
| V, +, - | read it through / next and previous page |
| S / L | save and load your work |
| X | export OpenDocument text (.odt) |
| P | export plain text (.txt) |
| C / Q | clear / quit |

SHIFT gives capitals. Exporting is slow on a real 1541 and C64: a two line document took about 3 minutes of C64 time. VICE's warp mode makes it quick.

## Getting your files onto a computer

Files are saved to the disk in drive 8. With `./build-and-run.sh` that is `tools/build/writer/writer.d64`. Quit VICE, then from the `tools` folder:

```bash
./export.sh writer
```

The files land in `tools/build/writer/files/`.

## To run

```bash
./build-and-run.sh
```

Needs VICE. On a real C64, load the `.prg` from `../build/` and type `RUN`.

The LICENSE file in the root of the project applies.

## AI Disclosure

Written with Claude.
