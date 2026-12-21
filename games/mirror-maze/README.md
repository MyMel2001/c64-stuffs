# Mirror Maze

Aim a laser through a field of mirrors to hit the gem.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
MIRRORS TURN THE BEAM. FIRE FROM A ROW
ON THE LEFT (1 TO N) OR A COLUMN ON
THE TOP (N+1 TO 2N). YOU SEE WHERE
EACH BEAM WENT. HIT THE GEM (*) IN
YOUR SHOTS.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"MIRROR-MAZE",8
RUN
```

## AI Disclosure

Written with Claude.
