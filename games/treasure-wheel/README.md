# Treasure Wheel

Spin a wheel of prizes and decide when to stop spinning.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
EACH SPIN SHOWS A PRIZE ON A WHEEL
THAT TURNS A FIXED WAY. YOU SEE THE
WHOLE WHEEL. SPIN (S) OR STOP (T) AND
TAKE THE NEXT PRIZE. GET THE QUOTA.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"TREASURE-WHEEL",8
RUN
```

## AI Disclosure

Written with Claude.
