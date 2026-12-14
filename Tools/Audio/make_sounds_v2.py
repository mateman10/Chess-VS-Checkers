#!/usr/bin/env python3
"""
Chess VS Checkers! — sound design v2 (realistic, warm, wooden). Royalty free, fully synthesized.

  • pieces: modal "wood" synthesis (real board-game clacks, thuds, rattles)
  • jingles: marimba / vibraphone / electric piano (calm, classy — no 8-bit, no neon synths)
  • music: relaxed jazzy lo-fi loop (Rhodes chords, soft bass, brushed drums), seamless

Outputs (same names as v1, so the game needs no changes):
  Assets/Audio/CvC_SFX.wav, Assets/Audio/CvC_Music.wav, Assets/Audio/preview/*.wav
  src/ReplicatedStorage/Shared/Config/SoundSprite.luau
"""
import os
import wave

import numpy as np

SR = 44100
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
OUT = os.path.join(ROOT, "Assets", "Audio")
rng = np.random.default_rng(11)


# ================================================================ DSP basics
def t_(dur):
    return np.arange(int(SR * dur)) / SR


def zeros(dur):
    return np.zeros(int(SR * dur))


def lowpass(x, fc):
    a = np.exp(-2 * np.pi * fc / SR)
    y = np.empty_like(x)
    acc = 0.0
    for i in range(len(x)):
        acc = (1 - a) * x[i] + a * acc
        y[i] = acc
    return y


def highpass(x, fc):
    return x - lowpass(x, fc)


def bandpass(x, lo, hi):
    return lowpass(highpass(x, lo), hi)


def noise(dur):
    return rng.standard_normal(int(SR * dur))


def fade_out(x, ms=8):
    n = min(len(x), int(SR * ms / 1000))
    if n > 0:
        x[-n:] *= np.linspace(1, 0, n)
    return x


def at(x, delay, total=None):
    pad = np.concatenate([zeros(delay), x])
    if total is not None:
        pad = np.pad(pad, (0, max(0, int(SR * total) - len(pad))))[: int(SR * total)]
    return pad


def mix(*layers):
    n = max(len(l) for l in layers)
    out = np.zeros(n)
    for l in layers:
        out[: len(l)] += l
    return out


def norm(x, peak=0.8):
    m = np.max(np.abs(x)) + 1e-9
    return x * (peak / m)


def reverb(x, wet=0.22, size=1.0):
    """Small Schroeder room reverb (4 combs + 2 allpasses)."""
    out = np.concatenate([x, zeros(1.2 * size)])
    combs = [int(SR * d * size) for d in (0.0297, 0.0371, 0.0411, 0.0437)]
    acc = np.zeros_like(out)
    for d in combs:
        y = np.copy(out)
        g = 0.78
        for i in range(d, len(y)):
            y[i] += g * y[i - d]
        acc += y
    acc /= len(combs)
    for d, g in ((int(SR * 0.005), 0.7), (int(SR * 0.0017), 0.7)):
        y = np.copy(acc)
        for i in range(d, len(y)):
            y[i] = -g * acc[i] + acc[i - d] + g * y[i - d]
        acc = y
    acc = lowpass(acc, 5000)
    return out * (1 - wet) + acc * wet


# ================================================================ instruments
def wood(f0, dur=0.35, decay=0.06, modes=(1.0, 2.32, 4.25, 6.63), gains=(1.0, 0.55, 0.28, 0.12), click=0.35):
    """Modal wood knock: damped inharmonic sines + tiny noise transient."""
    t = t_(dur)
    x = np.zeros_like(t)
    for m, g in zip(modes, gains):
        x += g * np.sin(2 * np.pi * f0 * m * t + rng.uniform(0, 6.28)) * np.exp(-t / (decay / (m ** 0.6)))
    c = noise(0.004) * np.linspace(1, 0, int(SR * 0.004))
    c = highpass(c, 1500) * click
    x[: len(c)] += c
    return fade_out(x)


def thud(f=120, dur=0.25, decay=0.05):
    t = t_(dur)
    return fade_out(np.sin(2 * np.pi * f * t * (1 + 0.3 * np.exp(-t / 0.02))) * np.exp(-t / decay))


def slide_noise(dur=0.25, lo=600, hi=3500, gain=0.25):
    n = noise(dur)
    env = np.sin(np.linspace(0, np.pi, len(n))) ** 1.5
    return bandpass(n, lo, hi) * env * gain


