# comix64

A small Unix-like environment for the Commodore 64, written in BASIC V2, that
keeps its files (folders included) on the boot floppy.

## Run it

```bash
python3 build.py
```

```bash
/Applications/vice-arm64-gtk3-3.10/bin/x64sc -autostart comix64.d64
```

On real hardware, write `comix64.d64` to a disk, then `LOAD"*",8` and `RUN`.

`tools/build.sh` also builds it, into `tools/build/comix64/comix64.d64`. Rebuilding
that disk replaces only the programs, so your files on it are kept.

**`build.py` with no argument recreates the disk image**, so any files you made inside comix64 are
lost. Copy `comix64.d64` elsewhere and use the copy if you want to keep them.

**Loading is slow on a stock 1541.** The shell is 23 KB, so expect about a minute
to boot, and again each time you leave `mini`, `telnet`, `tinyjs` or `basic`.
JiffyDOS, an SD2IEC or VICE's warp mode helps.

## On the C64 Ultimate

This is the target setup, also for an Ultimate 64. It comes from the Ultimate's
documentation and firmware source and **has not been run on the machine itself**.

1. Copy `comix64.d64` to the Ultimate's storage, mount it on drive A (device 8),
   then `LOAD"*",8` and `RUN`.
2. **Modem Settings:**

   | Setting | Value |
   |---|---|
   | Modem Interface | ACIA / SwiftLink |
   | ACIA (6551) Mapping | DE00/NMI (must be NMI) |
   | Hardware Mode | SwiftLink |
   | RTS Handshake (Rx) | Enabled (default) |
   | Drop connection on DTR low | Enabled (default) |
   | Automatic Rx Pushback | Enabled (guards against overwritten bytes) |

3. **Turbo Control:** U64 Turbo Registers. comix64 then runs BASIC at top speed,
   drops to 1 MHz while it uses the disk, and restores your speed on `exit`. Leave
   it Off to stay at 1 MHz.
4. Connect with `telnet -s -b 38400 host 23`. No external modem is needed.

Not yet tried: 1K YMODEM blocks (`sb -k`), and whether disk access behaves with
turbo on. If you see disk errors, set Turbo Control to Off and try again.

## Keys

| You want | Press |
|---|---|
| `\|` pipe | shift and `-` |
| `{` `}` | F1, F3 |
| `\` | £ |
| `^` | ↑ |
| stop a command | RUN/STOP |
| shell history | cursor up and down |

## The shell (`highway`)

It handles a useful subset of bash:

- pipes, `>`, `>>`, `<`, `;`, `&&`, `||`, `&`, `#` comments
- `'...'` and `"..."` quoting, `name=value`, `$name`, `$?`, `$((a+b*c))`
- `*` in the last part of a path
- `if`/`then`/`else`/`fi`, `while`/`do`/`done`, `for x in ...`
- `test` and `[ ]`
- scripts: `sh file.sh` or `./file.sh`

Not there: `elif`, `$(command)`, functions, `case`.

| Command | Notes |
|---|---|
| `ls [-l] [-1]`, `cd`, `pwd` | |
| `cat [-n]`, `touch`, `mkdir [-p]` | |
| `cp [-r]`, `mv`, `rm [-rf]` | the 1541 copies file data itself |
| `echo [-n]`, `printf` | `%s %d %c \n \t` |
| `less` | piped input only: `cat f \| less` |
| `grep [-ivnclqrF]` | `. * + ? [ ] ^ $`, no alternation or groups |
| `sleep n`, `sleep n && cmd &` | |
| `ps`, `kill`, `killall` | |
| `gtop` | `q` quits, `k` kills |
| `timealive [pid]` | no pid: system uptime |
| `oomkiller [bytes]` | service, started by `/etc/profile`; limit 4000 bytes |
| `hog &` | eats memory, to watch `oomkiller` work |
| `free`, `history`, `clear`, `help`, `exit` | |

### About processes

BASIC has no multitasking, so processes are cooperative jobs. They advance while
the shell waits at the prompt and during `sleep` and `gtop`. They pause while
`mini`, `telnet`, `tinyjs` or `basic` is running.

## Programs

### mini

