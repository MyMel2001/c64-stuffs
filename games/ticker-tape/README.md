# Ticker Tape

Read tomorrow's prices today and trade for the best profit.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
THE WHOLE PRICE TAPE IS SHOWN IN
ADVANCE. EACH DAY PRESS B TO BUY ONE
SHARE, S TO SELL IT, OR SPACE TO WAIT.
YOU CAN HOLD ONE SHARE AND HAVE A
LIMIT ON BUYS. REACH THE PROFIT GOAL.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"TICKER-TAPE",8
RUN
```

## AI Disclosure

Written with Claude.
