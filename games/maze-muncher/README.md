# MAZE MUNCHER

EAT ALL THE DOTS AND DODGE THE GHOSTS

The classic maze chase: four ghosts with four different personalities, power pills and a tunnel.

A Commodore 64 machine code game with 3 lives, music and sound effects. It is built from the shared game engine in `engine/asm` with `xa`.

## How to play

```
STEER THROUGH THE MAZE WITH THE STICK.
EAT EVERY DOT. AVOID THE GHOSTS.
POWER PILLS TURN THE TABLES.
```

Eat every dot in the maze to clear the level. The ghosts hunt you in different ways. Eat a power pill and for a while the ghosts turn blue and you can eat them for points. Use the tunnel at the side to escape. A bonus fruit appears when half the dots are gone.

Keys: the joystick in port 2 or W A S D and SPACE move and fire; with a second player, port 1 or I J K L and RETURN. **M** switches the music off and on, **P** pauses and **RUN/STOP** or **Q** returns to the title screen.

Music: A major, tempo 5, pluck.

## To run

Run `./build-and-run.sh` (needs VICE and `xa`), or `../build.sh maze-muncher` and mount `../build/maze-muncher/maze-muncher.d64`. On a C64:

```
LOAD"*",8
RUN
```

## AI Disclosure

Written with Claude.
