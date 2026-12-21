# Bobbing Letters

"RETRO 64" in eight double-size sprites. The glyphs are copied out of the character ROM and then bob up and down on sine waves while the border cycles.

- Technique: sprites built from character ROM.

Build and run: `./build-and-run.sh` (needs VICE), or `../build.sh bobbing-letters` and mount `../build/bobbing-letters/bobbing-letters.d64`.

On a C64: `LOAD"*",8` and `RUN`.
