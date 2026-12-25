# Demos

A port of Hudson Green's QBASIC "Still Alive" demo (the one BASIC demo), twenty hand written real time demos in 6502 machine code, and 190 more machine code demos built on a shared engine (see "More demos in machine code" below).

The twenty used to be BASIC programs. BASIC runs at a few hundred statements a second, so they were rebuilt in machine code: real time vector graphics on a hires bitmap (chaos game, Lissajous figures, curve stitching, fractal trees and ferns, a 3D starfield and galaxy, a clock), sprite physics and multiplexing (vector balls, ball collider, bobbing letters, snowfall), and text mode simulations (matrix rain, falling sand, Game of Life, metaballs, a rotozoomer, a screen melt, a SID visualiser). Four of the old BASIC demos were replaced by something new because newer demos had made them redundant: Kaleidoscope became Rotozoom, Dither Tunnel became Falling Sand, Mandel Blocks became Life Bloom and Fire Sparks became a Christmas tree. All of them play music on the SID.

## Build

```
./build.sh                 # every demo into build/<name>/ as .prg and .d64
./build.sh matrix-rain     # just one
```

Needs `xa` and `c1541` (from VICE); `petcat` is only used for Still Alive. Each demo folder also has its own `build-and-run.sh`, which builds it and starts `x64sc`.

## PAL and NTSC

The demos are timed for a PAL machine (312 lines of 63 cycles). The ones with raster bars in the border (the picture demos with a bar kernel, like tube-ride, outrun and star-drive) use a cycle exact stable raster. On an NTSC machine (263 lines of 65 cycles) they run, but the bars and the picture edges are skewed, because the kernel is written for 63 cycle lines. If your C64 Ultimate is set to NTSC, switch its video mode to PAL for the best picture.

## The twenty real time demos

Hand written in machine code (the effects are in [`../engine/asm/d_*.s`](../engine/asm), the tables are made by [`../engine/py/demoold.py`](../engine/py/demoold.py)).

| Demo | What it is |
|------|------------|
| [string-art](string-art/README.md) | curve stitching with mirrored lines and cycling colours |
| [vector-balls](vector-balls/README.md) | eight shaded sprite balls forming rotating 3D shapes |
| [matrix-rain](matrix-rain/README.md) | falling code with fading tails, and a message in the rain |
| [warp-speed](warp-speed/README.md) | a 3D starfield with perspective |
| [bobbing-letters](bobbing-letters/README.md) | big sprite letters on sine waves that fly in and out |
| [rotozoom](rotozoom/README.md) | a real time rotating and zooming texture (was Kaleidoscope) |
| [falling-sand](falling-sand/README.md) | a sand simulation over pegs and funnels (was Dither Tunnel) |
| [lissajous-scope](lissajous-scope/README.md) | an oscilloscope drawing ten kinds of Lissajous figures |
| [ball-collider](ball-collider/README.md) | sprite balls with physics, turning gravity and collisions |
| [snowfall](snowfall/README.md) | sixteen multiplexed flakes in a pine forest, with Jingle Bells |
| [generative-garden](generative-garden/README.md) | fractal trees growing in four seasons |
| [chip-jam](chip-jam/README.md) | a piano roll and level bars driven by the SID player |
| [lava-lamp](lava-lamp/README.md) | five real time metaballs |
| [block-clock](block-clock/README.md) | an analogue clock with a digital readout |
| [ifs-fern](ifs-fern/README.md) | Barnsley's fern and four more iterated function systems |
| [chaos-triangle](chaos-triangle/README.md) | the chaos game, nine ways |
| [life-bloom](life-bloom/README.md) | Conway's Game of Life with glowing trails (was Mandel Blocks) |
| [screen-melt](screen-melt/README.md) | four pictures melt into each other like a famous wipe |
| [xmas-tree](xmas-tree/README.md) | a blinking Christmas tree with snow and a carol (was Fire Sparks) |
| [spiral-galaxy](spiral-galaxy/README.md) | a turning two-arm galaxy in 3D |

## Still Alive

[still-alive](still-alive/README.md) is a C64 port of Hudson Green's QBASIC demo. The repository does not contain the song, so you build it from your own copy of the QBASIC source: save it as `still-alive/STILLALIVE.BAS` and run `./build.sh still-alive`. The result is `build/still-alive/still-alive.d64`.

