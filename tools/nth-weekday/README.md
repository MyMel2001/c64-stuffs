# Nth Weekday

The date of, say, the third Thursday of a month. N of 5 means the last one.

A Commodore 64 BASIC V2 tool.

## How to use

Press a number to change that value, then RETURN. An empty entry keeps the old value.

| Key | Value |
|---|---|
| 1 | YEAR |
| 2 | MONTH |
| 3 | WEEKDAY 0=SUN 6=SAT |
| 4 | N (1-5, 5=LAST) |

`S` shows a password that holds your values, `L` loads one, `Q` quits. No disk is needed. A password from one tool is rejected by the others.

## To run

```bash
./build-and-run.sh
```

Needs VICE. On a real C64, load the `.prg` from `../build/` and type `RUN`.

The LICENSE file in the root of the project applies.

## AI Disclosure

Written with Claude.
