#!/usr/bin/env python3
"""Play the desktop's sound on a C64 Ultimate's SID chip.

    c64sid.py ADDRESS       started by c64desk.py; ends when its stdin closes

A SID has three voices, so this does not play samples. Fifty times a second it
finds settings for the SID that sound like what the desktop plays:

Music     the three notes that explain the sound best, with a waveform for each
          (triangle, sawtooth, pulse, or noise for drums)
Speech    whatever comes closest to the colour of the voice at that moment. Words
          are in the colour, not in the notes: three notes alone sound like a
          trombone. One voice hums at the speaker's pitch through the SID's
          filter, and the others add the resonances of the mouth, or hiss

It tells the two apart by itself. The SID's registers are reached with the
Ultimate DMA Service (TCP port 64), which can write to the C64's memory while the
terminal keeps running. Nothing but the SID's registers is ever written.
"""
import fcntl
import os
import select
import socket
import struct
import subprocess
import sys
import time
import urllib.request

import numpy as np

RATE = 22050
HOP = RATE // 50             # samples per step
WINDOW = 1536
FFT = 4096
TRIANGLE, SAW, PULSE, NOISE = 0x10, 0x20, 0x40, 0x80
GATE, SYNC = 1, 2
LOWPASS, BANDPASS, HIGHPASS = 0x10, 0x20, 0x40
WAIT = 1                     # steps a new note may take to reach its level
PAL, NTSC = 985248, 1022727  # SID clock


class Voice:
    def __init__(self):
        self.wave, self.width, self.freq, self.level = TRIANGLE, 0x800, 0.0, 0
        self.heard, self.waited = 0.0, 0       # level in the sound, steps spent waiting


