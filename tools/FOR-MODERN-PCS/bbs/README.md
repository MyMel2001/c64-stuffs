# NodeMixaholic BBS

A telnet bulletin board for macOS and Linux, written in Bash and awk. It uses a small Perl listener (`listen.pl`) to accept connections, Bash for the BBS logic, and a sandboxed C64 BASIC interpreter written in awk for games and programs. There is also an optional AI chat bot, powered by Ollama, that users can mention in topics.

## Features

- **Accounts:** register and log in with a username and password. Passwords are stored as salted SHA-256 hashes.
- **Message topics:** sysop-defined discussion boards with a 15 to 45 second cooldown between posts.
- **@mentions:** mention a user in a post to send them an inbox notice.
- **AI sysop bot:** mention the bot in a topic to chat with it. It runs on a local Ollama model, and its name and model are configurable.
- **C64 BASIC doors:** run `.bas` programs from the `doors/` folder. The included doors are Hello, Guess the Number, ASCII Intruders, and Adventure 64.
- **BASIC prompt:** a sandboxed C64 BASIC prompt for experimenting. Type `QUIT`, `EXIT`, or `BACK` to return to the menu.
- **comix64 shell:** each caller can open their own sandboxed port of the [comix64](../../comix64/README.md) shell, with a private home folder, scripts, JavaScript and the `mini` editor.
- **File sharing:** users can upload, download, and view files. Files move over the telnet connection with XMODEM or YMODEM. Sysops can turn the feature off.
- **Customizable screens:** the login, welcome, and goodbye screens are plain text files you can edit.
- **Sysops:** a list of sysop usernames in `ops.txt`, with a sysop menu and moderation tools.
- **Auto-setup:** on first start, the server creates every file and folder it needs with sensible defaults.

## Requirements

The host must be running macOS or Linux.

| Tool | Purpose | Required |
|------|---------|----------|
| `perl` | Line input and file transfers | Yes (preinstalled on most systems) |
| `awk` | Text processing and the BASIC interpreter | Yes (preinstalled on most systems) |
| `curl` | Talks to Ollama | Yes |
| `jq` | Builds and reads Ollama requests | Yes |
| Ollama | Runs the AI sysop bot | Optional |

**macOS:**

```bash
brew install jq
```

**Debian or Ubuntu:**

```bash
sudo apt install jq curl
```

