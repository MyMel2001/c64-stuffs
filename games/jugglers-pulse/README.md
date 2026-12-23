# Juggler's Pulse

Catch three balls on the beat they land.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
THREE BALLS COUNT DOWN TO LANDING.
PRESS 1, 2 OR 3 WHEN THAT BALL SHOWS
2 OR 1. A CAUGHT BALL IS THROWN AGAIN
FOR A RANDOM COUNT. LET ONE REACH 0 AND
IT DROPS. KEEP JUGGLING.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"JUGGLERS-PULSE",8
RUN
```

## AI Disclosure

Written with Claude.
