#!/usr/bin/env python3
"""Writes a playable web page for every disk in <section>/build, and an index of them.

Usage: python3 web/build.py games|tools|demos

games/build/index.html            the index
games/build/<folder>/index.html   one page for each program, with its disk inside
games/build/_web/                 what the pages share: emulator, C64 ROMs, style sheet

The pages need no server or network: they also work when opened as files.
The C64 ROMs come from VICE. Set C64_ROMS to their folder if they are not found.
"""
import base64, glob, html, json, os, re, shutil, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
SECTIONS = {'games': ('C64 games', 'game'), 'tools': ('C64 tools', 'tool'), 'demos': ('C64 demos', 'demo')}
ROMS = {  # newest names first
    'basic': ['basic-901226-01.bin', 'basic'],
    'kernal': ['kernal-901227-03.bin', 'kernal-901227-02.bin', 'kernal'],
    'chargen': ['chargen-901225-01.bin', 'chargen'],
}
SIZES = {'basic': 8192, 'kernal': 8192, 'chargen': 4096}

# ---- controller buttons that the source does not give away

STICK = {'up': 'JOY UP', 'down': 'JOY DOWN', 'left': 'JOY LEFT', 'right': 'JOY RIGHT', 'a': 'JOY FIRE'}
CURSOR = {'up': 'UP', 'down': 'DOWN', 'left': 'LEFT', 'right': 'RIGHT'}
PADS = {
    'games/demood': dict(STICK, b='Z', x='F', y='4', lb='Q', rb='E', lt='2', rt='3', start='P'),
    'games/grab-the-auto-6.4': dict(STICK, b='E', x='1', y='2', lb='3', rb='4', rt='5', start='RETURN'),
    'games/ascii-intruders': dict(STICK, b='SPACE', x='C', y='P', start='SPACE', lt='Q'),
    'games/goat-simulator-64': dict(STICK, b='SPACE', x='1', y='2', lb='3', rb='4', start='SPACE', lt='Q'),
    'games/candy-chase': dict(STICK, a='1', x='2', b='RETURN', start='1', lt='Q', rt='P'),
}
# programs that read several keys at once, straight from the hardware
CHORDS = {'games/demood', 'games/grab-the-auto-6.4'}
ABOUT = {
    'games/ascii-intruders': 'A space shooter whose invaders are made of keyboard characters.',
}


def find_roms():
    places = [os.environ.get('C64_ROMS', '')]
    for tool in ('x64sc', 'c1541', 'petcat'):
        path = shutil.which(tool)
        if path:
            for p in (path, os.path.realpath(path)):
                up = os.path.dirname(os.path.dirname(p))
                places += [up + '/share/vice/C64', up + '/lib/vice/C64', up + '/C64']
    for app in sorted(glob.glob('/Applications/vice-*'), reverse=True):
        places += [app + '/VICE.app/Contents/Resources/share/vice/C64']
        places += glob.glob(app + '/*.app/Contents/Resources/share/vice/C64')
    places += ['/usr/local/share/vice/C64', '/usr/share/vice/C64', '/usr/lib/vice/C64', '/opt/homebrew/share/vice/C64']
    for place in places:
        roms = {}
        for rom, names in ROMS.items():
            for name in names:
                path = os.path.join(place, name)
                if place and os.path.isfile(path) and os.path.getsize(path) == SIZES[rom]:
                    with open(path, 'rb') as f:
                        roms[rom] = base64.b64encode(f.read()).decode()
                    break
        if len(roms) == 3:
            return roms
    return None


# ---------------------------------------------------------------- disks

def sectors_before(track):
    return sum(21 if t < 18 else 19 if t < 25 else 18 if t < 31 else 17 for t in range(1, track))


