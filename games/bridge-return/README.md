# Bridge Return

Cross a bridge and come back, but planks wear out.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
EACH PLANK CAN BEAR A FEW STEPS. STEP
1 OR 2 PLANKS (KEY 1 OR 2) ALONG THE
BRIDGE, OUT AND BACK TO THE START. A
PLANK AT ZERO BREAKS UNDER YOU. REACH
THE END, THEN RETURN HOME.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"BRIDGE-RETURN",8
RUN
```

## AI Disclosure

Written with Claude.
