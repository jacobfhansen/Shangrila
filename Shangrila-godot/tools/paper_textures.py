#!/usr/bin/env python3
"""Paper-theatre textures: the world as cut and layered card (IDEAS.md, "Papercut everywhere").

Every texture is built from flat pieces of coloured paper, cut by hand (edges a little uneven),
each laid on the last with a soft card shadow, and finished with paper grain. House fronts are
stage flats: transparent around their gables and chimneys, so the sky shows behind them.

Run from the Shangrila-godot folder:  python3 tools/paper_textures.py
Requires numpy and Pillow. Output is deterministic (fixed seeds).
"""
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

OUT = Path(__file__).resolve().parent.parent / "assets"
SS = 2   # supersampling: drawn at twice the size, then scaled down for clean cut edges


class Card:
    """A sheet to lay cut paper pieces on. Coordinates are in final pixels."""

    def __init__(self, w, h, seed, bg=None):
        self.w, self.h = w, h
        self.rng = np.random.default_rng(seed)
        self.seed = seed
        self.img = Image.new("RGBA", (w * SS, h * SS), bg + (255,) if bg else (0, 0, 0, 0))

    def _jag(self, pts, jitter):
        """Subdivide each edge and nudge the points: a hand-cut line."""
        out = []
        n = len(pts)
        for i in range(n):
            a, b = np.array(pts[i], float), np.array(pts[(i + 1) % n], float)
            steps = max(1, int(np.linalg.norm(b - a) / 14))
            for k in range(steps):
                p = a + (b - a) * (k / steps)
                if k > 0 or True:
                    p = p + self.rng.normal(0, jitter, 2)
                out.append(tuple(p * SS))
        return out

    def cut(self, pts, fill, shadow=True, jitter=0.5, off=(1.6, 2.2), dark=0.32, clip=True):
        """Lay a piece of paper (a polygon) with its shadow on what is below it."""
        poly = self._jag(pts, jitter)
        if shadow:
            sh = Image.new("RGBA", self.img.size, (0, 0, 0, 0))
            ImageDraw.Draw(sh).polygon([(x + off[0] * SS, y + off[1] * SS) for x, y in poly],
                                       fill=(20, 12, 8, int(255 * dark)))
            sh = sh.filter(ImageFilter.GaussianBlur(1.6 * SS))
            if clip:   # a shadow falls only on paper, never on the sky
                a = np.array(sh, float)
                a[..., 3] *= np.array(self.img, float)[..., 3] / 255.0
                sh = Image.fromarray(a.astype(np.uint8), "RGBA")
            self.img = Image.alpha_composite(self.img, sh)
        ImageDraw.Draw(self.img).polygon(poly, fill=tuple(fill) + (255,) if len(fill) == 3 else tuple(fill))

    def rect(self, x0, y0, x1, y1, fill, **kw):
        self.cut([(x0, y0), (x1, y0), (x1, y1), (x0, y1)], fill, **kw)

    def ellipse(self, cx, cy, rx, ry, fill, n=24, a0=0.0, a1=2 * np.pi, **kw):
        pts = [(cx + np.cos(a0 + (a1 - a0) * i / n) * rx, cy + np.sin(a0 + (a1 - a0) * i / n) * ry) for i in range(n + 1)]
        if a1 - a0 < 2 * np.pi - 0.01:
            pts.append((cx, cy))
        self.cut(pts, fill, **kw)

    def arch(self, x0, y0, x1, y1, fill, **kw):
        """A round-topped opening: a door or a window."""
        r = (x1 - x0) / 2
        pts = [(x0, y1), (x0, y0 + r)]
        for i in range(13):
            a = np.pi + np.pi * i / 12
            pts.append((x0 + r + np.cos(a) * r, y0 + r + np.sin(a) * r))
        pts += [(x1, y1)]
        self.cut(pts, fill, **kw)

    def line(self, a, b, width, fill, **kw):
        a, b = np.array(a, float), np.array(b, float)
        d = b - a
        n = np.array([-d[1], d[0]]) / (np.linalg.norm(d) + 1e-9) * width / 2
        self.cut([tuple(a + n), tuple(b + n), tuple(b - n), tuple(a - n)], fill, **kw)

    def finish(self, grain=0.05):
        img = self.img.resize((self.w, self.h), Image.LANCZOS)
        a = np.array(img, float)
        g = tile_noise(self.w, self.h, 32, self.seed + 7, 3) - 0.5
        fibre = np.random.default_rng(self.seed + 9).normal(0, 0.5, (self.h, self.w))
        a[..., :3] *= (1 + (g * 2 + fibre * 0.4)[..., None] * grain)
        return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), "RGBA")


def tile_noise(w, h, cells, seed, octaves=4):
    rng = np.random.default_rng(seed)
    total = np.zeros((h, w))
    amp, norm = 1.0, 0.0
    for o in range(octaves):
        cx, cy = cells * 2**o, max(1, round(cells * h / w)) * 2**o
        grid = rng.random((cy, cx))
        ys = np.arange(h) * cy / h
        xs = np.arange(w) * cx / w
        y0, x0 = np.floor(ys).astype(int), np.floor(xs).astype(int)
        fy, fx = ys - y0, xs - x0
        fy, fx = fy * fy * (3 - 2 * fy), fx * fx * (3 - 2 * fx)
        y1, x1 = (y0 + 1) % cy, (x0 + 1) % cx
        a = grid[np.ix_(y0, x0)] * (1 - fx) + grid[np.ix_(y0, x1)] * fx
        b = grid[np.ix_(y1, x0)] * (1 - fx) + grid[np.ix_(y1, x1)] * fx
        total += amp * (a * (1 - fy[:, None]) + b * fy[:, None])
        norm += amp
        amp *= 0.5
    return total / norm


def shade(c, k):
    return tuple(int(max(0, min(255, v * k))) for v in c)


# ---------------------------------------------------------------- Lehan's palette

