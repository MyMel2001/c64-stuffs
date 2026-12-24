# Lava Lamp

Five metaballs drift, merge and part in real time: the field is summed from one over distance squared for every ball on a 20 x 12 grid and shown through the dithered ramp font, with a glow around every blob and a palette that changes now and then.

- Technique: real time metaballs with table lookups (squares and inverse squares), unrolled per ball code, signed multiplies for the sine paths, double buffered multicolour ramp font text, SID music and a scroller.
Music: G# dorian, tempo 7, tri.

Build and run: `./build-and-run.sh` (needs VICE and the `xa` assembler), or `../build.sh lava-lamp` and mount `../build/lava-lamp/lava-lamp.d64`.

On a C64: `LOAD"*",8` and `RUN`. Space leaves the demo.

The LICENSE file in the root of the project applies.

## AI Disclosure

Written with Claude.
