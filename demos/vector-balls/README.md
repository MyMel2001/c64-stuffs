# Vector Balls

Eight hardware sprites chase each other around a 3:2 Lissajous knot. The positions come from a table worked out at start-up.

- Technique: 8 sprites, table-driven motion.
- Frame rate is a few frames per second; that is BASIC.

Build and run: `./build-and-run.sh` (needs VICE), or `../build.sh vector-balls` and mount `../build/vector-balls/vector-balls.d64`.

On a C64: `LOAD"*",8` and `RUN`.
