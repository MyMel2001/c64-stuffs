# Scoop Tower

Stack ice-cream scoops that never repeat a flavour in a row of three.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
THREE FLAVOURS A,B,C. YOU SEE THE NEXT
THREE SCOOPS. PRESS 1,2 OR 3 TO TAKE
THAT ONE ONTO THE CONE. NO THREE OF
THE SAME FLAVOUR IN A ROW, AND NO
PATTERN ABA. BUILD THE TOWER.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"SCOOP-TOWER",8
RUN
```

## AI Disclosure

Written with Claude.
