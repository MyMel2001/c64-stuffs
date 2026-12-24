# Falling Sand

A falling sand simulation in text mode: three spouts pour coloured grains over a field of pegs onto two funnels, the grains pile up and slide down the slopes like real sand, and now and then a trap door opens in the floor so that the heap drains away. It replaces the old dither tunnel, which the newer tunnel demos had made redundant.

- Technique: a cellular automaton on a 64 byte stride grid with indirect indexed addressing, bottom up scanning with alternating slide directions, incremental screen updates, SID music and a scroller.
Music: C# minor, tempo 7, arp.

Build and run: `./build-and-run.sh` (needs VICE and the `xa` assembler), or `../build.sh falling-sand` and mount `../build/falling-sand/falling-sand.d64`.

On a C64: `LOAD"*",8` and `RUN`. Space leaves the demo.

The LICENSE file in the root of the project applies.

## AI Disclosure

Written with Claude.
