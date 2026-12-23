# Deli Deque

Build a sandwich by taking ingredients from either end of the counter.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
INGREDIENTS LINE UP ON A COUNTER.
PRESS L OR R TO TAKE FROM THE LEFT OR
RIGHT END. ADD THEM TO YOUR SANDWICH
IN THE ORDER THE CUSTOMER WANTS
(SHOWN). A WRONG ONE GOES BACK, BUT
COSTS TIME.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"DELI-DEQUE",8
RUN
```

## AI Disclosure

Written with Claude.