class Music:
    """step(samples) -> (registers, voices to start again)"""

    STEPS = 4                # pitches tried per semitone
    LOW, HIGH = 55.0, 3520.0

    def __init__(self, clock=NTSC):
        self.clock = clock
        self.voices = [Voice() for _ in range(3)]
        self.buffer = np.zeros(WINDOW, np.float32)
        # Leaning towards the newest sound makes notes start sooner
        self.window = (np.hanning(WINDOW) * np.linspace(0.3, 1.7, WINDOW)).astype(np.float32)
        self.norm = 2 / self.window.sum()      # a sine of amplitude 1 gives 1
        self.loud = 0.02                       # loudest recent voice, for the volume
        freqs = np.fft.rfftfreq(FFT, 1 / RATE)
        self.keep = (freqs > 40) & (freqs < 7000)
        self.freqs = freqs[self.keep]
        # The ear is less sensitive to bass than a spectrum suggests
        self.weight = np.sqrt(self.freqs / 1000) / (1 + (self.freqs / 5000) ** 2)
        self._templates()

    def resume(self, history):
        """Take over from the other converter."""
        self.voices = [Voice() for _ in range(3)]
        self.buffer[:] = history[-WINDOW:]

    def _templates(self):
        """The spectrum of each waveform at each pitch, as the window blurs it."""
        count = int(round(12 * self.STEPS * np.log2(self.HIGH / self.LOW))) + 1
        self.pitch = self.LOW * 2 ** (np.arange(count) / (12 * self.STEPS))
        shapes = [
            (TRIANGLE, 0x800, lambda h: 8 / np.pi ** 2 / h ** 2 if h % 2 else 0),
            (SAW, 0x800, lambda h: 2 / np.pi / h),
            (PULSE, 0x800, lambda h: 4 / np.pi / h if h % 2 else 0),
            (PULSE, 0x400, lambda h: 4 / np.pi / h * abs(np.sin(np.pi * h / 4))),
        ]
        self.shapes = [shape[:2] for shape in shapes]
        lobe_at = np.linspace(-60, 60, 2401)   # the window's own spectrum
        t = (np.arange(WINDOW) - WINDOW / 2) / RATE
        lobe = np.abs(np.exp(-2j * np.pi * lobe_at[:, None] * t) @ self.window) / self.window.sum()
        rows = []
        for _, _, strength in shapes:
            for f0 in self.pitch:
                row = np.zeros(len(self.freqs))
                for h in range(1, int(min(7000 / f0, 24)) + 1):
                    if strength(h):
                        row += strength(h) * np.interp(self.freqs - h * f0, lobe_at, lobe, 0, 0)
                rows.append(row * self.weight)
        self.bank = np.array(rows, np.float32)
        self.size = np.linalg.norm(self.bank, axis=1)
        self.unit = self.bank / self.size[:, None]

    def step(self, samples):
        self.buffer = np.concatenate([self.buffer[len(samples):], samples.astype(np.float32)])
        spectrum = np.abs(np.fft.rfft(self.buffer * self.window, FFT))[self.keep] * self.norm
        notes = self._notes(spectrum * self.weight)
        hiss = self._hiss(samples)
        # Automatic volume: up at once, down over some seconds
        peak = max([level for _, _, level in notes] + [hiss[1], 0.004])
        self.loud = max(peak, self.loud * 0.997, 0.01)
        return self._assign(notes, hiss)

    def _notes(self, rest):
        """Take the best matching note out of the spectrum, three times."""
        count, notes = len(self.pitch), []
        floor = 0.05 * self.loud
        # A little preference for what is playing, or voices flutter between notes
        bias = np.ones(len(self.unit), np.float32)
        for voice in self.voices:
            if voice.level and voice.wave != NOISE:
                near = np.abs(np.log2(self.pitch / voice.freq)) < 0.5 / 12
                for i, shape in enumerate(self.shapes):
                    bias[i * count:(i + 1) * count][near] = 1.12 if shape == (voice.wave, voice.width) else 1.06
        for _ in range(3):
            match = (self.unit @ rest) * bias
            best = int(match.argmax())
            level = float(self.unit[best] @ rest / self.size[best])
            if level < floor:
                break
            shape, at = divmod(best, count)
            freq = self.pitch[at]
            if 0 < at < count - 1:             # the peak lies between the tried pitches
                a, b, c = match[best - 1:best + 2] / bias[best - 1:best + 2]
                if a - 2 * b + c < 0:
                    freq *= 2 ** (np.clip((a - c) / (a - 2 * b + c) / 2, -0.5, 0.5) / (12 * self.STEPS))
            notes.append((freq, self.shapes[shape], level))
            rest = np.maximum(rest - level * self.bank[best], 0)
        return notes

    def _hiss(self, samples):
        """(pitch, level) of drums and other noise, from the newest samples only."""
        part = np.abs(np.fft.rfft(samples * np.hanning(len(samples))))[int(len(samples) * 1500 / RATE):] + 1e-6
        flat = np.exp(np.log(part).mean()) / part.mean()
        if flat < 0.55:
            return 0, 0.0
        centre = (part * np.arange(len(part))).sum() / part.sum() * RATE / len(samples) + 1500
        high = np.diff(samples)
        return centre / 3, float(np.sqrt((high ** 2).mean())) * 1.5

    def _assign(self, notes, hiss):
        """Give each note to the voice nearest in pitch, so that held notes stay put."""
        wanted = [None] * 3
        if hiss[1] > 0.12 * self.loud:
            # The voice that already makes noise, or else the quietest one
            i = min(range(3), key=lambda i: (self.voices[i].wave != NOISE or not self.voices[i].level,
                                             self.voices[i].level, -i))
            wanted[i] = (hiss[0], (NOISE, 0x800), hiss[1])
            notes = notes[:2]
        left = []
        for note in notes:
            near = [(abs(np.log2(note[0] / v.freq)), i) for i, v in enumerate(self.voices)
                    if wanted[i] is None and v.level and v.wave != NOISE]
            if near and min(near)[0] < 0.7 / 12:
                wanted[min(near)[1]] = note
            else:
                left.append(note)
        for note in left:
            free = [i for i in range(3) if wanted[i] is None]
            wanted[min(free, key=lambda i: self.voices[i].level)] = note

        start = []
        for i, (voice, note) in enumerate(zip(self.voices, wanted)):
            if note is None:
                voice.level = voice.waited = 0
                voice.heard = 0.0
                continue
            freq, (wave, width), level = note
            rising, voice.heard = level > voice.heard * 1.15, level
            level = min(15, int(round(14 * level / self.loud)))
            moved = voice.freq == 0 or abs(np.log2(freq / voice.freq)) > 0.7 / 12
            # An envelope can fall to a lower level by itself, but only a new start
            # makes it louder. That clicks, so not for small changes; and as a new
            # note takes a few steps to come up in the spectrum, wait for its level.
            if level and (not voice.level or level > max(voice.level + 2, voice.level * 1.8)
                          or (moved and level > voice.level)):
                if rising and voice.waited < WAIT and wave != NOISE:
                    voice.waited += 1
                    if not voice.level:
                        voice.freq, voice.wave, voice.width = freq, wave, width
                    continue
                start.append(i)
                voice.level, voice.waited = level, 0
            else:
                voice.level, voice.waited = min(voice.level, level), 0
            voice.freq, voice.wave, voice.width = freq, wave, width
        return self.registers(), start

    def registers(self):
        regs = bytearray(25)
        for i, v in enumerate(self.voices):
            value = min(65535, int(round(v.freq * 2 ** 24 / self.clock)))
            # Attack, decay and release are all 0. Mixing rates would trigger the
            # SID's envelope bug, which can delay a note by 33 ms.
            regs[7 * i:7 * i + 7] = struct.pack("<HHBBB", value, v.width, v.wave | GATE, 0, v.level << 4)
        regs[24] = 15                          # volume, no filter
        return regs


