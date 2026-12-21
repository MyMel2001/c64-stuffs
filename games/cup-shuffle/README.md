# Cup Shuffle

Follow a ball through a long list of swaps and rotations.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
A BALL SITS UNDER ONE CUP. THEN A LIST
OF SHUFFLES IS READ OUT: SWAP TWO
CUPS, OR ROTATE THREE (A GOES TO B, B
TO C, C TO A). SAY WHICH CUP HOLDS THE
BALL AT THE END.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"CUP-SHUFFLE",8
RUN
```

## AI Disclosure

Written with Claude.
