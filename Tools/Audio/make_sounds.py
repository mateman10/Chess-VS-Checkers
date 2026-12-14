#!/usr/bin/env python3
"""
Chess VS Checkers! - original sound design (synthesized, royalty free).

Outputs:
  Assets/Audio/CvC_SFX.wav     all sound effects in ONE file ("sound sprite") -> 1 upload to Roblox
  Assets/Audio/CvC_Music.wav   dark electronic seamless lobby music loop            -> 1 upload to Roblox
  Assets/Audio/preview/*.wav   every effect separately (to listen on the PC)
  src/ReplicatedStorage/Shared/Config/SoundSprite.luau   where each effect sits inside CvC_SFX.wav
"""
import os
import wave

import numpy as np

SR = 44100
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
OUT = os.path.join(ROOT, "Assets", "Audio")
rng = np.random.default_rng(7)


# ----------------------------------------------------------------- building blocks
def t_(dur):
    return np.arange(int(SR * dur)) / SR


def env(n, a=0.005, d=0.1, s=0.0, r=0.05, hold=0.0):
    """ADSR envelope with n samples."""
    a_n, d_n, r_n, h_n = int(a * SR), int(d * SR), int(r * SR), int(hold * SR)
    sus_n = max(0, n - a_n - d_n - r_n - h_n)
    parts = [np.linspace(0, 1, max(a_n, 1)), np.ones(h_n), np.linspace(1, s, max(d_n, 1)),
             np.full(sus_n, s), np.linspace(s, 0, max(r_n, 1))]
    e = np.concatenate(parts)
    if len(e) < n:
        e = np.pad(e, (0, n - len(e)))
    return e[:n]


def expdec(n, tau):
    return np.exp(-np.arange(n) / (tau * SR))


def osc(freq, dur, kind="sine", phase=0.0):
    """freq may be a number or an array (pitch sweep)."""
    n = int(SR * dur)
    f = np.full(n, freq, dtype=float) if np.isscalar(freq) else np.asarray(freq, dtype=float)[:n]
    ph = 2 * np.pi * np.cumsum(f) / SR + phase
    if kind == "sine":
        return np.sin(ph)
    if kind == "tri":
        return 2 / np.pi * np.arcsin(np.sin(ph))
    if kind == "square":  # soft (few harmonics)
        return sum(np.sin(ph * k) / k for k in (1, 3, 5, 7)) * 0.9
    if kind == "saw":
        return sum(np.sin(ph * k) / k * (-1) ** (k + 1) for k in range(1, 9)) * 0.6
    raise ValueError(kind)


def sweep(f0, f1, dur, curve="exp"):
    n = int(SR * dur)
    x = np.linspace(0, 1, n)
    if curve == "exp":
        return f0 * (f1 / f0) ** x
    return f0 + (f1 - f0) * x


def noise(dur):
    return rng.uniform(-1, 1, int(SR * dur))


def lowpass(x, cutoff):
    """One-pole low pass (cutoff may be scalar)."""
    a = np.exp(-2 * np.pi * cutoff / SR)
    y = np.empty_like(x)
    acc = 0.0
    b = 1 - a
    for i, v in enumerate(x):
        acc = b * v + a * acc
        y[i] = acc
    return y


def highpass(x, cutoff):
    return x - lowpass(x, cutoff)


def bell(freq, dur, bright=1.0, tau=0.35):
    """Soft bell / marimba-like tone."""
    n = int(SR * dur)
    tt = np.arange(n) / SR
    tone = (np.sin(2 * np.pi * freq * tt)
            + 0.45 * bright * np.sin(2 * np.pi * freq * 2.01 * tt) * expdec(n, tau * 0.5)
            + 0.22 * bright * np.sin(2 * np.pi * freq * 3.98 * tt) * expdec(n, tau * 0.25)
            + 0.10 * bright * np.sin(2 * np.pi * freq * 5.2 * tt) * expdec(n, tau * 0.12))
    return tone * expdec(n, tau) * env(n, a=0.002, d=0.0, s=1.0, r=0.02)


