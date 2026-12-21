# Green Wave

Time your departure so every traffic light on the road is green.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
YOU DRIVE AT A STEADY SPEED AND NEVER
STOP. EACH LIGHT IS GREEN WHEN (TIME+
OFFSET) MOD CYCLE IS LESS THAN ITS
GREEN LENGTH. PICK A DEPARTURE TIME
0-29 SO YOU HIT EVERY LIGHT ON GREEN.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"GREEN-WAVE",8
RUN
```

## AI Disclosure

Written with Claude.
