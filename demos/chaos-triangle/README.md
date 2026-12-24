# Chaos Triangle

The chaos game in real time: a point jumps a fixed fraction of the way towards a random corner, over and over, and a Sierpinski triangle appears out of the noise. Then come a carpet, a pentagon, a hexagon, a cross and a heptagon, and games with rules about which corner may be picked next. Every cell takes the colour of the corner that last painted it.

- Technique: real time chaos game in a hires bitmap: plot, colour cell and an 8 by 8 bit multiply in 6502 machine code, SID music.
Music: F minor, tempo 6, arp.

Build and run: `./build-and-run.sh` (needs VICE and the `xa` assembler), or `../build.sh chaos-triangle` and mount `../build/chaos-triangle/chaos-triangle.d64`.

On a C64: `LOAD"*",8` and `RUN`. Space leaves the demo.

The LICENSE file in the root of the project applies.

## AI Disclosure

Written with Claude.
