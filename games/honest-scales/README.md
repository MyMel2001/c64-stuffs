# Honest Scales

Buy from merchants whose weights drift after each sale.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
FILL YOUR SACK TO THE EXACT WEIGHT.
PICK STALL 1, 2 OR 3. EACH SELLS ITS
SHOWN WEIGHT, THEN THAT STALL'S WEIGHT
GROWS BY THE NUMBER OF THE NEXT STALL.
WEIGHTS OVER 9 LOSE 9.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"HONEST-SCALES",8
RUN
```

## AI Disclosure

Written with Claude.
