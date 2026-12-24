# Web pages

`games/build.sh`, `tools/build.sh` and `demos/build.sh` finish by running `build.py`, which writes a playable page for every disk in their `build` folder, and an index. To write only the pages again:

```bash
python3 web/build.py games
```

| File | What it is |
|---|---|
| `build.py` | writes the pages; works out each program's controller buttons from its source |
| `c64.js` | the emulator: 6510, VIC-II (PAL), SID and CIAs |
| `drive.js` | the disk drive: D64 files and DOS commands |
| `page.js` | screen, sound, keyboard, controllers and saved files |
| `style.css` | the look of the pages |

The ROMs are read from VICE's data folder. If they are not found the pages are skipped; set `C64_ROMS` to the folder that holds them.

## Keyboard

Letters, digits and symbols are what they say on your keyboard. The arrow keys are the cursor keys, or a joystick in port 2 for the games that read one, where Space is also fire.

| Your key | C64 key |
|---|---|
| Esc | RUN/STOP |
| Backspace, Insert | DEL, INST |
| Ctrl, Alt | CTRL, Commodore |
| Page Up | RESTORE |
| Home | CLR/HOME |
| `` ` ``, `^`, `\` | left arrow, up arrow, pound |

## Controllers

Back (Select, Share) switches between two ways of using a controller:

- **Playing:** each button is a C64 key or a joystick direction. The page lists them and lets you change them.
- **Typing:** the D-pad picks a key on the on-screen keyboard. A presses it, B is DEL, X is Space, Y is SHIFT and Start is RETURN. Programs that ask for typed answers start this way.

`build.py` finds the keys a program compares its input with: WASD, UDLR or cursor keys go on the D-pad and other letters on the buttons. When that is not good enough, add the program to `PADS` in `build.py`.

In the games that read a joystick, a second controller is the joystick in port 1.

## Limits

- PAL only. No tape, printer, cartridge or modem, so comix64's `telnet` does not connect.
- The drive answers at once instead of at 1541 speed, and does not run programs of its own.
- The SID is an approximation: filters and mixed waveforms do not sound exactly like the chip.
