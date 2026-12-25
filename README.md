# c64-stuffs

Games, tools, applications and demos for the Commodore 64, written in Commodore 64 BASIC V2, plus machine code (DEMOOD, 150 arcade and puzzle games and 210 demos built with `xa`).

| Folder | What is in it |
|---|---|
| [games/](games/GAMES.md) | 608 games: 150 machine code arcade and puzzle games, 4 originals, 253 smaller ones, 200 single-mechanic ones and Candy Chase |
| [tools/](tools/TOOLS.md) | 267 tools, 5 applications, `comix64` and a telnet BBS |
| [demos/](demos/README.md) | 211 demos: 210 in machine code and the BASIC port of Still Alive |
| [engine/](engine/README.md) | The shared 6502 engines and Python generators behind the machine code games and demos |
| [web/](web/README.md) | The emulator and page builder that the build scripts use |


## Requirements

- [VICE](https://vice-emu.sourceforge.io/), for `petcat`, `c1541` and `x64sc`. The scripts use the ones on your `PATH`, or look in `/Applications/vice-*/bin` on macOS.
- A POSIX shell.
- Python 3, to build `comix64` and the web pages.

## Build and run

Build all the games and tools:

```bash
./build.sh
```

Each program gets a `.prg` and a `.d64` in `games/build/<name>/` or `tools/build/<name>/`. Rebuilding keeps an existing disk and replaces only the program on it, so your saved files stay.

### Play in a web browser

Each build also writes a web page for every program, and an index of them:

- `games/build/index.html`
- `tools/build/index.html`
- `demos/build/index.html`

Open one in a browser; no server or network is needed. A page runs its program in a small C64 emulator, takes a keyboard, a controller or the on-screen C64 keyboard, and has a button to download the disk image. Files a program saves are kept in that browser. [web/README.md](web/README.md) has the details.

The pages contain the C64's ROMs, copied from your VICE. Those are not covered by this repository's license, so think about that before you put a `build` folder on a public site.

Build only some:

```bash
./games/build.sh last-match brick-breaker
```

To play or use one, run the script in its folder, for example:

```bash
./tools/writer/build-and-run.sh
```

Some of the original games name their script differently; see the README in the folder.

On a real C64 (or an SD drive or Ultimate), mount the `.d64` or copy the `.prg`, then `LOAD"*",8` and `RUN`.

## Games

The games follow Bushnell's law: simple to learn, hard to master. The 253 smaller games are built on 85 mechanics, and [GAMES.md](games/GAMES.md) groups them that way. The 200 single-mechanic games each have a rule of their own. They have 20 levels, and a password that brings you back to your level and score.

The 150 machine code games ([listed by genre in GAMES.md](games/GAMES.md)) are snake, falling blocks, breakout, invaders, maze chase, boulder dig, lights out, sokoban, lane crossing, pong and squash, vertical shooters, number merge and road racers. They share the game shell and 13 genre engines in [engine/](engine/README.md) and differ in rules, levels, graphics and music. They need `xa` to build; each has a title screen, music, sound effects and lives, and plays with a joystick in port 2 or the keyboard.

[Candy Chase](games/candy-chase/README.md) is a race against an alien for peanut butter candy, for one or two players.

[DEMOOD](games/demood/README.md) is a first-person shooter in the spirit of DOOM, in machine code with a raycasting engine made for the C64: twenty-one levels, five difficulties and an Icon of Sin. Half tech demo, half serious game.

The four originals are larger:

- [Adventure64](games/adventure64/README.md), inspired by Atari's Adventure
- [ASCII Intruders](games/ascii-intruders/README.md)
- [Goat Simulator 64](games/goat-simulator-64/README.md)
- [Poodletooth's Funny Farms](games/poodletooths-funny-farms/README.md)

All four save your progress as a password. High scores, where a game has them, are kept on disk.

## Tools

The 267 tools cover maths, unit conversion, money, health, electronics, home and DIY, dates and time, text and codes, lists, tabletop games, music and C64 utilities. They need no disk for saving: `S` shows a password holding your values and `L` loads it. [TOOLS.md](tools/TOOLS.md) lists them all.

## Demos

[Twenty real time demos](demos/README.md) in machine code (vector graphics, sprite physics and multiplexing, metaballs, a rotozoomer, Game of Life, a Christmas tree and more), and a [C64 port of Hudson Green's QBASIC "Still Alive" demo](demos/still-alive/README.md). The port is built from your own copy of the QBASIC source, because the song is not stored in this repository. `demos/build.sh` builds them all. There are also 190 more machine code demos (pictures, raster bars, fire and table-driven effects) built with `xa`.

## Applications

These save files to disk in drive 8.

| Application | Saves |
|---|---|
| [Writer 64](tools/writer/README.md) | OpenDocument text (`.odt`), plain text |
| [Sheet 64](tools/spreadsheet/README.md) | OpenDocument spreadsheet (`.ods`), CSV |
| [Slides 64](tools/slideshow/README.md) | OpenDocument presentation (`.odp`) |
| [SID Studio 64](tools/sid-studio/README.md) | SID music (`.sid`) |
| [Paint 64](tools/paint-studio/README.md) | Bitmap (`.bmp`), PETSCII (`.seq`) |

To copy an application's files from its disk to your computer, quit VICE and run:

```bash
./tools/export.sh writer
```

The files appear in `tools/build/writer/files/`.

Exports are slow at real C64 speed: a few minutes for a document, and about ten for a `.bmp`. VICE's warp mode makes them quick.

## Other projects

- [comix64](tools/comix64/README.md): a small Unix-like environment in BASIC that keeps its files on its boot floppy. `./build.sh` puts its disk in `tools/build/comix64/`, and rebuilding keeps your files on it.
- [NodeMixaholic BBS](tools/FOR-MODERN-PCS/bbs): a telnet bulletin board for macOS and Linux, with C64 BASIC door games. It runs on a modern computer, not on a C64.
- [Telnet Desktop](tools/FOR-MODERN-PCS/desktop/README.md): a Linux desktop in a container that you see and control from a C64 Ultimate over telnet. The container runs on a modern computer.

## Testing

The programs were tested in VICE 3.10. They have not been run on real hardware, and the OpenDocument files have not been opened in OpenOffice or LibreOffice.

## License

[C42, the Creator's Semi-Open Software License](LICENSE), copyright Samuel Lord. Personal use is free; commercial use needs a paid license.

## AI disclosure

The 150 machine code games, the 253 smaller games, the 200 single-mechanic games, Candy Chase, the 267 tools, the five applications, the 210 demos, the Still Alive port, DEMOOD, the shared engine and their build scripts were written with Claude.