def autocorrelation(samples):
    """How alike the sound is to itself, for each delay up to 400 samples"""
    n = len(samples)
    power = np.abs(np.fft.rfft(samples - samples.mean(), 4096)) ** 2
    alike = np.fft.irfft(power)[:400]
    return alike / (alike[0] + 1e-9) * n / (n - np.arange(400))


class Speech:
    """step(samples) -> (registers, voices to start again)

    Looks up which waveforms, pitches, pulse widths and filter setting give the
    spectrum nearest to the sound's. Envelopes stay open all the time, as a voice
    only gets louder by starting again, which crackles at this pace. The master
    volume and the pulse widths make things louder and softer instead."""

    WINDOW, FFT = 512, 1024
    BANDS = 24
    SHAPES = [(TRIANGLE, 0.5), (SAW, 0.5)] + [(PULSE, d) for d in (0.5, 0.25, 0.12, 0.06, 0.03)]
    HUMS = [(SAW, 0.5)] + [(PULSE, d) for d in (0.5, 0.2, 0.06, 0.02)]
    FILTERS = [(BANDPASS, 8), (BANDPASS, 15), (LOWPASS, 8), (LOWPASS, 15), (HIGHPASS, 8)]
    CUTOFF = 13400               # Hz at the highest setting, for the 8580 type of SID
    VOLUME = 9                   # of 15, or it would be much louder than the music
    FLOOR = 1e-3                 # differences this far below the loudest band are inaudible

    def __init__(self, clock=NTSC):
        self.clock = clock
        self.window = np.hanning(self.WINDOW)
        self.freqs = np.fft.rfftfreq(self.FFT, 1 / RATE)
        self.hum = np.geomspace(75, 330, 12)       # pitches of a speaker
        self.low = np.geomspace(200, 1100, 22)     # resonances
        self.high = np.geomspace(600, 4200, 26)
        self.hiss = np.array([150, 300, 600, 1000, 1600, 2500, 3900.0])
        self.loud, self.pitch = 1e-7, 120.0
        self._bands()
        self._tables()
        self.resume(np.zeros(WINDOW))

    def resume(self, history):
        """Take over from the other converter."""
        self.buffer = np.array(history[-self.FFT:], float)
        self.started, self.regs = False, bytearray(25)

    def _bands(self):
        """Overlapping bands, narrow for low sounds and wide for high ones, like hearing."""
        mel = np.linspace(*2595 * np.log10(1 + np.array([100, 8000]) / 700), self.BANDS + 2)
        edge = 700 * (10 ** (mel / 2595) - 1)
        rows = []
        for a, b, c in zip(edge, edge[1:], edge[2:]):
            a, c = min(a, b - 140), max(c, b + 140)
            rows.append(np.clip(np.minimum((self.freqs - a) / (b - a), (c - self.freqs) / (c - b)), 0, None))
        rows = np.array(rows)
        self.bands = rows / np.sqrt(rows.sum(1, keepdims=True))
        self.centre = edge[1:-1]
        self.lift = (1 + (self.centre / 1000) ** 2) ** 0.45    # clearer consonants

    def _tables(self):
        """The power in each band, for everything that the voices can do."""
        n = self.FFT * 2
        t = np.arange(n) / (RATE * 2)
        window = np.hanning(n)

        def power(wave):
            wave = wave - wave.mean(-1, keepdims=True)
            return np.abs(np.fft.rfft(wave * window))[..., :len(self.freqs)] ** 2 * 4 / window.sum() ** 2

        def shape(phase, kind, width):
            phase = phase % 1
            if kind == TRIANGLE:
                return 1 - 4 * np.abs(phase - 0.5)
            return 2 * phase - 1 if kind == SAW else np.where(phase >= 1 - width, 1.0, -1.0)

        def table(rows):
            return np.concatenate(rows).astype(np.float32)

        # What the filter does to each frequency. The first row is no filter
        self.filters = [(0, 0, 0)] + [(kind, res, cut) for kind, res in self.FILTERS
                                      for cut in np.geomspace(250, 6000, 24)]
        passed = [np.ones(len(self.freqs))]
        for kind, res, cut in self.filters[1:]:
            x, q = np.maximum(self.freqs, 1) / cut, 0.707 / (1 - res * 0.048)
            passed.append({LOWPASS: 1, BANDPASS: x ** 2, HIGHPASS: x ** 4}[kind] / ((1 - x ** 2) ** 2 + (x / q) ** 2))
        passed = np.array(passed)

        self.hums, self.lows = [], []              # one table for each pitch
        for pitch in self.hum:
            self.hums.append(table([(passed * power(shape(t * pitch, *s))) @ self.bands.T for s in self.HUMS]))
            # Synchronised with the hum, a voice starts over at each of its cycles
            since = ((t * pitch + 0.5) % 1) / pitch
            self.lows.append(table([power(shape(since * self.low[:, None], *s)) @ self.bands.T for s in self.SHAPES]))
        # Noise is a new random level 16 times per cycle
        steps = self.hiss[:, None] * 16
        noise = np.sinc(self.freqs / steps) ** 2 / steps * RATE / self.WINDOW
        self.noises = table([(passed * row) @ self.bands.T for row in noise])
        self.extra = table([noise @ self.bands.T, np.zeros((1, self.BANDS))])      # the last is silence
        self.highs = table([power(shape(t * self.high[:, None], *s)) @ self.bands.T for s in self.SHAPES]
                           + [self.extra])
        self.full = float(self.lows[4].max())

    def _nearest(self, rest, choices):
        """(which choice added to rest sounds nearest, how far off, its volume)"""
        level = np.log(rest + choices + 1e-9)
        gain = np.minimum((self.target - level) @ self.weight, self.limit)
        off = np.log(np.exp(level + gain[:, None]) + self.floor) - self.floored
        off = (off * off) @ self.weight
        best = int(off.argmin())
        return best, float(off[best]), float(gain[best])

    def step(self, samples):
        self.buffer = np.concatenate([self.buffer[len(samples):], samples])
        spectrum = np.abs(np.fft.rfft(self.buffer[-self.WINDOW:] * self.window, self.FFT)) * 2 / self.window.sum()
        power = self.bands @ spectrum ** 2 * self.lift + 1e-12
        top = power.max()
        self.loud = max(top, self.loud * 0.992, 1e-7)
        if top < 1e-4 * self.loud:
            self.regs = bytearray(self.regs)
            self.regs[24] &= 0xF0                  # a pause
            return self.regs, []

        alike = autocorrelation(self.buffer[-900:])
        first, last = RATE // 330, RATE // 75
        part = alike[first:last]
        peaks = np.nonzero((part[1:-1] >= part[:-2]) & (part[1:-1] >= part[2:]) & (part[1:-1] > 0.88 * part.max()))[0]
        delay = first + 1 + (int(peaks[0]) if len(peaks) else 0)
        voiced = alike[delay] > 0.4 and power[self.centre > 2500].sum() < 3 * power[self.centre < 1200].sum()

        # Bands count for more the louder they are
        weight = (power / top + self.FLOOR) ** 0.15
        self.weight = (weight / weight.sum()).astype(np.float32)
        self.target = np.log(power).astype(np.float32)
        self.floor = np.float32(top * self.FLOOR)
        self.floored = np.log(power + self.floor).astype(np.float32)
        self.limit = np.log(self.loud / self.full) - 1.5

        voices, cutoff, off, gain = self._hissing()
        if voiced:
            self.pitch = RATE / delay
            hummed = self._humming()
            if hummed[2] < 1.3 * off:
                voices, cutoff, off, gain = hummed
        self._registers(voices, self.filters[cutoff], gain)
        start, self.started = [] if self.started else [0, 1, 2], True
        return self.regs, start

    def _humming(self):
        """A sound with a pitch: vowels, and consonants such as m, l and z."""
        near = int(np.abs(np.log(self.hum / self.pitch)).argmin())
        lows, highs, hums = self.lows[near], self.highs, self.hums[near]
        a = self._nearest(0, lows)[0]
        c = self._nearest(lows[a], hums)[0]
        for _ in range(3):                         # improve one voice at a time
            b = self._nearest(lows[a] + hums[c], highs)[0]
            a = self._nearest(highs[b] + hums[c], lows)[0]
            c, off, gain = self._nearest(lows[a] + highs[b], hums)
        kind, low = divmod(a, len(self.low))
        wave, width = self.SHAPES[kind]
        voices = [(self.low[low], wave | SYNC, width)]
        kind, high = divmod(b, len(self.high))
        if kind < len(self.SHAPES):
            voices.append((self.high[high], *self.SHAPES[kind]))
        else:
            voices.append(self._noise(b - len(self.SHAPES) * len(self.high)))
        kind, cutoff = divmod(c, len(self.filters))
        return voices + [(self.pitch, *self.HUMS[kind])], cutoff, off, gain

    def _hissing(self):
        """A sound without one, such as s, f and t."""
        a = b = len(self.extra) - 1
        c = self._nearest(0, self.noises)[0]
        for _ in range(2):
            a = self._nearest(self.noises[c] + self.extra[b], self.extra)[0]
            b = self._nearest(self.noises[c] + self.extra[a], self.extra)[0]
            c, off, gain = self._nearest(self.extra[a] + self.extra[b], self.noises)
        pitch, cutoff = divmod(c, len(self.filters))
        return [self._noise(a), self._noise(b), self._noise(pitch)], cutoff, off, gain

    def _noise(self, i):
        return (self.hiss[i], NOISE, 0.5) if i < len(self.hiss) else (100, PULSE, 0)    # width 0 is silent

    def _registers(self, voices, how, gain):
        regs = bytearray(25)
        for i, (freq, wave, width) in enumerate(voices):
            value = min(65535, int(round(freq * 2 ** 24 / self.clock)))
            regs[7 * i:7 * i + 7] = struct.pack("<HHBBB", value, int(width * 4096), int(wave) | GATE, 0, 0xF0)
        kind, res, cut = how
        cut = min(2047, int(cut / self.CUTOFF * 2048))
        regs[21:24] = bytes([cut & 7, cut >> 3, res << 4 | (4 if kind else 0)])        # the third voice only
        regs[24] = kind | max(1, int(round(self.VOLUME * np.exp((gain - self.limit) / 2))))
        self.regs = regs


