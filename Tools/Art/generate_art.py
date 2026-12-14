#!/usr/bin/env python3
"""
Chess VS Checkers! - art generator.
Creates the game icon, the thumbnail and the 5 Game Pass icons as SVG,
then renders them to PNG with headless Microsoft Edge (or Chrome).

Usage:  python generate_art.py            (writes into ../../Assets)
"""
import math
import os
import random
import shutil
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
ASSETS = os.path.join(ROOT, "Assets")
OUTLINE = "#14102e"
FONT = "'Arial Black', 'Segoe UI Black', Impact, Arial, sans-serif"


# ----------------------------------------------------------------- helpers
def n(v):
    s = f"{v:.2f}".rstrip("0").rstrip(".")
    return "0" if s in ("-0", "", "-") else s


def P(*pts):
    return " ".join(f"{n(x)},{n(y)}" for x, y in pts)


def stops(lst):
    return "".join(f'<stop offset="{o}" stop-color="{c}"/>' for o, c in lst)


def lin(id_, lst, x1=0, y1=0, x2=1, y2=0):
    return f'<linearGradient id="{id_}" x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}">{stops(lst)}</linearGradient>'


def rad(id_, lst, cx=.5, cy=.5, r=.5):
    return f'<radialGradient id="{id_}" cx="{cx}" cy="{cy}" r="{r}">{stops(lst)}</radialGradient>'


DEFS = "".join([
    lin("gMarble", [(0, "#8fa2e8"), (.35, "#ffffff"), (.7, "#e3e9ff"), (1, "#6f83d3")]),
    lin("gGold", [(0, "#b56700"), (.3, "#ffd23f"), (.48, "#fff5c0"), (.7, "#ffc21a"), (1, "#9c5200")]),
    lin("gGoldV", [(0, "#fff7c9"), (.45, "#ffd23f"), (1, "#d48400")], x2=0, y2=1),
    lin("gRedSide", [(0, "#6e0718"), (.35, "#d61f38"), (.55, "#ff5468"), (1, "#5c0514")]),
    rad("gRedTop", [(0, "#ff9a9a"), (.55, "#f0283e"), (1, "#a80f26")], cx=.4, cy=.35, r=.75),
    lin("gCrySide", [(0, "#08587d"), (.35, "#3fd8ff"), (.55, "#c4f8ff"), (1, "#064a6b")]),
    rad("gCryTop", [(0, "#f2feff"), (.55, "#7fe9ff"), (1, "#1593c4")], cx=.4, cy=.35, r=.75),
    rad("gGoldTop", [(0, "#fff9d6"), (.55, "#ffd84a"), (1, "#d68a00")], cx=.4, cy=.35, r=.75),
    lin("gPurpSide", [(0, "#3a0f6e"), (.35, "#8a3dff"), (.55, "#c79bff"), (1, "#2e0a5a")]),
    rad("gPurpTop", [(0, "#efe2ff"), (.55, "#a464ff"), (1, "#5a1fb0")], cx=.4, cy=.35, r=.75),
    rad("gGem", [(0, "#d9f6ff"), (.5, "#3aa8ff"), (1, "#1546b8")], cx=.35, cy=.3, r=.8),
    rad("gGemPink", [(0, "#ffe0ea"), (.5, "#ff3b7a"), (1, "#a3104a")], cx=.35, cy=.3, r=.8),
    rad("gGemGreen", [(0, "#e2ffe9"), (.5, "#2fe07a"), (1, "#0a7a3a")], cx=.35, cy=.3, r=.8),
    lin("gTxtBlue", [(0, "#ffffff"), (.5, "#c9e8ff"), (1, "#5aa8ff")], x2=0, y2=1),
    lin("gTxtRed", [(0, "#fff6a8"), (.45, "#ffb52e"), (1, "#ff4a2e")], x2=0, y2=1),
    lin("gTxtGold", [(0, "#fffbe0"), (.5, "#ffd84a"), (1, "#ff9d00")], x2=0, y2=1),
    lin("gTxtWhite", [(0, "#ffffff"), (1, "#dfe6ff")], x2=0, y2=1),
    '<radialGradient id="gVig" cx=".5" cy=".5" r=".75">'
    '<stop offset=".55" stop-color="#000" stop-opacity="0"/><stop offset="1" stop-color="#000" stop-opacity=".55"/>'
    '</radialGradient>',
    '<filter id="fShadow" x="-30%" y="-30%" width="160%" height="160%">'
    '<feDropShadow dx="0" dy="10" stdDeviation="8" flood-color="#000" flood-opacity=".45"/></filter>',
    '<filter id="fGlow" x="-60%" y="-60%" width="220%" height="220%"><feGaussianBlur stdDeviation="22"/></filter>',
    '<filter id="fGlowS" x="-60%" y="-60%" width="220%" height="220%"><feGaussianBlur stdDeviation="7"/></filter>',
])


def svg(w, h, body, extra_defs=""):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">'
            f'<defs>{DEFS}{extra_defs}</defs>{body}</svg>')


def text(x, y, s, size, fill, length=None, rot=0, sw=None, white=True):
    """Sticker style text: thick dark outline, thin white inner line, gradient fill, drop shadow."""
    sw = sw if sw is not None else size * 0.2
    tl = f' textLength="{n(length)}" lengthAdjust="spacingAndGlyphs"' if length else ""
    base = (f'x="{n(x)}" y="{n(y)}" font-family="{FONT}" font-weight="900" font-size="{n(size)}" '
            f'text-anchor="middle"{tl}')
    out = [f'<g transform="rotate({n(rot)} {n(x)} {n(y)})">']
    out.append(f'<text {base} fill="{OUTLINE}" stroke="{OUTLINE}" stroke-width="{n(sw)}" stroke-linejoin="round" '
               f'transform="translate(0 {n(size * 0.09)})" opacity=".85">{s}</text>')
    out.append(f'<text {base} fill="{OUTLINE}" stroke="{OUTLINE}" stroke-width="{n(sw)}" stroke-linejoin="round">{s}</text>')
    if white:
        out.append(f'<text {base} fill="#fff" stroke="#fff" stroke-width="{n(sw * 0.38)}" stroke-linejoin="round">{s}</text>')
    out.append(f'<text {base} fill="{fill}">{s}</text>')
    out.append("</g>")
    return "".join(out)


def rays(cx, cy, count, R, color="#fff", op=.08, rot=0):
    tris = []
    for i in range(count):
        a0 = math.radians(rot + i * 360 / count)
        a1 = math.radians(rot + (i + .5) * 360 / count)
        tris.append(f'<polygon points="{P((cx, cy), (cx + R * math.cos(a0), cy + R * math.sin(a0)), (cx + R * math.cos(a1), cy + R * math.sin(a1)))}"/>')
    return f'<g fill="{color}" opacity="{op}">{"".join(tris)}</g>'


def burst(cx, cy, ro, ri, k, fill, sw, rot=-90):
    pts = []
    for i in range(2 * k):
        r = ro if i % 2 == 0 else ri
        a = math.radians(rot + i * 180 / k)
        pts.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    return (f'<polygon points="{P(*pts)}" fill="{fill}" stroke="{OUTLINE}" stroke-width="{n(sw)}" '
            f'stroke-linejoin="round" filter="url(#fShadow)"/>')


def sparkle(x, y, r, color="#fff", op=1.0):
    return (f'<path d="M{n(x)} {n(y - r)} Q{n(x)} {n(y)} {n(x + r)} {n(y)} Q{n(x)} {n(y)} {n(x)} {n(y + r)} '
            f'Q{n(x)} {n(y)} {n(x - r)} {n(y)} Q{n(x)} {n(y)} {n(x)} {n(y - r)}Z" fill="{color}" opacity="{op}"/>')


def star5(cx, cy, ro, ri, fill, sw, squash=1.0, rot=-90):
    pts = []
    for i in range(10):
        r = ro if i % 2 == 0 else ri
        a = math.radians(rot + i * 36)
        pts.append((cx + r * math.cos(a), cy + r * math.sin(a) * squash))
    return f'<polygon points="{P(*pts)}" fill="{fill}" stroke="{OUTLINE}" stroke-width="{n(sw)}" stroke-linejoin="round"/>'


def confetti(seed, count, x0, y0, x1, y1, size=14, avoid=None):
    rnd = random.Random(seed)
    cols = ["#ffd23f", "#ff3b7a", "#3aa8ff", "#2fe07a", "#a464ff", "#ff8a1a", "#ffffff"]
    out = []
    for _ in range(count):
        for _try in range(30):
            x = rnd.uniform(x0, x1)
            y = rnd.uniform(y0, y1)
            if not avoid or not avoid(x, y):
                break
        c = rnd.choice(cols)
        r = rnd.uniform(0, 360)
        s = size * rnd.uniform(.7, 1.3)
        if rnd.random() < .6:
            out.append(f'<rect x="{n(x - s / 2)}" y="{n(y - s / 4)}" width="{n(s)}" height="{n(s / 2)}" rx="{n(s / 8)}" '
                       f'fill="{c}" stroke="{OUTLINE}" stroke-width="{n(s / 7)}" transform="rotate({n(r)} {n(x)} {n(y)})"/>')
        else:
            out.append(f'<circle cx="{n(x)}" cy="{n(y)}" r="{n(s / 2.6)}" fill="{c}" stroke="{OUTLINE}" stroke-width="{n(s / 7)}"/>')
    return "".join(out)


