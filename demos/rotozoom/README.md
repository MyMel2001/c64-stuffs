# Rotozoom

A real time rotozoomer: a small texture of dithered gradients is rotated and zoomed over the whole text screen while the centre drifts and the palette changes. It replaces the old kaleidoscope, which the newer mirror demos made redundant.

- Technique: per sample 8.8 fixed point texture stepping (20 x 24 samples, two cells each), signed 8 bit multiplies for the rotation, double buffered multicolour ramp font text, palette changes, SID music and a scroller.
Music: G dorian, tempo 6, lead.

Build and run: `./build-and-run.sh` (needs VICE and the `xa` assembler), or `../build.sh rotozoom` and mount `../build/rotozoom/rotozoom.d64`.

On a C64: `LOAD"*",8` and `RUN`. Space leaves the demo.

The LICENSE file in the root of the project applies.

## AI Disclosure

Written with Claude.
