# Screen Melt

A rainbow picture melts down the screen one column at a time, by moving the colour RAM two rows at each step. Then a new picture appears. Any key quits.

- Technique: colour RAM moves by a small machine code routine called from BASIC.

Build and run: `./build-and-run.sh` (needs VICE), or `../build.sh screen-melt` and mount `../build/screen-melt/screen-melt.d64`.

On a C64: `LOAD"*",8` and `RUN`.
