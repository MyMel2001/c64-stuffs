# Telnet Desktop

A Linux desktop in a container that you control from a Commodore 64 Ultimate over telnet. You see it as PETSCII graphics, with the text on it drawn as real C64 characters, and you use the mouse and keyboard from the C64's keys. Its sound plays on the SID chip.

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

Other commands: `stop`, `rebuild`, `logs`, `password`. Files in `/home/c64` are kept in the `c64-desktop-home` volume. `start` rebuilds the image by itself when the settings or the files here have changed.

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
| , / . (the < and > keys) | scroll left / right |
| Z or + / X or - | zoom in / out |
| HOME | pointer to the middle |
| T | text on or off (off shows only graphics) |
| P | sound on or off |
| O | programs menu |
| V / G / B | next window / maximise / close |
| F | draw everything again |
| ? | help |
| Q | hang up |

### Typing mode

Keys go to the program. F2 and F4 also work in mouse mode. The C64 has no key for some characters:

| C64 key | Sends | C64 key | Sends |
| --- | --- | --- | --- |
| F2 | Esc | £ | `\` |
| F4, C= and +, or CTRL-I | Tab | shift and + | `{` |
| F8 | (changes the zoom) | C= and - | `}` |
| C= and a letter | Ctrl and the letter | shift and - | <code>&#124;</code> |
| C= and 1 to 8 | F1 to F8 | C= and @ | `_` |
| CLR | End | ↑ | `^` |
| INST | Delete | π (shift and ↑) | `~` |
| RUN/STOP | Ctrl-C | shift and @ | `` ` `` |
| shift and £ | Shift-Tab (back) | | |

UltimateTerm keeps F1, F3, F5, F6 and F7 for itself: F7 disconnects. Don't press F6, which switches its character set; if the screen is garbled, press F6 again and then F in mouse mode.

## Screen and zoom

Programs open at the size of one C64 screen, so you normally see one program at a time without any scaling. In mouse mode, `O` opens the programs menu, `V` goes to the next window, `G` makes a window as large as the whole desktop (and back), and `B` or a click on the `x` closes it.

The number in the status bar is how many desktop pixels one character covers:

- **8px** (the start): one to one. The view moves when the pointer or what you type leaves it.
- **16px**: the whole desktop, which is four screens, with the taskbar at the bottom. For finding things rather than reading: where two lines of text share a row, only one is shown.
- **4px**: a close look at small pictures.

If the part in view is empty, the status bar says so.

## How it stays readable

A C64 character is 8x8 pixels in one colour on black, so the desktop is made to fit that. Windows, bars and text sit on its grid, the theme uses only the C64's own colours, and bars are solid with black text.

Text is not shown as a picture. The desktop uses two bitmap fonts, 8x8 in the terminal and Terminus 8x16 elsewhere, whose letters `c64desk.py` recognises exactly and draws as C64 characters. Text in other fonts (Firefox, pictures) is read with OCR, which makes mistakes, and pictures become blocks. `T` turns the text off if it is in the way.

A few characters have no PETSCII form: `{ }` are drawn as `( )`, `~` as `-`, a backquote as `'`, and `\` as `£`.

## GNOME Web

Set `BROWSER=epiphany-browser` in `config.env` and run `./desktop.sh start`. It handles modern sites, and it is fitted to the C64:

- Web pages use the C64-like 8x8 font of the terminal in one size, on black, so their text is read exactly. Curly quotes, dashes and accented letters become the nearest plain character. Text in other alphabets, such as Cyrillic or Arabic, can't be shown.
- Headings are yellow, links and buttons cyan. Buttons that have only an icon show their name.
- The window is one C64 screen, and the toolbar has letters for icons: `<` `>` back and forward, `+` add a bookmark, `Bm` bookmarks, `Rd` reader mode, `=` menu, and the number of tabs.

In typing mode, `C=` and `L` goes to the address bar; type an address or something to search for. Scroll with `U` and `N` in mouse mode, and sideways with `,` and `.`, with the pointer on the page. `Rd` helps on pages with a cluttered layout. Pictures are still coarse blocks.

It needs roughly 250 to 400 MB of memory for a simple page. Its own sandbox can't work inside the container and is switched off, so avoid sites you don't trust. The look of pages is set in `config/epiphany/user-stylesheet.css` and `user-javascript.js`.

## YouTube

**YouTube** in the programs menu, `Tube` in the taskbar, or `youtube` in the terminal searches YouTube and plays videos without a web browser. A video needs about 250 MB of memory in total and little of the processor, so use this instead of YouTube in Firefox.

Type what to search for in typing mode, then:

| Key | In the list | While playing |
| --- | --- | --- |
| cursor up / down | choose a video | forward / back 1 minute |
| cursor left / right | | back / forward 5 seconds |
| RETURN | play | |
| space | play | pause |
| `A` | play only the sound | |
| `S` | search again | |
| `9` / `0` | | quieter / louder |
| `U` | update yt-dlp | |
| `Q` | quit | back to the list |

In mouse mode, a click on a video plays it, a click on the picture pauses, and `U` / `N` scroll the list. You can also give an address: `youtube https://youtu.be/...`.

Videos play in YouTube's smallest size, 144p, which is still more than the C64 can show. The C64 draws a picture whenever the last one is complete, about one a second at the normal `BYTES_PER_SEC`. The time is in the title bar.

