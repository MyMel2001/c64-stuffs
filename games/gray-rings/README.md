# Gray Rings

Free a row of locked rings, one legal toggle at a time.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
ALL RINGS (O) START ON THE BAR. TYPE A
RING NUMBER TO TOGGLE IT. RING 1 CAN
ALWAYS MOVE. ANY OTHER RING CAN MOVE
ONLY IF THE RING BEFORE IT IS ON AND
ALL EARLIER ONES ARE OFF. REMOVE THEM
ALL.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"GRAY-RINGS",8
RUN
```

## AI Disclosure

Written with Claude.
