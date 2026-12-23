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


def think():
    """TILIK looks closer: three soft, low bells that climb and stop on an open
    second, like a question. Slower and lower than found() and hint(), so it
    never sounds like an answer."""
    b = buffer(0.9, SFX_RATE)
    add_bell(b, SFX_RATE, 0.00, note("B4"), 0.7, 0.10, attack=0.008)
    add_bell(b, SFX_RATE, 0.11, note("E5"), 0.8, 0.12, attack=0.008)
    add_bell(b, SFX_RATE, 0.24, note("F#5"), 0.7, 0.20, attack=0.008)
    return fade_tail(normalize(b, 0.28), SFX_RATE)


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


# ---------------------------------------------------------------------------
# V2 effects. Same character as above: short, soft, nothing harsh.
# ---------------------------------------------------------------------------

def noise_burst(buf, rate, start, dur, amp, smooth=0.2, decay=0.02, seed=1):
    """Low-passed noise with a fast decay: the 'paper' in a stamp or a page."""
    rnd = random.Random(seed)
    i0 = int(start * rate)
    y = 0.0
    for n in range(int(dur * rate)):
        if i0 + n >= len(buf):
            break
        y += smooth * (rnd.uniform(-1, 1) - y)
        t = n / rate
        buf[i0 + n] += amp * y * math.exp(-t / decay)


def message_arrive():
    """A message or evidence arrives: a small soft pop."""
    b = buffer(0.4, SFX_RATE)
    add_tone(b, SFX_RATE, 0, 740, 1.0, 0.04, freq_end=1040)
    add_bell(b, SFX_RATE, 0.05, note("E6"), 0.5, 0.09)
    return fade_tail(normalize(b, 0.26), SFX_RATE)


def good_sign():
    """A trust sign found: warmer and slower than a red flag's discovery chime."""
    b = buffer(1.1, SFX_RATE)
    add_bell(b, SFX_RATE, 0.00, note("G5"), 1.0, 0.26)
    add_bell(b, SFX_RATE, 0.09, note("D6"), 0.8, 0.34)
    return fade_tail(normalize(b, 0.40), SFX_RATE)


def stamp_scam():
    """The SCAM! stamp: a controlled, low thud with a little paper."""
    b = buffer(0.4, SFX_RATE)
    add_tone(b, SFX_RATE, 0, 150, 1.0, 0.05, freq_end=70, attack=0.001)
    noise_burst(b, SFX_RATE, 0, 0.12, 0.7, smooth=0.25, decay=0.02, seed=3)
    return fade_tail(normalize(b, 0.50), SFX_RATE)


def stamp_legit():
    """The LEGIT! stamp: the same gesture, lighter and a little warmer."""
    b = buffer(0.45, SFX_RATE)
    add_tone(b, SFX_RATE, 0, 210, 1.0, 0.05, freq_end=130, attack=0.001)
    noise_burst(b, SFX_RATE, 0, 0.10, 0.45, smooth=0.3, decay=0.018, seed=5)
    add_bell(b, SFX_RATE, 0.03, note("C6"), 0.18, 0.10)
    return fade_tail(normalize(b, 0.40), SFX_RATE)


def level_up():
    """Level up: a short rising flourish that opens into a shimmer."""
    b = buffer(1.9, SFX_RATE)
    for i, n in enumerate(["C5", "E5", "G5", "C6", "E6"]):
        add_bell(b, SFX_RATE, i * 0.09, note(n), 0.7 + i * 0.06, 0.26 + i * 0.07)
    add_bell(b, SFX_RATE, 0.42, note("G6"), 0.4, 0.50)
    return fade_tail(normalize(b, 0.55), SFX_RATE)


def achievement():
    """Achievement unlocked: three bright bells ringing together."""
    b = buffer(1.5, SFX_RATE)
    add_bell(b, SFX_RATE, 0.00, note("A5"), 0.8, 0.50)
    add_bell(b, SFX_RATE, 0.06, note("E6"), 0.9, 0.55)
    add_bell(b, SFX_RATE, 0.12, note("A6"), 0.8, 0.60)
    add_bell(b, SFX_RATE, 0.18, note("C#7"), 0.3, 0.40)
    return fade_tail(normalize(b, 0.50), SFX_RATE)


