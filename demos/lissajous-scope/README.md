# Lissajous Scope

An oscilloscope that never stops: 200 dots trace a Lissajous curve whose phase turns every frame while the ratio of the two frequencies changes from 3:2 to 5:4, 7:6 and more. The old dots are erased by plotting them again, and the cells are coloured in phosphor gradients.

- Technique: real time XOR plotting in a hires bitmap with a sine table driven by 16 bit phase accumulators, SID music.
Music: G dorian, tempo 6, pluck.

Build and run: `./build-and-run.sh` (needs VICE and the `xa` assembler), or `../build.sh lissajous-scope` and mount `../build/lissajous-scope/lissajous-scope.d64`.

On a C64: `LOAD"*",8` and `RUN`. Space leaves the demo.

The LICENSE file in the root of the project applies.

## AI Disclosure

Written with Claude.
