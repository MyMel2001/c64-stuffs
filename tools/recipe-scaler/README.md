# Recipe Scaler

Resize a recipe for more or fewer people.

A Commodore 64 BASIC V2 tool.

## How to use

Press a number to change that value, then RETURN. An empty entry keeps the old value.

| Key | Value |
|---|---|
| 1 | RECIPE SERVES |
| 2 | YOU NEED |
| 3 | INGREDIENT 1 |
| 4 | INGREDIENT 2 |
| 5 | INGREDIENT 3 |
| 6 | INGREDIENT 4 |
| 7 | INGREDIENT 5 |

`S` shows a password that holds your values, `L` loads one, `Q` quits. No disk is needed. A password from one tool is rejected by the others.

## To run

```bash
./build-and-run.sh
```

Needs VICE. On a real C64, load the `.prg` from `../build/` and type `RUN`.

The LICENSE file in the root of the project applies.

## AI Disclosure

Written with Claude.
