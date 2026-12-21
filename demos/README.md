# Demos

Twenty original demos for the C64, each written in BASIC V2 with no machine code, and a port of Hudson Green's QBASIC "Still Alive" demo.

BASIC runs at a few hundred statements a second, so these demos lean on the hardware to do the work: sprites, colour registers, the Kernal's scroll, a redefined character set, the SID chip. The palette-cycling ones (Dither Tunnel, Lava Lamp, Kaleidoscope, Spiral Galaxy, Warp Speed) draw once and then move the whole screen with two or three POKEs per frame.

## Build

```
./build.sh                 # every demo into build/<name>/ as .prg and .d64
./build.sh matrix-rain     # just one
```

Needs `petcat` and `c1541` from VICE. Each demo folder also has its own `build-and-run.sh`, which builds it and starts `x64sc`.

## The demos

| Demo | What it is |
|------|------------|
| [string-art](string-art/README.md) | curve stitching with mirrored dots |
| [vector-balls](vector-balls/README.md) | eight sprites around a Lissajous knot |
| [matrix-rain](matrix-rain/README.md) | falling glyphs with fading tails |
| [warp-speed](warp-speed/README.md) | stars streaming outwards |
| [bobbing-letters](bobbing-letters/README.md) | ROM letters as bobbing sprites |
| [fire-sparks](fire-sparks/README.md) | embers carried up by the Kernal scroll |
| [dither-tunnel](dither-tunnel/README.md) | a tunnel moved by palette cycling |
| [lissajous-scope](lissajous-scope/README.md) | an oscilloscope in half-block graphics |
| [ball-collider](ball-collider/README.md) | sprites and the collision register |
| [snowfall](snowfall/README.md) | sprite snow in a night scene |
| [generative-garden](generative-garden/README.md) | random flowers growing |
| [chip-jam](chip-jam/README.md) | a self-playing SID band |
| [lava-lamp](lava-lamp/README.md) | plasma by palette cycling |
| [block-clock](block-clock/README.md) | an analogue clock in half-block graphics |
| [ifs-fern](ifs-fern/README.md) | Barnsley's fern |
| [chaos-triangle](chaos-triangle/README.md) | a Sierpinski triangle from random jumps |
| [mandel-blocks](mandel-blocks/README.md) | the Mandelbrot set in colour blocks |
| [screen-melt](screen-melt/README.md) | the picture melts down the screen |
| [kaleidoscope](kaleidoscope/README.md) | mirrored patterns by palette cycling |
| [spiral-galaxy](spiral-galaxy/README.md) | a turning two-arm galaxy |

A few demos take a while to draw before they move (the Mandelbrot takes about three minutes, the fern a couple); each README says so.

## Still Alive

[still-alive](still-alive/README.md) is a C64 port of Hudson Green's QBASIC demo. The repository does not contain the song, so you build it from your own copy of the QBASIC source: save it as `still-alive/STILLALIVE.BAS` and run `./build.sh still-alive`. The result is `build/still-alive/still-alive.d64`.

Some demos change memory layout (the character set sits at `$3000`, with BASIC's top of memory lowered to match), so run each one from a fresh `RUN` rather than `CONT`.
