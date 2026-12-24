# Brick Count

Bricks and mortar for a wall, with waste.

A Commodore 64 BASIC V2 tool.

## How to use

Press a number to change that value, then RETURN. An empty entry keeps the old value.

| Key | Value |
|---|---|
| 1 | WALL LENGTH M |
| 2 | WALL HEIGHT M |
| 3 | BRICK LENGTH MM |
| 4 | BRICK HEIGHT MM |
| 5 | MORTAR JOINT MM |
| 6 | WASTE PERCENT |

`S` shows a password that holds your values, `L` loads one, `Q` quits. No disk is needed. A password from one tool is rejected by the others.

## To run

```bash
./build-and-run.sh
```

Needs VICE. On a real C64, load the `.prg` from `../build/` and type `RUN`.

The LICENSE file in the root of the project applies.

## AI Disclosure

Written with Claude.
