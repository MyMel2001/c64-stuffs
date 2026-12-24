#!/usr/bin/env node
// Runs every case of a tool test plan (engine/py/toolspecs.py --plan) in the headless C64 emulator.
//   node engine/js/toolcheck.js plan.json builddir [name ...]
// For each tool the disk builddir/<name>/<name>.d64 is booted. A case changes the inputs that differ from
// their defaults (press the number, type the value, RETURN) and waits until the screen holds the
// expected strings. Prints one line per tool and a summary, exits 1 if anything failed.
'use strict';
const path = require('path');
const h = require(path.join(__dirname, '../../web/headless.js'));
const plan = require(path.resolve(process.argv[2]));
const dir = process.argv[3];
const only = process.argv.slice(4);
const norm = s => s.split(/\s+/).filter(Boolean).join(' ');
const sq = s => s.replace(/\s+/g, '');
// the screen rows with the spaces taken out, remembering where a space or the end of a row was
const prep = rows => {
  let chars = '';
  const gap = [];
  for (const row of rows) {
    for (const ch of row) {
      if (ch === ' ') { if (chars.length) gap[chars.length - 1] = true; } else { chars += ch; gap[chars.length - 1] = false; }
    }
    if (chars.length) gap[chars.length - 1] = true;
  }
  return { chars, gap };
};
// the expected text (spaces ignored) is on the screen, and a number in it does not go on into more digits
const has = (rows, e) => {
  const { chars, gap } = prep(rows), x = sq(e);
  let i = -1;
  while ((i = chars.indexOf(x, i + 1)) >= 0) {
    const end = i + x.length - 1;
    if (!/[0-9]$/.test(x) || gap[end] || end === chars.length - 1 || !/[0-9.E]/.test(chars[end + 1])) return true;
  }
  return false;
};
let bad = 0, n = 0;
async function waitFor(m, fn, max = 60) {
  for (let w = 0; w < max; w++) {
    h.frames(m, 10);
    if (fn(norm(h.screenText(m).join(' ')))) return true;
  }
  return false;
}
(async () => {
for (const t of plan) {
  if (only.length && !only.includes(t.name)) continue;
  n++;
  const m = h.boot(path.join(dir, t.name, t.name + '.d64'));
  h.frames(m, 200);
  let cur = t.inputs.map(i => i.default);
  const fails = [];
  for (let ci = 0; ci < t.cases.length; ci++) {
    const c = t.cases[ci];
    for (let i = 0; i < c.values.length; i++) {
      if (c.values[i] === cur[i]) continue;
      await waitFor(m, tx => tx.includes('EDIT S=SAVE'));
      h.typeText(m, String(i + 1));
      await waitFor(m, () => norm(h.screenText(m).slice(19).join(' ')).includes(t.inputs[i].label + '? '));
      h.typeText(m, String(c.values[i]) + '\r');
      const shownLine = (i + 1) + ') ' + t.inputs[i].label + ': ' + c.values[i];
      await waitFor(m, tx => (tx.includes(shownLine) && tx.includes('EDIT S=SAVE')) || tx.includes('PRESS A KEY'), 250);
      cur[i] = c.values[i];
    }
    let ok = false, text = '';
    for (let w = 0; w < 240 && !ok; w++) {
      h.frames(m, 15);
      text = norm(h.screenText(m).join(' '));
      ok = c.expect.every(e => has(h.screenText(m), e));
    }
    if (!ok) fails.push({ case: ci, values: c.values, missing: c.expect.filter(e => !has(h.screenText(m), e)), screen: h.screenText(m).filter(Boolean).join(' | ') });
  }
  if (fails.length) {
    bad++;
    console.log('FAIL', t.name);
    for (const f of fails) console.log('   case', f.case, JSON.stringify(f.values), 'missing', JSON.stringify(f.missing), '\n   screen:', f.screen.slice(0, 600));
  } else console.log('ok  ', t.name);
}
console.log(n - bad + '/' + n + ' tools passed');
process.exit(bad ? 1 : 0);
})();
