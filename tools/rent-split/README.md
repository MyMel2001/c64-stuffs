# Rent Split

Splits the rent between three rooms in proportion to their size, with a bonus for a private bathroom.

A Commodore 64 BASIC V2 tool.

## How to use

Press a number to change that value, then RETURN. An empty entry keeps the old value.

| Key | Value |
|---|---|
| 1 | TOTAL RENT |
| 2 | ROOM 1 SQ M |
| 3 | ROOM 2 SQ M |
| 4 | ROOM 3 SQ M |
| 5 | BATH BONUS PERCENT |
| 6 | ROOM WITH BATH |

`S` shows a password that holds your values, `L` loads one, `Q` quits. No disk is needed. A password from one tool is rejected by the others.

## To run

```bash
./build-and-run.sh
```

Needs VICE. On a real C64, load the `.prg` from `../build/` and type `RUN`.

The LICENSE file in the root of the project applies.

## AI Disclosure

Written with Claude.
