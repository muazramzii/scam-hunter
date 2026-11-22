"""Synthesizes every sound Scam Hunter ships (assets/sounds/*.wav).

All audio is generated here from plain sine partials, so the project owns it
outright: no samples, no third-party recordings, no licence to track.
Re-run to regenerate:  python tool/generate_sounds.py

Character: soft, glassy and short. Discovery sounds rise, "not quite" sounds
fall gently and stay low in volume, and nothing buzzes or blares.
"""

import math
import os
import random
import struct
import wave

OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "sounds")
SFX_RATE = 44100
MUSIC_RATE = 22050  # the ambient loop is mostly low and soft; half rate halves the file


def note(name):
    """'A4' -> 440 Hz. Supports sharps written as '#'."""
    names = {"C": -9, "C#": -8, "D": -7, "D#": -6, "E": -5, "F": -4, "F#": -3,
             "G": -2, "G#": -1, "A": 0, "A#": 1, "B": 2}
    pitch, octave = name[:-1], int(name[-1])
    return 440.0 * 2 ** ((names[pitch] + (octave - 4) * 12) / 12)


def buffer(seconds, rate):
    return [0.0] * int(seconds * rate)


def add_bell(buf, rate, start, freq, amp, decay, attack=0.004):
    """A soft bell: fundamental plus a quiet octave and an inharmonic shimmer,
    each decaying exponentially; the upper partials fade faster."""
    partials = [(1.0, 1.0, 1.0), (2.0, 0.28, 0.55), (2.76, 0.08, 0.35)]
    i0 = int(start * rate)
    length = int(min(decay * 7, len(buf) / rate - start) * rate)
    for n in range(length):
        t = n / rate
        env = (t / attack if t < attack else 1.0) * math.exp(-t / decay)
        s = 0.0
        for ratio, pamp, pdecay in partials:
            s += pamp * math.exp(-t / (decay * pdecay)) * math.sin(2 * math.pi * freq * ratio * t)
        buf[i0 + n] += amp * env * s


def add_tone(buf, rate, start, freq, amp, decay, freq_end=None, attack=0.003):
    """A pure sine with optional pitch glide; used for ticks and soft thuds."""
    i0 = int(start * rate)
    length = int(min(decay * 6, len(buf) / rate - start) * rate)
    phase = 0.0
    for n in range(length):
        t = n / rate
        f = freq if freq_end is None else freq + (freq_end - freq) * min(1.0, t / (decay * 2))
        phase += 2 * math.pi * f / rate
        env = (t / attack if t < attack else 1.0) * math.exp(-t / decay)
        buf[i0 + n] += amp * env * math.sin(phase)


def normalize(buf, peak):
    top = max(abs(x) for x in buf) or 1.0
    return [x * peak / top for x in buf]


def fade_tail(buf, rate, seconds=0.02):
    n = int(seconds * rate)
    for i in range(n):
        buf[-1 - i] *= i / n
    return buf


def write(name, buf, rate):
    path = os.path.join(OUT, name)
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(rate)
        w.writeframes(b"".join(struct.pack("<h", int(max(-1.0, min(1.0, x)) * 32767)) for x in buf))
    print(f"{name}: {len(buf) / rate:.2f}s, {os.path.getsize(path) // 1024} KB")


# ---------------------------------------------------------------------------
# Sound effects. Peaks differ on purpose: frequent sounds are quieter.
# ---------------------------------------------------------------------------

def tap():
    """Selecting something: a tiny, dry tick."""
    b = buffer(0.06, SFX_RATE)
    add_tone(b, SFX_RATE, 0, 1750, 1.0, 0.006, attack=0.0008)
    add_tone(b, SFX_RATE, 0, 3500, 0.3, 0.003, attack=0.0008)
    return fade_tail(normalize(b, 0.30), SFX_RATE)


def found():
    """Evidence found: two rising glassy notes, a perfect fifth apart."""
    b = buffer(0.9, SFX_RATE)
    add_bell(b, SFX_RATE, 0.00, note("A5"), 1.0, 0.16)
    add_bell(b, SFX_RATE, 0.07, note("E6"), 0.9, 0.22)
    return fade_tail(normalize(b, 0.55), SFX_RATE)


def miss():
    """Not suspicious: a soft, low two-step down. Gentle, never a buzzer."""
    b = buffer(0.35, SFX_RATE)
    add_tone(b, SFX_RATE, 0.00, note("E4"), 1.0, 0.05)
    add_tone(b, SFX_RATE, 0.08, note("C4"), 0.9, 0.07)
    return fade_tail(normalize(b, 0.32), SFX_RATE)


def hint():
    """A hint appears: three quick, quiet rising sparkles."""
    b = buffer(0.7, SFX_RATE)
    for i, n in enumerate(["E6", "G#6", "B6"]):
        add_bell(b, SFX_RATE, i * 0.055, note(n), 0.8 - i * 0.15, 0.10)
    return fade_tail(normalize(b, 0.30), SFX_RATE)


def confirm():
    """Submitting an answer: a short, rounded thunk."""
    b = buffer(0.25, SFX_RATE)
    add_tone(b, SFX_RATE, 0, 560, 1.0, 0.045, freq_end=380)
    add_tone(b, SFX_RATE, 0, 1120, 0.25, 0.015)
    return fade_tail(normalize(b, 0.42), SFX_RATE)


