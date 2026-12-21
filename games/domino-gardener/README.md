# Domino Gardener

Plant dominoes so one push fells them all.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
PLANT DOMINOES ALONG A ROW OF SOIL, IN
THE ORDER GIVEN. ONE KNOCKS OVER THE
NEXT ONLY IF THAT STANDS WITHIN ITS
HEIGHT. THE LAST MUST REACH THE BELL.
THE FIRST GOES AT SPOT 1-3, NOT IN
MUD.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"DOMINO-GARDENER",8
RUN
```

## AI Disclosure

Written with Claude.