PLASTER = [(236, 224, 196), (226, 196, 140), (214, 160, 138), (184, 192, 150), (226, 214, 190), (200, 178, 150)]
TIMBER = (78, 54, 38)
ROOF = [(178, 84, 58), (150, 66, 50), (122, 92, 78), (190, 110, 70)]
STONE = (168, 160, 146)
SHUTTER = [(84, 120, 96), (70, 96, 140), (150, 64, 54), (120, 100, 60)]
PANE = (44, 50, 64)
LIT = (244, 198, 108)
DOOR = (110, 70, 44)
SKY = (156, 192, 216)

# A house front is a stage flat 2 m wide: 256 px, 128 px to the metre. From the top: 1 m for the
# gable or the roof seen over the eaves (transparent around it), then the upper storey (2 m) and
# the ground floor (2 m).
W, H = 256, 640
TOP, MID = 128, 384


def _window(c, x, y, w, h, lit, shutters, rng):
    c.rect(x - 4, y - 4, x + w + 4, y + h + 6, shade(TIMBER, 1.25))          # the frame
    c.rect(x, y, x + w, y + h, LIT if lit else PANE, shadow=False)
    c.line((x + w / 2, y), (x + w / 2, y + h), 3, shade(TIMBER, 1.25), shadow=False)
    c.line((x, y + h * 0.45), (x + w, y + h * 0.45), 3, shade(TIMBER, 1.25), shadow=False)
    if shutters is not None:
        tilt = rng.uniform(-3, 3)
        c.cut([(x - 4 - w * 0.48, y - 2 + tilt), (x - 6, y - 4), (x - 6, y + h + 4), (x - 4 - w * 0.48, y + h + 2 + tilt)], shutters)
        c.cut([(x + w + 6, y - 4), (x + w + 4 + w * 0.48, y - 2 - tilt), (x + w + 4 + w * 0.48, y + h + 2 - tilt), (x + w + 6, y + h + 4)], shutters)
    c.rect(x - 8, y + h + 4, x + w + 8, y + h + 12, shade(STONE, 1.05))      # the sill


def _flowers(c, x, y, w, rng):
    c.rect(x, y, x + w, y + 10, (96, 70, 44))
    for k in range(int(w / 9)):
        cx = x + 5 + k * 9 + rng.uniform(-2, 2)
        c.ellipse(cx, y - 2 + rng.uniform(-2, 2), 4, 4, [(206, 70, 70), (236, 180, 70), (220, 120, 160)][k % 3], n=8, off=(0.8, 1.0))
        c.ellipse(cx + 3, y + 2, 3, 2, (86, 128, 70), n=6, shadow=False)


def _roof_tiles(c, pts_top_y, pts_bot_y, x0, x1, col, rng, slope=0.0):
    """Rows of lighter scallops across a roof face, top to bottom."""
    rows = int((pts_bot_y - pts_top_y) / 14)
    for r in range(rows):
        y = pts_top_y + 8 + r * 14
        inset = slope * (pts_bot_y - y)
        c.line((x0 + inset, y), (x1 - inset, y), 3, shade(col, 1.18), shadow=False, jitter=0.7)


def _top(c, kind, wall, roof, rng):
    if kind == "gable":
        c.cut([(-4, TOP + 6), (128, 4), (260, TOP + 6)], roof, clip=False)                   # the roof's edge
        c.cut([(14, TOP + 6), (128, 22), (242, TOP + 6)], wall, clip=True)                   # the gable wall
        c.ellipse(128, 84, 16, 16, PANE)
        c.line((128, 70), (128, 98), 3, shade(TIMBER, 1.25), shadow=False)
        c.line((-4, TOP + 6), (128, 4), 7, shade(roof, 0.75))
        c.line((128, 4), (260, TOP + 6), 7, shade(roof, 0.75))
    elif kind == "eaves":
        c.rect(196, 14, 222, 70, shade(STONE, 0.9), clip=False)                              # a chimney
        c.rect(192, 8, 226, 18, shade(STONE, 0.75))
        c.cut([(-6, TOP + 8), (262, TOP + 8), (246, 40), (10, 40)], roof, clip=False)
        _roof_tiles(c, 40, TOP + 8, 4, 252, roof, rng, slope=0.12)
        c.line((-6, TOP + 6), (262, TOP + 6), 8, shade(roof, 0.7))
        c.cut([(96, TOP + 6), (96, 78), (128, 60), (160, 78), (160, TOP + 6)], shade(wall, 0.95))   # a dormer
        c.rect(110, 86, 146, 116, PANE, shadow=False)
        c.cut([(90, 80), (128, 54), (166, 80), (160, 84), (128, 64), (96, 84)], shade(roof, 0.8))
    elif kind == "step":
        pts = [(0, TOP + 6)]
        for k, (x, y) in enumerate([(0, 100), (40, 100), (40, 70), (80, 70), (80, 40), (106, 40), (106, 16), (150, 16), (150, 40),
                                     (176, 40), (176, 70), (216, 70), (216, 100), (256, 100)]):
            pts.append((x, y))
        pts.append((256, TOP + 6))
        c.cut(pts, shade(wall, 0.92), clip=False)
        c.arch(114, 52, 142, 96, PANE)
    else:   # "flat": a parapet with a little cornice
        c.rect(-4, 86, 260, TOP + 6, shade(wall, 0.9), clip=False)
        c.rect(-6, 80, 262, 92, shade(STONE, 0.95))
        for k in range(5):
            c.rect(12 + k * 52, 64, 36 + k * 52, 84, shade(STONE, 0.95))


