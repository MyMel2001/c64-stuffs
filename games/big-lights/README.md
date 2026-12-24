# BIG LIGHTS

AN 8X8 BOARD OF LIGHTS

A big 8x8 board. Small cells, many presses.

A Commodore 64 machine code game with 3 lives, music and sound effects. It is built from the shared game engine in `engine/asm` with `xa`.

## How to play

```
MOVE THE RING WITH THE JOYSTICK.
FIRE PRESSES THE CELL UNDER THE RING.
THE CELL AND ITS 4 NEIGHBOURS FLIP.
```

Press a cell with fire and a pattern of cells changes state: THE CELL AND ITS 4 NEIGHBOURS FLIP. Turn every cell off (dark) before your moves run out. Every puzzle can be solved. Later levels need more presses.

Keys: the joystick in port 2 or W A S D and SPACE move and fire; with a second player, port 1 or I J K L and RETURN. **M** switches the music off and on, **P** pauses and **RUN/STOP** or **Q** returns to the title screen.

Music: A major, tempo 5, pluck.

## To run

Run `./build-and-run.sh` (needs VICE and `xa`), or `../build.sh big-lights` and mount `../build/big-lights/big-lights.d64`. On a C64:

```
LOAD"*",8
RUN
```

## AI Disclosure

Written with Claude.
