# Warp Speed

A real 3D starfield: 72 stars fly towards you, each projected as x times the reciprocal of its distance. Near stars are big and white, far ones small and blue, and the speed swells and ebbs like an engine.

- Technique: real time perspective projection with a reciprocal table and signed multiplies, hires bitmap, SID music.
Music: F# minor, tempo 5, saw.

Build and run: `./build-and-run.sh` (needs VICE and the `xa` assembler), or `../build.sh warp-speed` and mount `../build/warp-speed/warp-speed.d64`.

On a C64: `LOAD"*",8` and `RUN`. Space leaves the demo.

The LICENSE file in the root of the project applies.

## AI Disclosure

Written with Claude.
