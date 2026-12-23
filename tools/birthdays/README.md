# Birthday List

Shows how many days until each birthday.

A Commodore 64 BASIC V2 tool.

## How to use

Press a number to change that value, then RETURN. An empty entry keeps the old value. A single space clears a text entry.

| Key | Value |
|---|---|
| 1 | TODAY MONTH |
| 2 | TODAY DAY |
| 3 | PERSON 1 |
| 4 | PERSON 2 |
| 5 | PERSON 3 |
| 6 | PERSON 4 |
| 7 | PERSON 5 |
| 8 | PERSON 6 |

Other keys, as shown on screen:

```
WRITE ENTRIES AS NAME MM-DD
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
