# Paint Estimator

Paint needed for the walls of a room.

A Commodore 64 BASIC V2 tool.

## How to use

Press a number to change that value, then RETURN. An empty entry keeps the old value.

| Key | Value |
|---|---|
| 1 | ROOM LENGTH M |
| 2 | ROOM WIDTH M |
| 3 | WALL HEIGHT M |
| 4 | DOORS |
| 5 | WINDOWS |
| 6 | COATS |
| 7 | M2 PER LITRE |

`S` shows a password that holds your values, `L` loads one, `Q` quits. No disk is needed. A password from one tool is rejected by the others.

## To run

```bash
./build-and-run.sh
```

Needs VICE. On a real C64, load the `.prg` from `../build/` and type `RUN`.

The LICENSE file in the root of the project applies.

## AI Disclosure

Written with Claude.
