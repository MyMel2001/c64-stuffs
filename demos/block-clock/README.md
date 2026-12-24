# Block Clock

An analog clock that runs on the raster interrupt: a dial with sixty ticks, hour, minute and second hands drawn as XOR lines, a ring of dots that fills with the seconds, and a digital readout. It starts at ten past ten, as clocks in the shops do.

- Technique: real time line drawing in a hires bitmap with sine tables from Python, a software clock counted in the raster interrupt, SID music.
Music: F major, tempo 8, tri.

Build and run: `./build-and-run.sh` (needs VICE and the `xa` assembler), or `../build.sh block-clock` and mount `../build/block-clock/block-clock.d64`.

On a C64: `LOAD"*",8` and `RUN`. Space leaves the demo.

The LICENSE file in the root of the project applies.

## AI Disclosure

Written with Claude.
