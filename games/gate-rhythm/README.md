# Gate Rhythm

Cross laser gates that open on their own beats.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
A ROW OF LASER GATES, EACH OPEN FOR
ONE BEAT IN EVERY CYCLE (SHOWN AS
EVERY-N, STARTING AT BEAT B). EACH BEAT
PRESS S TO STEP THROUGH THE NEXT GATE
OR SPACE TO WAIT. STEP ONLY WHEN IT IS
OPEN.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"GATE-RHYTHM",8
RUN
```

## AI Disclosure

Written with Claude.
