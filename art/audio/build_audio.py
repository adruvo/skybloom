"""Makes every sound and the music of the game from numbers. No recording, no sample pack.

Usage: python art/audio/build_audio.py assets/audio [name ...]
Needs: pip install numpy scipy soundfile
"""

import os
import sys

import numpy as np
import soundfile
from scipy.signal import butter, fftconvolve, sosfilt

RATE = 44100


def seconds(length):
    return np.arange(int(length * RATE)) / RATE


def noise(rng, length):
    return rng.standard_normal(int(length * RATE))


def band(signal, low, high, order=2):
    if low <= 0:
        sos = butter(order, high, "lowpass", fs=RATE, output="sos")
    elif high >= RATE / 2:
        sos = butter(order, low, "highpass", fs=RATE, output="sos")
    else:
        sos = butter(order, [low, high], "bandpass", fs=RATE, output="sos")
    return sosfilt(sos, signal)


def decay(length, half):
    return np.exp(-seconds(length) * np.log(2) / half)


def attack(signal, length):
    count = int(length * RATE)
    signal[:count] *= np.linspace(0, 1, count)
    return signal


def room(signal, length, half, rng, share):
    """Adds a tail of diffuse reflections."""
    tail = noise(rng, length) * decay(length, half)
    tail = band(tail, 120, 5200, 1)
    tail /= np.sqrt(np.sum(tail**2))
    return np.concatenate([signal, np.zeros(len(tail) - 1)]) + fftconvolve(signal, tail) * share


def loud(signal, peak):
    return signal / max(np.max(np.abs(signal)), 1e-9) * peak


def fade_out(signal, length):
    count = min(int(length * RATE), len(signal))
    signal[-count:] *= np.linspace(1, 0, count) ** 2
    return signal


# Fireworks


def lift(rng):
    t = seconds(0.7)
    thump = np.sin(2 * np.pi * (46 * t + 9 * (1 - np.exp(-t * 26)))) * decay(0.7, 0.07)
    puff = band(noise(rng, 0.7), 90, 900) * decay(0.7, 0.05)
    hiss = band(noise(rng, 0.7), 900, 4200) * decay(0.7, 0.11) * 0.22
    return loud(room(thump * 1.4 + puff + hiss, 1.3, 0.22, rng, 0.5), 0.8)


def break_bang(rng):
    """A crack, a body, and the hills answering."""
    t = seconds(1.6)
    crack = attack(band(noise(rng, 1.6), 700, 9000) * decay(1.6, 0.013), 0.0006)
    body = band(noise(rng, 1.6), 45, 420, 3) * decay(1.6, 0.1) * 2.6
    boom = np.sin(2 * np.pi * (38 * t + 6 * (1 - np.exp(-t * 18)))) * decay(1.6, 0.16) * 1.3
    dry = crack * 0.9 + body + boom
    total = np.zeros(int(4.6 * RATE))
    total[: len(dry)] += dry
    for echo in range(5):
        late = 0.42 + echo * rng.uniform(0.3, 0.46)
        start = int(late * RATE)
        dull = band(dry, 40, 900 / (1 + echo * 0.6)) * 0.34 * 0.62**echo
        piece = total[start : start + len(dull)]
        piece += dull[: len(piece)]
    wet = room(total, 1.8, 0.4, rng, 0.35)[: int(4.6 * RATE)]
    return loud(fade_out(wet, 1.2), 0.92)


def crackle(rng):
    total = np.zeros(int(1.5 * RATE))
    for _ in range(150):
        start = int(min(abs(rng.normal(0.32, 0.26)), 1.3) * RATE)
        snap = band(noise(rng, 0.03), 1400, 12000) * decay(0.03, 0.0022) * rng.uniform(0.25, 1.0)
        total[start : start + len(snap)] += snap
    return loud(fade_out(room(total, 0.9, 0.16, rng, 0.4), 0.4), 0.7)


