# Who Owns What

Match people to pets and houses from a list of clues.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
PEOPLE A, B, C... EACH OWN ONE PET AND
LIVE IN ONE COLOURED HOUSE. CLUES ARE
ALL TRUE. TYPE THE PETS (1=CAT 2=DOG
3=FISH 4=BIRD) FOR EACH PERSON, THEN
THE COLOURS (1=RED 2=GREEN 3=BLUE
4=GOLD).
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"WHO-OWNS-WHAT",8
RUN
```

## AI Disclosure

Written with Claude.
