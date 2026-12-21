# Cannon Lobber

Find the angle and power that drop a shell on the target.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
TYPE AN ANGLE 1-9 AND POWER 1-9. THE
SHELL REPORTS WHERE IT LANDED. WIND
NUDGES EVERY SHOT. LEARN THE CANNON
AND LAND ON THE TARGET.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"CANNON-LOBBER",8
RUN
```

## AI Disclosure

Written with Claude.
