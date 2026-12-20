# Colour Flood

Flood the whole board from the top left corner.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
KEYS 1-6 CHANGE THE FLOOD COLOUR.
FILL THE BOARD BEFORE MOVES RUN OUT.
Q GIVES UP.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. An 8-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. Between levels, **Q** returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"COLOUR-FLOOD",8
RUN
```

## Related games

- [Twin Springs](../twin-springs/README.md)
- [Stone Garden](../stone-garden/README.md)

## AI Disclosure

Written with Claude.
