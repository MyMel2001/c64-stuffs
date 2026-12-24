# Roast Timer

When to put the roast in so dinner is ready on time, with a rest at the end.

A Commodore 64 BASIC V2 tool.

## How to use

Press a number to change that value, then RETURN. An empty entry keeps the old value.

| Key | Value |
|---|---|
| 1 | WEIGHT KG |
| 2 | MINUTES PER KG |
| 3 | EXTRA MINUTES |
| 4 | REST MINUTES |
| 5 | DINNER HOUR (0-23) |
| 6 | DINNER MINUTE |

`S` shows a password that holds your values, `L` loads one, `Q` quits. No disk is needed. A password from one tool is rejected by the others.

## To run

```bash
./build-and-run.sh
```

Needs VICE. On a real C64, load the `.prg` from `../build/` and type `RUN`.

The LICENSE file in the root of the project applies.

## AI Disclosure

Written with Claude.
