# LAZY PYTHON

SLOW AND STEADY GROWS THE SNAKE

A slow, relaxing snake that grows one piece at a time. Twenty bites a level.

A Commodore 64 machine code game with 3 lives, music and sound effects. It is built from the shared game engine in `engine/asm` with `xa`.

## How to play

```
STEER THE SNAKE WITH THE JOYSTICK
OR W A S D. EAT AND GROW.
TAKE YOUR TIME.
```

Eat the food to grow. Clear 20 pieces of food to finish a level; every level starts a little faster.
Walls, your own tail and the border are deadly.

Keys: the joystick in port 2 or W A S D and SPACE move and fire; with a second player, port 1 or I J K L and RETURN. **M** switches the music off and on, **P** pauses and **RUN/STOP** or **Q** returns to the title screen.

Music: A major, tempo 5, pluck.

## To run

Run `./build-and-run.sh` (needs VICE and `xa`), or `../build.sh lazy-python` and mount `../build/lazy-python/lazy-python.d64`. On a C64:

```
LOAD"*",8
RUN
```

## AI Disclosure

Written with Claude.
