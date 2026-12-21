# Lava Lamp

Plasma blobs from a few sine tables, moved by changing three colour registers.

- Technique: multicolour text mode, custom charset, palette cycling.
- About 15 seconds to draw the blobs.

Build and run: `./build-and-run.sh` (needs VICE), or `../build.sh lava-lamp` and mount `../build/lava-lamp/lava-lamp.d64`.

On a C64: `LOAD"*",8` and `RUN`.
