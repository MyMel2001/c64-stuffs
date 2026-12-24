# Christmas Tree

A Christmas tree in multicolour bitmap mode, in the spirit of the first festive programs on the Commodore 64: strings of lights that blink in turn, twinkling stars, a bright star on top, presents, a crescent moon and eight sprites of falling snow, while We Wish You a Merry Christmas plays on the SID. It replaces the old Fire Sparks demo, a plain fire that the new fire demos had made redundant.

- Technique: a multicolour bitmap drawn by a script with per cell colour limits solved, blinking by rewriting colour RAM nibbles (the colour that the %11 pixels take), sprite snow with a sine sway, a text strip with a split raster, SID music (We Wish You a Merry Christmas, traditional) and a scroller.
Music: We Wish You a Merry Christmas (traditional), arranged for the three SID voices.

Build and run: `./build-and-run.sh` (needs VICE and the `xa` assembler), or `../build.sh xmas-tree` and mount `../build/xmas-tree/xmas-tree.d64`.

On a C64: `LOAD"*",8` and `RUN`. Space leaves the demo.

The LICENSE file in the root of the project applies.

## AI Disclosure

Written with Claude.