`mini file`. `^O` save, `^X` exit, `^K` cut line, `^U` paste, `^W` find, `^A`/`^E`
line start and end, F5/F7 page up and down. Up to 250 lines.

### telnet

`telnet [-s|-s2] [-b baud] host [port]`, or leave out the host to talk to the
modem yourself. It dials with `ATDT`, so it needs a Hayes-compatible (WiFi)
modem, on either of:

| Port | Option | Rates (`-b`) |
|---|---|---|
| user port | none | 300 (default), 1200 |
| SwiftLink at `$DE00` | `-s` | 300, 1200 (default), 2400, 4800, 9600, 19200, 38400 |
| SwiftLink at `$DF00` | `-s2` | as above |

F7 opens the menu: `r` receive (converts text to PETSCII), `b` receive binary,
`s` send, `q` quit. Transfers are YMODEM: use `sb file` and `rb` on the host.

**User port:** at 1200 the emulated C64 dropped bytes, and BASIC is too slow to
receive 1K blocks (`sb -k`) at that speed.

**SwiftLink:** for a real cartridge and modem, turn on RTS/CTS flow control. BASIC cannot
keep up with the line, so a small machine-code interrupt routine (the only one in
comix64, loaded from `DATA` in `telnet.bas`) buffers 255 bytes and drops RTS when
the buffer is nearly full. Without flow control, long output and 1K blocks lose
bytes; plain `sb`, with 128-byte blocks, fits in the buffer.

VICE ignores RTS, so flow control is only checked as far as the C64 dropping the
line. Terminal and 128-byte transfers were tested at 1200 and 38400. **1K blocks
failed over SwiftLink in VICE** and have not been tried on real hardware.

To try it in VICE, with a modem emulator listening on port 25232:

```bash
/Applications/vice-arm64-gtk3-3.10/bin/x64sc -acia1 -acia1base 0xde00 -acia1mode 1 -acia1irq 1 -myaciadev 0 -rsdev1 127.0.0.1:25232 -autostart comix64.d64
```

### tinyjs

`tinyjs file.js`, `tinyjs -e "code"`, or `tinyjs` for a prompt (`.exit` leaves).

- Has: `var`/`let`/`const`, functions and recursion, `if`, `while`, `for`,
  `break`, `continue`, arrays, objects, strings, `typeof`.
- Built in: `console.log`, `print`, `input`, `Math.floor/abs/random/sqrt`,
  `String`, `Number`, `push`, `pop`, `join`, `indexOf`, `substring`, `charAt`,
  `charCodeAt`, `toUpperCase`, `toLowerCase`.
- `require("name")` loads `name.js` with `module.exports`; `require("fs")` has
  `readFileSync`, `writeFileSync`, `existsSync`.
- Missing: closures, arrow functions, classes, `new`, `this`, `try`, `?:`,
  hoisting. Objects are never garbage collected.

### basic

`basic` for a prompt (`bye` leaves), `basic -f file.bas` to run a file. It has no
`poke`, `peek`, `sys` or raw disk access.

`print`, `let`, `input`, `if`/`then`, `goto`, `gosub`, `return`, `for`/`next`,
`dim` (numbers only), `rem`, `end`, `cls`, `list`, `run`, `new`, `load`, `save`.
Variable names are a letter plus an optional digit.

## Filesystem

The 1541 has no folders, so a table (`fs.tab`) records names and parents, and
each file's data is a normal disk file called `f<number>`. Do not edit those
with DOS commands.

## Limits

| | |
|---|---|
| files and folders | 63 |
| pipe or redirect | 120 lines, less if memory is short |
| background jobs | 8 |
| shell variables | 20 |
| statements per line or script | 60 |

Names cannot contain `, : " *`. The four programs above cannot be used in a pipe
or redirected.

## Source and tests

`src/` holds the BASIC, with `@labels` instead of line numbers; `lib.bas` is
added to every program. `root/` becomes the starting filesystem.

```bash
python3 test/smoke.py
```

`test/emu.py` drives VICE from the command line, and `test/modem.py` is a fake
modem and YMODEM host for `telnet`. `test/nmi.py` runs the SwiftLink interrupt
routine against a model of the Ultimate's serial chip.

Tested only in VICE, not on a C64 Ultimate, a real C64, a 1541 or a modem.
