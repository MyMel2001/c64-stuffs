# Coin Purse

Pay an exact price using as few of your odd coins as you can.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
YOU HOLD A HANDFUL OF COINS OF ODD
VALUES. PAY THE PRICE EXACTLY BY
HANDING OVER COINS ONE AT A TIME.
THERE IS NO CHANGE. YOU MAY USE ONLY A
LIMITED NUMBER OF COINS.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"COIN-PURSE",8
RUN
```

## AI Disclosure

Written with Claude.
