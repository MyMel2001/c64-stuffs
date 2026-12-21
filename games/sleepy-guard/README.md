# Sleepy Guard

Sneak past a guard whose yawns reveal when they will look.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
CREEP TO THE VAULT. SPACE=STEP,
H=HIDE. A YAWN SAYS HOW MANY TURNS
REMAIN BEFORE THE GUARD LOOKS. SOME
YAWNS ARE MUFFLED. HIDE WHEN THE GUARD
LOOKS.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"SLEEPY-GUARD",8
RUN
```

## AI Disclosure

Written with Claude.