def house_front(i):
    rng = np.random.default_rng(3000 + i)
    c = Card(W, H, 3000 + i)
    wall = PLASTER[i % len(PLASTER)]
    roof = ROOF[i % len(ROOF)]
    tops = ["gable", "eaves", "step", "gable", "flat", "eaves"]
    _top(c, tops[i % len(tops)], wall, roof, rng)
    # The walls: upper storey plaster, a stone ground floor on some.
    c.rect(-2, TOP, 258, MID + 2, wall)
    low = shade(STONE, 1.02) if i % 2 == 0 else shade(wall, 0.94)
    c.rect(-2, MID, 258, H + 2, low)
    if i % 2 == 0:   # cut stone blocks laid on
        for r in range(4):
            for k in range(4):
                x = k * 70 - (35 if r % 2 else 0) + rng.uniform(-3, 3)
                c.rect(x + 3, MID + 10 + r * 62, x + 66, MID + 66 + r * 62, shade(STONE, rng.uniform(0.94, 1.08)), off=(1.0, 1.4))
    timber = i % 3 != 2
    if timber:
        for x in (2, 126, 250):
            c.rect(x - 5, TOP, x + 5, MID, TIMBER)
        c.rect(-2, TOP, 258, TOP + 10, TIMBER)
        c.rect(-2, MID - 10, 258, MID, TIMBER)
        c.line((10, MID - 8), (60, TOP + 140), 8, TIMBER)
        c.line((246, MID - 8), (196, TOP + 140), 8, TIMBER)
    sh = SHUTTER[i % len(SHUTTER)]
    for k, x in enumerate((44, 168)):
        _window(c, x, TOP + 54, 44, 74, (i + k) % 4 == 1, sh if i % 3 != 1 else None, rng)
        if (i + k) % 2 == 0:
            _flowers(c, x - 6, TOP + 140, 56, rng)
    # Ground floor: a door, and a window or a little shop front.
    dx = 30 if i % 2 else 160
    c.arch(dx - 6, MID + 70, dx + 70, H + 2, shade(STONE, 0.85))
    c.arch(dx, MID + 76, dx + 64, H + 2, shade(DOOR, rng.uniform(0.85, 1.15)))
    for k in range(3):
        c.line((dx + 16 + k * 16, MID + 92), (dx + 16 + k * 16, H), 2, shade(DOOR, 0.7), shadow=False)
    c.ellipse(dx + 50, MID + 168, 4, 4, (200, 170, 90), n=8)
    wx = 150 if i % 2 else 30
    if i % 3 == 0:
        c.rect(wx - 6, MID + 60, wx + 82, MID + 170, shade(TIMBER, 1.2))
        c.rect(wx, MID + 66, wx + 76, MID + 164, LIT if i % 4 == 0 else PANE, shadow=False)
        c.cut([(wx - 14, MID + 52), (wx + 90, MID + 52), (wx + 100, MID + 30), (wx - 24, MID + 30)], SHUTTER[(i + 1) % 4])  # an awning
        for k in range(5):
            c.cut([(wx - 14 + k * 21, MID + 52), (wx + 7 + k * 21, MID + 52), (wx - 3 + k * 21, MID + 60)], shade(SHUTTER[(i + 1) % 4], 0.8), off=(0.8, 1.0))
    else:
        _window(c, wx + 14, MID + 70, 48, 60, i % 4 == 2, sh, rng)
    c.rect(-2, H - 10, 258, H + 2, shade(STONE, 0.8))   # the step of the plinth
    return c.finish()


def _sign(c, x, y, w, h, bg, draw_fn):
    c.line((x + w / 2 - 20, y - 26), (x + w / 2 - 20, y), 3, (40, 36, 34))
    c.line((x + w / 2 + 20, y - 26), (x + w / 2 + 20, y), 3, (40, 36, 34))
    c.line((x - 10, y - 26), (x + w + 10, y - 26), 5, (40, 36, 34))
    c.rect(x, y, x + w, y + h, bg)
    c.rect(x + 5, y + 5, x + w - 5, y + h - 5, shade(bg, 1.15), off=(0.8, 1.0))
    draw_fn(c)


def inn_front():
    rng = np.random.default_rng(3100)
    c = Card(W, H, 3100)
    wall = (232, 206, 150)
    _top(c, "gable", wall, ROOF[0], rng)
    c.rect(-2, TOP, 258, MID + 2, wall)
    for x in (2, 126, 250):
        c.rect(x - 5, TOP, x + 5, MID, TIMBER)
    c.rect(-2, TOP, 258, TOP + 10, TIMBER)
    c.rect(-2, MID - 10, 258, MID, TIMBER)
    for x in (44, 168):
        _window(c, x, TOP + 54, 44, 74, True, SHUTTER[0], rng)
        _flowers(c, x - 6, TOP + 140, 56, rng)
    c.rect(-2, MID, 258, H + 2, shade(STONE, 1.0))
    c.arch(84, MID + 60, 172, H + 2, shade(STONE, 0.82))
    c.arch(90, MID + 66, 166, H + 2, (226, 176, 96), shadow=False)          # the open door, lit within
    c.rect(100, MID + 150, 156, H, shade((226, 176, 96), 0.85), shadow=False)
    for x in (16, 192):
        c.rect(x - 6, MID + 64, x + 54, MID + 150, shade(TIMBER, 1.2))
        c.rect(x, MID + 70, x + 48, MID + 144, LIT, shadow=False)
        c.line((x + 24, MID + 70), (x + 24, MID + 144), 3, shade(TIMBER, 1.2), shadow=False)

    def tankard(cc):
        cc.rect(108, MID + 2 - 2, 140, MID + 34, (220, 210, 190))
        cc.rect(104, MID - 4, 144, MID + 4, (250, 246, 236))
        cc.ellipse(146, MID + 16, 8, 10, (190, 170, 120), n=12, a0=-1.6, a1=1.6)
    _sign(c, 96, MID - 8, 64, 48, (126, 40, 34), tankard)
    c.rect(-2, H - 10, 258, H + 2, shade(STONE, 0.8))
    return c.finish()


