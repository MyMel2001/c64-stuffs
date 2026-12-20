# SID Studio 64

A three voice music tracker that exports .sid files.

A Commodore 64 BASIC V2 application.

## How to use

Three voices, up to 64 rows, shown 16 at a time.

| Key | Action |
|---|---|
| Z S X D C V G B H N J M | piano keys, C up to B |
| 1-6 | octave |
| space / DEL | rest / clear the step |
| cursor keys | move between rows and voices |
| + / - | slower / faster (frames per row) |
| I | wave, attack and decay for the current voice |
| E | song length |
| P | play, looping until a key is pressed |
| O / L | save and load your work |
| W | write a .sid file |
| Q | quit |

The .sid file is a PSID version 2 file (PAL, 6581) with its own small player, so it plays in SID players. The player is 6502 machine code stored in `DATA` lines; the studio itself is BASIC. Playback inside the studio is timed by BASIC and runs less evenly than the exported file.

## Getting your files onto a computer

Files are saved to the disk in drive 8. With `./build-and-run.sh` that is `tools/build/sid-studio/sid-studio.d64`. Quit VICE, then from the `tools` folder:

```bash
./export.sh sid-studio
```

The files land in `tools/build/sid-studio/files/`.

## To run

```bash
./build-and-run.sh
```

Needs VICE. On a real C64, load the `.prg` from `../build/` and type `RUN`.

The LICENSE file in the root of the project applies.

## AI Disclosure

Written with Claude.
