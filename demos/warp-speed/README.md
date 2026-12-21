# Warp Speed

Stars sit on rays out from the centre. Two colour registers pulse in turn, so the stars seem to stream outwards at full speed.

- Technique: multicolour text mode, custom charset, palette cycling.
- The motion is full speed (it is only two POKEs per frame); the 10 seconds at the start is the stars being placed.

Build and run: `./build-and-run.sh` (needs VICE), or `../build.sh warp-speed` and mount `../build/warp-speed/warp-speed.d64`.

On a C64: `LOAD"*",8` and `RUN`.
