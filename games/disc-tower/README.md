# Disc Tower

Move a stack of discs to another peg, never a big disc on a small one.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
THREE PEGS. ALL DISCS START ON PEG 1,
SMALLEST ON TOP. MOVE ONE DISC AT A
TIME (TYPE FROM AND TO, E.G. 13).
NEVER PUT A BIGGER DISC ON A SMALLER
ONE. MOVE THE WHOLE TOWER TO PEG 3 IN
THE MOVES GIVEN.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"DISC-TOWER",8
RUN
```

## AI Disclosure

Written with Claude.
