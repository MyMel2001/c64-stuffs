# RIVER RAPIDS

ALL RIVER AND NO ROAD

Almost no road: ride the logs and turtles up a long river.

A Commodore 64 machine code game with 4 lives, music and sound effects. It is built from the shared game engine in `engine/asm` with `xa`.

## How to play

```
HOP ONE STEP AT A TIME WITH THE STICK.
RIDE THE LOGS AND TURTLES.
FILL ALL FIVE HOME SLOTS AT THE TOP.
```

Hop from the bottom of the screen to the five home slots at the top. Cross the roads without being hit and ride the logs and turtles over the water; the water and the bushes at the top are deadly. Riding a log carries you sideways - do not get carried off the screen. Beat the clock for each frog. Everything speeds up on later levels.

Keys: the joystick in port 2 or W A S D and SPACE move and fire; with a second player, port 1 or I J K L and RETURN. **M** switches the music off and on, **P** pauses and **RUN/STOP** or **Q** returns to the title screen.

Music: A major, tempo 5, pluck.

## To run

Run `./build-and-run.sh` (needs VICE and `xa`), or `../build.sh river-rapids` and mount `../build/river-rapids/river-rapids.d64`. On a C64:

```
LOAD"*",8
RUN
```

## AI Disclosure

Written with Claude.
