# Vector Balls

The classic vector balls: eight sprite balls sit on the corners of a 3D shape that turns about two axes and morphs from a cube into a ring, a helix, an octahedron, an antiprism and a wave. The nearest ball is always in front and the near half are doubled in size.

- Technique: real time 3D rotation of eight sprite balls with signed multiplies, depth ranking for the sprite priority, sprite expansion for depth, a ramp font backdrop with a perspective grid, SID music and a scroller.
Music: G dorian, tempo 6, arp.

Build and run: `./build-and-run.sh` (needs VICE and the `xa` assembler), or `../build.sh vector-balls` and mount `../build/vector-balls/vector-balls.d64`.

On a C64: `LOAD"*",8` and `RUN`. Space leaves the demo.

The LICENSE file in the root of the project applies.

## AI Disclosure

Written with Claude.
