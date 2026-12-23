# Pocket Weather

Swap the sky between jars to keep three gardens alive.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
THREE PLANTS DRY OUT OR DROWN. EACH
DAY ONE CLOUD ARRIVES. PRESS 1-3 TO
POUR IT ON A PLANT, OR 4 TO STORE IT
AND ADD IT TO THE NEXT ONE. KEEP ALL
THREE PLANTS BETWEEN 1 AND 9.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"POCKET-WEATHER",8
RUN
```

## AI Disclosure

Written with Claude.
