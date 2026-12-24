# SID Frequency

The SID frequency register value for a pitch in Hz, with the two bytes to POKE.

A Commodore 64 BASIC V2 tool.

## How to use

Press a number to change that value, then RETURN. An empty entry keeps the old value.

| Key | Value |
|---|---|
| 1 | FREQUENCY HZ |
| 2 | CHIP 1=PAL 2=NTSC |

POKE 54273,high and POKE 54272,low for voice 1.

`S` shows a password that holds your values, `L` loads one, `Q` quits. No disk is needed. A password from one tool is rejected by the others.

## To run

```bash
./build-and-run.sh
```

Needs VICE. On a real C64, load the `.prg` from `../build/` and type `RUN`.

The LICENSE file in the root of the project applies.

## AI Disclosure

Written with Claude.