def chapter_unlock():
    """A chapter opens: a paper swish, then two soft bells."""
    b = buffer(1.0, SFX_RATE)
    n = int(0.3 * SFX_RATE)
    rnd = random.Random(11)
    y = 0.0
    for i in range(n):
        k = i / n
        y += (0.08 + 0.3 * k) * (rnd.uniform(-1, 1) - y)
        b[i] += y * math.sin(math.pi * k) * 0.9
    add_bell(b, SFX_RATE, 0.28, note("C6"), 0.7, 0.20)
    add_bell(b, SFX_RATE, 0.36, note("G6"), 0.8, 0.30)
    return fade_tail(normalize(b, 0.42), SFX_RATE)


def confetti():
    """Very quiet: a handful of tiny high ticks scattered over half a second."""
    b = buffer(0.7, SFX_RATE)
    rnd = random.Random(21)
    for _ in range(7):
        add_bell(b, SFX_RATE, rnd.uniform(0, 0.45), note(rnd.choice(["C7", "D7", "E7", "G7", "A7"])), 0.5, 0.04)
    return fade_tail(normalize(b, 0.18), SFX_RATE)


# ---------------------------------------------------------------------------
# TILIK's voice: short, friendly whistles (tapirs whistle). Six phrases, one for
# each caption in the game. Real spoken lines can be dropped into
# assets/voice/ms and assets/voice/en later; the app prefers them when present.
# ---------------------------------------------------------------------------

def whistle(buf, rate, start, f0, f1, dur, amp=1.0, vib=6.0, depth=0.012):
    i0 = int(start * rate)
    phase = 0.0
    for n in range(int(dur * rate)):
        if i0 + n >= len(buf):
            break
        t = n / rate
        k = t / dur
        f = (f0 + (f1 - f0) * (1 - (1 - k) ** 2)) * (1 + depth * math.sin(2 * math.pi * vib * t))
        phase += 2 * math.pi * f / rate
        env = min(1.0, t / 0.018) * min(1.0, (dur - t) / 0.05)
        buf[i0 + n] += amp * env * (math.sin(phase) + 0.18 * math.sin(2 * phase) + 0.05 * math.sin(3 * phase))


def voice(phrase):
    b = buffer(1.0, MUSIC_RATE)
    for start, a, z, dur in phrase:
        whistle(b, MUSIC_RATE, start, note(a), note(z), dur)
    end = max(s + d for s, _, _, d in phrase)
    b = b[: int((end + 0.08) * MUSIC_RATE)]
    return fade_tail(normalize(b, 0.42), MUSIC_RATE)


VOICES = {
    "letsInvestigate": [(0.00, "C5", "G5", 0.16), (0.20, "E5", "C6", 0.22)],
    "checkLink": [(0.00, "G4", "D5", 0.24), (0.32, "D5", "D5", 0.10)],
    "goodFind": [(0.00, "E5", "E5", 0.11), (0.13, "G5", "G5", 0.11), (0.26, "C6", "D6", 0.24)],
    "neverShareOtp": [(0.00, "A4", "A4", 0.14), (0.20, "A4", "A4", 0.14), (0.42, "E4", "D4", 0.30)],
    "verifyFirst": [(0.00, "D5", "A4", 0.26), (0.32, "A4", "A4", 0.30)],
    "caseClosed": [(0.00, "C5", "C5", 0.10), (0.12, "E5", "E5", 0.10), (0.24, "G5", "G5", 0.10), (0.36, "C6", "C6", 0.34)],
}


# ---------------------------------------------------------------------------
# Investigation music: a 32-second D-minor loop, slower and sparser than the
# home loop. Mysterious, never tense, quiet enough to read evidence over.
# ---------------------------------------------------------------------------

