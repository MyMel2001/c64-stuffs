# Soup Balance

Season a soup where every spice changes two tastes.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
BRING SALT, HEAT AND SOUR TO TARGET:
1 PEPPER: HEAT+3 SALT+1
2 LEMON:  SOUR+3 HEAT-1
3 BRINE:  SALT+3 SOUR-1
4 WATER:  ALL -1
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"SOUP-BALANCE",8
RUN
```

## AI Disclosure

Written with Claude.
