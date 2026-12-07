"""Synthesise the game's first sound effects (pure Python, no third-party packages).

Writes mono 16-bit WAVs into godot/assets/audio/sfx/. A file that already exists is never overwritten,
because a sound may since have been replaced or approved; pass --force to redo one, or the names to
redo only those:

    python3 .claude/skills/make-sound/make_sounds.py                 # only what is missing
    python3 .claude/skills/make-sound/make_sounds.py --force tap      # redo tap.wav
"""

import math
import random
import struct
import sys
import wave
from pathlib import Path

RATE = 44100
OUT = Path(__file__).resolve().parents[3] / "godot" / "assets" / "audio" / "sfx"


def lowpass(x, cutoff):
    a = 1.0 - math.exp(-2.0 * math.pi * cutoff / RATE)
    y, out = 0.0, []
    for v in x:
        y += a * (v - y)
        out.append(y)
    return out


def highpass(x, cutoff):
    return [v - w for v, w in zip(x, lowpass(x, cutoff))]


def normalise(x, peak):
    top = max(abs(v) for v in x) or 1.0
    return [v * peak / top for v in x]


def fade_edges(x, seconds=0.008):
    n = int(RATE * seconds)
    for i in range(min(n, len(x))):
        k = i / n
        x[i] *= k
        x[-1 - i] *= k
    return x


