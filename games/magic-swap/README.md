# Magic Swap

Swap numbers in a 3 by 3 grid until every line adds to 15.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
A SCRAMBLED MAGIC SQUARE. TYPE TWO
CELL NUMBERS (1-9, LEFT TO RIGHT, TOP
TO BOTTOM) TO SWAP THEM. MAKE ALL
ROWS, COLUMNS AND BOTH DIAGONALS ADD
TO 15.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"MAGIC-SWAP",8
RUN
```

## AI Disclosure

Written with Claude.
