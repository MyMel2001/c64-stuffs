# Engine

Shared 6502 code and Python generators behind the machine code demos in `demos/` and the 150 machine code games in `games/`. Everything is built with `xa` (`-XCA65`); the Python scripts only need the standard library.

## Demos

- `asm/core.s`, `defs.s`, `stable.s`, `bars.s`, `scroll.s`, `music.s`, `ftab.s`, `ramp.s`: a stable double-interrupt raster kernel, a SID music player with an instrument table, big 2x2 titles and a scroller.
- `asm/fx_art.s`, `fx_bars.s`, `fx_fire.s`, `fx_tab.s`: the four demo families (procedural pictures, raster bars, fire, table-driven effects).
- `asm/d_math.s`, `d_lib.s`, `d_spr.s`, `d_txt.s` and the effects `d_*.s`: the hand written real time demos (the twenty that used to be BASIC). `d_math.s` has the signed and unsigned multiplies and a better random number, `d_lib.s` a hires bitmap library (plot, line, text), `d_spr.s` the sprite demo backdrop and `d_txt.s` the double buffered ramp font text mode set up. `d_chaos`, `d_scope`, `d_qix`, `d_galaxy`, `d_warp`, `d_fern`, `d_garden` and `d_clock` draw on the bitmap, `d_vball`, `d_bounce`, `d_bobble` and `d_snow` (a sprite multiplexer) move sprites, and `d_matrix`, `d_roto`, `d_sand`, `d_life`, `d_lava`, `d_melt`, `d_chip` and `d_xmas` are text mode or bitmap effects.
- `py/demoold.py` writes those twenty demos (`python3 demoold.py [names]`); `py/carols.py` holds the Christmas carols (Jingle Bells, We Wish You a Merry Christmas) as note lists for the SID player. Unlike the other generators, `demoold.py` replaces the folders of the old BASIC demos.
- `py/demolist.py`, `demolist2.py`, `demofx.py`, `demofx2.py`, `artgen.py`, `tabgen.py`, `music.py`: write every demo folder (source, song, pictures or tables, README, `build-and-run.sh`).

## Games

- `asm/g_core.s`: the game shell. BASIC stub, boot, video bank 1 (screen `$4000`, characters `$4800`, sprites `$5000`), one raster interrupt for sprites, music and sound effects, joystick and keyboard, tile helpers (`plot`, `getc`, `print`), score and lives, the title and game over screens.
- `asm/ge_*.s`: the genre engines: `snake`, `blocks`, `breakout`, `invaders`, `maze`, `boulder`, `lights`, `sokoban`, `frog`, `pong`, `shooter`, `merge` and `racer`. Each supplies `g_init`, `g_newgame`, `g_newlevel`, `g_respawn` and `g_frame` to the shell.
- `py/gamegen.py`: the `Game` class that writes a game folder (source with the settings and data of the game, characters, sprites, music, README, `build-and-run.sh`), plus the palettes, tile and sprite tools.
- `py/gameart.py`: wall, item and creature tiles and sprites. `py/ge_*.py`: the Python half of each engine (levels, art, equates). `py/gl_*.py`: the specifications of the games, one dictionary per game.
- `py/gamelist.py`: `python3 gamelist.py` writes every game into `games/`; `--list` lists them, `--out DIR` writes somewhere else. `py/gbuild.py` builds them into disks for testing.

## Tools

- `py/toolgen.py`, `toolspecs.py` and `tools_*.py` generate the 125 BASIC tools added to `tools/`; `js/toolcheck.js` runs them in the headless emulator in `web/` with test input.

The generated folders are checked in; the generators are only needed to change them. New games and demos get new names, and the generators refuse to overwrite a program that is already in the repository.
