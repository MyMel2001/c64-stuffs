#!/usr/bin/env python3
"""Build comix64.d64 from src/*.bas and root/.

Usage: build.py          recreate comix64.d64 next to this script
       build.py DISK     build DISK; if it exists, only its programs are
                         replaced, so the files on it are kept

Source format (plain text, lowercase BASIC V2):
  'comment            ignored
  @name               label, refers to the next BASIC line
  gosub @name         label reference
  "{147}"             inside quotes: one raw PETSCII byte
Spaces outside quotes are stripped after tokenizing, so they cost nothing.
"""
import os, re, shutil, subprocess, sys

HERE = os.path.dirname(os.path.abspath(__file__))
BUILD = os.path.join(HERE, "build")
PROGRAMS = ["highway", "mini", "telnet", "tinyjs", "basic"]
VICE = os.environ.get("VICE_BIN", "/Applications/vice-arm64-gtk3-3.10/bin")

# token order matters: the C64 takes the first keyword that matches
KEYWORDS = """end for next data input# input dim read let goto run if restore gosub
return rem stop on wait load save verify def poke print# print cont list clr cmd sys
open close get new tab( to fn spc( then not step + - * / ^ and or > = < sgn int abs usr
fre pos sqr rnd log exp cos sin tan atn peek len str$ val asc chr$ left$ right$ mid$ go""".split()

def pet(ch):
    """host ASCII -> PETSCII (lower/upper character set)"""
    o = ord(ch)
    if "a" <= ch <= "z": return o - 32
    if "A" <= ch <= "Z": return o + 128
    special = {"{": 179, "}": 171, "|": 221, "_": 164, "~": 168, "\\": 92, "`": 39}
    return special.get(ch, o)

def tokenize(text, where):
    out = bytearray()
    i = 0
    idlen = 0
    while i < len(text):
        c = text[i]
        if c == '"':
            out.append(34); i += 1
            while i < len(text) and text[i] != '"':
                m = re.match(r"\{(\d+)\}", text[i:])
                if m:
                    out.append(int(m.group(1))); i += len(m.group(0))
                else:
                    out.append(pet(text[i])); i += 1
            if i < len(text):
                out.append(34); i += 1
            idlen = 0
            continue
        if c == " ":
            i += 1; idlen = 0; continue
        for n, kw in enumerate(KEYWORDS):
            if text.startswith(kw, i):
                out.append(128 + n); i += len(kw); idlen = 0
                break
        else:
            if c.isalpha() or (idlen and c.isdigit()):
                idlen += 1
                if idlen > 2:
                    sys.exit("%s: variable name longer than 2 chars: %s" % (where, text))
            else:
                idlen = 0
            out.append(pet(c)); i += 1
    return bytes(out)

def assemble(name):
    lines = []          # (text, origin)
    for fname in (name + ".bas", "lib.bas"):
        with open(os.path.join(HERE, "src", fname)) as f:
            for no, raw in enumerate(f, 1):
                s = raw.strip()
                if s and not s.startswith("'"):
                    lines.append((s, "%s:%d" % (fname, no)))
    labels, code = {}, []
    num = 1
    for s, where in lines:
        if s.startswith("@"):
            if s in labels: sys.exit("%s: duplicate label %s" % (where, s))
            labels[s] = num
        else:
            code.append((num, s, where)); num += 1

    def resolve(m, where):
        if m.group(0) not in labels: sys.exit("%s: unknown label %s" % (where, m.group(0)))
        return str(labels[m.group(0)])

    addr = 0x0801
    body = bytearray()
    def add(number, data):
        nonlocal addr
        if len(data) > 250: sys.exit("line %d too long (%d bytes)" % (number, len(data)))
        nxt = addr + len(data) + 5
        body.extend([nxt & 255, nxt >> 8, number & 255, number >> 8])
        body.extend(data); body.append(0)
        addr = nxt

    # line 0 sets start-of-variables to this program's own end, so that programs
    # of different sizes can LOAD each other safely
    def head(end):
        return tokenize("poke45,%03d:poke46,%03d:clr" % (end & 255, end >> 8), "head")
    size0 = len(head(0)) + 5
    addr += size0
    for number, s, where in code:
        # labels are only substituted outside string literals
        parts = s.split('"')
        for k in range(0, len(parts), 2):
            parts[k] = re.sub(r"@[a-z0-9_]+", lambda m: resolve(m, where), parts[k])
        bare = " ".join(parts[0::2])
        bad = re.search(r"(?<![a-z])(fn|to|on|go|or|if)[$(=%]|(?<![a-z$])(st|ti)=", bare)
        if bad and not (bad.group(0) in ("or(", "to(", "if(")):
            sys.exit("%s: reserved word used as a name: %s" % (where, s))
        for word in re.findall(r"(?<![@a-z0-9])(?:on|go|or|fn|to|if)[0-9a-z]+", bare):
            if word not in ("goto", "gosub", "open"):
                sys.exit("%s: name starts with a keyword: %s in %s" % (where, word, s))
        add(number, tokenize('"'.join(parts), where))
    end = addr + 2
    with open(os.path.join(BUILD, name + ".lst"), "w") as f:
        f.writelines("%d %s  ; %s\n" % c for c in code)
    h = head(end)
    nxt = 0x0801 + size0
    first = bytes([nxt & 255, nxt >> 8, 0, 0]) + h + b"\0"
    prg = bytes([1, 8]) + first + bytes(body) + b"\0\0"
    assert len(prg) - 2 == end - 0x0801
    with open(os.path.join(BUILD, name + ".prg"), "wb") as f:
        f.write(prg)
    return len(prg) - 2

