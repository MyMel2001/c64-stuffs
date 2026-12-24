# Ball Collider

Eight sprite balls bounce in a box with gravity that turns a quarter every few seconds. Balls that touch swap their speed on the axis of impact and flash white: the VIC-II sprite collision register says when, and a software test says how hard.

- Technique: real time physics on eight sprites (16 bit positions, velocities, wall losses, pair tests with a signed compare), the sprite collision register, a ramp font backdrop, SID music and a scroller.
Music: D# mixolydian, tempo 6, lead.

Build and run: `./build-and-run.sh` (needs VICE and the `xa` assembler), or `../build.sh ball-collider` and mount `../build/ball-collider/ball-collider.d64`.

On a C64: `LOAD"*",8` and `RUN`. Space leaves the demo.

The LICENSE file in the root of the project applies.

## AI Disclosure

Written with Claude.