def pluck(freq, dur, tau=0.25):
    n = int(SR * dur)
    x = osc(freq, dur, "saw") * expdec(n, tau)
    return lowpass(x, 1800) * env(n, a=0.003, d=0, s=1, r=0.03)


def brass(freq, dur, vib=True):
    n = int(SR * dur)
    f = np.full(n, freq) * (1 + (0.006 * np.sin(2 * np.pi * 5.5 * t_(dur)) if vib else 0))
    x = osc(f, dur, "saw")
    x = lowpass(x, 2200)
    return x * env(n, a=0.03, d=0.08, s=0.75, r=0.08)


def reverb(x, amount=0.25, length=0.6):
    n = int(SR * length)
    ir = rng.normal(0, 1, n) * np.exp(-np.arange(n) / (SR * length / 5))
    ir = lowpass(ir, 5000)
    ir /= np.sqrt(np.sum(ir ** 2))
    size = len(x) + n
    nfft = 1 << (size - 1).bit_length()
    wet = np.fft.irfft(np.fft.rfft(x, nfft) * np.fft.rfft(ir, nfft), nfft)[:size]
    dry = np.pad(x, (0, n))
    return dry + amount * wet


def mix(*layers):
    n = max(len(l) for l in layers)
    out = np.zeros(n)
    for l in layers:
        out[:len(l)] += l
    return out


def at(x, delay):
    return np.concatenate([np.zeros(int(delay * SR)), x])


