# Thermostat War

Hold a room at a comfy temperature while someone fights you.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
SET THE DIAL: 1 WARMER, 2 COOLER, 3
HOLD. AFTER YOU, THE OTHER PERSON
USUALLY NUDGES IT BACK TOWARD 20, AND
THE WINDOWS DRIFT THE ROOM. STAY IN
18-22 FOR THE WHOLE EVENING.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"THERMOSTAT-WAR",8
RUN
```

## AI Disclosure

Written with Claude.