def success():
    """Case solved with the right verdict: a bright major arpeggio that rings out."""
    b = buffer(1.8, SFX_RATE)
    for i, n in enumerate(["C5", "E5", "G5", "C6"]):
        add_bell(b, SFX_RATE, i * 0.085, note(n), 0.75 + i * 0.08, 0.30 + i * 0.08)
    add_bell(b, SFX_RATE, 0.34, note("E6"), 0.35, 0.40)
    return fade_tail(normalize(b, 0.60), SFX_RATE)


def gentle():
    """Verdict not quite right: two calm notes stepping down. Neutral, not sad."""
    b = buffer(1.0, SFX_RATE)
    add_bell(b, SFX_RATE, 0.00, note("G5"), 0.9, 0.22)
    add_bell(b, SFX_RATE, 0.14, note("E5"), 1.0, 0.30)
    return fade_tail(normalize(b, 0.40), SFX_RATE)


def coin():
    """Reward claimed, level up or achievement: a quick bright ding-ding."""
    b = buffer(0.8, SFX_RATE)
    add_bell(b, SFX_RATE, 0.00, note("B5"), 0.8, 0.10)
    add_bell(b, SFX_RATE, 0.075, note("E6"), 1.0, 0.24)
    return fade_tail(normalize(b, 0.50), SFX_RATE)


# ---------------------------------------------------------------------------
# Ambient music: a slow, seamless 32-second loop in A minor.
# Am - F - C - G, twice; a warm pad, a soft bass and a quiet plucked
# arpeggio with an echo. Calm enough to read evidence over.
# ---------------------------------------------------------------------------

def ambient():
    rate = MUSIC_RATE
    bar = 4.0
    progression = [
        ["A2", "E3", "A3", "C4", "E4"],   # Am
        ["F2", "C3", "F3", "A3", "C4"],   # F
        ["C3", "G3", "C4", "E4", "G4"],   # C
        ["G2", "D3", "G3", "B3", "D4"],   # G
    ] * 2
    total = bar * len(progression)
    tail = 3.0
    buf = buffer(total + tail, rate)
    rnd = random.Random(7)

    # Pad: slow attack and release, two slightly detuned sines per voice.
    for c, chord in enumerate(progression):
        start = c * bar
        length = bar + 1.6
        i0 = int(start * rate)
        for v, name in enumerate(chord[1:]):
            f = note(name)
            for detune in (-0.12, 0.12):
                ph = rnd.random() * 2 * math.pi
                for n in range(int(length * rate)):
                    t = n / rate
                    att = min(1.0, t / 1.4)
                    rel = 1.0 if t < bar else max(0.0, 1 - (t - bar) / 1.6)
                    trem = 1 + 0.06 * math.sin(2 * math.pi * 0.25 * t + v)
                    buf[i0 + n] += 0.045 * att * rel * trem * math.sin(2 * math.pi * (f + detune) * t + ph)

        # Bass: the chord root, soft and round.
        f = note(chord[0])
        for n in range(int(length * rate)):
            t = n / rate
            att = min(1.0, t / 0.6)
            rel = 1.0 if t < bar else max(0.0, 1 - (t - bar) / 1.6)
            buf[i0 + n] += 0.10 * att * rel * math.sin(2 * math.pi * f * t)

    # Plucked arpeggio: eighth notes over the upper chord tones, sparse in the
    # first pass and fuller in the second, with a quiet echo.
    step = 0.5
    for c, chord in enumerate(progression):
        tones = chord[2:] + [chord[3][:-1] + str(int(chord[3][-1]) + 1)]
        pattern = [0, 2, 1, 3, 2, 1, 3, 2] if c >= 4 else [0, None, 2, None, 1, None, 3, None]
        for k, idx in enumerate(pattern):
            if idx is None:
                continue
            f = note(tones[idx]) * 2
            t0 = c * bar + k * step
            for echo, gain in ((0.0, 0.07), (0.375, 0.025), (0.75, 0.01)):
                i0 = int((t0 + echo) * rate)
                for n in range(int(0.9 * rate)):
                    if i0 + n >= len(buf):
                        break
                    t = n / rate
                    env = (t / 0.004 if t < 0.004 else 1.0) * math.exp(-t / 0.22)
                    buf[i0 + n] += gain * env * (math.sin(2 * math.pi * f * t) + 0.2 * math.sin(4 * math.pi * f * t))

    # Fold the tail back into the start so the loop point is seamless.
    n_total = int(total * rate)
    for i in range(len(buf) - n_total):
        buf[i] += buf[n_total + i]
    buf = buf[:n_total]

    # Gentle low-pass for warmth.
    out, y = [], 0.0
    a = 0.35
    for x in buf:
        y += a * (x - y)
        out.append(y)
    return normalize(out, 0.55)


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    for fn in (tap, found, miss, hint, confirm, success, gentle, coin):
        write(fn.__name__ + ".wav", fn(), SFX_RATE)
    write("ambient_loop.wav", ambient(), MUSIC_RATE)
