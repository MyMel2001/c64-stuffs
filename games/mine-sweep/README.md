# Mine Sweep

Uncover every safe square without hitting a mine.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
WASD MOVES. SPACE DIGS. F FLAGS.
NUMBERS COUNT MINES ALL AROUND.
Q GIVES UP.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. An 8-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. Between levels, **Q** returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"MINE-SWEEP",8
RUN
```

## Related games

- [Lucky Boots](../lucky-boots/README.md)
- [Night Sweep](../night-sweep/README.md)

## AI Disclosure

Written with Claude.
