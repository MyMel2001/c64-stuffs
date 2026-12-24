# Life Bloom

Conway's Game of Life with glowing trails: every cell is born in a colour of its own and fades away over a dozen generations after it dies, so gliders leave comets and oscillators bloom. When the world settles down a fresh random soup is seeded. It replaces the old Mandelbrot demo, which the many newer fractal demos had made redundant.

- Technique: a 40 x 24 toroidal automaton with edge copies, nine row pointers and indirect indexed summing, rule tables, per cell fade levels on the ramp font, incremental screen updates, SID music and a scroller.
Music: G# lydian, tempo 7, lead.

Build and run: `./build-and-run.sh` (needs VICE and the `xa` assembler), or `../build.sh life-bloom` and mount `../build/life-bloom/life-bloom.d64`.

On a C64: `LOAD"*",8` and `RUN`. Space leaves the demo.

The LICENSE file in the root of the project applies.

## AI Disclosure

Written with Claude.
