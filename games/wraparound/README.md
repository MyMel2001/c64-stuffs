# Wraparound

Plus shapes wrap around the edges of the board.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
KEYS A-Y PRESS THE MATCHING SQUARE.
TURN ALL LIGHTS (*) OFF (.).
FEWER PRESSES SCORE MORE. Q GIVES UP.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. An 8-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. Between levels, **Q** returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"WRAPAROUND",8
RUN
```

## Related games

- [Lights Out](../lights-out/README.md)
- [Crosshatch](../crosshatch/README.md)

## AI Disclosure

Written with Claude.