def whistle(rng):
    t = seconds(2.3)
    pitch = 1900 + 900 * np.exp(-t * 1.1) + 60 * np.sin(2 * np.pi * 19 * t) + 25 * np.cumsum(rng.standard_normal(len(t))) / 240
    tone = np.sin(2 * np.pi * np.cumsum(pitch) / RATE)
    tone = np.tanh(tone * 1.8) * (0.75 + 0.25 * np.sin(2 * np.pi * 31 * t))
    shape = np.minimum(t / 0.05, 1) * np.clip((2.3 - t) / 0.9, 0, 1)
    return loud(fade_out(room(tone * shape, 1.2, 0.25, rng, 0.35), 0.5), 0.4)


def split(rng):
    total = np.zeros(int(0.9 * RATE))
    for start in sorted(rng.uniform(0, 0.24, 9)):
        pop = band(noise(rng, 0.12), 260, 5200) * decay(0.12, 0.012)
        at = int(start * RATE)
        total[at : at + len(pop)] += pop * rng.uniform(0.5, 1)
    return loud(fade_out(room(total, 1.0, 0.2, rng, 0.45), 0.4), 0.7)


# The bench


LAY_TONES = (587.3, 659.3, 740.0, 880.0, 987.8)  # five steps of the key the workshop music is in


def star_lay(step):
    """A dry pellet set down on pressed paper: a tick, the hollow bowl, a little settling."""

    def make(rng):
        t = seconds(0.26)
        total = band(noise(rng, 0.26), 900, 6200) * decay(0.26, 0.0032) * 0.8
        total += band(noise(rng, 0.26), 240, 900) * decay(0.26, 0.014) * 0.7
        bowl = np.sin(2 * np.pi * LAY_TONES[step] * t) + 0.35 * np.sin(2 * np.pi * LAY_TONES[step] * 2.71 * t) * decay(0.26, 0.012)
        total += attack(bowl * decay(0.26, 0.03), 0.001) * 0.34
        for start, size in ((0.045 + 0.012 * rng.random(), 0.3), (0.08 + 0.02 * rng.random(), 0.13)):
            grain = band(noise(rng, 0.05), 1300, 7000) * decay(0.05, 0.002) * size
            at = int(start * RATE)
            total[at : at + len(grain)] += grain
        return loud(fade_out(total, 0.05), 0.36)

    return make


def stars_back(rng):
    """A bowl of stars tipped into a tin."""
    total = np.zeros(int(0.95 * RATE))
    for _ in range(75):
        at = int(min(abs(rng.normal(0.2, 0.17)), 0.8) * RATE)
        ping = np.sin(2 * np.pi * rng.uniform(1500, 3600) * seconds(0.08)) * decay(0.08, 0.009) * 0.3
        hit = (band(noise(rng, 0.08), 700, 7000) * decay(0.08, 0.004) + ping) * rng.uniform(0.2, 1.0)
        total[at : at + len(hit)] += hit
    return loud(fade_out(total, 0.25), 0.36)


def ring_done(rng):
    """The last star of a ring: two soft notes."""
    total = np.zeros(int(1.6 * RATE))
    for start, note, size in ((0.0, 81, 0.5), (0.09, 86, 0.6)):
        sound = piano(note, 1.4, size, rng)
        at = int(start * RATE)
        total[at : at + len(sound)] += sound
    return loud(fade_out(room(total, 0.9, 0.2, rng, 0.2), 0.5), 0.2)


def star_pick(rng):
    t = seconds(0.08)
    slide = band(noise(rng, 0.08), 1200, 6500) * np.sin(np.pi * t / 0.08) ** 2
    return loud(slide, 0.25)


def wood_tap(rng):
    t = seconds(0.2)
    knock = sum(np.sin(2 * np.pi * f * t) * decay(0.2, h) * a for f, h, a in ((210, 0.03, 1), (433, 0.018, 0.7), (817, 0.01, 0.4)))
    return loud(knock + band(noise(rng, 0.2), 300, 3000) * decay(0.2, 0.004), 0.5)