def make_fs():
    """Turn root/ into numbered SEQ files plus the fs.tab directory table."""
    nodes, files = [], []
    ids = {"": 0}
    nid = 1
    root = os.path.join(HERE, "root")
    for dirpath, dirs, names in os.walk(root):
        dirs.sort(); names.sort()
        rel = os.path.relpath(dirpath, root)
        rel = "" if rel == "." else rel
        for d in dirs:
            ids[os.path.join(rel, d)] = nid
            nodes.append((nid, 1, ids[rel], 0, d)); nid += 1
        for n in names:
            if n.startswith(".") and n != ".keep": continue
            if n == ".keep": continue
            text = open(os.path.join(dirpath, n)).read()
            data = bytes(13 if ch == "\n" else pet(ch) for ch in text)
            nodes.append((nid, 2, ids[rel], len(data), n))
            if data:
                host = os.path.join(BUILD, "f%d" % nid)
                open(host, "wb").write(data)
                files.append((host, "f%d" % nid))
            nid += 1
    tab = bytearray()
    for i, typ, parent, size, name in nodes:
        for num in (i, typ, parent, size):
            tab.extend(b" %d \r" % num)
        tab.extend(bytes(pet(c) for c in name) + b"\r")
    tab.extend(b" 0 \r")
    host = os.path.join(BUILD, "fs.tab")
    open(host, "wb").write(tab)
    files.append((host, "fs.tab"))
    return files

def c1541(*args):
    r = subprocess.run([os.path.join(VICE, "c1541")] + list(args), capture_output=True, text=True)
    if r.returncode or "ERR =" in r.stderr:
        sys.exit(r.stdout + r.stderr)

def main():
    disk = os.path.abspath(sys.argv[1]) if len(sys.argv) > 1 else None
    update = disk is not None and os.path.exists(disk)
    disk = disk or os.path.join(HERE, "comix64.d64")
    os.makedirs(os.path.dirname(disk), exist_ok=True)
    shutil.rmtree(BUILD, ignore_errors=True)
    os.makedirs(BUILD)
    for p in PROGRAMS:
        print("%-8s %5d bytes" % (p, assemble(p)))
    writes = []
    for p in PROGRAMS:
        writes += ["-write", os.path.join(BUILD, p + ".prg"), p]
    files = make_fs()
    # work on a copy, so a failed build leaves the old disk as it was
    new = disk + ".new"
    try:
        if update:
            shutil.copy(disk, new)
            c1541("-attach", new, "-delete", *PROGRAMS)
            c1541("-attach", new, *writes)
        else:
            for host, name in files:
                writes += ["-write", host, name + ",s"]
            c1541("-format", "comix64,64", "d64", new, *writes)
        os.replace(new, disk)
    finally:
        if os.path.exists(new):
            os.remove(new)
    print("wrote", disk)

if __name__ == "__main__":
    main()
