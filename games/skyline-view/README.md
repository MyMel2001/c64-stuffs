# Skyline View

Place building heights using only how many you can see from the edges.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
FILL THE GRID WITH HEIGHTS 1 TO N,
EACH ONCE PER ROW AND COLUMN. THE
CLUES AT THE EDGES SHOW HOW MANY
BUILDINGS YOU CAN SEE LOOKING IN: TALL
ONES HIDE SHORT ONES BEHIND THEM.
ENTER CELL (ROW+COL), HEIGHT.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"SKYLINE-VIEW",8
RUN
```

## AI Disclosure

Written with Claude.
