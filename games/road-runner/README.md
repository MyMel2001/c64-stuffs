# ROAD RUNNER

RACE THE CLOCK DOWN A WINDING ROAD

Top-down racing on a winding road: dodge the cones and cars, grab the coins, beat the clock.

A Commodore 64 machine code game with 3 lives, music and sound effects. It is built from the shared game engine in `engine/asm` with `xa`.

## How to play

```
STEER L/R. UP IS FASTER, DOWN SLOWER.
AVOID OBSTACLES AND OTHER CARS.
REACH THE FINISH BEFORE TIME RUNS OUT.
```

Steer your car with left and right; push up to go faster and down to slow. Cones, barriers, holes and rocks beside the road will wreck you, and the other cars are in your way. Coins give extra time. Driving on the grass slows you to a crawl. Reach the finish line (the distance counter at the bottom) before the clock runs out.

Keys: the joystick in port 2 or W A S D and SPACE move and fire; with a second player, port 1 or I J K L and RETURN. **M** switches the music off and on, **P** pauses and **RUN/STOP** or **Q** returns to the title screen.

Music: A major, tempo 5, pluck.

## To run

Run `./build-and-run.sh` (needs VICE and `xa`), or `../build.sh road-runner` and mount `../build/road-runner/road-runner.d64`. On a C64:

```
LOAD"*",8
RUN
```

## AI Disclosure

Written with Claude.
