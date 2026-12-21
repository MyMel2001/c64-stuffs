# Companion Row

Plant at either end of a row to score friendly pairs.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
PLANTS A,B,C ARRIVE ONE BY ONE. ADD
EACH TO THE LEFT (L) OR RIGHT (R) END
OF THE ROW. NEIGHBOURS SCORE: A-B 3,
B-C 2, SAME KIND 0, A-C -2. REACH THE
GOAL SCORE.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"COMPANION-ROW",8
RUN
```

## AI Disclosure

Written with Claude.
