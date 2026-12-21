# Lamp Post Relay

Light a street by passing flame along posts of different reach.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
EACH POST HAS A REACH. LIGHT A POST
(TYPE ITS NUMBER) AND THE FLAME JUMPS
TO ANY UNLIT POST WITHIN ITS REACH.
LIGHT ALL POSTS WITH A LIMITED NUMBER
OF MATCHES. THE FIRST POST STARTS LIT.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. A 9-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. During a level, **Q** gives up and returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"LAMP-POST-RELAY",8
RUN
```

## AI Disclosure

Written with Claude.
