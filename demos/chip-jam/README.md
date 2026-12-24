# Chip Jam

A look inside the music player: a cursor sweeps across the screen and every sounding SID voice leaves a glowing dot at the height of its note, three bars fill with every new note, and the drum voice flashes the border. All of it is read from the variables of the player itself.

- Technique: reading the player state (note, gate counter, on flag) from an interrupt driven music engine, a decaying piano roll on the ramp font, peak bars, SID music and a scroller.
Music: F minor, tempo 6, pluck.

Build and run: `./build-and-run.sh` (needs VICE and the `xa` assembler), or `../build.sh chip-jam` and mount `../build/chip-jam/chip-jam.d64`.

On a C64: `LOAD"*",8` and `RUN`. Space leaves the demo.

The LICENSE file in the root of the project applies.

## AI Disclosure

Written with Claude.
