# Random Numbers

Draws numbers, like a lottery pick.

A Commodore 64 BASIC V2 tool.

## How to use

Press a number to change that value, then RETURN. An empty entry keeps the old value.

| Key | Value |
|---|---|
| 1 | LOWEST |
| 2 | HIGHEST |
| 3 | HOW MANY |
| 4 | 1=NO REPEATS |

Other keys, as shown on screen:

```
SPACE = DRAW
```

`S` shows a password that holds your values, `L` loads one, `Q` quits. No disk is needed. A password from one tool is rejected by the others.

## To run

```bash
./build-and-run.sh
```

Needs VICE. On a real C64, load the `.prg` from `../build/` and type `RUN`.

The LICENSE file in the root of the project applies.

## AI Disclosure

Written with Claude.
