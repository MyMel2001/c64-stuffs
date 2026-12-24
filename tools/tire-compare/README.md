# Tyre Compare

Diameter of two tyre sizes (like 205/55 R16) and what the speedometer says.

A Commodore 64 BASIC V2 tool.

## How to use

Press a number to change that value, then RETURN. An empty entry keeps the old value.

| Key | Value |
|---|---|
| 1 | WIDTH MM 1 |
| 2 | ASPECT 1 |
| 3 | RIM INCH 1 |
| 4 | WIDTH MM 2 |
| 5 | ASPECT 2 |
| 6 | RIM INCH 2 |

`S` shows a password that holds your values, `L` loads one, `Q` quits. No disk is needed. A password from one tool is rejected by the others.

## To run

```bash
./build-and-run.sh
```

Needs VICE. On a real C64, load the `.prg` from `../build/` and type `RUN`.

The LICENSE file in the root of the project applies.

## AI Disclosure

Written with Claude.