# ----------------------------------------------------------------- pieces
def king(x, y, s, body="url(#gMarble)", trim="url(#gGold)", gem="url(#gGem)", rot=0, sw=7):
    """Chess king; (x, y) = bottom centre on screen."""
    return (
        f'<g transform="translate({n(x)} {n(y)}) rotate({n(rot)}) scale({n(s)}) translate(-100 -404)" '
        f'stroke="{OUTLINE}" stroke-width="{sw}" stroke-linejoin="round" filter="url(#fShadow)">'
        f'<rect x="89" y="12" width="22" height="86" rx="6" fill="{trim}"/>'
        f'<rect x="68" y="32" width="64" height="24" rx="7" fill="{trim}"/>'
        f'<path d="M52 158 C44 112 72 84 100 84 C128 84 156 112 148 158 Z" fill="{body}"/>'
        f'<circle cx="100" cy="124" r="13" fill="{gem}"/>'
        f'<path d="M46 332 C60 270 68 214 72 168 L128 168 C132 214 140 270 154 332 Z" fill="{body}"/>'
        f'<rect x="54" y="146" width="92" height="28" rx="14" fill="{trim}"/>'
        f'<path d="M22 394 L30 352 Q100 336 170 352 L178 394 Z" fill="{body}"/>'
        f'<rect x="32" y="318" width="136" height="30" rx="15" fill="{trim}"/>'
        f'<rect x="14" y="376" width="172" height="28" rx="14" fill="{trim}"/>'
        '<g stroke="none" fill="#fff" opacity=".65">'
        '<path d="M83 182 C79 232 73 276 64 316 L77 316 C85 276 91 232 93 182 Z"/>'
        '<ellipse cx="78" cy="118" rx="8" ry="17"/>'
        '<rect x="94" y="18" width="6" height="30" rx="3"/>'
        '<rect x="70" y="153" width="40" height="7" rx="3.5"/>'
        '<rect x="44" y="383" width="46" height="7" rx="3.5"/>'
        '<rect x="50" y="325" width="40" height="7" rx="3.5"/>'
        '</g></g>'
    )


def pawn(x, y, s, body="url(#gMarble)", trim="url(#gGold)", rot=0, sw=7):
    """Chess pawn; (x, y) = bottom centre."""
    return (
        f'<g transform="translate({n(x)} {n(y)}) rotate({n(rot)}) scale({n(s)}) translate(-70 -272)" '
        f'stroke="{OUTLINE}" stroke-width="{sw}" stroke-linejoin="round" filter="url(#fShadow)">'
        f'<path d="M34 222 C46 182 54 142 54 108 L86 108 C86 142 94 182 106 222 Z" fill="{body}"/>'
        f'<circle cx="70" cy="54" r="42" fill="{body}"/>'
        f'<rect x="30" y="92" width="80" height="22" rx="11" fill="{trim}"/>'
        f'<path d="M14 264 L20 236 Q70 224 120 236 L126 264 Z" fill="{body}"/>'
        f'<rect x="22" y="210" width="96" height="24" rx="12" fill="{trim}"/>'
        f'<rect x="8" y="250" width="124" height="22" rx="11" fill="{trim}"/>'
        '<g stroke="none" fill="#fff" opacity=".65">'
        '<ellipse cx="54" cy="40" rx="10" ry="16"/>'
        '<path d="M60 122 C60 150 54 182 46 210 L56 210 C64 182 69 150 69 122 Z"/>'
        '<rect x="26" y="256" width="36" height="6" rx="3"/>'
        '</g></g>'
    )


THEMES = {
    "red": ("url(#gRedSide)", "url(#gRedTop)", "#7a0a1c"),
    "crystal": ("url(#gCrySide)", "url(#gCryTop)", "#0b5a80"),
    "gold": ("url(#gGold)", "url(#gGoldTop)", "#9c5a00"),
    "purple": ("url(#gPurpSide)", "url(#gPurpTop)", "#3a0f6e"),
}


def disc(cx, cy, rx, ry, h, theme, sw, emblem=""):
    side, top, groove = THEMES[theme]
    out = [f'<path d="M{n(cx - rx)} {n(cy)} L{n(cx - rx)} {n(cy + h)} A{n(rx)} {n(ry)} 0 0 0 {n(cx + rx)} {n(cy + h)} '
           f'L{n(cx + rx)} {n(cy)} Z" fill="{side}" stroke="{OUTLINE}" stroke-width="{n(sw)}" stroke-linejoin="round"/>']
    lines = []
    for i in range(1, 14):
        t = math.pi * i / 14
        x = cx - rx * math.cos(t)
        yt = cy + ry * math.sin(t)
        lines.append(f'<line x1="{n(x)}" y1="{n(yt + sw * .6)}" x2="{n(x)}" y2="{n(yt + h - sw * .1)}"/>')
    out.append(f'<g stroke="{groove}" stroke-width="{n(sw * .55)}" opacity=".45">{"".join(lines)}</g>')
    out.append(f'<ellipse cx="{n(cx)}" cy="{n(cy)}" rx="{n(rx)}" ry="{n(ry)}" fill="{top}" stroke="{OUTLINE}" stroke-width="{n(sw)}"/>')
    out.append(f'<ellipse cx="{n(cx)}" cy="{n(cy)}" rx="{n(rx * .74)}" ry="{n(ry * .74)}" fill="none" stroke="{groove}" '
               f'stroke-width="{n(sw * .8)}" opacity=".55"/>')
    out.append(f'<ellipse cx="{n(cx)}" cy="{n(cy)}" rx="{n(rx * .48)}" ry="{n(ry * .48)}" fill="none" stroke="{groove}" '
               f'stroke-width="{n(sw * .55)}" opacity=".4"/>')
    out.append(f'<ellipse cx="{n(cx - rx * .3)}" cy="{n(cy - ry * .35)}" rx="{n(rx * .3)}" ry="{n(ry * .22)}" fill="#fff" opacity=".45"/>')
    out.append(emblem)
    return "".join(out)


def stack(cx, base_y, rx, ry, h, count, theme, sw, dx=None, top_emblem=None):
    """Stack of checker discs; base_y = lowest screen point. Returns (svg, top_cy)."""
    dx = dx or [0] * count
    out = []
    cy = base_y - h - ry
    for i in range(count):
        emb = top_emblem(cx + dx[i], cy) if (top_emblem and i == count - 1) else ""
        out.append(disc(cx + dx[i], cy, rx, ry, h, theme, sw, emb))
        if i < count - 1:
            cy -= h
    return f'<g filter="url(#fShadow)">{"".join(out)}</g>', cy


def crown(cx, by, w, sw, rot=0, gem_a="url(#gGemPink)", gem_b="url(#gGem)", body="url(#gGoldV)"):
    s = w / 124
    return (
        f'<g transform="translate({n(cx)} {n(by)}) rotate({n(rot)}) scale({n(s)})" stroke="{OUTLINE}" '
        f'stroke-width="{n(sw / s)}" stroke-linejoin="round" filter="url(#fShadow)">'
        f'<path d="M-56 -14 L-68 -76 L-32 -42 L0 -92 L32 -42 L68 -76 L56 -14 Z" fill="{body}"/>'
        f'<rect x="-62" y="-28" width="124" height="28" rx="9" fill="url(#gGold)"/>'
        f'<circle cx="-68" cy="-76" r="10" fill="{gem_b}"/>'
        f'<circle cx="0" cy="-92" r="11" fill="{gem_a}"/>'
        f'<circle cx="68" cy="-76" r="10" fill="{gem_b}"/>'
        f'<circle cx="-32" cy="-14" r="7" fill="{gem_a}"/>'
        f'<circle cx="0" cy="-14" r="8" fill="{gem_b}"/>'
        f'<circle cx="32" cy="-14" r="7" fill="{gem_a}"/>'
        '<path d="M-50 -30 L-58 -62 L-44 -46 Z" fill="#fff" stroke="none" opacity=".6"/>'
        '<path d="M-6 -36 L0 -78 L6 -60 Z" fill="#fff" stroke="none" opacity=".55"/>'
        '</g>'
    )


