# Ternary Scale

Weigh a parcel with weights of 1, 3, 9 and 27 on either pan.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
A PARCEL SITS ON THE LEFT PAN. FOR
EACH WEIGHT CHOOSE: L (LEFT WITH
PARCEL), R (RIGHT PAN) OR X (LEAVE IT
OUT). BALANCE THE PANS EXACTLY.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"TERNARY-SCALE",8
RUN
```

## AI Disclosure

Written with Claude.
