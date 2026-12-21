# Crow Bargain

Haggle with a crow whose patience shows only in its feathers.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
A CROW HAS YOUR KEY. OFFER BUTTONS. IT
WANTS A SECRET NUMBER OF THEM. EACH
LOW OFFER RUFFLES IT, AND AN OFFER
LOWER THAN BEFORE RUFFLES IT TWICE. A
CLOSE OFFER (WITHIN 10) MAKES IT HOP.
OFFER FAR TOO MUCH AND IT GROWS WARY.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"CROW-BARGAIN",8
RUN
```

## AI Disclosure

Written with Claude.
