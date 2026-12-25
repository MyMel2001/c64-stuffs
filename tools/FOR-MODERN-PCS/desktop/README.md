# Telnet Desktop

A Linux desktop in a container that you control from a Commodore 64 Ultimate over telnet. You see it as PETSCII graphics, with the text on it drawn as real C64 characters, and you use the mouse and keyboard from the C64's keys.

```
C64 (UltimateTerm) --telnet--> ncat --> c64desk.py --VNC--> X desktop
                               \_______ all in one container _______/
```

## Start

You need Docker or Podman on a Linux or macOS computer. Nothing else is installed on it.

```bash
./desktop.sh start
```

The first start builds the image (a few minutes) and writes `config.env` with a random password. It prints the port and the password.

On the C64, run UltimateTerm, choose MANUAL ENTRY, and enter your computer's IP address and port `6464`. Log in with the password; capitals and small letters count as the same.

Other commands: `stop`, `rebuild`, `logs`, `password`. Files in `/home/c64` are kept in the `c64-desktop-home` volume. After changing any file here, or `BROWSER`, use `rebuild`.

If `ufw` or another firewall is on, allow TCP port 6464 from your network.

## Keys

The status bar on the last line shows the mode. The **left arrow key** (`←`, above CTRL) swaps between the two.

### Mouse mode

| Key | Does |
| --- | --- |
| cursor keys, or W A S D | move the pointer one character |
| shift + W A S D | move it five characters |
| I J K L | move it two pixels |
| RETURN or space | click |
| 2 / R / M | double click / right click / middle click |
| H | hold the button down to drag; H again lets go |
| U / N | scroll up / down |
| Z or + / X or - | zoom in / out |
| HOME | pointer to the middle |
| T | text on or off (off shows only graphics) |
| O | programs menu |
| V / G / B | next window / maximise / close |
| F | draw everything again |
| ? | help |
| Q | hang up |

### Typing mode

Keys go to the program. The C64 has no key for some characters:

| C64 key | Sends | C64 key | Sends |
| --- | --- | --- | --- |
| F2 | Esc | £ | `\` |
| F4 | Tab | shift and + | `{` |
| F8 | (changes the zoom) | C= and - | `}` |
| C= and a letter | Ctrl and the letter | shift and - | <code>&#124;</code> |
| C= and 1 to 8 | F1 to F8 | C= and @ | `_` |
| CLR | End | ↑ | `^` |
| INST | Delete | π (shift and ↑) | `~` |
| RUN/STOP | Ctrl-C | shift and @ | `` ` `` |

UltimateTerm keeps F1, F3, F5, F6 and F7 for itself: F7 disconnects. Don't press F6, which switches its character set; if the screen is garbled, press F6 again and then F in mouse mode.

## Zoom and text

The number in the status bar is how many desktop pixels one character covers.

- **16px** (the start) shows the whole desktop. Good for finding things, but where two lines of small text fall in one row, only one is shown.
- **8px** shows a quarter of it. Use this for reading and working. The view follows the pointer, and what you type. If the part in view is empty, the status bar says so.
- **4px** shows small details.

The terminal's font is 8x8 pixels, like the C64's own, so `c64desk.py` recognises its characters exactly. All other text is read with OCR (Tesseract), which makes mistakes with small or odd text. `T` turns the text off if it is in the way. A few characters have no PETSCII form: `{ }` are drawn as `( )`, `~` as `-`, a backquote as `'`, and `\` as `£`.

Each character has one colour on black, so black backgrounds look best. The programs use a black theme for that reason.

## Settings

Edit `config.env`, then run `./desktop.sh start`.

| Setting | Default | |
| --- | --- | --- |
| `DESKTOP_PASSWORD` | random | 6 to 8 letters and digits, for telnet and VNC |
| `PORT` | 6464 | telnet port |
| `VNC_PORT` | 5964 | VNC, on this computer only |
| `GEOMETRY` | 624x384 | desktop size. This one fits the C64 exactly; larger ones need more zooming |
| `BYTES_PER_SEC` | 2500 | drawing speed. Lower it if the C64 lags behind your keys; raise it if you run the C64 in turbo mode |
| `IDLE_MINUTES` | 30 | hang up after this long without a key; 0 is never |
| `BROWSER` | netsurf-gtk | or `firefox-esr`, which is much heavier |

Set `ENGINE=docker` or `ENGINE=podman` in front of the command to choose one; otherwise Docker is used if you have access to it.

## Watch it on the computer

Point a VNC viewer at `127.0.0.1:5964`. You and the C64 share the same desktop, and so do several C64s.

## Security

Telnet and VNC are not encrypted, so anyone on the path can read the password and everything you do. **Keep port 6464 on your home network; do not forward it on your router.** Whoever logs in gets a shell in the container and can reach your network from it. The container runs as an ordinary user without root capabilities, and none of your files are visible in it.

## Testing

This was tested with a program that imitates the terminal (KERNAL screen output and key codes, following the UltimateTerm 2.7 source), using Podman. It has not been run on a real C64 Ultimate yet.

## Other terminals

The connection is plain PETSCII for a 40x25 screen, without telnet negotiation, so other C64 terminals in PETSCII mode should work too. PC telnet clients will not.
