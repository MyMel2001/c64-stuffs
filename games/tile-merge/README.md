# TILE MERGE

SLIDE AND MERGE TO REACH 2048

The famous sliding-number puzzle on a 4x4 board: reach 2048.

A Commodore 64 machine code game with 3 lives, music and sound effects. It is built from the shared game engine in `engine/asm` with `xa`.

## How to play

```
SLIDE ALL TILES WITH THE JOYSTICK.
EQUAL TILES MERGE INTO THE NEXT ONE.
REACH THE GOAL TILE. DONT FILL UP.
```

Slide every tile in the direction you push the joystick. When two tiles with the same number meet they merge into one tile with the next number up. Reach the goal tile to clear the level; each later level asks for a higher tile. A new tile appears after every move. If the board fills up and nothing can merge, you lose a life.

Keys: the joystick in port 2 or W A S D and SPACE move and fire; with a second player, port 1 or I J K L and RETURN. **M** switches the music off and on, **P** pauses and **RUN/STOP** or **Q** returns to the title screen.

Music: A major, tempo 5, pluck.

## To run

Run `./build-and-run.sh` (needs VICE and `xa`), or `../build.sh tile-merge` and mount `../build/tile-merge/tile-merge.d64`. On a C64:

```
LOAD"*",8
RUN
```

## AI Disclosure

Written with Claude.
