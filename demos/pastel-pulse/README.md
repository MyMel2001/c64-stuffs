# Pastel Pulse

Raster bars in the border and the background on a stable raster behind a big title.

- Technique: rasterbars on a stable double-interrupt raster, written cycle exact on every line including the bad lines (8 bars, second set in the border), big 2x2 title, SID music and a scroller.
Music: C# mixolydian, tempo 5, saw.

Build and run: `./build-and-run.sh` (needs VICE and the `xa` assembler), or `../build.sh pastel-pulse` and mount `../build/pastel-pulse/pastel-pulse.d64`.

On a C64: `LOAD"*",8` and `RUN`. Space leaves the demo.

The LICENSE file in the root of the project applies.

## AI Disclosure

Written with Claude.
