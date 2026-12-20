# Slides 64

A slideshow maker and presenter that saves OpenDocument (.odp).

A Commodore 64 BASIC V2 application.

## How to use

Up to 12 slides, each with a title and five bullet points.

| Key | Action |
|---|---|
| 0 | edit the title |
| 1-5 | edit a bullet |
| + / - | next / previous slide |
| N / K | new slide / delete slide |
| P | present full screen (any key advances, `-` goes back, `Q` stops) |
| S / L | save and load your work |
| X | export OpenDocument presentation (.odp) |
| Q | quit |

Export takes several minutes on a real C64.

## Getting your files onto a computer

Files are saved to the disk in drive 8. With `./build-and-run.sh` that is `tools/build/slideshow/slideshow.d64`. Quit VICE, then from the `tools` folder:

```bash
./export.sh slideshow
```

The files land in `tools/build/slideshow/files/`.

## To run

```bash
./build-and-run.sh
```

Needs VICE. On a real C64, load the `.prg` from `../build/` and type `RUN`.

The LICENSE file in the root of the project applies.

## AI Disclosure

Written with Claude.
