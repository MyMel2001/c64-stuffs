// A 1541 with a disk in it, as seen from the serial bus: files, directory, command channel
// and direct access to sectors. Works on a 35 track D64 image held in memory.
(function (root) {
'use strict';

const SIZE = 174848;
const sectorsOn = t => (t < 18 ? 21 : t < 25 ? 19 : t < 31 ? 18 : 17);
const START = [0];
for (let t = 1, at = 0; t <= 36; t++) { START[t] = at; at += sectorsOn(t) * 256; }

const TYPES = ['DEL', 'SEQ', 'PRG', 'USR', 'REL'];
const bytes = s => Array.from(s, c => c.charCodeAt(0) & 255);
const text = b => String.fromCharCode.apply(null, b);

function matches(pattern, name) {
  for (let i = 0; i < pattern.length; i++) {
    if (pattern[i] === '*') return true;
    if (i >= name.length || (pattern[i] !== '?' && pattern[i] !== name[i])) return false;
  }
  return pattern.length === name.length;
}

// ---------------------------------------------------------------- disk image

function Disk(image) {
  const d = image;
  const at = (t, s) => {
    if (t < 1 || t > 35 || s < 0 || s >= sectorsOn(t)) return -1;
    return START[t] + s * 256;
  };
  const BAM = at(18, 0);

  const isFree = (t, s) => (d[BAM + t * 4 + 1 + (s >> 3)] >> (s & 7)) & 1;
  function mark(t, s, free) {
    if (at(t, s) < 0 || isFree(t, s) === (free ? 1 : 0)) return;
    d[BAM + t * 4 + 1 + (s >> 3)] ^= 1 << (s & 7);
    d[BAM + t * 4] += free ? 1 : -1;
  }

  // the free sector nearest to the directory, or 10 further on from the last one
  function allocate(last) {
    const tryTrack = (t, from) => {
      if (t < 1 || t > 35 || t === 18 || !d[BAM + t * 4]) return null;
      const n = sectorsOn(t);
      for (let i = 0; i < n; i++) { const s = (from + i) % n; if (isFree(t, s)) return [t, s]; }
      return null;
    };
    let r = last && tryTrack(last[0], last[1] + 10);
    for (let k = 1; !r && k < 35; k++) r = tryTrack(18 - k, 0) || tryTrack(18 + k, 0);
    if (r) mark(r[0], r[1], false);
    return r;
  }

  // walks the directory: calls f(offset of the 32 byte entry) until it returns true
  function eachEntry(f) {
    let t = 18, s = 1;
    for (let n = 0; n < 19 && t; n++) {
      const o = at(t, s);
      if (o < 0) return -1;
      for (let i = 0; i < 8; i++) if (f(o + i * 32)) return o + i * 32;
      t = d[o]; s = d[o + 1];
    }
    return -1;
  }

  const nameAt = o => text(d.subarray(o + 5, o + 21)).replace(/\xa0.*$/s, '');
  const entry = o => ({
    at: o, name: nameAt(o), type: d[o + 2] & 7, locked: !!(d[o + 2] & 0x40),
    closed: !!(d[o + 2] & 0x80), blocks: d[o + 30] | (d[o + 31] << 8),
  });

  function list() {
    const r = [];
    eachEntry(o => { if (d[o + 2]) r.push(entry(o)); return false; });
    return r;
  }
  const find = (pattern, type) =>
    list().find(e => matches(pattern, e.name) && (!type || e.type === type)) || null;

  function chain(e, f) {
    let t = d[e.at + 3], s = d[e.at + 4];
    for (let n = 0; n < 683 && t; n++) {
      const o = at(t, s);
      if (o < 0) break;
      f(o, t, s);
      t = d[o]; s = d[o + 1];
    }
  }

  function read(e) {
    const r = [];
    chain(e, o => {
      const last = d[o] ? 255 : d[o + 1];
      for (let i = 2; i <= last; i++) r.push(d[o + i]);
    });
    return r;
  }

  function remove(e) {
    chain(e, (o, t, s) => mark(t, s, true));
    d[e.at + 2] = 0;
  }

  // returns false when the disk or the directory is full
  function write(name, type, data) {
    let slot = eachEntry(o => d[o + 2] === 0);
    if (slot < 0) {
      // add a directory sector
      let t = 18, s = 1;
      while (d[at(t, s)]) { const o = at(t, s); t = d[o]; s = d[o + 1]; }
      let free = -1;
      for (let i = 0; i < 18 && free < 0; i++) { const c = 1 + (s + 2 + i) % 18; if (isFree(18, c)) free = c; }
      if (free < 0) return false;
      const o = at(t, s), n = at(18, free);
      d[o] = 18; d[o + 1] = free;
      d.fill(0, n, n + 256); d[n + 1] = 255;
      mark(18, free, false);
      slot = n;
    }
    const used = [];
    let last = null, i = 0;
    do {
      const next = allocate(last);
      if (!next) { used.forEach(u => mark(u[0], u[1], true)); return false; }
      if (last) { const o = at(last[0], last[1]); d[o] = next[0]; d[o + 1] = next[1]; }
      const o = at(next[0], next[1]), part = data.slice(i, i + 254);
      if (!part.length) part.push(13);
      d.fill(0, o, o + 256);
      d[o + 1] = part.length + 1;
      d.set(part, o + 2);
      used.push(next); last = next; i += 254;
    } while (i < data.length);
    d.fill(0, slot + 2, slot + 32);
    d[slot + 2] = 0x80 | type;
    d[slot + 3] = used[0][0]; d[slot + 4] = used[0][1];
    d.fill(0xa0, slot + 5, slot + 21);
    d.set(bytes(name.slice(0, 16)), slot + 5);
    d[slot + 30] = used.length & 255; d[slot + 31] = used.length >> 8;
    return true;
  }

  function freeBlocks() {
    let n = 0;
    for (let t = 1; t <= 35; t++) if (t !== 18) n += d[BAM + t * 4];
    return n;
  }

  function format(name, id) {
    if (id) d.fill(0);
    for (let t = 1; t <= 35; t++) {
      const n = sectorsOn(t);
      d[BAM + t * 4] = n;
      for (let i = 0; i < 3; i++) d[BAM + t * 4 + 1 + i] = ((1 << n) - 1) >> (i * 8) & 255;
    }
    d[BAM] = 18; d[BAM + 1] = 1; d[BAM + 2] = 0x41;
    d.fill(0xa0, BAM + 0x90, BAM + 0xab);
    d.set(bytes(name.slice(0, 16)), BAM + 0x90);
    d.set(bytes((id || '01').slice(0, 2)), BAM + 0xa2);
    d.set(bytes('2A'), BAM + 0xa5);
    d.fill(0, at(18, 1), at(18, 1) + 256); d[at(18, 1) + 1] = 255;
    mark(18, 0, false); mark(18, 1, false);
  }

  // the directory as the BASIC program LOAD"$",8 gives
  function directory(pattern, type) {
    const r = [1, 4];
    const add = (n, s) => { r.push(1, 1, n & 255, n >> 8, ...bytes(s), 0); };
    const title = text(d.subarray(BAM + 0x90, BAM + 0xa0)).replace(/\xa0/g, ' ');
    const id = text(d.subarray(BAM + 0xa2, BAM + 0xa7)).replace(/\xa0/g, ' ');
    add(0, '\x12"' + title + '" ' + id);
    for (const e of list()) {
      if ((pattern && !matches(pattern, e.name)) || (type && e.type !== type)) continue;
      const pad = ' '.repeat(e.blocks < 10 ? 3 : e.blocks < 100 ? 2 : 1);
      const n = '"' + e.name + '"';
      add(e.blocks, (pad + n.padEnd(18) + (e.closed ? ' ' : '*') + TYPES[e.type] + (e.locked ? '<' : ' ')).padEnd(27));
    }
    add(freeBlocks(), 'BLOCKS FREE.             ');
    r.push(0, 0);
    return r;
  }

  return { image: d, at, isFree, mark, list, find, read, remove, write, freeBlocks, format, directory, bam: BAM };
}

// ---------------------------------------------------------------- the drive

// onChange(names) is called after the disk was written; names are the files involved
function Drive(image, onChange) {
  let disk = Disk(image);
  let chans = [], status = [], here = false, mode = '', chan = 0, buf = [];
  const changed = (...names) => { if (onChange) onChange(names); };

  const ERR = {
    0: ' OK', 1: 'FILES SCRATCHED', 20: 'READ ERROR', 26: 'WRITE PROTECT ON', 30: 'SYNTAX ERROR',
    31: 'SYNTAX ERROR', 33: 'SYNTAX ERROR', 34: 'SYNTAX ERROR', 60: 'WRITE FILE OPEN',
    61: 'FILE NOT OPEN', 62: 'FILE NOT FOUND', 63: 'FILE EXISTS', 64: 'FILE TYPE MISMATCH',
    65: 'NO BLOCK', 66: 'ILLEGAL TRACK OR SECTOR', 70: 'NO CHANNEL', 72: 'DISK FULL',
    73: 'CBM DOS V2.6 1541',
  };
  const two = n => String(n).padStart(2, '0');
  function say(n, t, s) {
    status = bytes(two(n) + ',' + ERR[n].replace(/^ ?/, n ? '' : ' ') + ',' + two(t || 0) + ',' + two(s || 0) + '\r');
  }

  function reset() { chans = []; here = false; mode = ''; buf = []; say(73); }

  // splits "@0:NAME,S,W" into its parts
  function parse(raw) {
    const colon = raw.indexOf(':');
    const head = colon < 0 ? '' : raw.slice(0, colon);
    const parts = (colon < 0 ? raw : raw.slice(colon + 1)).split(',');
    const r = { name: parts[0].slice(0, 16), replace: head[0] === '@', type: 0, mode: '' };
    for (const p of parts.slice(1)) {
      const k = 'DSPUL'.indexOf(p[0]);
      if (k >= 0 && p) r.type = k; else if (p && 'RWAM'.includes(p[0])) r.mode = p[0];
    }
    return r;
  }

  function open(ch, raw) {
    if (ch === 15) { if (raw) command(raw); return; }
    close(ch);
    if (raw[0] === '#') { chans[ch] = { direct: true, data: new Array(256).fill(0), pos: 0 }; say(0); return; }
    if (raw[0] === '$') {
      const f = parse(raw.includes(':') ? raw : raw.slice(1).replace(/^0/, ''));
      const type = / *=(.)/.exec(raw);
      chans[ch] = { data: disk.directory(f.name.replace(/=.*/, ''), type ? 'DSPU'.indexOf(type[1]) : 0), pos: 0 };
      say(0); return;
    }
    const f = parse(raw);
    const how = f.mode || (ch === 1 ? 'W' : 'R');
    if (!f.type && ch < 2) f.type = 2;
    if (!f.name) { say(34); return; }
    const old = disk.find(f.name, how === 'R' ? 0 : 0);
    if (how === 'R' || how === 'M') {
      if (!old) { say(62); return; }
      if (f.type && ch > 1 && f.type !== old.type) { say(64); return; }
      chans[ch] = { data: disk.read(old), pos: 0 };
    } else if (how === 'A') {
      if (!old) { say(62); return; }
      chans[ch] = { write: true, append: old, name: old.name, type: old.type, data: disk.read(old) };
    } else {
      if (/[*?]/.test(f.name)) { say(33); return; }
      if (old && !f.replace) { say(63); return; }
      if (!disk.freeBlocks() && !old) { say(72); return; }
      chans[ch] = { write: true, name: f.name, type: f.type || 1, data: [] };
    }
    say(0);
  }

  function close(ch) {
    if (ch === 15) { for (let i = 0; i < 15; i++) if (chans[i]) close(i); return; }
    const c = chans[ch];
    chans[ch] = undefined;
    if (!c || !c.write) return;
    const old = disk.find(c.name);
    if (old) disk.remove(old);
    if (!disk.write(c.name, c.type, c.data)) say(72);
    changed(c.name);
  }

  function command(raw) {
    raw = raw.replace(/\r$/, '');
    const c = raw[0];
    say(0);
    if (!raw) return;
    if (/^U[I9J:]/.test(raw)) { say(73); return; }
    if (/^(B-|U[12AB])/.test(raw)) { direct(raw); return; }
    if (raw.startsWith('M-')) { if (raw[2] === 'R') status = new Array(raw.charCodeAt(5) || 1).fill(0); return; }
    const arg = raw.slice(raw.indexOf(':') + 1);
    if (c === 'I') return;
    if (c === 'V') { validate(); changed(); return; }
    if (!raw.includes(':')) { say(raw.length > 1 || 'SRNC'.includes(c) ? 34 : 31); return; }
    if (c === 'S') {
      let n = 0; const gone = [];
      for (const p of arg.split(',')) {
        const f = p.replace(/^\d?:/, '');
        for (const e of disk.list()) if (matches(f, e.name) && !e.locked) { disk.remove(e); gone.push(e.name); n++; }
      }
      say(1, n);
      if (n) changed(...gone);
    } else if (c === 'R') {
      const [to, from] = arg.split('=').map(s => (s || '').replace(/^\d?:/, ''));
      const e = disk.find(from);
      if (!to || !from) say(30);
      else if (disk.find(to)) say(63);
      else if (!e) say(62);
      else {
        disk.image.fill(0xa0, e.at + 5, e.at + 21);
        disk.image.set(bytes(to.slice(0, 16)), e.at + 5);
        changed(e.name, to);
      }
    } else if (c === 'C') {
      const [to, list] = arg.split('=');
      const parts = (list || '').split(',').map(s => disk.find(s.replace(/^\d?:/, '')));
      if (!list) say(30);
      else if (disk.find(to)) say(63);
      else if (parts.includes(null)) say(62);
      else {
        if (!disk.write(to, parts[0].type, [].concat(...parts.map(disk.read)))) say(72);
        changed(to);
      }
    } else if (c === 'N') {
      const [name, id] = arg.split(',');
      disk.format(name, id); chans = []; changed();
    } else say(31);
  }

  function validate() {
    const keep = disk.list().filter(e => e.closed);
    for (let t = 1; t <= 35; t++) for (let s = 0; s < sectorsOn(t); s++) if (t !== 18) disk.mark(t, s, true);
    const d = disk.image;
    for (const e of keep) {
      let t = d[e.at + 3], s = d[e.at + 4];
      for (let n = 0; n < 683 && t; n++) { disk.mark(t, s, false); const o = disk.at(t, s); if (o < 0) break; t = d[o]; s = d[o + 1]; }
    }
  }

  // U1/U2 (or B-R/B-W), B-P, B-A and B-F: "U1:2 0 18 0", with spaces, commas or cursor rights
  function direct(raw) {
    const n = (raw.replace(/^(U.|B-.)[A-Z]*/, '').match(/\d+/g) || []).map(Number);
    const op = raw[0] === 'U' ? (raw[1] === '1' || raw[1] === 'A' ? 'R' : 'W') : raw[2];
    if (op === 'P') { const c = chans[n[0]]; if (c && c.direct) c.pos = (n[1] || 0) & 255; else say(70); return; }
    if (op === 'A' || op === 'F') {
      const o = disk.at(n[1], n[2]);
      if (o < 0) { say(66, n[1], n[2]); return; }
      if (op === 'A' && !disk.isFree(n[1], n[2])) {
        for (let t = n[1], s = n[2] + 1; t <= 35; t++, s = 0) {
          for (; t !== 18 && s < sectorsOn(t); s++) if (disk.isFree(t, s)) { say(65, t, s); return; }
        }
        say(65); return;
      }
      disk.mark(n[1], n[2], op === 'F'); changed(); return;
    }
    const c = chans[n[0]], o = disk.at(n[2], n[3]);
    if (!c || !c.direct) { say(70); return; }
    if (o < 0) { say(66, n[2], n[3]); return; }
    if (op === 'R') { c.data = Array.from(disk.image.subarray(o, o + 256)); c.pos = 0; }
    else { disk.image.set(c.data, o); changed(); }
  }

  reset();

  // The serial bus side. Results are Kernal status bits: 0x80 no such device,
  // 0x40 last byte, 0x02 nothing to read.
  return {
    reset,
    get disk() { return disk; },
    insert(image) { disk = Disk(image); reset(); },
    listen(dev) { here = dev === 8; mode = 'listen'; buf = []; return here ? 0 : 0x80; },
    talk(dev) { here = dev === 8; mode = 'talk'; return here ? 0 : 0x80; },
    second(sa) {
      if (!here) return 0x80;
      chan = sa & 15;
      if ((sa & 0xf0) === 0xe0) close(chan);
      else if ((sa & 0xf0) === 0xf0) mode = 'open';
      buf = [];
      return 0;
    },
    write(b) {
      if (!here) return 0x80;
      if (mode === 'open' || chan === 15) { buf.push(b); return 0; }
      const c = chans[chan];
      if (!c) return 0x80;
      if (c.direct) { c.data[c.pos] = b; c.pos = (c.pos + 1) & 255; } else if (c.write) c.data.push(b);
      return 0;
    },
    unlisten() {
      if (here && mode === 'open') open(chan, text(buf));
      else if (here && chan === 15 && buf.length) command(text(buf));
      buf = []; mode = '';
    },
    untalk() { mode = ''; },
    // low byte: the data, high byte: status bits
    read() {
      if (!here) return 0x8000;
      if (chan === 15) {
        const b = status.shift();
        if (!status.length) { say(0); return b | 0x4000; }
        return b;
      }
      const c = chans[chan];
      if (!c || c.write) return 0x4200;
      if (c.direct) { const b = c.data[c.pos]; c.pos = (c.pos + 1) & 255; return b | (c.pos ? 0 : 0x4000); }
      if (c.pos >= c.data.length) return 0x4200 | 13;
      const b = c.data[c.pos++];
      return b | (c.pos >= c.data.length ? 0x4000 : 0);
    },
  };
}

// ---------------------------------------------------------------- compact images

// build.py stores only the sectors in use: "sector:base64" pieces, a sector being its
// number counted from the start of the disk
function unpack(list) {
  const d = new Uint8Array(SIZE);
  for (const [first, b64] of list) {
    const s = atob(b64);
    for (let i = 0; i < s.length; i++) d[first * 256 + i] = s.charCodeAt(i);
  }
  return d;
}

function pack(d) {
  const list = [];
  for (let s = 0; s * 256 < d.length; s++) {
    const part = d.subarray(s * 256, s * 256 + 256);
    if (part.some(b => b)) {
      const prev = list[list.length - 1];
      if (prev && prev[0] + prev[1].length / 256 === s) prev[1] += text(part);
      else list.push([s, text(part)]);
    }
  }
  return list.map(([s, t]) => [s, btoa(t)]);
}

root.C64Emu = Object.assign(root.C64Emu || {}, { Disk, Drive, unpack, pack });
})(typeof globalThis !== 'undefined' ? globalThis : this);
