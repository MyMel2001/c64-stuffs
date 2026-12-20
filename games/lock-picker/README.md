# Lock Picker

Set every pin. Listen to how close you are.

A Commodore 64 BASIC V2 game. Note that the LICENSE file in the root of this repository applies to it.

## How to play

```
A/D PICK A PIN. W/S MOVE IT.
SPACE TESTS IT. Q QUITS.
```

## Levels and passwords

There are 20 levels, each harder than the last, and 3 lives per sitting. An 8-letter password is shown before every level and on game over. It stores your level and score, so no disk is needed.

On the title screen press **N** for a new game, **P** to type a password, or **Q** to quit. Between levels, **Q** returns to the title.

## To load

Run `./build-and-run.sh` (needs VICE), or put the program on a disk and type:

```
LOAD"LOCK-PICKER",8
RUN
```

## Related games

- [Trapped Lock](../trapped-lock/README.md)
- [Blind Pins](../blind-pins/README.md)

## AI Disclosure

Written with Claude.