def board(cx, hy, F, Hc, zn, rows=8, half_tint=True, edge=True):
    """Perspective 8x8 board. Returns (svg, proj) where proj(X, Z) -> (x, y, scale)."""
    def proj(X, Z):
        return cx + X * F / Z, hy + Hc * F / Z, F / Z

    out = []
    # frame
    fl = proj(-4.35, zn + 8.35)
    fr = proj(4.35, zn + 8.35)
    nl = proj(-4.35, zn - .2)
    nr = proj(4.35, zn - .2)
    out.append(f'<polygon points="{P(fl[:2], fr[:2], nr[:2], nl[:2])}" fill="#1a1240" stroke="{OUTLINE}" stroke-width="6"/>')
    for r in range(rows):
        z0, z1 = zn + r, zn + r + 1
        for c in range(8):
            X0, X1 = c - 4, c - 3
            a = proj(X0, z1)
            b = proj(X1, z1)
            d = proj(X1, z0)
            e = proj(X0, z0)
            dark = (r + c) % 2 == 0
            if half_tint:
                if c < 4:
                    col = "#2b3fae" if dark else "#e9eeff"
                else:
                    col = "#b3203c" if dark else "#ffecef"
            else:
                col = "#3b2b8a" if dark else "#f1ebff"
            out.append(f'<polygon points="{P(a[:2], b[:2], d[:2], e[:2])}" fill="{col}"/>')
    # grid shine + far edge neon
    if edge:
        far_l = proj(-4, zn + 8)
        far_r = proj(4, zn + 8)
        mid_l = proj(0, zn + 8)
        mid_n = proj(0, zn - .2)
        out.append(f'<line x1="{n(far_l[0])}" y1="{n(far_l[1])}" x2="{n(far_r[0])}" y2="{n(far_r[1])}" stroke="#9fe8ff" '
                   f'stroke-width="10" filter="url(#fGlowS)"/>')
        out.append(f'<line x1="{n(far_l[0])}" y1="{n(far_l[1])}" x2="{n(far_r[0])}" y2="{n(far_r[1])}" stroke="#fff" stroke-width="3"/>')
        out.append(f'<line x1="{n(mid_l[0])}" y1="{n(mid_l[1])}" x2="{n(mid_n[0])}" y2="{n(mid_n[1])}" stroke="#ffe27a" '
                   f'stroke-width="8" opacity=".7" filter="url(#fGlowS)"/>')
    # soft dark fade to the far edge so pieces pop
    return "".join(out), proj


def zigzag_bg(W, H, zig, blue_center, red_center):
    left = [(0, 0)] + zig + [(0, H)]
    right = [(W, 0)] + zig + [(W, H)]
    extra = (rad("gBgBlue", [(0, "#5a9bff"), (.45, "#2338c2"), (1, "#0a0e47")], cx=blue_center[0], cy=blue_center[1], r=.85)
             + rad("gBgRed", [(0, "#ff9a3d"), (.45, "#e0213f"), (1, "#45051a")], cx=red_center[0], cy=red_center[1], r=.85))
    body = (f'<polygon points="{P(*left)}" fill="url(#gBgBlue)"/>'
            f'<polygon points="{P(*right)}" fill="url(#gBgRed)"/>')
    return body, extra


def bolt_line(zig, w):
    pts = P(*zig)
    return (f'<polyline points="{pts}" fill="none" stroke="#fff6a0" stroke-width="{n(w * 3.2)}" stroke-linejoin="miter" '
            f'filter="url(#fGlowS)" opacity=".9"/>'
            f'<polyline points="{pts}" fill="none" stroke="{OUTLINE}" stroke-width="{n(w * 1.6)}" stroke-linejoin="miter"/>'
            f'<polyline points="{pts}" fill="none" stroke="#fffbe0" stroke-width="{n(w)}" stroke-linejoin="miter"/>')


# ----------------------------------------------------------------- GAME ICON 512
def game_icon():
    W = H = 512
    zig = [(318, 0), (246, 214), (300, 214), (196, 512)]
    bg, extra = zigzag_bg(W, H, zig, (.25, .35), (.8, .45))
    b, proj = board(256, 236, 560, 2.1, 4.2)
    parts = [bg,
             rays(256, 270, 24, 520, op=.09, rot=4),
             b,
             f'<circle cx="128" cy="270" r="115" fill="#7fd0ff" opacity=".55" filter="url(#fGlow)"/>',
             f'<circle cx="392" cy="320" r="115" fill="#ffb03a" opacity=".55" filter="url(#fGlow)"/>',
             bolt_line(zig, 7)]
    parts.append(king(128, 432, .8, rot=-7, sw=8))
    st, top = stack(392, 438, 80, 27, 30, 3, "red", 6.5, dx=[0, 4, -3])
    parts.append(st)
    parts.append(crown(392, top + 8, 118, 6.5, rot=8))
    for (x, y, r) in [(40, 150, 14), (470, 120, 12), (225, 400, 9), (300, 140, 10), (60, 330, 9), (486, 250, 10)]:
        parts.append(sparkle(x, y, r, op=.95))
    parts.append(f'<rect width="{W}" height="{H}" fill="url(#gVig)"/>')
    parts.append(burst(256, 282, 72, 52, 14, "url(#gTxtGold)", 6))
    parts.append(text(256, 307, "VS", 66, "url(#gTxtWhite)", length=96, rot=-8))
    parts.append(text(256, 100, "CHESS", 100, "url(#gTxtBlue)", length=420, rot=-4))
    parts.append(text(256, 494, "CHECKERS!", 74, "url(#gTxtRed)", length=480, rot=-3))
    return svg(W, H, "".join(parts), extra)


# ----------------------------------------------------------------- THUMBNAIL 1920x1080
def thumbnail():
    W, H = 1920, 1080
    zig = [(1040, 0), (930, 470), (1010, 470), (880, 1080)]
    bg, extra = zigzag_bg(W, H, zig, (.2, .4), (.82, .45))
    b, proj = board(960, 560, 1500, 2.0, 4.2)
    parts = [bg, rays(960, 430, 32, 1500, op=.08, rot=3), b,
             '<circle cx="330" cy="640" r="300" fill="#7fd0ff" opacity=".5" filter="url(#fGlow)"/>',
             '<circle cx="1600" cy="700" r="300" fill="#ffb03a" opacity=".5" filter="url(#fGlow)"/>',
             bolt_line(zig, 12)]
    # back row pieces
    parts.append(pawn(585, 905, .78, rot=4, sw=8))
    small, _ = stack(1825, 890, 92, 31, 34, 1, "red", 7)
    parts.append(small)
    small2, _ = stack(1395, 930, 92, 31, 34, 2, "red", 7, dx=[0, 5])
    parts.append(small2)
    # heroes
    parts.append(king(300, 1040, 1.58, rot=-6, sw=8))
    st, top = stack(1620, 1050, 150, 50, 56, 3, "red", 9, dx=[0, 6, -5])
    parts.append(st)
    parts.append(crown(1620, top + 14, 222, 9, rot=9))
    # action: checker hopping over a bonked pawn
    parts.append('<path d="M1270 930 Q960 470 660 900" fill="none" stroke="#fff" stroke-width="12" stroke-dasharray="4 30" '
                 'stroke-linecap="round" opacity=".95"/>')
    parts.append(pawn(905, 1035, .95, rot=-24, sw=8))
    for (x, y, r, c) in [(830, 735, 26, "#ffe27a"), (990, 760, 20, "#fff"), (760, 800, 18, "#fff"), (1030, 700, 16, "#ffe27a")]:
        parts.append(sparkle(x, y, r, c))
    hop = disc(980, 660, 112, 38, 40, "red", 8)
    parts.append(f'<g transform="rotate(-14 980 680)" filter="url(#fShadow)">{hop}</g>')
    for i, (x1, y1, x2, y2) in enumerate([(1120, 640, 1230, 610), (1125, 690, 1250, 680), (1110, 735, 1210, 750)]):
        parts.append(f'<line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" stroke="#fff" stroke-width="10" stroke-linecap="round" opacity=".9"/>')
    parts.append(burst(720, 790, 92, 66, 12, "url(#gTxtRed)", 7, rot=-80))
    parts.append(text(720, 812, "BONK!", 50, "url(#gTxtWhite)", length=150, rot=-12))
    # sparkles
    for (x, y, r) in [(120, 120, 28), (1820, 110, 24), (640, 330, 16), (1300, 320, 18), (90, 560, 18), (1880, 560, 18),
                      (470, 150, 14), (1500, 160, 14)]:
        parts.append(sparkle(x, y, r, op=.95))
    parts.append(f'<rect width="{W}" height="{H}" fill="url(#gVig)"/>')
    # title
    parts.append(text(960, 212, "CHESS", 200, "url(#gTxtBlue)", length=760, rot=-3))
    parts.append(text(960, 566, "CHECKERS!", 178, "url(#gTxtRed)", length=1120, rot=-3))
    parts.append(burst(960, 322, 92, 68, 16, "url(#gTxtGold)", 9))
    parts.append(text(960, 354, "VS", 88, "url(#gTxtWhite)", length=132, rot=-8))
    return svg(W, H, "".join(parts), extra)


# ----------------------------------------------------------------- GAME PASS ICONS 512
def pass_bg(c0, c1, c2, ring="#ffffff"):
    extra = rad("gPassBg", [(0, c0), (.55, c1), (1, c2)], cx=.5, cy=.42, r=.62)
    body = (f'<rect width="512" height="512" fill="{c2}"/>'
            f'<circle cx="256" cy="256" r="256" fill="url(#gPassBg)"/>'
            + rays(256, 230, 20, 380, op=.12, rot=2) +
            f'<circle cx="256" cy="256" r="236" fill="none" stroke="{ring}" stroke-width="10" opacity=".35"/>'
            f'<circle cx="256" cy="256" r="248" fill="none" stroke="{OUTLINE}" stroke-width="8" opacity=".5"/>')
    return body, extra


