# CRATE SHOVE

PUSH THE CRATES ONTO THE GOALS

Warehouse puzzle: push the crates onto the goal spots. Eight generated levels that grow.

A Commodore 64 machine code game with 3 lives, music and sound effects. It is built from the shared game engine in `engine/asm` with `xa`.

## How to play

```
PUSH EVERY BOX ONTO A GOAL SPOT.
YOU CAN ONLY PUSH, NEVER PULL.
FIRE RESTARTS. MOVES ARE LIMITED.
```

Push every box onto a goal spot (the rings). You can push one box at a time and never pull, so think ahead. The number of moves is limited; if it runs out you lose a life and the level starts again. Press fire to restart a level that has gone wrong. Every level can be solved.

Keys: the joystick in port 2 or W A S D and SPACE move and fire; with a second player, port 1 or I J K L and RETURN. **M** switches the music off and on, **P** pauses and **RUN/STOP** or **Q** returns to the title screen.

Music: A major, tempo 5, pluck.

## To run

Run `./build-and-run.sh` (needs VICE and `xa`), or `../build.sh crate-shove` and mount `../build/crate-shove/crate-shove.d64`. On a C64:

```
LOAD"*",8
RUN
```

## AI Disclosure

Written with Claude.
