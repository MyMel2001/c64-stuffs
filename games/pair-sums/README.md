# Pair Sums

Pair up all the numbers so every pair has the same total.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
A SET OF NUMBERS IS SHOWN. YOU MAKE
PAIRS BY TYPING TWO POSITIONS FOR EACH
PAIR. EVERY PAIR MUST ADD UP TO THE
SAME TOTAL, BUT NO ONE TELLS YOU WHAT
THAT TOTAL IS. WRONG ANSWERS COST A
TRY.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"PAIR-SUMS",8
RUN
```

## AI Disclosure

Written with Claude.
