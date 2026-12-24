"""Procedural chip music for the C64 demos and games.

compose(seed, ...) writes a tune as data for engine/asm/music.s: three note streams,
an instrument table, arpeggio table and filter set up. The tunes are built from a scale,
a chord progression, a bass pattern, a drum pattern and a repeated, varied melody, so
each seed gives a different but coherent piece.
"""
import random

PAL_CLOCK = 985248
NAMES = ['C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B']


def sid_freq(n):
    """SID frequency register value for note n (0 = C0)."""
    return min(65535, round(16.3516 * 2 ** (n / 12) * 16777216 / PAL_CLOCK))


def ftab_source():
    lines = ['ftab_lo']
    for i in range(0, 96, 12):
        lines.append(' .byt ' + ','.join('$%02x' % (sid_freq(n) & 255) for n in range(i, i + 12)))
    lines.append('ftab_hi')
    for i in range(0, 96, 12):
        lines.append(' .byt ' + ','.join('$%02x' % (sid_freq(n) >> 8) for n in range(i, i + 12)))
    return '\n'.join(lines) + '\n'


SCALES = {
    'minor': [0, 2, 3, 5, 7, 8, 10],
    'major': [0, 2, 4, 5, 7, 9, 11],
    'dorian': [0, 2, 3, 5, 7, 9, 10],
    'phrygian': [0, 1, 3, 5, 7, 8, 10],
    'mixolydian': [0, 2, 4, 5, 7, 9, 10],
    'harmonic': [0, 2, 3, 5, 7, 8, 11],
    'lydian': [0, 2, 4, 6, 7, 9, 11],
}
# chord progressions as scale degrees (0 = tonic)
PROGS = {
    'minor': [[0, 5, 2, 6], [0, 3, 4, 0], [0, 6, 5, 6], [0, 2, 6, 3], [0, 5, 3, 4], [0, 3, 6, 4], [0, 4, 5, 3]],
    'major': [[0, 4, 5, 3], [0, 5, 3, 4], [0, 3, 4, 3], [0, 2, 3, 4], [0, 5, 1, 4], [0, 3, 0, 4]],
    'dorian': [[0, 3, 0, 4], [0, 6, 0, 3], [0, 1, 3, 0]],
    'phrygian': [[0, 1, 0, 6], [0, 1, 2, 1], [0, 5, 6, 1]],
    'mixolydian': [[0, 6, 3, 0], [0, 3, 6, 0], [0, 4, 3, 6]],
    'harmonic': [[0, 5, 3, 4], [0, 3, 4, 0], [0, 6, 2, 4]],
    'lydian': [[0, 1, 0, 1], [0, 4, 1, 0], [0, 2, 3, 1]],
}
# arpeggio types: index -> three semitone offsets (type 0 = none)
ARPS = [(0, 0, 0), (0, 4, 7), (0, 3, 7), (0, 7, 12), (0, 12, 7), (0, 5, 7), (0, 3, 6), (0, 4, 8), (0, 7, 10)]
ARP_MAJ, ARP_MIN, ARP_OCT, ARP_UPDOWN, ARP_SUS, ARP_DIM = 1, 2, 3, 4, 5, 6

# instruments: name -> (ctrl, ad, sr, pw_hi, pw_sweep, slide, vibrato, gate_cap)
INSTR = {
    'lead_pulse': (0x40, 0x09, 0xa8, 0x08, 1, 0, 2, 0),
    'lead_saw': (0x20, 0x08, 0xa7, 0x00, 0, 0, 2, 0),
    'lead_tri': (0x10, 0x0a, 0xc8, 0x00, 0, 0, 2, 0),
    'lead_buzz': (0x20, 0x06, 0x96, 0x00, 0, 0, 3, 0),
    'lead_thin': (0x40, 0x08, 0xa9, 0x03, 1, 0, 2, 0),
    'pluck': (0x40, 0x05, 0x00, 0x06, 1, 0, 0, 5),
    'pluck_saw': (0x20, 0x06, 0x00, 0x00, 0, 0, 0, 5),
    'arp_pulse': (0x40, 0x04, 0x84, 0x05, 1, 0, 0, 0),
    'arp_saw': (0x20, 0x03, 0x83, 0x00, 0, 0, 0, 0),
    'arp_tri': (0x10, 0x04, 0x95, 0x00, 0, 0, 0, 0),
    'bass_pulse': (0x40, 0x07, 0x84, 0x02, 0, 0, 0, 0),
    'bass_saw': (0x20, 0x07, 0x85, 0x00, 0, 0, 0, 0),
    'bass_tri': (0x10, 0x08, 0xa9, 0x00, 0, 0, 0, 0),
    'bass_fat': (0x40, 0x06, 0x83, 0x06, 1, 0, 0, 0),
    'kick': (0x10, 0x07, 0x00, 0x00, 0, 4, 0, 7),
    'kick_pulse': (0x40, 0x08, 0x00, 0x04, 0, 3, 0, 8),
    'snare': (0x80, 0x09, 0x00, 0x00, 0, 0, 0, 4),
    'snare_tone': (0x80, 0x08, 0x00, 0x00, 0, 0, 0, 3),
    'hat': (0x80, 0x01, 0x00, 0x00, 0, 0, 0, 1),
    'hat_open': (0x80, 0x05, 0x00, 0x00, 0, 0, 0, 3),
    'tom': (0x10, 0x08, 0x00, 0x00, 0, 2, 0, 8),
}


