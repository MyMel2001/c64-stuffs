# Goose Parade

Order geese by swapping only neighbours that are unrelated.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
SORT THE GEESE, SMALLEST FIRST. TYPE A
PLACE (1-N) TO SWAP THAT GOOSE WITH
THE NEXT. GEESE WHOSE SIZES DIFFER BY
EXACTLY 1 ARE FAMILY AND WILL NOT PASS
EACH OTHER: SWAP FROM FURTHER OFF.
TYPE 0 TO SEND THE LAST GOOSE TO
FRONT.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"GOOSE-PARADE",8
RUN
```

## AI Disclosure

Written with Claude.
