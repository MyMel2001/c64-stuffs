# Vault Of Sums

Open a vault whose digits must add up on every side.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
A 3 BY 3 GRID OF DIGITS. PLACE THE
GIVEN DIGITS ONE BY ONE (CELL NUMBER
1-9). EVERY ROW MUST ADD TO THE ROW
CLUE AND EVERY COLUMN TO ITS CLUE.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"VAULT-OF-SUMS",8
RUN
```

## AI Disclosure

Written with Claude.
