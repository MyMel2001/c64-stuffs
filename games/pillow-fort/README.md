# Pillow Fort

Stack pillows on two piles, each pile stepping down in size.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
PILLOWS ARRIVE ONE BY ONE. PUT EACH ON
PILE 1 OR PILE 2, BUT ONLY ON A BIGGER
PILLOW OR AN EMPTY PILE. A 1 SEALS ITS
PILE (CLEARED). OR DISCARD (D) FOR A
STRIKE. PLACE EVERY PILLOW IN TIME.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"PILLOW-FORT",8
RUN
```

## AI Disclosure

Written with Claude.
