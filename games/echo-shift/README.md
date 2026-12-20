# Echo Shift

Type each key as the NEXT number: 4 wraps to 1.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
KEYS ARE 1 2 3 4.
THE SEQUENCE GROWS EVERY ROUND.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. An 8-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. Between levels, **Q** returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"ECHO-SHIFT",8
RUN
```

## Related games

- [Echo Keys](../echo-keys/README.md)
- [Mirror Echo](../mirror-echo/README.md)

## AI Disclosure

Written with Claude.
