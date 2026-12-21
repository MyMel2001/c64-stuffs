# Slice Sum

Pick pizza slices of odd sizes that make exactly one whole pizza.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
EACH SLICE IS A FRACTION OF A WHOLE
PIZZA. PICK SLICES BY NUMBER SO THAT
THEY ADD UP TO EXACTLY ONE WHOLE. GO
OVER AND YOU LOSE. YOU CAN ONLY PICK A
FEW, SO CHOOSE WISELY.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"SLICE-SUM",8
RUN
```

## AI Disclosure

Written with Claude.
