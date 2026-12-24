# MEGA ANACONDA

EVERY BITE ADDS SIX SEGMENTS

Every bite makes the snake six segments longer. It wraps around the screen so you can circle forever, until you run out of room.

A Commodore 64 machine code game with 3 lives, music and sound effects. It is built from the shared game engine in `engine/asm` with `xa`.

## How to play

```
STEER THE SNAKE WITH THE JOYSTICK
OR W A S D. EAT AND GROW.
YOU GROW FAST. THE EDGES WRAP.
```

Eat the food to grow. Clear 8 pieces of food to finish a level; every level starts a little faster.
The border wraps around.

Keys: the joystick in port 2 or W A S D and SPACE move and fire; with a second player, port 1 or I J K L and RETURN. **M** switches the music off and on, **P** pauses and **RUN/STOP** or **Q** returns to the title screen.

Music: A major, tempo 5, pluck.

## To run

Run `./build-and-run.sh` (needs VICE and `xa`), or `../build.sh mega-anaconda` and mount `../build/mega-anaconda/mega-anaconda.d64`. On a C64:

```
LOAD"*",8
RUN
```

## AI Disclosure

Written with Claude.
