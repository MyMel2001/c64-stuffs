# Packing List

Tick things off as they go in the bag.

A Commodore 64 BASIC V2 tool.

## How to use

Press a number to change that value, then RETURN. An empty entry keeps the old value. A single space clears a text entry.

| Key | Value |
|---|---|
| 1 | PACK 1 |
| 2 | PACK 2 |
| 3 | PACK 3 |
| 4 | PACK 4 |
| 5 | PACK 5 |
| 6 | PACK 6 |
| 7 | PACK 7 |
| 8 | PACK 8 |

Other keys, as shown on screen:

```
M=MARK/UNMARK  C=CLEAR MARKS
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
