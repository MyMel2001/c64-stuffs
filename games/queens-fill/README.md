# Queens Fill

Finish placing queens so none can capture another.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
ONE QUEEN GOES IN EACH ROW. SOME ARE
LOCKED (Q), YOURS SHOW AS *. TYPE ROW
AND COLUMN (E.G. 34) TO PLACE OR MOVE
A QUEEN IN THAT ROW, OR REPEAT A SPOT
TO REMOVE IT. NO TWO QUEENS MAY SHARE A
COLUMN OR DIAGONAL.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"QUEENS-FILL",8
RUN
```

## AI Disclosure

Written with Claude.
