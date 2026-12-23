# Team Splitter

Shuffles up to eight people into teams.

A Commodore 64 BASIC V2 tool.

## How to use

Press a number to change that value, then RETURN. An empty entry keeps the old value. A single space clears a text entry.

| Key | Value |
|---|---|
| 1 | NAME 1 |
| 2 | NAME 2 |
| 3 | NAME 3 |
| 4 | NAME 4 |
| 5 | NAME 5 |
| 6 | NAME 6 |
| 7 | NAME 7 |
| 8 | NAME 8 |

Other keys, as shown on screen:

```
SPACE=SHUFFLE  T=TEAM COUNT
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
