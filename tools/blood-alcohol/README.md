# Blood Alcohol

A rough estimate of blood alcohol from the drinks (Widmark). Never drive after drinking.

A Commodore 64 BASIC V2 tool.

## How to use

Press a number to change that value, then RETURN. An empty entry keeps the old value.

| Key | Value |
|---|---|
| 1 | STANDARD DRINKS |
| 2 | BODY KG |
| 3 | SEX 1=MALE 2=FEMALE |
| 4 | HOURS SINCE FIRST |

One standard drink is 10 g of alcohol. This is only an estimate and no safe limit to drive.

`S` shows a password that holds your values, `L` loads one, `Q` quits. No disk is needed. A password from one tool is rejected by the others.

## To run

```bash
./build-and-run.sh
```

Needs VICE. On a real C64, load the `.prg` from `../build/` and type `RUN`.

The LICENSE file in the root of the project applies.

## AI Disclosure

Written with Claude.
