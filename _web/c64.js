// A small Commodore 64 emulator: 6510, VIC-II (PAL), SID, two CIAs and a disk drive.
//
// The CPU drives everything: each memory access is one clock cycle, and each cycle moves
// the VIC-II, CIAs and SID on by one. That makes bad lines, sprites and raster interrupts
// take the time they take on the real machine.
//
// The disk drive is not emulated as hardware. The Kernal's serial bus routines are trapped
// and answered by Drive (drive.js), so loading is instant.
//
// No DOM in here: page.js draws the frame buffer and plays the samples.
(function (root) {
'use strict';

// ---------------------------------------------------------------- opcode tables

const NAMES = (
  'BRK ORA KIL SLO NOP ORA ASL SLO PHP ORA ASL ANC NOP ORA ASL SLO ' +
  'BPL ORA KIL SLO NOP ORA ASL SLO CLC ORA NOP SLO NOP ORA ASL SLO ' +
  'JSR AND KIL RLA BIT AND ROL RLA PLP AND ROL ANC BIT AND ROL RLA ' +
  'BMI AND KIL RLA NOP AND ROL RLA SEC AND NOP RLA NOP AND ROL RLA ' +
  'RTI EOR KIL SRE NOP EOR LSR SRE PHA EOR LSR ALR JMP EOR LSR SRE ' +
  'BVC EOR KIL SRE NOP EOR LSR SRE CLI EOR NOP SRE NOP EOR LSR SRE ' +
  'RTS ADC KIL RRA NOP ADC ROR RRA PLA ADC ROR ARR JMI ADC ROR RRA ' +
  'BVS ADC KIL RRA NOP ADC ROR RRA SEI ADC NOP RRA NOP ADC ROR RRA ' +
  'NOP STA NOP SAX STY STA STX SAX DEY NOP TXA XAA STY STA STX SAX ' +
  'BCC STA KIL AHX STY STA STX SAX TYA STA TXS TAS SHY STA SHX AHX ' +
  'LDY LDA LDX LAX LDY LDA LDX LAX TAY LDA TAX LAX LDY LDA LDX LAX ' +
  'BCS LDA KIL LAX LDY LDA LDX LAX CLV LDA TSX LAS LDY LDA LDX LAX ' +
  'CPY CMP NOP DCP CPY CMP DEC DCP INY CMP DEX SBX CPY CMP DEC DCP ' +
  'BNE CMP KIL DCP NOP CMP DEC DCP CLD CMP NOP DCP NOP CMP DEC DCP ' +
  'CPX SBC NOP ISC CPX SBC INC ISC INX SBC NOP SBC CPX SBC INC ISC ' +
  'BEQ SBC KIL ISC NOP SBC INC ISC SED SBC NOP ISC NOP SBC INC ISC').split(' ');

const IMP = 0, ACC = 1, IMM = 2, ZP = 3, ZPX = 4, ZPY = 5, ABS = 6, ABX = 7, ABY = 8,
      IZX = 9, IZY = 10, REL = 11, OTHER = 12;
const READ = 0, WRITE = 1, RMW = 2;

const OP_LIST = 'ORA AND EOR ADC SBC CMP CPX CPY LDA LDX LDY LAX BIT NOP ANC ALR ARR SBX XAA LAS STA STX STY SAX AHX SHX SHY TAS ASL LSR ROL ROR INC DEC SLO RLA SRE RRA DCP ISC ' +
  'BRK JSR RTI RTS JMP JMI PHP PLP PHA PLA CLC SEC CLI SEI CLV CLD SED DEX DEY INX INY TAX TAY TXA TYA TXS TSX BPL BMI BVC BVS BCC BCS BNE BEQ KIL';
const OPS = {};
OP_LIST.split(' ').forEach((n, i) => { OPS[n] = i; });
// the same numbers as constants, for the switch in step()
const OPS_ORA = 0, OPS_AND = 1, OPS_EOR = 2, OPS_ADC = 3, OPS_SBC = 4, OPS_CMP = 5, OPS_CPX = 6, OPS_CPY = 7,
  OPS_LDA = 8, OPS_LDX = 9, OPS_LDY = 10, OPS_LAX = 11, OPS_BIT = 12, OPS_NOP = 13, OPS_ANC = 14, OPS_ALR = 15,
  OPS_ARR = 16, OPS_SBX = 17, OPS_XAA = 18, OPS_LAS = 19, OPS_STA = 20, OPS_STX = 21, OPS_STY = 22, OPS_SAX = 23,
  OPS_AHX = 24, OPS_SHX = 25, OPS_SHY = 26, OPS_TAS = 27, OPS_ASL = 28, OPS_LSR = 29, OPS_ROL = 30, OPS_ROR = 31,
  OPS_INC = 32, OPS_DEC = 33, OPS_SLO = 34, OPS_RLA = 35, OPS_SRE = 36, OPS_RRA = 37, OPS_DCP = 38, OPS_ISC = 39,
  OPS_BRK = 40, OPS_JSR = 41, OPS_RTI = 42, OPS_RTS = 43, OPS_JMP = 44, OPS_JMI = 45, OPS_PHP = 46, OPS_PLP = 47,
  OPS_PHA = 48, OPS_PLA = 49, OPS_CLC = 50, OPS_SEC = 51, OPS_CLI = 52, OPS_SEI = 53, OPS_CLV = 54, OPS_CLD = 55,
  OPS_SED = 56, OPS_DEX = 57, OPS_DEY = 58, OPS_INX = 59, OPS_INY = 60, OPS_TAX = 61, OPS_TAY = 62, OPS_TXA = 63,
  OPS_TYA = 64, OPS_TXS = 65, OPS_TSX = 66, OPS_BPL = 67, OPS_BMI = 68, OPS_BVC = 69, OPS_BVS = 70, OPS_BCC = 71,
  OPS_BCS = 72, OPS_BNE = 73, OPS_BEQ = 74, OPS_KIL = 75;

const opOf = new Uint8Array(256), modeOf = new Uint8Array(256), kindOf = new Uint8Array(256);
for (let i = 0; i < 256; i++) {
  const n = NAMES[i], lo = i & 0x1f;
  let m;
  if (lo === 0x10) m = REL;
  else if (lo === 0x01 || lo === 0x03) m = IZX;
  else if (lo === 0x11 || lo === 0x13) m = IZY;
  else if (lo >= 0x04 && lo <= 0x07) m = ZP;
  else if (lo >= 0x14 && lo <= 0x17) m = (i === 0x96 || i === 0x97 || i === 0xb6 || i === 0xb7) ? ZPY : ZPX;
  else if (lo === 0x09 || lo === 0x0b) m = IMM;
  else if (lo === 0x19 || lo === 0x1b) m = ABY;
  else if (lo >= 0x0c && lo <= 0x0f) m = ABS;
  else if (lo >= 0x1c) m = (i === 0x9e || i === 0x9f || i === 0xbe || i === 0xbf) ? ABY : ABX;
  else if ((lo === 0x00 || lo === 0x02) && i >= 0x80) m = IMM;
  else if (i === 0x0a || i === 0x2a || i === 0x4a || i === 0x6a) m = ACC;
  else m = IMP;
  if ('BRK JSR RTI RTS JMP JMI PHP PLP PHA PLA KIL'.split(' ').includes(n)) m = OTHER;
  opOf[i] = OPS[n]; modeOf[i] = m;
  kindOf[i] = /^(STA|STX|STY|SAX|AHX|SHX|SHY|TAS)$/.test(n) ? WRITE
    : /^(ASL|LSR|ROL|ROR|INC|DEC|SLO|RLA|SRE|RRA|DCP|ISC)$/.test(n) ? RMW : READ;
}

// ---------------------------------------------------------------- CIA

const START_DELAY = 1;

function makeCia() {
  return {
    pra: 0, prb: 0, ddra: 0, ddrb: 0, ta: 0xffff, tb: 0xffff, la: 0xffff, lb: 0xffff,
    cra: 0, crb: 0, waitA: 0, waitB: 0, icr: 0, mask: 0, int: false,
    tod: [0, 0, 0, 1], alarm: [0, 0, 0, 0], latch: null, todRun: false, todCyc: 0,
  };
}

function ciaRaise(c, bits) {
  c.icr |= bits;
  if (c.icr & c.mask & 31) c.int = true;
}

function ciaTick(c) {
  let under = false;
  if (c.waitA) c.waitA--;
  else if ((c.cra & 0x21) === 1) {
    if (c.ta === 0) {
      c.ta = c.la; under = true;
      if (c.cra & 8) c.cra &= 0xfe;
      ciaRaise(c, 1);
    } else c.ta--;
  }
  if (c.waitB) c.waitB--;
  else if (c.crb & 1) {
    const src = c.crb & 0x60;
    if (src === 0 || (src >= 0x40 && under)) {
      if (c.tb === 0) {
        c.tb = c.lb;
        if (c.crb & 8) c.crb &= 0xfe;
        ciaRaise(c, 2);
      } else c.tb--;
    }
  }
}

function bcdInc(v) { return (v & 15) === 9 ? (v & 0xf0) + 16 : v + 1; }

// time of day clock: tenths, seconds, minutes, hours (bit 7 = PM), all BCD
function todTick(c) {
  if (!c.todRun) return;
  const t = c.tod;
  t[0] = (t[0] + 1) & 15;
  if (t[0] >= 10) {
    t[0] = 0; t[1] = bcdInc(t[1]);
    if (t[1] >= 0x60) {
      t[1] = 0; t[2] = bcdInc(t[2]);
      if (t[2] >= 0x60) {
        t[2] = 0;
        let h = t[3] & 0x1f, pm = t[3] & 0x80;
        if (h === 0x11) { h = 0x12; pm ^= 0x80; } else if (h === 0x12) h = 1; else h = bcdInc(h);
        t[3] = h | pm;
      }
    }
  }
  const a = c.alarm;
  if (a[0] === t[0] && a[1] === t[1] && a[2] === t[2] && a[3] === t[3]) ciaRaise(c, 4);
}

// ---------------------------------------------------------------- SID

const RATE = [9, 32, 63, 95, 149, 220, 267, 313, 392, 977, 1954, 3126, 3907, 11720, 19532, 31251];
const SID_STEP = 8; // cycles per step

function makeSid(clock) {
  const reg = new Uint8Array(32);
  const v = [0, 1, 2].map(() => ({
    acc: 0, freq: 0, pw: 0, ctl: 0, ad: 0, sr: 0, lfsr: 0x7ffff8, rise: false,
    env: 0, state: 2, rc: 0, ec: 0, hold: true, out: 0,
  }));
  let done = 0, rate = 44100, want = 0, sum = 0, n = 0;
  let low = 0, band = 0, dcIn = 0, dcOut = 0;
  let buf = new Float32Array(16384), len = 0;

  function envStep(o) {
    if (o.state === 0) {
      o.ec = 0;
      o.env = (o.env + 1) & 255; o.hold = false;
      if (o.env === 255) o.state = 1;
      return;
    }
    const e = o.env;
    const div = e > 93 ? 1 : e > 54 ? 2 : e > 26 ? 4 : e > 14 ? 8 : e > 6 ? 16 : 30;
    if (++o.ec < div) return;
    o.ec = 0;
    if (o.hold) return;
    if (o.state === 1) { if (e !== (o.sr >> 4) * 17) o.env = (e - 1) & 255; }
    else o.env = (e - 1) & 255;
    if (o.env === 0) o.hold = true;
  }

  function wave(o, mod) {
    const w = o.ctl >> 4;
    if (!w) return o.out;
    let r = 0xfff;
    if (w & 1) {
      const msb = (o.ctl & 4 ? o.acc ^ mod.acc : o.acc) & 0x800000;
      r &= ((msb ? ~o.acc : o.acc) >> 11) & 0xffe;
    }
    if (w & 2) r &= o.acc >> 12;
    if (w & 4) r &= (o.ctl & 8) || (o.acc >> 12) >= o.pw ? 0xfff : 0;
    if (w & 8) {
      const s = o.lfsr;
      r &= ((s >> 9) & 0x800) | ((s >> 8) & 0x400) | ((s >> 5) & 0x200) | ((s >> 3) & 0x100) |
           ((s >> 2) & 0x80) | ((s << 1) & 0x40) | ((s << 3) & 0x20) | ((s << 4) & 0x10);
    }
    o.out = r;
    return r;
  }

  function step() {
    for (let i = 0; i < 3; i++) {
      const o = v[i];
      if (o.ctl & 8) { o.acc = 0; o.rise = false; }
      else {
        const old = o.acc, next = old + o.freq * SID_STEP;
        // the noise register shifts each time bit 19 goes high
        let shifts = ((next + 0x80000) >> 20) - ((old + 0x80000) >> 20);
        while (shifts-- > 0) o.lfsr = ((o.lfsr << 1) | (((o.lfsr >> 22) ^ (o.lfsr >> 17)) & 1)) & 0x7fffff;
        o.acc = next & 0xffffff;
        o.rise = !(old & 0x800000) && !!(next & 0x800000);
      }
      const p = RATE[o.state === 0 ? o.ad >> 4 : o.state === 1 ? o.ad & 15 : o.sr & 15];
      const before = o.rc;
      o.rc += SID_STEP;
      if (before < p && o.rc >= p) { o.rc -= p; envStep(o); }
      else if (o.rc >= 0x8000) o.rc -= 0x8000;
    }
    for (let i = 0; i < 3; i++) if ((v[i].ctl & 2) && v[(i + 2) % 3].rise) v[i].acc = 0;
    let filt = 0, dry = 0;
    const route = reg[23], mode = reg[24];
    for (let i = 0; i < 3; i++) {
      const s = (wave(v[i], v[(i + 2) % 3]) - 2048) * v[i].env / 522240; // -1..1
      if (route & (1 << i)) filt += s; else if (i < 2 || !(mode & 0x80)) dry += s;
    }
    if (route & 7 || band || low) {
      const fc = (reg[21] & 7) | (reg[22] << 3);
      const f = 2 * Math.PI * (30 + fc * 5.8) * SID_STEP / clock;
      const q = 1.41 - (reg[23] >> 4) * 0.075;
      low += f * band;
      const high = filt - low - q * band;
      band += f * high;
      if (Math.abs(low) + Math.abs(band) < 1e-9) low = band = 0;
      if (mode & 16) dry += low;
      if (mode & 32) dry += band;
      if (mode & 64) dry += high;
    }
    return (dry + 0.25) * (mode & 15) / 15;
  }

  function sync(cyc) {
    const per = clock / rate;
    while (done + SID_STEP <= cyc) {
      done += SID_STEP;
      sum += step(); n++;
      want += SID_STEP;
      if (want >= per) {
        want -= per;
        const s = sum / n; sum = 0; n = 0;
        dcOut = s - dcIn + 0.997 * dcOut; dcIn = s;
        if (len < buf.length) buf[len++] = dcOut * 0.22;
      }
    }
  }

  return {
    rebase(n) { done -= n; },
    setRate(r) { rate = r; },
    sync,
    write(r, val, cyc) {
      sync(cyc);
      reg[r] = val;
      if (r > 20) return;
      const o = v[(r / 7) | 0];
      switch (r % 7) {
        case 0: o.freq = (o.freq & 0xff00) | val; break;
        case 1: o.freq = (o.freq & 0xff) | (val << 8); break;
        case 2: o.pw = (o.pw & 0xf00) | val; break;
        case 3: o.pw = (o.pw & 0xff) | ((val & 15) << 8); break;
        case 4:
          if ((val & 1) && !(o.ctl & 1)) { o.state = 0; o.hold = false; }
          else if (!(val & 1) && (o.ctl & 1)) o.state = 2;
          if ((o.ctl & 8) && !(val & 8)) o.lfsr = 0x7ffff8;
          o.ctl = val; break;
        case 5: o.ad = val; break;
        case 6: o.sr = val; break;
      }
    },
    read(r, cyc) {
      sync(cyc);
      if (r === 27) return wave(v[2], v[1]) >> 4;
      if (r === 28) return v[2].env;
      return r === 25 || r === 26 ? 255 : 0;
    },
    // hands over the samples made since the last call
    take() { const s = buf.slice(0, len); len = 0; return s; },
  };
}

// ---------------------------------------------------------------- the machine

const CLOCK = 985248, CYCLES = 63, LINES = 312;
const WIDTH = 384, HEIGHT = 272, TOP = 16;

// roms: { basic, kernal, chargen } as Uint8Arrays. drive: a Drive, or null.
function C64(roms, drive) {
  const ram = new Uint8Array(65536), color = new Uint8Array(1024);
  const basic = roms.basic, kernal = roms.kernal, chargen = roms.chargen;
  const fb = new Uint8Array(WIDTH * HEIGHT);
  const cia1 = makeCia(), cia2 = makeCia();
  const sid = makeSid(CLOCK);
  let cyc = 0, frames = 0, frameDone = false;

  // keyboard matrix: keys[column] has a bit per row, 1 = held
  const keys = new Uint8Array(8), joy = [0, 0, 0]; // joy[1], joy[2]

  for (let i = 0; i < 65536; i++) ram[i] = i & 0x40 ? 0xff : 0;

  // -------------------------------------------------------------- VIC-II
  const vr = new Uint8Array(64);
  let xc = 1, line = 0, vicIrq = 0, rasterCmp = 0;
  let vc = 0, vcbase = 0, rc = 0, vmli = 0, display = false, badOn = false, bad = false;
  const vbuf = new Uint8Array(41), cbuf = new Uint8Array(41);
  let gNew = 0, chNew = 0, coNew = 0, gOld = 0, chOld = 0, coOld = 0;
  let mainBorder = true, vertBorder = true, ba = false;
  let dma = 0, disp = 0, shown = 0, expff = 0xff;
  const mc = new Uint8Array(8), mcbase = new Uint8Array(8);
  const sprNext = new Int32Array(8), sprData = new Int32Array(8);
  const baMask = new Uint8Array(CYCLES + 1), fetchAt = new Int8Array(CYCLES + 1).fill(-1);
  for (let n = 0; n < 8; n++) {
    for (let k = -3; k < 2; k++) baMask[(58 + 2 * n + k - 1) % CYCLES + 1] |= 1 << n;
    fetchAt[(58 + 2 * n - 1) % CYCLES + 1] = n;
  }
  let vicBank = 0;
  const px = new Uint8Array(8), four = new Uint8Array(4);

  function vicMem(a) {
    a |= vicBank;
    return (a & 0x7000) === 0x1000 ? chargen[a & 0xfff] : ram[a];
  }

  function checkRaster() { if (line === rasterCmp) vicIrq |= 1; }

  // fills px[from..to) from one character cell, returns its foreground bits (bit 7 = left)
  function cell(g, ch, co, from, to, shift) {
    const mode = ((vr[0x11] & 0x60) | (vr[0x16] & 0x10)) >> 4;
    let multi = false, fg = 0;
    const p = four;
    switch (mode) {
      case 0: p[0] = vr[0x21]; p[1] = co; break;
      case 1:
        p[0] = vr[0x21];
        if (co & 8) { multi = true; p[1] = vr[0x22]; p[2] = vr[0x23]; p[3] = co & 7; }
        else p[1] = co;
        break;
      case 2: p[0] = ch & 15; p[1] = ch >> 4; break;
      case 3: multi = true; p[0] = vr[0x21]; p[1] = ch >> 4; p[2] = ch & 15; p[3] = co; break;
      case 4: p[0] = vr[0x21 + (ch >> 6)]; p[1] = co; break;
      default: multi = !!(mode & 1); p[0] = p[1] = p[2] = p[3] = 0;
    }
    if (multi) {
      for (let i = from; i < to; i++) {
        const b = (g >> (6 - ((i + shift) & 6))) & 3;
        px[i] = p[b] & 15;
        if (b & 2) fg |= 0x80 >> i;
      }
    } else {
      for (let i = from; i < to; i++) {
        const b = (g >> (7 - ((i + shift) & 7))) & 1;
        px[i] = p[b] & 15;
        if (b) fg |= 0x80 >> i;
      }
    }
    return fg;
  }

  function sprites(x0, fg) {
    let hitS = 0, hitB = 0;
    for (let i = 0; i < 8; i++) {
      let x = x0 + i; if (x < 0) x += 504;
      let hits = 0, win = -1, col = 0;
      for (let n = 0; n < 8; n++) {
        if (!(shown & (1 << n))) continue;
        const sx = vr[n * 2] | ((vr[0x10] >> n & 1) << 8);
        let off = x - sx; if (off < 0) off += 504;
        const wide = vr[0x1d] >> n & 1;
        if (off >= (wide ? 48 : 24)) continue;
        if (wide) off >>= 1;
        let c;
        if (vr[0x1c] >> n & 1) {
          const b = (sprData[n] >> (22 - (off & 30))) & 3;
          if (!b) continue;
          c = b === 2 ? vr[0x27 + n] : b === 1 ? vr[0x25] : vr[0x26];
        } else {
          if (!((sprData[n] >> (23 - off)) & 1)) continue;
          c = vr[0x27 + n];
        }
        hits |= 1 << n;
        if (win < 0) { win = n; col = c & 15; }
      }
      if (!hits) continue;
      const f = fg & (0x80 >> i);
      if (hits & (hits - 1)) hitS |= hits;
      if (f) hitB |= hits;
      if (!(f && (vr[0x1b] >> win & 1))) px[i] = col;
    }
    if (hitS) { if (!vr[0x1e]) vicIrq |= 4; vr[0x1e] |= hitS; }
    if (hitB) { if (!vr[0x1f]) vicIrq |= 2; vr[0x1f] |= hitB; }
  }

  function draw() {
    const xs = vr[0x16] & 7, wideCols = vr[0x16] & 8;
    const inside = xc >= 17 && xc <= 57;
    let from = mainBorder ? 8 : 0; // first pixel that is not border
    let to = 8;                    // first pixel that is border again
    if (xc === 17 || xc === 55 || xc === 57) {
      if (xc === 17) {
        const top = vr[0x11] & 8 ? 51 : 55, bottom = vr[0x11] & 8 ? 251 : 247;
        if (line === bottom) vertBorder = true;
        else if (line === top && (vr[0x11] & 16)) vertBorder = false;
        if (!vertBorder && mainBorder) { mainBorder = false; from = wideCols ? 0 : 7; }
      } else if (xc === 55 ? !wideCols : wideCols) {
        if (!mainBorder) to = xc === 55 ? 7 : 0;
        mainBorder = true;
      }
    }
    if (line < TOP || line >= TOP + HEIGHT) return;
    let fg = 0;
    if (inside && !vertBorder) {
      if (xs) fg = cell(gOld, chOld, coOld, 0, xs, 8 - xs);
      fg |= cell(gNew, chNew, coNew, xs, 8, -xs);
    } else px.fill(vr[0x21] & 15);
    if (shown) sprites((xc - 14) * 8, fg);
    const at = (line - TOP) * WIDTH + (xc - 13) * 8, edge = vr[0x20] & 15;
    for (let i = 0; i < 8; i++) fb[at + i] = i >= from && i < to ? px[i] : edge;
  }

  function vicTick() {
    if (++xc > CYCLES) {
      xc = 1;
      if (++line === LINES) { line = 0; vcbase = 0; badOn = false; frameDone = true; frames++; }
      checkRaster();
    }
    if (line === 0x30 && (vr[0x11] & 16)) badOn = true;
    bad = badOn && line >= 0x30 && line <= 0xf7 && (line & 7) === (vr[0x11] & 7);
    if (bad) display = true;

    if (xc >= 13 && xc <= 60) draw();

    if (xc >= 15 && xc <= 56) {
      if (xc === 16) {
        for (let n = 0; n < 8; n++) if ((dma & expff) >> n & 1) {
          mcbase[n] += 3;
          if (mcbase[n] >= 63) dma &= ~(1 << n);
        }
      }
      gOld = gNew; chOld = chNew; coOld = coNew;
      if (xc >= 16 && xc <= 55) {
        const ecm = vr[0x11] & 0x40;
        if (display) {
          const ch = vbuf[vmli];
          let a = vr[0x11] & 0x20 ? ((vr[0x18] & 8) << 10) | (vc << 3) | rc
            : ((vr[0x18] & 14) << 10) | (ch << 3) | rc;
          if (ecm) a &= 0xf9ff;
          gNew = vicMem(a); chNew = ch; coNew = cbuf[vmli];
          vc = (vc + 1) & 0x3ff; vmli++;
        } else { gNew = vicMem(ecm ? 0x39ff : 0x3fff); chNew = coNew = 0; }
      } else gNew = 0;
      if (bad && xc <= 54) {
        vbuf[vmli] = vicMem(((vr[0x18] & 0xf0) << 6) | vc);
        cbuf[vmli] = color[vc] & 15;
      }
    } else if (xc === 14) {
      vc = vcbase; vmli = 0;
      if (bad) rc = 0;
    } else if (xc === 11) {
      shown = disp;
      for (let n = 0; n < 8; n++) sprData[n] = sprNext[n];
    } else if (xc === 58) {
      if (rc === 7) { vcbase = vc; if (!bad) display = false; }
      if (display) rc = (rc + 1) & 7;
      for (let n = 0; n < 8; n++) {
        const b = 1 << n;
        mc[n] = mcbase[n];
        if (!(dma & b)) disp &= ~b;
        else if (vr[n * 2 + 1] === (line & 255)) disp |= b;
      }
    } else if (xc === 63) {
      const tall = vr[0x11] & 8;
      if (line === (tall ? 251 : 247)) vertBorder = true;
      else if (line === (tall ? 51 : 55) && (vr[0x11] & 16)) vertBorder = false;
    }
    if (xc === 55) {
      for (let n = 0; n < 8; n++) {
        const b = 1 << n;
        if (vr[0x17] & b) { if (dma & b) expff ^= b; } else expff |= b;
        if ((vr[0x15] & b) && vr[n * 2 + 1] === (line & 255) && !(dma & b)) {
          dma |= b; mcbase[n] = 0;
          if (vr[0x17] & b) expff &= ~b;
        }
      }
    }
    const f = fetchAt[xc];
    if (f >= 0 && (dma & (1 << f))) {
      const p = vicMem(((vr[0x18] & 0xf0) << 6) | 0x3f8 | f) << 6, m = mc[f];
      sprNext[f] = (vicMem(p | m) << 16) | (vicMem(p | (m + 1)) << 8) | vicMem(p | (m + 2));
    }
    ba = (bad && xc >= 12 && xc <= 54) || (dma & baMask[xc]) !== 0;
  }

  function vicRead(r) {
    switch (r) {
      case 0x11: return (vr[0x11] & 0x7f) | ((line & 0x100) >> 1);
      case 0x12: return line & 255;
      case 0x13: case 0x14: return 0;
      case 0x16: return vr[r] | 0xc0;
      case 0x18: return vr[r] | 1;
      case 0x19: return vicIrq | 0x70 | (vicIrq & vr[0x1a] ? 0x80 : 0);
      case 0x1a: return vr[r] | 0xf0;
      case 0x1e: case 0x1f: { const v = vr[r]; vr[r] = 0; return v; }
    }
    return r >= 0x2f ? 0xff : r >= 0x20 ? vr[r] | 0xf0 : vr[r];
  }

  function vicWrite(r, v) {
    if (r === 0x19) { vicIrq &= ~v & 15; return; }
    if (r === 0x1e || r === 0x1f || r >= 0x2f) return;
    if (r === 0x1a) v &= 15;
    if (r >= 0x20) v &= 15;
    vr[r] = v;
    if (r === 0x11 || r === 0x12) {
      const cmp = vr[0x12] | ((vr[0x11] & 0x80) << 1);
      if (cmp !== rasterCmp) { rasterCmp = cmp; checkRaster(); }
    }
  }

  // -------------------------------------------------------------- CIA registers
  function ciaRead(c, r) {
    switch (r) {
      case 0: {
        let v = c.pra | (~c.ddra & 255);
        if (c === cia1) {
          v &= ~joy[2];
          // a key pulls its column down too, when its row is driven low
          const rows = (c.prb | ~c.ddrb) & ~joy[1] & 255;
          for (let i = 0; i < 8; i++) if (keys[i] & ~rows) v &= ~(1 << i);
        } else v = (v & 0x3f) | 0xc0; // nothing on the serial bus
        return v & 255;
      }
      case 1: {
        let v = c.prb | (~c.ddrb & 255);
        if (c === cia1) {
          const cols = (c.pra | ~c.ddra) & ~joy[2];
          for (let i = 0; i < 8; i++) if (!(cols & (1 << i))) v &= ~keys[i];
          v &= ~joy[1];
        }
        return v & 255;
      }
      case 2: return c.ddra;
      case 3: return c.ddrb;
      case 4: return c.ta & 255;
      case 5: return c.ta >> 8;
      case 6: return c.tb & 255;
      case 7: return c.tb >> 8;
      case 8: { const v = (c.latch || c.tod)[0]; c.latch = null; return v; }
      case 9: case 10: return (c.latch || c.tod)[r - 8];
      case 11: if (!c.latch) c.latch = c.tod.slice(); return c.latch[3];
      case 12: return 0;
      case 13: { const v = c.icr | (c.int ? 0x80 : 0); c.icr = 0; c.int = false; return v; }
      case 14: return c.cra;
      default: return c.crb;
    }
  }

  function ciaWrite(c, r, v) {
    switch (r) {
      case 0: c.pra = v; break;
      case 1: c.prb = v; break;
      case 2: c.ddra = v; break;
      case 3: c.ddrb = v; break;
      case 4: c.la = (c.la & 0xff00) | v; break;
      case 5: c.la = (c.la & 255) | (v << 8); if (!(c.cra & 1)) c.ta = c.la; break;
      case 6: c.lb = (c.lb & 0xff00) | v; break;
      case 7: c.lb = (c.lb & 255) | (v << 8); if (!(c.crb & 1)) c.tb = c.lb; break;
      case 8: case 9: case 10: case 11: {
        v &= [15, 0x7f, 0x7f, 0x9f][r - 8];
        if (c.crb & 0x80) { c.alarm[r - 8] = v; break; }
        c.tod[r - 8] = v;
        if (r === 11) c.todRun = false;
        if (r === 8) { c.todRun = true; c.todCyc = 0; }
        break;
      }
      case 13:
        if (v & 0x80) c.mask |= v & 31; else c.mask &= ~v;
        if (c.icr & c.mask & 31) c.int = true;
        break;
      // a timer takes START_DELAY cycles to get going
      case 14: if (v & 0x10) c.ta = c.la; if (v & ~c.cra & 1) c.waitA = START_DELAY; c.cra = v & 0xef; break;
      case 15: if (v & 0x10) c.tb = c.lb; if (v & ~c.crb & 1) c.waitB = START_DELAY; c.crb = v & 0xef; break;
    }
    if (c === cia2 && (r === 0 || r === 2)) vicBank = (~(c.pra | ~c.ddra) & 3) << 14;
  }

  // -------------------------------------------------------------- bus
  let irq1 = false, irq2 = false, nmiLine = false, nmiEdge = false, restore = false;

  function tick() {
    cyc++;
    vicTick();
    ciaTick(cia1); ciaTick(cia2);
    irq2 = irq1;
    irq1 = cia1.int || (vicIrq & vr[0x1a]) !== 0;
    const n = cia2.int || restore;
    if (n && !nmiLine) nmiEdge = true;
    nmiLine = n;
  }

  let port = 0x37, ddr = 0x2f, bankLo = 7;
  function setBank() { bankLo = (port | ~ddr) & 7; }

  function peek(a) {
    if (a < 0xa000) {
      if (a < 2) return a ? (port & ddr) | (~ddr & 0x17) : ddr;
      return ram[a];
    }
    if (a >= 0xe000) return bankLo & 2 ? kernal[a & 0x1fff] : ram[a];
    if (a < 0xc000) return (bankLo & 3) === 3 ? basic[a & 0x1fff] : ram[a];
    if (a < 0xd000 || !(bankLo & 3)) return ram[a];
    if (!(bankLo & 4)) return chargen[a & 0xfff];
    if (a < 0xd400) return vicRead(a & 63);
    if (a < 0xd800) return sid.read(a & 31, cyc);
    if (a < 0xdc00) return color[a & 0x3ff] | 0xf0;
    if (a < 0xdd00) return ciaRead(cia1, a & 15);
    if (a < 0xde00) return ciaRead(cia2, a & 15);
    return 0xff;
  }

  function rd(a) {
    tick();
    while (ba) tick();
    return peek(a);
  }

  function wr(a, v) {
    tick();
    if (a >= 0xd000 && a < 0xe000 && (bankLo & 3) && (bankLo & 4)) {
      if (a < 0xd400) vicWrite(a & 63, v);
      else if (a < 0xd800) sid.write(a & 31, v, cyc);
      else if (a < 0xdc00) color[a & 0x3ff] = v & 15;
      else if (a < 0xdd00) ciaWrite(cia1, a & 15, v);
      else if (a < 0xde00) ciaWrite(cia2, a & 15, v);
      return;
    }
    if (a < 2) { if (a) port = v; else ddr = v; setBank(); return; }
    ram[a] = v;
  }

  // -------------------------------------------------------------- 6510
  let A = 0, X = 0, Y = 0, S = 0xff, pc = 0, jam = false;
  let fN = 0, fV = 0, fD = 0, fI = 1, fZ = 0, fC = 0, iWas = 1;

  function getP(b) { return (fN << 7) | (fV << 6) | 0x20 | (b << 4) | (fD << 3) | (fI << 2) | (fZ << 1) | fC; }
  function setP(p) { fN = p >> 7; fV = p >> 6 & 1; fD = p >> 3 & 1; fI = p >> 2 & 1; fZ = p >> 1 & 1; fC = p & 1; }
  function nz(v) { fN = v >> 7; fZ = v === 0 ? 1 : 0; }
  function push(v) { wr(0x100 | S, v); S = (S - 1) & 255; }
  function pull() { S = (S + 1) & 255; return rd(0x100 | S); }

  function adc(v) {
    const t = A + v + fC;
    fZ = (t & 255) === 0 ? 1 : 0;
    if (fD) {
      let lo = (A & 15) + (v & 15) + fC;
      if (lo > 9) lo += 6;
      let hi = (A >> 4) + (v >> 4) + (lo > 15 ? 1 : 0);
      fN = hi >> 3 & 1;
      fV = (~(A ^ v) & (A ^ (hi << 4)) & 0x80) >> 7;
      if (hi > 9) hi += 6;
      fC = hi > 15 ? 1 : 0;
      A = ((hi << 4) | (lo & 15)) & 255;
    } else {
      fV = (~(A ^ v) & (A ^ t) & 0x80) >> 7;
      fC = t > 255 ? 1 : 0;
      A = t & 255; fN = A >> 7;
    }
  }

  function sbc(v) {
    const t = A - v - (1 - fC);
    if (fD) {
      let lo = (A & 15) - (v & 15) - (1 - fC);
      let hi = (A >> 4) - (v >> 4);
      if (lo < 0) { lo -= 6; hi--; }
      if (hi < 0) hi -= 6;
      fV = ((A ^ v) & (A ^ t) & 0x80) >> 7;
      fC = t >= 0 ? 1 : 0; nz(t & 255);
      A = ((hi << 4) | (lo & 15)) & 255;
    } else {
      fV = ((A ^ v) & (A ^ t) & 0x80) >> 7;
      fC = t >= 0 ? 1 : 0;
      A = t & 255; nz(A);
    }
  }

  function cmp(r, v) { fC = r >= v ? 1 : 0; nz((r - v) & 255); }
  function next() { const v = rd(pc); pc = (pc + 1) & 0xffff; return v; }

  function interrupt(vec) {
    rd(pc); rd(pc);
    push(pc >> 8); push(pc & 255); push(getP(0));
    fI = 1;
    pc = rd(vec) | (rd(vec + 1) << 8);
  }

  // Kernal serial bus routines, answered by the drive. All have the same entry points
  // in Kernal revisions 1, 2 and 3.
  function trap() {
    let st = 0;
    switch (pc) {
      case 0xed09: st = drive.talk(A & 31); break;
      case 0xed0c: st = drive.listen(A & 31); break;
      case 0xedb9: st = drive.second(A); break;
      case 0xedc7: st = drive.second(A); break;
      case 0xeddd: st = drive.write(A); break;
      case 0xedef: drive.untalk(); break;
      case 0xedfe: drive.unlisten(); break;
      case 0xee13: { const r = drive.read(); A = r & 255; st = r >> 8; nz(A); break; }
      default: return false;
    }
    if (st) ram[0x90] |= st;
    fC = 0; fI = 0;
    const lo = pull();
    pc = ((lo | (pull() << 8)) + 1) & 0xffff;
    return true;
  }

  function step() {
    if (jam) { tick(); return; }
    if (nmiEdge) { nmiEdge = false; interrupt(0xfffa); iWas = 1; return; }
    if (irq2 && !iWas) { interrupt(0xfffe); iWas = 1; return; }
    if (drive && pc >= 0xed09 && pc <= 0xee13 && (bankLo & 2) && trap()) { iWas = fI; return; }
    const op = next(), o = opOf[op], kind = kindOf[op];
    let a = 0, v = 0, t = 0;
    iWas = fI; // CLI, SEI and PLP take effect one instruction late

    switch (modeOf[op]) {
      case IMP: rd(pc); break;
      case ACC: rd(pc); v = A; break;
      case IMM: v = next(); break;
      case ZP: a = next(); break;
      case ZPX: t = next(); rd(t); a = (t + X) & 255; break;
      case ZPY: t = next(); rd(t); a = (t + Y) & 255; break;
      case ABS: a = next(); a |= next() << 8; break;
      case ABX: case ABY: case IZY: {
        if (modeOf[op] === IZY) { const z = next(); t = rd(z); t |= rd((z + 1) & 255) << 8; }
        else { t = next(); t |= next() << 8; }
        a = (t + (modeOf[op] === ABX ? X : Y)) & 0xffff;
        if (kind !== READ || (a ^ t) & 0xff00) rd((t & 0xff00) | (a & 255));
        break;
      }
      case IZX: { let z = next(); rd(z); z = (z + X) & 255; a = rd(z); a |= rd((z + 1) & 255) << 8; break; }
      case REL: {
        v = next();
        let go;
        switch (op) {
          case 0x10: go = !fN; break; case 0x30: go = fN; break;
          case 0x50: go = !fV; break; case 0x70: go = fV; break;
          case 0x90: go = !fC; break; case 0xb0: go = fC; break;
          case 0xd0: go = !fZ; break; default: go = fZ;
        }
        if (go) {
          rd(pc);
          t = (pc + (v < 128 ? v : v - 256)) & 0xffff;
          if ((t ^ pc) & 0xff00) rd((pc & 0xff00) | (t & 255));
          pc = t;
        }
        return;
      }
    }
    const mem = modeOf[op] >= ZP && modeOf[op] <= IZY;
    if (mem) {
      if (kind === READ) v = rd(a);
      else if (kind === RMW) { v = rd(a); wr(a, v); }
    }

    switch (o) {
      case OPS_ORA: A |= v; nz(A); break;
      case OPS_AND: A &= v; nz(A); break;
      case OPS_EOR: A ^= v; nz(A); break;
      case OPS_ADC: adc(v); break;
      case OPS_SBC: sbc(v); break;
      case OPS_CMP: cmp(A, v); break;
      case OPS_CPX: cmp(X, v); break;
      case OPS_CPY: cmp(Y, v); break;
      case OPS_LDA: A = v; nz(v); break;
      case OPS_LDX: X = v; nz(v); break;
      case OPS_LDY: Y = v; nz(v); break;
      case OPS_LAX: A = X = v; nz(v); break;
      case OPS_BIT: fZ = A & v ? 0 : 1; fN = v >> 7; fV = v >> 6 & 1; break;
      case OPS_NOP: break;
      case OPS_ANC: A &= v; nz(A); fC = fN; break;
      case OPS_ALR: A &= v; fC = A & 1; A >>= 1; nz(A); break;
      case OPS_ARR:
        t = A & v;
        A = (t >> 1) | (fC << 7); nz(A);
        if (fD) {
          fV = (t ^ A) >> 6 & 1;
          if ((t & 15) + (t & 1) > 5) A = (A & 0xf0) | ((A + 6) & 15);
          fC = (t & 0xf0) + (t & 0x10) > 0x50 ? 1 : 0;
          if (fC) A = (A + 0x60) & 255;
        } else { fC = A >> 6 & 1; fV = (A >> 6 ^ A >> 5) & 1; }
        break;
      case OPS_SBX: t = (A & X) - v; fC = t >= 0 ? 1 : 0; X = t & 255; nz(X); break;
      case OPS_XAA: A = (A | 0xee) & X & v; nz(A); break;
      case OPS_LAS: A = X = S = v & S; nz(A); break;

      case OPS_STA: wr(a, A); break;
      case OPS_STX: wr(a, X); break;
      case OPS_STY: wr(a, Y); break;
      case OPS_SAX: wr(a, A & X); break;
      case OPS_AHX: wr(a, A & X & ((a >> 8) + 1)); break;
      case OPS_SHX: wr(a, X & ((a >> 8) + 1)); break;
      case OPS_SHY: wr(a, Y & ((a >> 8) + 1)); break;
      case OPS_TAS: S = A & X; wr(a, S & ((a >> 8) + 1)); break;

      case OPS_ASL: fC = v >> 7; v = (v << 1) & 255; nz(v); if (mem) wr(a, v); else A = v; break;
      case OPS_LSR: fC = v & 1; v >>= 1; nz(v); if (mem) wr(a, v); else A = v; break;
      case OPS_ROL: t = fC; fC = v >> 7; v = ((v << 1) | t) & 255; nz(v); if (mem) wr(a, v); else A = v; break;
      case OPS_ROR: t = fC; fC = v & 1; v = (v >> 1) | (t << 7); nz(v); if (mem) wr(a, v); else A = v; break;
      case OPS_INC: v = (v + 1) & 255; nz(v); wr(a, v); break;
      case OPS_DEC: v = (v - 1) & 255; nz(v); wr(a, v); break;
      case OPS_SLO: fC = v >> 7; v = (v << 1) & 255; wr(a, v); A |= v; nz(A); break;
      case OPS_RLA: t = fC; fC = v >> 7; v = ((v << 1) | t) & 255; wr(a, v); A &= v; nz(A); break;
      case OPS_SRE: fC = v & 1; v >>= 1; wr(a, v); A ^= v; nz(A); break;
      case OPS_RRA: t = fC; fC = v & 1; v = (v >> 1) | (t << 7); wr(a, v); adc(v); break;
      case OPS_DCP: v = (v - 1) & 255; wr(a, v); cmp(A, v); break;
      case OPS_ISC: v = (v + 1) & 255; wr(a, v); sbc(v); break;

      case OPS_BRK:
        next(); push(pc >> 8); push(pc & 255); push(getP(1)); fI = 1;
        pc = rd(0xfffe) | (rd(0xffff) << 8); break;
      case OPS_JSR:
        t = next(); rd(0x100 | S); push(pc >> 8); push(pc & 255);
        pc = t | (rd(pc) << 8); break;
      case OPS_RTI:
        rd(pc); rd(0x100 | S); setP(pull()); iWas = fI; t = pull(); pc = t | (pull() << 8); break;
      case OPS_RTS:
        rd(pc); rd(0x100 | S); t = pull(); t |= pull() << 8; rd(t); pc = (t + 1) & 0xffff; break;
      case OPS_JMP: t = next(); pc = t | (rd(pc) << 8); break;
      case OPS_JMI:
        a = next(); a |= next() << 8;
        t = rd(a); pc = t | (rd((a & 0xff00) | ((a + 1) & 255)) << 8); break;
      case OPS_PHP: rd(pc); push(getP(1)); break;
      case OPS_PLP: rd(pc); rd(0x100 | S); setP(pull()); break;
      case OPS_PHA: rd(pc); push(A); break;
      case OPS_PLA: rd(pc); rd(0x100 | S); A = pull(); nz(A); break;

      case OPS_CLC: fC = 0; break;
      case OPS_SEC: fC = 1; break;
      case OPS_CLI: fI = 0; break;
      case OPS_SEI: fI = 1; break;
      case OPS_CLV: fV = 0; break;
      case OPS_CLD: fD = 0; break;
      case OPS_SED: fD = 1; break;
      case OPS_DEX: X = (X - 1) & 255; nz(X); break;
      case OPS_DEY: Y = (Y - 1) & 255; nz(Y); break;
      case OPS_INX: X = (X + 1) & 255; nz(X); break;
      case OPS_INY: Y = (Y + 1) & 255; nz(Y); break;
      case OPS_TAX: X = A; nz(X); break;
      case OPS_TAY: Y = A; nz(Y); break;
      case OPS_TXA: A = X; nz(A); break;
      case OPS_TYA: A = Y; nz(A); break;
      case OPS_TXS: S = X; break;
      case OPS_TSX: X = S; nz(X); break;
      case OPS_KIL: jam = true; break;
    }
  }

  // -------------------------------------------------------------- control
  function reset() {
    for (const c of [cia1, cia2]) Object.assign(c, makeCia());
    vr.fill(0); vicIrq = 0; dma = disp = shown = 0; vicBank = 0;
    for (let r = 0; r < 25; r++) sid.write(r, 0, cyc);
    ddr = 0; port = 0x37; setBank();
    ram[0x8004] = 0; // no cartridge signature left over
    jam = false; nmiEdge = nmiLine = irq1 = irq2 = false;
    if (drive) drive.reset();
    fI = iWas = 1; fD = 0; S = 0xff;
    pc = peek(0xfffc) | (peek(0xfffd) << 8);
  }

  const todStep = CLOCK / 10;
  function frame() {
    frameDone = false;
    while (!frameDone) step();
    sid.sync(cyc);
    for (const c of [cia1, cia2]) {
      c.todCyc += CYCLES * LINES;
      if (c.todCyc >= todStep) { c.todCyc -= todStep; todTick(c); }
    }
    if (cyc > 0x40000000) { cyc -= 0x40000000; sid.rebase(0x40000000); } // keep it a small integer
  }
  reset();

  return {
    ram, color, fb, keys, joy, reset, frame,
    sid,
    get pc() { return pc; },
    get jammed() { return jam; },
    get cycles() { return cyc; },
    get frames() { return frames; },
    vic: vr,
    setRestore(on) { restore = on; },
    // true while BASIC's screen editor waits for a line to be typed
    get atPrompt() { return ram[0xcc] === 0 && ram[0xc6] === 0 && pc >= 0xe5cd && pc <= 0xe5d6; },
    // puts PETSCII codes in the keyboard buffer, returns how many fitted
    type(codes) {
      let n = 0;
      while (n < codes.length && ram[0xc6] < 10) ram[0x277 + ram[0xc6]++] = codes[n++];
      return n;
    },
  };
}

const api = { C64, CLOCK, WIDTH, HEIGHT, FPS: CLOCK / (CYCLES * LINES) };
root.C64Emu = Object.assign(root.C64Emu || {}, api);
})(typeof globalThis !== 'undefined' ? globalThis : this);
