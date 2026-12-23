# Pawn Ladder

Climb a ladder whose steps sometimes swap places under you.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
YOU CLIMB RUNGS 1-12. TYPE A MOVE: 1
STEP UP, 2 STEPS UP OR 3 STEPS DOWN.
AFTER EVERY MOVE TWO RUNGS SWAP THEIR
NUMBERS. IF YOU CLIMBED LAST TURN YOU
MAY ONLY STEP ON AN EVEN NUMBER. SPACE
RESTS FOR A TURN.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"PAWN-LADDER",8
RUN
```

## AI Disclosure

Written with Claude.
