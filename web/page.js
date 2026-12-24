// The page around the emulator: screen, sound, keyboard, controllers and saved files.
// Needs c64.js, drive.js and roms.js, and window.PROGRAM from the page itself.
(function () {
'use strict';
const Emu = window.C64Emu, P = window.PROGRAM;
const $ = id => document.getElementById(id);
const STORE = 'c64:' + P.id + ':';

// localStorage can be missing or full (private windows, file:// in some browsers)
const store = {
  get(k) { try { return JSON.parse(localStorage.getItem(STORE + k)); } catch (e) { return null; } },
  set(k, v) { try { localStorage.setItem(STORE + k, JSON.stringify(v)); return true; } catch (e) { return false; } },
  drop(k) { try { localStorage.removeItem(STORE + k); } catch (e) { /* nothing stored */ } },
};

function bytesOf(b64) { return Uint8Array.from(atob(b64), c => c.charCodeAt(0)); }
function b64Of(bytes) { let s = ''; for (const b of bytes) s += String.fromCharCode(b); return btoa(s); }

// ---------------------------------------------------------------- disk and saved files

const original = Emu.unpack(P.disk);
const baseFiles = new Map(filesOf(Emu.Disk(original)));

function filesOf(disk) { return disk.list().map(e => [e.name, { type: e.type, data: b64Of(disk.read(e)) }]); }

// Only what the program changed is kept, so a rebuilt program still gets your saves.
function applySaves(image) {
  const saves = store.get('files');
  if (!saves) return image;
  const disk = Emu.Disk(image);
  for (const name of saves.gone) { const e = disk.find(name); if (e) disk.remove(e); }
  for (const [name, f] of saves.changed) {
    const e = disk.list().find(x => x.name === name);
    if (e) disk.remove(e);
    disk.write(name, f.type, Array.from(bytesOf(f.data)));
  }
  return image;
}

let saveTimer = 0;
function diskChanged() { clearTimeout(saveTimer); saveTimer = setTimeout(saveFiles, 300); }
function saveFiles() {
  clearTimeout(saveTimer); saveTimer = 0;
  const now = new Map(filesOf(drive.disk)), changed = [], gone = [];
  for (const [name, f] of now) {
    const old = baseFiles.get(name);
    if (name !== P.file && (!old || old.data !== f.data)) changed.push([name, f]);
  }
  for (const name of baseFiles.keys()) if (name !== P.file && !now.has(name)) gone.push(name);
  if (!changed.length && !gone.length) store.drop('files');
  else if (!store.set('files', { changed, gone })) say('This browser could not keep your saved files. Use “Disk with your files” before you leave.');
  showSaves(changed.length || gone.length);
}
function showSaves(any) { $('saves').hidden = !any; }
addEventListener('pagehide', () => { if (saveTimer) saveFiles(); });

const drive = Emu.Drive(applySaves(original.slice()), diskChanged);
showSaves(!!store.get('files'));

$('get-saves').addEventListener('click', () => {
  const a = document.createElement('a');
  a.href = URL.createObjectURL(new Blob([drive.disk.image], { type: 'application/octet-stream' }));
  a.download = P.name + '-with-files.d64';
  a.click();
  setTimeout(() => URL.revokeObjectURL(a.href), 10000);
});
$('drop-saves').addEventListener('click', () => {
  if (!confirm('Erase the files this program saved in this browser? This cannot be undone.')) return;
  store.drop('files'); showSaves(false);
  drive.insert(original.slice());
  if (started) boot();
});

// ---------------------------------------------------------------- machine and picture

const roms = {};
for (const k of ['basic', 'kernal', 'chargen']) roms[k] = bytesOf(Emu.roms[k]);
const c64 = Emu.C64(roms, drive);

const RGB = [0x000000, 0xffffff, 0x813338, 0x75cec8, 0x8e3c97, 0x56ac4d, 0x2e2c9b, 0xedf171,
  0x8e5029, 0x553800, 0xc46c71, 0x4a4a4a, 0x7b7b7b, 0xa9ff9f, 0x706deb, 0xb2b2b2];
const canvas = $('screen'), ctx = canvas.getContext('2d');
const picture = ctx.createImageData(Emu.WIDTH, Emu.HEIGHT);
const pixels = new Uint32Array(picture.data.buffer);
const ABGR = RGB.map(c => (0xff000000 | (c & 255) << 16 | (c & 0xff00) | c >> 16) >>> 0);
function paint() {
  const fb = c64.fb;
  for (let i = 0; i < fb.length; i++) pixels[i] = ABGR[fb[i]];
  ctx.putImageData(picture, 0, 0);
}

// ---------------------------------------------------------------- sound

let audio = null, gain = null, playAt = 0, muted = !!store.get('muted');
function startSound() {
  if (!audio) {
    const AC = window.AudioContext || window.webkitAudioContext;
    if (!AC) return;
    audio = new AC();
    gain = audio.createGain(); gain.connect(audio.destination);
    gain.gain.value = muted ? 0 : 1;
    c64.sid.setRate(audio.sampleRate);
  }
  if (audio.state === 'suspended') audio.resume();
}
function playSamples(fast) {
  const s = c64.sid.take();
  if (!audio || audio.state !== 'running' || fast || !s.length) return;
  if (playAt < audio.currentTime) playAt = audio.currentTime + 0.05;
  if (playAt > audio.currentTime + 0.3) return; // too far ahead, let it catch up
  const b = audio.createBuffer(1, s.length, audio.sampleRate);
  b.copyToChannel(s, 0);
  const src = audio.createBufferSource();
  src.buffer = b; src.connect(gain); src.start(playAt);
  playAt += b.duration;
}

// ---------------------------------------------------------------- C64 keys

// column by column, as the keyboard matrix is wired
const MATRIX = [
  ['DEL', 'RETURN', 'RIGHT', 'F7', 'F1', 'F3', 'F5', 'DOWN'],
  ['3', 'W', 'A', '4', 'Z', 'S', 'E', 'SHIFT'],
  ['5', 'R', 'D', '6', 'C', 'F', 'T', 'X'],
  ['7', 'Y', 'G', '8', 'B', 'H', 'U', 'V'],
  ['9', 'I', 'J', '0', 'M', 'K', 'O', 'N'],
  ['+', 'P', 'L', '-', '.', ':', '@', ','],
  ['£', '*', ';', 'HOME', 'RSHIFT', '=', '↑', '/'],
  ['1', '←', 'CTRL', '2', 'SPACE', 'C=', 'Q', 'STOP'],
];
const WHERE = {};
MATRIX.forEach((rows, c) => rows.forEach((k, r) => { WHERE[k] = [c, r]; }));
// keys made with SHIFT
const SHIFTED = { UP: 'DOWN', LEFT: 'RIGHT', INST: 'DEL', CLR: 'HOME', F2: 'F1', F4: 'F3', F6: 'F5', F8: 'F7',
  '!': '1', '"': '2', '#': '3', '$': '4', '%': '5', '&': '6', "'": '7', '(': '8', ')': '9',
  '[': ':', ']': ';', '<': ',', '>': '.', '?': '/' };
const JOY = { 'JOY UP': 1, 'JOY DOWN': 2, 'JOY LEFT': 4, 'JOY RIGHT': 8, 'JOY FIRE': 16 };
const MODIFIER = new Set(['SHIFT', 'RSHIFT', 'CTRL', 'C=']);
const MIN_FRAMES = 3; // the C64 looks at its keyboard once a frame, so short taps are stretched

const held = new Map(); // source -> { keys, port, plain, since, order, released }
let order = 0;

function press(source, keys, opt) {
  if (held.has(source) && !held.get(source).released) return;
  held.set(source, Object.assign({ keys, port: 2, since: c64.frames, order: ++order, released: false }, opt));
}
function release(source) { const h = held.get(source); if (h) h.released = true; }
function releaseAll(prefix) { for (const [s, h] of held) if (!prefix || s.startsWith(prefix)) h.released = true; }

// works out the keyboard matrix and joysticks for the next frame
function applyKeys() {
  const m = c64.keys, joy = c64.joy;
  m.fill(0); joy[1] = joy[2] = 0;
  let newest = null, shift = false, plain = false;
  for (const [s, h] of held) {
    if (h.released && c64.frames - h.since >= MIN_FRAMES) { held.delete(s); continue; }
    for (const k of h.keys) if (!JOY[k] && !MODIFIER.has(k) && k !== 'RESTORE' && (!newest || h.order > newest.order)) newest = h;
  }
  let restore = false;
  for (const h of held.values()) for (const k of h.keys) {
    if (JOY[k]) { joy[h.port] |= JOY[k]; continue; }
    if (k === 'RESTORE') { restore = true; continue; }
    // the Kernal cannot tell two keys apart, so the newest one counts,
    // except in programs that read the keyboard themselves
    if (h !== newest && !MODIFIER.has(k) && !P.chords) continue;
    const base = SHIFTED[k];
    if (base) shift = true; else if (h === newest && h.plain) plain = true;
    const w = WHERE[base || k];
    if (w) m[w[0]] |= 1 << w[1];
  }
  if (shift) m[1] |= 0x80;
  if (plain) { m[1] &= 0x7f; m[6] &= 0xef; }
  c64.setRestore(restore);
}

// ---------------------------------------------------------------- your keyboard

const SPECIAL = { Enter: 'RETURN', Backspace: 'DEL', Delete: 'DEL', Insert: 'INST', Home: 'HOME', Escape: 'STOP',
  ' ': 'SPACE', ArrowUp: 'UP', ArrowDown: 'DOWN', ArrowLeft: 'LEFT', ArrowRight: 'RIGHT', Control: 'CTRL', Alt: 'C=',
  PageUp: 'RESTORE', '`': '←', '^': '↑', '\\': '£', F1: 'F1', F2: 'F2', F3: 'F3', F4: 'F4', F5: 'F5', F6: 'F6', F7: 'F7', F8: 'F8' };
const ARROWS = { ArrowUp: 'JOY UP', ArrowDown: 'JOY DOWN', ArrowLeft: 'JOY LEFT', ArrowRight: 'JOY RIGHT' };

function fromKeyboard(e) {
  if (P.joystick && ARROWS[e.key]) return { keys: [ARROWS[e.key]] };
  if (P.joystick && e.key === ' ') return { keys: ['SPACE', 'JOY FIRE'] };
  if (e.key === 'Shift') return { keys: ['SHIFT'] };
  if (SPECIAL[e.key]) return { keys: [SPECIAL[e.key]] };
  if (e.key.length !== 1) return null;
  const k = e.key.toUpperCase();
  if (/[A-Z]/.test(k)) return { keys: [k] };
  if (SHIFTED[k]) return { keys: [k] };
  // a symbol that takes SHIFT on your keyboard may not take it on a C64
  return WHERE[k] ? { keys: [k], plain: true } : null;
}

const inForm = t => t instanceof Element && t.matches('input,select,textarea');
const onControl = (t, key) => t instanceof Element && (key === ' ' || key === 'Enter') && t.matches('button,a,summary');

addEventListener('keydown', e => {
  if (!started || paused || inForm(e.target) || onControl(e.target, e.key) || e.isComposing) return;
  if (e.metaKey || (e.ctrlKey && e.key !== 'Control')) return; // browser shortcuts
  const k = fromKeyboard(e);
  if (!k) return;
  e.preventDefault();
  startSound();
  if (!e.repeat) press('key:' + e.code, k.keys, { plain: k.plain });
});
addEventListener('keyup', e => release('key:' + e.code));
addEventListener('blur', () => releaseAll());

// ---------------------------------------------------------------- on-screen keyboard

const ROWS = [
  ['←', '1', '2', '3', '4', '5', '6', '7', '8', '9', '0', '+', '-', '£', 'HOME', 'DEL', 'F1'],
  ['CTRL', 'Q', 'W', 'E', 'R', 'T', 'Y', 'U', 'I', 'O', 'P', '@', '*', '↑', 'RESTORE', 'F3'],
  ['STOP', 'A', 'S', 'D', 'F', 'G', 'H', 'J', 'K', 'L', ':', ';', '=', 'RETURN', 'F5'],
  ['C=', 'SHIFT', 'Z', 'X', 'C', 'V', 'B', 'N', 'M', ',', '.', '/', 'UP', 'DOWN', 'LEFT', 'RIGHT', 'F7'],
  ['SPACE'],
];
const FACE = { UP: '▲', DOWN: '▼', LEFT: '◀', RIGHT: '▶' };
const SAY = { UP: 'Cursor up', DOWN: 'Cursor down', LEFT: 'Cursor left', RIGHT: 'Cursor right', '←': 'Left arrow character',
  '↑': 'Up arrow character', '£': 'Pound', 'C=': 'Commodore', DEL: 'Delete', STOP: 'Run/Stop' };
const EXTRA = new Set(['F1', 'F3', 'F5', 'F7', 'HOME', 'RESTORE', '£', '↑', '←', 'C=']);
const board = $('keyboard'), keyEls = [];
let cursor = null, stickyShift = false;

for (const row of ROWS) {
  const div = document.createElement('div');
  div.className = 'row';
  for (const k of row) {
    const b = document.createElement('button');
    b.type = 'button'; b.tabIndex = -1; b.dataset.k = k;
    b.textContent = FACE[k] || k;
    if (EXTRA.has(k)) b.classList.add('extra'); // left out on narrow screens
    if (SAY[k]) b.setAttribute('aria-label', SAY[k]);
    if (k.length > 2 && !FACE[k]) b.classList.add('wide');
    b.addEventListener('pointerdown', e => {
      e.preventDefault(); b.setPointerCapture(e.pointerId);
      startSound(); if (!started) boot();
      boardPress('touch' + e.pointerId, k);
    });
    for (const t of ['pointerup', 'pointercancel']) b.addEventListener(t, e => release('board:touch' + e.pointerId));
    div.append(b); keyEls.push(b);
  }
  board.append(div);
}
function boardPress(source, k) {
  if (k === 'SHIFT') { setShift(!stickyShift); return; }
  press('board:' + source, stickyShift ? ['SHIFT', k] : [k]);
  setShift(false);
}
function setShift(on) {
  stickyShift = on;
  board.querySelector('[data-k=SHIFT]').classList.toggle('on', on);
}
function setCursor(el) {
  if (cursor) cursor.classList.remove('cursor');
  cursor = el;
  if (el) { el.classList.add('cursor'); el.scrollIntoView({ block: 'nearest', inline: 'nearest' }); }
}
// moves the controller's cursor to the nearest key that way, wrapping at the edges
function moveCursor(dx, dy) {
  const mid = el => { const r = el.getBoundingClientRect(); return [r.left + r.width / 2, r.top + r.height / 2]; };
  const visible = row => [...row.children].filter(el => el.offsetWidth);
  const x = mid(cursor)[0];
  if (dx) {
    const row = visible(cursor.parentNode);
    setCursor(row[(row.indexOf(cursor) + dx + row.length) % row.length]);
    return;
  }
  const rows = [...board.children], i = rows.indexOf(cursor.parentNode);
  const row = visible(rows[(i + dy + rows.length) % rows.length]);
  const wanted = cursor.parentNode === rows[4] && lastX !== null ? lastX : x;
  lastX = wanted;
  setCursor(row.reduce((a, b) => (Math.abs(mid(b)[0] - wanted) < Math.abs(mid(a)[0] - wanted) ? b : a)));
}
let lastX = null;

let boardOpen = false;
function showBoard(on) {
  boardOpen = on;
  board.hidden = !on;
  $('keys').setAttribute('aria-pressed', on);
  if (!on) { typing = false; releaseAll('board:'); }
  showMode();
}

// ---------------------------------------------------------------- controllers

const BUTTONS = [ // [name used in PROGRAM.pad, label, standard mapping index]
  ['up', 'D-pad or stick up', 12], ['down', 'D-pad or stick down', 13],
  ['left', 'D-pad or stick left', 14], ['right', 'D-pad or stick right', 15],
  ['a', 'A (Cross)', 0], ['b', 'B (Circle)', 1], ['x', 'X (Square)', 2], ['y', 'Y (Triangle)', 3],
  ['lb', 'Left bumper', 4], ['rb', 'Right bumper', 5], ['lt', 'Left trigger', 6], ['rt', 'Right trigger', 7],
  ['start', 'Start', 9]];
const SWITCH = 8; // Back / Select / Share: typing on or off
let binds = Object.assign({}, P.pad, store.get('pad'));
let typing = false;       // true: the controller works the on-screen keyboard
const before = new Map(); // what each controller held last time
let repeatAt = 0;

function readPad(g) {
  const s = {};
  for (const [n, , i] of BUTTONS) { const b = g.buttons[i]; s[n] = !!b && (b.pressed || b.value > 0.4); }
  const x = g.axes[0] || 0, y = g.axes[1] || 0;
  if (x < -0.5) s.left = true; if (x > 0.5) s.right = true;
  if (y < -0.5) s.up = true; if (y > 0.5) s.down = true;
  s.switch = !!(g.buttons[SWITCH] && g.buttons[SWITCH].pressed);
  return s;
}

function setTyping(on) {
  typing = on;
  releaseAll('pad');
  if (on) {
    if (!boardOpen) showBoard(true);
    if (!cursor) setCursor(board.querySelector(`[data-k="${CSS.escape(P.first || 'RETURN')}"]`));
  } else setCursor(null);
  showMode();
}
function showMode() {
  const any = before.size > 0;
  $('pad-state').textContent = !any ? 'No controller seen yet. Plug one in and press a button on it.'
    : typing ? 'Controller connected: it is working the on-screen keyboard. Press Back (Select, Share) to play directly.'
      : 'Controller connected: buttons work as listed. Press Back (Select, Share) to type with it.';
}

function pollPads(now) {
  let pads = [];
  try { pads = [...navigator.getGamepads()].filter(g => g && g.connected); } catch (e) { return; }
  for (const i of before.keys()) if (!pads.some(g => g.index === i)) { before.delete(i); releaseAll('pad' + i + ':'); showMode(); }
  pads.forEach((g, player) => {
    const s = readPad(g), id = 'pad' + g.index + ':';
    let was = before.get(g.index);
    before.set(g.index, s);
    if (!was) { was = s; if (P.typing && !started) typing = true; showMode(); }
    const hit = n => s[n] && !was[n];
    if (!started) { if (BUTTONS.some(([n]) => hit(n))) { startSound(); boot(); } return; }
    if (paused) { if (hit('start')) setPaused(false); return; }
    if (hit('switch')) { setTyping(!typing); return; }
    if (typing) { typeWithPad(s, was, hit, id, now); return; }
    // a second controller is the joystick in port 1
    const second = player > 0 && P.joystick;
    for (const [n] of BUTTONS) {
      const k = second ? { up: 'JOY UP', down: 'JOY DOWN', left: 'JOY LEFT', right: 'JOY RIGHT', a: 'JOY FIRE' }[n] : binds[n];
      if (hit(n) && k) press(id + n, [k], { port: second ? 1 : 2 });
      if (!s[n] && was[n]) release(id + n);
    }
  });
}

function typeWithPad(s, was, hit, id, now) {
  if (!cursor) setTyping(true);
  const dx = (s.right ? 1 : 0) - (s.left ? 1 : 0), dy = (s.down ? 1 : 0) - (s.up ? 1 : 0);
  if (dx || dy) {
    const fresh = hit('left') || hit('right') || hit('up') || hit('down');
    if (fresh || now >= repeatAt) {
      if (dx) lastX = null;
      moveCursor(dx, dx ? 0 : dy);
      repeatAt = now + (fresh ? 380 : 110);
    }
  }
  if (hit('a')) boardPress(id + 'a', cursor.dataset.k);
  if (hit('y')) setShift(!stickyShift);
  for (const [n, k] of [['b', 'DEL'], ['x', 'SPACE'], ['start', 'RETURN']]) if (hit(n)) press('board:' + id + n, [k]);
  for (const n of ['a', 'b', 'x', 'start']) if (!s[n] && was[n]) release('board:' + id + n);
}

// the table of buttons, each with a menu to change it
const NAMES = { UP: 'Cursor up', DOWN: 'Cursor down', LEFT: 'Cursor left', RIGHT: 'Cursor right', SPACE: 'Space', RETURN: 'Return',
  STOP: 'Run/Stop', DEL: 'Delete', 'JOY UP': 'Joystick up', 'JOY DOWN': 'Joystick down', 'JOY LEFT': 'Joystick left',
  'JOY RIGHT': 'Joystick right', 'JOY FIRE': 'Joystick fire' };
const CHOICES = ['', ...Object.keys(JOY), 'UP', 'DOWN', 'LEFT', 'RIGHT', 'SPACE', 'RETURN',
  ...'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789', 'F1', 'F3', 'F5', 'F7', 'STOP', 'DEL', 'HOME', 'SHIFT', 'CTRL', 'C=',
  '+', '-', '*', '/', '=', '.', ',', ':', ';', '@', '£', '←', '↑'];
function showBinds() {
  $('binds').replaceChildren(...BUTTONS.map(([n, label]) => {
    const tr = document.createElement('tr'), th = document.createElement('th'), td = document.createElement('td');
    const sel = document.createElement('select');
    th.scope = 'row'; th.textContent = label;
    sel.setAttribute('aria-label', label);
    for (const k of CHOICES) sel.add(new Option(k ? NAMES[k] || k : 'Nothing', k, false, k === (binds[n] || '')));
    sel.addEventListener('change', () => {
      binds[n] = sel.value; releaseAll('pad'); store.set('pad', binds); $('pad-reset').hidden = false;
    });
    td.append(sel); tr.append(th, td);
    return tr;
  }));
  $('pad-reset').hidden = !store.get('pad');
}
$('pad-reset').addEventListener('click', () => { store.drop('pad'); binds = Object.assign({}, P.pad); showBinds(); });

// ---------------------------------------------------------------- running

let started = false, paused = false, fast = false, booting = null, last = 0, owed = 0;

// Switches the machine on and types LOAD and RUN, at full speed. The wait before RUN
// varies a little so that games do not deal the same cards every time.
function* bootSteps() {
  const wait = function* (test, max) { for (let i = 0; i < max && !test(); i++) yield; };
  const type = function* (s) {
    let codes = Array.from(s, c => c.charCodeAt(0));
    while (codes.length) { codes = codes.slice(c64.type(codes)); yield; }
    yield* wait(() => c64.ram[0xc6] === 0, 100);
  };
  c64.reset();
  yield; yield;
  yield* wait(() => c64.atPrompt, 400);
  yield* type('LOAD"' + P.file + '",8,1\r');
  for (let i = 0; i < 3; i++) yield;
  yield* wait(() => c64.atPrompt, 3000);
  for (let i = Math.random() * 60; i > 0; i--) yield;
  yield* type('RUN\r');
}

function boot() {
  started = true;
  releaseAll(); held.clear();
  setPaused(false);
  $('play').hidden = true;
  $('loading').hidden = false;
  booting = bootSteps();
  canvas.focus({ preventScroll: true });
}

function loop(now) {
  requestAnimationFrame(loop);
  pollPads(now);
  const dt = Math.min(now - last, 100); last = now;
  if (!started || paused) return;
  const end = performance.now() + 12;
  let drawn = false;
  if (booting) {
    applyKeys();
    while (booting && performance.now() < end) {
      if (booting.next().done) { booting = null; $('loading').hidden = true; owed = 0; } else c64.frame();
    }
    c64.sid.take();
    drawn = true;
  } else if (fast) {
    do { applyKeys(); c64.frame(); c64.sid.take(); } while (performance.now() < end);
    drawn = true;
  } else {
    owed = Math.min(owed + dt * Emu.FPS / 1000, 5);
    while (owed >= 1) { owed--; applyKeys(); c64.frame(); drawn = true; }
    if (drawn) playSamples();
  }
  if (drawn) paint();
}

function setPaused(on) {
  paused = on;
  $('pause').setAttribute('aria-pressed', on);
  $('pause').textContent = on ? 'Resume' : 'Pause';
  $('paused').hidden = !on;
  releaseAll();
}
function say(msg) { $('note').textContent = msg; }

function onClick(id, f) {
  $(id).addEventListener('click', e => {
    startSound(); f();
    // after a mouse click the keyboard belongs to the C64 again
    if (e.detail && started) canvas.focus({ preventScroll: true });
  });
}
onClick('play', boot);
onClick('pause', () => { if (started) setPaused(!paused); });
onClick('fast', () => { fast = !fast; $('fast').setAttribute('aria-pressed', fast); });
onClick('reset', () => { drive.reset(); boot(); });
onClick('mute', () => {
  muted = !muted; store.set('muted', muted); showMute();
  if (gain) gain.gain.value = muted ? 0 : 1;
});
onClick('keys', () => showBoard(!boardOpen));
onClick('full', () => {
  const box = $('stage');
  if (document.fullscreenElement) document.exitFullscreen();
  else if (box.requestFullscreen) box.requestFullscreen().catch(() => say('This browser did not allow full screen.'));
});
function showMute() { $('mute').setAttribute('aria-pressed', muted); $('mute').textContent = muted ? 'Sound is off' : 'Sound is on'; }
if (!document.fullscreenEnabled) $('full').hidden = true;

showMute(); showBinds(); showMode();
paint();
requestAnimationFrame(t => { last = t; loop(t); });

window.C64Page = { c64, drive, held }; // for the console
})();
