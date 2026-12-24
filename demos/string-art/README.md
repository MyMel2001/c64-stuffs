# String Art

Curve stitching that moves: the line between two bouncing points is drawn again and again, the last 18 lines stay on screen, and everything is mirrored left to right. The colours flow through the web as the cell colours rotate.

- Technique: real time line drawing in a hires bitmap: a Bresenham line routine with XOR plotting and a ring buffer of lines, SID music.
Music: E lydian, tempo 6, lead.

Build and run: `./build-and-run.sh` (needs VICE and the `xa` assembler), or `../build.sh string-art` and mount `../build/string-art/string-art.d64`.

On a C64: `LOAD"*",8` and `RUN`. Space leaves the demo.

The LICENSE file in the root of the project applies.

## AI Disclosure

Written with Claude.