def smith_front():
    rng = np.random.default_rng(3110)
    c = Card(W, H, 3110)
    wall = (176, 168, 154)
    _top(c, "eaves", wall, ROOF[2], rng)
    c.rect(-2, TOP, 258, H + 2, wall)
    for r in range(8):
        for k in range(4):
            x = k * 70 - (35 if r % 2 else 0)
            c.rect(x + 3, TOP + 6 + r * 64, x + 66, TOP + 64 + r * 64, shade(wall, rng.uniform(0.9, 1.08)), off=(1.0, 1.4))
    for x in (44, 168):
        _window(c, x, TOP + 54, 44, 74, False, None, rng)
    c.rect(56, MID + 40, 200, H + 2, shade(TIMBER, 1.1))                     # the wide forge doors, open
    c.rect(64, MID + 48, 192, H + 2, (40, 26, 20), shadow=False)
    c.ellipse(128, H - 20, 46, 30, (230, 110, 40), shadow=False, n=20, a0=np.pi, a1=2 * np.pi)   # the forge's glow
    c.ellipse(128, H - 14, 26, 18, (252, 200, 90), shadow=False, n=16, a0=np.pi, a1=2 * np.pi)
    c.cut([(96, H - 40), (160, H - 40), (150, H - 28), (136, H - 28), (136, H - 6), (120, H - 6), (120, H - 28), (106, H - 28)], (60, 60, 66))  # an anvil

    def anvil(cc):
        cc.cut([(104, MID - 18 + 20), (152, MID - 18 + 20), (146, MID - 6 + 20), (134, MID - 6 + 20), (134, MID + 8 + 20),
                (122, MID + 8 + 20), (122, MID - 6 + 20), (110, MID - 6 + 20)], (60, 60, 66))
        cc.line((114, MID - 4), (140, MID - 20), 4, (150, 120, 80))
    _sign(c, 96, MID - 16, 64, 44, (60, 74, 90), anvil)
    c.rect(-2, H - 10, 258, H + 2, shade(STONE, 0.8))
    return c.finish()


def gate_front():
    """The south gate: two squat towers and an arch, the road and the fields beyond."""
    rng = np.random.default_rng(3120)
    c = Card(W, H, 3120)
    stone = (170, 162, 148)
    c.rect(-6, 40, 262, H + 2, stone, clip=False)
    for k in range(6):
        c.rect(-6 + k * 46, 14, 22 + k * 46, 44, stone, clip=False)          # crenels
    for r in range(9):
        for k in range(4):
            x = k * 70 - (35 if r % 2 else 0)
            c.rect(x + 3, 52 + r * 64, x + 66, 110 + r * 64, shade(stone, rng.uniform(0.9, 1.06)), off=(1.0, 1.4))
    # The arch, and through it the road going off between green fields under the sky.
    c.arch(40, 230, 216, H + 2, shade(stone, 0.7))
    c.arch(54, 244, 202, H + 2, SKY, shadow=False)
    c.rect(54, 470, 202, H + 2, (130, 160, 96), shadow=False)
    c.ellipse(90, 470, 60, 18, (112, 146, 84), shadow=False, n=16, a0=np.pi, a1=2 * np.pi)
    c.ellipse(176, 474, 50, 14, (150, 176, 110), shadow=False, n=16, a0=np.pi, a1=2 * np.pi)
    c.cut([(116, 470), (140, 470), (196, H + 2), (60, H + 2)], (196, 176, 136), shadow=False)
    for x in range(64, 200, 18):                                              # the portcullis, raised
        c.line((x, 246), (x, 300), 5, (50, 44, 40))
    c.line((54, 296), (202, 296), 6, (50, 44, 40))
    c.rect(100, 120, 156, 190, (64, 84, 130))                                  # Lehan's banner
    c.cut([(100, 190), (156, 190), (128, 214)], (64, 84, 130))
    c.ellipse(128, 154, 14, 14, (226, 190, 90), n=12)
    return c.finish()


def council_front(door):
    rng = np.random.default_rng(3130 + door)
    c = Card(W, H, 3130 + door)
    stone = (210, 200, 180)
    c.rect(-4, 70, 260, H + 2, stone, clip=False)
    c.rect(-6, 60, 262, 80, shade(stone, 0.86))                              # the cornice
    for k in range(9):
        c.rect(4 + k * 29, 40, 18 + k * 29, 62, shade(stone, 0.95))          # a balustrade
    c.rect(-6, 34, 262, 44, shade(stone, 0.9))
    if door:
        c.cut([(-6, 60), (128, -4), (262, 60)], shade(stone, 0.95), clip=False)   # a pediment
        c.cut([(30, 56), (128, 14), (226, 56)], shade(stone, 1.06))
        c.ellipse(128, 40, 12, 12, (226, 190, 90), n=12)
    c.rect(-4, MID - 6, 260, MID + 6, shade(stone, 0.86))
    for x in (6, 250):
        c.rect(x - 10, 80, x + 10, H, shade(stone, 1.06))                    # pilasters
    if door:
        c.arch(70, MID + 30, 186, H + 2, shade(stone, 0.75))
        c.arch(80, MID + 40, 176, H + 2, (86, 56, 40), shadow=False)
        c.line((128, MID + 60), (128, H), 3, (60, 40, 30), shadow=False)
        c.rect(84, 150, 172, 330, (64, 84, 130))                              # the banner
        c.cut([(84, 330), (172, 330), (128, 366)], (64, 84, 130))
        c.ellipse(128, 230, 22, 22, (226, 190, 90), n=16)
        c.rect(60, H - 18, 196, H + 2, shade(stone, 0.85))
        c.rect(48, H - 8, 208, H + 2, shade(stone, 0.8))
    else:
        for x in (60, 196):
            c.arch(x - 30, 130, x + 30, 330, shade(stone, 0.76))
            c.arch(x - 24, 136, x + 24, 324, PANE, shadow=False)
            c.line((x, 136), (x, 324), 3, shade(stone, 0.7), shadow=False)
            c.arch(x - 30, MID + 50, x + 30, H - 30, shade(stone, 0.8))
            c.arch(x - 24, MID + 56, x + 24, H - 36, PANE if (x + door) % 3 else LIT, shadow=False)
    return c.finish()


