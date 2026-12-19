# Generates every sprite, background, font and sound for Snowball Chaos.
# Usage: python gen_assets.py [preview_dir]
import math
import os
import random
import sys
import wave

import numpy as np
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "assets")
os.makedirs(OUT, exist_ok=True)
PREV = sys.argv[1] if len(sys.argv) > 1 else None
random.seed(7)

# ---------------------------------------------------------------- palette
OL = (26, 22, 44)
SNOW = ((255, 255, 255), (222, 234, 252), (168, 192, 234))
SLUSH = ((236, 246, 255), (190, 214, 244), (132, 164, 216))
SKINS = [
    ((255, 214, 176), (238, 170, 128), (190, 112, 86)),
    ((214, 150, 100), (170, 108, 70), (120, 70, 50)),
    ((255, 226, 196), (244, 190, 150), (200, 130, 100)),
]
TEAM = [
    dict(jacket=((255, 124, 96), (226, 56, 48), (148, 24, 44)),
         pants=((96, 60, 110), (64, 40, 84), (40, 24, 56)),
         accent=((255, 240, 130), (250, 196, 40), (196, 128, 16))),
    dict(jacket=((124, 188, 255), (48, 112, 232), (28, 56, 156)),
         pants=((70, 80, 130), (44, 50, 96), (26, 28, 64)),
         accent=((210, 255, 250), (96, 224, 216), (40, 150, 160))),
]
BOOT = ((120, 84, 60), (84, 54, 40), (52, 32, 28))
FUR = ((184, 130, 84), (136, 88, 54), (90, 54, 38))
HAIR = ((150, 96, 50), (104, 62, 34), (70, 40, 26))
THERMOS = ((160, 236, 160), (60, 170, 90), (30, 100, 70))
TWIG = (104, 62, 34)


# ---------------------------------------------------------------- pixel helpers
def new(w=32, h=32):
    return np.zeros((h, w, 4), np.uint8)


def put(a, x, y, c, alpha=255):
    x = int(x)
    y = int(y)
    if 0 <= x < a.shape[1] and 0 <= y < a.shape[0]:
        a[y, x] = (c[0], c[1], c[2], alpha)


def shade(ramp, dx, dy):
    s = dx * -0.6 + dy * -0.8
    return ramp[0] if s > 0.38 else ramp[2] if s < -0.42 else ramp[1]


def ell(a, cx, cy, rx, ry, ramp, ymax=None, ymin=None):
    for y in range(int(cy - ry - 1), int(cy + ry + 2)):
        if ymax is not None and y > ymax:
            continue
        if ymin is not None and y < ymin:
            continue
        for x in range(int(cx - rx - 1), int(cx + rx + 2)):
            dx = (x - cx) / rx
            dy = (y - cy) / ry
            if dx * dx + dy * dy <= 1.0:
                put(a, x, y, shade(ramp, dx, dy))


def rect(a, x0, y0, w, h, ramp):
    for y in range(y0, y0 + h):
        for x in range(x0, x0 + w):
            c = ramp[1]
            if x == x0 and w > 2:
                c = ramp[0]
            if x == x0 + w - 1 and w > 1:
                c = ramp[2]
            put(a, x, y, c)


def line(a, x0, y0, x1, y1, c, thick=1):
    n = int(max(abs(x1 - x0), abs(y1 - y0))) + 1
    for i in range(n + 1):
        t = i / max(1, n)
        x = round(x0 + (x1 - x0) * t)
        y = round(y0 + (y1 - y0) * t)
        for ox in range(thick):
            for oy in range(thick):
                put(a, x + ox, y + oy, c)


def outline(a, col=OL):
    m = a[:, :, 3] > 0
    n = np.zeros_like(m)
    n[1:, :] |= m[:-1, :]
    n[:-1, :] |= m[1:, :]
    n[:, 1:] |= m[:, :-1]
    n[:, :-1] |= m[:, 1:]
    edge = n & ~m
    out = a.copy()
    out[edge] = (col[0], col[1], col[2], 255)
    return out


def comp(dst, src, ox=0, oy=0):
    h, w = src.shape[:2]
    for y in range(h):
        for x in range(w):
            if src[y, x, 3] > 0:
                X = x + ox
                Y = y + oy
                if 0 <= X < dst.shape[1] and 0 <= Y < dst.shape[0]:
                    dst[Y, X] = src[y, x]


def save(a, name):
    Image.fromarray(a, "RGBA").save(os.path.join(OUT, name))


def preview(a, name, scale=4, bg=(120, 140, 180)):
    if not PREV:
        return
    os.makedirs(PREV, exist_ok=True)
    im = Image.fromarray(a, "RGBA")
    base = Image.new("RGBA", im.size, bg + (255,))
    base.alpha_composite(im)
    base = base.resize((im.width * scale, im.height * scale), Image.NEAREST)
    base.convert("RGB").save(os.path.join(PREV, name))


# ---------------------------------------------------------------- kids
CLSP = [
    dict(tw=9, th=8, hr=5.0, leg=5, hat="cap", skin=0, spread=0),     # Pitcher
    dict(tw=8, th=9, hr=5.0, leg=7, hat="pom", skin=2, spread=0),     # Lobber
    dict(tw=7, th=6, hr=4.5, leg=4, hat="band", skin=1, spread=0),    # Rusher
    dict(tw=13, th=10, hr=5.5, leg=5, hat="fur", skin=0, spread=1),   # Bruiser
    dict(tw=9, th=8, hr=5.0, leg=5, hat="medic", skin=1, spread=0),   # Cocoa Kid
    dict(tw=10, th=9, hr=5.0, leg=5, hat="helm", skin=0, spread=0, sword=True),  # Squire
]
STEEL = ((214, 220, 232), (156, 164, 184), (98, 106, 130))
# grown-ups for the shelter: four builds, each in two outfits
CLSP += [
    dict(tw=9, th=10, hr=4.6, leg=7, hat="hair", skin=0, spread=0, adult=True),
    dict(tw=10, th=10, hr=4.6, leg=7, hat="cap", skin=1, spread=0, adult=True),
    dict(tw=8, th=10, hr=4.4, leg=8, hat="bald", skin=2, spread=0, adult=True),
    dict(tw=10, th=9, hr=4.8, leg=6, hat="pom", skin=0, spread=1, adult=True),
]


def _ramp(r, g, b):
    return ((min(255, r + 40), min(255, g + 40), min(255, b + 40)), (r, g, b), (int(r * 0.62), int(g * 0.62), int(b * 0.66)))


PPAL = [
    [dict(jacket=_ramp(84, 140, 96), pants=_ramp(60, 64, 96), accent=_ramp(210, 190, 120), hair=_ramp(60, 44, 36)),
     dict(jacket=_ramp(170, 96, 150), pants=_ramp(70, 60, 70), accent=_ramp(220, 220, 230), hair=_ramp(196, 150, 70))],
    [dict(jacket=_ramp(150, 110, 70), pants=_ramp(52, 70, 110), accent=_ramp(200, 70, 60), hair=_ramp(50, 40, 40)),
     dict(jacket=_ramp(90, 100, 120), pants=_ramp(60, 50, 44), accent=_ramp(70, 130, 190), hair=_ramp(50, 40, 40))],
    [dict(jacket=_ramp(190, 170, 110), pants=_ramp(80, 70, 60), accent=_ramp(120, 90, 60), hair=_ramp(120, 120, 126)),
     dict(jacket=_ramp(110, 150, 170), pants=_ramp(44, 48, 70), accent=_ramp(230, 230, 220), hair=_ramp(120, 120, 126))],
    [dict(jacket=_ramp(200, 120, 60), pants=_ramp(70, 80, 60), accent=_ramp(120, 60, 130), hair=_ramp(90, 60, 40)),
     dict(jacket=_ramp(120, 90, 150), pants=_ramp(50, 56, 80), accent=_ramp(230, 200, 90), hair=_ramp(90, 60, 40))],
]


def pal(ci, ti):
    return PPAL[ci - 6][ti] if ci >= 6 else TEAM[ti]
POSES = {
    0: dict(bob=0, lean=0, lf=(0, 0), lb=(0, 0), hf=(2, 6), hb=(-2, 6)),
    1: dict(bob=0, lean=1, lf=(2, 0), lb=(-2, 1), hf=(-3, 5), hb=(4, 5)),
    2: dict(bob=-1, lean=1, lf=(-2, 1), lb=(2, 0), hf=(4, 5), hb=(-3, 5)),
    3: dict(bob=0, lean=-1, lf=(2, 0), lb=(-2, 0), hf=(-6, -5), hb=(5, 1), ball=True),
    4: dict(bob=1, lean=2, lf=(3, 0), lb=(-2, 0), hf=(8, 0), hb=(-4, 3)),
    5: dict(bob=0, lean=-2, lf=(1, 0), lb=(-2, 0), hf=(-5, -4), hb=(-5, 1), face="x"),
    6: dict(bob=3, lean=1, lf=(2, 0), lb=(-1, 0), hf=(6, 3), hb=(2, 5), mug=True),
    7: dict(bob=-1, lean=0, lf=(1, 0), lb=(-1, 0), hf=(4, -7), hb=(-4, -7), face="h"),
}