def marimba(freq, dur=1.0, vel=1.0):
    t = t_(dur)
    x = (np.sin(2 * np.pi * freq * t) * np.exp(-t / 0.45)
         + 0.35 * np.sin(2 * np.pi * freq * 3.93 * t) * np.exp(-t / 0.09)
         + 0.12 * np.sin(2 * np.pi * freq * 9.2 * t) * np.exp(-t / 0.03))
    mallet = lowpass(noise(0.006), 3000) * np.linspace(1, 0, int(SR * 0.006)) * 0.3
    x[: len(mallet)] += mallet
    return fade_out(x * vel)


def vibes(freq, dur=1.6, vel=1.0):
    t = t_(dur)
    trem = 1 + 0.18 * np.sin(2 * np.pi * 5.5 * t)
    x = (np.sin(2 * np.pi * freq * t) * np.exp(-t / 1.1) + 0.25 * np.sin(2 * np.pi * freq * 4.0 * t) * np.exp(-t / 0.25)) * trem
    return fade_out(x * vel)


def rhodes(freq, dur=2.0, vel=1.0):
    t = t_(dur)
    index = 1.4 * np.exp(-t / 0.35) + 0.25
    x = np.sin(2 * np.pi * freq * t + index * np.sin(2 * np.pi * freq * t))
    x += 0.15 * np.sin(2 * np.pi * freq * 2.003 * t) * np.exp(-t / 0.4)
    env = np.exp(-t / 1.6) * np.minimum(1, t / 0.004)
    return fade_out(x * env * vel, 30)


def bass(freq, dur, vel=1.0):
    t = t_(dur)
    x = np.sin(2 * np.pi * freq * t) + 0.25 * np.sin(2 * np.pi * freq * 2 * t)
    env = np.exp(-t / 0.55) * np.minimum(1, t / 0.008)
    return fade_out(lowpass(x * env, 900) * vel, 20)


def note(name):
    names = {"C": -9, "C#": -8, "Db": -8, "D": -7, "D#": -6, "Eb": -6, "E": -5, "F": -4, "F#": -3, "Gb": -3,
             "G": -2, "G#": -1, "Ab": -1, "A": 0, "A#": 1, "Bb": 1, "B": 2}
    pitch, octave = name[:-1], int(name[-1])
    return 440.0 * 2 ** ((names[pitch] + (octave - 4) * 12) / 12)


def arp(inst, notes, step, dur=1.2, vel=0.9):
    return mix(*[at(inst(note(n), dur, vel), i * step) for i, n in enumerate(notes)])


def chord(inst, notes, dur=2.0, vel=0.7, strum=0.012):
    return mix(*[at(inst(note(n), dur, vel), i * strum) for i, n in enumerate(notes)])


# ================================================================ effects
def sfx_ui_click():
    return norm(wood(2400, 0.08, 0.012, click=0.6), 0.55)


def sfx_ui_hover():
    return norm(wood(3200, 0.05, 0.006, click=0.2), 0.25)


def sfx_notify():
    return norm(reverb(arp(marimba, ["C6", "E6"], 0.09, 0.8), 0.18), 0.6)


def sfx_match_found():
    return norm(reverb(arp(marimba, ["G5", "C6", "E6", "G6"], 0.08, 0.9), 0.2), 0.7)


def sfx_select():
    # piece lifted: light wooden tick + tiny felt scrape
    return norm(mix(wood(1300, 0.12, 0.02, click=0.4), slide_noise(0.08, 1500, 5000, 0.08)), 0.5)


def sfx_move():
    # chess piece set down on a wooden board: body thud + knock + short ring
    return norm(reverb(mix(thud(150, 0.2, 0.035) * 0.8, wood(520, 0.3, 0.05), wood(1180, 0.15, 0.02) * 0.35), 0.12, 0.6), 0.85)


def sfx_hop():
    return norm(slide_noise(0.14, 400, 1800, 0.5), 0.25)


def sfx_land():
    # checker disc: clack + small settle clack
    return norm(reverb(mix(wood(880, 0.2, 0.03), at(wood(950, 0.12, 0.018) * 0.35, 0.055), thud(200, 0.12, 0.02) * 0.4), 0.1, 0.5), 0.8)


def sfx_bonk():
    # capture: firm knock, piece tips over and rattles
    rattle = mix(*[at(wood(700 + 60 * k, 0.1, 0.015) * (0.5 * 0.65 ** k), 0.09 + 0.05 * k + 0.012 * k * k) for k in range(5)])
    return norm(reverb(mix(thud(110, 0.25, 0.05), wood(460, 0.35, 0.06), rattle, at(slide_noise(0.18, 500, 2500, 0.15), 0.12)), 0.14, 0.7), 0.9)


def sfx_crack():
    return norm(mix(highpass(noise(0.05), 2000) * np.exp(-t_(0.05) / 0.01) * 0.8, wood(1600, 0.2, 0.025)), 0.8)