def warehouse_front():
    rng = np.random.default_rng(3140)
    c = Card(W, H, 3140)
    boards = (132, 100, 72)
    c.rect(-4, 30, 260, H + 2, boards, clip=False)
    c.cut([(-8, 34), (128, -2), (264, 34), (264, 46), (128, 10), (-8, 46)], shade(boards, 0.6), clip=False)
    for x in range(0, 256, 22):
        c.rect(x, 40, x + 20, H, shade(boards, rng.uniform(0.88, 1.1)), off=(0.8, 1.2))
    c.rect(98, 60, 158, 150, (50, 36, 28))                                    # the hoist door
    c.line((128, 4), (128, 60), 8, (60, 44, 32))
    c.line((128, 60), (128, 210), 2, (200, 180, 140))
    c.rect(120, 210, 136, 224, (70, 70, 74))
    c.rect(36, MID + 10, 220, H + 2, (96, 66, 44))                           # the big doors
    for d in (36, 128):
        c.line((d + 6, MID + 20), (d + 86, H - 10), 8, (70, 48, 32))
        c.line((d + 86, MID + 20), (d + 6, H - 10), 8, (70, 48, 32))
    c.line((128, MID + 10), (128, H), 4, (60, 40, 28))
    c.rect(70, 230, 186, 270, (226, 214, 180))                                # GELL painted on a board
    for k, x in enumerate((84, 110, 138, 160)):
        c.rect(x, 238, x + 14, 262, (90, 60, 40), shadow=False)
    return c.finish()


def tannery_front():
    rng = np.random.default_rng(3150)
    c = Card(W, H, 3150)
    wall = (196, 176, 140)
    _top(c, "eaves", wall, ROOF[3], rng)
    c.rect(-2, TOP, 258, H + 2, wall)
    for x in (2, 126, 250):
        c.rect(x - 5, TOP, x + 5, MID, TIMBER)
    c.rect(-2, MID - 10, 258, MID, TIMBER)
    for k in range(3):   # hides stretched on frames, drying
        x = 20 + k * 78
        c.rect(x, TOP + 40, x + 60, TOP + 150, (90, 70, 50))
        c.cut([(x + 6, TOP + 50), (x + 54, TOP + 46), (x + 50, TOP + 144), (x + 30, TOP + 136), (x + 10, TOP + 144)], (176, 140, 100))
    c.rect(70, MID + 40, 186, H + 2, shade(STONE, 0.8))                      # the cellar way, dark
    c.rect(80, MID + 50, 176, H + 2, (30, 24, 22), shadow=False)
    for k in range(4):
        c.rect(84 + k * 6, MID + 150 + k * 22, 172 - k * 6, MID + 158 + k * 22, (70, 60, 54), shadow=False)
    for x in (6, 196):   # vats
        c.rect(x, H - 70, x + 54, H - 4, (110, 80, 54))
        c.rect(x - 4, H - 76, x + 58, H - 66, (80, 58, 40))
    return c.finish()


def card_back():
    c = Card(64, 64, 3160, bg=(150, 130, 110))
    return c.finish(0.08)


def cobbles():
    """Paper cobbles: cut stones laid close on a darker sheet, tiling."""
    w = 256
    rng = np.random.default_rng(3170)
    c = Card(w, w, 3170, bg=(120, 108, 94))
    n = 7
    for r in range(n):
        for k in range(n):
            x = (k + 0.5 * (r % 2)) * w / n + rng.uniform(-5, 5)
            y = r * w / n + rng.uniform(-4, 4)
            col = shade([(196, 182, 160), (184, 176, 166), (204, 186, 156)][int(rng.integers(0, 3))], rng.uniform(0.86, 1.06))
            # An irregular stone: a rough polygon, never quite round.
            m = int(rng.integers(5, 8))
            rx, ry = w / n * rng.uniform(0.36, 0.46), w / n * rng.uniform(0.32, 0.42)
            a0 = rng.uniform(0, 6.28)
            shape = [(np.cos(a0 + 6.28 * j / m) * rx * rng.uniform(0.8, 1.1), np.sin(a0 + 6.28 * j / m) * ry * rng.uniform(0.8, 1.1)) for j in range(m)]
            for ox in (-w, 0, w):
                for oy in (-w, 0, w):
                    c.cut([(x + ox + px, y + oy + py) for px, py in shape], col, off=(1.0, 1.4), dark=0.38)
    return c.finish(0.06).convert("RGB")


