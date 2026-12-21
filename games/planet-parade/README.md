# Planet Parade

Find the day when three orbiting planets line up as shown.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
THREE PLANETS CIRCLE ON THEIR OWN
CYCLES. EACH DAY EACH ADVANCES ONE
POSITION AND WRAPS BACK TO 0. FIND THE
DAY WHEN THEY SIT AT THE TARGET
POSITIONS. YOU GET A FEW GUESSES, SO
WORK IT OUT.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"PLANET-PARADE",8
RUN
```

## AI Disclosure

Written with Claude.
