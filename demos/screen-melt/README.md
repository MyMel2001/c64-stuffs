# Screen Melt

Four pictures built from the dithered ramp font - a title, an outrun sunset, a ringed planet and a vortex - melt into each other column by column, with a random walk of start delays and a fall that accelerates, like the classic shooter wipe.

- Technique: column major picture storage, indexed indirect (zp,x) writes with a stride of 40, a random walk of delays, accelerating columns, redraw only of moving columns, SID music and a scroller.
Music: G harmonic, tempo 6, saw.

Build and run: `./build-and-run.sh` (needs VICE and the `xa` assembler), or `../build.sh screen-melt` and mount `../build/screen-melt/screen-melt.d64`.

On a C64: `LOAD"*",8` and `RUN`. Space leaves the demo.

The LICENSE file in the root of the project applies.

## AI Disclosure

Written with Claude.