def pour(rng):
    """A loop of dry grain running into paper."""
    length = 2.0
    base = band(noise(rng, length), 1700, 8200) * 0.35
    for _ in range(900):
        start = rng.integers(0, len(base) - 400)
        base[start : start + 300] += band(noise(rng, 300 / RATE), 1500, 9000) * decay(300 / RATE, 0.0009) * rng.uniform(0.2, 1.4)
    blend = int(0.2 * RATE)
    ramp = np.linspace(0, 1, blend)
    base[:blend] = base[:blend] * ramp + base[-blend:] * (1 - ramp)
    return loud(base[:-blend], 0.24)


def shell_close(rng):
    t = seconds(0.4)
    thud = np.sin(2 * np.pi * (96 * t + 3 * (1 - np.exp(-t * 40)))) * decay(0.4, 0.045)
    paper = band(noise(rng, 0.4), 700, 5200) * decay(0.4, 0.03) * 0.5
    return loud(thud + paper, 0.62)


def paper_strip(rng):
    t = seconds(0.42)
    rub = band(noise(rng, 0.42), 1100, 7800) * np.sin(np.pi * np.clip(t / 0.42, 0, 1)) ** 1.4
    flutter = 0.65 + 0.35 * np.sin(2 * np.pi * 23 * t + 3 * np.sin(2 * np.pi * 5 * t))
    return loud(rub * flutter, 0.3)


def snip(rng):
    total = np.zeros(int(0.16 * RATE))
    for start, size in ((0.0, 0.6), (0.055, 1.0)):
        t = seconds(0.09)
        blade = sum(np.sin(2 * np.pi * f * t) for f in (3150, 4720, 6900)) * decay(0.09, 0.009) * 0.3
        blade = blade + band(noise(rng, 0.09), 2600, 11000) * decay(0.09, 0.006)
        at = int(start * RATE)
        total[at : at + len(blade)] += blade * size
    return loud(total, 0.4)


def coins(rng):
    total = np.zeros(int(0.9 * RATE))
    for start in (0.0, 0.07, 0.13, 0.22):
        t = seconds(0.55)
        base = rng.uniform(2300, 3300)
        ring = sum(np.sin(2 * np.pi * base * k * t) * decay(0.55, h) * a for k, h, a in ((1, 0.07, 1), (1.51, 0.05, 0.6), (2.42, 0.03, 0.4)))
        at = int(start * RATE)
        total[at : at + len(ring)] += ring * rng.uniform(0.5, 1)
    return loud(fade_out(total, 0.2), 0.32)


def match(rng):
    t = seconds(1.0)
    scratch = band(noise(rng, 1.0), 1800, 9500) * np.exp(-((t - 0.09) / 0.05) ** 2)
    flare = band(noise(rng, 1.0), 300, 4200) * np.clip(t / 0.18, 0, 1) * np.exp(-np.clip(t - 0.18, 0, 1) * 4.5)
    return loud(fade_out(scratch * 0.8 + flare, 0.3), 0.4)


def page(rng):
    t = seconds(0.55)
    sweep = band(noise(rng, 0.55), 900, 6800) * (np.exp(-((t - 0.16) / 0.09) ** 2) + 0.7 * np.exp(-((t - 0.36) / 0.05) ** 2))
    return loud(sweep, 0.32)


def door_bell(rng):
    total = np.zeros(int(1.8 * RATE))
    for start, base in ((0.0, 1318.5), (0.19, 1046.5)):
        t = seconds(1.5)
        ring = sum(np.sin(2 * np.pi * base * k * t) * decay(1.5, h) * a for k, h, a in ((1, 0.3, 1), (2.01, 0.16, 0.45), (3.03, 0.08, 0.2), (0.5, 0.2, 0.2)))
        at = int(start * RATE)
        total[at : at + len(ring)] += attack(ring, 0.002)
    return loud(fade_out(room(total, 1.0, 0.2, rng, 0.25), 0.5), 0.34)


