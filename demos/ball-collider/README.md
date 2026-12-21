# Ball Collider

Four sprites bounce around a box. The VIC-II sprite collision register says when two touch; the border colour counts the bumps.

- Technique: sprite-sprite collision register.

Build and run: `./build-and-run.sh` (needs VICE), or `../build.sh ball-collider` and mount `../build/ball-collider/ball-collider.d64`.

On a C64: `LOAD"*",8` and `RUN`.