def ribbon(label, fill, y=402, w=330, size=58, txt="url(#gTxtGold)", length=None):
    cx = 256
    h = 74
    x0, x1 = cx - w / 2, cx + w / 2
    top, bot = y - h / 2, y + h / 2
    bend = 16
    dark = "#000"
    out = [
        f'<polygon points="{P((x0 - 52, top + 24), (x0 + 16, top + 24), (x0 + 16, bot + 24), (x0 - 52, bot + 24), (x0 - 30, (top + bot) / 2 + 24))}" '
        f'fill="{fill}" stroke="{OUTLINE}" stroke-width="7" stroke-linejoin="round"/>',
        f'<polygon points="{P((x1 + 52, top + 24), (x1 - 16, top + 24), (x1 - 16, bot + 24), (x1 + 52, bot + 24), (x1 + 30, (top + bot) / 2 + 24))}" '
        f'fill="{fill}" stroke="{OUTLINE}" stroke-width="7" stroke-linejoin="round"/>',
        f'<polygon points="{P((x0 + 16, bot + 24), (x0 + 16, bot - 2), (x0 - 4, bot + 6))}" fill="{dark}" opacity=".5"/>',
        f'<polygon points="{P((x1 - 16, bot + 24), (x1 - 16, bot - 2), (x1 + 4, bot + 6))}" fill="{dark}" opacity=".5"/>',
        f'<path d="M{n(x0)} {n(top)} Q{n(cx)} {n(top - bend)} {n(x1)} {n(top)} L{n(x1)} {n(bot)} Q{n(cx)} {n(bot - bend)} {n(x0)} {n(bot)} Z" '
        f'fill="{fill}" stroke="{OUTLINE}" stroke-width="7" stroke-linejoin="round" filter="url(#fShadow)"/>',
        f'<path d="M{n(x0 + 10)} {n(top + 9)} Q{n(cx)} {n(top - bend + 9)} {n(x1 - 10)} {n(top + 9)}" fill="none" stroke="#fff" '
        f'stroke-width="5" opacity=".35" stroke-linecap="round"/>',
        text(cx, y + size * .36 - 6, label, size, txt, length=length or min(w - 40, len(label) * size * .78)),
    ]
    return "".join(out)


def pass_vip():
    bg, extra = pass_bg("#c792ff", "#6a22d6", "#1e0745")
    parts = [bg,
             '<circle cx="256" cy="230" r="150" fill="#ffd23f" opacity=".45" filter="url(#fGlow)"/>',
             crown(256, 318, 290, 8.5, gem_a="url(#gGemPink)", gem_b="url(#gGemGreen)")]
    for (x, y, r) in [(110, 140, 22), (400, 120, 18), (420, 300, 14), (92, 300, 13), (256, 70, 15)]:
        parts.append(sparkle(x, y, r, "#fff7c9"))
    parts.append(ribbon("VIP", "#8a1c3a", size=66, length=150))
    return svg(512, 512, "".join(parts), extra)


def coin_face(cx, cy, r, sw):
    return (f'<ellipse cx="{n(cx + r * .1)}" cy="{n(cy + r * .06)}" rx="{n(r)}" ry="{n(r)}" fill="#9c5200" stroke="{OUTLINE}" stroke-width="{n(sw)}"/>'
            f'<circle cx="{n(cx)}" cy="{n(cy)}" r="{n(r)}" fill="url(#gGoldTop)" stroke="{OUTLINE}" stroke-width="{n(sw)}"/>'
            f'<circle cx="{n(cx)}" cy="{n(cy)}" r="{n(r * .78)}" fill="none" stroke="#b56700" stroke-width="{n(sw * .9)}" opacity=".7"/>'
            + star5(cx, cy + 2, r * .5, r * .22, "url(#gGoldV)", sw * .8) +
            f'<ellipse cx="{n(cx - r * .4)}" cy="{n(cy - r * .45)}" rx="{n(r * .22)}" ry="{n(r * .12)}" fill="#fff" opacity=".6" '
            f'transform="rotate(-35 {n(cx - r * .4)} {n(cy - r * .45)})"/>')


def pass_coins():
    bg, extra = pass_bg("#8dffb3", "#13a352", "#03361a")
    parts = [bg, '<circle cx="240" cy="250" r="150" fill="#ffd23f" opacity=".45" filter="url(#fGlow)"/>']

    def emb(cx, cy):
        return star5(cx, cy, 40, 17, "url(#gGoldV)", 5, squash=.34)
    st, _ = stack(185, 372, 98, 33, 26, 4, "gold", 6.5, dx=[0, 6, -4, 3], top_emblem=emb)
    parts.append(st)
    parts.append(f'<g filter="url(#fShadow)">{coin_face(330, 262, 92, 7)}</g>')
    parts.append(burst(392, 128, 78, 58, 12, "#ff3b4e", 6.5))
    parts.append(text(392, 152, "2X", 70, "url(#gTxtWhite)", length=96, rot=-10))
    for (x, y, r) in [(95, 150, 18), (250, 90, 14), (450, 270, 13), (70, 290, 12)]:
        parts.append(sparkle(x, y, r, "#fff7c9"))
    parts.append(ribbon("COINS", "#0d6b34", size=56))
    return svg(512, 512, "".join(parts), extra)


def pass_emotes():
    bg, extra = pass_bg("#ffb3ec", "#d6228f", "#43062f")
    clip = ('<clipPath id="cMouth"><path d="M186 212 Q256 312 326 212 Z"/></clipPath>')
    parts = [bg]
    parts.append(confetti(7, 26, 40, 40, 472, 380, size=20,
                          avoid=lambda x, y: (96 < x < 416 and 80 < y < 340) or math.hypot(x - 256, y - 256) > 225))
    bubble_stroke = (f'<g stroke="{OUTLINE}" stroke-width="16" stroke-linejoin="round" fill="{OUTLINE}">'
                     '<rect x="100" y="84" width="312" height="244" rx="70"/>'
                     '<polygon points="160,300 118,382 236,318"/></g>')
    bubble_fill = ('<g fill="#ffffff">'
                   '<rect x="100" y="84" width="312" height="244" rx="70"/>'
                   '<polygon points="160,300 118,382 236,318"/></g>'
                   '<path d="M130 120 Q160 96 210 96" fill="none" stroke="#e6e9ff" stroke-width="12" stroke-linecap="round"/>')
    parts.append(f'<g filter="url(#fShadow)">{bubble_stroke}</g>')
    parts.append(bubble_fill)
    face = (f'<g stroke="{OUTLINE}" stroke-linecap="round" stroke-linejoin="round">'
            '<path d="M176 182 Q201 148 226 182" fill="none" stroke-width="14"/>'
            '<path d="M286 182 Q311 148 336 182" fill="none" stroke-width="14"/>'
            f'<path d="M186 212 Q256 312 326 212 Z" fill="#4a0b2e" stroke-width="12"/>'
            '</g>'
            '<g clip-path="url(#cMouth)"><ellipse cx="256" cy="282" rx="42" ry="26" fill="#ff5a85"/>'
            '<rect x="186" y="206" width="140" height="16" fill="#fff"/></g>'
            f'<path d="M186 212 Q256 312 326 212 Z" fill="none" stroke="{OUTLINE}" stroke-width="12" stroke-linejoin="round"/>'
            '<ellipse cx="160" cy="226" rx="22" ry="13" fill="#ff8fb5" opacity=".85"/>'
            '<ellipse cx="352" cy="226" rx="22" ry="13" fill="#ff8fb5" opacity=".85"/>'
            f'<path d="M150 170 q-14 22 0 30 q14 -8 0 -30z" fill="#6fd3ff" stroke="{OUTLINE}" stroke-width="5"/>'
            f'<path d="M362 170 q-14 22 0 30 q14 -8 0 -30z" fill="#6fd3ff" stroke="{OUTLINE}" stroke-width="5"/>')
    parts.append(face)
    parts.append(ribbon("EMOTES", "#7a1a9e", size=52))
    return svg(512, 512, "".join(parts), clip + extra)


def pass_skins():
    bg, extra = pass_bg("#a8f6ff", "#1f86e0", "#071a52")
    parts = [bg,
             '<circle cx="165" cy="230" r="120" fill="#ffffff" opacity=".35" filter="url(#fGlow)"/>',
             '<circle cx="355" cy="290" r="110" fill="#c9fbff" opacity=".5" filter="url(#fGlow)"/>']
    parts.append(king(168, 372, .78, body="url(#gGold)", trim="url(#gMarble)", gem="url(#gGemPink)", rot=-6, sw=8))
    st, top = stack(352, 376, 92, 31, 32, 2, "crystal", 6.5, dx=[0, 4])
    parts.append(st)
    parts.append(crown(348, top + 6, 96, 6, rot=10, body="url(#gCryTop)", gem_a="url(#gGemPink)", gem_b="url(#gGem)"))
    for (x, y, r) in [(90, 140, 20), (420, 130, 22), (255, 80, 14), (450, 250, 12), (70, 280, 12), (300, 170, 10)]:
        parts.append(sparkle(x, y, r, "#ffffff"))
    parts.append(ribbon("SKINS", "#0d3f8f", size=56))
    return svg(512, 512, "".join(parts), extra)