def hat(a, hx, hy, hr, kind, T, away=False):
    acc = T["accent"]
    top = int(hy) - 2 + (2 if away else 0)

    def dome(ramp):
        ell(a, hx, hy - 0.5, hr + 0.6, hr + 0.3, ramp, ymax=top)

    def band(col_fn, rows):
        for x in range(int(hx - hr) - 1, int(hx + hr) + 2):
            for y in rows:
                if a[y, x, 3] > 0:
                    put(a, x, y, col_fn(x, y))

    if kind == "cap":
        dome(acc)
        if away:
            put(a, hx - 1, top, acc[2])
            put(a, hx, top, acc[2])
        else:
            for i in range(4):
                put(a, hx + hr - 1 + i, top, acc[2])
            for i in range(2):
                put(a, hx + hr - 1 + i, top - 1, acc[1])
    elif kind == "pom":
        dome(acc)
        band(lambda x, y: SNOW[0] if x % 2 == 0 else SNOW[2], (top,))
        ell(a, hx - 1, hy - hr - 1.6, 2.0, 2.0, SNOW)
    elif kind == "band":
        dome(HAIR)
        band(lambda x, y: acc[1] if y == top - 1 else acc[2], (top - 1, top))
        if away:
            ell(a, hx - 4.5, hy + 0.5, 1.6, 2.4, acc)
            ell(a, hx + 4.5, hy + 0.5, 1.6, 2.4, acc)
        else:
            ell(a, hx - 3, hy + 0.5, 1.8, 2.4, acc)
    elif kind == "fur":
        dome(FUR)
        if away:
            rect(a, int(hx - hr) - 1, top - 2, 3, 6, FUR)
            rect(a, int(hx + hr) - 1, top - 2, 3, 6, FUR)
        else:
            rect(a, int(hx - hr) - 1, top, 4, 6, FUR)
            band(lambda x, y: FUR[0] if x >= int(hx) - 1 else FUR[1], (top,))
    elif kind == "helm":
        # a saucepan-grade helmet with a plume in the team colour
        dome(SNOW)
        band(lambda x, y: SNOW[2], (top,))
        ell(a, hx - 1, hy - hr - 1.8, 1.7, 2.4, acc)
        if not away:
            put(a, hx + 2, top + 1, SNOW[1])
            put(a, hx + 2, top + 2, SNOW[2])
            # a carrot for a nose guard
            put(a, hx + hr - 1, top + 2, (255, 150, 40))
            put(a, hx + hr - 1, top + 3, (230, 110, 20))
    elif kind == "hair":
        dome(T["hair"])
        if not away:
            put(a, hx - hr, top + 1, T["hair"][1])
            put(a, hx - hr, top + 2, T["hair"][2])
    elif kind == "bald":
        pass
    elif kind == "medic":
        dome(SNOW)
        band(lambda x, y: acc[1], (top,))
        ell(a, hx - 1, hy - hr - 1.4, 1.6, 1.6, acc)
        if not away:
            put(a, hx + 1, top - 2, (236, 64, 96))
            put(a, hx + 2, top - 2, (236, 64, 96))
            put(a, hx + 1, top - 1, (236, 64, 96))


def face(a, hx, hy, skin, kind):
    hx = int(hx)
    hy = int(hy)
    if kind == "x":
        put(a, hx + 1, hy, OL)
        put(a, hx + 3, hy, OL)
        put(a, hx + 2, hy + 2, (150, 40, 50))
        put(a, hx + 2, hy + 3, (150, 40, 50))
    else:
        for ex in (hx + 1, hx + 3):
            put(a, ex, hy - 1, OL)
            put(a, ex, hy, OL)
        if kind == "h":
            put(a, hx + 2, hy + 2, (150, 40, 50))
            put(a, hx + 3, hy + 2, (150, 40, 50))
        else:
            put(a, hx + 2, hy + 2, skin[2])
    put(a, hx + 4, hy + 1, (244, 128, 120))


def arm(a, sh, h, ramp, mit):
    hx = sh[0] + h[0]
    hy = sh[1] + h[1]
    line(a, sh[0], sh[1], hx, hy, ramp[1], 2)
    line(a, sh[0], sh[1] + 1, hx, hy + 1, ramp[2], 1)
    ell(a, hx + 0.5, hy + 0.5, 1.6, 1.6, mit)
    return hx, hy


