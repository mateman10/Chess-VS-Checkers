#!/usr/bin/env python3
"""
Chess VS Checkers! — promo video (1920x1080, 30 fps, ~24 s, MP4/H.264, no audio).
Built from the game's own art (Assets/Logo) + simple 2D board animation.
Requires: pillow, numpy, imageio-ffmpeg.   Output: Assets/Video/ChessVsCheckers_Promo.mp4
"""
import math
import os
import subprocess

import imageio_ffmpeg
from PIL import Image, ImageDraw, ImageFilter, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
ASSETS = os.path.join(ROOT, "Assets")
OUT_DIR = os.path.join(ASSETS, "Video")
OUT = os.path.join(OUT_DIR, "ChessVsCheckers_Promo_v3.mp4")

W, H, FPS = 1920, 1080, 30
FONT = r"C:\Windows\Fonts\impact.ttf"
FONT_BOLD = r"C:\Windows\Fonts\seguibl.ttf"
SYM = r"C:\Windows\Fonts\seguisym.ttf"

IVORY = (243, 234, 214)
IVORY_DK = (190, 176, 150)
BURG = (163, 48, 61)
TEAL = (63, 143, 136)
LIGHT_SQ = (232, 210, 172)
DARK_SQ = (139, 90, 60)
FRAME = (59, 36, 22)
EBONY = (30, 26, 26)

thumb = Image.open(os.path.join(ASSETS, "Logo", "Thumbnail_1920x1080.png")).convert("RGB")
icon = Image.open(os.path.join(ASSETS, "Logo", "GameIcon_512.png")).convert("RGB")
bg_blur = thumb.filter(ImageFilter.GaussianBlur(18))
bg_dark = Image.blend(bg_blur, Image.new("RGB", (W, H), (10, 7, 5)), 0.55)

_font_cache = {}


def font(size, path=FONT):
    key = (path, size)
    if key not in _font_cache:
        _font_cache[key] = ImageFont.truetype(path, size)
    return _font_cache[key]


def ease(a):
    a = max(0.0, min(1.0, a))
    return 1 - (1 - a) ** 3