def telephone(rng):
    """Two brass bells and a clapper that goes between them."""
    length = 1.6
    t = seconds(length)
    total = np.zeros(len(t))
    strikes = int(0.95 * 24)
    for strike in range(strikes):
        at = int(strike / 24 * RATE)
        base = 1180.0 if strike % 2 else 1420.0
        tail = t[: len(t) - at]
        ring = sum(np.sin(2 * np.pi * base * k * tail) * np.exp(-tail / h) * a for k, h, a in ((1, 0.16, 1), (2.32, 0.09, 0.5), (4.1, 0.03, 0.25)))
        total[at:] += attack(ring, 0.001) * rng.uniform(0.85, 1.0)
    return loud(fade_out(room(total, 0.8, 0.12, rng, 0.2), 0.4), 0.26)


def ui(base, length, half, peak):
    def make(rng):
        t = seconds(length)
        tone = np.sin(2 * np.pi * base * t) + 0.3 * np.sin(2 * np.pi * base * 2.76 * t)
        return loud(attack(tone * decay(length, half) + band(noise(rng, length), 800, 3000) * decay(length, 0.003) * 0.5, 0.001), peak)

    return make


def applause(rng):
    """Forty pairs of hands on a pier."""
    length = 4.2
    total = np.zeros(int(length * RATE))
    for hand in range(40):
        pace, start = rng.uniform(3.4, 5.4), rng.uniform(0, 0.7)
        stop = rng.uniform(2.2, 4.0)
        tone = rng.uniform(700, 1700)
        size = rng.uniform(0.25, 1.0)
        while start < stop:
            clap = band(noise(rng, 0.035), tone * 0.6, tone * 2.4) * decay(0.035, 0.005)
            at = int(start * RATE)
            total[at : at + len(clap)] += clap * size * rng.uniform(0.6, 1.0)
            start += 1 / pace * rng.uniform(0.88, 1.12)
    return loud(fade_out(room(total, 0.8, 0.14, rng, 0.3), 0.9), 0.5)


def horn(rng, base, length):
    """One boat: a reed that needs a moment to speak, a second one a little beside it, far over water."""
    t = seconds(length)
    pitch = base * (1 - 0.035 * np.exp(-t / 0.09))
    turn = 2 * np.pi * np.cumsum(pitch) / RATE
    tone = sum(np.sin(turn * k) * a + np.sin(turn * k * 1.006 + k) * a * 0.6 for k, a in enumerate((1, 0.75, 0.6, 0.34, 0.2, 0.1), 1))
    breath = band(noise(rng, length), 200, 1400) * 0.12
    shape = np.clip(t / 0.12, 0, 1) * np.clip((length - t) / 0.28, 0, 1)
    return (tone + breath) * shape


def over_water(blasts, length, rng, peak):
    total = np.zeros(int(length * RATE))
    for start, base, long, size in blasts:
        sound = horn(rng, base, long) * size
        at = int(start * RATE)
        total[at : at + len(sound)] += sound
    return loud(fade_out(room(band(total, 70, 1500), 1.8, 0.4, rng, 0.45), 0.8), peak)


def boat_horn(rng):
    return over_water([(0.0, 146.8, 1.5, 1.0)], 3.6, rng, 0.4)


def boat_horns(rng):
    """Four boats that did not agree on when to begin."""
    blasts = [(0.0, 146.8, 1.6, 1.0), (0.45, 110.0, 2.2, 0.9), (0.95, 220.0, 0.7, 0.5), (1.75, 220.0, 1.1, 0.5), (1.3, 87.3, 2.4, 0.8), (2.5, 146.8, 1.3, 0.7)]
    return over_water(blasts, 5.6, rng, 0.46)


