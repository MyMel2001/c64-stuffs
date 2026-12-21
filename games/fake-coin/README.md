# Fake Coin

Find the one heavy coin with a handful of weighings.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
ONE COIN IN THE PILE IS HEAVIER. WEIGH
A RANGE OF COINS AGAINST ANOTHER RANGE
OF EQUAL SIZE. AFTER EACH WEIGHING YOU
MAY GUESS. YOU CANNOT WEIGH MORE THAN
THE LIMIT, SO PLAN IT.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"FAKE-COIN",8
RUN
```

## AI Disclosure

Written with Claude.