def party_hat(cx, by, sw, hh=166):
    clip = (f'<clipPath id="cHat"><path d="M{n(cx - 74)} {n(by)} Q{n(cx)} {n(by + 26)} {n(cx + 74)} {n(by)} L{n(cx + 16)} {n(by - hh)} Z"/></clipPath>')
    stripes = []
    for i in range(-6, 8):
        y = by - i * 40
        stripes.append(f'<line x1="{n(cx - 140)}" y1="{n(y + 60)}" x2="{n(cx + 140)}" y2="{n(y - 60)}" '
                       f'stroke="{["#ffd23f", "#3aa8ff", "#2fe07a"][i % 3]}" stroke-width="18"/>')
    body = (f'<g filter="url(#fShadow)">'
            f'<path d="M{n(cx - 74)} {n(by)} Q{n(cx)} {n(by + 26)} {n(cx + 74)} {n(by)} L{n(cx + 16)} {n(by - hh)} Z" fill="#ff3b7a"/>'
            f'<g clip-path="url(#cHat)">{"".join(stripes)}</g>'
            f'<path d="M{n(cx - 74)} {n(by)} Q{n(cx)} {n(by + 26)} {n(cx + 74)} {n(by)} L{n(cx + 16)} {n(by - hh)} Z" fill="none" '
            f'stroke="{OUTLINE}" stroke-width="{n(sw)}" stroke-linejoin="round"/>'
            f'<path d="M{n(cx - 80)} {n(by - 2)} Q{n(cx)} {n(by + 32)} {n(cx + 80)} {n(by - 2)}" fill="none" stroke="#fff" '
            f'stroke-width="{n(sw * 2.4)}" stroke-linecap="round"/>'
            f'<path d="M{n(cx - 80)} {n(by - 2)} Q{n(cx)} {n(by + 32)} {n(cx + 80)} {n(by - 2)}" fill="none" stroke="{OUTLINE}" '
            f'stroke-width="{n(sw * .7)}" stroke-dasharray="1 16" stroke-linecap="round"/>'
            f'<circle cx="{n(cx + 16)}" cy="{n(by - hh - 4)}" r="26" fill="#ffd23f" stroke="{OUTLINE}" stroke-width="{n(sw)}"/>'
            f'<circle cx="{n(cx + 8)}" cy="{n(by - hh - 12)}" r="8" fill="#fff" opacity=".8"/>'
            f'</g>')
    return body, clip


def pass_host():
    bg, extra = pass_bg("#fff0a0", "#ff8a1a", "#5a1600")
    parts = [bg]
    parts.append(confetti(11, 24, 40, 40, 472, 380, size=20,
                          avoid=lambda x, y: (140 < x < 380 and 70 < y < 400) or math.hypot(x - 256, y - 256) > 225))
    st, top = stack(256, 372, 116, 39, 38, 2, "purple", 7.5, dx=[0, 5])
    parts.append(st)
    hat, clip = party_hat(260, top + 4, 7.5)
    parts.append(hat)
    for (x, y, r) in [(110, 120, 18), (410, 120, 18), (440, 300, 12), (80, 300, 12)]:
        parts.append(sparkle(x, y, r, "#fff"))
    parts.append(ribbon("HOST", "#b0122e", size=58))
    return svg(512, 512, "".join(parts), clip + extra)




# =================================================================== EPIC (dark, cinematic) LOGO + THUMBNAIL
EPIC_OUT = "#020306"
EPIC_FONT = "'Impact', 'Bahnschrift', 'Arial Black', sans-serif"

EPIC_DEFS = "".join([
    lin("gSteel", [(0, "#151c2e"), (.3, "#5d6f98"), (.46, "#e6eeff"), (.62, "#7d8db8"), (1, "#0e1424")]),
    lin("gGoldDark", [(0, "#4a2f06"), (.3, "#c9922e"), (.47, "#ffe7a6"), (.65, "#b07a20"), (1, "#2e1c03")]),
    lin("gGoldDarkV", [(0, "#ffe7a6"), (.45, "#d6a03a"), (1, "#6b4510")], x2=0, y2=1),
    lin("gCrimSide", [(0, "#1c0004"), (.3, "#7a0b1a"), (.55, "#ff3a4e"), (.7, "#8a0d1e"), (1, "#150003")]),
    rad("gCrimTop", [(0, "#ff7584"), (.5, "#b3122a"), (1, "#2a0006")], cx=.38, cy=.32, r=.8),
    rad("gGemBlue", [(0, "#e0f4ff"), (.45, "#3a9dff"), (1, "#06246e")], cx=.35, cy=.3, r=.8),
    rad("gGemRed", [(0, "#ffe0e4"), (.45, "#ff2e4a"), (1, "#5a0010")], cx=.35, cy=.3, r=.8),
    lin("gChrome", [(0, "#ffffff"), (.44, "#cfdaf2"), (.5, "#4f6290"), (.62, "#9fb2dc"), (1, "#eaf1ff")], x2=0, y2=1),
    lin("gCrimMetal", [(0, "#ffe1e1"), (.44, "#ff5a68"), (.5, "#7a0a1a"), (.64, "#e2303f"), (1, "#ff9a9a")], x2=0, y2=1),
    lin("gGoldMetal", [(0, "#fff6d0"), (.44, "#f2c35a"), (.5, "#7a4f10"), (.64, "#d9a23e"), (1, "#ffe9a8")], x2=0, y2=1),
    lin("gHex", [(0, "#232838"), (1, "#05060a")], x2=0, y2=1),
    '<radialGradient id="gBlueGlow" cx=".5" cy=".5" r=".5"><stop offset="0" stop-color="#2f6bff" stop-opacity=".95"/>'
    '<stop offset=".45" stop-color="#123a9c" stop-opacity=".6"/><stop offset="1" stop-color="#04050a" stop-opacity="0"/></radialGradient>',
    '<radialGradient id="gRedGlow" cx=".5" cy=".5" r=".5"><stop offset="0" stop-color="#ff2440" stop-opacity=".95"/>'
    '<stop offset=".45" stop-color="#7a0a1c" stop-opacity=".6"/><stop offset="1" stop-color="#04050a" stop-opacity="0"/></radialGradient>',
    '<radialGradient id="gVigDark" cx=".5" cy=".48" r=".72"><stop offset=".5" stop-color="#000" stop-opacity="0"/>'
    '<stop offset="1" stop-color="#000" stop-opacity=".8"/></radialGradient>',
    '<filter id="fBlur6" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="6"/></filter>',
    '<filter id="fBlur14" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="14"/></filter>',
    '<filter id="fBlur40" x="-80%" y="-80%" width="260%" height="260%"><feGaussianBlur stdDeviation="40"/></filter>',
    '<filter id="fDrop" x="-30%" y="-30%" width="160%" height="160%"><feDropShadow dx="0" dy="8" stdDeviation="10" flood-color="#000" flood-opacity=".8"/></filter>',
])

THEMES["crimson"] = ("url(#gCrimSide)", "url(#gCrimTop)", "#1a0004")


def with_outline(color, fn, *a, **k):
    global OUTLINE
    old = OUTLINE
    OUTLINE = color
    try:
        return fn(*a, **k)
    finally:
        OUTLINE = old


def epic_text(x, y, s, size, fill, glow, length=None, rot=0):
    tl = f' textLength="{n(length)}" lengthAdjust="spacingAndGlyphs"' if length else ""
    base = (f'x="{n(x)}" y="{n(y)}" font-family="{EPIC_FONT}" font-size="{n(size)}" text-anchor="middle" '
            f'letter-spacing="{n(size * 0.02)}"{tl}')
    return (f'<g transform="rotate({n(rot)} {n(x)} {n(y)})">'
            f'<text {base} fill="{glow}" stroke="{glow}" stroke-width="{n(size * 0.12)}" filter="url(#fBlur14)" opacity=".85">{s}</text>'
            f'<text {base} fill="#000" stroke="#000" stroke-width="{n(size * 0.1)}" stroke-linejoin="round" transform="translate(0 {n(size * 0.05)})" opacity=".8">{s}</text>'
            f'<text {base} fill="{EPIC_OUT}" stroke="{EPIC_OUT}" stroke-width="{n(size * 0.085)}" stroke-linejoin="round">{s}</text>'
            f'<text {base} fill="none" stroke="#ffffff" stroke-width="{n(size * 0.018)}" stroke-linejoin="round" opacity=".55">{s}</text>'
            f'<text {base} fill="{fill}">{s}</text>'
            '</g>')


def hex_emblem(cx, cy, r, label, size):
    pts = [(cx + r * math.cos(math.radians(60 * i - 90)), cy + r * math.sin(math.radians(60 * i - 90))) for i in range(6)]
    inner = [(cx + (r - 9) * math.cos(math.radians(60 * i - 90)), cy + (r - 9) * math.sin(math.radians(60 * i - 90))) for i in range(6)]
    return (f'<polygon points="{P(*pts)}" fill="#f2c35a" opacity=".55" filter="url(#fBlur14)"/>'
            f'<polygon points="{P(*pts)}" fill="url(#gHex)" stroke="url(#gGoldMetal)" stroke-width="{n(r * 0.09)}" stroke-linejoin="round" filter="url(#fDrop)"/>'
            f'<polygon points="{P(*inner)}" fill="none" stroke="#f2c35a" stroke-width="1.5" opacity=".6"/>'
            + epic_text(cx, cy + size * 0.36, label, size, "url(#gGoldMetal)", "#f2a43a"))