class Track:
    """Builds one note stream and remembers the state the player will be in."""

    def __init__(self, inst_index):
        self.b = bytearray()
        self.ii = inst_index
        self.dur = None
        self.ins = None
        self.arp = None
        self.ticks = 0

    def _dur(self, d):
        while d > 32:       # split long notes into ties
            return False
        if d != self.dur:
            self.b.append(0x80 + d - 1)
            self.dur = d
        return True

    def _emit(self, code, d):
        self.ticks += d
        first = True
        while d > 0:
            step = min(d, 32)
            self._dur(step)
            self.b.append(code if first else 0x61)
            first = False
            d -= step

    def instr(self, name):
        i = self.ii[name]
        if i != self.ins:
            self.b.append(0xa0 + i)
            self.ins = i

    def set_arp(self, a):
        if a != self.arp:
            self.b.append(0xc0 + a)
            self.arp = a

    def note(self, n, d, ins=None, arp=None):
        if ins:
            self.instr(ins)
        if arp is not None:
            self.set_arp(arp)
        self._emit(max(0, min(95, n)), d)

    def rest(self, d):
        self._emit(0x60, d)

    def data(self):
        return bytes(self.b) + b'\xff'


class Song:
    def __init__(self):
        self.tempo = 6
        self.names = []
        self.tracks = []
        self.filter = None   # (voice mask, resonance, mode, base, shift)
        self.desc = ''

    def asm(self, prefix=''):
        out = []
        o = out.append
        names = self.names
        o('mus_tempo .byt %d' % self.tempo)
        o('mus_starts_l .byt <mus_t0,<mus_t1,<mus_t2')
        o('mus_starts_h .byt >mus_t0,>mus_t1,>mus_t2')
        if self.filter:
            mask, res, mode, base, shift = self.filter
            o('mus_fres .byt $%02x' % ((res << 4) | mask))
            o('mus_fvol .byt $%02x' % ((mode << 4) | 15))
            o('mus_fbase .byt %d' % base)
            o('mus_fshift .byt %d' % shift)
        else:
            o('mus_fres .byt 0')
            o('mus_fvol .byt 15')
            o('mus_fbase .byt 0')
            o('mus_fshift .byt 0')
        cols = [INSTR[n] for n in names]
        for lab, k in (('ctrl', 0), ('ad', 1), ('sr', 2), ('pwh', 3), ('pws', 4), ('slide', 5), ('vib', 6), ('gate', 7)):
            o('ins_%s .byt %s' % (lab, ','.join('$%02x' % c[k] for c in cols)))
        o('arp_tab')
        for a in ARPS:
            o(' .byt %d,%d,%d' % a)
        for i, t in enumerate(self.tracks):
            o('mus_t%d' % i)
            d = t.data()
            for k in range(0, len(d), 16):
                o(' .byt ' + ','.join('$%02x' % x for x in d[k:k + 16]))
        return '\n'.join(out) + '\n'


