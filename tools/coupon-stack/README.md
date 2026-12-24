# Coupon Stack

What you pay after two percentage discounts and a money-off coupon.

A Commodore 64 BASIC V2 tool.

## How to use

Press a number to change that value, then RETURN. An empty entry keeps the old value.

| Key | Value |
|---|---|
| 1 | PRICE |
| 2 | DISCOUNT 1 PERCENT |
| 3 | DISCOUNT 2 PERCENT |
| 4 | COUPON OFF |

Two percentage discounts stack one after the other, so 20 and 10 is 28 off, not 30.

`S` shows a password that holds your values, `L` loads one, `Q` quits. No disk is needed. A password from one tool is rejected by the others.

## To run

```bash
./build-and-run.sh
```

Needs VICE. On a real C64, load the `.prg` from `../build/` and type `RUN`.

The LICENSE file in the root of the project applies.

## AI Disclosure

Written with Claude.
