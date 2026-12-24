# TRI DROP

SMALL PIECES IN A NARROW WELL

Only three little shapes fall, into a well eight wide. Quick and tidy.

A Commodore 64 machine code game with 1 lives, music and sound effects. It is built from the shared game engine in `engine/asm` with `xa`.

## How to play

```
LEFT RIGHT MOVE. UP TURNS.
DOWN DROPS. FIRE SLAMS THE PIECE.
SMALL PIECES, NARROW WELL.
```

Pieces fall into a well 8 cells wide. Fill whole rows to clear them. The game ends when the stack reaches the top.

Keys: the joystick in port 2 or W A S D and SPACE move and fire; with a second player, port 1 or I J K L and RETURN. **M** switches the music off and on, **P** pauses and **RUN/STOP** or **Q** returns to the title screen.

Music: A major, tempo 5, pluck.

## To run

Run `./build-and-run.sh` (needs VICE and `xa`), or `../build.sh tri-drop` and mount `../build/tri-drop/tri-drop.d64`. On a C64:

```
LOAD"*",8
RUN
```

## AI Disclosure

Written with Claude.