class Converter:
    """Plays speech as speech and everything else as music.

    step(samples) -> (registers, voices to start again)"""

    MEMORY = 100                 # steps to judge by: 2 seconds

    def __init__(self, clock=NTSC, style="on"):
        self.music, self.speech = Music(clock), Speech(clock)
        self.style = style                         # "speech" and "music" are always that
        self.now = self.music if style == "music" else self.speech
        self.history = np.zeros(WINDOW)
        self.heard = []                            # (level, likeness, pitch) of the last steps

    @property
    def clock(self):
        return self.music.clock

    @clock.setter
    def clock(self, value):
        self.music.clock = self.speech.clock = value

    def step(self, samples):
        self.history = np.concatenate([self.history[len(samples):], samples])
        if self.style not in ("speech", "music"):
            wanted = self.speech if self._is_speech() else self.music
            if wanted is not self.now:
                self.now = wanted
                wanted.resume(np.concatenate([np.zeros(len(samples)), self.history[:-len(samples)]]))
        return self.now.step(samples)

    def _is_speech(self):
        """Speech keeps pausing and its pitch glides. Notes are held, and overlap."""
        alike = autocorrelation(self.history[-1024:])
        delay = 66 + int(alike[66:300].argmax())
        level = float(np.sqrt((self.history[-HOP:] ** 2).mean()))
        self.heard = self.heard[1 - self.MEMORY:] + [(level, alike[delay], np.log2(RATE / delay))]
        speaking = self.now is self.speech
        level, alike, pitch = np.array(self.heard).T
        # The silence before a sound says nothing about it
        begin = int((level > 0.2 * level.max()).argmax())
        level, alike, pitch = level[begin:], alike[begin:], pitch[begin:]
        loud = level > 0.2 * level.max()
        if level.max() < 0.003:
            return True                            # better a rough first note than a lost first word
        if level[-1] < 0.05 * level.max() or loud.sum() < 15:
            return speaking                        # a pause, or too early to say
        swing = np.std(np.log(level + 0.02 * level.max()))
        tuned = (alike > 0.5) & loud
        tuned = tuned[1:] & tuned[:-1]
        change = np.abs(np.diff(pitch))[tuned]
        glide = ((change > 0.004) & (change < 0.08)).mean() if len(change) else 0
        score = 2 * (swing - 0.8) + 2 * (glide - 0.35) + 2 * (alike[loud].mean() - 0.6)
        return score > (-0.2 if speaking else 0.2)


