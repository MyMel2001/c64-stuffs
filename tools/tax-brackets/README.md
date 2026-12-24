# Tax Brackets

Income tax with three brackets: how much tax, and the effective and marginal rate.

A Commodore 64 BASIC V2 tool.

## How to use

Press a number to change that value, then RETURN. An empty entry keeps the old value.

| Key | Value |
|---|---|
| 1 | INCOME |
| 2 | BRACKET 1 TOP |
| 3 | BRACKET 2 TOP |
| 4 | RATE 1 PERCENT |
| 5 | RATE 2 PERCENT |
| 6 | RATE 3 PERCENT |

`S` shows a password that holds your values, `L` loads one, `Q` quits. No disk is needed. A password from one tool is rejected by the others.

## To run

```bash
./build-and-run.sh
```

Needs VICE. On a real C64, load the `.prg` from `../build/` and type `RUN`.

The LICENSE file in the root of the project applies.

## AI Disclosure

Written with Claude.