def embers(seed, count, x0, y0, x1, y1, scale=1.0):
    rnd = random.Random(seed)
    out = []
    for _ in range(count):
        x, y = rnd.uniform(x0, x1), rnd.uniform(y0, y1)
        col = "#ff8a3a" if x > (x0 + x1) / 2 else "#5aa8ff"
        r = rnd.uniform(1.2, 3.2) * scale
        out.append(f'<circle cx="{n(x)}" cy="{n(y)}" r="{n(r * 2.5)}" fill="{col}" opacity=".35" filter="url(#fBlur6)"/>'
                   f'<circle cx="{n(x)}" cy="{n(y)}" r="{n(r)}" fill="#fff4e0" opacity="{n(rnd.uniform(.5, .95))}"/>')
    return "".join(out)


def smoke(seed, count, x0, y0, x1, y1, rmin, rmax):
    rnd = random.Random(seed)
    return "".join(f'<circle cx="{n(rnd.uniform(x0, x1))}" cy="{n(rnd.uniform(y0, y1))}" r="{n(rnd.uniform(rmin, rmax))}" '
                   f'fill="#2c3346" opacity="{n(rnd.uniform(.18, .35))}" filter="url(#fBlur40)"/>' for _ in range(count))


def dark_board(cx, hy, F, Hc, zn):
    def proj(X, Z):
        return cx + X * F / Z, hy + Hc * F / Z

    out = []
    for r in range(8):
        for c in range(8):
            a, b = proj(c - 4, zn + r + 1), proj(c - 3, zn + r + 1)
            d, e = proj(c - 3, zn + r), proj(c - 4, zn + r)
            dark = (r + c) % 2 == 0
            col = "#0b0e16" if dark else "#1c2232"
            out.append(f'<polygon points="{P(a, b, d, e)}" fill="{col}"/>')
    lines = []
    for c in range(9):
        p0, p1 = proj(c - 4, zn + 8), proj(c - 4, zn - 0.3)
        col = "#3a7bff" if c < 4 else ("#ff3a50" if c > 4 else "#ffd27a")
        lines.append(f'<line x1="{n(p0[0])}" y1="{n(p0[1])}" x2="{n(p1[0])}" y2="{n(p1[1])}" stroke="{col}" stroke-width="2" opacity=".7"/>')
    for r in range(9):
        z = zn + r
        for half, col in ((-1, "#3a7bff"), (1, "#ff3a50")):
            p0, p1 = proj(0, z), proj(4 * half, z)
            lines.append(f'<line x1="{n(p0[0])}" y1="{n(p0[1])}" x2="{n(p1[0])}" y2="{n(p1[1])}" stroke="{col}" stroke-width="1.6" opacity=".55"/>')
    glow = "".join(l.replace('opacity=".7"', 'opacity=".9" filter="url(#fBlur6)"').replace('opacity=".55"', 'opacity=".6" filter="url(#fBlur6)"') for l in lines)
    far_l, far_r = proj(-4, zn + 8), proj(4, zn + 8)
    edge = (f'<line x1="{n(far_l[0])}" y1="{n(far_l[1])}" x2="{n(far_r[0])}" y2="{n(far_r[1])}" stroke="#ffffff" stroke-width="10" filter="url(#fBlur6)" opacity=".5"/>'
            f'<line x1="{n(far_l[0])}" y1="{n(far_l[1])}" x2="{n(far_r[0])}" y2="{n(far_r[1])}" stroke="#ffffff" stroke-width="2"/>')
    return "".join(out) + glow + "".join(lines) + edge


def rim(svg_piece, color, blur="fBlur14"):
    """Coloured rim-light silhouette behind a piece."""
    import re as _re
    sil = svg_piece.replace('filter="url(#fShadow)"', '')
    sil = _re.sub(r'fill="[^"]*"', f'fill="{color}"', sil)
    sil = _re.sub(r'stroke="[^"]*"', f'stroke="{color}"', sil)
    sil = sil.replace('opacity=".65"', 'opacity="1"').replace('opacity=".45"', 'opacity="1"')
    return f'<g opacity=".95" filter="url(#{blur})">{sil}</g>'


def seam(points, w):
    pts = P(*points)
    return (f'<polyline points="{pts}" fill="none" stroke="#9fd0ff" stroke-width="{n(w * 6)}" filter="url(#fBlur14)" opacity=".8"/>'
            f'<polyline points="{pts}" fill="none" stroke="#ffffff" stroke-width="{n(w * 2.2)}" filter="url(#fBlur6)"/>'
            f'<polyline points="{pts}" fill="none" stroke="#ffffff" stroke-width="{n(w)}"/>')


def epic_king(x, y, s, rot=0):
    return with_outline(EPIC_OUT, king, x, y, s, body="url(#gSteel)", trim="url(#gGoldDark)", gem="url(#gGemBlue)", rot=rot, sw=3)


def epic_stack(cx, base_y, rx, ry, h, count, dx=None):
    return with_outline(EPIC_OUT, stack, cx, base_y, rx, ry, h, count, "crimson", 2.6, dx=dx)


def epic_crown(cx, by, w, rot=0):
    return with_outline(EPIC_OUT, crown, cx, by, w, 2.6, rot=rot, gem_a="url(#gGemRed)", gem_b="url(#gGemRed)", body="url(#gGoldDarkV)")


def game_icon_epic():
    W = H = 512
    seam_pts = [(318, 0), (250, 210), (296, 212), (200, 512)]
    parts = [
        f'<rect width="{W}" height="{H}" fill="#04050a"/>',
        f'<circle cx="110" cy="250" r="260" fill="url(#gBlueGlow)" opacity=".85"/>',
        f'<circle cx="410" cy="290" r="260" fill="url(#gRedGlow)" opacity=".85"/>',
        smoke(3, 10, 0, 180, 512, 520, 60, 120),
        rays(256, 270, 28, 600, op=.035, rot=2),
        dark_board(256, 238, 560, 2.1, 4.2),
    ]
    k = epic_king(128, 430, .8, rot=-6)
    parts += [rim(k, "#3a8bff"), k]
    st, top = epic_stack(392, 436, 80, 27, 30, 3, dx=[0, 4, -3])
    cr = epic_crown(392, top + 8, 116, rot=8)
    parts += [rim(st + cr, "#ff2a44"), st, cr]
    parts += [seam(seam_pts, 3), embers(11, 34, 0, 120, 512, 470)]
    parts.append(f'<rect width="{W}" height="{H}" fill="url(#gVigDark)"/>')
    parts.append(hex_emblem(256, 282, 64, "VS", 62))
    parts.append(epic_text(256, 118, "CHESS", 132, "url(#gChrome)", "#2f6bff", rot=-3))
    parts.append(epic_text(256, 492, "CHECKERS!", 100, "url(#gCrimMetal)", "#ff2440", rot=-3))
    return svg(W, H, "".join(parts), EPIC_DEFS)


def thumbnail_epic():
    W, H = 1920, 1080
    seam_pts = [(1040, 0), (930, 470), (1010, 470), (880, 1080)]
    parts = [
        f'<rect width="{W}" height="{H}" fill="#04050a"/>',
        f'<circle cx="330" cy="560" r="900" fill="url(#gBlueGlow)" opacity=".85"/>',
        f'<circle cx="1600" cy="600" r="900" fill="url(#gRedGlow)" opacity=".85"/>',
        smoke(5, 22, 0, 500, 1920, 1100, 160, 320),
        rays(960, 430, 36, 1700, op=.03, rot=3),
        dark_board(960, 560, 1500, 2.0, 4.2),
    ]
    # back row
    p_ = with_outline(EPIC_OUT, pawn, 585, 905, .78, body="url(#gSteel)", trim="url(#gGoldDark)", rot=4, sw=3)
    parts += [rim(p_, "#3a8bff"), p_]
    for cx, by, cnt in ((1825, 890, 1), (1395, 930, 2)):
        s2, _ = epic_stack(cx, by, 92, 31, 34, cnt)
        parts += [rim(s2, "#ff2a44"), s2]
    # heroes
    k = epic_king(300, 1040, 1.58, rot=-5)
    parts += [rim(k, "#3a8bff", "fBlur40"), k]
    st, top = epic_stack(1620, 1050, 150, 50, 56, 3, dx=[0, 6, -5])
    cr = epic_crown(1620, top + 14, 220, rot=8)
    parts += [rim(st + cr, "#ff2a44", "fBlur40"), st, cr]
    # action: crimson checker leaping onto a pawn — impact flash
    parts.append('<path d="M1270 930 Q960 470 660 900" fill="none" stroke="#ff6a7a" stroke-width="6" stroke-dasharray="2 26" stroke-linecap="round" opacity=".8"/>')
    hit_p = with_outline(EPIC_OUT, pawn, 905, 1035, .95, body="url(#gSteel)", trim="url(#gGoldDark)", rot=-22, sw=3)
    parts += [rim(hit_p, "#3a8bff"), hit_p]
    parts.append('<circle cx="860" cy="800" r="150" fill="#ffffff" opacity=".22" filter="url(#fBlur40)"/>'
                 '<circle cx="860" cy="800" r="70" fill="none" stroke="#ffd2a0" stroke-width="6" opacity=".8" filter="url(#fBlur6)"/>'
                 '<circle cx="860" cy="800" r="115" fill="none" stroke="#ffffff" stroke-width="3" opacity=".45"/>')
    hop = with_outline(EPIC_OUT, disc, 980, 660, 112, 38, 40, "crimson", 2.6)
    parts.append(f'<g transform="rotate(-14 980 680)">{rim(hop, "#ff2a44")}{hop}</g>')
    for x1, y1, x2, y2 in [(1120, 640, 1260, 605), (1125, 690, 1280, 680), (1110, 735, 1230, 752)]:
        parts.append(f'<line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" stroke="#ffb0b8" stroke-width="5" stroke-linecap="round" opacity=".75"/>')
    parts += [seam(seam_pts, 5), embers(21, 90, 0, 150, 1920, 1000, 1.6)]
    parts.append(f'<rect width="{W}" height="{H}" fill="url(#gVigDark)"/>')
    parts.append(epic_text(960, 250, "CHESS", 270, "url(#gChrome)", "#2f6bff", rot=-2))
    parts.append(epic_text(960, 600, "CHECKERS!", 232, "url(#gCrimMetal)", "#ff2440", rot=-2))
    parts.append(hex_emblem(960, 352, 92, "VS", 92))
    return svg(W, H, "".join(parts), EPIC_DEFS)


