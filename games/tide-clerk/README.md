# Tide Clerk

Stamp papers before the rising tide reaches your desk.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
EACH TURN PICK: 1 STAMP A SMALL FORM 2
STAMP THE BIG PILE  3 BAIL WATER THE
BIG PILE PAYS MORE BUT ONLY WHEN THE
DESK IS DRY (WATER UNDER 4).
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"TIDE-CLERK",8
RUN
```

## AI Disclosure

Written with Claude.
