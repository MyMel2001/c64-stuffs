# Trip Fuel Cost

Fuel and cost for a drive.

A Commodore 64 BASIC V2 tool.

## How to use

Press a number to change that value, then RETURN. An empty entry keeps the old value.

| Key | Value |
|---|---|
| 1 | DISTANCE KM |
| 2 | L PER 100 KM |
| 3 | PRICE PER LITRE |
| 4 | PEOPLE |
| 5 | AVERAGE KM/H |

`S` shows a password that holds your values, `L` loads one, `Q` quits. No disk is needed. A password from one tool is rejected by the others.

## To run

```bash
./build-and-run.sh
```

Needs VICE. On a real C64, load the `.prg` from `../build/` and type `RUN`.

The LICENSE file in the root of the project applies.

## AI Disclosure

Written with Claude.