def backdrop():
    """The world beyond the roofs, as stage flats: far hills, nearer hills, the town's roofs and a
    windmill. 2048 px around (it wraps), 512 high, transparent above."""
    w, h = 2048, 512
    rng = np.random.default_rng(3180)
    c = Card(w, h, 3180)

    def hills(base, amp, col, seed, step=64):
        r = np.random.default_rng(seed)
        ys = [base + r.uniform(-amp, amp) for _ in range(w // step)]
        pts = [(0, h + 2)]
        for k in range(w // step + 1):
            pts.append((k * step, ys[k % len(ys)]))
        pts.append((w, h + 2))
        c.cut(pts, col, clip=False, jitter=1.2, off=(2, 3))
    hills(260, 40, (176, 196, 190), 1)
    hills(330, 30, (140, 172, 130), 2)
    # A windmill on a far hill (the one in the arrival scene), and a church tower.
    c.rect(1500, 210, 1530, 300, (210, 196, 170), clip=False)
    c.cut([(1494, 214), (1515, 190), (1536, 214)], (150, 80, 60), clip=False)
    for a in (0.4, 1.97, 3.54, 5.11):
        c.line((1515, 210), (1515 + np.cos(a) * 60, 210 + np.sin(a) * 60), 8, (120, 96, 70), clip=False)
    c.rect(560, 160, 600, 380, (180, 170, 156), clip=False)
    c.cut([(552, 166), (580, 90), (608, 166)], (120, 70, 60), clip=False)
    hills(390, 20, (118, 150, 104), 3)
    # The town's roofs, the nearest layer, warm and close.
    x = 0
    while x < w:
        bw = rng.uniform(70, 130)
        top = rng.uniform(370, 420)
        col = shade(ROOF[int(rng.integers(0, 4))], rng.uniform(0.75, 0.95))
        if rng.random() < 0.6:
            c.cut([(x, h + 2), (x, top + 30), (x + bw / 2, top - 10), (x + bw, top + 30), (x + bw, h + 2)], col, clip=False, off=(2, 3))
        else:
            c.cut([(x, h + 2), (x, top + 20), (x + bw * 0.15, top), (x + bw * 0.85, top), (x + bw, top + 20), (x + bw, h + 2)], col, clip=False, off=(2, 3))
        if rng.random() < 0.4:
            c.rect(x + bw * 0.7, top - 8, x + bw * 0.7 + 12, top + 30, shade(STONE, 0.8), clip=False)
        x += bw * rng.uniform(0.7, 0.95)
    return c.finish(0.05)


def cloud(i):
    rng = np.random.default_rng(3190 + i)
    c = Card(256, 128, 3190 + i)
    for k in range(5):
        cx = 50 + k * 40 + rng.uniform(-8, 8)
        r = rng.uniform(22, 38) * (1.2 if k in (1, 2) else 0.9)
        c.ellipse(cx, 84 - r * 0.6, r, r * 0.8, (246, 244, 236), n=18, clip=False, off=(2, 3), dark=0.18)
    c.cut([(24, 100), (232, 100), (232, 84), (24, 84)], (246, 244, 236), clip=False, shadow=False)
    return c.finish(0.03)


def sun():
    c = Card(160, 160, 3200)
    for k in range(12):
        a = k * np.pi / 6
        c.cut([(80 + np.cos(a - 0.12) * 46, 80 + np.sin(a - 0.12) * 46), (80 + np.cos(a) * 76, 80 + np.sin(a) * 76),
               (80 + np.cos(a + 0.12) * 46, 80 + np.sin(a + 0.12) * 46)], (250, 220, 130), clip=False, dark=0.15)
    c.ellipse(80, 80, 48, 48, (252, 232, 150), clip=False, dark=0.15)
    c.ellipse(80, 80, 36, 36, (255, 242, 180), shadow=False)
    return c.finish(0.03)


# ---------------------------------------------------------------- the market's props, as stage flats

def well():
    rng = np.random.default_rng(3210)
    c = Card(256, 320, 3210)
    c.cut([(20, 70), (128, 6), (236, 70), (224, 82), (128, 26), (32, 82)], ROOF[0], clip=False)
    c.cut([(36, 76), (128, 22), (220, 76)], shade(ROOF[0], 0.85), clip=False)
    for x in (44, 202):
        c.rect(x, 70, x + 12, 230, (110, 78, 50), clip=False)
    c.rect(40, 116, 216, 126, (110, 78, 50))
    c.line((128, 124), (128, 186), 2, (200, 180, 140))
    c.rect(116, 186, 140, 206, (130, 96, 60))
    c.cut([(24, 316), (24, 214), (40, 200), (216, 200), (232, 214), (232, 316)], shade(STONE, 0.96), clip=False)
    for r in range(3):
        for k in range(5):
            x = 26 + k * 42 - (21 if r % 2 else 0)
            c.rect(max(28, x), 214 + r * 34, min(228, x + 38), 244 + r * 34, shade(STONE, rng.uniform(0.9, 1.08)), off=(0.8, 1.2))
    c.rect(28, 200, 228, 212, shade(STONE, 0.8))
    return c.finish()


def stall(i):
    rng = np.random.default_rng(3220 + i)
    c = Card(256, 288, 3220 + i)
    stripe = [(196, 60, 50), (60, 96, 150), (210, 160, 60)][i % 3]
    for x in (22, 222):
        c.rect(x, 50, x + 12, 284, (120, 86, 56), clip=False)
    c.cut([(6, 60), (250, 60), (236, 24), (20, 24)], (244, 236, 220), clip=False)
    for k in range(6):
        x0 = 20 + k * 36
        c.cut([(x0 - 2 - (k == 0) * 12, 60), (x0 + 18, 60), (x0 + 16, 24), (x0, 24)], stripe, shadow=False)
    for k in range(7):
        c.cut([(6 + k * 35, 60), (41 + k * 35, 60), (24 + k * 35, 76)], stripe if k % 2 else (244, 236, 220), off=(1, 1.4))
    c.rect(10, 170, 246, 284, (150, 110, 70), clip=False)
    for k in range(5):
        c.rect(14, 176 + k * 22, 242, 194 + k * 22, shade((150, 110, 70), rng.uniform(0.9, 1.1)), off=(0.6, 1.0))
    c.rect(4, 160, 252, 174, (120, 86, 56))
    wares = [[(206, 64, 46), (230, 170, 50), (110, 160, 70)], [(150, 96, 170), (90, 130, 190), (220, 210, 190)],
             [(170, 120, 80), (200, 160, 110), (120, 90, 60)]][i % 3]
    for k in range(9):
        cx = 30 + k * 25 + rng.uniform(-3, 3)
        if i % 3 == 1:
            c.rect(cx - 10, 130 - (k % 2) * 6, cx + 10, 162, wares[k % 3], clip=False)    # bolts of cloth
        elif i % 3 == 2:
            c.cut([(cx - 9, 162), (cx - 12, 140), (cx - 5, 128), (cx + 5, 128), (cx + 12, 140), (cx + 9, 162)], wares[k % 3], clip=False)  # pots
        else:
            for j in range(2):
                c.ellipse(cx + j * 8 - 4, 150 - j * 10, 9, 9, wares[(k + j) % 3], n=10, clip=False)   # fruit
    return c.finish()


def cart():
    c = Card(256, 224, 3230)
    c.line((10, 196), (70, 150), 8, (110, 78, 50), clip=False)
    c.rect(40, 96, 230, 160, (150, 110, 70), clip=False)
    for k in range(3):
        c.rect(46, 100 + k * 20, 224, 116 + k * 20, shade((150, 110, 70), 1.08 - k * 0.06), off=(0.6, 1.0))
    c.cut([(60, 98), (90, 50), (180, 44), (214, 98)], (176, 156, 110), clip=False)     # a load under a cloth
    c.line((70, 80), (200, 70), 3, (110, 90, 60))
    for x in (90, 190):
        c.ellipse(x, 178, 40, 40, (90, 62, 40), n=24, clip=False)
        c.ellipse(x, 178, 30, 30, (150, 120, 84), n=20)
        for a in range(6):
            c.line((x, 178), (x + np.cos(a * np.pi / 3) * 30, 178 + np.sin(a * np.pi / 3) * 30), 4, (90, 62, 40), shadow=False)
        c.ellipse(x, 178, 7, 7, (70, 50, 34), n=10)
    return c.finish()


def barrels():
    c = Card(256, 192, 3240)
    for (x, y, s) in ((40, 30, 1.0), (140, 40, 0.95), (90, 70, 1.05)):
        w, hgt = 80 * s, 120 * s
        c.cut([(x, y + 10), (x + w * 0.1, y), (x + w * 0.9, y), (x + w, y + 10), (x + w * 1.06, y + hgt / 2), (x + w, y + hgt - 10),
               (x + w * 0.9, y + hgt), (x + w * 0.1, y + hgt), (x, y + hgt - 10), (x - w * 0.06, y + hgt / 2)], (160, 110, 70), clip=False)
        for k in (0.18, 0.5, 0.82):
            c.line((x - 2, y + hgt * k), (x + w + 2, y + hgt * k), 6, (80, 66, 56))
        for k in range(1, 4):
            c.line((x + w * k / 4, y + 4), (x + w * k / 4, y + hgt - 4), 2, (130, 88, 56), shadow=False)
    return c.finish()


# ---------------------------------------------------------------- the screens: card, not stone

def ui_card(rim):
    """A template card for frames and buttons (tinted in the game): uneven cut edges, paper grain
    and a soft shadow; `rim` px of lighter card showing round a darker face (a card laid on a
    card), or none. 96 px square, used as a nine-patch with 16 px margins."""
    s = 96
    c = Card(s, s, 3300 + rim)
    c.rect(3, 3, s - 5, s - 6, (255, 255, 255), shadow=True, clip=False, off=(1.5, 2.2), dark=0.55, jitter=0.7)
    if rim:
        c.rect(3 + rim, 3 + rim, s - 5 - rim, s - 6 - rim, (176, 176, 176), shadow=True, off=(0.8, 1.2), dark=0.35, jitter=0.6)
    return c.finish(0.07)


def ui_background():
    """Behind every screen: a dark card table, sheets of dark paper laid over each other."""
    w, h = 640, 480
    rng = np.random.default_rng(3320)
    c = Card(w, h, 3320, bg=(38, 29, 22))
    for k in range(14):
        x, y = rng.uniform(-120, w), rng.uniform(-90, h)
        bw, bh = rng.uniform(160, 380), rng.uniform(110, 260)
        a = rng.uniform(-0.25, 0.25)
        pts = [(-bw / 2, -bh / 2), (bw / 2, -bh / 2), (bw / 2, bh / 2), (-bw / 2, bh / 2)]
        pts = [(x + px * np.cos(a) - py * np.sin(a), y + px * np.sin(a) + py * np.cos(a)) for px, py in pts]
        col = shade((46, 35, 27), rng.uniform(0.82, 1.18))
        c.cut(pts, col, off=(2.5, 3.5), dark=0.45, jitter=1.4)
    return c.finish(0.09).convert("RGB")


def screens():
    ui_card(0).save(OUT / "paper_card.png")
    ui_card(3).save(OUT / "paper_card_rim.png")
    ui_background().save(OUT / "paper_bg.png")


def inn_lehan():
    """The inn's common room, a little paper stage: plank wall and beams, the fire, a window on
    the evening, shelves of bottles, a table with tankards, a lamp hung from a beam."""
    w, h = 280, 226
    rng = np.random.default_rng(3400)
    c = Card(w, h, 3400, bg=(196, 166, 122))
    for x in range(0, w, 26):
        c.rect(x, 0, x + 24, h, shade((196, 166, 122), rng.uniform(0.9, 1.08)), off=(0.8, 1.0))
    c.rect(0, 160, w, h, (120, 84, 52))                                       # the floor
    for k in range(3):
        c.rect(0, 166 + k * 20, w, 168 + k * 20, (96, 66, 40), shadow=False)
    c.rect(0, 0, w, 16, (70, 46, 28))                                         # beams
    for x in (6, 140, 270):
        c.rect(x - 6, 0, x + 6, 160, (80, 54, 32))
    # The fireplace, stone, with the fire in it.
    c.rect(18, 40, 118, 164, (150, 140, 126))
    for r in range(4):
        for k in range(3):
            c.rect(20 + k * 33 - (16 if r % 2 else 0) + 2, 42 + r * 30, 20 + k * 33 - (16 if r % 2 else 0) + 31, 70 + r * 30,
                   shade((150, 140, 126), rng.uniform(0.9, 1.08)), off=(0.6, 0.9))
    c.rect(10, 34, 126, 46, (110, 100, 90))
    c.arch(40, 90, 96, 164, (36, 24, 20))
    for k, (dx, hh, col) in enumerate(((0, 40, (232, 120, 50)), (-10, 26, (240, 170, 70)), (12, 30, (240, 170, 70)), (0, 18, (252, 226, 140)))):
        c.cut([(68 + dx - 12, 162), (68 + dx, 162 - hh), (68 + dx + 12, 162)], col, shadow=False)
    # The window: the evening outside, blue going gold.
    c.rect(168, 34, 232, 100, (90, 60, 36))
    c.rect(174, 40, 226, 94, (120, 150, 190), shadow=False)
    c.rect(174, 74, 226, 94, (226, 170, 100), shadow=False)
    c.line((200, 40), (200, 94), 4, (90, 60, 36), shadow=False)
    c.line((174, 66), (226, 66), 4, (90, 60, 36), shadow=False)
    # Shelves of bottles.
    for y in (112, 138):
        c.rect(244, y, 280, y + 5, (90, 60, 36))
        for k in range(3):
            c.rect(248 + k * 10, y - 16, 254 + k * 10, y, [(80, 110, 70), (120, 60, 50), (70, 80, 120)][k], off=(0.6, 0.8))
    # A table and stools, tankards and a candle.
    c.cut([(140, 150), (240, 150), (232, 160), (148, 160)], (110, 72, 42))
    for x in (152, 226):
        c.rect(x, 158, x + 6, 196, (90, 58, 34))
    for x in (160, 196):
        c.rect(x, 136, x + 12, 150, (210, 200, 180))
        c.rect(x - 1, 133, x + 13, 138, (240, 236, 226))
    c.rect(214, 132, 218, 150, (240, 230, 200))
    c.cut([(213, 132), (216, 124), (219, 132)], (250, 200, 90), shadow=False)
    for x in (126, 246):
        c.rect(x, 176, x + 22, 182, (100, 66, 38))
        c.rect(x + 3, 182, x + 7, 204, (90, 58, 34))
        c.rect(x + 15, 182, x + 19, 204, (90, 58, 34))
    # A lamp hung from the beam.
    c.line((140, 16), (140, 40), 2, (50, 40, 34))
    c.cut([(130, 40), (150, 40), (146, 58), (134, 58)], (230, 180, 90))
    c.rect(128, 38, 152, 42, (60, 50, 40))
    return c.finish(0.06).convert("RGB")


def council_hall():
    """The council's hall behind the three seats: panelled wall, Lehan's banners, and the smoky
    fire at one end. 600 x 142."""
    w, h = 600, 142
    rng = np.random.default_rng(3410)
    c = Card(w, h, 3410, bg=(70, 50, 32))
    for k in range(6):
        x = 12 + k * 98
        c.rect(x, 10, x + 88, 92, (92, 66, 42), off=(1.2, 1.6))
        c.rect(x + 8, 18, x + 80, 84, (82, 58, 36), off=(0.8, 1.0))
    c.rect(0, 0, w, 8, (54, 38, 24))
    for x in (100, 270, 440):   # banners between the seats
        x = x + 64
        c.rect(x, 4, x + 26, 70, (64, 84, 130))
        c.cut([(x, 70), (x + 26, 70), (x + 13, 84)], (64, 84, 130))
        c.ellipse(x + 13, 34, 8, 8, (226, 190, 90), n=10)
    # The fire at the far end, and its smoke.
    c.rect(548, 40, 600, 110, (120, 112, 100))
    c.arch(558, 62, 592, 110, (34, 24, 20))
    for k, (dx, hh, col) in enumerate(((0, 26, (232, 120, 50)), (-6, 16, (240, 170, 70)), (6, 18, (252, 220, 130)))):
        c.cut([(575 + dx - 8, 108), (575 + dx, 108 - hh), (575 + dx + 8, 108)], col, shadow=False)
    for k in range(4):
        c.ellipse(560 + k * 9 - k * k * 3, 30 - k * 8, 14 + k * 3, 8 + k, (110, 104, 100, 150), n=12, shadow=False)
    return c.finish(0.06).convert("RGB")


def council_table():
    """The table in front of the councillors, cut as a separate sheet, scarred with knife marks."""
    w, h = 600, 50
    rng = np.random.default_rng(3420)
    c = Card(w, h, 3420)
    c.rect(-2, 4, w + 2, h + 2, (102, 66, 36), clip=False)
    c.rect(-2, 0, w + 2, 8, (132, 90, 52))
    for k in range(14):
        x = rng.uniform(20, w - 40)
        c.line((x, rng.uniform(14, 40)), (x + rng.uniform(-14, 14), rng.uniform(14, 40)), 1.5, (70, 44, 24), shadow=False)
    for x in (60, 300, 520):   # cups of old wine
        c.rect(x, -14 + 10, x + 10, 6, (150, 40, 40), clip=False)
    return c.finish(0.06)


def lehan():
    for i in range(6):
        house_front(i).save(OUT / f"paper_house_{i}.png")
    inn_front().save(OUT / "paper_inn.png")
    smith_front().save(OUT / "paper_smith.png")
    gate_front().save(OUT / "paper_gate.png")
    council_front(1).save(OUT / "paper_council_door.png")
    council_front(0).save(OUT / "paper_council.png")
    warehouse_front().save(OUT / "paper_warehouse.png")
    tannery_front().save(OUT / "paper_tannery.png")
    card_back().save(OUT / "paper_back.png")
    cobbles().save(OUT / "paper_cobbles.png")
    backdrop().save(OUT / "paper_backdrop.png")
    for i in range(3):
        cloud(i).save(OUT / f"paper_cloud_{i}.png")
    sun().save(OUT / "paper_sun.png")
    well().save(OUT / "paper_well.png")
    for i in range(3):
        stall(i).save(OUT / f"paper_stall_{i}.png")
    cart().save(OUT / "paper_cart.png")
    inn_lehan().save(OUT / "paper_inn_lehan.png")
    council_hall().save(OUT / "paper_council_hall.png")
    council_table().save(OUT / "paper_council_table.png")
    barrels().save(OUT / "paper_barrels.png")


if __name__ == "__main__":
    lehan()
    screens()
    print("wrote paper textures to", OUT)