# ----------------------------------------------------------------- classic black & white
MONO_DEFS = "".join([
    lin("gIvory", [(0, "#9a9a9a"), (.3, "#f4f4f2"), (.6, "#ffffff"), (1, "#a8a8a6")]),
    lin("gIvoryTrim", [(0, "#7c7c7c"), (.4, "#dcdcda"), (1, "#8a8a8a")]),
    lin("gOnyxSide", [(0, "#050505"), (.4, "#2a2a2c"), (.55, "#4a4a4e"), (1, "#060606")]),
    rad("gOnyxTop", [(0, "#5a5a5e"), (.55, "#1e1e20"), (1, "#0a0a0a")], cx=.4, cy=.35, r=.75),
    lin("gSilver", [(0, "#6c6c6c"), (.35, "#e6e6e6"), (.5, "#ffffff"), (.75, "#bdbdbd"), (1, "#5e5e5e")]),
    lin("gSilverV", [(0, "#ffffff"), (.5, "#d2d2d2"), (1, "#7a7a7a")], x2=0, y2=1),
    lin("gTxtWhiteV", [(0, "#ffffff"), (.6, "#f0f0f0"), (1, "#bcbcbc")], x2=0, y2=1),
    lin("gTxtGreyV", [(0, "#d8d8d8"), (.55, "#9c9c9c"), (1, "#5c5c5c")], x2=0, y2=1),
    rad("gBgMono", [(0, "#3a3a3c"), (.6, "#141415"), (1, "#030303")], cx=.5, cy=.42, r=.75),
    '<radialGradient id="gVigMono" cx=".5" cy=".5" r=".72">'
    '<stop offset=".55" stop-color="#000" stop-opacity="0"/><stop offset="1" stop-color="#000" stop-opacity=".7"/>'
    '</radialGradient>',
])
THEMES["onyx"] = ("url(#gOnyxSide)", "url(#gOnyxTop)", "#000000")


def mono_board(cx, hy, F, Hc, zn):
    def proj(X, Z):
        return cx + X * F / Z, hy + Hc * F / Z
    out = []
    for r in range(8):
        for c in range(8):
            a, b = proj(c - 4, zn + r + 1), proj(c - 3, zn + r + 1)
            d, e = proj(c - 3, zn + r), proj(c - 4, zn + r)
            col = "#111112" if (r + c) % 2 == 0 else "#ecece8"
            out.append(f'<polygon points="{P(a, b, d, e)}" fill="{col}"/>')
    fl, fr = proj(-4, zn + 8), proj(4, zn + 8)
    nl, nr = proj(-4, zn), proj(4, zn)
    out.append(f'<polygon points="{P(fl, fr, nr, nl)}" fill="none" stroke="#000" stroke-width="6" stroke-linejoin="round"/>')
    return "".join(out)


def mono_rim(svg_piece, color="#ffffff", op=.35, blur="fBlur14"):
    return f'<g opacity="{op}">{rim(svg_piece, color, blur)}</g>'


def mono_text(x, y, s, size, fill, rot=0):
    return epic_text(x, y, s, size, fill, "#000000", rot=rot)


def mono_king(x, y, s, rot=0):
    return with_outline("#0a0a0a", king, x, y, s, body="url(#gIvory)", trim="url(#gIvoryTrim)", gem="url(#gIvoryTrim)", rot=rot, sw=3)


def mono_pawn(x, y, s, rot=0):
    return with_outline("#0a0a0a", pawn, x, y, s, body="url(#gIvory)", trim="url(#gIvoryTrim)", rot=rot, sw=3)


def mono_stack(cx, base_y, rx, ry, h, count, dx=None):
    return with_outline("#000000", stack, cx, base_y, rx, ry, h, count, "onyx", 2.6, dx=dx)


def mono_crown(cx, by, w, rot=0):
    c = with_outline("#000000", crown, cx, by, w, 2.6, rot=rot, gem_a="#1a1a1a", gem_b="#1a1a1a", body="url(#gSilverV)")
    return c.replace("url(#gGold)", "url(#gSilver)")


def vs_emblem(cx, cy, r, size):
    return (f'<circle cx="{n(cx)}" cy="{n(cy)}" r="{n(r)}" fill="#0c0c0d" stroke="#ffffff" stroke-width="{n(r * .08)}" filter="url(#fDrop)"/>'
            f'<circle cx="{n(cx)}" cy="{n(cy)}" r="{n(r * .82)}" fill="none" stroke="#8a8a8a" stroke-width="1.5"/>'
            + mono_text(cx, cy + size * 0.36, "VS", size, "url(#gTxtWhiteV)"))


def game_icon_mono():
    W = H = 512
    parts = [f'<rect width="{W}" height="{H}" fill="url(#gBgMono)"/>',
             mono_board(256, 238, 560, 2.1, 4.2)]
    k = mono_king(128, 430, .8, rot=-6)
    parts += [mono_rim(k, op=.25), k]
    st, top = mono_stack(392, 436, 80, 27, 30, 3, dx=[0, 4, -3])
    cr = mono_crown(392, top + 8, 116, rot=8)
    parts += [mono_rim(st + cr, op=.45), st, cr]
    parts.append(f'<rect width="{W}" height="{H}" fill="url(#gVigMono)"/>')
    parts.append(vs_emblem(256, 282, 58, 60))
    parts.append(mono_text(256, 118, "CHESS", 132, "url(#gTxtWhiteV)", rot=-3))
    parts.append(mono_text(256, 492, "CHECKERS!", 100, "url(#gTxtGreyV)", rot=-3))
    return svg(W, H, "".join(parts), EPIC_DEFS + MONO_DEFS)


def thumbnail_mono():
    W, H = 1920, 1080
    parts = [f'<rect width="{W}" height="{H}" fill="url(#gBgMono)"/>',
             mono_board(960, 560, 1500, 2.0, 4.2)]
    for x, y, s, r in ((585, 905, .78, 4), (905, 960, .82, -4)):
        p_ = mono_pawn(x, y, s, rot=r)
        parts += [mono_rim(p_, op=.2), p_]
    for cx, by, cnt in ((1825, 890, 1), (1395, 930, 2)):
        s2, _ = mono_stack(cx, by, 92, 31, 34, cnt)
        parts += [mono_rim(s2, op=.4), s2]
    k = mono_king(300, 1040, 1.58, rot=-5)
    parts += [mono_rim(k, op=.25, blur="fBlur40"), k]
    st, top = mono_stack(1620, 1050, 150, 50, 56, 3, dx=[0, 6, -5])
    cr = mono_crown(1620, top + 14, 220, rot=8)
    parts += [mono_rim(st + cr, op=.45, blur="fBlur40"), st, cr]
    parts.append(f'<rect width="{W}" height="{H}" fill="url(#gVigMono)"/>')
    parts.append(mono_text(960, 250, "CHESS", 270, "url(#gTxtWhiteV)", rot=-2))
    parts.append(mono_text(960, 600, "CHECKERS!", 232, "url(#gTxtGreyV)", rot=-2))
    parts.append(vs_emblem(960, 352, 84, 88))
    return svg(W, H, "".join(parts), EPIC_DEFS + MONO_DEFS)


# ----------------------------------------------------------------- classic wood (v3)
WOOD_DEFS = "".join([
    lin("gIvW", [(0, "#a89b82"), (.28, "#f3ead6"), (.55, "#fffaf0"), (1, "#b3a68c")]),
    lin("gTeal", [(0, "#173e44"), (.45, "#3f8f88"), (1, "#173e44")]),
    lin("gEbSide", [(0, "#050404"), (.4, "#2a2424"), (.55, "#433a3a"), (1, "#060505")]),
    rad("gEbTop", [(0, "#4a4040"), (.55, "#1d1818"), (1, "#0a0808")], cx=.4, cy=.35, r=.75),
    lin("gBurg", [(0, "#d9545f"), (.5, "#a3303d"), (1, "#5c1820")], x2=0, y2=1),
    lin("gIvTxt", [(0, "#fffdf6"), (.55, "#f1e6cf"), (1, "#c9b996")], x2=0, y2=1),
    lin("gBurgTxt", [(0, "#f08a92"), (.45, "#c23c4a"), (1, "#7a1f2a")], x2=0, y2=1),
    lin("gIvCrown", [(0, "#fffaf0"), (.5, "#e9dcc0"), (1, "#a89b82")], x2=0, y2=1),
    rad("gBgWood", [(0, "#4a3426"), (.45, "#21160f"), (1, "#070504")], cx=.5, cy=.38, r=.8),
    rad("gWarm", [(0, "#ffcf9a"), (1, "#ffcf9a00")]),
    '<radialGradient id="gVigW" cx=".5" cy=".5" r=".72">'
    '<stop offset=".5" stop-color="#000" stop-opacity="0"/><stop offset="1" stop-color="#000" stop-opacity=".75"/>'
    '</radialGradient>',
])
THEMES["ebony"] = ("url(#gEbSide)", "url(#gEbTop)", "#a3303d")


