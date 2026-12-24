# Generative Garden

Trees grow branch by branch under a dusk, night, day and dawn sky. Every branch is drawn by a stack of jobs: it forks into two shorter ones at a slightly random angle until the twigs bloom. No two trees are the same.

- Technique: real time recursive tree growth: a job stack, sine and cosine tables, signed multiplies, an OR line routine and per cell colours in a hires bitmap, SID music.
Music: G major, tempo 7, pluck.

Build and run: `./build-and-run.sh` (needs VICE and the `xa` assembler), or `../build.sh generative-garden` and mount `../build/generative-garden/generative-garden.d64`.

On a C64: `LOAD"*",8` and `RUN`. Space leaves the demo.

The LICENSE file in the root of the project applies.

## AI Disclosure

Written with Claude.
