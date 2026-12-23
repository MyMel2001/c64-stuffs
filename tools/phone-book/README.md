# Phone Book

Eight names and numbers, with search.

A Commodore 64 BASIC V2 tool.

## How to use

Press a number to change that value, then RETURN. An empty entry keeps the old value. A single space clears a text entry.

| Key | Value |
|---|---|
| 1 | ENTRY 1 |
| 2 | ENTRY 2 |
| 3 | ENTRY 3 |
| 4 | ENTRY 4 |
| 5 | ENTRY 5 |
| 6 | ENTRY 6 |
| 7 | ENTRY 7 |
| 8 | ENTRY 8 |

Other keys, as shown on screen:

```
F=FIND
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