def sfx_squish():
    # surrounded: two pieces clamp together
    return norm(reverb(mix(wood(600, 0.25, 0.04), wood(640, 0.25, 0.04), thud(90, 0.3, 0.07)), 0.12, 0.6), 0.85)


def sfx_boing():
    return norm(mix(wood(500, 0.2, 0.04), at(wood(520, 0.15, 0.03) * 0.5, 0.11)), 0.7)


def sfx_teleport():
    return norm(reverb(arp(vibes, ["E6", "B6"], 0.06, 0.9, 0.7), 0.3), 0.55)


def sfx_slide():
    return norm(slide_noise(0.35, 300, 2500, 0.6), 0.45)


def sfx_goo():
    return norm(lowpass(mix(thud(80, 0.3, 0.08), slide_noise(0.25, 150, 600, 0.4)), 1200), 0.6)


def sfx_freeze():
    return norm(reverb(chord(vibes, ["B5", "F#6", "B6"], 1.2, 0.5, 0.03), 0.3), 0.55)


def sfx_collapse():
    rumble = lowpass(noise(1.2), 200) * np.exp(-t_(1.2) / 0.4)
    return norm(mix(thud(55, 1.0, 0.3), rumble * 0.6, wood(300, 0.5, 0.1) * 0.6), 0.9)


def sfx_tick():
    # clock tick (mechanical)
    return norm(mix(wood(3000, 0.04, 0.004, click=0.8), at(wood(2200, 0.03, 0.003, click=0.3) * 0.3, 0.012)), 0.5)


def sfx_error():
    return norm(mix(wood(240, 0.18, 0.04), at(wood(200, 0.18, 0.04), 0.1)), 0.55)


def sfx_jumppad():
    return norm(slide_noise(0.4, 200, 1500, 0.6), 0.4)


# ================================================================ jingles
def j_your_turn():
    return norm(reverb(arp(marimba, ["A5", "E6"], 0.11, 0.9), 0.2), 0.6)


def j_ability():
    return norm(reverb(arp(vibes, ["C5", "E5", "G5", "C6"], 0.07, 1.4, 0.8), 0.25), 0.7)


def j_ultimate():
    return norm(reverb(mix(chord(rhodes, ["F3", "C4", "E4", "A4"], 2.5, 0.8), at(arp(vibes, ["C6", "E6", "A6"], 0.1, 1.2, 0.6), 0.15)), 0.3), 0.8)


def j_crown():
    # breakthrough / king made: bright marimba run + vibes ring
    return norm(reverb(mix(arp(marimba, ["G5", "B5", "D6", "G6"], 0.065, 1.0), at(vibes(note("G6"), 1.4, 0.5), 0.26)), 0.25), 0.8)


def j_crystal():
    return norm(reverb(arp(vibes, ["E6", "G#6"], 0.05, 1.0, 0.6), 0.3), 0.55)


def j_combo():
    return norm(reverb(arp(marimba, ["C6", "D6", "E6", "G6", "C7"], 0.045, 0.7), 0.18), 0.75)


def j_victory():
    seq = mix(
        chord(rhodes, ["F3", "A3", "C4", "F4"], 1.2, 0.7),
        at(chord(rhodes, ["Bb3", "D4", "F4", "Bb4"], 1.2, 0.7), 0.42),
        at(chord(rhodes, ["C4", "E4", "G4", "C5"], 1.2, 0.7), 0.84),
        at(chord(rhodes, ["F3", "C4", "F4", "A4", "C5"], 2.4, 0.85), 1.26),
        at(arp(marimba, ["C6", "F6", "A6", "C7"], 0.07, 1.2, 0.6), 1.26),
    )
    return norm(reverb(seq, 0.28), 0.85)


def j_defeat():
    seq = mix(
        chord(rhodes, ["D4", "F4", "A4"], 1.3, 0.6),
        at(chord(rhodes, ["Bb3", "D4", "F4"], 1.3, 0.6), 0.5),
        at(chord(rhodes, ["A3", "C#4", "E4"], 2.2, 0.6), 1.0),
    )
    return norm(reverb(seq, 0.3), 0.7)


def j_draw():
    seq = mix(chord(rhodes, ["C4", "E4", "G4"], 1.2, 0.6), at(chord(rhodes, ["F4", "A4", "C5"], 1.8, 0.6), 0.5))
    return norm(reverb(seq, 0.28), 0.7)


