# Coin Grab

Take coins from the ends of a row against a rival who never errs.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
COINS LIE IN A ROW. YOU AND A RIVAL
TAKE TURNS TAKING THE COIN AT THE LEFT
(L) OR RIGHT (R) END. YOU GO FIRST.
HAVE MORE THAN THE RIVAL WHEN THEY RUN
OUT.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"COIN-GRAB",8
RUN
```

## AI Disclosure

Written with Claude.
