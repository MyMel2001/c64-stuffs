# Blood Moon Bars

Raster bars in the background on a stable raster behind a big title.

- Technique: rasterbars on a stable double-interrupt raster, written cycle exact on every line including the bad lines (6 bars), big 2x2 title, SID music and a scroller.
Music: G# harmonic, tempo 7, saw.

Build and run: `./build-and-run.sh` (needs VICE and the `xa` assembler), or `../build.sh blood-moon-bars` and mount `../build/blood-moon-bars/blood-moon-bars.d64`.

On a C64: `LOAD"*",8` and `RUN`. Space leaves the demo.

The LICENSE file in the root of the project applies.

## AI Disclosure

Written with Claude.