def draw_kid(ci, ti, fr, away=False):
    P = CLSP[ci]
    T = pal(ci, ti)
    skin = SKINS[P["skin"]]
    if P.get("adult") and fr in (8, 9):
        # grown-ups don't become snowmen: they just lie where they fell
        up_ = draw_kid(ci, ti, 5)
        lying = np.rot90(up_, 3)
        o = new()
        ys, xs = np.nonzero(lying[:, :, 3])
        dy = 30 - ys.max()
        dx = 16 - (xs.min() + xs.max()) // 2
        comp(o, lying, dx, dy)
        return o
    if fr == 8:
        return draw_frozen(P, T, skin)
    if fr == 9:
        return draw_out(P, T)
    po = POSES[fr]
    cx = 16
    fy = 29
    bob = po["bob"]
    lean = po["lean"]
    leg = max(2, P["leg"] - max(0, bob))
    hip = fy - leg
    ttop = hip - P["th"] + 1 + min(0, bob)
    tcx = cx + lean * 0.5
    sh = (int(round(tcx)) + 1, ttop + 2)
    shb = (int(round(tcx)) - 2, ttop + 2)
    hx = cx + lean
    hy = int(round(ttop - P["hr"] + 2))

    body = new()
    dark_j = (T["jacket"][1], T["jacket"][2], T["jacket"][2])
    dark_m = (T["accent"][1], T["accent"][2], T["accent"][2])
    arm(body, shb, po["hb"], dark_j, dark_m)
    sp = P["spread"]
    for (dx, lift), xo, back in ((po["lb"], -3 - sp, True), (po["lf"], 1 + sp, False)):
        x0 = cx + xo + dx
        pr = T["pants"]
        for y in range(hip - 1, fy - lift + 1):
            boot = y >= fy - lift - 1
            for x in range(x0, x0 + 3):
                if boot:
                    c = BOOT[2] if back else BOOT[1]
                else:
                    c = pr[2] if back else (pr[0] if x == x0 else pr[1])
                put(body, x, y, c)
        put(body, x0 + 3, fy - lift, BOOT[2])
    if P["hat"] == "medic" and not away:
        tx = int(tcx - P["tw"] / 2) - 2
        rect(body, tx, ttop + 1, 3, 6, THERMOS)
        put(body, tx, ttop, (200, 204, 220))
        put(body, tx + 1, ttop, (200, 204, 220))
        put(body, tx + 2, ttop, (140, 146, 170))
    tcy = ttop + P["th"] / 2 - 0.5
    ell(body, tcx, tcy, P["tw"] / 2, P["th"] / 2 + 0.3, T["jacket"])
    by = hip - 2
    for x in range(32):
        if body[by, x, 3] > 0 and abs(x - tcx) <= P["tw"] / 2:
            put(body, x, by, T["accent"][1] if x < tcx + 2 else T["accent"][2])
    # scarf
    sx = int(round(tcx))
    if P.get("adult"):
        rect(body, sx - 2, ttop - 1, 5, 1, T["accent"])
    else:
        rect(body, sx - 3, ttop - 1, 7, 2, T["accent"])
        put(body, sx - 4, ttop, T["accent"][2])
        put(body, sx - 5, ttop + 1, T["accent"][1])
        put(body, sx - 6, ttop + 1, T["accent"][2])
    if P["hat"] == "medic" and away:
        tx = int(round(tcx)) - 1
        rect(body, tx, ttop + 2, 3, 5, THERMOS)
        for i in range(3):
            put(body, tx + i, ttop + 1, (200, 204, 220))
    body = outline(body)

    head = new()
    ell(head, hx, hy, P["hr"], P["hr"] - 0.4, skin)
    if not away:
        face(head, hx, hy, skin, po.get("face", "o"))
    hat(head, hx, hy, P["hr"], P["hat"], T, away)
    head = outline(head)

    fa = new()
    hpx, hpy = arm(fa, sh, po["hf"], T["jacket"], T["accent"])
    if P.get("sword") and fr != 6:
        # the snow sword: packed white blade, icy edge, a stick for a crossguard
        sdx, sdy = {0: (3, -9), 1: (3, -9), 2: (4, -8), 3: (-4, -9), 4: (5, -1), 5: (-5, -7), 7: (1, -10)}[fr]
        line(fa, hpx, hpy, hpx + sdx, hpy + sdy, (255, 255, 255), 3)
        line(fa, hpx + 1, hpy + 1, hpx + sdx + 1, hpy + sdy + 1, (150, 195, 250), 1)
        # a lump of snow at the tip and loose flakes coming off it
        ell(fa, hpx + sdx + 0.5, hpy + sdy + 0.5, 2.0, 2.0, SNOW)
        put(fa, hpx + sdx + (3 if sdx >= 0 else -3), hpy + sdy + 3, (255, 255, 255))
        put(fa, hpx + sdx // 2 + (3 if sdx >= 0 else -3), hpy + sdy // 2 + 4, (222, 234, 252))
        if abs(sdx) > abs(sdy):
            line(fa, hpx + 1, hpy - 2, hpx + 1, hpy + 2, TWIG, 1)
        else:
            line(fa, hpx - 2, hpy - 1, hpx + 2, hpy - 1, TWIG, 1)
    if po.get("ball") and not P.get("sword"):
        r = 2.6 if ci == 1 else 3.0 if ci == 3 else 2.0
        ell(fa, hpx + 0.5, hpy - r, r, r, SNOW)
    if po.get("mug"):
        rect(fa, hpx + 1, hpy - 3, 3, 3, ((190, 120, 70), (150, 84, 48), (104, 54, 34)))
        put(fa, hpx + 2, hpy - 5, (255, 255, 255))
        put(fa, hpx + 3, hpy - 6, (255, 255, 255))
    fa = outline(fa)

    out = body
    comp(out, head)
    comp(out, fa)
    return out


def draw_frozen(P, T, skin):
    a = new()
    big = (P["tw"] - 8) * 0.4
    ell(a, 16, 23.5, 7.5 + big, 5.6 + big * 0.4, SNOW)
    hy = 14 - int(big)
    ell(a, 16, hy + 0.5, 6.0 + big * 0.5, 5.4, SNOW)
    line(a, 9, hy + 3, 5, hy - 1, TWIG)
    line(a, 23, hy + 3, 27, hy)
    if False:
        pass
    ell(a, 17, hy + 1, 3.4, 2.7, skin)
    put(a, 16, hy, OL)
    put(a, 18, hy, OL)
    put(a, 15, hy - 1, OL)
    put(a, 19, hy - 1, OL)
    put(a, 17, hy + 2, (120, 150, 230))
    put(a, 16, hy + 2, (120, 150, 230))
    put(a, 14, 22, SNOW[2])
    put(a, 18, 24, SNOW[2])
    put(a, 13, 25, SNOW[2])
    hat(a, 16, hy, P["hr"], P["hat"], T)
    return outline(a)


def draw_out(P, T):
    a = new()
    hat(a, 15, 26, P["hr"], P["hat"], T)
    ell(a, 16, 27, 9, 3, SNOW, ymin=25)
    ell(a, 23, 27, 1.6, 1.4, T["accent"])
    return outline(a)


# twig helper used above needs a colour default
_line = line


def line(a, x0, y0, x1, y1, c=TWIG, thick=1):  # noqa: F811
    _line(a, x0, y0, x1, y1, c, thick)


def make_kids():
    sheet = new(320, 1280)
    for ci in range(10):
        for ti in range(2):
            for fr in range(10):
                comp(sheet, draw_kid(ci, ti, fr), fr * 32, (ci * 2 + ti) * 32)
                comp(sheet, draw_kid(ci, ti, fr, True), fr * 32, (ci * 2 + ti + 20) * 32)
    save(sheet, "kids.png")
    preview(sheet, "kids_preview.png", 4)
    icon = new(64, 64)
    ell(icon, 31.5, 31.5, 31, 31, ((150, 200, 255), (110, 170, 250), (80, 130, 230)))
    k = draw_kid(0, 0, 3)
    big = np.repeat(np.repeat(k, 2, axis=0), 2, axis=1)
    comp(icon, big, 0, -2)
    save(icon, "icon.png")
    big_icon = Image.fromarray(icon, "RGBA").resize((256, 256), Image.NEAREST)
    big_icon.save(os.path.join(OUT, "icon.ico"), sizes=[(256, 256), (128, 128), (64, 64), (48, 48), (32, 32), (16, 16)])


# ---------------------------------------------------------------- Mephistopheles (secret)
MRED = ((255, 112, 88), (212, 40, 40), (128, 16, 36))
MDARK = ((150, 24, 40), (110, 14, 34), (70, 8, 26))
HORN = ((255, 246, 214), (232, 204, 152), (172, 132, 92))
LOIN = ((74, 62, 86), (46, 38, 58), (26, 20, 36))
HOOF = (40, 24, 30)
FLAME_OL = (150, 20, 16)
MSWORD = {0: (6, -16), 1: (7, -15), 2: (5, -16), 3: (-15, -9), 4: (19, 2), 5: (3, -13), 6: (6, -16), 7: (0, -19)}


def horns(a, hx, hy):
    for sgn in (-1, 1):
        _line(a, hx + sgn * 5, hy - 4, hx + sgn * 7, hy - 8, HORN[1], 2)
        _line(a, hx + sgn * 7, hy - 8, hx + sgn * 6, hy - 11, HORN[0], 1)
        put(a, hx + sgn * 7 + 1, hy - 9, HORN[2])


def limb(a, x0, y0, x1, y1, ramp):
    _line(a, x0, y0, x1, y1, ramp[1], 3)
    _line(a, x0, y0 + 2, x1, y1 + 2, ramp[2], 1)
    ell(a, x1 + 1, y1 + 1, 2.3, 2.3, ramp)


def _big(a):
    o = new(64, 56)
    comp(o, outline(a), 2, 8)
    return o


SWORD_PTS = {}


GI = ((255, 255, 255), (232, 236, 246), (176, 186, 212))
GI_DARK = ((214, 220, 236), (184, 192, 216), (136, 146, 178))
BELT = (34, 28, 44)
# martial-arts poses for the fireball scene: ready stance, hands gathered at the hip, both palms thrust out
GI_POSES = [
    dict(bob=0, lean=0, lf=(3, 0), lb=(-3, 0), hf=(5, 1), hb=(4, 4)),
    dict(bob=1, lean=-1, lf=(3, 0), lb=(-3, 0), hf=(-5, 5), hb=(-2, 6)),
    dict(bob=1, lean=2, lf=(5, 0), lb=(-4, 0), hf=(9, 1), hb=(10, 2)),
]


def draw_meph(fr, away=False, sword=True, arms=True, gi=None):
    a = new(48, 48)
    cx, fy = 26, 52
    if fr == 8:
        ell(a, 24, 37, 12, 7, SNOW)
        horns(a, 24, 23)
        ell(a, 24, 25, 9, 8, SNOW)
        ell(a, 25, 25, 5, 3.5, MRED)
        for ex in (23, 26):
            put(a, ex, 24, (255, 236, 90))
            put(a, ex + 1, 24, OL)
        put(a, 25, 27, OL)
        return _big(a)
    if fr == 9:
        horns(a, 22, 42)
        ell(a, 24, 41.5, 13, 3.5, SNOW)
        return _big(a)
    po = GI_POSES[gi] if gi is not None else POSES[0 if fr == 6 else fr]
    skin_f = GI if gi is not None else MRED
    skin_b = GI_DARK if gi is not None else MDARK
    bob = po["bob"]
    lean = po["lean"]
    leg = 9 - max(0, bob)
    hip = fy - leg
    ttop = hip - 14 + 1 + min(0, bob)
    tcx = cx + lean
    hx = int(cx + lean * 1.5)
    hy = ttop - 5
    body = new(64, 56)
    _line(body, tcx - 7, hip - 3, tcx - 12, hip - 5, MDARK[1], 2)
    _line(body, tcx - 12, hip - 5, tcx - 14, hip - 10, MDARK[1], 2)
    for (dx, dy) in ((-1, -2), (0, -3), (1, -2), (2, -1), (-2, -1), (0, -1), (0, -2), (1, -1), (-1, -1)):
        put(body, tcx - 13 + dx, hip - 10 + dy, MRED[1])
    shb = (int(tcx) - 5, ttop + 3)
    sh = (int(tcx) + 3, ttop + 3)
    hb = po["hb"]
    if arms:
        limb(body, shb[0], shb[1], shb[0] + int(hb[0] * 1.5), shb[1] + int(hb[1] * 1.5), skin_b)
        if gi is not None:
            ell(body, shb[0] + int(hb[0] * 1.5) + 1, shb[1] + int(hb[1] * 1.5) + 1, 2.3, 2.3, MDARK)
    for (dx, lift), xo, back in ((po["lb"], -6, True), (po["lf"], 1, False)):
        x0 = cx + xo + int(dx * 1.5)
        for y in range(hip - 1, fy - lift + 1):
            hoof = y >= fy - lift - 2
            for x in range(x0, x0 + 5):
                if hoof:
                    c = HOOF
                elif back:
                    c = skin_b[1]
                else:
                    c = skin_f[0] if x == x0 else skin_f[2] if x == x0 + 4 else skin_f[1]
                put(body, x, y, c)
        put(body, x0 + 5, fy - lift, HOOF)
    ell(body, tcx, ttop + 6.5, 8, 7.5, skin_f)
    if gi is not None:
        # jacket open at the chest, tied with a black belt whose ends hang down
        for dy in range(7):
            for dx in range(-(3 - dy // 2), 4 - dy // 2):
                put(body, tcx + 1 + dx, ttop + 1 + dy, MRED[1] if dx < 2 - dy // 2 else MRED[2])
        for y in range(hip - 4, hip - 1):
            for x in range(64):
                if body[y, x, 3] > 0 and abs(x - tcx) <= 8:
                    put(body, x, y, BELT)
        for y in range(hip - 1, hip + 4):
            put(body, tcx + 2, y, BELT)
            put(body, tcx + 4, y - 1, BELT)
    else:
        for y in range(hip - 3, hip + 1):
            for x in range(64):
                if body[y, x, 3] > 0 and abs(x - tcx) <= 8:
                    put(body, x, y, LOIN[1] if x < tcx + 3 else LOIN[2])
    if away:
        for y in range(ttop + 3, hip - 4):
            put(body, tcx, y, MRED[2])
    elif gi is None:
        put(body, tcx + 1, ttop + 6, MRED[2])
        put(body, tcx + 2, ttop + 7, MRED[2])
        put(body, tcx + 3, ttop + 7, MRED[2])
    body = outline(body)
    head = new(64, 56)
    horns(head, hx, hy)
    ell(head, hx, hy, 7, 6.5, MRED)
    if not away:
        if po.get("face") == "x":
            for ex in (hx + 1, hx + 4):
                put(head, ex, hy - 1, OL)
                put(head, ex + 1, hy - 1, OL)
            for (dx, dy) in ((2, 3), (3, 3), (2, 4), (3, 4)):
                put(head, hx + dx, hy + dy, OL)
        else:
            for ex in (hx + 1, hx + 4):
                put(head, ex, hy - 1, (255, 236, 90))
                put(head, ex + 1, hy - 1, OL)
                put(head, ex, hy, (255, 180, 40))
            for (dx, dy) in ((0, -3), (1, -2), (2, -2), (4, -2), (5, -2), (6, -3)):
                put(head, hx + dx, hy + dy, OL)
            for i in range(6):
                put(head, hx + i, hy + 3, (255, 255, 255) if i % 2 == 0 else OL)
        for (dx, dy) in ((2, 6), (3, 6), (2, 7)):
            put(head, hx + dx, hy + dy, OL)
    head = outline(head)
    fa = new(64, 56)
    hf = po["hf"]
    hpx = sh[0] + int(hf[0] * 1.5)
    hpy = sh[1] + int(hf[1] * 1.5)
    limb(fa, sh[0], sh[1], hpx, hpy, skin_f)
    if gi is not None:
        ell(fa, hpx + 1, hpy + 1, 2.3, 2.3, MRED)
        GI_HANDS[gi] = (hpx + 1, hpy + 1)
    fa = outline(fa)
    sw = new(64, 56)
    sx, sy = MSWORD[fr]
    ln = math.hypot(sx, sy)
    nx, ny = sy / ln, -sx / ln
    if ny > 0 or (ny == 0 and nx > 0):
        nx, ny = -nx, -ny
    _line(sw, hpx, hpy, hpx + sx, hpy + sy, (255, 150, 40), 3)
    if gi is None:
        SWORD_PTS[fr] = (hpx, hpy, hpx + sx, hpy + sy)
    _line(sw, hpx + 1, hpy + 1, hpx + sx + 1, hpy + sy + 1, (255, 240, 130), 1)
    for i, t in enumerate((0.3, 0.48, 0.66, 0.84, 1.0)):
        px = hpx + sx * t + 1
        py = hpy + sy * t + 1
        put(sw, px + nx * 2, py + ny * 2, (255, 96, 30))
        put(sw, px + nx * 3, py + ny * 3, (255, 96, 30))
        if i % 2 == 0:
            put(sw, px + nx * 4, py + ny * 4 - 1, (255, 206, 70))
        put(sw, px - nx * 2, py - ny * 2, (255, 96, 30))
    _line(sw, hpx + 1 + nx * 3, hpy + 1 + ny * 3, hpx + 1 - nx * 3, hpy + 1 - ny * 3, (64, 54, 76), 2)
    sw = outline(sw, FLAME_OL)
    out = body
    comp(out, head)
    if arms:
        comp(out, fa)
    if sword:
        comp(out, sw)
    return out


GI_HANDS = {}


def draw_terror(ci, ti, awe=False):
    """Big close-up of a kid who has just seen what is coming."""
    P = CLSP[ci]
    T = pal(ci, ti)
    skin = SKINS[P["skin"]]
    acc = T["accent"]
    a = new(48, 48)
    hx, hy, R = 24, 27, 16
    kind = P["hat"]
    top = hy - 8
    if kind == "fur":
        rect(a, hx - R - 2, top - 2, 7, 19, FUR)
        rect(a, hx + R - 4, top - 2, 7, 19, FUR)
    ell(a, hx, hy, R, R - 1, skin)
    ramp = T["hair"] if kind == "hair" else skin if kind == "bald" else acc if kind in ("cap", "pom") else HAIR if kind == "band" else FUR if kind == "fur" else SNOW
    ell(a, hx, hy - 1, R + 1.5, R + 0.5, ramp, ymax=top)
    if kind == "cap":
        rect(a, hx + 6, top - 1, 17, 3, (acc[1], acc[2], acc[2]))
    elif kind == "pom":
        for x in range(48):
            for y in (top - 2, top - 1, top):
                if a[y, x, 3] > 0:
                    put(a, x, y, SNOW[0] if (x // 2) % 2 == 0 else SNOW[2])
        ell(a, hx - 2, hy - R - 3, 4.5, 4.5, SNOW)
    elif kind == "band":
        for x in range(48):
            for y in range(top - 4, top):
                if a[y, x, 3] > 0:
                    put(a, x, y, acc[1] if y < top - 1 else acc[2])
        ell(a, hx - R + 1, hy + 2, 4, 6, acc)
    elif kind == "helm":
        for x in range(48):
            for y in (top - 1, top):
                if a[y, x, 3] > 0:
                    put(a, x, y, SNOW[2])
        ell(a, hx - 2, hy - R - 2, 3.5, 5.5, acc)
    elif kind == "medic":
        for x in range(48):
            for y in (top - 2, top - 1, top):
                if a[y, x, 3] > 0:
                    put(a, x, y, acc[1])
        ell(a, hx - 2, hy - R - 3, 4, 4, acc)
        for (dx, dy) in ((0, 0), (2, 0), (0, 1), (1, 1), (2, 1), (1, 2)):
            put(a, hx + 5 + dx, top - 8 + dy, (236, 64, 96))
    white = ((255, 255, 255), (255, 255, 255), (206, 218, 240))
    if awe:
        # huge blank eyes (the game draws the pupils so they can look around) and a tiny mouth
        for ex in (hx - 7, hx + 7):
            ell(a, ex + 0.5, hy, 6.2, 6.8, ((40, 30, 50), (40, 30, 50), (40, 30, 50)))
            ell(a, ex + 0.5, hy, 5.3, 5.9, white)
        _line(a, hx - 13, hy - 10, hx - 5, hy - 11, OL, 1)
        _line(a, hx + 5, hy - 11, hx + 13, hy - 10, OL, 1)
        ell(a, hx + 0.5, hy + 11, 2.2, 1.8, ((100, 22, 34), (100, 22, 34), (64, 10, 22)))
    else:
        for ex in (hx - 6, hx + 7):
            ell(a, ex, hy, 4.6, 5.2, white)
            put(a, ex, hy, OL)
            put(a, ex + 1, hy, OL)
            put(a, ex, hy + 1, OL)
            put(a, ex + 1, hy + 1, OL)
        _line(a, hx - 11, hy - 7, hx - 4, hy - 9, OL, 2)
        _line(a, hx + 4, hy - 9, hx + 11, hy - 7, OL, 2)
        ell(a, hx + 0.5, hy + 10, 4.6, 4.6, ((100, 22, 34), (100, 22, 34), (64, 10, 22)))
        for x in range(hx - 2, hx + 4):
            put(a, x, hy + 6, (255, 255, 255))
        ell(a, hx + 0.5, hy + 12.5, 2.6, 1.6, ((250, 130, 140), (236, 100, 116), (236, 100, 116)))
    for (dx, dy) in ((15, -9), (-16, -3), (17, 2)):
        put(a, hx + dx, hy + dy, (150, 220, 255))
        put(a, hx + dx, hy + dy + 1, (150, 220, 255))
        put(a, hx + dx + 1, hy + dy + 1, (90, 170, 240))
        put(a, hx + dx, hy + dy + 2, (90, 170, 240))
    rect(a, hx - 12, hy + R - 2, 25, 4, T["jacket"] if P.get("adult") else acc)
    return outline(a)


def make_extras():
    sheet = new(480, 96)
    for ci in range(10):
        for ti in range(2):
            comp(sheet, draw_terror(ci, ti), ci * 48, ti * 48)
    save(sheet, "terror.png")
    preview(sheet, "terror_preview.png", 3)
    sheet = new(480, 96)
    for ci in range(10):
        for ti in range(2):
            comp(sheet, draw_terror(ci, ti, True), ci * 48, ti * 48)
    save(sheet, "awe.png")
    preview(sheet, "awe_preview.png", 3)
    h = new(20, 40)
    rect(h, 7, 14, 6, 26, MRED)
    ell(h, 10, 11.5, 5.4, 4.2, MRED)
    for fx_, lean in ((5, -1), (10, 0), (15, 1)):
        _line(h, fx_ - 1, 9, fx_ + lean - 1, 4, MRED[1], 2)
        put(h, fx_ + lean - 1, 3, HORN[0])
        put(h, fx_ + lean, 3, HORN[1])
        put(h, fx_ + lean - 1, 2, HORN[0])
        put(h, fx_ + lean, 1, HORN[0])
    _line(h, 4, 13, 2, 10, MRED[2], 2)
    put(h, 1, 9, HORN[0])
    for y in range(18, 40, 6):
        put(h, 8, y, MRED[2])
        put(h, 9, y + 1, MRED[2])
    save(outline(h), "hand.png")
    preview(outline(h), "hand_preview.png", 6)


DOG_PAL = {"B": (214, 156, 86), "S": (176, 118, 60), "D": (112, 70, 40), "W": (248, 236, 214),
           "N": OL, "E": OL, "C": (224, 52, 62), "P": (244, 130, 140)}
DOG_BODY = [
    "................",
    "................",
    "..........DD....",
    ".........DDBB...",
    ".D.......DBEBWW.",
    ".B.......DBBWWN.",
    ".B.......DBBWW..",
    "..B.......CCC...",
    "..BBBBBBBBBBW...",
    "..BBBBBBBBBBW...",
    "..SSSSSSSSSWW...",
]
DOG_FLAT = [
    "..........DD....",
    ".DBBBBBBBBDBBWW.",
    ".SSSSSSSSSDBEWN.",
]
DOG_LEGS = {
    0: [(2, 11, "S"), (2, 12, "S"), (2, 13, "S"), (2, 14, "W"), (4, 11, "B"), (4, 12, "B"), (4, 13, "B"), (4, 14, "W"), (3, 11, "S"),
        (10, 11, "S"), (10, 12, "S"), (10, 13, "S"), (10, 14, "W"), (12, 11, "B"), (12, 12, "B"), (12, 13, "B"), (12, 14, "W"), (11, 11, "S")],
    1: [(2, 11, "S"), (1, 12, "S"), (0, 13, "W"), (3, 11, "B"), (3, 12, "B"), (2, 13, "W"),
        (11, 11, "S"), (12, 12, "S"), (13, 13, "W"), (12, 11, "B"), (13, 12, "B"), (14, 13, "W")],
    2: [(3, 11, "S"), (4, 12, "S"), (5, 13, "W"), (4, 11, "B"), (5, 12, "B"), (6, 13, "W"),
        (10, 11, "S"), (9, 12, "S"), (8, 13, "W"), (11, 11, "B"), (10, 12, "B"), (10, 13, "W")],
}


def draw_dog(fr):
    """Side-on dog facing right: floppy ear, long cream muzzle, black nose, red collar, tail up."""
    a = new(16, 16)
    if fr == 6:
        for j, row in enumerate(DOG_FLAT):
            for x, ch in enumerate(row):
                if ch != ".":
                    put(a, x, 12 + j, DOG_PAL[ch])
        put(a, 12, 14, OL)
        return outline(a)
    pose = fr if fr in (1, 2) else 0
    for y, row in enumerate(DOG_BODY):
        for x, ch in enumerate(row):
            if ch != ".":
                put(a, x, y, DOG_PAL[ch])
    if pose == 2:
        # tail swings down a notch on the gathered stride
        a[4, 1] = 0
        put(a, 0, 6, DOG_PAL["D"])
    if pose == 1:
        put(a, 13, 7, DOG_PAL["P"])  # tongue out mid-leap
    for (x, y, ch) in DOG_LEGS[pose]:
        put(a, x, y, DOG_PAL[ch])
    if fr == 3:
        ell(a, 6.5, 10.5, 6.5, 4.6, SNOW)
        put(a, 1, 4, DOG_PAL["D"])
        put(a, 1, 5, DOG_PAL["B"])
    if fr in (4, 5):
        off = -1 if fr == 4 else 1
        a = np.roll(a, off, axis=1)
        for (x, y) in ((3, 6), (13, 1), (6, 4), (8, 13), (1, 10), (14, 9), (7, 2)):
            put(a, x + off * 2, y, SNOW[0])
    return outline(a)


def draw_pet(kind, fr):
    """A small cat (0) or dog (1), facing right. 0 sit, 1-2 run, 3 snowed under, 4-5 shaking, 6 flat."""
    if kind == 1:
        return draw_dog(fr)
    a = new(16, 16)
    cat = kind == 0
    body = ((246, 172, 84), (216, 132, 52), (160, 92, 38)) if cat else ((206, 166, 126), (164, 120, 84), (112, 78, 54))
    dark = (122, 66, 30) if cat else (84, 54, 36)
    if fr == 6:
        ell(a, 7.5, 13, 5.5, 1.8, body)
        ell(a, 12.5, 12.5, 2.2, 1.8, body)
        put(a, 12, 12, OL)
        put(a, 13, 13, OL)
        put(a, 13, 12, OL)
        put(a, 12, 13, OL)
        return outline(a)
    hop = -1 if fr == 1 else 0
    by = 11 + hop
    if cat:
        _line(a, 4, by, 2, by - 5, body[1], 1)
        put(a, 2, by - 6, body[0])
    else:
        _line(a, 3, by - 1, 1, by - 4 + (1 if fr == 2 else 0), body[1], 1)
    ell(a, 8, by, 4.5 if cat else 5.0, 2.8 if cat else 3.1, body)
    legs = {0: (5, 7, 10, 12), 1: (4, 7, 10, 13), 2: (6, 7, 9, 11)}.get(fr, (5, 7, 10, 12))
    for x in legs:
        for y in range(by + 2, 15 + hop):
            put(a, x, y, body[2])
    hx, hy = 12, by - 4
    ell(a, hx, hy, 2.8 if cat else 3.0, 2.6 if cat else 2.8, body)
    if cat:
        for ex in (hx - 2, hx + 2):
            put(a, ex, hy - 3, body[1])
            put(a, ex, hy - 4, body[1])
        for sx in (6, 8, 10):
            put(a, sx, by - 2, dark)
        put(a, hx + 1, hy + 1, (250, 150, 160))
    else:
        for y in (hy - 1, hy, hy + 1):
            put(a, hx - 3, y, dark)
        put(a, hx + 3, hy + 1, (238, 222, 202))
        put(a, hx + 4, hy + 1, OL)
        put(a, 7, by - 1, dark)
        put(a, 8, by - 1, dark)
    put(a, hx, hy, OL)
    put(a, hx + 2, hy, OL)
    if fr == 3:
        ell(a, 8.5, by - 1, 6.5, 5.0, SNOW)
        put(a, hx, hy + 1, OL)
        put(a, hx + 2, hy + 1, OL)
        if cat:
            for ex in (hx - 2, hx + 2):
                put(a, ex, hy - 4, body[1])
        else:
            put(a, hx + 4, hy + 2, OL)
    if fr in (4, 5):
        off = -1 if fr == 4 else 1
        a = np.roll(a, off, axis=1)
        for (x, y) in ((3, 6), (13, 3), (6, 4), (10, 13), (2, 11), (14, 10), (8, 2)):
            put(a, x + off * 2, y, SNOW[0])
    return outline(a)


def make_pets():
    sheet = new(112, 32)
    for kind in range(2):
        for fr in range(7):
            comp(sheet, draw_pet(kind, fr), fr * 16, kind * 16)
    save(sheet, "pets.png")
    preview(sheet, "pets_preview.png", 6)


def make_meph():
    sheet = new(640, 280)
    for g in range(3):
        comp(sheet, draw_meph(0, False, False, True, g), g * 64, 224)  # in his karate gi
    print("GI_HANDS", GI_HANDS)
    for fr in range(10):
        comp(sheet, draw_meph(fr), fr * 64, 0)
        comp(sheet, draw_meph(fr, True), fr * 64, 56)
        comp(sheet, draw_meph(fr, False, False), fr * 64, 112)  # unarmed, for his court
        comp(sheet, draw_meph(fr, False, False, False), fr * 64, 168)  # no arms at all: the game draws them raised
    save(sheet, "meph.png")
    print("SWORD", [list(SWORD_PTS.get(i, (0, 0, 0, 0))) for i in range(8)])
    preview(sheet, "meph_preview.png", 3)


# ---------------------------------------------------------------- props
def snow_block(w, depth, height, seed):
    rnd = random.Random(seed)
    a = new(w + 2, depth + height + 2)
    joint = (150, 176, 224)
    for x in range(1, w + 1):
        bump = 1 if rnd.random() < 0.25 and 2 < x < w - 1 else 0
        for y in range(1 + (1 - bump if x in (1, w) else 0) - bump * 0, depth + 1):
            put(a, x, y, SNOW[0] if (x + y * 3) % 11 else SNOW[1])
        for y in range(depth + 1, depth + height + 1):
            c = SNOW[1] if y < depth + height - 2 else SNOW[2]
            if y == depth + 1:
                c = SNOW[2]
            put(a, x, y, c)
    rows = max(1, height // 6)
    rh = height / rows
    for r in range(rows):
        y0 = int(depth + 1 + r * rh)
        if r > 0:
            for x in range(1, w + 1):
                put(a, x, y0, joint)
        off = 0 if r % 2 == 0 else 4
        for x in range(1 + off + 4, w, 9):
            for y in range(y0 + 1, int(depth + 1 + (r + 1) * rh)):
                put(a, x, y, joint)
    return outline(a)


def make_tree():
    a = new(30, 46)
    rect(a, 13, 37, 4, 8, ((140, 92, 60), (104, 62, 40), (70, 40, 30)))
    green = ((70, 160, 100), (34, 116, 76), (18, 74, 60))
    for (top, halfw, h) in ((26, 12, 13), (15, 9, 13), (4, 6, 13)):
        for r in range(h):
            half = (r + 1) * halfw / h
            for x in range(int(15 - half), int(15 + half) + 1):
                rel = (x - 15) / max(1.0, half)
                c = green[0] if rel < -0.35 else green[2] if rel > 0.4 else green[1]
                if r < 3 or x < 15 - half + 2.5 + (r % 3) or (r == h - 1 and x % 3 == 0):
                    c = SNOW[0] if rel < 0.3 else SNOW[1]
                if r == h - 1 and x % 3 != 0:
                    c = green[2]
                put(a, x, top + r, c)
    return outline(a)


def make_snowman():
    a = new(18, 28)
    ell(a, 9, 21, 6.5, 5.5, SNOW)
    ell(a, 9, 13.5, 4.6, 4.0, SNOW)
    ell(a, 9, 8, 3.4, 3.1, SNOW)
    for x in range(5, 14):
        put(a, x, 11, (60, 170, 90) if x % 2 else (30, 110, 70))
    put(a, 5, 12, (30, 110, 70))
    put(a, 5, 13, (60, 170, 90))
    rect(a, 6, 1, 7, 4, ((70, 70, 90), (44, 44, 64), (30, 30, 48)))
    for x in range(4, 15):
        put(a, x, 5, (44, 44, 64))
    put(a, 8, 7, OL)
    put(a, 11, 7, OL)
    put(a, 10, 9, (250, 140, 40))
    put(a, 11, 9, (250, 140, 40))
    put(a, 12, 9, (220, 100, 30))
    put(a, 9, 14, OL)
    put(a, 9, 17, OL)
    line(a, 4, 14, 1, 11, TWIG)
    line(a, 14, 14, 17, 12, TWIG)
    return outline(a)


def make_bush():
    a = new(20, 14)
    ell(a, 10, 8, 8.5, 4.8, ((156, 156, 178), (112, 112, 140), (76, 76, 108)))
    ell(a, 9.5, 5.5, 7.2, 3.4, SNOW)
    return outline(a)


def make_props():
    props = {
        "tree": make_tree(),
        "snowman": make_snowman(),
        "bush": make_bush(),
    }
    for k, v in props.items():
        save(v, k + ".png")
    if PREV:
        sheet = new(140, 50)
        x = 2
        for v in props.values():
            comp(sheet, v, x, 2)
            x += v.shape[1] + 4
        preview(sheet, "props_preview.png", 6, (232, 240, 252))
    return props


def make_fx():
    a = new(192, 16)

    def cell(i, img):
        comp(a, img, i * 16, 0)

    for i, r in enumerate((1.6, 2.6, 3.6)):
        c = new(16, 16)
        ell(c, 7.5, 7.5, r, r, SLUSH if i == 2 else SNOW)
        cell(i, outline(c))
    c = new(16, 16)
    for y in range(16):
        for x in range(16):
            dx = (x - 7.5) / 6.5
            dy = (y - 8) / 2.6
            if dx * dx + dy * dy <= 1:
                put(c, x, y, (40, 60, 120), 90)
    cell(3, c)
    c = new(16, 16)
    for y in range(16):
        for x in range(16):
            dx = (x - 7.5) / 3.2
            dy = (y - 8) / 1.5
            if dx * dx + dy * dy <= 1:
                put(c, x, y, (40, 60, 120), 90)
    cell(4, c)
    # reticle
    c = new(16, 16)
    for i in range(40):
        ang = i / 40 * math.tau
        if i % 5 < 3:
            put(c, round(7.5 + math.cos(ang) * 6.4), round(8 + math.sin(ang) * 4.2), (255, 226, 90))
    put(c, 7, 8, (255, 80, 70))
    put(c, 8, 8, (255, 80, 70))
    cell(5, outline(c))
    # arrow
    c = new(16, 16)
    for r in range(4):
        for x in range(8 - (4 - r), 8 + (4 - r)):
            put(c, x, 7 + r, (255, 226, 90) if x < 8 else (250, 180, 40))
    rect(c, 7, 4, 2, 3, ((255, 226, 90), (255, 226, 90), (250, 180, 40)))
    cell(6, outline(c))
    # cursor
    c = new(16, 16)
    for i in range(1, 5):
        for (dx, dy) in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            put(c, 8 + dx * (i + 1), 8 + dy * (i + 1), (255, 255, 255))
    put(c, 8, 8, (255, 80, 70))
    cell(7, outline(c))
    # mug
    c = new(16, 16)
    rect(c, 5, 7, 5, 5, ((210, 140, 84), (170, 96, 54), (116, 60, 38)))
    put(c, 10, 8, (170, 96, 54))
    put(c, 11, 9, (170, 96, 54))
    put(c, 10, 10, (170, 96, 54))
    for x in range(5, 10):
        put(c, x, 7, (96, 52, 36))
    put(c, 6, 5, (255, 255, 255))
    put(c, 8, 4, (255, 255, 255))
    cell(8, outline(c))
    # splat burst
    c = new(16, 16)
    for i in range(8):
        ang = i / 8 * math.tau
        _line(c, 8, 8, round(8 + math.cos(ang) * (6 if i % 2 else 4)), round(8 + math.sin(ang) * (6 if i % 2 else 4)), SNOW[0], 1)
    ell(c, 8, 8, 2.5, 2.5, SNOW)
    cell(9, outline(c, (120, 150, 220)))
    # skull (portrait of anyone the secret guest cuts down)
    c = new(16, 16)
    bone = ((255, 255, 255), (234, 234, 222), (178, 178, 172))
    ell(c, 7.5, 6.5, 5.6, 5.0, bone)
    rect(c, 5, 10, 6, 4, bone)
    for (x0, y0) in ((4, 5), (9, 5)):
        for dx in range(3):
            for dy in range(3):
                put(c, x0 + dx, y0 + dy, OL)
    put(c, 7, 9, OL)
    put(c, 8, 9, OL)
    for x in (6, 8, 10):
        put(c, x, 12, OL)
        put(c, x, 13, OL)
    cell(10, outline(c))
    save(a, "fx.png")
    preview(a, "fx_preview.png", 6)


# ---------------------------------------------------------------- font
GLYPHS = {
    "A": "01110 10001 10001 11111 10001 10001 10001", "B": "11110 10001 10001 11110 10001 10001 11110",
    "C": "01110 10001 10000 10000 10000 10001 01110", "D": "11110 10001 10001 10001 10001 10001 11110",
    "E": "11111 10000 10000 11110 10000 10000 11111", "F": "11111 10000 10000 11110 10000 10000 10000",
    "G": "01110 10001 10000 10111 10001 10001 01111", "H": "10001 10001 10001 11111 10001 10001 10001",
    "I": "01110 00100 00100 00100 00100 00100 01110", "J": "00111 00010 00010 00010 00010 10010 01100",
    "K": "10001 10010 10100 11000 10100 10010 10001", "L": "10000 10000 10000 10000 10000 10000 11111",
    "M": "10001 11011 10101 10101 10001 10001 10001", "N": "10001 11001 10101 10011 10001 10001 10001",
    "O": "01110 10001 10001 10001 10001 10001 01110", "P": "11110 10001 10001 11110 10000 10000 10000",
    "Q": "01110 10001 10001 10001 10101 10010 01101", "R": "11110 10001 10001 11110 10100 10010 10001",
    "S": "01111 10000 10000 01110 00001 00001 11110", "T": "11111 00100 00100 00100 00100 00100 00100",
    "U": "10001 10001 10001 10001 10001 10001 01110", "V": "10001 10001 10001 10001 10001 01010 00100",
    "W": "10001 10001 10001 10101 10101 11011 10001", "X": "10001 10001 01010 00100 01010 10001 10001",
    "Y": "10001 10001 01010 00100 00100 00100 00100", "Z": "11111 00001 00010 00100 01000 10000 11111",
    "0": "01110 10001 10011 10101 11001 10001 01110", "1": "00100 01100 00100 00100 00100 00100 01110",
    "2": "01110 10001 00001 00110 01000 10000 11111", "3": "11110 00001 00001 01110 00001 00001 11110",
    "4": "00010 00110 01010 10010 11111 00010 00010", "5": "11111 10000 11110 00001 00001 10001 01110",
    "6": "00110 01000 10000 11110 10001 10001 01110", "7": "11111 00001 00010 00100 01000 01000 01000",
    "8": "01110 10001 10001 01110 10001 10001 01110", "9": "01110 10001 10001 01111 00001 00010 01100",
    " ": "00000 00000 00000 00000 00000 00000 00000", ".": "00000 00000 00000 00000 00000 01100 01100",
    ",": "00000 00000 00000 00000 01100 00100 01000", "!": "00100 00100 00100 00100 00100 00000 00100",
    "?": "01110 10001 00001 00010 00100 00000 00100", "-": "00000 00000 00000 11111 00000 00000 00000",
    "+": "00000 00100 00100 11111 00100 00100 00000", ":": "00000 01100 01100 00000 01100 01100 00000",
    "'": "00100 00100 01000 00000 00000 00000 00000", "/": "00001 00001 00010 00100 01000 10000 10000",
    "(": "00010 00100 01000 01000 01000 00100 00010", ")": "01000 00100 00010 00010 00010 00100 01000",
    "%": "11001 11001 00010 00100 01000 10011 10011", "*": "01010 11111 11111 11111 01110 00100 00000",
    ">": "01000 00100 00010 00001 00010 00100 01000", "<": "00010 00100 01000 10000 01000 00100 00010",
}
CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 .,!?-+:'/()%*><"


def make_font():
    a = new(len(CHARS) * 6, 8)
    for i, ch in enumerate(CHARS):
        rows = GLYPHS[ch].split()
        for y, row in enumerate(rows):
            for x, b in enumerate(row):
                if b == "1":
                    put(a, i * 6 + x, y, (255, 255, 255))
    save(a, "font.png")
    preview(a, "font_preview.png", 4, (30, 30, 60))


# ---------------------------------------------------------------- grounds
BAYER = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16.0 + 1 / 32.0
GW, GH = 320, 192


def vnoise(w, h, s, rng):
    g = rng.random((h // s + 3, w // s + 3))
    ys = np.arange(h) / s
    xs = np.arange(w) / s
    y0 = ys.astype(int)
    x0 = xs.astype(int)
    fy = ys - y0
    fx = xs - x0
    fy = (fy * fy * (3 - 2 * fy))[:, None]
    fx = (fx * fx * (3 - 2 * fx))[None, :]
    a = g[y0][:, x0]
    b = g[y0][:, x0 + 1]
    c = g[y0 + 1][:, x0]
    d = g[y0 + 1][:, x0 + 1]
    return (a * (1 - fx) + b * fx) * (1 - fy) + (c * (1 - fx) + d * fx) * fy


def dither(t, tones):
    """t: float tone map; returns RGB image using ordered dithering between adjacent tones."""
    h, w = t.shape
    t = np.clip(t, 0, len(tones) - 1.001)
    idx = np.floor(t).astype(int)
    frac = t - idx
    f = np.clip((frac - 0.5) * 2.4 + 0.5, 0, 1)
    by = np.tile(BAYER, (h // 4 + 1, w // 4 + 1))[:h, :w]
    idx = idx + (f > by)
    idx = np.clip(idx, 0, len(tones) - 1)
    return np.array(tones, np.uint8)[idx]


# ground-plane projection shared with main.gd: screen = ORG + wx * E1 + wy * E2
E1 = (0.96, -0.28)
E2 = (0.30, 0.66)
ORG = (0.0, 62.0)
DET = E1[0] * E2[1] - E2[0] * E1[1]


def proj(wx, wy):
    return ORG[0] + wx * E1[0] + wy * E2[0], ORG[1] + wx * E1[1] + wy * E2[1]


def wsample(arr, wx, wy):
    ix = np.clip((wx + 70).astype(int), 0, arr.shape[1] - 1)
    iy = np.clip((wy + 95).astype(int), 0, arr.shape[0] - 1)
    return arr[iy, ix]


def make_ground(kind, seed, props):
    rng = np.random.default_rng(seed)
    rnd = random.Random(seed)
    yy, xx = np.mgrid[0:GH, 0:GW]
    dx = xx - ORG[0]
    dy = yy - ORG[1]
    wx = (E2[1] * dx - E2[0] * dy) / DET
    wy = (-E1[1] * dx + E1[0] * dy) / DET
    NW, NH = 420, 420
    n = 0.6 * vnoise(NW, NH, 48, rng) + 0.3 * vnoise(NW, NH, 20, rng) + 0.1 * vnoise(NW, NH, 7, rng)
    t = (wsample(n, wx, wy) - 0.38) * 6.0
    tones = [(250, 253, 255), (232, 241, 253), (208, 224, 247), (180, 201, 238)]
    if kind == "park":
        py = 119 + 22 * np.sin(wx / 50.0)
        band = np.clip(1.3 - np.abs(wy - py) / 9.0, 0, 1.3)
        t = np.maximum(t, 0) + band * 1.5
    t = np.where(wy < 0, np.maximum(t, 0) + 1.6, t)
    t = np.where((wy >= 0) & (wy < 5), np.maximum(t, 0) + 1.0, t)
    img = dither(t, tones)
    if kind == "pond":
        ang = np.arctan2(wy - 119, wx - 130)
        rad = np.sqrt(((wx - 130) / 50.0) ** 2 + ((wy - 119) / 36.0) ** 2) + 0.05 * np.sin(ang * 5) + 0.03 * np.sin(ang * 9 + 1)
        ice_t = ((wx + wy * 2) / 16.0 + wsample(vnoise(NW, NH, 12, rng), wx, wy) * 2.0) % 3.0
        ice_t = np.abs(ice_t - 1.5) * 1.3
        ice = dither(ice_t, [(222, 243, 253), (184, 224, 247), (150, 204, 238)])
        m = rad < 1.0
        img[m] = ice[m]
        img[(rad >= 1.0) & (rad < 1.07)] = (140, 168, 220)
        img[(rad >= 0.92) & (rad < 1.0) & ((xx + yy) % 2 == 0)] = (120, 176, 224)
        for _ in range(9):
            x = rnd.randint(125, 195)
            y = rnd.randint(88, 122)
            for i in range(rnd.randint(4, 9)):
                if rad[y - i // 3, x + i] < 0.85:
                    img[y - i // 3, x + i] = (255, 255, 255)
    if kind == "road":
        d = np.abs(wx - 130 - 4 * np.sin(wy / 40.0))
        rt = wsample(vnoise(NW, NH, 10, rng), wx, wy) * 2.4
        road = dither(rt, [(206, 214, 232), (182, 192, 216), (154, 166, 198)])
        m = d < 28
        img[m] = road[m]
        img[(d >= 28) & (d < 30)] = (255, 255, 255)
        img[(d >= 30) & (d < 31.2)] = (150, 172, 220)
        off_c = wx - 130 - 4 * np.sin(wy / 40.0)
        for off in (-16, -10, 10, 16):
            tm = (np.abs(off_c - off) < 1.3) & ((wy + off) % 9 < 7)
            img[tm] = (118, 130, 166)
        ym = (np.abs(off_c) < 1.1) & (wy % 16 < 6)
        img[ym] = (232, 206, 110)
    a = np.dstack([img, np.full((GH, GW), 255, np.uint8)]).astype(np.uint8)

    def free(x, y):
        return 2 < x < GW - 3 and 2 < y < GH - 3 and wy[y, x] > 6 and tuple(a[y, x, :3]) in tones

    for _ in range(170):
        x = rnd.randint(2, GW - 3)
        y = rnd.randint(2, GH - 3)
        if free(x, y) and tuple(a[y, x, :3]) != tones[0]:
            put(a, x, y, (255, 255, 255))
    for _ in range(10):
        x = rnd.randint(8, GW - 9)
        y = rnd.randint(8, GH - 6)
        if free(x, y):
            put(a, x, y, (70, 120, 84))
            put(a, x + 1, y - 1, (100, 156, 100))
            put(a, x + 2, y, (70, 120, 84))
            put(a, x + 1, y + 1, (180, 201, 238))
    for _ in range(4):
        x = rnd.uniform(20, 300)
        y = rnd.uniform(40, 180)
        ang = rnd.uniform(0, math.tau)
        for i in range(rnd.randint(8, 16)):
            ang += rnd.uniform(-0.25, 0.25)
            x += math.cos(ang) * 5
            y += math.sin(ang) * 3.5
            side = 1 if i % 2 else -1
            px = int(x - math.sin(ang) * side * 1.5)
            py_ = int(y + math.cos(ang) * side * 1.5)
            if free(px, py_):
                put(a, px, py_, (176, 198, 236))
                put(a, px + 1, py_, (196, 214, 244))
    # scenery beyond the far (north) boundary, drawn back to front
    tree = props["tree"]
    spots = []
    rows = (-70, -48, -27, -8) if kind in ("park", "pond") else (-66, -40, -16)
    for r in rows:
        x = -40.0 + rnd.uniform(0, 14)
        while x < 330:
            spots.append(proj(x + rnd.uniform(-4, 4), r + rnd.uniform(-4, 4)))
            x += rnd.uniform(22, 30) if kind in ("park", "pond") else rnd.uniform(34, 56)
    spots.sort(key=lambda q: q[1])
    for (sx, sy) in spots:
        comp(a, tree, int(sx) - 15, int(sy) - 44)
    if kind in ("yard", "road"):
        plank = ((226, 176, 120), (190, 136, 88), (140, 96, 66))
        slope = E1[1] / E1[0]
        for x in range(GW):
            i = x % 7
            yl = int(round(ORG[1] + slope * (x - i + 3)))
            if yl < -1:
                break
            if kind == "road" and abs(x / E1[0] - 130) < 31:
                continue
            if i == 6:
                for y in range(yl - 12, yl + 1):
                    put(a, x, y, OL)
                continue
            top = yl - 15 if i in (2, 3) else yl - 14
            for y in range(top, yl):
                put(a, x, y, plank[0] if i == 0 else plank[2] if i == 5 else plank[1])
            put(a, x, top - 1, OL)
            for y in range(top, top + 2):
                put(a, x, y, (255, 255, 255))
            put(a, x, top + 2, (168, 192, 234) if i % 2 else plank[1])
            for y in (yl - 8, yl - 7):
                put(a, x, y, plank[2])
            put(a, x, yl, OL)
    return a


def make_grounds(props):
    kinds = [("yard", 11), ("park", 23), ("pond", 5), ("road", 42)]
    for i, (k, s) in enumerate(kinds):
        g = make_ground(k, s, props)
        save(g, "bg%d.png" % i)
        preview(g, "bg%d_preview.png" % i, 3)


# ---------------------------------------------------------------- audio
SR = 22050


def wav(name, s, vol=0.8):
    s = np.clip(np.asarray(s, np.float64), -1, 1) * vol
    with wave.open(os.path.join(OUT, name), "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(SR)
        f.writeframes((s * 32767).astype("<i2").tobytes())


def tt(d):
    return np.arange(int(SR * d)) / SR


def sq(freq, d, duty=0.5):
    t = tt(d)
    ph = np.cumsum(np.broadcast_to(freq, t.shape)) / SR
    return np.where((ph % 1.0) < duty, 1.0, -1.0)


def tri(freq, d):
    t = tt(d)
    ph = np.cumsum(np.broadcast_to(freq, t.shape)) / SR
    return 2 * np.abs(2 * (ph % 1.0) - 1) - 1


def noise(d, rng):
    return rng.uniform(-1, 1, int(SR * d))


def lp(s, n):
    return np.convolve(s, np.ones(n) / n, mode="same")


def env(d, a=0.005, power=2.0):
    t = tt(d)
    return np.minimum(1, t / a) * (1 - t / d) ** power


def seq(notes, dur, fn, gap=0.0):
    return np.concatenate([fn(f, dur) * env(dur, 0.004, 1.2) if f else np.zeros(int(SR * dur)) for f in notes])


def make_audio():
    rng = np.random.default_rng(3)
    d = 0.2
    t = tt(d)
    wav("throw.wav", lp(noise(d, rng), 5) * np.sin(2 * np.pi * (700 * t - 1200 * t * t)) * np.sin(np.pi * t / d) ** 1.5 * 1.6, 0.6)
    d = 0.16
    t = tt(d)
    wav("splat.wav", lp(noise(d, rng), 7) * env(d, 0.002, 3) * 1.6 + np.sin(2 * np.pi * 95 * t) * env(d, 0.002, 2) * 0.7, 0.7)
    d = 0.16
    t = tt(d)
    wav("hit.wav", sq(np.linspace(520, 150, len(t)), d, 0.3) * env(d, 0.002, 1.5) * 0.6 + lp(noise(d, rng), 3) * env(d, 0.002, 5) * 0.8, 0.6)
    wav("down.wav", np.concatenate([seq([659, 523, 415, 330], 0.085, lambda f, dd: sq(f, dd, 0.25)), sq(np.linspace(260, 90, int(SR * 0.3)), 0.3, 0.5) * env(0.3, 0.004, 1.5)]), 0.45)
    wav("revive.wav", seq([392, 523, 659, 784, 1047], 0.07, tri), 0.7)
    d = 0.32
    t = tt(d)
    sl = lp(noise(d, rng), 3) * np.sin(2 * np.pi * (1400 * t - 1900 * t * t)) * env(d, 0.004, 1.6) * 1.8
    sl += np.sin(2 * np.pi * 70 * t) * env(d, 0.05, 2.5) * 0.9 + lp(noise(d, rng), 12) * env(d, 0.09, 4) * 1.2
    wav("slash.wav", sl, 0.7)
    d = 2.6
    t = tt(d)
    rm = lp(noise(d, rng), 30) * 2.2 + np.sin(2 * np.pi * 38 * t) * 0.5 + np.sin(2 * np.pi * 55 * t + 3 * np.sin(2 * np.pi * 3 * t)) * 0.3
    wav("rumble.wav", rm * np.minimum(1, t / 1.2) * np.minimum(1, (d - t) / 0.4), 0.8)
    d = 1.7
    t = tt(d)
    f = np.linspace(170, 52, len(t)) * (1 + 0.04 * np.sin(2 * np.pi * 9 * t))
    ph = np.cumsum(f) / SR
    gr = (2 * (ph % 1.0) - 1) * 0.6 + sq(f * 0.5, d, 0.4) * 0.4
    gr = lp(gr, 4) * (0.6 + 0.4 * np.sin(2 * np.pi * 13 * t)) * np.minimum(1, t / 0.05) * (1 - t / d) ** 0.7
    wav("meph.wav", gr + lp(noise(d, rng), 20) * env(d, 0.2, 2) * 0.5, 0.75)
    ha = []
    for i in range(6):
        f0 = 170 - i * 9
        ha.append(sq(np.linspace(f0, f0 * 0.72, int(SR * 0.13)), 0.13, 0.35) * env(0.13, 0.01, 1.2))
        ha.append(np.zeros(int(SR * 0.07)))
    wav("laugh.wav", np.concatenate(ha), 0.5)
    # three little "voice" blips for OH / MY / GOD
    def voice(f0, f1, d, wob=0.0):
        n = int(SR * d)
        f = np.linspace(f0, f1, n) * (1.0 + wob * np.sin(np.linspace(0, 40, n)))
        return (sq(f, d, 0.3) * 0.6 + sq(f * 2.0, d, 0.5) * 0.25) * env(d, 0.02, 1.4)
    wav("oh.wav", voice(360, 250, 0.2), 0.45)
    wav("my.wav", voice(300, 470, 0.17), 0.45)
    # HA - DOU - KEN, from a much bigger chest
    def shout(f0, f1, d, hard=0.0):
        n = int(SR * d)
        f = np.linspace(f0, f1, n) * (1.0 + 0.03 * np.sin(np.linspace(0, 50, n)))
        v = (sq(f, d, 0.3) * 0.6 + sq(f * 0.5, d, 0.4) * 0.35 + sq(f * 2.0, d, 0.5) * 0.15) * env(d, 0.015, 1.1)
        k = int(SR * 0.04)
        v[:k] += noise(0.04, rng)[:k] * hard * (1 - np.arange(k) / k)
        return lp(v, 3)
    wav("ha.wav", shout(150, 128, 0.26, 0.5), 0.6)
    wav("dou.wav", shout(118, 104, 0.34, 0.2), 0.6)
    wav("ken.wav", shout(150, 205, 0.5, 1.0), 0.65)
    # GET - OVER - HERE, and a heart that has not noticed yet
    wav("get.wav", shout(140, 152, 0.17, 1.0), 0.65)
    wav("over.wav", np.concatenate([shout(124, 128, 0.16, 0.1), shout(112, 100, 0.2, 0.3)]), 0.65)
    wav("here.wav", shout(170, 108, 0.55, 0.5), 0.7)
    d = 0.42
    t = tt(d)
    bt = np.sin(2 * np.pi * 58 * t) * np.exp(-t * 22) + np.sin(2 * np.pi * 50 * np.maximum(0, t - 0.17)) * np.exp(-np.maximum(0, t - 0.17) * 20) * (t > 0.17) * 0.8
    wav("beat.wav", bt, 0.9)
    wav("god.wav", voice(250, 150, 0.36, 0.03), 0.5)
    d = 2.1
    fl = lp(noise(d, rng), 5) * 1.6 + lp(noise(d, rng), 40) * 2.5 * (0.6 + 0.4 * np.sin(2 * np.pi * 9 * tt(d)))
    fl *= np.minimum(1.0, tt(d) / 0.12) * np.minimum(1.0, (d - tt(d)) / 0.4)
    wav("fire.wav", fl, 0.6)
    n1 = int(SR * 0.13)
    wav("woof.wav", sq(np.linspace(270, 150, n1), 0.13, 0.4) * env(0.13, 0.01, 1.2) + lp(noise(0.13, rng), 6) * env(0.13, 0.005, 3.0) * 0.5, 0.45)
    n2 = int(SR * 0.38)
    fm = np.concatenate([np.linspace(620, 980, n2 // 3), np.linspace(980, 700, n2 - n2 // 3)])
    wav("meow.wav", sq(fm, 0.38, 0.25) * env(0.38, 0.05, 1.0), 0.32)
    n3 = int(SR * 0.16)
    wav("arf.wav", sq(np.linspace(520, 230, n3), 0.16, 0.5) * env(0.16, 0.003, 1.5) + lp(noise(0.16, rng), 3) * env(0.16, 0.002, 4.0) * 0.8, 0.6)
    n4 = int(SR * 0.24)
    fw = np.concatenate([np.linspace(1250, 1750, n4 // 3), np.linspace(1750, 850, n4 - n4 // 3)])
    wav("mew.wav", sq(fw, 0.24, 0.3) * env(0.24, 0.005, 1.3), 0.5)
    # a short burst of something much older than the title music
    d = 0.9
    t = tt(d)
    n5 = len(t)
    drone = sq(np.full(n5, 41.2), d, 0.5) * 0.55 + sq(np.full(n5, 43.6), d, 0.35) * 0.45 + sq(np.full(n5, 58.3), d, 0.5) * 0.35
    drone += np.sin(2 * np.pi * 20.6 * t) * 0.7
    growl = drone * (0.5 + 0.5 * np.sign(np.sin(2 * np.pi * 15.0 * t)))
    chant = sq(np.linspace(98, 55, n5), d, 0.2) * (0.5 + 0.5 * np.sin(2 * np.pi * 27 * t)) * 0.6
    chant += sq(np.linspace(65, 36, n5), d, 0.3) * 0.5
    dem = np.tanh((growl + chant + lp(noise(d, rng), 40) * 1.6) * 2.4)
    dem *= np.minimum(1.0, t / 0.03) * np.minimum(1.0, (d - t) / 0.25)
    wav("demon.wav", lp(dem, 4), 0.85)
    # a stadium of demons: a wash of roar that swells, with low hooting under it
    d = 2.8
    t = tt(d)
    n6 = len(t)
    crowd = lp(noise(d, rng), 9) * (0.6 + 0.25 * np.sin(2 * np.pi * 1.3 * t) + 0.15 * np.sin(2 * np.pi * 3.1 * t + 1.0))
    crowd += lp(noise(d, rng), 30) * 0.9
    for f0, ph in ((92, 0.0), (104, 0.9), (123, 2.1), (78, 3.3), (139, 4.0)):
        voice = sq(f0 * (1.0 + 0.04 * np.sin(2 * np.pi * 0.7 * t + ph)), d, 0.3)
        crowd += lp(voice, 6) * 0.12 * (0.5 + 0.5 * np.sin(2 * np.pi * (1.6 + ph * 0.2) * t + ph)) ** 2
    crowd *= np.minimum(1.0, t / 0.35) * np.minimum(1.0, (d - t) / 0.6)
    wav("cheer.wav", np.tanh(crowd * 1.8), 0.6)
    # a snake's hiss, and two dice rattling across a table
    d = 0.55
    t = tt(d)
    hs = noise(d, rng)
    hs = (hs - lp(hs, 5)) * np.minimum(1.0, t / 0.04) * (1 - t / d) ** 0.7 * (0.8 + 0.2 * np.sin(2 * np.pi * 31 * t))
    wav("sss.wav", hs, 0.7)
    d = 1.0
    t = tt(d)
    dc = np.zeros(len(t))
    for at in (0.02, 0.11, 0.17, 0.29, 0.36, 0.5, 0.58, 0.74, 0.9):
        i0 = int(at * SR)
        n7 = int(0.03 * SR)
        click = noise(0.03, rng) * (1 - np.arange(n7) / n7) ** 3 + sq(np.full(n7, 900.0), 0.03) * 0.3 * (1 - np.arange(n7) / n7) ** 4
        dc[i0:i0 + n7] += click[:len(dc[i0:i0 + n7])]
    wav("dice.wav", dc, 0.7)
    # glitter: a quick run of high chimes
    gl = []
    for i, f0 in enumerate((1568, 1976, 2349, 2637, 3136, 3951)):
        tg = np.arange(int(SR * 0.09)) / SR
        gl.append(np.sin(2 * np.pi * f0 * tg) * np.exp(-tg * 30) * 0.8)
    wav("glitter.wav", np.concatenate(gl), 0.5)
    wav("gasp.wav", np.concatenate([sq(np.linspace(500, 1150, int(SR * 0.16)), 0.16, 0.3) * env(0.16, 0.01, 0.6), np.zeros(int(SR * 0.04)), sq(np.linspace(900, 1500, int(SR * 0.22)), 0.22, 0.3) * env(0.22, 0.01, 1.0)]), 0.3)
    d = 0.7
    t = tt(d)
    sh = (np.sin(2 * np.pi * 3100 * t) * 0.5 + np.sin(2 * np.pi * 4650 * t) * 0.3 + np.sin(2 * np.pi * 6210 * t) * 0.2) * env(d, 0.002, 2.5)
    sh += lp(noise(d, rng), 2) * env(d, 0.001, 9) * 1.2
    wav("shing.wav", sh, 0.6)
    wav("select.wav", sq(990, 0.045, 0.25) * env(0.045, 0.002, 1), 0.3)
    wav("order.wav", seq([660, 880], 0.045, lambda f, dd: sq(f, dd, 0.25)), 0.3)
    wav("go.wav", np.concatenate([seq([523, 0, 523, 0], 0.11, lambda f, dd: sq(f, dd, 0.25)), sq(1047, 0.35, 0.25) * env(0.35, 0.004, 1.5)]), 0.35)
    win = seq([523, 659, 784, 1047, 784, 1047], 0.11, lambda f, dd: sq(f, dd, 0.25))
    hold = (sq(1319, 0.5, 0.25) + sq(1047, 0.5, 0.25) + sq(784, 0.5, 0.25)) / 3 * env(0.5, 0.004, 1.2)
    wav("win.wav", np.concatenate([win, hold]), 0.4)
    wav("lose.wav", np.concatenate([seq([392, 370, 349, 330], 0.2, lambda f, dd: sq(f, dd, 0.5)), sq(np.linspace(262, 196, int(SR * 0.6)), 0.6, 0.5) * env(0.6, 0.004, 1.2)]), 0.35)

    # music: 8 bars, 132 bpm, eighth-note grid
    N = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}

    def hz(n):
        if n == "-":
            return 0.0
        return 440.0 * 2 ** ((N[n[0]] + (int(n[1]) - 4) * 12 - 9) / 12)

    mel = ("E5 G5 C6 G5 E5 G5 C6 - D5 F5 A5 F5 D5 F5 A5 - E5 G5 C6 E6 D6 C6 A5 G5 A5 G5 E5 D5 C5 - - - "
           "F5 A5 C6 A5 F5 A5 C6 - E5 G5 C6 G5 E5 G5 B5 - D5 E5 F5 G5 A5 B5 C6 D6 C6 - G5 - C5 - - -").split()
    bass = "C2 G2 C2 G2 D2 A2 D2 A2 C2 G2 E2 G2 A2 E2 C2 G2 F2 C3 F2 C3 C2 G2 E2 G2 G2 D3 G2 B2 C2 G2 C2 -".split()
    e = 60.0 / 132 / 2
    total = int(SR * e * 64)
    mix = np.zeros(total + SR)
    for i, n in enumerate(mel):
        f = hz(n)
        if f:
            s = sq(f, e * 0.95, 0.25) * env(e * 0.95, 0.004, 0.8) * 0.20
            p = int(i * e * SR)
            mix[p:p + len(s)] += s
    for i, n in enumerate(bass):
        f = hz(n)
        if f:
            s = tri(f, e * 1.8) * env(e * 1.8, 0.004, 0.6) * 0.42
            p = int(i * 2 * e * SR)
            mix[p:p + len(s)] += s
    for i in range(64):
        p = int(i * e * SR)
        if i % 2 == 1:
            s = noise(0.03, rng) * env(0.03, 0.001, 2) * 0.10
            mix[p:p + len(s)] += s
        if i % 8 == 0:
            dd = 0.09
            s = np.sin(2 * np.pi * np.cumsum(np.linspace(150, 50, int(SR * dd))) / SR) * env(dd, 0.001, 1.5) * 0.4
            mix[p:p + len(s)] += s
        if i % 8 == 4:
            s = lp(noise(0.08, rng), 2) * env(0.08, 0.001, 2.5) * 0.18
            mix[p:p + len(s)] += s
    wav("music.wav", lp(mix[:total], 2), 0.8)

    # the jazzercise tape: 120 bpm, 32 beats, four on the floor, claps, a bouncing bass
    je = 60.0 / 120 / 2
    jtotal = int(SR * je * 64)
    jm = np.zeros(jtotal + SR)

    def jput(i, sg):
        p0 = int(i * je * SR)
        jm[p0:p0 + len(sg)] += sg

    jmel = ("E5 - G5 E5 C6 - G5 - E5 G5 C6 G5 E5 - D5 - "
            "E5 - A5 E5 C6 - A5 - E5 A5 C6 A5 E5 - D5 - "
            "F5 - A5 F5 C6 - A5 - F5 A5 C6 D6 C6 - A5 - "
            "G5 - B5 G5 D6 - B5 - D6 B5 G5 B5 D6 E6 D6 -").split()
    jroot = ["C2", "A1", "F1", "G1"]
    jchord = [("C4", "E4", "G4"), ("A3", "C4", "E4"), ("F3", "A3", "C4"), ("G3", "B3", "D4")]
    for i, n in enumerate(jmel):
        f = hz(n)
        if f:
            jput(i, sq(f, je * 0.9, 0.5) * env(je * 0.9, 0.004, 0.7) * 0.16 + sq(f * 2, je * 0.9, 0.25) * env(je * 0.9, 0.004, 1.5) * 0.05)
    for i in range(64):
        bar = i // 16
        f = hz(jroot[bar]) * (2 if i % 2 == 1 else 1)
        jput(i, tri(f, je * 0.9) * env(je * 0.9, 0.004, 0.5) * 0.45)
        if i % 2 == 0:
            dd = 0.11
            jput(i, np.sin(2 * np.pi * np.cumsum(np.linspace(170, 45, int(SR * dd))) / SR) * env(dd, 0.001, 1.3) * 0.55)
        else:
            jput(i, noise(0.035, rng) * env(0.035, 0.001, 2) * 0.12)
        if i % 8 == 4:
            jput(i, lp(noise(0.1, rng), 2) * env(0.1, 0.001, 2.2) * 0.26)
            jput(i, noise(0.02, rng) * 0.2)
        if i % 8 in (3, 6):
            for cn in jchord[bar]:
                jput(i, sq(hz(cn), je * 0.6, 0.5) * env(je * 0.6, 0.004, 1.0) * 0.07)
    wav("jazz.wav", lp(jm[:jtotal], 2), 0.8)


if __name__ == "__main__":
    make_kids()
    make_meph()
    make_extras()
    make_pets()
    props = make_props()
    make_fx()
    make_font()
    make_grounds(props)
    make_audio()
    print("assets written to", OUT)