YouTube changes often, and then older versions of [yt-dlp](https://github.com/yt-dlp/yt-dlp), which fetches the videos, stop working. If that happens, press `U` in the list or type `youtube --update`. The new version is kept in the desktop's home folder. YouTube sometimes refuses servers by asking for a sign-in; nothing here gets around that. `mpv` and an address plays videos of other sites in the same way. The settings are in `config/youtube/mpv.conf`.

## Claude Desktop

Type `claude-desktop &` in the terminal. The first start takes about half a minute. To log in, use GNOME Web as the browser: at the end it asks what to open the link with. Press F4 until `Open` turns white, then RETURN, or click it. Claude Desktop's own sandbox can't work inside the container and is switched off. It may ask for a new password for its key storage; that is one you make up.

## Sound

What programs in the desktop play is turned into SID music while you listen. To set it up:

1. On the C64 Ultimate, check in the network settings that **Ultimate DMA Service** is enabled. If a **Network Password** is set there, put it in `config.env` as `C64_PASSWORD`.
2. Put the C64's IP address in `config.env` as `C64_ADDRESS`. Podman needs this. With Docker you can try leaving it empty, which uses the address the C64 calls from.
3. Run `./desktop.sh start` and connect again.

To try it, type `mpv` and a file name or web address in the terminal. `P` in mouse mode switches the sound off and on. If something is wrong, the status bar says so once there is sound to play:

| Message | Means |
| --- | --- |
| `set C64_ADDRESS` | it is empty in `config.env`, and the address the C64 seems to call from is not the C64 |
| `no C64 at ...` | nothing answers at that address: it is wrong, or this computer can't reach the C64's network |
| `DMA service is off` | something answers there, but not on port 64: enable Ultimate DMA Service |
| `wrong C64_PASSWORD` | not the Ultimate's network password |
| `in use elsewhere` | another caller is already playing on this C64 |
| `lost the C64` | the connection broke; it tries again by itself |

**What to expect:** a SID imitation, not a recording. `c64sid.py` tells speech from music by itself and sets the SID 50 times a second:

- **Music** becomes the three strongest notes, each a triangle, sawtooth or pulse wave, or noise for drums. Clear melodies and chords come out well; dense music loses its quieter parts.
- **Speech** becomes a robot voice, with the SID's filter and noise forming the vowels and consonants. Clear speech can mostly be followed, though some words get lost. Speech over loud music, and singing, are much harder.

If it guesses wrong, set `SOUND=speech` or `SOUND=music`. Speech needs the 8580 type of SID: the filter of a 6581 is too different. The Ultimate's built-in SID can be set to either in its menu.

No program is needed on the C64: the Ultimate writes the notes into the SID's registers (`$D400` to `$D418`) while UltimateTerm runs, and nothing else in memory is touched. Each write pauses the C64 for a moment; if the terminal suffers, switch the sound off with `P` or set `SOUND=off`. Only the first SID is used.

## Settings

Edit `config.env`, then run `./desktop.sh start`.

| Setting | Default | |
| --- | --- | --- |
| `DESKTOP_PASSWORD` | random | 6 to 8 letters and digits, for telnet and VNC |
| `PORT` | 6464 | telnet port |
| `VNC_PORT` | 5964 | VNC, on this computer only |
| `GEOMETRY` | 624x384 | desktop size. This one is exactly four C64 screens; larger ones need more zooming |
| `BYTES_PER_SEC` | 2500 | drawing speed. Lower it if the C64 lags behind your keys; raise it if you run the C64 in turbo mode |
| `IDLE_MINUTES` | 30 | hang up after this long without a key; 0 is never |
| `BROWSER` | netsurf-gtk | or `epiphany-browser` (GNOME Web) for modern sites, see below; or `firefox-esr`, which is much heavier, wider than the screen and harder to read |
| `EXTRA_PACKAGES` | none | more Debian packages to install |
| `SOUND` | on | `off` starts without sound; `P` still switches it on. `speech` or `music` treats everything as that |
| `C64_ADDRESS` | none | the C64's IP address, for sound |
| `C64_PASSWORD` | none | the C64 Ultimate's network password, for sound |

### More programs

Put the names of [Debian packages](https://packages.debian.org/trixie/) between the quotes, with spaces, and run `start` again:

```
EXTRA_PACKAGES="nano htop"
```

The image is then rebuilt with them. If a name is wrong, the build stops with apt's error and a desktop that is already running keeps running. Start the programs by typing their name in the terminal; add `&` for ones with a window, as in `gimp &`. Terminal programs look best, as they use a font that is read exactly.

`sudo` works in the desktop without a password, so you can also try a program with `sudo apt update` and `sudo apt install nano`. That lasts until the next `./desktop.sh start`, which makes a new container; only `/home/c64` is kept. List the packages here to have them for good.

Set `ENGINE=docker` or `ENGINE=podman` in front of the command to choose one; otherwise Docker is used if you have access to it.

## Watch it on the computer

Point a VNC viewer at `127.0.0.1:5964`. You and the C64 share the same desktop, and so do several C64s.

## Security

Telnet, VNC and the Ultimate's network password are not encrypted, so anyone on the path can read the password and everything you do. **Keep port 6464 on your home network; do not forward it on your router.** Whoever logs in gets a shell in the container and can reach your network from it. Programs in the container run as an ordinary user, but `sudo` makes anyone who logs in root inside it. `desktop.sh` allows root there only the six capabilities that `sudo` and `apt` need, and none of your files are visible in the container. Take `$SUDO_NEEDS` out of `desktop.sh` and add `--security-opt no-new-privileges` if you do not need `sudo`.

## Testing

This was tested with a program that imitates the terminal (KERNAL screen output and key codes, following the UltimateTerm 2.7 source), using Podman. Sound was tested against an imitation of the Ultimate's DMA service, written from its firmware source, and a SID emulator. None of it has been run on a real C64 Ultimate yet.

## Other terminals

The connection is plain PETSCII for a 40x25 screen, without telnet negotiation, so other C64 terminals in PETSCII mode should work too. PC telnet clients will not.
