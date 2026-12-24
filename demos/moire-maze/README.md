# Moire Maze

Interfering rings from a few point sources, drawn by the program itself, swaying sideways line by line on a stable raster.

- Technique: a procedurally rendered multicolour bitmap (rings), per-line sideways wobble on a stable raster, SID music and a smooth scroller.
Music: C dorian, tempo 5, pluck.

Build and run: `./build-and-run.sh` (needs VICE and the `xa` assembler), or `../build.sh moire-maze` and mount `../build/moire-maze/moire-maze.d64`.

On a C64: `LOAD"*",8` and `RUN`. Space leaves the demo.

The LICENSE file in the root of the project applies.

## AI Disclosure

Written with Claude.