def bay(rng):
    """Night at the water: slow waves, a rope that creaks, far wind. Loops."""
    length = 24.0
    t = seconds(length)
    wash = np.zeros(len(t))
    for period, low, high, size in ((8.0, 180, 1500, 1.0), (6.0, 400, 3200, 0.45), (12.0, 90, 500, 0.9)):
        swell = (0.5 + 0.5 * np.sin(2 * np.pi * t / period + rng.uniform(0, 6))) ** 2.6
        wash += band(noise(rng, length), low, high) * swell * size
    blend = int(1.5 * RATE)
    ramp = np.linspace(0, 1, blend)
    wash[:blend] = wash[:blend] * ramp + wash[-blend:] * (1 - ramp)
    return loud(wash[:-blend], 0.22)


# Music: a felt piano and slow strings. Notes are (beat, midi note, beats, loudness).


def piano(note, length, velocity, rng):
    f = 440 * 2 ** ((note - 69) / 12)
    t = seconds(length)
    out = np.zeros(len(t))
    for k in range(1, 9):
        partial = f * k * np.sqrt(1 + 0.0004 * k * k)
        if partial > 9000:
            break
        out += np.sin(2 * np.pi * partial * t + rng.uniform(0, 6)) * np.exp(-t * (0.8 + 0.55 * k) * (f / 262) ** 0.45) / k ** (1.7 - 0.5 * velocity)
    felt = band(noise(rng, min(length, 0.08)), 150, 1100) * decay(min(length, 0.08), 0.012) * 0.35
    out[: len(felt)] += felt
    return fade_out(attack(out, 0.004), 0.25) * velocity


def strings(note, length, velocity, rng):
    f = 440 * 2 ** ((note - 69) / 12)
    t = seconds(length)
    out = np.zeros(len(t))
    for voice in range(5):
        drift = 1 + 0.0028 * np.sin(2 * np.pi * rng.uniform(4.2, 5.4) * t + rng.uniform(0, 6)) + rng.uniform(-0.0024, 0.0024)
        phase = 2 * np.pi * np.cumsum(f * drift) / RATE
        out += sum(np.sin(phase * k + voice) / k**1.55 for k in range(1, 8) if f * k < 7000)
    swell = np.minimum(t / min(1.4, length * 0.4), 1) * np.minimum((length - t) / min(1.8, length * 0.45), 1)
    return out * np.clip(swell, 0, 1) ** 1.3 * velocity / 5


def play(parts, beats, bpm, rng, tail=5.0):
    beat = 60 / bpm
    total = np.zeros((int((beats * beat + tail) * RATE), 2))
    for voice, notes, gain, pan in parts:
        for start, note, length, velocity in notes:
            held = length * beat + (1.6 if voice is piano else 0.6)
            sound = voice(note, held, velocity, rng) * gain
            at = int((start * beat + rng.uniform(0, 0.012)) * RATE)
            sound = sound[: len(total) - at]
            total[at : at + len(sound), 0] += sound * (1 - pan)
            total[at : at + len(sound), 1] += sound * pan
    wide = [room(total[:, side], 2.6, 0.7, rng, 0.4)[: len(total)] for side in (0, 1)]
    mixed = np.stack(wide, axis=1)
    loop = int(beats * beat * RATE)
    mixed[: len(mixed) - loop] += mixed[loop:]  # the tail rings into the repeat
    return loud(mixed[:loop], 0.5)


def chords(progression, each, velocity, low=0):
    notes = []
    for index, chord in enumerate(progression):
        notes += [(index * each, n + low, each * 1.04, velocity) for n in chord]
    return notes


