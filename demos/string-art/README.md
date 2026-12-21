# String Art

Curve stitching: 13 straight lines per quadrant, drawn in coloured dots, make a smooth curved envelope. Any key redraws in new colours; Q quits.

- Technique: char plotting with 4-way mirroring.
- Takes about 15 seconds to draw.

Build and run: `./build-and-run.sh` (needs VICE), or `../build.sh string-art` and mount `../build/string-art/string-art.d64`.

On a C64: `LOAD"*",8` and `RUN`.