def save(name, samples):
    OUT.mkdir(parents=True, exist_ok=True)
    with wave.open(str(OUT / name), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(b"".join(struct.pack("<h", int(max(-1.0, min(1.0, v)) * 32767)) for v in samples))


def tap():
    """A soft finger tap on wood: a short falling tone and a speck of noise."""
    rng = random.Random(7)
    n = int(RATE * 0.10)
    out = []
    for i in range(n):
        t = i / RATE
        phase = 380 * t + 320 * (1 - math.exp(-t * 40)) / 40     # falls from 700 Hz to 380 Hz
        tone = math.sin(2 * math.pi * phase)
        click = rng.uniform(-1.0, 1.0) * math.exp(-t * 700)
        out.append((tone * 0.8 + click * 0.35) * math.exp(-t * 55))
    return fade_edges(normalise(out, 0.5), 0.004)


def bell_note(freq, length, partials):
    out = [0.0] * int(RATE * length)
    for ratio, amp, decay in partials:
        for i in range(len(out)):
            t = i / RATE
            out[i] += amp * math.sin(2 * math.pi * freq * ratio * t) * math.exp(-t * decay)
    return out


def bell_success():
    """Two soft bronze-bell strokes, the second a fifth above: a small rising chime."""
    partials = [(0.5, 0.35, 2.4), (1.0, 1.0, 3.0), (1.2, 0.45, 3.8), (1.5, 0.3, 4.4),
                (2.0, 0.35, 4.8), (2.76, 0.25, 6.5), (4.1, 0.12, 10.0)]
    first = bell_note(660.0, 1.7, partials)
    second = bell_note(990.0, 1.7, partials)
    out = [0.0] * int(RATE * 1.7)
    for i, v in enumerate(first):
        out[i] += v
    gap = int(RATE * 0.16)
    for i in range(len(out) - gap):
        out[gap + i] += second[i] * 0.85
    out = [v * min(1.0, i / (RATE * 0.004)) for i, v in enumerate(out)]
    return fade_edges(normalise(out, 0.5), 0.03)


SOUNDS = {
    "tap.wav": tap,
    "bell_success.wav": bell_success,
}


# ---------------------------------------------------------------- the rest of the sounds

def noise(seconds, seed):
    rng = random.Random(seed)
    return [rng.uniform(-1.0, 1.0) for _ in range(int(RATE * seconds))]


def shaped(x, attack, decay, power=1.0):
    """Multiply by an envelope: a linear attack, then an exponential fall (decay per second)."""
    out = []
    for i, v in enumerate(x):
        t = i / RATE
        a = min(1.0, t / attack) if attack > 0 else 1.0
        out.append(v * a * math.exp(-t * decay) ** power)
    return out


def swell(x, peak_at=0.5, power=1.5):
    """A rise and fall over the whole length (peak_at as a fraction of it)."""
    n = len(x)
    out = []
    for i, v in enumerate(x):
        k = i / n
        k = k / peak_at if k < peak_at else (1 - k) / (1 - peak_at)
        out.append(v * max(0.0, k) ** power)
    return out


def band(x, low, high):
    return lowpass(highpass(x, low), high)


def tone(freq, seconds, decay, glide=0.0):
    """A sine that dies away; `glide` is the fraction of the pitch it falls by."""
    out = []
    phase = 0.0
    for i in range(int(RATE * seconds)):
        t = i / RATE
        phase += 2 * math.pi * freq * (1 - glide * min(1.0, t / seconds)) / RATE
        out.append(math.sin(phase) * math.exp(-t * decay))
    return out


def mix(*parts):
    n = max(len(p) for p in parts)
    return [sum(p[i] for p in parts if i < len(p)) for i in range(n)]


def delayed(x, seconds, gain=1.0):
    return [0.0] * int(RATE * seconds) + [v * gain for v in x]


def pluck(freq, seconds, seed=3):
    """A plucked string (Karplus-Strong): a lyre note."""
    rng = random.Random(seed)
    n = int(RATE / freq)
    ring = [rng.uniform(-1.0, 1.0) for _ in range(n)]
    out = []
    for i in range(int(RATE * seconds)):
        v = ring[i % n]
        ring[i % n] = 0.4985 * (v + ring[(i + 1) % n])
        out.append(v)
    return out


def paper(seconds, seed):
    return fade_edges(normalise(swell(band(noise(seconds, seed), 1500, 6500), 0.45, 1.2), 0.5), 0.02)


def thud(freq, seconds, decay):
    body = tone(freq, seconds, decay, 0.4)
    knock = shaped(lowpass(noise(seconds, 5), 900), 0.0, 60)
    return fade_edges(normalise(mix(body, [v * 0.5 for v in knock]), 0.5), 0.004)


def clack(freq):
    wood = tone(freq, 0.12, 45, 0.2)
    tick = shaped(band(noise(0.12, 8), 1500, 5000), 0.0, 120)
    return fade_edges(normalise(mix(wood, [v * 0.7 for v in tick]), 0.5), 0.003)


def whoosh(seconds, low, high, seed, peak_at=0.4):
    return fade_edges(normalise(swell(band(noise(seconds, seed), low, high), peak_at, 1.3), 0.5), 0.02)


def chip(seed):
    tick = shaped(band(noise(0.08, seed), 1800, 7000), 0.0, 90)
    ring = tone(1450 + 90 * seed, 0.08, 70)
    return fade_edges(normalise(mix(tick, [v * 0.4 for v in ring]), 0.5), 0.002)


def wet(seconds, seed, low, high, drops):
    """Running water: bandpassed noise with a flicker of rising bubbles."""
    base = band(noise(seconds, seed), low, high)
    rng = random.Random(seed)
    out = [v * (0.5 + 0.5 * math.sin(2 * math.pi * 7 * i / RATE)) for i, v in enumerate(base)]
    for _ in range(drops):
        at = rng.uniform(0.0, seconds - 0.1)
        bubble = tone(rng.uniform(500, 1300), 0.07, 45, -0.8)
        for i, v in enumerate(bubble):
            j = int(at * RATE) + i
            if j < len(out):
                out[j] += v * 0.35
    return out


def hint_bell():
    partials = [(1.0, 1.0, 2.2), (2.0, 0.4, 3.0), (2.76, 0.3, 4.0), (4.1, 0.1, 7.0)]
    return fade_edges(normalise(bell_note(330.0, 1.8, partials), 0.5), 0.03)


def complete():
    notes = [pluck(f, 1.6, i) for i, f in enumerate((392.0, 494.0, 587.0, 784.0))]
    out = []
    for i, n in enumerate(notes):
        out = mix(out, delayed(n, 0.16 * i, 1.0)) if out else n
    bell = delayed(bell_note(784.0, 1.6, [(1.0, 1.0, 3.0), (2.0, 0.3, 4.5), (2.76, 0.2, 6.0)]), 0.5, 0.5)
    return fade_edges(normalise(mix(out, bell), 0.5), 0.04)


def kneel():
    cloth = swell(lowpass(noise(0.5, 13), 900), 0.35, 1.4)
    rustle = swell(band(noise(0.5, 14), 1200, 4500), 0.3, 1.5)
    return fade_edges(normalise(mix(cloth, [v * 0.5 for v in rustle]), 0.5), 0.03)


def write():
    """A reed pen on papyrus (0.55 s): three quick dry strokes of different length, the last with a small flick."""
    def stroke(seconds, seed, gain):
        x = swell(band(noise(seconds, seed), 1800, 7500), 0.45, 0.7)
        return [v * gain for v in x]
    return fade_edges(normalise(mix(stroke(0.13, 101, 1.0), delayed(stroke(0.15, 103, 0.8), 0.17),
                                    delayed(stroke(0.2, 107, 0.9), 0.37), delayed(stroke(0.05, 109, 0.5), 0.52)), 0.45), 0.006)


def shimmer():
    parts = [delayed(tone(f, 1.6, 2.2), 0.06 * i, 0.5) for i, f in enumerate((880.0, 1175.0, 1568.0, 1976.0, 2349.0))]
    return fade_edges(normalise(swell(mix(*parts), 0.3, 1.0), 0.45), 0.05)


def creak():
    n = int(RATE * 1.2)
    out = []
    phase = 0.0
    for i in range(n):
        t = i / RATE
        freq = 70 + 25 * math.sin(2 * math.pi * 3.2 * t) + 18 * t
        phase += 2 * math.pi * freq / RATE
        out.append((math.sin(phase) + 0.5 * math.sin(2.02 * phase) + 0.3 * math.sin(3.1 * phase)) * math.sin(math.pi * t / 1.2) ** 0.8)
    grit = swell(band(noise(1.2, 21), 300, 1500), 0.5, 1.0)
    return fade_edges(normalise(mix(out, [v * 0.35 for v in grit]), 0.5), 0.05)


def growl():
    """A crocodile: a low rasping grunt (a deep buzz with a fast flutter), falling in pitch."""
    n = int(RATE * 0.8)
    out = []
    phase = 0.0
    for i in range(n):
        t = i / RATE
        phase += 2 * math.pi * (95 - 30 * t) / RATE
        flutter = 0.55 + 0.45 * math.sin(2 * math.pi * 28 * t)
        body = math.sin(phase) + 0.6 * math.sin(2 * phase) + 0.4 * math.sin(3 * phase)
        out.append(body * flutter)
    rasp = band(noise(0.8, 101), 120, 700)
    return fade_edges(normalise(swell(mix(out, [v * 0.5 for v in rasp]), 0.25, 0.8), 0.5), 0.03)


def bray():
    """A donkey: the in-breath squeal rising, the out-breath groan falling, twice (hee-haw)."""
    def voice(f0, f1, seconds, shake):
        out = []
        phase = 0.0
        n = int(RATE * seconds)
        for i in range(n):
            t = i / RATE
            k = i / n
            f = (f0 + (f1 - f0) * k) * (1 + shake * math.sin(2 * math.pi * 9 * t))
            phase += 2 * math.pi * f / RATE
            saw = sum(math.sin(h * phase) / h for h in range(1, 7))
            out.append(saw * math.sin(math.pi * k) ** 0.6)
        return out
    parts = []
    at = 0.0
    for squeal, groan in ((620, 900), (560, 800)):
        parts.append(delayed(voice(squeal, groan, 0.32, 0.015), at))
        parts.append(delayed(voice(430, 200, 0.4, 0.04), at + 0.32))
        at += 0.75
    return fade_edges(normalise(lowpass(mix(*parts), 3500), 0.5), 0.02)


def struck_snake():
    """A snake speared: a short, sharp squeal falling in pitch over a burst of hiss (0.3 s)."""
    voice = tone(1700, 0.3, 9, 0.65)
    vibrato = [v * (0.7 + 0.3 * math.sin(2 * math.pi * 40 * i / RATE)) for i, v in enumerate(voice)]
    spit = shaped(band(noise(0.3, 111), 3000, 8500), 0.0, 12)
    return fade_edges(normalise(mix(vibrato, [v * 0.8 for v in spit]), 0.5), 0.004)


def struck_beetle():
    """A beetle speared: a dry crunch and a thin squeak (0.25 s)."""
    crunch = mix(clack(900.0), delayed(clack(1300.0), 0.025, 0.7), delayed(chip(2), 0.05, 0.6))
    squeak = [v * 0.5 for v in tone(2600, 0.2, 18, 0.5)]
    return fade_edges(normalise(mix(crunch, delayed(squeak, 0.03)), 0.5), 0.003)


def struck_croc():
    """A crocodile speared: a short low bark with a rasp (0.4 s)."""
    n = int(RATE * 0.4)
    out = []
    phase = 0.0
    for i in range(n):
        t = i / RATE
        phase += 2 * math.pi * (150 - 110 * t) / RATE
        body = math.sin(phase) + 0.7 * math.sin(2 * phase) + 0.5 * math.sin(3 * phase)
        out.append(body * math.exp(-t * 7))
    rasp = shaped(band(noise(0.4, 113), 150, 900), 0.0, 8)
    return fade_edges(normalise(mix(out, [v * 0.8 for v in rasp]), 0.5), 0.004)


def struck_apep():
    """Apep pressed down: a deep roar that falls into a rumble (0.9 s)."""
    n = int(RATE * 0.9)
    out = []
    phase = 0.0
    for i in range(n):
        t = i / RATE
        phase += 2 * math.pi * (90 - 45 * t) / RATE
        flutter = 0.6 + 0.4 * math.sin(2 * math.pi * 22 * t)
        out.append((math.sin(phase) + 0.6 * math.sin(2 * phase)) * flutter * math.exp(-t * 3))
    rumble = shaped(lowpass(noise(0.9, 117), 400), 0.0, 3)
    return fade_edges(normalise(mix(out, [v * 0.9 for v in rumble]), 0.55), 0.01)


def bearer_hurt():
    """The spear-bearer bitten: a digital 'ouch', three falling square-wave steps, bit-crushed (0.24 s)."""
    out = []
    for freq in (880.0, 660.0, 440.0):
        for i in range(int(RATE * 0.08)):
            t = i / RATE
            out.append((1.0 if math.sin(2 * math.pi * freq * t) >= 0 else -1.0) * math.exp(-t * 14))
    crushed = [round(v * 6) / 6 for v in out]
    return fade_edges(normalise(crushed, 0.4), 0.003)


def scuttle():
    rng = random.Random(31)
    out = [0.0] * int(RATE * 0.6)
    for k in range(14):
        at = int((k * 0.04 + rng.uniform(0, 0.012)) * RATE)
        for i, v in enumerate(chip(rng.randint(1, 5))):
            if at + i < len(out):
                out[at + i] += v * rng.uniform(0.4, 1.0)
    return normalise(out, 0.45)


def _smooth(k):
    k = max(0.0, min(1.0, k))
    return k * k * (3 - 2 * k)


def ending_pour():
    """The Survival ending's two streams (7 s, from the moment the pour begins): a thin hiss as the water
    leaves the pots and falls (0.15 to 0.7 s), then a steady running pour that pulses about 2.4 times a
    second, as the drawn streams do, and gives way over the last second to the wave."""
    seconds = 7.0
    n = int(RATE * seconds)
    run = wet(seconds, 211, 700, 4600, 90)
    hiss = band(noise(seconds, 213), 3000, 8000)
    out = []
    for i in range(n):
        t = i / RATE
        fall = _smooth((t - 0.15) / 0.55)                      # the head falls, then the water runs
        steady = _smooth((t - 0.6) / 0.5)
        pulse = 0.82 + 0.18 * math.sin(2 * math.pi * 2.4 * t)
        away = 1.0 - 0.6 * _smooth((t - 5.8) / 1.2)              # the wave takes over
        out.append((run[i] * steady * pulse + hiss[i] * 0.35 * fall * (1.0 - 0.6 * steady)) * away)
    return fade_edges(normalise(out, 0.4), 0.05)


def ending_wave():
    """The Survival ending's wave (4.8 s, from the moment it starts to rise): a low rumble and a roar of water
    that grow with the rise (slow, fast, slow, as the picture does over 4 s), a slosh that slows, more bubbles
    near the top, and a tail as the screen fills."""
    rise = 4.0
    seconds = 4.8
    n = int(RATE * seconds)
    low = lowpass(noise(seconds, 221), 220)
    roar = band(noise(seconds, 223), 300, 3200)
    spray = band(noise(seconds, 227), 2500, 7000)
    out = []
    for i in range(n):
        t = i / RATE
        up = _smooth(t / rise)                                   # how much of the screen the water has covered
        tail = 1.0 - 0.7 * _smooth((t - rise) / (seconds - rise))
        slosh = 0.75 + 0.25 * math.sin(2 * math.pi * (3.4 - 2.0 * up) * t)
        out.append((low[i] * (0.4 + 1.2 * up) + roar[i] * 0.8 * up * slosh + spray[i] * 0.25 * up * up) * tail)
    rng = random.Random(229)
    for _ in range(46):                                          # bubbles, more of them as it rises
        at = rise * rng.random() ** 0.6
        bubble = tone(rng.uniform(450, 1400), 0.07, 45, -0.8)
        for j, v in enumerate(bubble):
            k = int(at * RATE) + j
            if k < n:
                out[k] += v * 0.25 * (0.3 + _smooth(at / rise))
    return fade_edges(normalise(out, 0.45), 0.08)


def sizzle():
    """Water on a hot plate (1.2 s): a bright hiss that bursts and dies away, crackling with pops, over a few bubbles."""
    seconds = 1.2
    hiss = shaped(band(noise(seconds, 101), 2500, 9000), 0.01, 3.2)
    rng = random.Random(103)
    out = [v * (0.7 + 0.3 * math.sin(2 * math.pi * 23 * i / RATE)) for i, v in enumerate(hiss)]
    for _ in range(70):                                    # crackles, thick at first
        at = seconds * rng.random() ** 2.2
        pop = shaped(band(noise(0.012, rng.randint(0, 9999)), 1500, 8000), 0.0, 300)
        g = rng.uniform(0.6, 1.4) * math.exp(-at * 2.5)
        for j, v in enumerate(pop):
            k = int(at * RATE) + j
            if k < len(out):
                out[k] += v * g
    for _ in range(6):
        at = rng.uniform(0.0, 0.4)
        for j, v in enumerate(tone(rng.uniform(600, 1300), 0.06, 50, -0.8)):
            k = int(at * RATE) + j
            if k < len(out):
                out[k] += v * 0.2
    return fade_edges(normalise(out, 0.45), 0.05)


NEW_SOUNDS = {
    "sizzle.wav": sizzle,
    "ending_pour.wav": ending_pour,
    "ending_wave.wav": ending_wave,
    "unroll.wav": lambda: paper(0.9, 41),
    "paper.wav": lambda: paper(0.35, 43),
    "complete.wav": complete,
    "pickup.wav": lambda: fade_edges(normalise(mix(swell(band(noise(0.18, 51), 900, 4000), 0.3, 1.3), [v * 0.3 for v in tone(420, 0.18, 25, -0.3)]), 0.5), 0.01),
    "drop.wav": lambda: thud(150.0, 0.22, 22),
    "thud.wav": lambda: thud(95.0, 0.4, 12),
    "hint.wav": hint_bell,
    "clack.wav": lambda: clack(420.0),
    "topple.wav": lambda: fade_edges(normalise(mix(clack(300.0), delayed(clack(360.0), 0.11, 0.7), delayed(clack(260.0), 0.23, 0.5), delayed(clack(330.0), 0.34, 0.35)), 0.5), 0.003),
    "water.wav": lambda: fade_edges(normalise(wet(1.6, 61, 700, 4200, 18), 0.4), 0.06),
    "chip_1.wav": lambda: chip(1),
    "chip_2.wav": lambda: chip(2),
    "chip_3.wav": lambda: chip(3),
    "kneel.wav": kneel,
    "thrust.wav": lambda: whoosh(0.22, 700, 5000, 67, 0.35),
    "hiss.wav": lambda: whoosh(0.8, 3500, 9000, 71, 0.3),
    "scuttle.wav": scuttle,
    "rumble.wav": lambda: fade_edges(normalise(swell(lowpass(noise(1.6, 73), 160), 0.4, 1.0), 0.5), 0.1),
    "expand.wav": lambda: whoosh(0.7, 200, 2500, 79, 0.55),
    "catch.wav": lambda: clack(560.0),
    "plop.wav": lambda: fade_edges(normalise(mix(tone(300, 0.18, 22, -0.9), [v * 0.3 for v in shaped(lowpass(noise(0.18, 83), 700), 0, 40)]), 0.5), 0.004),
    "sign_lost.wav": lambda: fade_edges(normalise(bell_note(196.0, 1.4, [(1.0, 1.0, 3.2), (2.0, 0.4, 4.4), (2.76, 0.25, 6.0)]), 0.5), 0.03),
    "wind.wav": lambda: whoosh(1.0, 400, 3200, 89, 0.5),
    "sail_return.wav": lambda: fade_edges(normalise(mix(swell(band(noise(0.7, 93), 250, 1800), 0.35, 1.4), [v * 0.35 for v in tone(196, 0.7, 4, 0.5)], delayed(tone(294, 0.5, 6, 0.2), 0.18, 0.3)), 0.5), 0.02),
    "splash.wav": lambda: fade_edges(normalise(mix(swell(band(noise(0.9, 97), 600, 5500), 0.2, 1.2), wet(0.9, 98, 900, 3000, 10)), 0.45), 0.04),
    "creak.wav": creak,
    "growl.wav": growl,
    "bray.wav": bray,
    "write.wav": write,
    "shimmer.wav": shimmer,
    "struck_snake.wav": struck_snake,
    "struck_beetle.wav": struck_beetle,
    "struck_croc.wav": struck_croc,
    "struck_apep.wav": struck_apep,
    "bearer_hurt.wav": bearer_hurt,
}
SOUNDS.update(NEW_SOUNDS)


# ---------------------------------------------------------------- the catalogue's WIP rows (2026-12-07)

def at(out, part, seconds, gain=1.0):
    """Add `part` into `out` (grown as needed) from `seconds` on."""
    start = int(RATE * seconds)
    if len(out) < start + len(part):
        out.extend([0.0] * (start + len(part) - len(out)))
    for i, v in enumerate(part):
        out[start + i] += v * gain
    return out


def squeak(freq, seconds, bend, seed, wobble=0.0):
    """One chipmunk syllable: a bright buzzy voice that bends (`bend`: end pitch as a fraction of start),
    rising a little first as a voice does, with an optional shake."""
    rng = random.Random(seed)
    n = int(RATE * seconds)
    lift = rng.uniform(0.04, 0.12)
    out, phase = [], 0.0
    for i in range(n):
        k = i / n
        t = i / RATE
        f = freq * (1 + lift * math.sin(math.pi * min(1.0, k * 2))) * (1 + (bend - 1) * k)
        f *= 1 + wobble * math.sin(2 * math.pi * 11 * t)
        phase += 2 * math.pi * f / RATE
        v = math.sin(phase) + 0.55 * math.sin(2 * phase) + 0.3 * math.sin(3 * phase) + 0.15 * math.sin(4 * phase)
        out.append(v * math.sin(math.pi * k) ** 0.5)
    return out


def babble(syllables, seed, wobble=0.0):
    """Unintelligible chipmunk speech: (start s, length s, pitch Hz, bend) per syllable, with the gaps
    between them as the starts and stops."""
    out = []
    for i, (start, length, freq, bend) in enumerate(syllables):
        at(out, squeak(freq, length, bend, seed + i, wobble), start)
    return fade_edges(normalise(band(out, 250, 5500), 0.45), 0.004)


def driver_count():
    """The ox-driver's count-in 'Ready... and... Heave!': three bursts in the gruffest squeak, the last long and falling."""
    return babble([(0.0, 0.09, 430, 1.1), (0.1, 0.11, 400, 0.9),       # rea-dy
                   (0.36, 0.1, 410, 1.0),                               # and
                   (0.62, 0.34, 470, 0.55)], 301)                        # heave


def lector_standards():
    """The plumed lector: one slowish phrase, then silence so the sign tones carry the order."""
    return babble([(0.0, 0.12, 470, 1.05), (0.14, 0.1, 500, 0.95), (0.27, 0.16, 480, 1.1),
                   (0.5, 0.11, 460, 0.95), (0.63, 0.24, 490, 0.75)], 311)


def lector_offerings():
    """The offering-table lector: three or four calm squeaks, the last lifting as he points."""
    return babble([(0.0, 0.1, 520, 1.0), (0.12, 0.09, 540, 0.95), (0.25, 0.1, 510, 1.0),
                   (0.4, 0.2, 520, 1.35)], 321)


def goose_cry():
    """The goose-bearer crying: the highest, shakiest squeaks climbing as if asking, a break, a falling whimper, a sniffle."""
    out = babble([(0.0, 0.1, 640, 1.05), (0.13, 0.1, 680, 1.05), (0.26, 0.12, 730, 1.1),
                  (0.42, 0.16, 790, 1.15),                                       # ...what do I do?
                  (0.72, 0.36, 820, 0.6)], 331, wobble=0.045)                    # the whimper
    sniff = swell(band(noise(0.14, 337), 2500, 7000), 0.75, 1.2)
    return fade_edges(normalise(at(out, [v * 0.35 for v in sniff], 1.08), 0.45), 0.004)


SIGN_PITCHES = (392.0, 440.0, 523.25, 587.33, 659.26, 783.99, 880.0, 1046.5)   # G pentatonic, rising
WATER_PITCHES = (523.25, 587.33, 659.26, 783.99, 880.0, 1046.5)                 # C pentatonic, rising


def sign_tone(freq):
    """One soft, clear tone for a standard's sign (0.4 s): a sine with a touch of octave, gently struck."""
    body = mix(tone(freq, 0.45, 6.5), [v * 0.18 for v in tone(freq * 2, 0.45, 11)])
    return fade_edges(normalise(shaped(body, 0.012, 0.0), 0.42), 0.04)


def water_note(freq):
    """A pitched water drop for Survival 59's lines (0.45 s): a bubble 'bloop' that settles on its note."""
    out, phase = [], 0.0
    for i in range(int(RATE * 0.45)):
        t = i / RATE
        f = freq * (1 - 0.35 * math.exp(-t * 40))                      # the drop's quick upward bend
        phase += 2 * math.pi * f / RATE
        out.append(math.sin(phase) * math.exp(-t * 7) * (1 - 0.25 * math.sin(2 * math.pi * 6 * t)))
    plink = shaped(band(noise(0.04, int(freq)), 1500, 6000), 0.0, 120)
    return fade_edges(normalise(mix(out, [v * 0.25 for v in plink]), 0.42), 0.004)


def bump():
    """He walks into a wall or barrier (0.18 s): a dull, muffled body bump, softer than the loss thud."""
    body = tone(115, 0.18, 26, 0.3)
    scuff = shaped(lowpass(noise(0.18, 401), 600), 0.0, 45)
    return fade_edges(normalise(mix(body, [v * 0.6 for v in scuff]), 0.45), 0.003)


def refused():
    """A dropped piece is refused and slides back (0.32 s): a short swish falling away, then a light tick as it lands."""
    swish = swell(band(noise(0.26, 411), 700, 3500), 0.25, 1.4)
    fall = [v * 0.25 for v in tone(520, 0.26, 6, 0.45)]
    return fade_edges(normalise(at(mix(swish, fall), clack(640.0), 0.24, 0.45), 0.42), 0.004)


def disabled():
    """A deactivated button is clicked (0.12 s): a dead, muted double tap, lower than the click and with no ring."""
    def dull(freq, seed):
        return mix(tone(freq, 0.06, 90, 0.2), [v * 0.3 for v in shaped(lowpass(noise(0.06, seed), 1200), 0.0, 150)])
    out = at(dull(240, 421), dull(210, 423), 0.06, 0.8)
    return fade_edges(normalise(lowpass(out, 1800), 0.4), 0.003)


def write_new():
    """A new figure written into the Journal (0.95 s): the pen's scratches, then a small clear bell, so it stands out from an update."""
    pen = write()
    ping = bell_note(1318.5, 0.7, [(1.0, 1.0, 5.0), (2.0, 0.25, 8.0), (2.76, 0.12, 11.0)])
    return fade_edges(normalise(at(list(pen), ping, 0.42, 0.22), 0.45), 0.02)


def view_open():
    """Minigame view opens (0.6 s): an airy swell rising in brightness as the frame slides out, with a soft low pluck under it."""
    n = int(RATE * 0.6)
    air = band(noise(0.6, 431), 300, 5000)
    out = []
    y = 0.0
    for i in range(n):
        k = i / n
        cut = 400 + 3600 * k                                           # the noise brightens as it opens
        a = 1.0 - math.exp(-2.0 * math.pi * cut / RATE)
        y += a * (air[i] - y)
        out.append(y * math.sin(math.pi * min(1.0, k * 1.3)) ** 1.2)
    pluck_low = [v * 0.35 for v in pluck(196.0, 0.6, 433)]
    return fade_edges(normalise(mix(out, pluck_low), 0.4), 0.02)


def view_close():
    """Minigame view closes (0.6 s): the mirror of the open, dimming as the frame slides back."""
    return fade_edges(normalise(list(reversed(view_open())), 0.4), 0.02)


def beat():
    """A shared beat (0.2 s): a soft frame-drum knock, for each [space] in the Prologue balance."""
    skin = tone(140, 0.2, 18, 0.35)
    slap = shaped(band(noise(0.2, 441), 300, 2500), 0.0, 70)
    return fade_edges(normalise(mix(skin, [v * 0.45 for v in slap]), 0.45), 0.003)


def creak_faint():
    """A mummiform rocking harder (0.5 s): a short, faint wooden creak."""
    n = int(RATE * 0.5)
    out, phase = [], 0.0
    for i in range(n):
        t = i / RATE
        phase += 2 * math.pi * (180 + 60 * math.sin(2 * math.pi * 2.0 * t)) / RATE
        grain = 0.6 + 0.4 * math.sin(2 * math.pi * 47 * t)               # the stick-slip of wood
        out.append((math.sin(phase) + 0.5 * math.sin(2.03 * phase)) * grain * math.sin(math.pi * t / 0.5) ** 1.2)
    return fade_edges(normalise(band(out, 120, 2500), 0.3), 0.03)


def tip():
    """A mummiform tips over its corner (0.55 s): a creak as it leans, turning into a falling swish."""
    lean = creak_faint()[: int(RATE * 0.3)]
    swish = whoosh(0.35, 400, 2500, 451, 0.7)
    return fade_edges(normalise(at(list(lean), swish, 0.2, 0.9), 0.45), 0.01)


def settle():
    """A fallen mummiform lies still (0.45 s): a small rattle that dies away and a puff of dust."""
    rattle = mix(clack(300.0), delayed(clack(340.0), 0.07, 0.45), delayed(clack(320.0), 0.13, 0.2))
    dust = swell(band(noise(0.45, 461), 1200, 5000), 0.2, 1.6)
    return fade_edges(normalise(mix(rattle, [v * 0.35 for v in dust]), 0.4), 0.01)


def head_drop():
    """A head falls off (0.55 s): one heavy dull thud, with a small second bump as it settles."""
    big = thud(78.0, 0.55, 8)
    small = thud(105.0, 0.2, 25)
    return fade_edges(normalise(at(list(big), small, 0.16, 0.3), 0.5), 0.004)


def buzz():
    """The shadows growing on the blocks (1.5 s, Survival 50's SHADOW): a very light buzz that swells with the red."""
    n = int(RATE * 1.5)
    out, phase = [], 0.0
    for i in range(n):
        t = i / RATE
        phase += 2 * math.pi * 110 / RATE
        v = sum(math.sin(h * phase) / h for h in range(1, 9))                    # a soft sawtooth hum
        out.append(v * (0.15 + 0.85 * (t / 1.5) ** 1.5) * (0.85 + 0.15 * math.sin(2 * math.pi * 8 * t)))
    return fade_edges(normalise(band(out, 150, 2200), 0.3), 0.05)


def knives():
    """The knives drop on the blocks (0.45 s, KNIFE_FALL): a whoosh falling in pitch, ending in a thin blade ring."""
    n = int(RATE * 0.45)
    air = band(noise(0.45, 471), 600, 7000)
    out, y = [], 0.0
    for i in range(n):
        k = i / n
        a = 1.0 - math.exp(-2.0 * math.pi * (5000 - 3800 * k) / RATE)
        y += a * (air[i] - y)
        out.append(y * math.sin(math.pi * min(1.0, k * 1.15)) ** 1.3)
    return fade_edges(normalise(mix(out, [v * 0.12 for v in tone(2400, 0.45, 5, 0.3)]), 0.45), 0.01)


def crouch():
    """He crouches (0.25 s, tentative): a quick cloth rustle going down."""
    return fade_edges(normalise(mix(swell(lowpass(noise(0.25, 481), 1000), 0.3, 1.3),
                                    [v * 0.4 for v in swell(band(noise(0.25, 483), 1500, 5000), 0.25, 1.5)]), 0.35), 0.01)


def warn():
    """A side knife is coming (0.35 s, tentative): two quick high metal tings."""
    ting = bell_note(1760.0, 0.25, [(1.0, 1.0, 14.0), (2.76, 0.3, 22.0)])
    return fade_edges(normalise(at(list(ting), ting, 0.11, 0.8), 0.35), 0.005)


def zip_():
    """The side knife crosses the screen (1.0 s, tentative): a fast whistling zip that rises and falls past him."""
    n = int(RATE * 1.0)
    out, phase = [], 0.0
    air = band(noise(1.0, 491), 1500, 8000)
    for i in range(n):
        k = i / n
        f = 1500 + 900 * math.exp(-((k - 0.5) / 0.15) ** 2)                   # higher as it passes
        phase += 2 * math.pi * f / RATE
        env = math.exp(-((k - 0.5) / 0.2) ** 2)
        out.append((0.35 * math.sin(phase) + air[i]) * env)
    return fade_edges(normalise(out, 0.4), 0.02)


WIP_SOUNDS = {
    "bump.wav": bump,
    "refused.wav": refused,
    "disabled.wav": disabled,
    "write_new.wav": write_new,
    "view_open.wav": view_open,
    "view_close.wav": view_close,
    "beat.wav": beat,
    "creak_faint.wav": creak_faint,
    "tip.wav": tip,
    "knock.wav": lambda: clack(230.0),
    "settle.wav": settle,
    "driver_count.wav": driver_count,
    "driver_call.wav": lambda: babble([(0.0, 0.1, 440, 0.8)], 305),
    "lector_standards.wav": lector_standards,
    "lector_offerings.wav": lector_offerings,
    "goose_cry.wav": goose_cry,
    "head_drop.wav": head_drop,
    "buzz.wav": buzz,
    "knives.wav": knives,
    "crouch.wav": crouch,
    "warn.wav": warn,
    "zip.wav": zip_,
}
for _i, _f in enumerate(SIGN_PITCHES):
    WIP_SOUNDS["sign_%d.wav" % (_i + 1)] = lambda f=_f: sign_tone(f)
for _i, _f in enumerate(WATER_PITCHES):
    WIP_SOUNDS["water_note_%d.wav" % (_i + 1)] = lambda f=_f: water_note(f)
SOUNDS.update(WIP_SOUNDS)



def main(argv):
    force = "--force" in argv
    names = [a if a.endswith(".wav") else a + ".wav" for a in argv if not a.startswith("--")]
    unknown = [n for n in names if n not in SOUNDS]
    if unknown:
        sys.exit("Unknown sound: " + ", ".join(unknown) + ". Known: " + ", ".join(SOUNDS))
    for name, make in SOUNDS.items():
        if names and name not in names:
            continue
        if (OUT / name).exists() and not (force and (not names or name in names)):
            print("kept   ", name)
            continue
        save(name, make())
        print("written", name)


main(sys.argv[1:])
