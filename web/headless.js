#!/usr/bin/env node
// Runs a C64 disk in the page emulator without a browser: for tests and screenshots.
//
//   node web/headless.js <disk.d64> [--script "wait 300; key SPACE; shot out.png; text"] [--run basic|none]
//
// Script commands, separated by ; or newlines:
//   wait N            run N frames (50 per second)
//   type TEXT         type text into the keyboard buffer ( \r = RETURN )
//   key NAME [N]      hold a key for N frames (default 4), see KEYS below
//   joy DIR [N]       hold joystick direction/FIRE (port 2, and 1 with joy1) for N frames
//   shot FILE         write a PNG of the screen
//   text              print the 40x25 screen as text
//   peek ADDR [N]     print N bytes of RAM (default 1), ADDR like 49152 or $c000
//   expect TEXT       exit with 1 unless the screen holds TEXT
//   pc                print the program counter and whether the CPU has jammed
// As a module: const h = require('./headless'); const m = h.boot(file); h.frames(m, 100); ...
'use strict';
const fs = require('fs'), path = require('path'), zlib = require('zlib');
require('./c64.js');
require('./drive.js');
const Emu = globalThis.C64Emu;

const PALETTE = ['000000', 'FFFFFF', '813338', '75CEC8', '8E3C97', '56AC4D', '2E2C9B', 'EDF171',
  '8E5029', '553800', 'C46C71', '4A4A4A', '7B7B7B', 'A9FF9F', '706DEB', 'B2B2B2'].map(h => [0, 2, 4].map(i => parseInt(h.substr(i, 2), 16)));

function findRoms() {
  const places = [process.env.C64_ROMS, '/usr/share/vice/C64', '/usr/lib/vice/C64', '/opt/homebrew/share/vice/C64', '/usr/local/share/vice/C64'];
  const names = { basic: ['basic-901226-01.bin'], kernal: ['kernal-901227-03.bin', 'kernal-901227-02.bin'], chargen: ['chargen-901225-01.bin'] };
  for (const p of places) {
    if (!p) continue;
    const roms = {};
    for (const [k, list] of Object.entries(names)) for (const n of list) {
      const f = path.join(p, n);
      if (!roms[k] && fs.existsSync(f)) roms[k] = new Uint8Array(fs.readFileSync(f));
    }
    if (roms.basic && roms.kernal && roms.chargen) return roms;
  }
  throw new Error('C64 ROMs not found; set C64_ROMS to the folder with them');
}
let ROMS = null;

const MATRIX = [
  ['DEL', 'RETURN', 'RIGHT', 'F7', 'F1', 'F3', 'F5', 'DOWN'],
  ['3', 'W', 'A', '4', 'Z', 'S', 'E', 'SHIFT'],
  ['5', 'R', 'D', '6', 'C', 'F', 'T', 'X'],
  ['7', 'Y', 'G', '8', 'B', 'H', 'U', 'V'],
  ['9', 'I', 'J', '0', 'M', 'K', 'O', 'N'],
  ['+', 'P', 'L', '-', '.', ':', '@', ','],
  ['L', '*', ';', 'HOME', 'RSHIFT', '=', '^', '/'],
  ['1', '<-', 'CTRL', '2', 'SPACE', 'C=', 'Q', 'STOP'],
];
MATRIX[6][0] = 'POUND';
const WHERE = {};
MATRIX.forEach((rows, c) => rows.forEach((k, r) => { WHERE[k] = [c, r]; }));
const SHIFTED = { UP: 'DOWN', LEFT: 'RIGHT', INST: 'DEL', CLR: 'HOME', F2: 'F1', F4: 'F3', F6: 'F5', F8: 'F7' };
const JOY = { UP: 1, DOWN: 2, LEFT: 4, RIGHT: 8, FIRE: 16 };

function boot(file, opts = {}) {
  ROMS = ROMS || findRoms();
  const image = new Uint8Array(fs.readFileSync(file));
  const drive = Emu.Drive(image, () => {});
  const m = Emu.C64(ROMS, drive);
  m.drive = drive;
  m.held = { keys: [], joy: 0, both: false };
  // every SID register as last written, and a count of writes, for tests
  m.sidreg = new Uint8Array(32); m.sidwrites = 0;
  const sidWrite = m.sid.write;
  m.sid.write = (r, v, c) => { m.sidreg[r] = v; m.sidwrites++; return sidWrite(r, v, c); };
  m.apply = () => {
    m.keys.fill(0); m.joy[1] = m.joy[2] = 0;
    let shift = false;
    for (const k of m.held.keys) {
      const base = SHIFTED[k];
      if (base) shift = true;
      const w = WHERE[base || k];
      if (w) m.keys[w[0]] |= 1 << w[1];
    }
    if (shift) m.keys[1] |= 0x80;
    m.joy[2] = m.held.joy;
    if (m.held.both) m.joy[1] = m.held.joy;
  };
  m.step = () => { m.apply(); m.frame(); };
  frames(m, 120);
  const mode = opts.run || 'basic';
  if (mode !== 'none') {
    const name = opts.name || '*';
    typeText(m, 'LOAD"' + name + '",8,1\r');
    frames(m, 150);
    typeText(m, 'RUN\r');
  }
  return m;
}

