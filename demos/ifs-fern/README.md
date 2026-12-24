# IFS Fern

Barnsley's fern and four more fractals grown by iterated function systems: a point is moved by one of a few affine maps picked at random, thousands of times, and a leaf, a maple leaf, a dragon, a Levy curve and a Koch curve appear dot by dot. The maths is done in real time with signed 7 bit fractions.

- Technique: real time iterated function systems in a hires bitmap: four signed multiplies per point, random map choice by thresholds, SID music.
Music: A mixolydian, tempo 6, pluck.

Build and run: `./build-and-run.sh` (needs VICE and the `xa` assembler), or `../build.sh ifs-fern` and mount `../build/ifs-fern/ifs-fern.d64`.

On a C64: `LOAD"*",8` and `RUN`. Space leaves the demo.

The LICENSE file in the root of the project applies.

## AI Disclosure

Written with Claude.
