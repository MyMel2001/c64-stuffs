# Scarecrow Shift

Move scarecrows so every crow patch is covered exactly twice.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
PATCHES IN A ROW, NUMBERED FROM 1. EACH
SCARECROW COVERS ITS PATCH AND THE ONES
NEXT TO IT. PLACE OR REMOVE THEM (TYPE
A PATCH) SO EVERY PATCH SHOWS THE COVER
NUMBER GIVEN BELOW IT.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"SCARECROW-SHIFT",8
RUN
```

## AI Disclosure

Written with Claude.
