# Jigsaw Fence

Cut planks so no offcut is wasted.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
FILL EVERY FENCE GAP FROM FRESH
PLANKS. FOR EACH PLANK OFFCUT, PRESS
1-3 TO PICK WHICH GAP TO FILL, OR N
FOR A NEW PLANK. WASTE BEYOND THE
LIMIT LOSES.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"JIGSAW-FENCE",8
RUN
```

## AI Disclosure

Written with Claude.