def wood_board(cx, hy, F, Hc, zn):
    def proj(X, Z):
        return cx + X * F / Z, hy + Hc * F / Z
    out = []
    fl, fr = proj(-4.45, zn + 8.45), proj(4.45, zn + 8.45)
    nl, nr = proj(-4.45, zn - 0.45), proj(4.45, zn - 0.45)
    out.append(f'<polygon points="{P(fl, fr, nr, nl)}" fill="#3b2416"/>')
    out.append(f'<polygon points="{P(nl, nr, (nr[0], nr[1] + 14), (nl[0], nl[1] + 14))}" fill="#22140c"/>')
    for r in range(8):
        for c in range(8):
            a, b = proj(c - 4, zn + r + 1), proj(c - 3, zn + r + 1)
            d, e = proj(c - 3, zn + r), proj(c - 4, zn + r)
            col = "#8b5a3c" if (r + c) % 2 == 0 else "#e8d2ac"
            out.append(f'<polygon points="{P(a, b, d, e)}" fill="{col}"/>')
    # soft sheen
    out.append(f'<polygon points="{P(proj(-4, zn + 8), proj(4, zn + 8), proj(4, zn), proj(-4, zn))}" fill="url(#gWarm)" opacity=".18"/>')
    return "".join(out)


def wood_king(x, y, s, rot=0):
    return with_outline("#120c08", king, x, y, s, body="url(#gIvW)", trim="url(#gTeal)", gem="url(#gTeal)", rot=rot, sw=3)


def wood_pawn(x, y, s, rot=0):
    return with_outline("#120c08", pawn, x, y, s, body="url(#gIvW)", trim="url(#gTeal)", rot=rot, sw=3)


def wood_stack(cx, base_y, rx, ry, h, count, dx=None):
    return with_outline("#000000", stack, cx, base_y, rx, ry, h, count, "ebony", 2.6, dx=dx)


def wood_crown(cx, by, w, rot=0):
    c = with_outline("#000000", crown, cx, by, w, 2.6, rot=rot, gem_a="url(#gBurg)", gem_b="url(#gBurg)", body="url(#gIvCrown)")
    return c.replace("url(#gGold)", "url(#gIvCrown)")


def wood_text(x, y, s, size, fill, rot=0):
    return epic_text(x, y, s, size, fill, "#000000", rot=rot)


def burg_emblem(cx, cy, r, size):
    return (f'<circle cx="{n(cx)}" cy="{n(cy)}" r="{n(r * 1.25)}" fill="#a3303d" opacity=".35" filter="url(#fBlur14)"/>'
            f'<circle cx="{n(cx)}" cy="{n(cy)}" r="{n(r)}" fill="url(#gBurg)" stroke="#f3ead6" stroke-width="{n(r * .09)}" filter="url(#fDrop)"/>'
            f'<circle cx="{n(cx)}" cy="{n(cy)}" r="{n(r * .8)}" fill="none" stroke="#f3ead6" stroke-width="1.6" opacity=".5"/>'
            + wood_text(cx, cy + size * 0.36, "VS", size, "url(#gIvTxt)"))


def warm_light(cx, cy, r, op):
    return f'<circle cx="{n(cx)}" cy="{n(cy)}" r="{n(r)}" fill="url(#gWarm)" opacity="{op}"/>'


def game_icon_wood():
    W = H = 512
    parts = [f'<rect width="{W}" height="{H}" fill="url(#gBgWood)"/>',
             warm_light(256, 170, 300, .22),
             wood_board(256, 238, 560, 2.1, 4.2)]
    k = wood_king(128, 432, .8, rot=-6)
    parts += [mono_rim(k, "#ffd9a8", .35), k]
    st, top = wood_stack(392, 438, 80, 27, 30, 3, dx=[0, 4, -3])
    cr = wood_crown(392, top + 8, 116, rot=8)
    parts += [mono_rim(st + cr, "#ffd9a8", .45), st, cr]
    parts.append(f'<rect width="{W}" height="{H}" fill="url(#gVigW)"/>')
    parts.append(burg_emblem(256, 284, 56, 58))
    parts.append(wood_text(256, 120, "CHESS", 134, "url(#gIvTxt)", rot=-3))
    parts.append(wood_text(256, 494, "CHECKERS!", 100, "url(#gBurgTxt)", rot=-3))
    return svg(W, H, "".join(parts), EPIC_DEFS + MONO_DEFS + WOOD_DEFS)


def thumbnail_wood():
    W, H = 1920, 1080
    parts = [f'<rect width="{W}" height="{H}" fill="url(#gBgWood)"/>',
             warm_light(960, 300, 1100, .2),
             wood_board(960, 560, 1500, 2.0, 4.2)]
    for x, y, s_, r in ((585, 905, .78, 4), (905, 960, .82, -4)):
        p_ = wood_pawn(x, y, s_, rot=r)
        parts += [mono_rim(p_, "#ffd9a8", .3), p_]
    for cx, by, cnt in ((1825, 890, 1), (1395, 930, 2)):
        s2, _ = wood_stack(cx, by, 92, 31, 34, cnt)
        parts += [mono_rim(s2, "#ffd9a8", .4), s2]
    k = wood_king(300, 1040, 1.58, rot=-5)
    parts += [mono_rim(k, "#ffd9a8", .35, blur="fBlur40"), k]
    st, top = wood_stack(1620, 1050, 150, 50, 56, 3, dx=[0, 6, -5])
    cr = wood_crown(1620, top + 14, 220, rot=8)
    parts += [mono_rim(st + cr, "#ffd9a8", .45, blur="fBlur40"), st, cr]
    parts.append(f'<rect width="{W}" height="{H}" fill="url(#gVigW)"/>')
    parts.append(wood_text(960, 250, "CHESS", 270, "url(#gIvTxt)", rot=-2))
    parts.append(wood_text(960, 600, "CHECKERS!", 232, "url(#gBurgTxt)", rot=-2))
    parts.append(burg_emblem(960, 352, 80, 86))
    return svg(W, H, "".join(parts), EPIC_DEFS + MONO_DEFS + WOOD_DEFS)


# ----------------------------------------------------------------- render
def find_browser():
    for p in [r"C:\Program Files\Google\Chrome\Application\chrome.exe",
              r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe",
              r"C:\Program Files\Microsoft\Edge\Application\msedge.exe"]:
        if os.path.exists(p):
            return p
    return shutil.which("msedge") or shutil.which("chrome")


def render(browser, svg_path, png_path, w, h, profile):
    html = os.path.join(profile, "page.html")
    with open(svg_path, encoding="utf-8") as f:
        content = f.read()
    with open(html, "w", encoding="utf-8") as f:
        f.write(f'<!doctype html><html><head><meta charset="utf-8"><style>html,body{{margin:0;padding:0;overflow:hidden;'
                f'background:transparent}}svg{{display:block}}</style></head><body>{content}</body></html>')
    if os.path.exists(png_path):
        os.remove(png_path)
    subprocess.run([browser, "--headless=new", "--disable-gpu", "--hide-scrollbars", "--force-device-scale-factor=1",
                    f"--user-data-dir={os.path.join(profile, 'prof')}", "--default-background-color=00000000",
                    f"--window-size={w},{h}", f"--screenshot={png_path}", "file:///" + html.replace("\\", "/")],
                   check=False, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=400)
    return os.path.exists(png_path)


def main():
    jobs = [
        ("Logo", "GameIcon_512", game_icon_wood, 512, 512),
        ("Logo", "Thumbnail_1920x1080", thumbnail_wood, 1920, 1080),
        ("GamePasses", "01_VIP_Club", pass_vip, 512, 512),
        ("GamePasses", "02_Double_Coins", pass_coins, 512, 512),
        ("GamePasses", "03_Emote_Party", pass_emotes, 512, 512),
        ("GamePasses", "04_Royal_Skins", pass_skins, 512, 512),
        ("GamePasses", "05_Party_Host", pass_host, 512, 512),
    ]
    only = sys.argv[1:]
    browser = find_browser()
    profile = tempfile.mkdtemp(prefix="cvc_render_")
    try:
        for folder, name, fn, w, h in jobs:
            if only and name not in only:
                continue
            d = os.path.join(ASSETS, folder)
            os.makedirs(d, exist_ok=True)
            sp = os.path.join(d, name + ".svg")
            with open(sp, "w", encoding="utf-8") as f:
                f.write(fn())
            ok = render(browser, sp, os.path.join(d, name + ".png"), w, h, profile) if browser else False
            print(f"{name}: svg ok, png {'ok' if ok else 'FAILED'}")
    finally:
        shutil.rmtree(profile, ignore_errors=True)


if __name__ == "__main__":
    main()
