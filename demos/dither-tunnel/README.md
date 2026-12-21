# Dither Tunnel

A tunnel drawn once in four-way mirror with a twist, then moved by changing three colour registers.

- Technique: multicolour text mode, custom charset, palette cycling.
- About 10 seconds to draw the tunnel; after that the motion is smooth.

Build and run: `./build-and-run.sh` (needs VICE), or `../build.sh dither-tunnel` and mount `../build/dither-tunnel/dither-tunnel.d64`.

On a C64: `LOAD"*",8` and `RUN`.
