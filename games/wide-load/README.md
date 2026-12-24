# WIDE LOAD

A WELL FOURTEEN CELLS WIDE

A very wide well. It takes a lot of pieces to fill a row, so plan ahead.

A Commodore 64 machine code game with 1 lives, music and sound effects. It is built from the shared game engine in `engine/asm` with `xa`.

## How to play

```
LEFT RIGHT MOVE. UP TURNS.
DOWN DROPS. FIRE SLAMS THE PIECE.
A VERY WIDE WELL.
```

Pieces fall into a well 14 cells wide. Fill whole rows to clear them. The game ends when the stack reaches the top.

Keys: the joystick in port 2 or W A S D and SPACE move and fire; with a second player, port 1 or I J K L and RETURN. **M** switches the music off and on, **P** pauses and **RUN/STOP** or **Q** returns to the title screen.

Music: A major, tempo 5, pluck.

## To run

Run `./build-and-run.sh` (needs VICE and `xa`), or `../build.sh wide-load` and mount `../build/wide-load/wide-load.d64`. On a C64:

```
LOAD"*",8
RUN
```

## AI Disclosure

Written with Claude.