function frames(m, n) { for (let i = 0; i < n; i++) m.step(); }

function typeText(m, text) {
  let codes = Array.from(text, c => c === '\r' ? 13 : c.charCodeAt(0));
  let guard = 0;
  while (codes.length && guard++ < 5000) { codes = codes.slice(m.type(codes)); m.step(); }
  frames(m, 2);
}

function hold(m, keys, joy, n) {
  m.held.keys = keys; m.held.joy = joy;
  frames(m, n);
  m.held.keys = []; m.held.joy = 0;
  frames(m, 2);
}

function screenText(m) {
  const base = ((m.ram[0xdd00] & 3) ^ 3) * 16384; // good enough: VIC bank from CIA2 is not mirrored in ram
  const sc = m.vic[0x18] >> 4 & 15;
  const at = (m.vicBankBase || 0) + sc * 1024;
  void base;
  const lines = [];
  for (let y = 0; y < 25; y++) {
    let s = '';
    for (let x = 0; x < 40; x++) {
      let c = m.ram[at + y * 40 + x] & 127;
      s += c === 0 ? '@' : c < 27 ? String.fromCharCode(64 + c) : c < 32 ? '[\\]^_'[c - 27] : c < 64 ? String.fromCharCode(c) : c < 96 ? '#' : '#';
    }
    lines.push(s.replace(/\s+$/, ''));
  }
  return lines;
}

function png(m, file) {
  const W = Emu.WIDTH, H = Emu.HEIGHT;
  const raw = Buffer.alloc((W * 3 + 1) * H);
  for (let y = 0; y < H; y++) {
    raw[y * (W * 3 + 1)] = 0;
    for (let x = 0; x < W; x++) {
      const c = PALETTE[m.fb[y * W + x] & 15];
      const o = y * (W * 3 + 1) + 1 + x * 3;
      raw[o] = c[0]; raw[o + 1] = c[1]; raw[o + 2] = c[2];
    }
  }
  const crcT = new Int32Array(256);
  for (let n = 0; n < 256; n++) { let c = n; for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1; crcT[n] = c; }
  const crc = b => { let c = -1; for (const x of b) c = crcT[(c ^ x) & 255] ^ (c >>> 8); return (c ^ -1) >>> 0; };
  const chunk = (t, d) => {
    const len = Buffer.alloc(4); len.writeUInt32BE(d.length);
    const td = Buffer.concat([Buffer.from(t), d]);
    const c = Buffer.alloc(4); c.writeUInt32BE(crc(td));
    return Buffer.concat([len, td, c]);
  };
  const ihdr = Buffer.alloc(13);
  ihdr.writeUInt32BE(W, 0); ihdr.writeUInt32BE(H, 4); ihdr[8] = 8; ihdr[9] = 2;
  fs.writeFileSync(file, Buffer.concat([Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]), chunk('IHDR', ihdr),
    chunk('IDAT', zlib.deflateSync(raw)), chunk('IEND', Buffer.alloc(0))]));
}

function runScript(m, script) {
  let ok = true;
  for (const raw of script.split(/;|\n/)) {
    const line = raw.trim();
    if (!line) continue;
    const [cmd, ...args] = line.split(/\s+/);
    if (cmd === 'wait') frames(m, +args[0]);
    else if (cmd === 'type') typeText(m, line.slice(5).replace(/\\r/g, '\r'));
    else if (cmd === 'key') hold(m, [args[0].toUpperCase()], 0, +(args[1] || 4));
    else if (cmd === 'joy') {
      let j = 0;
      for (const d of args[0].toUpperCase().split('+')) j |= JOY[d] || 0;
      m.held.both = args.includes('joy1');
      hold(m, [], j, +(args[1] || 4));
    }
    else if (cmd === 'shot') png(m, args[0]);
    else if (cmd === 'text') console.log(screenText(m).join('\n'));
    else if (cmd === 'peek') {
      const a = args[0][0] === '$' ? parseInt(args[0].slice(1), 16) : +args[0], n = +(args[1] || 1);
      console.log(Array.from(m.ram.slice(a, a + n), v => v.toString(16).padStart(2, '0')).join(' '));
    }
    else if (cmd === 'expect') {
      const want = line.slice(7).toUpperCase();
      if (!screenText(m).join('\n').toUpperCase().includes(want)) { console.error('EXPECT FAILED: ' + want); ok = false; }
    }
    else if (cmd === 'pc') console.log('pc=$' + m.pc.toString(16) + (m.jammed ? ' JAMMED' : ''));
    else console.error('unknown command: ' + line);
  }
  return ok;
}

module.exports = { boot, frames, typeText, hold, screenText, png, runScript, Emu };

if (require.main === module) {
  const argv = process.argv.slice(2);
  const file = argv.find(a => !a.startsWith('--') && fs.existsSync(a));
  const opt = n => { const i = argv.indexOf('--' + n); return i >= 0 ? argv[i + 1] : null; };
  if (!file) { console.error('usage: headless.js disk.d64 [--script "..."] [--run basic|none]'); process.exit(2); }
  const m = boot(file, { run: opt('run') || 'basic' });
  process.exit(runScript(m, opt('script') || 'wait 200; text') ? 0 : 1);
}
