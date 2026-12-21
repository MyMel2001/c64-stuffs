# Block Clock

An analogue clock on an 80x50 grid of half-block characters, with a digital readout. It asks for the time first (HHMMSS, or RETURN to start from 00:00:00). The second hand is a dot on the ring.

- Technique: half-block graphics, TI$, character ROM copy.

Build and run: `./build-and-run.sh` (needs VICE), or `../build.sh block-clock` and mount `../build/block-clock/block-clock.d64`.

On a C64: `LOAD"*",8` and `RUN`.
