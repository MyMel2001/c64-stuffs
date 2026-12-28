# c64-airmouse

> "It's my way or the highway - and the highway ain't got $#!7"
>
> — The Angry Video Game Nerd, *Big Rigs: Over the Road Racing*

Make your C64 into a not-so-air-mouse: use a Commodore 64 as the keyboard and mouse of a modern computer, over your network.

```
C64 (airmouse.prg) --network--> c64remote.py --> keyboard and mouse of this computer
```

## Start

On the computer you want to control (Linux with X11, Windows or macOS):

```bash
pip install pynput
```

**With a C64 Ultimate or Ultimate 64:** in its menu, set *Command Interface* to *Enabled* and switch on the web remote control (HTTP) service. Then run this with the C64's address. It restarts the C64 into AIRMOUSE, already connected.

```bash
python3 c64remote.py --push 192.168.1.64
```

If the Ultimate has a network password, add `--push-password`.

**Or by hand:** start `python3 c64remote.py`, copy `airmouse.prg` to the C64, run it, and type the address, port and PIN that the computer shows. Without the Ultimate's Command Interface it uses a SwiftLink at `$DE00` (38400 baud) with a Hayes modem, which can also be the Ultimate's own modem emulation.

If a firewall is on, allow TCP port 6400 from your network. `--dry-run` prints what would be pressed instead of pressing it.

### Text consoles and Wayland (Linux)

Normally the keys go through the X11 desktop, so they don't reach a text console (Ctrl+Alt+F3) or a Wayland desktop. With uinput the computer sees a real keyboard and mouse instead. Set it up once, then start `c64remote.py` again:

```bash
sudo sh setup-uinput.sh
```

After that it is used automatically. To get to a console from the C64: `←` C, `←` A, `←` 3 is Ctrl+Alt+F3; then `←` C, `←` A lets go of Ctrl and Alt.

- Start `c64remote.py` on the desktop first; it keeps working when you switch to a console, as long as you stay logged in on the desktop.
- Your desktop's pointer speed and acceleration now apply, so the mouse can feel different. `--input desktop` goes back to the old way.
- The setup lets every program of the user logged in at the computer press keys, as X11 always does. `sudo sh setup-uinput.sh remove` undoes it.
- Consoles use a US layout, or the layout of the X11 desktop it was started on.

## Keys

`airmouse.prg` sends every key press and every release, so you can hold and combine keys as on a PC keyboard.

| C64 | Computer |
| --- | --- |
| CTRL | Ctrl |
| C= | Meta (Windows / Command); tap it alone for the start menu |
| CTRL + C= | Alt |
| SHIFT | Shift |
| SHIFT LOCK | Shift, held until you unlock it |
| RUN/STOP | Escape |
| CLR (shift + HOME) | End |
| INST (shift + DEL) | Insert |
| £ | `\` |

- **Alt:** press CTRL and C= in any order. After that you can let go of one of them and Alt stays down. For many letters you have to: the C64's keyboard can't tell A from S, D from F, G from H, J from K and so on while both are held, so AIRMOUSE waits until one is released.
- **SHIFT LOCK** is wired to the same contact as the left SHIFT, so it works as on the C64: everything is shifted, 1 types `!` and cursor down goes up. It is not Caps Lock.

`←` is the key at the top left. Hold it with the other key, or tap it first:

| Keys | Does |
| --- | --- |
| `←` `←` | switch between mouse and keyboard mode |
| `←` Q | disconnect |
| `←` C, A, S, G | lock Ctrl, Alt, Shift, Meta down; again lets go |
| `←` T, E | Tab, Escape |
| `←` 1 to 0, +, * | F1 to F10, F11, F12 |
| `←` cursor up / down | Page Up / Page Down |
| `←` DEL | delete to the right |
| `←` ( ) ! ' - ↑ | `{` `}` <code>&#124;</code> `` ` `` `_` `~` |

### Mouse mode

This is the mode it starts in.

| Key | Does |
| --- | --- |
| W A S D, Q E Z C, cursor keys | move; hold to go faster |
| SPACE, R, M | left, right, middle button, down for as long as you hold the key |
| F | double click |
| H | keep the left button down to drag; H again lets go |
| U, N | scroll up, down |
| 1 to 9 | speed |
| RETURN, RUN/STOP, F1 to F8 | as in keyboard mode |

Ctrl, Meta or Alt with a letter or digit goes to the computer as a shortcut, such as Ctrl+C.

## Other terminal programs

You can also dial `c64remote.py` from any PETSCII or ASCII terminal program (`ATDT 192.168.1.50:6400`). These send characters, not keys, so nothing can be held:

- CTRL and a letter is Ctrl, except C, M, Q, S and T: those are the same codes as RUN/STOP, RETURN, cursor down, HOME and DEL. Use `←` C and the letter.
- C= and a letter is Meta and the letter.
- C= alone sends nothing. To tap Meta by itself (start menu), press `←` SPACE, or C= and @.
- `←` C, A, S or G is for the next key only. Twice locks it, and a third time lets go.
- `←` ? shows the help.

## Good to know

- The PIN and everything you type cross the network unencrypted. Use this at home, and never forward the port to the internet.
- If the connection hangs, everything that was held is released after 2.5 seconds.
- Wayland blocks programs that control the keyboard and mouse through the desktop. Set up uinput (above), or log in to an X11 session.

## Build

`airmouse.prg` is included. To rebuild it you need [xa](https://www.floodgap.com/retrotech/xa/):

```bash
xa -XCA65 -o airmouse.prg airmouse.s
```

## Testing

The C64 program was run in this repository's own C64 emulator (`_web/c64.js`), with a keyboard that ghosts like the real one and imitations of the Ultimate's command interface and of a SwiftLink modem. The key presses were checked in an X11 terminal. The uinput mode was checked in the text consoles of a virtual machine, not on Wayland yet. It also runs on a real C64 Ultimate, started with `--push`. It has not been tried with a SwiftLink on real hardware, or with Windows or macOS as the computer yet.

The LICENSE file in the root of the project applies.

## AI Disclosure

Written with Claude.