def norm(x, peak=0.85):
    x = x - np.mean(x)
    m = np.max(np.abs(x))
    if m > 0:
        x = x / m * peak
    # tiny fade in/out so nothing clicks
    f = min(len(x) // 4, int(0.004 * SR))
    if f > 0:
        x[:f] *= np.linspace(0, 1, f)
        x[-f:] *= np.linspace(1, 0, f)
    return x


def note(name):
    names = {"C": -9, "C#": -8, "D": -7, "D#": -6, "E": -5, "F": -4, "F#": -3, "G": -2, "G#": -1, "A": 0, "A#": 1, "B": 2}
    pitch, octave = name[:-1], int(name[-1])
    return 440.0 * 2 ** ((names[pitch] + (octave - 4) * 12) / 12)


# ----------------------------------------------------------------- sound effects (cinematic / esports style)
def synth(freq, dur, cutoff=2500, detune=0.006, a=0.005, d=0.15, s=0.6, r=0.1):
    """Two detuned saws through a low pass: modern synth tone."""
    n = int(SR * dur)
    x = osc(freq, dur, "saw") + osc(freq * (1 + detune), dur, "saw")
    return lowpass(x * 0.5, cutoff) * env(n, a=a, d=d, s=s, r=r)


def impact(dur=0.5, low=110, gain=1.0):
    """Punchy cinematic hit: sub drop + noise crack."""
    n = int(SR * dur)
    sub = osc(sweep(low, low * 0.4, dur), dur) * expdec(n, dur * 0.25)
    crack = lowpass(noise(dur), 4500) * expdec(n, 0.02)
    return (sub + crack * 0.6) * gain


def whoosh(dur, f0=600, f1=3000, gain=1.0):
    n = int(SR * dur)
    cut = np.linspace(f0, f1, n)
    x = noise(dur)
    y = np.empty_like(x)
    acc = 0.0
    for i, v in enumerate(x):
        a = np.exp(-2 * np.pi * cut[i] / SR)
        acc = (1 - a) * v + a * acc
        y[i] = acc
    y2 = np.empty_like(y)
    acc = 0.0
    for i, v in enumerate(y):
        a = np.exp(-2 * np.pi * cut[i] / SR)
        acc = (1 - a) * v + a * acc
        y2[i] = acc
    y2 /= max(1e-6, np.max(np.abs(y2)))
    return highpass(y2, 300) * env(n, a=dur * 0.6, d=dur * 0.35, s=0, r=dur * 0.05) * gain


def metal(freq, dur, tau=0.25):
    """Inharmonic metallic ring (shield / armour)."""
    n = int(SR * dur)
    tt = np.arange(n) / SR
    ratios = [1.0, 2.32, 3.67, 5.21]
    x = sum(np.sin(2 * np.pi * freq * r_ * tt) * expdec(n, tau / (1 + i * 0.6)) / (1 + i) for i, r_ in enumerate(ratios))
    return x


def sfx_ui_click():
    d = 0.05
    n = int(SR * d)
    return norm(osc(2200, d) * expdec(n, 0.008) + lowpass(noise(d), 6000) * expdec(n, 0.002) * 0.3, 0.45)


def sfx_ui_hover():
    d = 0.03
    return norm(osc(3200, d) * expdec(int(SR * d), 0.005), 0.2)


def sfx_notify():
    return norm(reverb(mix(synth(note("E5"), 0.18, 3000, s=0.3, r=0.08), at(synth(note("B5"), 0.3, 3200, s=0.3, r=0.15), 0.09)), 0.25), 0.55)


def sfx_match_found():
    rise = whoosh(0.9, 400, 6000, 0.5)
    stab = at(mix(*[synth(note(nn), 0.8, 2800, s=0.5, r=0.4) for nn in ("A3", "E4", "A4", "C5")]), 0.9)
    hit = at(impact(0.8, 90, 1.2), 0.9)
    return norm(reverb(mix(rise, stab, hit), 0.3, 1.0), 0.9)


def sfx_select():
    d = 0.06
    n = int(SR * d)
    return norm(lowpass(osc(1250, d, "square"), 3500) * expdec(n, 0.015), 0.45)


def sfx_move():
    # weighty stone piece placed on the board
    d = 0.22
    n = int(SR * d)
    body = osc(sweep(260, 170, d), d) * expdec(n, 0.045) + 0.6 * osc(640, d) * expdec(n, 0.02) + 0.25 * osc(1450, d) * expdec(n, 0.01)
    click = lowpass(highpass(noise(d), 800), 4000) * expdec(n, 0.003) * 0.4
    return norm(reverb(body + click, 0.15, 0.4), 0.8)


def sfx_hop():
    return norm(whoosh(0.2, 500, 3500, 1.0), 0.55)


def sfx_land():
    d = 0.18
    n = int(SR * d)
    return norm(osc(sweep(150, 70, d), d) * expdec(n, 0.05) + lowpass(noise(d), 2500) * expdec(n, 0.008) * 0.5, 0.75)


def sfx_bonk():
    # hard knockout hit: sub boom + crack + short metal ring + reverb tail
    hit = impact(0.7, 120, 1.0)
    ring_ = metal(420, 0.6, 0.18) * 0.35
    return norm(reverb(mix(hit, ring_), 0.3, 0.8), 0.95)


def sfx_crack():
    d = 0.6
    n = int(SR * d)
    burst = lowpass(highpass(noise(d), 1800), 6000) * expdec(n, 0.04) * 0.5
    shards = mix(*[at(metal(f, 0.35, 0.08) * 0.25, dl) for f, dl in [(2100, 0.0), (2900, 0.03), (2500, 0.07), (3400, 0.1), (1900, 0.14)]])
    return norm(reverb(mix(burst, shards, impact(0.3, 200, 0.5)), 0.3, 0.6), 0.8)


def sfx_squish():
    # CRUSH: heavy crunch
    d = 0.45
    n = int(SR * d)
    crunch = lowpass(lowpass(np.tanh(lowpass(noise(d), 1500) * 4), 2200), 2200) * env(n, a=0.005, d=0.4, s=0, r=0.04) * 0.8
    return norm(mix(crunch, impact(0.45, 80, 1.0)), 0.9)


def sfx_boing():
    # BLOCKED: shield clang
    d = 0.8
    clang = metal(660, d, 0.35)
    hit = lowpass(noise(0.05), 5000) * expdec(int(SR * 0.05), 0.006)
    return norm(reverb(mix(clang, hit * 0.6), 0.3, 0.7), 0.8)


def sfx_teleport():
    d = 0.7
    n = int(SR * d)
    rise = synth(sweep(200, 1600, d), d, 3500, a=0.05, d=0.5, s=0, r=0.1)
    return norm(reverb(mix(rise * 0.7, whoosh(d, 800, 5000, 0.4)), 0.35, 0.7), 0.75)


def sfx_slide():
    return norm(mix(whoosh(0.35, 1500, 5000, 0.7), metal(1800, 0.35, 0.1) * 0.08), 0.5)


def sfx_goo():
    # Tar Trap armed: mechanical click + low hum
    d = 0.4
    n = int(SR * d)
    clk = lowpass(noise(0.03), 5000) * expdec(int(SR * 0.03), 0.004)
    hum = lowpass(osc(110, d, "saw"), 600) * env(n, a=0.02, d=0.35, s=0, r=0.03) * 0.6
    return norm(mix(clk, at(clk * 0.7, 0.06), hum), 0.7)


def sfx_freeze():
    return norm(reverb(mix(*[at(metal(f, 0.7, 0.3) * 0.5, i * 0.05) for i, f in enumerate([2600, 2100, 1750, 1300])]), 0.4, 0.9), 0.6)


def sfx_collapse():
    d = 1.8
    n = int(SR * d)
    rumble = lowpass(noise(d), 160) * env(n, a=0.05, d=1.6, s=0, r=0.1) * 3
    boom = impact(1.6, 60, 1.5)
    debris = mix(*[at(lowpass(noise(0.08), 3000) * expdec(int(SR * 0.08), 0.015) * rng.uniform(0.3, 0.8), rng.uniform(0.1, 1.4)) for _ in range(16)])
    return norm(reverb(mix(rumble, boom, debris), 0.35, 1.0), 0.95)


def sfx_tick():
    d = 0.04
    n = int(SR * d)
    return norm(osc(1800, d) * expdec(n, 0.005), 0.35)


def sfx_error():
    d = 0.22
    n = int(SR * d)
    buzz = lowpass(osc(140, d, "square"), 900) * env(n, a=0.005, d=0.05, s=0.8, r=0.05)
    gate = (np.sin(2 * np.pi * 9 * t_(d)) > -0.2).astype(float)
    return norm(buzz * gate, 0.45)


def sfx_jumppad():
    d = 0.55
    n = int(SR * d)
    rise = osc(sweep(150, 700, d), d, "tri") * env(n, a=0.01, d=0.5, s=0, r=0.04) * 0.5
    return norm(mix(rise, whoosh(d, 600, 5000, 0.8)), 0.7)


# ----------------------------------------------------------------- jingles (synth fanfares)
def stab(notes, dur, cutoff=3000):
    return mix(*[synth(note(nn), dur, cutoff, s=0.55, r=min(0.3, dur * 0.4)) for nn in notes])


def j_your_turn():
    return norm(reverb(mix(synth(note("A4"), 0.12, 3500, s=0.4, r=0.05), at(synth(note("E5"), 0.35, 3500, s=0.4, r=0.2), 0.1)), 0.3), 0.6)


def j_ability():
    return norm(reverb(mix(*[at(synth(note(nn), 0.16, 3500, s=0.4, r=0.08), i * 0.06) for i, nn in enumerate(["A4", "C5", "E5"])]), 0.3), 0.65)


def j_ultimate():
    rise = whoosh(0.6, 300, 7000, 0.6)
    chord = at(stab(["A3", "E4", "A4", "C5", "E5"], 0.9, 3500), 0.6)
    return norm(reverb(mix(rise, chord, at(impact(0.9, 70, 1.4), 0.6)), 0.35, 1.0), 0.95)


def j_crown():
    hits = mix(at(stab(["E4", "B4"], 0.14), 0), at(stab(["G4", "D5"], 0.14), 0.15), at(stab(["A4", "E5", "A5"], 0.7), 0.3))
    return norm(reverb(mix(hits, at(metal(2600, 0.6, 0.2) * 0.15, 0.3), at(impact(0.5, 100, 0.8), 0.3)), 0.3, 0.8), 0.85)


def j_crystal():
    return norm(reverb(mix(*[at(metal(f, 0.5, 0.15) * 0.5, i * 0.04) for i, f in enumerate([1320, 1660, 1980, 2640])]), 0.35), 0.55)


def j_combo():
    return norm(reverb(mix(*[at(synth(note(nn), 0.14, 4000, s=0.4, r=0.06), i * 0.05) for i, nn in enumerate(["A4", "C5", "E5", "A5"])]), 0.3), 0.7)


def j_victory():
    seq = [(["A3", "E4", "A4", "C5"], 0.0, 0.45), (["F3", "C4", "F4", "A4"], 0.5, 0.45), (["G3", "D4", "G4", "B4"], 1.0, 0.45),
           (["A3", "E4", "A4", "C#5", "E5"], 1.5, 1.6)]
    chords = mix(*[at(stab(n_, d_, 3200), t0) for n_, t0, d_ in seq])
    drums = mix(*[at(impact(0.5, 90, 1.0), t0) for _, t0, _ in seq])
    shine = at(mix(*[at(metal(f, 0.8, 0.25) * 0.15, i * 0.06) for i, f in enumerate([1760, 2217, 2637])]), 1.5)
    return norm(reverb(mix(chords, drums, shine), 0.3, 1.2), 0.95)


def j_defeat():
    seq = [(["A3", "C4", "E4"], 0.0, 0.5), (["F3", "A3", "C4"], 0.55, 0.5), (["E3", "G#3", "B3"], 1.1, 1.3)]
    chords = mix(*[at(stab(n_, d_, 1400), t0) for n_, t0, d_ in seq])
    boom = at(impact(1.2, 55, 1.2), 1.1)
    return norm(reverb(mix(chords, boom), 0.35, 1.2), 0.8)


def j_draw():
    return norm(reverb(mix(stab(["A3", "E4"], 0.3), at(stab(["A3", "D4"], 0.5), 0.3)), 0.3), 0.65)


EFFECTS = [
    ("UIClick", sfx_ui_click), ("UIHover", sfx_ui_hover), ("Notify", sfx_notify), ("MatchFound", sfx_match_found),
    ("JumpPad", sfx_jumppad), ("Select", sfx_select), ("Move", sfx_move), ("Hop", sfx_hop), ("Land", sfx_land),
    ("Bonk", sfx_bonk), ("Crack", sfx_crack), ("Squish", sfx_squish), ("Boing", sfx_boing), ("Teleport", sfx_teleport),
    ("Slide", sfx_slide), ("Goo", sfx_goo), ("Freeze", sfx_freeze), ("Collapse", sfx_collapse), ("Tick", sfx_tick),
    ("Error", sfx_error),
    ("J_YourTurn", j_your_turn), ("J_Ability", j_ability), ("J_Ultimate", j_ultimate), ("J_Crown", j_crown),
    ("J_Crystal", j_crystal), ("J_Combo", j_combo), ("J_Victory", j_victory), ("J_Defeat", j_defeat), ("J_Draw", j_draw),
]


# ----------------------------------------------------------------- music (dark electronic / synthwave, 118 BPM, A minor)
def make_music():
    bpm = 118
    beat = 60 / bpm
    bars = 16
    total = int(SR * beat * 4 * bars)
    out = np.zeros(total + SR * 3)

    def place(x, time, gain=1.0):
        i = int(time * SR)
        out[i:i + len(x)] += x[: max(0, len(out) - i)] * gain

    prog = [["A3", "C4", "E4"], ["F3", "A3", "C4"], ["C4", "E4", "G4"], ["G3", "B3", "D4"]]
    bass = ["A1", "F1", "C2", "G1"]
    arp_pattern = [0, 1, 2, 1, 0, 2, 1, 2]
    kick = osc(sweep(140, 45, 0.3), 0.3) * expdec(int(SR * 0.3), 0.07)
    clap = lowpass(highpass(noise(0.25), 900), 6000) * expdec(int(SR * 0.25), 0.05) * 0.8
    hat = lowpass(highpass(noise(0.05), 6000), 11000) * expdec(int(SR * 0.05), 0.01)
    duck = 1 - 0.6 * np.exp(-np.arange(int(SR * beat)) / (SR * 0.12))  # sidechain pump
    for bar in range(bars):
        t0 = bar * 4 * beat
        chord = prog[bar % 4]
        section = 0 if bar < 4 else (1 if bar < 12 else 2)
        # pad (detuned saws, slow attack), pumped by the kick
        for nn in chord:
            p = synth(note(nn), beat * 4, 1400, detune=0.008, a=0.3, d=0.5, s=0.7, r=0.4)
            pumped = p * np.resize(np.tile(duck, 5), len(p))
            place(pumped, t0, 0.13)
        # bass (8th notes)
        for k in range(8):
            b = lowpass(osc(note(bass[bar % 4]) * (2 if k % 4 == 3 else 1), beat * 0.45, "saw"), 700)
            b *= env(len(b), a=0.004, d=0.1, s=0.6, r=0.03)
            place(b, t0 + k * beat / 2, 0.28 if section > 0 else 0.15)
        # arpeggio (16ths) from section 1
        if section >= 1:
            for k in range(16):
                nn = chord[arp_pattern[k % 8]]
                f = note(nn) * (2 if section == 2 and k % 4 == 3 else 1) * 2
                a_ = lowpass(osc(f, beat * 0.22, "saw"), 3000) * expdec(int(SR * beat * 0.22), 0.05)
                place(a_, t0 + k * beat / 4, 0.07)
        # lead hook in the last section
        if section == 2:
            hook = [("E5", 0, 1.5), ("D5", 1.5, 0.5), ("C5", 2, 1), ("B4", 3, 1)]
            for nn, st, ln in hook:
                place(synth(note(nn), beat * ln, 2600, a=0.02, d=0.2, s=0.6, r=0.15), t0 + st * beat, 0.1)
        # drums
        for b_ in range(4):
            if section > 0 or b_ in (0, 2):
                place(kick, t0 + b_ * beat, 0.55)
            if section > 0 and b_ in (1, 3):
                place(clap, t0 + b_ * beat, 0.25)
            if section > 0:
                for h in range(2):
                    place(hat, t0 + b_ * beat + beat / 2 * h, 0.07 if h else 0.04)
    music = reverb(out, 0.18, 1.4)
    loop = music[:total].copy()
    tail = music[total:]
    loop[: len(tail)] += tail[: len(loop)]
    return norm(loop, 0.8)


# ----------------------------------------------------------------- write
def write_wav(path, x):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    data = (np.clip(x, -1, 1) * 32767).astype("<i2")
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(data.tobytes())


def main():
    gap = int(SR * 0.25)
    pieces, regions, cursor = [], [], 0
    for name, fn in EFFECTS:
        x = fn()
        write_wav(os.path.join(OUT, "preview", name + ".wav"), x)
        regions.append((name, cursor / SR, len(x) / SR))
        pieces += [x, np.zeros(gap)]
        cursor += len(x) + gap
    sprite = np.concatenate(pieces)
    write_wav(os.path.join(OUT, "CvC_SFX.wav"), sprite)
    music = make_music()
    write_wav(os.path.join(OUT, "CvC_Music.wav"), music)

    lines = ["--[[", "\tSoundSprite — Chess VS Checkers! (ავტომატურად შექმნილია Tools/Audio/make_sounds.py-ით — ხელით არ შეცვალო)",
             "\tსად არის თითოეული ხმა ფაილში CvC_SFX.wav (წამებში).", "]]", "", "return {"]
    for name, start, length in regions:
        lines.append(f"\t{name} = {{ Start = {start:.4f}, Length = {length:.4f} }},")
    lines += ["}", ""]
    with open(os.path.join(ROOT, "src", "ReplicatedStorage", "Shared", "Config", "SoundSprite.luau"), "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(lines))
    print(f"SFX sprite: {len(sprite) / SR:.1f}s, {len(regions)} sounds | music: {len(music) / SR:.1f}s")


if __name__ == "__main__":
    main()
