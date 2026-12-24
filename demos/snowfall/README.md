# Snowfall

Sixteen snowflakes of three sizes and speeds drift past pine trees and a moon, on only eight hardware sprites: a sprite multiplexer sorts the flakes by height and a chain of raster interrupts hands every sprite its second flake as soon as the first has finished. Jingle Bells plays on the SID.

- Technique: a sprite multiplexer (insertion sort by y, eight raster interrupts with lines worked out every frame), custom pine tree characters, a ramp font night sky, SID music (Jingle Bells, traditional) and a scroller.
Music: Jingle Bells (traditional), arranged for the three SID voices.

Build and run: `./build-and-run.sh` (needs VICE and the `xa` assembler), or `../build.sh snowfall` and mount `../build/snowfall/snowfall.d64`.

On a C64: `LOAD"*",8` and `RUN`. Space leaves the demo.

The LICENSE file in the root of the project applies.

## AI Disclosure

Written with Claude.
