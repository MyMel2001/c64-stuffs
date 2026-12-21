# Orbit Shuffle

Spin rings of planets until they line up.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
THREE PLANETS ORBIT WITH 8 POSITIONS.
GET ALL THREE TO POSITION 0. PRESS: 1
= INNER +1, MIDDLE +2 2 = MIDDLE +1,
OUTER +3 3 = OUTER +1, INNER +5
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"ORBIT-SHUFFLE",8
RUN
```

## AI Disclosure

Written with Claude.
