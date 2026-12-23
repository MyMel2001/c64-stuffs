# Sheet 64

A spreadsheet with formulas that saves OpenDocument (.ods) and CSV.

A Commodore 64 BASIC V2 application.

## How to use

8 columns (A to H) by 20 rows. A cell holds a number, text, or a formula starting with `=`: `+ - * / ( )`, cell names such as `B3`, and `SUM`, `AVG`, `MIN`, `MAX` over a range like `A1:A9`. A bad formula, division by zero or cells that refer to each other in a circle show `ERR`.

| Key | Action |
|---|---|
| cursor keys | move |
| RETURN / DEL | edit / clear the cell |
| S / L | save and load your work |
| X | export OpenDocument spreadsheet (.ods), formulas included |
| V | export values as CSV |
| C / Q | new sheet / quit |

Recalculating a sheet with many formulas takes a while, and so does export: allow several minutes.

## Getting your files onto a computer

Files are saved to the disk in drive 8. With `./build-and-run.sh` that is `tools/build/spreadsheet/spreadsheet.d64`. Quit VICE, then from the `tools` folder:

```bash
./export.sh spreadsheet
```

The files land in `tools/build/spreadsheet/files/`.

## To run

```bash
./build-and-run.sh
```

Needs VICE. On a real C64, load the `.prg` from `../build/` and type `RUN`.

The LICENSE file in the root of the project applies.

## AI Disclosure

Written with Claude.
