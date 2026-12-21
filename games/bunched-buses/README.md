# Bunched Buses

Hold buses at stops until the route is evenly spaced.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
FOUR BUSES CIRCLE A 24-STOP LOOP, ONE
STOP PER TURN. PRESS 1-4 TO HOLD THAT
BUS FOR THIS TURN, OR 0 TO LET ALL GO.
EVERY GAP MUST BE 4 TO 8 STOPS.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"BUNCHED-BUSES",8
RUN
```

## AI Disclosure

Written with Claude.
