# Mandel Blocks

The Mandelbrot set in 20x13 colour blocks, 40 columns wide, with the bottom half mirrored from the top. The cardioid and the main bulb are skipped to save time.

- Technique: floating point, symmetry.
- Takes about three minutes. Press a key at any time to quit; once drawn it waits for a key.

Build and run: `./build-and-run.sh` (needs VICE), or `../build.sh mandel-blocks` and mount `../build/mandel-blocks/mandel-blocks.d64`.

On a C64: `LOAD"*",8` and `RUN`.
