# Unix Time

Seconds since 1 January 1970 (UTC) for a date and time of day.

A Commodore 64 BASIC V2 tool.

## How to use

Press a number to change that value, then RETURN. An empty entry keeps the old value.

| Key | Value |
|---|---|
| 1 | YEAR |
| 2 | MONTH |
| 3 | DAY |
| 4 | HOUR |
| 5 | MINUTE |
| 6 | SECOND |

Weekday number 0 is Sunday.

`S` shows a password that holds your values, `L` loads one, `Q` quits. No disk is needed. A password from one tool is rejected by the others.

## To run

```bash
./build-and-run.sh
```

Needs VICE. On a real C64, load the `.prg` from `../build/` and type `RUN`.

The LICENSE file in the root of the project applies.

## AI Disclosure

Written with Claude.
