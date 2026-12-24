# Spiral Galaxy

A galaxy seen at an angle: 110 stars on two logarithmic spiral arms, each star turning at its own speed so that the core races ahead of the rim. The stars are projected with real multiplications every frame; colours run from a white core through yellow and orange to blue.

- Technique: real time star projection (signed 8 bit multiplies) with XOR plotting in a hires bitmap, SID music.
Music: C phrygian, tempo 7, tri.

Build and run: `./build-and-run.sh` (needs VICE and the `xa` assembler), or `../build.sh spiral-galaxy` and mount `../build/spiral-galaxy/spiral-galaxy.d64`.

On a C64: `LOAD"*",8` and `RUN`. Space leaves the demo.

The LICENSE file in the root of the project applies.

## AI Disclosure

Written with Claude.