def pack(disk):
    """The sectors that are not empty, as [first sector, base64] runs."""
    runs, blank = [], bytes(256)
    for s in range(len(disk) // 256):
        part = disk[s * 256:s * 256 + 256]
        if part == blank:
            continue
        if runs and runs[-1][0] + len(runs[-1][1]) // 256 == s:
            runs[-1][1] += part
        else:
            runs.append([s, bytearray(part)])
    return [[s, base64.b64encode(bytes(b)).decode()] for s, b in runs]


def programs(disk):
    """Names of the PRG files on a disk, in directory order."""
    names, track, sector, seen = [], 18, 1, set()
    while track and (track, sector) not in seen and track <= 35:
        seen.add((track, sector))
        at = (sectors_before(track) + sector) * 256
        for i in range(8):
            e = disk[at + i * 32:at + i * 32 + 32]
            if e[2] & 0x87 == 0x82:
                names.append(e[5:21].split(b'\xa0')[0].decode('latin-1'))
        track, sector = disk[at], disk[at + 1]
    return names


# ---------------------------------------------------------------- READMEs

def inline(text):
    text = html.escape(text, quote=False)
    code = []
    text = re.sub(r'`([^`]+)`', lambda m: code.append(m[1]) or '\0%d\0' % (len(code) - 1), text)
    text = re.sub(r'!?\[([^\]]*)\]\((https?://[^)\s"]+)\)', lambda m: '<a href="%s">%s</a>' % (m[2].replace('"', '%22'), m[1]), text)
    text = re.sub(r'!?\[([^\]]*)\]\([^)]*\)', r'\1', text)  # links to files that are not in the build
    text = re.sub(r'\*\*(.+?)\*\*', r'<strong>\1</strong>', text)
    text = re.sub(r'(?<![\w*])\*([^*\s][^*]*)\*(?![\w*])', r'<em>\1</em>', text)
    return re.sub(r'\0(\d+)\0', lambda m: '<code>%s</code>' % code[int(m[1])], text)


def markdown(lines):
    """The small part of Markdown that the READMEs use."""
    out, i = [], 0
    def cells(row):
        return [c.strip().replace('\\|', '|') for c in re.split(r'(?<!\\)\|', row.strip().strip('|'))]
    while i < len(lines):
        s = lines[i].rstrip()
        if s.lstrip().startswith('```'):
            i += 1
            code = []
            while i < len(lines) and not lines[i].lstrip().startswith('```'):
                code.append(lines[i].rstrip())
                i += 1
            out.append('<pre>%s</pre>' % html.escape('\n'.join(code), quote=False))
        elif re.match(r'#{3,6} ', s):
            out.append('<h3>%s</h3>' % inline(s.lstrip('#').strip()))
        elif s.startswith('|') and i + 1 < len(lines) and re.match(r'^\|?[\s:|-]+$', lines[i + 1]):
            out.append('<div class="scroll"><table><thead><tr>%s</tr></thead><tbody>'
                       % ''.join('<th>%s</th>' % inline(c) for c in cells(s)))
            i += 2
            while i < len(lines) and lines[i].startswith('|'):
                out.append('<tr>%s</tr>' % ''.join('<td>%s</td>' % inline(c) for c in cells(lines[i])))
                i += 1
            out.append('</tbody></table></div>')
            continue
        elif re.match(r'\s*([-*]|\d+\.) ', s):
            tag = 'ol' if s.lstrip()[0].isdigit() else 'ul'
            items = []
            while i < len(lines) and lines[i].strip():
                m = re.match(r'\s*(?:[-*]|\d+\.) (.*)', lines[i])
                if m:
                    items.append(m[1])
                elif items:
                    items[-1] += ' ' + lines[i].strip()
                i += 1
            out.append('<%s>%s</%s>' % (tag, ''.join('<li>%s</li>' % inline(t) for t in items), tag))
            continue
        elif s.strip() and not re.match(r'^(-{3,}|\*{3,})$', s.strip()):
            para = []
            while i < len(lines) and lines[i].strip() and not re.match(r'```|\||#', lines[i]):
                para.append(lines[i].strip())
                i += 1
            if para:
                out.append('<p>%s</p>' % inline(' '.join(para)))
                continue
        i += 1
    return '\n'.join(out)


WANTED = re.compile(r'how to (play|use)|controls|\bkeys\b|passwords|game modes|quick reference|weapons|the screen$', re.I)


def read_readme(folder, name):
    """(title, one line about it, instructions as HTML)"""
    title, about, parts = name.replace('-', ' ').title(), '', []
    try:
        with open(os.path.join(folder, 'README.md'), encoding='utf-8') as f:
            lines = f.read().split('\n')
    except OSError:
        return title, about, ''
    fence, head, body, sections = False, None, [], []
    for line in lines:
        if line.lstrip().startswith('```'):
            fence = not fence
        if not fence and line.startswith('# ') and head is None and not sections:
            title = line[2:].split(': ')[0].strip()
        elif not fence and line.startswith('## '):
            sections.append((head, body))
            head, body = line[3:].strip(), []
        else:
            body.append(line)
    sections.append((head, body))
    for para in re.split(r'\n\s*\n', '\n'.join(sections[0][1])):
        para = ' '.join(para.split())
        if para and not re.match(r'[-|#`>]|(A|For the) Commodore 64|Note that', para):
            plain = html.unescape(re.sub('<[^>]+>', '', inline(para)))
            about = re.match(r'.{15,}?[.!?](?=\s|$)|.+', plain)[0]
            break
    for head, body in sections[1:]:
        if WANTED.search(head):
            parts.append('<h2>%s</h2>\n%s' % (inline(re.sub(r'^\d+\. ', '', head)), markdown(body)))
    return title, about, '\n'.join(parts)


# ---------------------------------------------------------------- controls

def controls(section, folder, source):
    """What the page needs to know about a program's keys, worked out from its source."""
    where = section + '/' + folder
    src = source.upper()
    keys = set(re.findall(r'\b[A-Z][A-Z0-9]?\$ ?(?:=|<>) ?"([^"])"', src)) if re.search(r'\bGET ?[A-Z]', src) else set()
    title = {'N', 'P'} <= keys  # the usual title screen: N new game, P password, Q quit
    joystick = where in PADS and 'JOY UP' in PADS[where].values()
    pad = {}
    if where in PADS:
        pad = dict(PADS[where])
    else:
        used = set()
        if re.search(r'CHR\$ ?\((17|145)\)', src) and re.search(r'\$ ?= ?CHR\$ ?\((17|145|29|157)\)|=(17|145)\b', src):
            pad.update(CURSOR)
        elif {'A', 'D'} <= keys or {'W', 'S'} <= keys:
            pad.update({b: k for b, k in zip(('up', 'left', 'down', 'right'), 'WASD') if k in keys})
        elif section != 'tools' and ({'L', 'R'} <= keys or {'U', 'D'} <= keys):  # in tools L is load, R is reset
            pad.update({b: k for b, k in zip(('up', 'left', 'down', 'right'), 'ULDR') if k in keys})
        used |= set(pad.values())
        pad['a'] = 'SPACE' if ' ' in keys or not pad else 'RETURN'
        pad['b'] = 'RETURN' if pad['a'] == 'SPACE' else 'SPACE'
        pad['start'] = 'N' if title else 'RETURN'
        rest = sorted(k for k in keys if k.isalnum() and k not in used | {'N', 'P', 'Q'})
        pad.update(zip(('x', 'y', 'rb', 'lb'), rest))
        if 'Q' in keys:
            pad['lt'] = 'Q'
        if 'P' in keys:
            pad['rt'] = 'P'
    typing = 'up' not in pad and 'left' not in pad and section != 'demos'
    return {'pad': pad, 'joystick': joystick, 'chords': where in CHORDS, 'typing': typing, 'first': 'N' if title else 'RETURN'}


# ---------------------------------------------------------------- pages

HEAD = '''<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>%(title)s</title>
<link rel="icon" href="data:,">
<link rel="stylesheet" href="%(web)s/style.css">
</head>
<body>
'''

PAGE = HEAD + '''<header>
<a class="back" href="../index.html">All %(plural)s</a>
<h1>%(title)s</h1>
<p class="lead">%(about)s</p>
</header>
<main>
<div id="stage">
<div id="view">
<canvas id="screen" width="384" height="272" tabindex="0" aria-label="C64 screen"></canvas>
<button id="play" type="button">Start</button>
<div class="badge" id="loading" hidden>Loading</div>
<div class="badge" id="paused" hidden>Paused</div>
</div>
<div id="keyboard" role="group" aria-label="C64 keyboard" hidden></div>
</div>
<div class="bar">
<button id="pause" type="button" aria-pressed="false">Pause</button>
<button id="fast" type="button" aria-pressed="false">Fast forward</button>
<button id="reset" type="button">Restart</button>
<button id="mute" type="button" aria-pressed="false">Sound is on</button>
<button id="keys" type="button" aria-pressed="false">C64 keyboard</button>
<button id="full" type="button">Full screen</button>
<a class="button main" href="%(disk)s" download>Download disk image (.d64)</a>
</div>
<p id="note" role="status"></p>
<div class="bar" id="saves" hidden>
<span>This %(one)s saved files in this browser.</span>
<button id="get-saves" type="button">Disk with your files</button>
<button id="drop-saves" type="button">Erase them</button>
</div>
%(help)s
<h2>Keyboard</h2>
<p>Type as you would on a C64. %(arrows)s <kbd>Esc</kbd> is RUN/STOP, <kbd>Backspace</kbd> is DEL, <kbd>Alt</kbd> is the Commodore key and <kbd>Page Up</kbd> is RESTORE.</p>
<h2>Controller</h2>
<p id="pad-state" role="status"></p>
<p>Back (Select, Share) switches between playing and typing. When typing, the D-pad picks a key on the on-screen keyboard, A presses it, B is DEL, X is Space, Y is SHIFT and Start is RETURN. %(second)s</p>
<details>
<summary>Buttons, and how to change them</summary>
<table><tbody id="binds"></tbody></table>
<p><button id="pad-reset" type="button" hidden>Back to the original buttons</button></p>
</details>
</main>
<footer>Runs in a small C64 emulator inside this page.</footer>
<script>window.PROGRAM = %(program)s;</script>
<script src="../_web/c64.js"></script>
<script src="../_web/drive.js"></script>
<script src="../_web/roms.js"></script>
<script src="../_web/page.js"></script>
</body>
</html>
'''

INDEX = HEAD + '''<header>
<h1>%(title)s</h1>
<p class="lead">%(count)s to run in your browser, with a keyboard or a controller.</p>
</header>
<main>
<div class="find">
<input id="find" type="search" placeholder="Find a %(one)s" aria-label="Find a %(one)s" autocomplete="off">
<button id="any" type="button">Surprise me</button>
<span id="found" role="status"></span>
</div>
<ul class="list" id="list">
%(items)s
</ul>
</main>
<script>
(function () {
  const items = [...document.querySelectorAll('#list li')], box = document.getElementById('find');
  const text = items.map(li => li.textContent.toLowerCase());
  const shown = () => items.filter(li => !li.hidden);
  function filter() {
    const words = box.value.toLowerCase().split(/\\s+/).filter(Boolean);
    items.forEach((li, i) => { li.hidden = !words.every(w => text[i].includes(w)); });
    document.getElementById('found').textContent = words.length ? shown().length + ' found' : '';
  }
  box.addEventListener('input', filter);
  document.getElementById('any').addEventListener('click', () => {
    const list = shown();
    if (list.length) location.href = list[Math.floor(Math.random() * list.length)].querySelector('a').href;
  });
  filter();
})();
</script>
</body>
</html>
'''


def script_json(value):
    return json.dumps(value, separators=(',', ':')).replace('<', '\\u003c')


def write(path, text):
    with open(path, 'w', encoding='utf-8') as f:
        f.write(text)


def main():
    if len(sys.argv) != 2 or sys.argv[1] not in SECTIONS:
        sys.exit(__doc__)
    section = sys.argv[1]
    heading, one = SECTIONS[section]
    out = os.path.join(ROOT, section, 'build')
    roms = find_roms()
    if not roms:
        print("skipping the web pages: VICE's C64 ROMs were not found (set C64_ROMS to their folder)", file=sys.stderr)
        return
    web = os.path.join(out, '_web')
    os.makedirs(web, exist_ok=True)
    for name in ('c64.js', 'drive.js', 'page.js', 'style.css'):
        shutil.copyfile(os.path.join(HERE, name), os.path.join(web, name))
    write(os.path.join(web, 'roms.js'), 'C64Emu.roms = %s;\n' % json.dumps(roms))

    entries = []
    for disk_path in sorted(glob.glob(os.path.join(glob.escape(out), '*', '*.d64'))):
        folder, name = os.path.basename(os.path.dirname(disk_path)), os.path.basename(disk_path)[:-4]
        source = os.path.join(ROOT, section, folder)
        if not os.path.isdir(source):
            continue  # left over from a program that has gone
        with open(disk_path, 'rb') as f:
            disk = f.read()
        files = programs(disk)
        if not files:
            continue
        # the program is saved under its own name, cut to 16 characters
        want = name.upper()[:16].rstrip('-')
        first = next((n for n in files if n.rstrip('-') == want), files[0])
        try:
            with open(os.path.join(source, name + '.bas'), encoding='latin-1') as f:
                listing = f.read()
        except OSError:
            listing = ''
        title, about, text = read_readme(source, folder)
        about = ABOUT.get(section + '/' + folder, about)
        info = controls(section, folder, listing)
        program = dict(info, id=section + '/' + folder, name=name, file=first, disk=pack(disk))
        esc = html.escape
        write(os.path.join(out, folder, 'index.html'), PAGE % {
            'title': esc(title), 'about': esc(about), 'web': '../_web', 'plural': section, 'one': one,
            'disk': esc(name) + '.d64', 'help': text, 'program': script_json(program),
            'arrows': 'The arrow keys are a joystick in port 2 and <kbd>Space</kbd> is also its fire button.'
                      if info['joystick'] else 'The arrow keys are the cursor keys.',
            'second': 'A second controller is the joystick in port 1.' if info['joystick'] else '',
        })
        entries.append((title, about, folder, name))

    entries.sort(key=lambda e: e[0].lower())
    items = '\n'.join(
        '<li><a class="name" href="{f}/index.html">{t}</a><p>{a}</p><a class="disk" href="{f}/{n}.d64" download aria-label="Download the {t} disk image">Download .d64</a></li>'
        .format(f=html.escape(f), t=html.escape(t), a=html.escape(a), n=html.escape(n)) for t, a, f, n in entries)
    write(os.path.join(out, 'index.html'), INDEX % {
        'title': heading, 'web': '_web', 'one': one, 'items': items,
        'count': '%d %s' % (len(entries), one if len(entries) == 1 else section)})
    print('Wrote %d web page(s), start at %s/build/index.html' % (len(entries), section))


if __name__ == '__main__':
    main()
