# Parade Order

Line up parade floats from a pile of clues.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
FLOATS A, B, C... FORM A LINE. CLUES
SAY WHO IS AHEAD OF, NEXT TO OR NOT
NEXT TO WHOM, OR WHICH PLACE ONE
HOLDS. TYPE A LINE AS LETTERS, FRONT
FIRST. ANY LINE THAT OBEYS EVERY CLUE
WINS.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"PARADE-ORDER",8
RUN
```

## AI Disclosure

Written with Claude.
