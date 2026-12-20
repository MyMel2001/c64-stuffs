# Two Dice Pig

Two dice: a single one loses the turn total.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
SPACE ROLLS. H HOLDS YOUR TOTAL.
REACH 100 BEFORE THE CPU DOES.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. An 8-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. Between levels, **Q** returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"TWO-DICE-PIG",8
RUN
```

## Related games

- [Greedy Pig](../greedy-pig/README.md)
- [Hungry Pig](../hungry-pig/README.md)

## AI Disclosure

Written with Claude.
