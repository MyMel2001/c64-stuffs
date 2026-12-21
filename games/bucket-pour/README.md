# Bucket Pour

Measure out an exact amount using two awkward buckets.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
TWO BUCKETS HAVE NO MARKINGS. FILL,
EMPTY OR POUR ONE INTO THE OTHER
(1-6). GET EXACTLY THE AIM LITRES IN
EITHER ONE BEFORE YOU RUN OUT OF
MOVES.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"BUCKET-POUR",8
RUN
```

## AI Disclosure

Written with Claude.
