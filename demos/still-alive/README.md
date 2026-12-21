# Still Alive (C64 port)

A port of Hudson Green's QBASIC "Still Alive" demo (hudsongreen.com) to the C64: the credits ticker, the ten logos, the form header and the song, with the music on the SID chip. The exit screen carries the note "C64 PORT BY CLAUDE+MEL".

## The song is not in this repository

The song's words, tune and credit list belong to their authors, so none of them is stored here. This folder holds a converter that reads your own copy of the QBASIC source and builds the C64 program from it.

1. Save the QBASIC listing in this folder as `STILLALIVE.BAS`.
2. Run, from the `demos` folder:

```
./build.sh still-alive
```

(plain `./build.sh` builds it too, along with the twenty demos, whenever `STILLALIVE.BAS` is there). That needs Python 3 and VICE (`petcat`, `c1541`). It writes `demos/build/still-alive/still-alive.prg` and `still-alive.d64`. Start it with `x64sc -autostart build/still-alive/still-alive.d64` (from `demos`), or on a C64 `LOAD"*",8` and `RUN`. Press SPACE when it says so to start.

`template.bas` is only the skeleton the converter fills in; it does not run on its own. `python3 convert.py STILLALIVE.BAS -o out.prg --bas out.bas` does the conversion alone and can also keep the BASIC part as text.

## How it works

- `convert.py` reads the `PLAY` strings, the `TEXT$` calls, the logo SUBs and the `CRARRAY` credits.
- The BASIC program (`template.bas`) draws the text, logos and credits, and holds the song as a list of timed events in `DATA` statements.
- The music is played by a small machine-code driver (`engine.asm`, assembled by `asm6502.py`) that runs from the 60 Hz interrupt, so it stays in time however busy BASIC is. BASIC reads the same event list, so the words show up on their notes.
- The sound: a plucky pulse-wave lead with a filter sweep on every note, a pulse bass, a saw arpeggio and a noise snare. The converter works out a chord for each stretch of melody and plays them as a bass line and arpeggio.

## The screen

The C64's 40 columns do not fit the original's layout, so it is rearranged: two header lines at the top, the logo underneath, a reverse-video line that shows one credit name at a time, and eight lines of lyrics. The last page (the PS lines) uses the whole screen. The tempo is set so the whole song lasts about as long as the recording (around 2:56). BASIC has to keep up with the screen, so the words come first: a credit name is drawn only when there is time before the next lyric, and on a busy stretch the ticker skips some names instead of making the words late.

## Notes

- RUN/STOP breaks the program and leaves the SID playing. Type `SYS` followed by the address shown on the "Press SPACE" screen to silence it, or press RUN/STOP+RESTORE.
- The PAL and NTSC speeds are both handled (the program reads the machine type when it starts).
- Tested in VICE 3.10, start to finish, built from the original QBASIC source (which is not in the repository) and from a stand-in song in the same format.
