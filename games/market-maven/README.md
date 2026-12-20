# Market Maven

Buy low, sell high, and hit your target.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
B=BUY ALL  S=SELL ALL  SPACE=WAIT
REACH THE GOAL BEFORE TIME ENDS.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. An 8-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. Between levels, **Q** returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"MARKET-MAVEN",8
RUN
```

## Related games

- [Inside Tips](../inside-tips/README.md)
- [Bear Market](../bear-market/README.md)

## AI Disclosure

Written with Claude.
