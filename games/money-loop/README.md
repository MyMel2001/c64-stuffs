# Money Loop

Trade round a loop of currencies to end with more than you began.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
RATES SHOW HOW MUCH OF EACH COLUMN
CURRENCY YOU GET PER 100 OF THE ROW
ONE. START WITH 100 IN CURRENCY 1 AND
TRADE THROUGH OTHERS. END BACK IN 1
WITH AT LEAST THE GOAL. EVERY TRADE
COUNTS.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"MONEY-LOOP",8
RUN
```

## AI Disclosure

Written with Claude.
