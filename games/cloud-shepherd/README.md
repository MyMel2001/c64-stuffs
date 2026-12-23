# Cloud Shepherd

Merge clouds into rain clouds over the right fields.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
CLOUDS DRIFT RIGHT ONE FIELD PER TURN.
PRESS A FIELD NUMBER (1-8) TO HOLD THE
CLOUD THERE, SO THE ONE BEHIND MERGES.
A CLOUD OF SIZE 3+ RAINS ON THE FIELD
IT IS OVER. WATER ENOUGH FIELDS.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"CLOUD-SHEPHERD",8
RUN
```

## AI Disclosure

Written with Claude.