**Optional, for the AI bot:** install Ollama from [ollama.com](https://ollama.com), then pull a model, for example:

```bash
ollama pull sparksammy/samantha-4-combo:small
```

## Quick Start

1. Put `bbs.sh`, `listen.pl`, `basic.awk`, `comixsh.sh`, `tinyjs.awk` and `xfer.pl` in the same folder.
2. Start the server from that folder:

   ```bash
   bash bbs.sh
   ```

   On first run, the server creates `config.env`, the text screens, the data files, and the `doors/`, `boards/`, `inbox/`, `logs/`, and uploads folders.

3. Connect from another terminal:

   ```bash
   telnet localhost 8444
   ```

4. Register an account. **The first account registered becomes the sysop** and is added to `ops.txt` automatically.

Press `Ctrl-C` in the server terminal to stop the BBS.

## Folder Layout

```
bbs.sh               server and session logic
basic.awk            C64 BASIC interpreter (sandboxed)
comixsh.sh           comix64 shell (sandboxed)
tinyjs.awk           JavaScript subset for the comix64 shell (sandboxed)
xfer.pl              line input and XMODEM/YMODEM transfers
listen.pl            accepts callers and starts a session for each
config.env           settings, read fresh for every caller
login-screen.txt     shown before login
welcome.txt          shown after login
goodbye.txt          shown when a user logs out
ops.txt              sysop usernames, one per line
topics.txt           message topics
users.db             accounts (username|salt|hash|date)
files.db             shared file records (filename|uploader|date|bytes)
boards/              one file per topic, holding its posts
inbox/               one file per user, holding their mentions
cooldown/            last-post timestamps, used for the posting cooldown
doors/               C64 BASIC programs (.bas)
comix/home/<user>/   each user's comix64 home folder
comix/etc/           motd and profile of the comix64 shell, read-only to users
uploads/             shared files (name is configurable)
logs/                access.log, basic.err and comixsh.err
```

## Configuration

Settings live in `config.env`. The server reads it for every new connection, so most changes apply without a restart. Changes to `PORT` need a restart. The `_ENABLED` settings accept `1`, `true`, `yes` or `on`; anything else is off.

| Setting | Default | Meaning |
|---------|---------|---------|
| `BBS_NAME` | `NodeMixaholic BBS` | Name shown on the screens |
| `PORT` | `8444` | TCP port to listen on |
| `BOT_USER` | `Samantha` | Username of the AI sysop bot. Users can't register this name. |
| `BOT_MODEL` | `sparksammy/samantha-4-combo:small` | Ollama model the bot uses |
| `OLLAMA_URL` | `http://localhost:11434` | Where Ollama is running |
| `COOLDOWN_MIN` | `15` | Shortest wait between posts, in seconds |
| `COOLDOWN_MAX` | `45` | Longest wait between posts, in seconds |
| `IDLE_TIMEOUT` | `900` | Disconnect after this many idle seconds |
| `BASIC_MAX_STEPS` | `2000000` | Statement limit per BASIC run (the sandbox's stop-runaway guard) |
| `BASIC_MAX_OUTPUT` | `200000` | Output limit per BASIC run, in bytes |
| `FILES_ENABLED` | `1` | Set to `0` to turn off file sharing completely |
| `UPLOADS_DIR` | `uploads` | Upload folder, relative to the BBS folder or an absolute path |
| `MAX_UPLOAD_KB` | `512` | Largest file a user may share, in kilobytes |
| `BOT_WEB_SEARCH` | `0` | Set to `1` to let the bot search the web before it answers |
| `BOT_SEARCH_URL` | `https://html.duckduckgo.com/html/` | Search page the bot queries |
| `COMIX_ENABLED` | `1` | Set to `0` to turn off the comix64 shell |
| `COMIX_MAX_FILE_KB` | `1024` | Largest file in a user's comix64 home, in kilobytes (1024 is 1 MB) |

### Door budgets

Some doors need more than the default budgets. Raise these in `config.env` if a game stops early with `SYSTEM LIMIT` or `OUTPUT LIMIT EXCEEDED`:

- **ASCII Intruders:** `BASIC_MAX_STEPS=50000000` and `BASIC_MAX_OUTPUT=5000000`
- **Adventure 64:** `BASIC_MAX_STEPS=20000000` and `BASIC_MAX_OUTPUT=2000000`

## Customizing the Screens

The three text files support these placeholders, which are replaced when the file is shown:

- `{BBS_NAME}`: the BBS name from `config.env`
- `{USER}`: the logged-in user's name
- `{BOT}`: the bot's username

Edit `login-screen.txt`, `welcome.txt`, and `goodbye.txt` in any text editor. Keep lines under 80 characters so they fit on a standard terminal.

**PETSCII art:** put a `.seq` sequence file next to a screen (`login-screen.seq`, `welcome.seq`, `goodbye.seq`) and it is shown instead of the `.txt` version. Placeholders are not replaced in `.seq` files. Delete the `.seq` to go back to the `.txt` screen. With a `.seq` present, the whole session is converted to PETSCII for a 40x25 screen, and `PETSCII_TERM` in `config.env` says which kind of terminal you have:

- `ultimateterm` (default): UltimateTerm on the C64 Ultimate. The BBS's telnet handshake puts it in an ANSI mode that locks the lower/upper charset, runs every byte through an ASCII to PETSCII table and understands almost no ANSI. So the text uses the lower/upper charset, every byte is sent as the byte that the table turns back into the PETSCII you want, and after the art the charset, reverse video and colour are reset so the following text is not garbled. `PETSCII_CASE` is not used.
- `raw`: for terminals that show PETSCII as it comes (CCGMS, Novaterm and the like). `.seq` bytes are sent unchanged, and the charset is restored after the art.

## The comix64 Shell

`[C]` in the main menu starts `comixsh.sh` for that caller. It is comix64's shell, `highway`, ported to Bash: pipes, redirection, `&&`, `||`, `&`, variables, `$((...))`, `if`, `while`, `for`, scripts, and the same commands. `help` lists them, `^C` stops a command, and `exit` returns to the BBS.

- **Files:** everyone gets their own `/home`, which starts with a few examples and is kept between calls. `/etc` holds `motd` and `profile`, which you can edit on the host in `comix/etc/`.
- **Editor:** `mini file` works as on comix64: `^O` save, `^X` exit, `^K` cut, `^U` paste, `^W` find.
- **BASIC:** `basic` opens a prompt and `basic -f file.bas` runs a file, both in the BBS's own interpreter.
- **JavaScript:** `tinyjs file.js`, `tinyjs -e "code"`, or `tinyjs` for a prompt (`.exit` leaves). `minijs` is the same command. It runs the subset described in [comix64's README](../../comix64/README.md#tinyjs), including `require`, and its `fs` functions follow the same path and size rules as the shell.
- **Left out:** `telnet`, because callers could use it to reach your network.
- **PETSCII callers** use comix64's keys: shift and `-` for `|`, F1 and F3 for `{` and `}`.

| Limit | |
|---|---|
| file size | 1 MB (`COMIX_MAX_FILE_KB`) |
| files and folders per user | 63, so a home can use at most about 63 MB |
| one command line | 60 seconds of running, or 20,000 statements |
| one script | 500 statements |
| one `tinyjs` run | twice `BASIC_MAX_STEPS` in small steps, and `BASIC_MAX_OUTPUT` bytes of output |

A write that would pass the file size limit is refused, and the old file is kept.

To try it without the BBS, run it in a terminal:

```bash
bash comixsh.sh
```

## Topics

Topics are defined in `topics.txt`, one per line, in this format:

```
slug|Title|Description
```

- `slug` is the internal name. Use lowercase letters, digits, and dashes.
- Lines starting with `#` are comments.
- Editing the file by hand takes effect immediately. Each new topic also needs an empty file in `boards/` (the server creates it if missing).

Sysops can also create topics from the sysop menu.

## Doors and the BASIC Prompt

Doors are C64 BASIC V2 programs stored in `doors/` with the `.bas` extension. Users pick one from the **[D] Doors** menu. Drop a new `.bas` file into the folder and it appears in the list right away.

The interpreter supports common C64 BASIC: `PRINT`, `INPUT`, `GET`, `IF`/`THEN`, `FOR`/`NEXT`, `GOTO`, `GOSUB`/`RETURN`, `ON`, `DATA`/`READ`, `DIM`, string functions, `RND`, `INT`, and `CHR$(147)` for clearing the screen. The following are blocked for safety: `OPEN`, `CLOSE`, `SAVE`, `LOAD`, `SYS`, `VERIFY`, `DOS`, and `MONITOR`. Programs can't read or write files outside their own source.

Some limitations to be aware of:

- Screen and colour memory (`POKE`/`PEEK` to the screen) are not emulated. Programs have to draw with `PRINT`.
- Joystick input (`JOY`) and real-time key polling aren't supported. `GET` reads one line, not a single keypress.
- High scores in the included games live only in memory and reset when the door restarts.

The **[B] BASIC prompt** runs the same interpreter in an interactive mode. Enter numbered lines to store a program, `RUN` to run it, `LIST` to show it, and `NEW` to clear it. Type `QUIT`, `EXIT`, or `BACK` to return to the main menu.

## File Sharing

The **[F] File sharing** menu is on by default. Users can:

- **[U] Upload:** send a file with XMODEM, XMODEM-1K or YMODEM.
- **[G n] Get:** receive a file with XMODEM, XMODEM-1K or YMODEM.
- **[V n] View:** show a text file a page at a time, 20 lines per page.

Pick the protocol in the BBS, then start the matching send or receive in your terminal program. Press `Ctrl-X` a few times to cancel.

Your terminal program has to support these protocols. The plain `telnet` command does not. Options include:

| Platform | Terminal programs |
|----------|-------------------|
| Commodore 64 | CCGMS and other terminals with XMODEM (Punter is not supported) |
| Linux, macOS, Windows | SyncTERM |
| Windows | Tera Term |

- **YMODEM** keeps the file name and exact size, and can upload several files at once. Use it when you can.
- **XMODEM** has no file size, so downloads may end with extra `^Z` padding bytes. On upload, the server removes trailing `^Z` bytes, including any that were really part of the file.
- **ZMODEM** and **Punter** are not supported.

Sysops can also delete any shared file with `X n`. Each upload is recorded in `files.db` with the uploader's name and date.

To turn file sharing off, set `FILES_ENABLED=0` in `config.env`. The menu entry disappears and the handler stops working.

## Sysops

Usernames listed in `ops.txt` are sysops. The first account registered is added automatically. Add more by editing the file, one lowercase username per line.

Sysops see an extra **[S] Sysop menu** entry, with these options:

- **[N] New topic:** create a topic without editing `topics.txt`.
- **[D] Delete a post:** remove a post by its topic slug and post number.
- **[U] User count:** show how many accounts are registered.

Sysops can also delete a single post from inside a topic with `D <id>`, and delete shared files with `X n` in the file menu.

Every significant action is written to `logs/access.log`, including connections, logins, posts, deletions, and uploads.

## The AI Sysop Bot

The bot has its own username (`BOT_USER`) and answers when mentioned as `@Samantha` (or whatever name you set) in a topic. It reads the last few posts in the topic for context, and its reply appears as a normal post. Users can't register the bot's name.

To use it:

1. Install Ollama and pull the model named in `BOT_MODEL`.
2. Make sure Ollama is running at `OLLAMA_URL`.

**Web search (off by default):** set `BOT_WEB_SEARCH=1` in `config.env` and the bot looks the question up on DuckDuckGo first, then answers using the top three results. Only the text of the post that mentions the bot (minus the bot's name, cut to 120 characters) is sent to the search site, so tell your users before turning it on. It needs `curl` only and takes effect for the next mention.

If Ollama is unreachable, the bot posts a short "brain is offline" message instead of failing.

## Security Notes

- **Telnet sends everything in plain text,** including passwords. Run the BBS on a trusted network, or put it behind a TLS tunnel such as `stunnel` if it's reachable from the internet.
- **Passwords are case-insensitive.** They are lowercased before hashing, so `Tiger42` and `tiger42` are the same password. This makes passwords easier to type on old terminals, but it also reduces the number of possible passwords.
- **Passwords are salted and hashed** with SHA-256. This is fine for a hobby board but not a substitute for a proper authentication system.
- **Uploads are not scanned.** Only share files you trust, and keep `MAX_UPLOAD_KB` low enough to protect your disk.
- **The comix64 shell is an interpreter.** It only knows its own commands: nothing a caller types is run by Bash or as a program on the host. Paths can't leave the made-up file tree, symbolic links are refused, and only the caller's own home is writable. It still runs as the user who started the BBS, so don't run the BBS as root.
- **BASIC programs run sandboxed.** They can't touch the file system, run shell commands, or open network connections. The step and output limits stop runaway loops.

## Troubleshooting

- **Nothing happens when I connect:** check that the port in `config.env` matches the one you're connecting to, and that the server terminal shows `listening on port`.
- **A door shows nothing or stops with an error:** check `logs/basic.err` for the interpreter's message.
- **The AI bot says its brain is offline:** check that Ollama is running and that `OLLAMA_URL` and `BOT_MODEL` are correct.
- **The screen staircases or looks garbled:** make sure your telnet client is set to standard line endings. Some clients need "new line" set to CR LF.
- **A transfer never starts or fails:** check that the protocol in your terminal matches the one you picked in the BBS. Behind a WiFi modem, use the same telnet setting for the whole call.
- **Changing `PORT` has no effect:** the port is read when the server starts, so restart `bbs.sh`.

## Limitations

- The BBS is single-server, with no clustering or replication.
- Topics show the most recent 20 posts.
- Message bodies are limited to 300 characters.
- Usernames are 3 to 16 characters of `a-z`, `0-9`, and `_`.
- The BASIC interpreter emulates a subset of C64 BASIC. Hardware features (sprites, sound, screen memory, joysticks) are not supported.

## License

Add your license here.