def investigation():
    rate = MUSIC_RATE
    bar = 4.0
    progression = [
        ["D2", "A2", "D3", "F3", "A3"],    # Dm
        ["A#1", "F2", "A#2", "D3", "F3"],  # Bb
        ["G2", "D3", "G3", "A#3", "D4"],   # Gm
        ["A2", "E3", "A3", "C#4", "E4"],   # A
    ] * 2
    total = bar * len(progression)
    buf = buffer(total + 3.0, rate)
    rnd = random.Random(13)
    for c, chord in enumerate(progression):
        i0 = int(c * bar * rate)
        length = bar + 1.6
        for v, name in enumerate(chord[1:]):
            f = note(name)
            for detune in (-0.1, 0.1):
                ph = rnd.random() * 2 * math.pi
                for n in range(int(length * rate)):
                    t = n / rate
                    att = min(1.0, t / 1.6)
                    rel = 1.0 if t < bar else max(0.0, 1 - (t - bar) / 1.6)
                    buf[i0 + n] += 0.04 * att * rel * math.sin(2 * math.pi * (f + detune) * t + ph)
        f = note(chord[0])
        for n in range(int(length * rate)):
            t = n / rate
            att = min(1.0, t / 0.8)
            rel = 1.0 if t < bar else max(0.0, 1 - (t - bar) / 1.6)
            buf[i0 + n] += 0.085 * att * rel * math.sin(2 * math.pi * f * t)
    # A few soft pings, one every two beats, like clues surfacing.
    for c, chord in enumerate(progression):
        tones = [chord[3], chord[4], chord[2]]
        for k, idx in enumerate([0, None, 1, None, 2, None, 1, None]):
            if idx is None:
                continue
            f = note(tones[idx]) * 2
            t0 = c * bar + k * 0.5
            for echo, gain in ((0.0, 0.05), (0.5, 0.02), (1.0, 0.008)):
                i0 = int((t0 + echo) * rate)
                for n in range(int(1.0 * rate)):
                    if i0 + n >= len(buf):
                        break
                    t = n / rate
                    env = (t / 0.006 if t < 0.006 else 1.0) * math.exp(-t / 0.3)
                    buf[i0 + n] += gain * env * math.sin(2 * math.pi * f * t)
    n_total = int(total * rate)
    for i in range(len(buf) - n_total):
        buf[i] += buf[n_total + i]
    buf = buf[:n_total]
    out, y = [], 0.0
    for x in buf:
        y += 0.3 * (x - y)
        out.append(y)
    return normalize(out, 0.5)


def result_sting():
    """Played once when a result appears, if music is on. About three seconds."""
    rate = MUSIC_RATE
    b = buffer(3.2, rate)
    for i, n in enumerate(["C5", "E5", "G5", "C6", "E6", "G6"]):
        add_bell(b, rate, i * 0.11, note(n), 0.7, 0.45 + i * 0.05)
    for name, amp in (("C4", 0.05), ("E4", 0.04), ("G4", 0.04), ("C5", 0.03)):
        f = note(name)
        for n in range(int(2.8 * rate)):
            t = n / rate
            env = min(1.0, t / 0.5) * max(0.0, 1 - max(0.0, t - 1.6) / 1.2)
            b[n] += amp * env * math.sin(2 * math.pi * f * t)
    return fade_tail(normalize(b, 0.50), rate, 0.05)


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    voice_out = os.path.join(OUT, "..", "voice", "chirp")
    os.makedirs(voice_out, exist_ok=True)
    for fn in (tap, found, miss, hint, confirm, success, gentle, coin,
               message_arrive, good_sign, stamp_scam, stamp_legit, level_up,
               achievement, chapter_unlock, confetti, think):
        write(fn.__name__ + ".wav", fn(), SFX_RATE)
    write("ambient_loop.wav", ambient(), MUSIC_RATE)
    write("music_investigation.wav", investigation(), MUSIC_RATE)
    write("music_result.wav", result_sting(), MUSIC_RATE)
    OUT = voice_out
    for name, phrase in VOICES.items():
        write(name + ".wav", voice(phrase), MUSIC_RATE)