def music_workshop(rng):
    """Quiet work: D major, six in a bar, a tune that keeps starting over."""
    roots = [(50, 57, 62), (47, 54, 62), (43, 55, 59), (45, 52, 61), (50, 57, 66), (47, 54, 62), (52, 55, 64), (45, 57, 61)] * 2
    left = []
    for bar, chord in enumerate(roots):
        for step, tone in enumerate((0, 1, 2, 1, 2, 1)):
            left.append((bar * 6 + step, chord[tone], 1.5, 0.3 + 0.08 * (step == 0) + rng.uniform(-0.03, 0.03)))
    tune = [
        (0, 78, 3), (3, 76, 1), (4, 74, 2), (6, 73, 2), (8, 74, 3), (12, 71, 4), (18, 69, 2), (20, 73, 1), (21, 76, 3),
        (24, 81, 3), (27, 78, 1), (28, 76, 2), (30, 74, 5), (36, 76, 2), (38, 78, 1), (39, 79, 3), (42, 76, 5),
        (52, 74, 2), (54, 73, 3), (60, 71, 2), (62, 69, 4), (72, 78, 3), (75, 81, 3), (78, 79, 2), (80, 78, 1), (81, 74, 3), (84, 76, 3), (90, 73, 5),
    ]
    right = [(b, n, l, rng.uniform(0.42, 0.56)) for b, n, l in tune]
    pad = chords([(c[0] + 12, c[2]) for c in roots], 6, 0.24)
    return play([(piano, left, 0.6, 0.38), (piano, right, 0.8, 0.6), (strings, pad, 0.32, 0.5)], 96, 92, rng)


def music_menu(rng):
    """The bay before anyone arrives."""
    roots = [(50, 57, 65), (46, 53, 62), (53, 57, 60), (48, 55, 64), (50, 57, 65), (43, 55, 62), (45, 52, 61), (50, 57, 62)]
    pad = chords(roots, 8, 0.42) + chords([(c[2] + 12,) for c in roots], 8, 0.2)
    drops = []
    for bar, chord in enumerate(roots):
        for beat in sorted(rng.choice(8, 3, replace=False)):
            drops.append((bar * 8 + float(beat), chord[rng.integers(0, 3)] + 24, 3, rng.uniform(0.25, 0.45)))
        drops.append((bar * 8, chord[0], 6, 0.4))
    return play([(strings, pad, 0.6, 0.5), (piano, drops, 0.85, 0.58)], 64, 66, rng)


# The show: four layers of one piece that play at the same time. The game opens and closes
# them with the sky, so they share chords, bars and length, and each must be enough alone with
# the first one. Bars of four at SHOW_BPM; SHOW_END is the close that follows from any bar.
SHOW_BPM = 72
SHOW_ROOTS = [(50, 57, 62, 66), (47, 54, 62, 66), (43, 50, 59, 62), (45, 52, 61, 64), (50, 57, 66, 69), (52, 59, 62, 67), (43, 55, 59, 62), (45, 57, 61, 64),
              (47, 54, 62, 66), (43, 55, 59, 67), (50, 57, 62, 69), (45, 57, 64, 69), (47, 54, 62, 71), (52, 59, 64, 67), (43, 55, 62, 71), (45, 57, 61, 73)]


def drum(note, length, velocity, rng):
    """A big low drum somewhere on the other shore."""
    t = seconds(max(length, 1.6))
    f = 440 * 2 ** ((note - 69) / 12)
    skin = np.sin(2 * np.pi * np.cumsum(f * (1 + 0.9 * np.exp(-t / 0.03))) / RATE) * np.exp(-t / 0.34)
    stick = band(noise(rng, 0.06), 200, 1500) * decay(0.06, 0.008) * 0.5
    skin[: len(stick)] += stick
    return fade_out(skin, 0.2) * velocity * 1.4


def bells(note, length, velocity, rng):
    """Small glass bells: sparks that have a pitch."""
    t = seconds(max(length, 1.8))
    f = 440 * 2 ** ((note - 69) / 12)
    out = sum(np.sin(2 * np.pi * f * k * t + rng.uniform(0, 6)) * np.exp(-t * d) * g for k, d, g in ((1, 2.2, 1.0), (2.76, 4.0, 0.42), (5.4, 7.5, 0.2)))
    return fade_out(attack(out, 0.002), 0.2) * velocity * 0.6