def text_center(draw, cx, cy, s, size, fill=IVORY, stroke=(0, 0, 0), sw=None, path=FONT, alpha=1.0):
    f = font(size, path)
    sw = sw if sw is not None else max(3, size // 12)
    bbox = draw.textbbox((0, 0), s, font=f, stroke_width=sw)
    w, h = bbox[2] - bbox[0], bbox[3] - bbox[1]
    x, y = cx - w / 2 - bbox[0], cy - h / 2 - bbox[1]
    if alpha < 1:
        layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        d2 = ImageDraw.Draw(layer)
        d2.text((x, y + size * 0.06), s, font=f, fill=(0, 0, 0, int(160 * alpha)), stroke_width=sw, stroke_fill=(0, 0, 0, int(160 * alpha)))
        d2.text((x, y), s, font=f, fill=fill + (int(255 * alpha),), stroke_width=sw, stroke_fill=stroke + (int(255 * alpha),))
        return layer
    draw.text((x, y + size * 0.06), s, font=f, fill=(0, 0, 0), stroke_width=sw, stroke_fill=(0, 0, 0))
    draw.text((x, y), s, font=f, fill=fill, stroke_width=sw, stroke_fill=stroke)
    return None


def put_text(img, cx, cy, s, size, fill=IVORY, alpha=1.0, path=FONT):
    if alpha <= 0:
        return img
    if alpha >= 1:
        text_center(ImageDraw.Draw(img), cx, cy, s, size, fill=fill, path=path)
        return img
    layer = text_center(ImageDraw.Draw(img), cx, cy, s, size, fill=fill, path=path, alpha=alpha)
    base = img.convert("RGBA")
    base.alpha_composite(layer)
    return base.convert("RGB")


def fade(img, a):
    """a = 0 → black, 1 → image"""
    if a >= 1:
        return img
    return Image.blend(Image.new("RGB", (W, H), (0, 0, 0)), img, max(0.0, a))


# ------------------------------------------------------------ 2D board scene
BS = 92  # square size
BX, BY = W // 2 - 4 * BS, 150  # board top-left


def sq_center(c, r):  # c,r: 0..7, r=0 bottom (white side)
    return BX + c * BS + BS / 2, BY + (7 - r) * BS + BS / 2


def draw_board(img):
    d = ImageDraw.Draw(img)
    d.rounded_rectangle((BX - 26, BY - 26, BX + 8 * BS + 26, BY + 8 * BS + 26), 16, fill=FRAME)
    for r in range(8):
        for c in range(8):
            x0, y0 = BX + c * BS, BY + (7 - r) * BS
            d.rectangle((x0, y0, x0 + BS, y0 + BS), fill=DARK_SQ if (r + c) % 2 == 0 else LIGHT_SQ)


GLYPH = {"K": "♚", "Q": "♛", "R": "♜", "B": "♝", "N": "♞", "P": "♟"}


def draw_chess(img, kind, x, y, alpha=1.0, scale=1.0):
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    r = BS * 0.40 * scale
    a = int(255 * alpha)
    d.ellipse((x - r, y - r + 6, x + r, y + r + 6), fill=(0, 0, 0, int(90 * alpha)))
    d.ellipse((x - r, y - r, x + r, y + r), fill=IVORY + (a,), outline=(20, 16, 12, a), width=4)
    d.ellipse((x - r * 0.82, y - r * 0.82, x + r * 0.82, y + r * 0.82), outline=TEAL + (a,), width=4)
    f = font(int(BS * 0.56 * scale), SYM)
    g = GLYPH[kind]
    bb = d.textbbox((0, 0), g, font=f)
    d.text((x - (bb[2] - bb[0]) / 2 - bb[0], y - (bb[3] - bb[1]) / 2 - bb[1]), g, font=f, fill=(30, 70, 78, a))
    img.alpha_composite(layer)


def draw_checker(img, x, y, alpha=1.0, lift=0.0, king=False):
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    r = BS * 0.40
    a = int(255 * alpha)
    d.ellipse((x - r, y - r + 8 + lift * 0.4, x + r, y + r + 8 + lift * 0.4), fill=(0, 0, 0, int(110 * alpha)))
    y -= lift
    d.ellipse((x - r, y - r + 6, x + r, y + r + 6), fill=BURG + (a,))
    d.ellipse((x - r, y - r, x + r, y + r), fill=EBONY + (a,), outline=(0, 0, 0, a), width=3)
    d.ellipse((x - r * 0.72, y - r * 0.72, x + r * 0.72, y + r * 0.72), outline=IVORY + (a,), width=5)
    if king:
        f = font(int(BS * 0.5), SYM)
        bb = d.textbbox((0, 0), "♛", font=f)
        d.text((x - (bb[2] - bb[0]) / 2 - bb[0], y - (bb[3] - bb[1]) / 2 - bb[1]), "♛", font=f, fill=IVORY + (a,))
    img.alpha_composite(layer)


def board_scene(t, caption_lines):
    """t in [0,1] across the scene. A checker double-jumps over two chess pieces."""
    img = bg_dark.copy().convert("RGBA")
    draw_board(img)
    chess = [("R", 0, 0), ("N", 1, 0), ("K", 4, 0), ("Q", 3, 0), ("P", 2, 1), ("P", 5, 1), ("B", 2, 3), ("P", 4, 5)]
    checkers = [(c, r) for r in (6, 7) for c in range(8) if not (c == 3 and r == 6)]
    hop_start = (3, 6)
    path = [(3, 6), (1, 4) if False else (5, 4), (3, 2)]  # jumps over (4,5) then (4,3)? keep simple: two jumps
    # victims: pawn at (4,5) and bishop at (2,3)? → use squares between path points
    path = [(3, 6), (5, 4), (3, 2)]
    victims = [(4, 5), (4, 3)]
    chess = [p for p in chess if (p[1], p[2]) not in victims] + [("P", 4, 5), ("B", 4, 3)]

    # timeline: 0.15–0.45 jump 1, 0.45–0.75 jump 2
    seg = None
    pos = sq_center(*path[0])
    lift = 0
    if t < 0.15:
        pos = sq_center(*path[0])
    elif t < 0.45:
        a = ease((t - 0.15) / 0.30)
        p0, p1 = sq_center(*path[0]), sq_center(*path[1])
        pos = (p0[0] + (p1[0] - p0[0]) * a, p0[1] + (p1[1] - p0[1]) * a)
        lift = math.sin(a * math.pi) * 70
        seg = 0
    elif t < 0.75:
        a = ease((t - 0.45) / 0.30)
        p0, p1 = sq_center(*path[1]), sq_center(*path[2])
        pos = (p0[0] + (p1[0] - p0[0]) * a, p0[1] + (p1[1] - p0[1]) * a)
        lift = math.sin(a * math.pi) * 70
        seg = 1
    else:
        pos = sq_center(*path[2])

    for kind, c, r in chess:
        alpha = 1.0
        if (c, r) == victims[0] and t > 0.30:
            alpha = max(0.0, 1 - (t - 0.30) / 0.12)
        if (c, r) == victims[1] and t > 0.60:
            alpha = max(0.0, 1 - (t - 0.60) / 0.12)
        if alpha > 0:
            x, y = sq_center(c, r)
            draw_chess(img, kind, x, y, alpha)
    for c, r in checkers:
        x, y = sq_center(c, r)
        draw_checker(img, x, y)
    draw_checker(img, pos[0], pos[1], lift=lift)
    out = img.convert("RGB")
    if t > 0.5:
        out = put_text(out, W / 2, BY + 8 * BS + 60, "COMBO x2!", 64, fill=(240, 138, 146), alpha=min(1, (t - 0.5) * 5))
    for i, line in enumerate(caption_lines):
        out = put_text(out, W / 2, 75 + i * 0, line, 74, alpha=min(1, t * 6))
    return out


# ------------------------------------------------------------ scenes
def scene_title(t):
    z = 1.0 + 0.08 * t
    w2, h2 = int(W / z), int(H / z)
    x0, y0 = (W - w2) // 2, int((H - h2) * 0.35)
    img = thumb.crop((x0, y0, x0 + w2, y0 + h2)).resize((W, H), Image.LANCZOS)
    return fade(img, t * 4)


def feather(im, pad=40):
    """Soft rounded edges so cut-outs blend into the background."""
    m = Image.new("L", im.size, 0)
    ImageDraw.Draw(m).rounded_rectangle((pad, pad, im.size[0] - pad, im.size[1] - pad), 60, fill=255)
    m = m.filter(ImageFilter.GaussianBlur(pad / 2))
    out = im.convert("RGBA")
    out.putalpha(m)
    return out


KING_CUT = feather(thumb.crop((110, 400, 440, 1075)))
STACK_CUT = feather(thumb.crop((1430, 640, 1810, 1075)))


def scene_sides(t):
    img = bg_dark.copy().convert("RGBA")
    a1, a2 = ease(t * 3), ease((t - 0.25) * 3)
    kx = int(-400 + (440 - -400) * a1)
    img.alpha_composite(KING_CUT, (kx, 280))
    sx = int(W + 50 - (W + 50 - 1140) * a2)
    img.alpha_composite(STACK_CUT, (max(0, min(W - 1, sx)), 470)) if sx < W else None
    img = img.convert("RGB")
    img = put_text(img, W / 2, 130, "PICK YOUR SIDE!", 110, alpha=min(1, t * 6))
    img = put_text(img, 600, 1000, "WHITE: 16 CHESS PIECES", 62, alpha=a1)
    img = put_text(img, 1330, 1000, "BLACK: 24 CHECKERS", 62, fill=(240, 138, 146), alpha=a2)
    return img


def scene_board(t):
    return board_scene(t, ["JUMP TO CAPTURE — CHAIN COMBOS!"])


def card(lines, t, sub=None, colors=None):
    img = bg_dark.copy()
    n = len(lines)
    for i, s in enumerate(lines):
        a = ease((t - i * 0.12) * 4)
        y = H / 2 - (n - 1) * 70 + i * 140
        img = put_text(img, W / 2 + (1 - a) * 200, y, s, 100, fill=(colors[i] if colors else IVORY), alpha=a)
    if sub:
        img = put_text(img, W / 2, H - 150, sub, 50, fill=IVORY_DK, alpha=ease((t - 0.4) * 4), path=FONT_BOLD)
    return img


def scene_goals(t):
    return card(["CHESS: CAPTURE EVERY CHECKER", "CHECKERS: BREAK THROUGH!"], t,
                sub="One disc on the last row wins — or take the King!", colors=[IVORY, (240, 138, 146)])


def scene_features(t):
    return card(["10 POWER TACTICS", "FAST 3-MINUTE MATCHES", "SEASON PASS & RANKED"], t,
                sub="Beat 4 AI rivals: NOVA  ·  VOLT  ·  BLAZE  ·  OMEGA")


def scene_end(t):
    img = bg_dark.copy()
    s = 0.6 + 0.4 * ease(t * 3)
    size = int(520 * s)
    ic = icon.resize((size, size), Image.LANCZOS)
    img.paste(ic, ((W - size) // 2, int(H * 0.42 - size / 2)))
    img = put_text(img, W / 2, H - 170, "PLAY NOW — FREE!", 110, fill=IVORY, alpha=ease((t - 0.25) * 4))
    img = put_text(img, W / 2, H - 70, "Code RELEASE = 250 free coins", 46, fill=IVORY_DK, alpha=ease((t - 0.45) * 4), path=FONT_BOLD)
    return fade(img, min(1, (1 - t) * 6) if t > 0.85 else 1)


SCENES = [(scene_title, 3.0), (scene_sides, 3.5), (scene_board, 5.0), (scene_goals, 3.5), (scene_features, 4.0), (scene_end, 4.0)]


def main():
    os.makedirs(OUT_DIR, exist_ok=True)
    exe = imageio_ffmpeg.get_ffmpeg_exe()
    cmd = [exe, "-y", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-",
           "-c:v", "libx264", "-pix_fmt", "yuv420p", "-preset", "medium", "-crf", "20", "-movflags", "+faststart", OUT]
    proc = subprocess.Popen(cmd, stdin=subprocess.PIPE, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    prev_last = None
    total = 0
    for fn, dur in SCENES:
        frames = int(dur * FPS)
        for i in range(frames):
            t = i / max(1, frames - 1)
            img = fn(t)
            # short cross-fade from previous scene
            if prev_last is not None and i < 8:
                img = Image.blend(prev_last, img, (i + 1) / 9)
            proc.stdin.write(img.tobytes())
            total += 1
        prev_last = fn(1.0)
    proc.stdin.close()
    proc.wait()
    print(f"{total} frames ({total / FPS:.1f}s) -> {OUT}  exit={proc.returncode}")
    # preview stills
    for k, (fn, _) in enumerate(SCENES):
        fn(0.7).save(os.path.join(OUT_DIR, f"preview_{k + 1}.png"))


if __name__ == "__main__":
    main()
