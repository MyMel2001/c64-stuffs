# Lissajous Scope

An oscilloscope draws six frequency ratios in turn on an 80x50 grid of half-block characters, with colour changing along the curve.

- Technique: half-block graphics (custom charset), SIN.

Build and run: `./build-and-run.sh` (needs VICE), or `../build.sh lissajous-scope` and mount `../build/lissajous-scope/lissajous-scope.d64`.

On a C64: `LOAD"*",8` and `RUN`.
