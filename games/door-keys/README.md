# Door Keys

Find the shortest way to the goal, fetching keys for locked doors.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
MOVE THE @ WITH U, D, L AND R.
STEPPING ON A KEY (a OR b) PICKS IT
UP. DOORS (A AND B) ONLY OPEN IF YOU
HOLD THE KEY WITH THE SAME LETTER.
WALLS (#) BLOCK YOU. REACH G WITHIN
THE MOVES GIVEN.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"DOOR-KEYS",8
RUN
```

## AI Disclosure

Written with Claude.
