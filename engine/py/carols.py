"""Christmas carols for the demos: traditional tunes (public domain) as note lists for music.py.

A note is 'E4:4' - name, octave, and the length in ticks (a quarter note is 4 ticks, a bar of 4/4 is 16);
'R:4' is a rest.
"""
import music

SEMI = {'C': 0, 'D': 2, 'E': 4, 'F': 5, 'G': 7, 'A': 9, 'B': 11}


def note(tok):
    name, d = tok.split(':')
    d = int(d)
    if name == 'R':
        return None, d
    n = SEMI[name[0]]
    i = 1
    while name[i] in '#b':
        n += 1 if name[i] == '#' else -1
        i += 1
    return 12 * int(name[i:]) + n, d


def seq(text):
    return [note(t) for t in text.split()]


def build(melody, bass, drums, tempo, lead='lead_pulse', desc=''):
    """melody and bass are note lists, drums is a list of bar patterns (strings of K . H O S T per tick) used in turn"""
    names = [lead, 'bass_pulse', 'kick', 'hat', 'hat_open', 'snare', 'tom']
    ii = {n: i for i, n in enumerate(names)}
    song = music.Song()
    song.tempo = tempo
    song.names = names
    tl, tb, td = music.Track(ii), music.Track(ii), music.Track(ii)
    for n, d in melody:
        if n is None:
            tl.rest(d)
        else:
            tl.note(n, d, lead, 0)
    for n, d in bass:
        if n is None:
            tb.rest(d)
        else:
            tb.note(n, d, 'bass_pulse', 0)
    # drums: tick by tick
    total = max(tl.ticks, tb.ticks)
    t = 0
    k = 0
    while t < total:
        pat = drums[k % len(drums)]
        i = 0
        while i < len(pat) and t < total:
            c = pat[i]
            if c == '.':
                j = i + 1
                while j < len(pat) and pat[j] == '.' and t + (j - i) < total:
                    j += 1
                td.rest(j - i)
                t += j - i
                i = j
                continue
            ins, nn = {'K': ('kick', 56), 'H': ('hat', 90), 'O': ('hat_open', 90), 'S': ('snare', 66), 'T': ('tom', 50)}[c]
            td.note(nn, 1, ins, 0)
            t += 1
            i += 1
        k += 1
    longest = max(tl.ticks, tb.ticks, td.ticks)
    for tr in (tl, tb, td):
        if tr.ticks < longest:
            tr.rest(longest - tr.ticks)
    song.tracks = [tl, tb, td]
    song.desc = desc
    return song


def bass_bars(roots, pattern, ticks_per_bar):
    out = []
    for r in roots:
        if r is None:
            out.append((None, ticks_per_bar))
            continue
        for off, d in pattern:
            out.append((None, d) if off is None else (r + off, d))
    return out


def jingle_bells():
    m = ('E4:4 E4:4 E4:8 E4:4 E4:4 E4:8 E4:4 G4:4 C4:6 D4:2 E4:16 '
         'F4:4 F4:4 F4:6 F4:2 F4:4 E4:4 E4:4 E4:2 E4:2 E4:4 D4:4 D4:4 E4:4 D4:8 G4:8 '
         'E4:4 E4:4 E4:8 E4:4 E4:4 E4:8 E4:4 G4:4 C4:6 D4:2 E4:16 '
         'F4:4 F4:4 F4:6 F4:2 F4:4 E4:4 E4:2 E4:2 E4:2 E4:2 G4:4 G4:4 F4:4 D4:4 C4:16')
    # one bar of bass per bar of melody: C C C C F C G G C C C C F C G C
    C, F, G = 24, 29, 31
    roots = [C, C, C, C, F, C, G, G, C, C, C, C, F, C, G, C]
    bass = bass_bars(roots, [(0, 4), (7, 4), (0, 4), (7, 4)], 16)
    drums = ['K.H.H.H.K.H.H.H.', 'K.HHH.HHK.HHH.HH']
    return build(seq(m), bass, drums, 6, 'lead_pulse', 'Jingle Bells')


def merry_christmas():
    m = ('G4:4 '
         'C5:4 C5:2 D5:2 C5:2 B4:2 A4:4 A4:4 A4:4 '
         'D5:4 D5:2 E5:2 D5:2 C5:2 B4:4 G4:4 G4:4 '
         'E5:4 E5:2 F5:2 E5:2 D5:2 C5:4 A4:4 G4:2 G4:2 '
         'A4:4 D5:4 B4:4 C5:12')
    C, F, G = 24, 29, 31
    bass = [(None, 4)]
    for r in [C, F, G, G, C, F, G]:
        bass += [(r, 4), (r + 12, 4), (r + 7, 4)]
    bass += [(C, 12)]
    drums = ['K...H...H...']
    return build(seq(m), bass, drums, 6, 'lead_pulse', 'We Wish You A Merry Christmas')


if __name__ == '__main__':
    for f in (jingle_bells, merry_christmas):
        s = f()
        print(s.desc, [len(t.data()) for t in s.tracks], [t.ticks for t in s.tracks])
