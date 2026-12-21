# Hop Swap

Sort a row by swapping items that sit two places apart.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
NUMBERS SIT IN A ROW. YOU MAY ONLY
SWAP AN ITEM WITH THE ONE TWO PLACES
TO ITS RIGHT: TYPE THE LEFT ONE'S
PLACE. SORT THE ROW SMALLEST FIRST
WITHIN THE MOVES GIVEN.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"HOP-SWAP",8
RUN
```

## AI Disclosure

Written with Claude.