def horns(note, length, velocity, rng):
    """Low brass, round and far away."""
    t = seconds(length)
    f = 440 * 2 ** ((note - 69) / 12)
    open_up = np.minimum(t / 0.35, 1) ** 1.5
    phase = 2 * np.pi * f * t + 0.06 * np.sin(2 * np.pi * 4.6 * t)
    out = sum(np.sin(phase * k) * open_up ** (k * 0.7) / k**1.25 for k in range(1, 9) if f * k < 5000)
    shape = np.minimum(t / 0.12, 1) * np.minimum((length - t) / 0.5, 1)
    return out * np.clip(shape, 0, 1) * velocity * 0.6


def show_air(rng):
    pad = []
    for bar, chord in enumerate(SHOW_ROOTS):
        pad += [(bar * 4, tone + 12, 4.4, 0.3) for tone in chord[1:]] + [(bar * 4, chord[0] - 12, 4.3, 0.34)]
    return play([(strings, pad, 0.6, 0.5)], 64, SHOW_BPM, rng) * 0.7


def show_steps(rng):
    left, right = [], []
    tune = [(0, 78), (1.5, 76), (2, 74), (4, 73), (6, 74), (8, 71), (10, 74), (12, 73), (14, 69), (16, 78), (17.5, 81), (18, 78), (20, 76), (22, 79), (24, 74), (26, 71), (28, 73), (30, 76)]
    for bar, chord in enumerate(SHOW_ROOTS):
        for step in range(8):
            left.append((bar * 4 + step * 0.5, chord[(0, 2, 1, 3, 2, 3, 1, 2)[step]], 1.1, 0.3 + 0.1 * (step == 0) + rng.uniform(-0.03, 0.03)))
    for turn in (0, 32):
        right += [(turn + beat, note + (0 if turn == 0 or note < 79 else -12), 1.8, rng.uniform(0.46, 0.6)) for beat, note in tune]
    return play([(piano, left, 0.6, 0.36), (piano, right, 0.8, 0.62)], 64, SHOW_BPM, rng) * 0.8


def show_drums(rng):
    low, high = [], []
    for bar, chord in enumerate(SHOW_ROOTS):
        for beat, strength in ((0, 0.9), (1.5, 0.45), (2, 0.65), (3, 0.4), (3.5, 0.55)):
            low.append((bar * 4 + beat, chord[0] - 24 if chord[0] > 47 else chord[0] - 12, 1.6, strength))
        for step in range(8):
            high.append((bar * 4 + step * 0.5, chord[(3, 1, 2, 3, 2, 3, 1, 2)[step]] + 24, 1.8, 0.24 + 0.12 * (step % 4 == 0)))
    return play([(drum, low, 0.95, 0.5), (bells, high, 0.3, 0.66)], 64, SHOW_BPM, rng) * 0.95


def show_full(rng):
    brass, top = [], []
    for bar, chord in enumerate(SHOW_ROOTS):
        brass += [(bar * 4, chord[0], 3.8, 0.55), (bar * 4, chord[1], 3.8, 0.42)]
        brass += [(bar * 4 + beat, chord[tone], long, 0.5) for beat, tone, long in ((0, 2, 1.5), (1.5, 3, 0.5), (2, 3, 2.0))]
        top += [(bar * 4, chord[3] + 12, 2.2, 0.5), (bar * 4 + 2, chord[2] + 12, 2.2, 0.46), (bar * 4, chord[2] + 24, 4.2, 0.22)]
    return play([(horns, brass, 0.55, 0.42), (strings, top, 0.75, 0.56)], 64, SHOW_BPM, rng) * 0.9


