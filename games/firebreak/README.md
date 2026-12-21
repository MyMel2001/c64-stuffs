# Firebreak

Clear trees to stop a wildfire before it reaches the village.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
FIRE (F) SPREADS TO EVERY TOUCHING
TREE (.) EACH TURN. YOU CAN CLEAR ONE
TREE A TURN (TYPE ITS CELL NUMBER, OR
0 TO WAIT) BEFORE IT SPREADS. KEEP THE
FIRE OFF THE VILLAGE (V) TILL IT BURNS
OUT.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"FIREBREAK",8
RUN
```

## AI Disclosure

Written with Claude.
