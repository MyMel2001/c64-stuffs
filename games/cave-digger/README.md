# CAVE DIGGER

DIG FOR GEMS BEFORE TIME RUNS OUT

The classic dig-and-dodge cave game: gems, rocks, creatures and a clock.

A Commodore 64 machine code game with 3 lives, music and sound effects. It is built from the shared game engine in `engine/asm` with `xa`.

## How to play

```
DIG AROUND. PUSH ROCKS SIDEWAYS.
COLLECT GEMS TO OPEN THE EXIT.
DONT GET CRUSHED OR CAUGHT.
```

Dig through the dirt with the joystick. Collect the gems you need (shown at the bottom) to open the exit, then walk into it. Rocks and gems fall when nothing is under them; you can push a rock sideways but a falling rock will crush you. The creatures patrol the tunnels, and a rock falling on one turns it into gems. Beat the clock.

Keys: the joystick in port 2 or W A S D and SPACE move and fire; with a second player, port 1 or I J K L and RETURN. **M** switches the music off and on, **P** pauses and **RUN/STOP** or **Q** returns to the title screen.

Music: A major, tempo 5, pluck.

## To run

Run `./build-and-run.sh` (needs VICE and `xa`), or `../build.sh cave-digger` and mount `../build/cave-digger/cave-digger.d64`. On a C64:

```
LOAD"*",8
RUN
```

## AI Disclosure

Written with Claude.
