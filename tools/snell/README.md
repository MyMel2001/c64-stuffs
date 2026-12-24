# Snell's Law

Light bending between two materials, and the critical angle.

A Commodore 64 BASIC V2 tool.

## How to use

Press a number to change that value, then RETURN. An empty entry keeps the old value.

| Key | Value |
|---|---|
| 1 | INDEX 1 (AIR=1) |
| 2 | INDEX 2 (WATER 1.33) |
| 3 | INCIDENT ANGLE |

A sine of 1 or more means total internal reflection; the refracted angle shows 0.

`S` shows a password that holds your values, `L` loads one, `Q` quits. No disk is needed. A password from one tool is rejected by the others.

## To run

```bash
./build-and-run.sh
```

Needs VICE. On a real C64, load the `.prg` from `../build/` and type `RUN`.

The LICENSE file in the root of the project applies.

## AI Disclosure

Written with Claude.
