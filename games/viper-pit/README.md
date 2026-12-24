# VIPER PIT

A CLASSIC SNAKE WITH ROOMS TO NAVIGATE

A classic snake game: eat, grow and clear every level of its walls and pillars.

A Commodore 64 machine code game with 3 lives, music and sound effects. It is built from the shared game engine in `engine/asm` with `xa`.

## How to play

```
STEER THE SNAKE WITH THE JOYSTICK
OR W A S D. EAT AND GROW.
DO NOT CRASH.
```

Eat the food to grow. Clear 12 pieces of food to finish a level; every level starts a little faster.
Walls, your own tail and the border are deadly.

Keys: the joystick in port 2 or W A S D and SPACE move and fire; with a second player, port 1 or I J K L and RETURN. **M** switches the music off and on, **P** pauses and **RUN/STOP** or **Q** returns to the title screen.

Music: C dorian, tempo 8, lead.

## To run

Run `./build-and-run.sh` (needs VICE and `xa`), or `../build.sh viper-pit` and mount `../build/viper-pit/viper-pit.d64`. On a C64:

```
LOAD"*",8
RUN
```

## AI Disclosure

Written with Claude.
