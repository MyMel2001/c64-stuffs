# Bus Hopper

Plan bus rides from the first stop to the last with few transfers.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
EACH BUS LINE STOPS AT A LIST OF
STOPS. YOU START AT STOP 1. A RIDE
TAKES YOU FROM WHERE YOU ARE (ON THAT
LINE) TO ANY OTHER STOP OF THE SAME
LINE. REACH THE LAST STOP WITHIN THE
RIDES YOU ARE GIVEN.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"BUS-HOPPER",8
RUN
```

## AI Disclosure

Written with Claude.