def degree_note(scale, root, deg, octave):
    """Note number of a scale degree (may exceed 6) in an octave."""
    return root + 12 * octave + scale[deg % 7] + 12 * (deg // 7)


RHYTHMS = [
    [4, 2, 2, 4, 4], [2, 2, 4, 2, 2, 4], [3, 3, 2, 3, 3, 2], [6, 2, 4, 4], [2] * 8, [4, 4, 4, 4], [8, 4, 4],
    [2, 2, 2, 2, 4, 4], [4, 2, 2, 2, 2, 4], [3, 1, 4, 3, 1, 4], [2, 1, 1, 4, 2, 2, 4], [6, 6, 4], [1, 1, 2, 4, 2, 2, 4],
    [2, 2, 3, 1, 4, 4], [4, 4, 2, 2, 2, 2], [3, 3, 3, 3, 4],
]
DRUMS = {
    # K kick, S snare, H hat, O open hat, T tom, . nothing  (16 ticks per bar)
    'four': 'K.H.S.H.K.H.S.HO',
    'rock': 'K.H.SHH.K.HKS.H.',
    'break': 'K..K..S..KK.S..H',
    'eight': 'KHSHKHSHKHSHKHSH',
    'half': 'K.......S.......',
    'house': 'K.H.K.H.K.H.K.HO',
    'dnb': 'K..K..S.K.K...S.',
    'shuf': 'K..HS..HK..HS.HH',
    'sparse': 'K...S...K..KS...',
    'fill': 'K.H.S.H.K.HHSTTS',
}


def compose(seed, scale=None, root=None, tempo=None, style=None, length=None, drum=None):
    r = random.Random(seed)
    scale_name = scale or r.choice(list(SCALES))
    sc = SCALES[scale_name]
    root = r.randrange(0, 12) if root is None else root
    # keep the key in a comfortable range: root in C..B at octave 2 for bass
    tempo = tempo or r.choice([5, 5, 6, 6, 6, 7, 7, 8])
    style = style or r.choice(['arp', 'lead', 'pluck', 'saw', 'tri'])
    prog = r.choice(PROGS[scale_name])
    prog2 = r.choice(PROGS[scale_name])
    drum_a = drum or r.choice(list(DRUMS))
    drum_b = r.choice(['four', 'rock', 'eight', 'house', 'dnb', 'break'])

    voices = {
        'arp': ('lead_pulse', 'arp_pulse', 'bass_pulse'),
        'lead': ('lead_saw', 'arp_saw', 'bass_saw'),
        'pluck': ('pluck', 'arp_tri', 'bass_fat'),
        'saw': ('lead_buzz', 'arp_saw', 'bass_tri'),
        'tri': ('lead_tri', 'arp_pulse', 'bass_pulse'),
    }[style]
    lead_i, arp_i, bass_i = voices
    lead_i = r.choice([lead_i, 'lead_thin']) if style in ('arp', 'tri') else lead_i
    names = [lead_i, arp_i, bass_i, 'kick', 'snare', 'hat', 'hat_open', 'tom']
    if drum_a in ('break', 'dnb', 'fill') or r.random() < .3:
        names[3] = 'kick_pulse'
    ii = {n: i for i, n in enumerate(names)}
    song = Song()
    song.tempo = tempo
    song.names = names
    t_lead, t_bass, t_drum = Track(ii), Track(ii), Track(ii)
    if r.random() < .55:
        song.filter = (r.choice([1, 2, 3, 4, 5]), r.choice([6, 8, 10]), r.choice([1, 1, 2, 4]), r.choice([20, 30, 40]), r.choice([1, 2, 2, 3]))
    bass_oct = 2

    def chord(deg):
        d = [degree_note(sc, root, deg, 0), degree_note(sc, root, deg + 2, 0), degree_note(sc, root, deg + 4, 0)]
        third = d[1] - d[0]
        q = ARP_MIN if third == 3 else ARP_MAJ
        if d[2] - d[0] == 6:
            q = ARP_DIM
        return d, q

    def bar_bass(deg, variant, last=False):
        n0 = degree_note(sc, root, deg, bass_oct)
        n5 = n0 + 7
        t = t_bass
        pat = variant
        if pat == 0:      # eighth notes on the root
            for i in range(8):
                t.note(n0 + (12 if i % 4 == 3 else 0), 2, bass_i)
        elif pat == 1:    # root, root, octave jumps
            for k in (0, 12, 0, 12, 0, 0, 12, 7):
                t.note(n0 + k, 2, bass_i)
        elif pat == 2:    # long roots with a walk
            t.note(n0, 6, bass_i)
            t.note(n0, 2, bass_i)
            t.note(n5 if not last else n0 + 12, 4, bass_i)
            t.note(n0 + 12, 4, bass_i)
        elif pat == 3:    # syncopated
            for k, d in ((0, 3), (0, 3), (12, 2), (0, 3), (7, 3), (0, 2)):
                t.note(n0 + k, d, bass_i)
        else:             # driving sixteenths
            for i in range(16):
                t.note(n0 + (12 if i % 8 == 6 else 0), 1, bass_i)

    def bar_arp(deg, octave=3):
        d, q = chord(deg)
        n = d[0] + 12 * octave
        t_lead.note(n, 16, arp_i, q)

    def melody_phrase(degs, rhythms, base_oct, var):
        """two bars of melody over chords degs (list of 2 chord degrees)"""
        pos = r.choice([0, 2, 4])
        for bar in range(2):
            deg = degs[bar]
            rh = rhythms[bar]
            for k, d in enumerate(rh):
                strong = k == 0 or d >= 4
                if strong:
                    cand = [0, 2, 4, 7]
                    tgt = r.choice(cand) + 0
                    pos = tgt if abs(tgt - pos) <= 3 else pos + (1 if tgt > pos else -1) * 2
                else:
                    pos += r.choice([-2, -1, -1, 1, 1, 2])
                pos = max(-2, min(9, pos))
                note = degree_note(sc, root, deg + pos, base_oct)
                if k == len(rh) - 1 and bar == 1 and var == 2:
                    note = degree_note(sc, root, 0, base_oct + 1)
                t_lead.note(note, d, lead_i, 0)

    def drum_bar(pattern, fill=False):
        t = t_drum
        i = 0
        while i < 16:
            c = pattern[i]
            if c == '.':
                j = i + 1
                while j < 16 and pattern[j] == '.':
                    j += 1
                t.rest(j - i)
                i = j
                continue
            ins, note = {'K': ('kick', 56 if names[3] == 'kick' else 48), 'S': ('snare', 66), 'H': ('hat', 90),
                         'O': ('hat_open', 90), 'T': ('tom', 50)}[c]
            if c == 'K' and names[3] == 'kick_pulse':
                ins = 'kick_pulse'
            t.note(note, 1, ins, 0)
            i += 1

    bars = length or r.choice([24, 32, 32, 40])
    section_len = 8
    # bass variant per section
    bvar = [r.choice([0, 1, 2, 3, 4]) for _ in range(5)]
    mel_rh = [r.choice(RHYTHMS) for _ in range(4)]
    mel_oct = 4
    prog_all = []
    sections = ['intro', 'A', 'B', 'A', 'C']
    plan = []
    plan.append(('intro', prog, 4))
    for s in sections[1:]:
        plan.append((s, prog if s != 'B' else prog2, section_len))
    # normalise to requested length
    total = sum(p[2] for p in plan)
    while total > bars and len(plan) > 2:
        total -= plan.pop()[2]
    for si, (name, pg, n) in enumerate(plan):
        for bar in range(n):
            deg = pg[bar % 4]
            last = bar == n - 1
            # bass
            bar_bass(deg, bvar[si % 5] if name != 'intro' else 0, last)
            # drums
            if name == 'intro':
                drum_bar('K...K...K...K...' if bar < 2 else DRUMS[drum_a])
            elif last:
                drum_bar(DRUMS['fill'])
            else:
                drum_bar(DRUMS[drum_a] if name in ('A', 'C') else DRUMS[drum_b])
            # lead
            if name == 'intro':
                if bar < 2:
                    t_lead.rest(16)
                else:
                    bar_arp(deg, 4)
            elif name in ('A', 'C'):
                if bar % 2 == 0:
                    degs = [pg[bar % 4], pg[(bar + 1) % 4]]
                    if bar % 4 == 0:
                        mel_rh_a = [mel_rh[0], mel_rh[1]]
                    else:
                        mel_rh_a = [mel_rh[0], mel_rh[2]]
                    melody_phrase(degs, mel_rh_a, mel_oct, 2 if bar % 4 == 2 else 0)
            else:  # B: arpeggios under a high repeated figure
                bar_arp(deg, 4 if style != 'pluck' else 3)
    for t in (t_lead, t_bass, t_drum):
        pass
    # make the three streams the same length in ticks by padding rests so loops line up
    longest = max(t_lead.ticks, t_bass.ticks, t_drum.ticks)
    for t in (t_lead, t_bass, t_drum):
        if t.ticks < longest:
            t.rest(longest - t.ticks)
    song.tracks = [t_lead, t_bass, t_drum]
    song.desc = '%s %s, tempo %d, %s' % (NAMES[root % 12], scale_name, tempo, style)
    return song


if __name__ == '__main__':
    import sys
    s = compose(int(sys.argv[1]) if len(sys.argv) > 1 else 1)
    print(s.desc, [len(t.data()) for t in s.tracks])
    print(s.asm())
