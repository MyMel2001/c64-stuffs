# Weighted Grade

Your overall grade from four scores and the weight of each.

A Commodore 64 BASIC V2 tool.

## How to use

Press a number to change that value, then RETURN. An empty entry keeps the old value.

| Key | Value |
|---|---|
| 1 | SCORE 1 |
| 2 | SCORE 2 |
| 3 | SCORE 3 |
| 4 | SCORE 4 |
| 5 | WEIGHT 1 |
| 6 | WEIGHT 2 |
| 7 | WEIGHT 3 |
| 8 | WEIGHT 4 |

`S` shows a password that holds your values, `L` loads one, `Q` quits. No disk is needed. A password from one tool is rejected by the others.

## To run

```bash
./build-and-run.sh
```

Needs VICE. On a real C64, load the `.prg` from `../build/` and type `RUN`.

The LICENSE file in the root of the project applies.

## AI Disclosure

Written with Claude.
