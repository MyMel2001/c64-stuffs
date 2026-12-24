# Bobbing Letters

Eight double size sprite letters ride three sine waves in front of a sunset, change colour as they go, and swap messages: the letters fly off to the right, take their new shapes and glide back in with an ease-out.

- Technique: sprite letters drawn from the ROM font, X and Y expansion, 16 bit eased positions, sine waves, the sprite X MSB register, a ramp font backdrop, SID music and a scroller.
Music: A major, tempo 6, arp.

Build and run: `./build-and-run.sh` (needs VICE and the `xa` assembler), or `../build.sh bobbing-letters` and mount `../build/bobbing-letters/bobbing-letters.d64`.

On a C64: `LOAD"*",8` and `RUN`. Space leaves the demo.

The LICENSE file in the root of the project applies.

## AI Disclosure

Written with Claude.
