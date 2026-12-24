# Pan Scaler

How much to scale a recipe when you change the baking pan.

A Commodore 64 BASIC V2 tool.

## How to use

Press a number to change that value, then RETURN. An empty entry keeps the old value.

| Key | Value |
|---|---|
| 1 | OLD SHAPE 1=ROUND 2=SQUARE |
| 2 | OLD SIZE CM |
| 3 | NEW SHAPE 1=ROUND 2=SQUARE |
| 4 | NEW SIZE CM |

`S` shows a password that holds your values, `L` loads one, `Q` quits. No disk is needed. A password from one tool is rejected by the others.

## To run

```bash
./build-and-run.sh
```

Needs VICE. On a real C64, load the `.prg` from `../build/` and type `RUN`.

The LICENSE file in the root of the project applies.

## AI Disclosure

Written with Claude.