EFFECTS = [
    ("UIClick", sfx_ui_click), ("UIHover", sfx_ui_hover), ("Notify", sfx_notify), ("MatchFound", sfx_match_found),
    ("JumpPad", sfx_jumppad), ("Select", sfx_select), ("Move", sfx_move), ("Hop", sfx_hop), ("Land", sfx_land),
    ("Bonk", sfx_bonk), ("Crack", sfx_crack), ("Squish", sfx_squish), ("Boing", sfx_boing), ("Teleport", sfx_teleport),
    ("Slide", sfx_slide), ("Goo", sfx_goo), ("Freeze", sfx_freeze), ("Collapse", sfx_collapse), ("Tick", sfx_tick),
    ("Error", sfx_error),
    ("J_YourTurn", j_your_turn), ("J_Ability", j_ability), ("J_Ultimate", j_ultimate), ("J_Crown", j_crown),
    ("J_Crystal", j_crystal), ("J_Combo", j_combo), ("J_Victory", j_victory), ("J_Defeat", j_defeat), ("J_Draw", j_draw),
]


# ================================================================ music: relaxed jazzy lo-fi (F major), seamless
def make_music():
    bpm = 76
    beat = 60 / bpm
    bars = 16
    total = int(SR * beat * 4 * bars)
    out = np.zeros(total + SR * 3)

    def place(x, t, gain=1.0):
        i = int(t * SR)
        n = min(len(x), len(out) - i)
        if n > 0:
            out[i: i + n] += x[:n] * gain

    prog = [  # (chord tones, bass root)
        (["G3", "Bb3", "D4", "F4"], "G2"), (["C3", "E3", "Bb3", "D4"], "C2"),
        (["F3", "A3", "C4", "E4"], "F2"), (["D3", "F3", "A3", "C4"], "D2"),
        (["Bb2", "D3", "F3", "A3"], "Bb1"), (["A2", "C#3", "E3", "G3"], "A1"),
        (["D3", "F3", "A3", "C4"], "D2"), (["G3", "B3", "D4", "F4"], "G2"),
    ]
    # brushes / soft drums
    kick = thud(60, 0.35, 0.09) * 0.9
    rim = wood(1700, 0.06, 0.008, click=0.5) * 0.35

    def brush(dur):
        n = noise(dur)
        env = np.sin(np.linspace(0, np.pi, len(n))) ** 2
        return bandpass(n, 2500, 9000) * env * 0.08

    melody = ["A4", "C5", "D5", "F5", "E5", "D5", "C5", "A4", "G4", "A4", "C5", "D5", "C5", "A4", "G4", "F4"]
    for bar in range(bars):
        t0 = bar * beat * 4
        notes, root = prog[bar % len(prog)]
        place(chord(rhodes, notes, beat * 3.6, 0.42, 0.02), t0 + 0.02)
        place(chord(rhodes, notes[1:], beat * 1.5, 0.22, 0.015), t0 + beat * 2.5)
        place(bass(note(root), beat * 1.8, 0.75), t0)
        place(bass(note(root) * 1.5, beat * 1.2, 0.5), t0 + beat * 2)
        for b in range(4):
            if b in (0, 2) and bar % 8 != 7:
                place(kick, t0 + b * beat)
            if b in (1, 3):
                place(rim, t0 + b * beat + 0.01)
            place(brush(beat * 0.9), t0 + b * beat)
        if bar >= 4 and bar % 2 == 0:  # gentle vibes melody in the 2nd half
            for k in range(4):
                n = melody[(bar * 2 + k) % len(melody)]
                place(vibes(note(n), beat * 1.6, 0.28), t0 + k * beat + (0.04 if k % 2 else 0))
    # soft vinyl bed
    out[:total] += lowpass(noise(total / SR), 3000) * 0.004
    music = reverb(out, 0.2, 1.1)
    loop = music[:total].copy()
    tail = music[total:]
    loop[: len(tail)] += tail[: len(loop)]
    return norm(loop, 0.75)


# ================================================================ write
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
    write_wav(os.path.join(OUT, "preview", "_Music.wav"), music)

    lines = ["--[[", "\tSoundSprite — Chess VS Checkers! (ავტომატურად შექმნილია Tools/Audio/make_sounds_v2.py-ით — ხელით არ შეცვალო)",
             "\tსად არის თითოეული ხმა ფაილში CvC_SFX.wav (წამებში).", "]]", "", "return {"]
    for name, start, length in regions:
        lines.append(f"\t{name} = {{ Start = {start:.4f}, Length = {length:.4f} }},")
    lines += ["}", ""]
    with open(os.path.join(ROOT, "src", "ReplicatedStorage", "Shared", "Config", "SoundSprite.luau"), "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(lines))
    print(f"SFX sprite: {len(sprite) / SR:.1f}s, {len(regions)} sounds | music: {len(music) / SR:.1f}s")


if __name__ == "__main__":
    main()