class Sid:
    """The registers of the C64's SID, through the Ultimate DMA Service."""

    BASE = 0xD400

    def __init__(self, address, password=""):
        self.now = None
        self.sock = socket.create_connection((address, 64), timeout=3)
        self.sock.setsockopt(socket.IPPROTO_TCP, socket.TCP_NODELAY, 1)
        self.sock.settimeout(2)
        if password:
            self._command(0xFF1F, password.encode("latin-1"))
            if self.sock.recv(1) != b"\x01":
                raise PermissionError("wrong network password")

    def _command(self, code, data):
        self.sock.sendall(struct.pack("<HH", code, len(data)) + data)

    def _write(self, regs):
        """Send the registers that differ, in one piece: each write pauses the C64."""
        if self.now is None:
            first, last = 0, len(regs) - 1
        else:
            changed = [i for i in range(len(regs)) if regs[i] != self.now[i]]
            if not changed:
                return
            first, last = changed[0], changed[-1]
        self._command(0xFF06, struct.pack("<H", self.BASE + first) + bytes(regs[first:last + 1]))
        self.now = bytes(regs)

    def play(self, regs, start=()):
        if start and self.now is not None:     # a new start is gate off, then on
            off = bytearray(self.now)
            for i in start:
                off[7 * i + 4] &= ~GATE
            self._write(off)
        self._write(regs)

    def close(self):
        try:
            self._write(bytes(25))             # silence
            self.sock.close()
        except OSError:
            pass


