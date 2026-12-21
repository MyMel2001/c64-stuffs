# Barrel Roll Lane

Roll barrels down three lanes, the heavy ones slow the rest.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
BARRELS COME DOWN LANES 1-3. PRESS THE
LANE NUMBER TO CATCH THE NEXT ONE.
HEAVY BARRELS (H) FREEZE YOU FOR A
BEAT. CATCH THE REQUIRED NUMBER
WITHOUT A DROP.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"BARREL-ROLL-LANE",8
RUN
```

## AI Disclosure

Written with Claude.