def show_end(rng):
    """Two bars that lean forward, the chord that everything was about, and the air after it."""
    parts = {voice: [] for voice in (strings, horns, piano, drum, bells)}
    for bar, chord in enumerate([(43, 55, 59, 62), (45, 57, 61, 64)]):
        parts[strings] += [(bar * 4, tone + up, 4.2, 0.45 + 0.12 * bar) for tone in chord for up in (0, 12)]
        parts[horns] += [(bar * 4, tone, 3.9, 0.5 + 0.1 * bar) for tone in chord[:3]]
        parts[piano] += [(bar * 4 + step * 0.5, chord[step % 4] + 12 * (step // 4), 1.2, 0.4 + 0.03 * (bar * 8 + step)) for step in range(8)]
        parts[drum] += [(bar * 4 + beat, 33, 1.6, 0.5 + 0.08 * index + 0.1 * bar) for index, beat in enumerate((0, 1, 2, 3, 3.5))]
    for tone in (38, 45, 50, 57, 62, 66, 69, 74):
        parts[strings].append((8, tone, 9.5, 0.55))
        parts[piano].append((8, tone, 9, 0.8))
    parts[horns] += [(8, tone, 6.5, 0.7) for tone in (38, 50, 57, 62)]
    parts[drum] += [(8, 26, 3, 1.0), (8.02, 38, 2, 0.7)]
    parts[bells] += [(8 + index * 0.25, tone, 3, 0.5 - index * 0.03) for index, tone in enumerate((74, 78, 81, 86, 90, 93, 98))]
    parts[piano] += [(14, 78, 5, 0.32), (15.5, 74, 6, 0.26)]
    gains = {strings: 0.6, horns: 0.5, piano: 0.7, drum: 0.9, bells: 0.35}
    sound = play([(voice, notes, gains[voice], 0.5) for voice, notes in parts.items()], 26, SHOW_BPM, rng, 0.5)
    return fade_out(sound.T.copy()[0], 3.0)[:, None] * [1, 0] + fade_out(sound.T.copy()[1], 3.0)[:, None] * [0, 1]


SOUNDS = {
    "star_pick": star_pick, "wood_tap": wood_tap, "shell_close": shell_close, "paper_strip": paper_strip,
    "snip": snip, "coins": coins, "match": match, "page": page, "door_bell": door_bell, "telephone": telephone, "applause": applause,
    "boat_horn": boat_horn, "boat_horns": boat_horns,
    "stars_back": stars_back, "ring_done": ring_done, "pour": pour, "bay": bay,
    "ui_hover": ui(720, 0.07, 0.01, 0.12), "ui_click": ui(480, 0.12, 0.018, 0.26), "ui_confirm": ui(590, 0.3, 0.06, 0.3),
    "ui_back": ui(330, 0.16, 0.025, 0.26), "ui_error": ui(170, 0.24, 0.05, 0.34),
    "music_workshop": music_workshop, "music_menu": music_menu,
    "show_air": show_air, "show_steps": show_steps, "show_drums": show_drums, "show_full": show_full, "show_end": show_end,
}
for number in range(len(LAY_TONES)):
    SOUNDS[f"star_lay_{number}"] = star_lay(number)
for number in range(3):
    for key, maker in (("lift", lift), ("break", break_bang), ("crackle", crackle), ("whistle", whistle), ("split", split)):
        SOUNDS[f"{key}_{number}"] = maker


def write(path, signal):
    """In small blocks: the Vorbis encoder overflows its stack on one long write."""
    channels = 1 if signal.ndim == 1 else signal.shape[1]
    with soundfile.SoundFile(path, "w", RATE, channels, format="OGG", subtype="VORBIS") as out:
        for start in range(0, len(signal), 8192):
            out.write(signal[start : start + 8192])


def main():
    out, names = sys.argv[1], sys.argv[2:] or list(SOUNDS)
    for name in names:
        rng = np.random.default_rng(sum(ord(c) * (i + 3) for i, c in enumerate(name)))
        write(os.path.join(out, name + ".ogg"), SOUNDS[name](rng))
        print("made", name)


if __name__ == "__main__":
    main()
