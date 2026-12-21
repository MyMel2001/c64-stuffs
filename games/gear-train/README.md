# Gear Train

Pick gears so the last wheel turns exactly the right way round.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
EACH GEAR HAS TEETH. ONE TURN OF THE
FIRST GEAR MOVES THE NEXT BY RATIO
TEETH-A / TEETH-B. CHOOSE GEARS FROM
THE BOX, IN ORDER, SO THE LAST WHEEL
TURNS THE TARGET RATIO.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"GEAR-TRAIN",8
RUN
```

## AI Disclosure

Written with Claude.