Some demos change memory layout (the character set sits at `$3000`, with BASIC's top of memory lowered to match), so run each one from a fresh `RUN` rather than `CONT`.

## More demos in machine code

190 more demos written in 6502 machine code and built with `xa`. They share the engine in [`../engine/asm`](../engine/asm) (a stable raster kernel, a SID music player, scrollers and big titles); each folder holds the demo source `<name>.s`, a song, the generated pictures or tables, a `README.md` and a `build-and-run.sh`. The folder name is the demo name. Most of them play a different song, and Space leaves the demo. `./build.sh` builds all of them (it needs `xa`).

### Pictures (80)

Procedurally drawn multicolour bitmap pictures (generated in Python from a seed, stored as 'art.bin') under a big scrolling title, with a stable raster and SID music.

| Demo | What it is |
|---|---|
| [Alpine Glow](alpine-glow/README.md) | A mountain landscape, drawn by the program itself, with raster bars in the border. |
| [Blobby Blobs](blobby-blobs/README.md) | Soft merging metaballs, drawn by the program itself. |
| [Bulb Of Doom](bulb-of-doom/README.md) | A zoom into the Mandelbrot set, drawn by the program itself, with raster bars behind it. |
| [Burning Ship](burning-ship/README.md) | A burning-ship fractal, drawn by the program itself. |
| [Butterfly Wings](butterfly-wings/README.md) | The orbit of a strange attractor, drawn by the program itself, with raster bars in the border. |
| [Cell Division](cell-division/README.md) | Soft merging metaballs, drawn by the program itself, with raster bars behind it. |
| [Cell Walls](cell-walls/README.md) | A Voronoi cell diagram, drawn by the program itself. |
| [Chaos Bloom](chaos-bloom/README.md) | The orbit of a strange attractor, drawn by the program itself, swaying sideways line by line on a stable raster. |
| [Chrome Spheres](chrome-spheres/README.md) | Ray traced spheres on a checkered floor, drawn by the program itself. |
| [Chrome Sunrise](chrome-sunrise/README.md) | A synthwave sunset over a neon grid, drawn by the program itself, with raster bars behind it. |
| [Cirrus](cirrus/README.md) | Fractal clouds, drawn by the program itself, with raster bars behind it. |
| [Cloud Nine](cloud-nine/README.md) | Fractal clouds, drawn by the program itself. |
| [Cracked Earth](cracked-earth/README.md) | A Voronoi cell diagram, drawn by the program itself, with raster bars in the border. |
| [Crystal Snowflake](crystal-snowflake/README.md) | A Julia set, drawn by the program itself, swaying sideways line by line on a stable raster. |
| [Deep Descent](deep-descent/README.md) | A textured tunnel in perspective, drawn by the program itself, swaying sideways line by line on a stable raster. |
| [Dragon Dust](dragon-dust/README.md) | A Julia set, drawn by the program itself, with raster bars in the border. |
| [Earth Day](earth-day/README.md) | A shaded globe, drawn by the program itself, swaying sideways line by line on a stable raster. |
| [Echo Chamber](echo-chamber/README.md) | Interfering rings from a few point sources, drawn by the program itself, with raster bars behind it. |
| [Endless Pipe](endless-pipe/README.md) | A textured tunnel in perspective, drawn by the program itself, with raster bars behind it. |
| [Fjord](fjord/README.md) | A mountain landscape, drawn by the program itself, with raster bars behind it. |
| [Flower Clock](flower-clock/README.md) | Rose curves layered over each other, drawn by the program itself, with raster bars behind it. |
| [Fractal Fever](fractal-fever/README.md) | A zoom into the Mandelbrot set, drawn by the program itself. |
| [Gas Giant](gas-giant/README.md) | A shaded planet in space, drawn by the program itself, swaying sideways line by line on a stable raster. |
| [Ghost Fleet](ghost-fleet/README.md) | A burning-ship fractal, drawn by the program itself, with raster bars behind it. |
| [Giraffe Skin](giraffe-skin/README.md) | A Voronoi cell diagram, drawn by the program itself, with raster bars behind it. |
| [Glass Beads](glass-beads/README.md) | Ray traced spheres on a checkered floor, drawn by the program itself, with raster bars in the border. |
| [Gravity Lace](gravity-lace/README.md) | Newton's method basins for a cubic, drawn by the program itself, with raster bars behind it. |
| [Harbour Lights](harbour-lights/README.md) | A burning-ship fractal, drawn by the program itself, swaying sideways line by line on a stable raster. |
| [Hyperspace](hyperspace/README.md) | Stars stretched into streaks by a jump to light speed, drawn by the program itself. |
| [Infinite Coast](infinite-coast/README.md) | A zoom into the Mandelbrot set, drawn by the program itself, swaying sideways line by line on a stable raster. |
| [Julia Jam](julia-jam/README.md) | A Julia set, drawn by the program itself. |
| [Jump Gate](jump-gate/README.md) | Stars stretched into streaks by a jump to light speed, drawn by the program itself, with raster bars behind it. |
| [Knot Garden](knot-garden/README.md) | Truchet tiles, drawn by the program itself, with raster bars in the border. |
| [Lava Drops](lava-drops/README.md) | Soft merging metaballs, drawn by the program itself, swaying sideways line by line on a stable raster. |
| [Lava Planet](lava-planet/README.md) | A smooth sine plasma, drawn by the program itself, with raster bars behind it. |
| [Light Speed](light-speed/README.md) | Stars stretched into streaks by a jump to light speed, drawn by the program itself, swaying sideways line by line on a stable raster. |
| [Liquid Light](liquid-light/README.md) | A smooth sine plasma, drawn by the program itself, with raster bars in the border. |
| [Lonely Planet](lonely-planet/README.md) | A shaded planet in space, drawn by the program itself. |
| [Mercury Rain](mercury-rain/README.md) | Soft merging metaballs, drawn by the program itself, with raster bars in the border. |
| [Meridian](meridian/README.md) | A shaded globe, drawn by the program itself, with raster bars behind it. |
| [Mirror Room](mirror-room/README.md) | Ray traced spheres on a checkered floor, drawn by the program itself, swaying sideways line by line on a stable raster. |
| [Moire Maze](moire-maze/README.md) | Interfering rings from a few point sources, drawn by the program itself, swaying sideways line by line on a stable raster. |
| [Mountain Pass](mountain-pass/README.md) | A mountain landscape, drawn by the program itself, swaying sideways line by line on a stable raster. |
| [Neon Horizon](neon-horizon/README.md) | A synthwave sunset over a neon grid, drawn by the program itself. |
| [Neon Soup](neon-soup/README.md) | A smooth sine plasma, drawn by the program itself, swaying sideways line by line on a stable raster. |
| [Newton Basin](newton-basin/README.md) | Newton's method basins for a cubic, drawn by the program itself. |
| [Ocean Floor](ocean-floor/README.md) | Rolling waves, drawn by the program itself, swaying sideways line by line on a stable raster. |
| [Orbit Knots](orbit-knots/README.md) | The orbit of a strange attractor, drawn by the program itself, with raster bars behind it. |
| [Outrun](outrun/README.md) | A synthwave sunset over a neon grid, drawn by the program itself, with raster bars in the border. |
| [Peak District](peak-district/README.md) | A mountain landscape, drawn by the program itself. |
| [Petal Storm](petal-storm/README.md) | Rose curves layered over each other, drawn by the program itself, swaying sideways line by line on a stable raster. |
| [Pipe Dream](pipe-dream/README.md) | Truchet tiles, drawn by the program itself, with raster bars behind it. |
| [Plasma Garden](plasma-garden/README.md) | A smooth sine plasma, drawn by the program itself. |
| [Pocket Cosmos](pocket-cosmos/README.md) | A Julia set, drawn by the program itself, with raster bars behind it. |
| [Pond Life](pond-life/README.md) | Interfering rings from a few point sources, drawn by the program itself, with raster bars in the border. |
| [Quarter Circles](quarter-circles/README.md) | Truchet tiles, drawn by the program itself, swaying sideways line by line on a stable raster. |
| [Ray Of Light](ray-of-light/README.md) | Ray traced spheres on a checkered floor, drawn by the program itself, with raster bars behind it. |
| [Red Moon](red-moon/README.md) | A shaded planet in space, drawn by the program itself, with raster bars behind it. |
| [Ringed World](ringed-world/README.md) | A shaded planet in space, drawn by the program itself, with raster bars in the border. |
| [Ripple Rings](ripple-rings/README.md) | Interfering rings from a few point sources, drawn by the program itself. |
| [Root Of Evil](root-of-evil/README.md) | Newton's method basins for a cubic, drawn by the program itself, swaying sideways line by line on a stable raster. |
| [Rose Garden](rose-garden/README.md) | Rose curves layered over each other, drawn by the program itself. |
| [Seahorse Valley](seahorse-valley/README.md) | A zoom into the Mandelbrot set, drawn by the program itself, with raster bars in the border. |
| [Sky Whale](sky-whale/README.md) | Fractal clouds, drawn by the program itself, with raster bars in the border. |
| [Spinning Globe](spinning-globe/README.md) | A shaded globe, drawn by the program itself. |
| [Spirograph](spirograph/README.md) | Rose curves layered over each other, drawn by the program itself, with raster bars in the border. |
| [Stained Glass](stained-glass/README.md) | A Voronoi cell diagram, drawn by the program itself, swaying sideways line by line on a stable raster. |
| [Star Drive](star-drive/README.md) | Stars stretched into streaks by a jump to light speed, drawn by the program itself, with raster bars in the border. |
| [Storm Front](storm-front/README.md) | Fractal clouds, drawn by the program itself, swaying sideways line by line on a stable raster. |
| [Strange Loops](strange-loops/README.md) | The orbit of a strange attractor, drawn by the program itself. |
| [Sunset Drive](sunset-drive/README.md) | A synthwave sunset over a neon grid, drawn by the program itself, swaying sideways line by line on a stable raster. |
| [Surf Check](surf-check/README.md) | Rolling waves, drawn by the program itself, with raster bars behind it. |
| [Three Roots](three-roots/README.md) | Newton's method basins for a cubic, drawn by the program itself, with raster bars in the border. |
| [Tide Table](tide-table/README.md) | Rolling waves, drawn by the program itself, with raster bars in the border. |
| [Tile Maze](tile-maze/README.md) | Truchet tiles, drawn by the program itself. |
| [Tube Ride](tube-ride/README.md) | A textured tunnel in perspective, drawn by the program itself, with raster bars in the border. |
| [Wave Rider](wave-rider/README.md) | Rolling waves, drawn by the program itself. |
| [Wireframe World](wireframe-world/README.md) | A shaded globe, drawn by the program itself, with raster bars in the border. |
| [Wormhole](wormhole/README.md) | A textured tunnel in perspective, drawn by the program itself. |
| [Wreck Of Pixels](wreck-of-pixels/README.md) | A burning-ship fractal, drawn by the program itself, with raster bars in the border. |

### Raster bars (30)

Bars drawn on a stable double-interrupt raster, cycle exact on every line including the bad lines, with a big 2x2 title, a scroller and SID music.

| Demo | What it is |
|---|---|
| [Amber Alert](amber-alert/README.md) | Raster bars in the border and the background on a stable raster behind a big title. |
| [Aurora](aurora/README.md) | Raster bars in the background on a stable raster behind a big title. |
| [Bar Fight](bar-fight/README.md) | Raster bars in the border and the background on a stable raster behind a big title. |
| [Blood Moon Bars](blood-moon-bars/README.md) | Raster bars in the background on a stable raster behind a big title. |
| [Candy Stripes](candy-stripes/README.md) | Raster bars in the background on a stable raster behind a big title. |
| [Cherry Bomb](cherry-bomb/README.md) | Raster bars in the background on a stable raster behind a big title. |
| [Colour Cycle](colour-cycle/README.md) | Raster bars in the background on a stable raster behind a big title. |
| [Copper Dreams](copper-dreams/README.md) | Raster bars in the background on a stable raster behind a big title. |
| [Deep Sea Bars](deep-sea-bars/README.md) | Raster bars in the border and the background on a stable raster behind a big title. |
| [Forest Floor](forest-floor/README.md) | Raster bars in the border and the background on a stable raster behind a big title. |
| [Gold Rush](gold-rush/README.md) | Raster bars in the background on a stable raster behind a big title. |
| [Grape Escape](grape-escape/README.md) | Raster bars in the border and the background on a stable raster behind a big title. |
| [Heat Wave](heat-wave/README.md) | Raster bars in the border and the background on a stable raster behind a big title. |
| [Hot Metal](hot-metal/README.md) | Raster bars in the background on a stable raster behind a big title. |
| [Ice Bars](ice-bars/README.md) | Raster bars in the background on a stable raster behind a big title. |
| [Lava Flow](lava-flow/README.md) | Raster bars in the background on a stable raster behind a big title. |
| [Light Bender](light-bender/README.md) | Raster bars in the background on a stable raster behind a big title. |
| [Mint Condition](mint-condition/README.md) | Raster bars in the background on a stable raster behind a big title. |
| [Neon Rope](neon-rope/README.md) | Raster bars in the border and the background on a stable raster behind a big title. |
| [Night Shift](night-shift/README.md) | Raster bars in the background on a stable raster behind a big title. |
| [Pastel Pulse](pastel-pulse/README.md) | Raster bars in the border and the background on a stable raster behind a big title. |
| [Rainbow Bridge](rainbow-bridge/README.md) | Raster bars in the background on a stable raster behind a big title. |
| [Raster Rain](raster-rain/README.md) | Raster bars in the background on a stable raster behind a big title. |
| [Rubber Bands](rubber-bands/README.md) | Raster bars in the background on a stable raster behind a big title. |
| [Silk Road](silk-road/README.md) | Raster bars in the border and the background on a stable raster behind a big title. |
| [Silver Lining](silver-lining/README.md) | Raster bars in the background on a stable raster behind a big title. |
| [Steel Ribbons](steel-ribbons/README.md) | Raster bars in the background on a stable raster behind a big title. |
| [Sunset Bars](sunset-bars/README.md) | Raster bars in the background on a stable raster behind a big title. |
| [Toxic Waste](toxic-waste/README.md) | Raster bars in the border and the background on a stable raster behind a big title. |
| [Violet Haze](violet-haze/README.md) | Raster bars in the background on a stable raster behind a big title. |

### Fire (25)

A real-time fire simulation on a 40 by 26 heat grid in character mode, with different palettes, wind and heat sources.

| Demo | What it is |
|---|---|
| [Acid](acid/README.md) | The title burns on a 40 by 26 heat grid. |
| [Amber Glow](amber-glow/README.md) | Flames on a 40 by 26 heat grid. |
| [Blaze](blaze/README.md) | The title burns on a 40 by 26 heat grid with a sideways wind. |
| [Blood Furnace](blood-furnace/README.md) | Flames on a 40 by 26 heat grid. |
| [Burn](burn/README.md) | The title burns on a 40 by 26 heat grid. |
| [Candle Wind](candle-wind/README.md) | Flames on a 40 by 26 heat grid with a sideways wind. |
| [Cyan Core](cyan-core/README.md) | Flames on a 40 by 26 heat grid. |
| [Embers](embers/README.md) | Flames on a 40 by 26 heat grid. |
| [Forest Fire](forest-fire/README.md) | Flames on a 40 by 26 heat grid with a sideways wind. |
| [Frozen](frozen/README.md) | The title burns on a 40 by 26 heat grid. |
| [Hot Stuff](hot-stuff/README.md) | The title burns on a 40 by 26 heat grid with a sideways wind. |
| [Ice Fire](ice-fire/README.md) | Flames on a 40 by 26 heat grid. |
| [Inferno](inferno/README.md) | The title burns on a 40 by 26 heat grid. |
| [Lava Lamp Fire](lava-lamp-fire/README.md) | Flames on a 40 by 26 heat grid. |
| [Mint Flames](mint-flames/README.md) | Flames on a 40 by 26 heat grid with a sideways wind. |
| [Night Fire](night-fire/README.md) | Flames on a 40 by 26 heat grid. |
| [Purple Rain Fire](purple-rain-fire/README.md) | Flames on a 40 by 26 heat grid with a sideways wind. |
| [Rose Fire](rose-fire/README.md) | Flames on a 40 by 26 heat grid. |
| [Rose Of Fire](rose-of-fire/README.md) | The title burns on a 40 by 26 heat grid. |
| [Sea Of Flame](sea-of-flame/README.md) | Flames on a 40 by 26 heat grid with a sideways wind. |
| [Steel Mill](steel-mill/README.md) | Flames on a 40 by 26 heat grid. |
| [Torchlight](torchlight/README.md) | Flames on a 40 by 26 heat grid. |
| [Toxic Flames](toxic-flames/README.md) | Flames on a 40 by 26 heat grid. |
| [Violet Blaze](violet-blaze/README.md) | Flames on a 40 by 26 heat grid. |
| [Wall Of Fire](wall-of-fire/README.md) | Flames on a 40 by 26 heat grid. |

### Table-driven effects (55)

Eleven classic effects (flower, lens, floor, plasma, waves, sphere, swirl, tunnel, rays and more), each precomputed into lookup tables and played back in multicolour character mode, in five colour and motion variants each.

| Demo | What it is |
|---|---|
| [Bloom](bloom/README.md) | A turning flower shape, variation 3. |
| [Bubble Lens](bubble-lens/README.md) | A lens warping a pattern, variation 4. |
| [Checker Run](checker-run/README.md) | A perspective checkerboard floor, variation 2. |
| [Chroma Flow](chroma-flow/README.md) | A slowly flowing plasma, variation 4. |
| [Cross Waves](cross-waves/README.md) | Crossing wave interference, variation 3. |
| [Crystal Ball](crystal-ball/README.md) | A rotating textured sphere, variation 4. |
| [Cyclone](cyclone/README.md) | A spiral that never stops, variation 3. |
| [Daisy Chain](daisy-chain/README.md) | A turning flower shape, variation 2. |
| [Dance Floor](dance-floor/README.md) | A perspective checkerboard floor, variation 3. |
| [Disco Floor](disco-floor/README.md) | A perspective checkerboard floor. |
| [Down The Hole](down-the-hole/README.md) | An endless tunnel built from the ramp font, variation 3. |
| [Drain Pipe](drain-pipe/README.md) | A spiral that never stops, variation 5. |
| [Fan Dance](fan-dance/README.md) | Rays turning around the centre, variation 5. |
| [Fisheye](fisheye/README.md) | A lens warping a pattern, variation 2. |
| [Flower Power](flower-power/README.md) | A turning flower shape, variation 4. |
| [Galaxy Arm](galaxy-arm/README.md) | A spiral that never stops, variation 4. |
| [Glass Orb](glass-orb/README.md) | A rotating textured sphere. |
| [Heat Haze](heat-haze/README.md) | Crossing wave interference, variation 5. |
| [Horizon Line](horizon-line/README.md) | A perspective checkerboard floor, variation 5. |
| [Kaleido Text](kaleido-text/README.md) | A kaleidoscope pattern. |
| [Lens Flare](lens-flare/README.md) | A lens warping a pattern, variation 3. |
| [Light Rays](light-rays/README.md) | Rays turning around the centre, variation 2. |
| [Liquid Sun](liquid-sun/README.md) | A slowly flowing plasma, variation 5. |
| [Magnifier](magnifier/README.md) | A lens warping a pattern. |
| [Mandala](mandala/README.md) | A kaleidoscope pattern, variation 5. |
| [Marble](marble/README.md) | A rotating textured sphere, variation 5. |
| [Mirror Mirror](mirror-mirror/README.md) | A kaleidoscope pattern, variation 2. |
| [Petal Spin](petal-spin/README.md) | A turning flower shape. |
| [Planet Text](planet-text/README.md) | A rotating textured sphere, variation 3. |
| [Plasma Soup](plasma-soup/README.md) | A slowly flowing plasma. |
| [Pond Skater](pond-skater/README.md) | Rings spreading from a point, variation 3. |
| [Prism](prism/README.md) | A kaleidoscope pattern, variation 4. |
| [Raindrop](raindrop/README.md) | Rings spreading from a point, variation 2. |
| [Ring Road](ring-road/README.md) | An endless tunnel built from the ramp font, variation 2. |
| [Ripple Effect](ripple-effect/README.md) | Rings spreading from a point. |
| [Rolling Ball](rolling-ball/README.md) | A rotating textured sphere, variation 2. |
| [Searchlight](searchlight/README.md) | Rays turning around the centre, variation 3. |
| [Shimmer](shimmer/README.md) | Crossing wave interference, variation 4. |
| [Sine Sea](sine-sea/README.md) | Crossing wave interference. |
| [Slow Burn](slow-burn/README.md) | A slowly flowing plasma, variation 3. |
| [Snow Crystal](snow-crystal/README.md) | A kaleidoscope pattern, variation 3. |
| [Sonar](sonar/README.md) | Rings spreading from a point, variation 4. |
| [Sound Waves](sound-waves/README.md) | Rings spreading from a point, variation 5. |
| [Spiral Pipe](spiral-pipe/README.md) | An endless tunnel built from the ramp font, variation 4. |
| [Star Cut](star-cut/README.md) | Rays turning around the centre, variation 4. |
| [Sunburst](sunburst/README.md) | Rays turning around the centre. |
| [Sunflower](sunflower/README.md) | A turning flower shape, variation 5. |
| [Text Plasma](text-plasma/README.md) | A slowly flowing plasma, variation 2. |
| [Text Tunnel](text-tunnel/README.md) | An endless tunnel built from the ramp font. |
| [Tile Racer](tile-racer/README.md) | A perspective checkerboard floor, variation 4. |
| [Tube Station](tube-station/README.md) | An endless tunnel built from the ramp font, variation 5. |
| [Twister](twister/README.md) | A spiral that never stops, variation 2. |
| [Water Drop](water-drop/README.md) | A lens warping a pattern, variation 5. |
| [Wave Field](wave-field/README.md) | Crossing wave interference, variation 2. |
| [Whirlpool](whirlpool/README.md) | A spiral that never stops. |
