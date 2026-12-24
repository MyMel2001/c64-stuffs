# Disk Blocks

How many blocks of a 1541 disk a file of some size takes up (254 bytes a block).

A Commodore 64 BASIC V2 tool.

## How to use

Press a number to change that value, then RETURN. An empty entry keeps the old value.

| Key | Value |
|---|---|
| 1 | FILE BYTES |
| 2 | FILES OF THAT SIZE |

A 1541 disk holds 664 free blocks. The calculation ignores the 144 directory entries limit.

`S` shows a password that holds your values, `L` loads one, `Q` quits. No disk is needed. A password from one tool is rejected by the others.

## To run

```bash
./build-and-run.sh
```

Needs VICE. On a real C64, load the `.prg` from `../build/` and type `RUN`.

The LICENSE file in the root of the project applies.

## AI Disclosure

Written with Claude.
