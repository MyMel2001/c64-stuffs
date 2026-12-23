# Random Picker

Chooses one of your options for you.

A Commodore 64 BASIC V2 tool.

## How to use

Press a number to change that value, then RETURN. An empty entry keeps the old value. A single space clears a text entry.

| Key | Value |
|---|---|
| 1 | OPTION 1 |
| 2 | OPTION 2 |
| 3 | OPTION 3 |
| 4 | OPTION 4 |
| 5 | OPTION 5 |
| 6 | OPTION 6 |
| 7 | OPTION 7 |
| 8 | OPTION 8 |

Other keys, as shown on screen:

```
SPACE = CHOOSE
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