def clock_of(address, password):
    """PAL or NTSC? The KERNAL notes it at $02A6; ask the Ultimate's web service."""
    try:
        ask = urllib.request.Request(f"http://{address}/v1/machine:readmem?address=02A6&length=1",
                                     headers={"X-Password": password} if password else {})
        with urllib.request.urlopen(ask, timeout=2) as answer:
            return PAL if answer.read(1) == b"\x01" else NTSC
    except (OSError, ValueError):
        return NTSC


def tell(text):
    """One line for c64desk.py: "ok", or what is wrong."""
    if text != tell.last:                      # not again at every retry
        print(text, flush=True)
    tell.last = text


tell.last = ""


def reason(error, address):
    """What to do about a failed connection, in 25 characters with "sound: "."""
    if isinstance(error, PermissionError) and not error.errno:
        return "wrong C64_PASSWORD"
    if not os.environ.get("C64_ADDRESS"):      # the caller's address was not the C64's
        return "set C64_ADDRESS"
    if isinstance(error, ConnectionRefusedError):
        return "DMA service is off"            # something is there, but not on port 64
    return "no C64 at " + address


def main():
    address, password = sys.argv[1], os.environ.get("C64_PASSWORD", "")
    lock = open("/tmp/c64sid-" + address.replace("/", "_"), "w")
    try:
        fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
    except OSError:
        tell("in use elsewhere")
        return
    record = subprocess.Popen(["parec", "--device=desktop.monitor", "--format=s16le", f"--rate={RATE}",
                               "--channels=1", "--latency-msec=20"], stdout=subprocess.PIPE, bufsize=0)
    converter, clock, sid = Converter(style=os.environ.get("SOUND", "on")), None, None
    data, quiet, retry = b"", 0, 0.0
    try:
        while True:
            ready = select.select([record.stdout, sys.stdin], [], [])[0]
            if sys.stdin in ready and not os.read(0, 100):
                return
            if record.stdout not in ready:
                continue
            part = os.read(record.stdout.fileno(), 65536)
            if not part:
                tell("no sound server")
                return
            data = (data + part)[-HOP * 2 * 10:]       # if late, drop what is old
            while len(data) >= HOP * 2:
                samples = np.frombuffer(data[:HOP * 2], "<i2") / 32768
                data = data[HOP * 2:]
                quiet = 0 if np.abs(samples).max() > 0.001 else quiet + 1
                if quiet > 50 * 5:             # let go: the service has room for one
                    if sid:
                        sid.close()
                        sid = None
                    continue
                if not sid:
                    if quiet or time.monotonic() < retry:
                        continue
                    try:
                        sid = Sid(address, password)
                        if not clock:
                            converter.clock = clock = clock_of(address, password)
                        tell("ok")
                    except OSError as e:
                        tell(reason(e, address))
                        print(f"sound: {address} port 64: {e!r}", file=sys.stderr, flush=True)
                        retry = time.monotonic() + 10
                        data = b""
                        continue
                regs, start = converter.step(samples)
                try:
                    sid.play(regs, start)
                except OSError:
                    tell("lost the C64")
                    sid, retry = None, time.monotonic() + 3
    finally:
        if sid:
            sid.close()
        record.terminate()


if __name__ == "__main__":
    main()
