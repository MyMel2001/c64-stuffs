# Ink Maze

Draw a path that paints over every dry tile.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
YOU ARE @ . MOVE WITH WASD. YOUR INK
STAYS WET: YOU CANNOT CROSS IT. PRESS
H AND THEN A DIRECTION TO HOP OVER ONE
TILE ONTO THE NEXT (LIMITED HOPS).
PAINT THE QUOTA OF TILES.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"INK-MAZE",8
RUN
```

## AI Disclosure

Written with Claude.
