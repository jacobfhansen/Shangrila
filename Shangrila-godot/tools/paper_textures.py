#!/usr/bin/env python3
"""Paper-theatre textures: the world as cut and layered card (IDEAS.md, "Papercut everywhere").

Every texture is built from flat pieces of coloured paper, cut by hand (edges a little uneven),
each laid on the last with a soft card shadow, and finished with paper grain. House fronts are
stage flats: transparent around their gables and chimneys, so the sky shows behind them.

Run from the Shangrila-godot folder:  python3 tools/paper_textures.py [lehan] [screens] [oggal] [aubermont] [world] [dungeons] [dungeon_props] [inns_and_shops] [title_and_faces] [places]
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
    c.rect(50, 470, 206, H + 2, (130, 160, 96), shadow=False)
    # Two hills, kept inside the opening (the arch's stone stands in front of the land beyond).
    c.ellipse(100, 470, 46, 18, (112, 146, 84), shadow=False, n=16, a0=np.pi, a1=2 * np.pi)
    c.ellipse(170, 474, 32, 14, (150, 176, 110), shadow=False, n=16, a0=np.pi, a1=2 * np.pi)
    c.cut([(116, 470), (140, 470), (196, H + 2), (60, H + 2)], (196, 176, 136), shadow=False)
    # The fields are cut a little wide and the arch's stone sides laid back over them, so no
    # sliver of sky shows down the sides below the horizon.
    for x0, x1 in ((40, 55), (201, 216)):
        c.rect(x0, 466, x1, H + 2, shade(stone, 0.7), shadow=False)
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


# ---------------------------------------------------------------- Oggal, the Thuug stilt village

STRAW = (200, 172, 112)
REED = [(170, 150, 96), (150, 140, 90), (184, 162, 104), (140, 128, 84)]
BIND = (96, 72, 46)
POST = (70, 56, 40)
MARSH_DARK = (40, 44, 36)
IRON = (54, 58, 64)
BONE = (226, 218, 196)
FIRE = (240, 168, 80)

# A hut's flat is 2 m wide and 4.5 m tall (256 x 576, 128 px to the metre): from the water (0.35 m
# below the boardwalk) to above the thatch. The eaves are 2.3 m over the boardwalk.
HW, HH = 256, 576
EAVE, FLOOR = 237, 531


def _thatch(c, shape, rng):
    """The thatched roof above the eaves, cut round its top: `shape` "s" a whole hipped roof seen
    end on, "l"/"r" the left or right end of a long roof, "m" its middle."""
    top = 40
    if shape == "s":
        outline = [(-10, EAVE + 14), (78, top), (178, top), (266, EAVE + 14)]
    elif shape == "l":
        outline = [(-10, EAVE + 14), (150, top), (266, top), (266, EAVE + 14)]
    elif shape == "r":
        outline = [(-10, EAVE + 14), (-10, top), (106, top), (266, EAVE + 14)]
    else:
        outline = [(-10, EAVE + 14), (-10, top), (266, top), (266, EAVE + 14)]
    # Ragged straw along the top edge.
    pts = []
    for k in range(len(outline) - 1):
        a, b = np.array(outline[k], float), np.array(outline[k + 1], float)
        n = max(1, int(np.linalg.norm(b - a) / 9))
        for j in range(n):
            q = a + (b - a) * (j / n)
            if 0 < k < len(outline) - 1 or j > 0:
                q = q + np.array([0, -rng.uniform(0, 7)])
            pts.append(tuple(q))
    pts.append(outline[-1])
    c.cut(pts, STRAW, clip=False, jitter=1.0)
    # Rows of straw laid on, each a little darker, the ends hanging ragged.
    def x_range(y):
        if shape == "s":
            f = (EAVE + 14 - y) / (EAVE + 14 - top)
            return -10 + 88 * f, 266 - 88 * f
        if shape == "l":
            f = (EAVE + 14 - y) / (EAVE + 14 - top)
            return -10 + 160 * f, 266
        if shape == "r":
            f = (EAVE + 14 - y) / (EAVE + 14 - top)
            return -10, 266 - 160 * f
        return -10, 266
    for r, y in enumerate(range(top + 30, EAVE + 10, 34)):
        x0, x1 = x_range(y - 14)
        col = shade(STRAW, 0.96 - r * 0.03)
        row = [(x0 + 4, y - 18)]
        x = x0 + 4
        while x < x1 - 4:
            row.append((x, y + rng.uniform(-2, 6)))
            x += rng.uniform(7, 12)
            row.append((min(x, x1 - 4), y - rng.uniform(0, 4)))
            x += rng.uniform(3, 6)
        row.append((x1 - 4, y - 18))
        c.cut(row, col, off=(1.0, 1.6), dark=0.25, jitter=0.6)
        for k in range(int((x1 - x0) / 11)):
            xx = x0 + 8 + k * 11 + rng.uniform(-3, 3)
            c.line((xx, y - 14), (xx + rng.uniform(-2, 2), y + 2), 1.4, shade(col, 0.8), shadow=False, jitter=0.2)
    # The eave's lip, the straw ends hanging down over the wall.
    lip = [(-10, EAVE - 6)]
    x = -10
    while x < 266:
        lip.append((x + 4, EAVE + 16 + rng.uniform(-3, 5)))
        x += rng.uniform(8, 13)
        lip.append((x, EAVE + 6))
    lip.append((266, EAVE - 6))
    c.cut(lip, shade(STRAW, 0.8), dark=0.4)
    # The ridge, bound with cord.
    xa, xb = x_range(top + 6)
    c.rect(xa + 6, top - 4, xb - 6, top + 10, shade(STRAW, 0.7))
    for k in range(int((xb - xa) / 26)):
        xx = xa + 16 + k * 26
        c.line((xx, top - 6), (xx, top + 12), 3, BIND, shadow=False)


def _reed_wall(c, x0, x1, rng, top=EAVE, bottom=FLOOR):
    """Woven reed walling: upright bundles side by side, bound across at three heights."""
    x = x0
    k = 0
    while x < x1:
        w = rng.uniform(10, 16)
        col = shade(REED[k % len(REED)], rng.uniform(0.92, 1.06))
        c.cut([(x, top - 2), (x + w, top - 2), (x + w + rng.uniform(-1, 1), bottom + 2), (x + rng.uniform(-1, 1), bottom + 2)],
              col, off=(0.8, 0.6), dark=0.25, jitter=0.4)
        x += w - 1
        k += 1
    for y in (top + 40, (top + bottom) / 2 + 10, bottom - 40):
        c.line((x0, y + rng.uniform(-2, 2)), (x1, y + rng.uniform(-2, 2)), 7, BIND, jitter=0.6)


def _stilts(c, rng):
    """Below the floor: the stilts the hut stands on, the water showing between them."""
    c.rect(-4, FLOOR - 4, 260, FLOOR + 10, shade(POST, 1.2), clip=False)     # the floor's edge
    for x in (14, 124, 232):
        c.rect(x, FLOOR, x + 12, HH + 2, POST, clip=False)
    c.line((20, FLOOR + 8), (130, HH - 4), 5, shade(POST, 0.9), clip=False)


def _tape(c, a, b, rng, width=16):
    """A strip of masking tape from a to b (final px), a little see-through, its ends torn."""
    a, b = np.array(a, float), np.array(b, float)
    d = (b - a) / (np.linalg.norm(b - a) + 1e-9)
    n = np.array([-d[1], d[0]]) * width / 2
    pts = [a + n, b + n]
    for k in range(1, 5):   # the torn end at b
        pts.append(b + n - 2 * n * k / 5 + d * rng.uniform(-3, 3))
    pts += [b - n, a - n]
    for k in range(1, 5):   # and at a
        pts.append(a - n + 2 * n * k / 5 + d * rng.uniform(-3, 3))
    poly = [tuple(q * SS) for q in pts]
    layer = Image.new("RGBA", c.img.size, (0, 0, 0, 0))
    ImageDraw.Draw(layer).polygon([(x + 0.8 * SS, y + 1.2 * SS) for x, y in poly], fill=(30, 20, 10, 50))
    layer = layer.filter(ImageFilter.GaussianBlur(1.0 * SS))
    ImageDraw.Draw(layer).polygon(poly, fill=(232, 216, 168, 215))
    shine = [tuple((a + n * 0.4) * SS), tuple((b + n * 0.4) * SS)]
    ImageDraw.Draw(layer).line(shine, fill=(255, 252, 236, 90), width=int(2 * SS))
    c.img = Image.alpha_composite(c.img, layer)


def _staple(c, x, y, ang, rng):
    """A staple shot in a little crooked: two dark holes and the silver bar between."""
    d = np.array([np.cos(ang), np.sin(ang)]) * 9
    p, q = np.array([x, y]) - d, np.array([x, y]) + d
    c.line(tuple(p), tuple(q), 3.0, (196, 198, 204), off=(0.8, 1.0), dark=0.5, jitter=0.1)
    c.line(tuple(p + [0, -0.7]), tuple(q + [0, -0.7]), 0.8, (240, 242, 246), shadow=False, jitter=0.05)
    for e in (p, q):
        c.ellipse(e[0], e[1], 1.4, 1.4, (60, 60, 64), n=6, shadow=False, jitter=0.05)


def _hut(shape, seed, decor):
    """A hut wall's flat: reed walling on stilts, up to the eaves; the roof is a separate folded
    card in the game (roof_sheet, gable). A soft shadow lies along the top, under the eaves.
    `shape` only varies the seed now (it was the cut of the thatch)."""
    rng = np.random.default_rng(seed)
    c = Card(HW, HH, seed)
    _stilts(c, rng)
    _reed_wall(c, -4, 260, rng, top=EAVE - 30)
    decor(c, rng)
    layer = Image.new("RGBA", c.img.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    for k in range(0, 40):   # the shadow under the eaves
        d.line([(0, (EAVE + k) * SS), (HW * SS, (EAVE + k) * SS)], fill=(20, 14, 8, int(130 * (1 - k / 40))), width=SS)
    a = np.array(layer, float)
    a[..., 3] *= np.array(c.img, float)[..., 3] / 255.0
    c.img = Image.alpha_composite(c.img, Image.fromarray(a.astype(np.uint8), "RGBA"))
    a = np.array(c.img)
    a[:EAVE * SS, :, 3] = 0   # nothing above the eaves: the roof meets the wall there
    c.img = Image.fromarray(a, "RGBA")
    return c.finish()


def roof_sheet(i):
    """One side of a hut's roof: a sheet of thatch, the ridge along the top, the eave ragged along
    the bottom, laid on at 45 degrees in the game, two to a hut and stapled together over the
    ridge. The staples are drawn half on each sheet, right at the top edge, so that the two
    sheets' halves meet over the ridge. 640 x 320 (6.6 m by 3.2 m of slope)."""
    w, h = 640, 320
    rng = np.random.default_rng(3520 + i)
    c = Card(w, h, 3520 + i)
    out = [(-4, -4), (w + 4, -4)]
    y = h - 22
    x = w + 4
    while x > -4:   # the eave, straw ends hanging ragged
        out.append((x, y + rng.uniform(0, 16)))
        x -= rng.uniform(6, 11)
        out.append((x, y - rng.uniform(0, 4)))
        x -= rng.uniform(3, 6)
    c.cut(out, STRAW, clip=False, jitter=0.6)
    for r, yy in enumerate(range(36, h - 20, 34)):
        col = shade(STRAW, 0.97 - (r % 2) * 0.05)
        row = [(-4, yy - 22)]
        x = -4
        while x < w + 4:
            row.append((x, yy + rng.uniform(-2, 6)))
            x += rng.uniform(7, 12)
            row.append((x, yy - rng.uniform(0, 4)))
            x += rng.uniform(3, 6)
        row.append((w + 4, yy - 22))
        c.cut(row, col, off=(1.0, 1.6), dark=0.25, jitter=0.6)
        for k in range(w // 11):
            xx = 6 + k * 11 + rng.uniform(-3, 3)
            c.line((xx, yy - 16), (xx + rng.uniform(-2, 2), yy + 2), 1.4, shade(col, 0.8), shadow=False, jitter=0.2)
    c.rect(-4, -4, w + 4, 8, shade(STRAW, 0.72), shadow=False)   # the fold at the ridge
    # Staples over the ridge, every so often, none quite straight.
    x = rng.uniform(20, 40)
    while x < w - 10:
        t = rng.uniform(-2.5, 2.5)
        c.line((x, -6), (x + t, 13), 3.4, (196, 198, 204), off=(0.8, 1.2), dark=0.5, jitter=0.1)
        c.line((x - 0.8, -6), (x - 0.8 + t, 13), 1.0, (240, 242, 246), shadow=False, jitter=0.05)
        c.ellipse(x + t, 14, 1.6, 1.6, (60, 60, 64), n=6, shadow=False, jitter=0.05)
        x += rng.uniform(48, 90)
    # Now and then a strip of tape too, where the staples weren't enough.
    for k in range(int(rng.integers(1, 3))):
        x = rng.uniform(60, w - 60)
        _tape(c, (x, -6), (x + rng.uniform(-8, 8), rng.uniform(34, 50)), rng)
    return c.finish()


def gable():
    """A hut's gable end: a triangle of reed walling (512 x 256, 4 m wide, 2 m high), with tape
    along its foot where it was stuck to the wall."""
    w, h = 512, 256
    rng = np.random.default_rng(3530)
    c = Card(w, h, 3530)
    c.cut([(0, h), (w / 2, 0), (w, h)], REED[0], clip=False, shadow=False)
    x = 0
    k = 0
    while x < w:
        bw = rng.uniform(10, 16)
        c.cut([(x, 0), (x + bw, 0), (x + bw, h + 2), (x, h + 2)], shade(REED[k % len(REED)], rng.uniform(0.85, 0.98)), off=(0.8, 0.6), dark=0.25, jitter=0.4)
        x += bw - 1
        k += 1
    c.line((0, h - 70), (w, h - 70), 7, BIND)
    c.ellipse(w / 2, h * 0.55, 18, 18, MARSH_DARK, n=16)                  # a smoke hole
    a = np.array(c.img)
    yy, xx = np.mgrid[0:h * SS, 0:w * SS]
    a[..., 3] = np.where(yy >= np.abs(xx - w * SS / 2) * (h / (w / 2)) , a[..., 3], 0)   # cut to the triangle
    c.img = Image.fromarray(a, "RGBA")
    for x0 in (60, 300):
        _tape(c, (x0, h - 8), (x0 + rng.uniform(80, 140), h - 6 + rng.uniform(-3, 3)), rng)
    return c.finish()



def _mat_window(c, x, y, rng, lit=False):
    c.rect(x - 6, y - 6, x + 56, y + 50, BIND)
    c.rect(x, y, x + 50, y + 44, FIRE if lit else MARSH_DARK, shadow=False)
    c.rect(x - 4, y - 8, x + 54, y + 12 + rng.uniform(0, 8), shade(REED[1], 0.85))   # a mat, rolled half up
    c.line((x - 4, y + 14), (x + 54, y + 14), 6, shade(REED[1], 0.7))


def _net(c, x0, y0, x1, y1):
    c.line((x0, y0), (x1, y0), 3, POST)
    for k in range(7):
        x = x0 + (x1 - x0) * k / 6
        c.line((x, y0), (x + (k - 3) * 2, y1), 1.2, (60, 56, 44), shadow=False)
    for j in range(1, 5):
        y = y0 + (y1 - y0) * j / 5
        c.line((x0 + j * 2, y), (x1 - j * 2, y), 1.2, (60, 56, 44), shadow=False)
    c.ellipse((x0 + x1) / 2, y1, 4, 4, (200, 180, 120), n=8)   # a float


def _fish_string(c, x, y, n, rng):
    c.line((x, y - 10), (x, y + n * 26), 2, (90, 80, 60), shadow=False)
    for k in range(n):
        fy = y + k * 26
        col = shade((176, 166, 140), rng.uniform(0.85, 1.05))
        c.cut([(x, fy), (x + 7, fy + 6), (x + 5, fy + 18), (x, fy + 22), (x - 5, fy + 18), (x - 7, fy + 6)], col, off=(1, 1.2))
        c.cut([(x, fy + 20), (x + 6, fy + 26), (x - 6, fy + 26)], shade(col, 0.85), shadow=False)


def _plain_decor(kind):
    def d(c, rng):
        if kind == 0:
            _mat_window(c, 100, EAVE + 60, rng)
        elif kind == 1:
            _net(c, 40, EAVE + 50, 180, EAVE + 170)
        elif kind == 2:
            _fish_string(c, 70, EAVE + 40, 4, rng)
            _fish_string(c, 190, EAVE + 50, 3, rng)
        elif kind == 3:
            _mat_window(c, 30, EAVE + 70, rng, lit=True)
            c.ellipse(190, EAVE + 100, 22, 22, BONE, n=16)        # a shell, hung as a charm
            for a in range(5):
                c.line((190, EAVE + 120), (174 + a * 8, EAVE + 80), 2, shade(BONE, 0.8), shadow=False)
    return d


def _door(c, x0, x1, inner, rng):
    c.rect(x0 - 10, EAVE + 34, x1 + 10, FLOOR + 2, BIND)
    c.rect(x0, EAVE + 44, x1, FLOOR + 2, inner, shadow=False)


def trader_hut():
    def d(c, rng):
        c.rect(20, EAVE + 40, 236, FLOOR - 70, MARSH_DARK)                    # the open front
        c.cut([(6, EAVE + 50), (250, EAVE + 50), (264, EAVE + 14), (-8, EAVE + 14)], (122, 92, 62))   # a hide awning
        for k in range(6):
            c.cut([(6 + k * 41, EAVE + 50), (47 + k * 41, EAVE + 50), (26 + k * 41, EAVE + 62)], (110, 82, 56), off=(0.8, 1))
        # Dark iron for sale, hung up: blades, a pot, rings.
        for k, x in enumerate((44, 80, 116)):
            c.cut([(x, EAVE + 70), (x + 8, EAVE + 70), (x + 6, EAVE + 150), (x + 2, EAVE + 160), (x - 2, EAVE + 150)], IRON)
            c.rect(x - 4, EAVE + 66, x + 12, EAVE + 74, BIND, shadow=False)
        c.ellipse(170, EAVE + 120, 30, 24, IRON, n=20)
        c.rect(150, EAVE + 92, 190, EAVE + 100, IRON)
        for k in range(3):
            c.ellipse(212, EAVE + 80 + k * 30, 10, 10, IRON, n=14)
            c.ellipse(212, EAVE + 80 + k * 30, 5, 5, MARSH_DARK, n=10, shadow=False)
        # The counter, with fish laid on it.
        c.rect(10, FLOOR - 78, 246, FLOOR - 64, shade(POST, 1.3))
        c.rect(16, FLOOR - 64, 240, FLOOR + 2, shade(REED[0], 0.9))
        for y in (FLOOR - 40, FLOOR - 14):
            c.line((16, y), (240, y), 5, BIND)
        for k in range(4):
            x = 40 + k * 50
            c.cut([(x, FLOOR - 82), (x + 30, FLOOR - 88), (x + 40, FLOOR - 82), (x + 30, FLOOR - 78)], (176, 170, 150), off=(0.8, 1))
    return _hut("m", 3410, d)


def guest_hut():
    def d(c, rng):
        _door(c, 84, 172, FIRE, rng)
        c.ellipse(128, FLOOR - 40, 26, 14, (250, 210, 120), shadow=False)    # the fire pit's glow
        c.rect(78, EAVE + 36, 178, EAVE + 80 + rng.uniform(0, 6), shade(REED[2], 0.85))   # the mat, rolled up
        c.line((78, EAVE + 80), (178, EAVE + 80), 6, BIND)
        for x in (40, 216):                                                   # lanterns either side
            c.line((x, EAVE + 30), (x, EAVE + 70), 2, (60, 50, 36), shadow=False)
            c.cut([(x - 12, EAVE + 70), (x + 12, EAVE + 70), (x + 16, EAVE + 100), (x + 10, EAVE + 124), (x - 10, EAVE + 124), (x - 16, EAVE + 100)], (248, 196, 110))
            c.rect(x - 12, EAVE + 66, x + 12, EAVE + 72, BIND, shadow=False)
            c.rect(x - 10, EAVE + 122, x + 10, EAVE + 128, BIND, shadow=False)
        c.ellipse(128, EAVE + 26, 16, 12, BONE, n=16)                         # a carved shell over the door
        for a in range(5):
            c.line((128, EAVE + 36), (116 + a * 6, EAVE + 17), 2, shade(BONE, 0.78), shadow=False)
    return _hut("m", 3420, d)


def door_hut():
    def d(c, rng):
        _door(c, 92, 166, MARSH_DARK, rng)
        c.cut([(92, EAVE + 44), (166, EAVE + 44), (160, FLOOR - 20), (140, FLOOR + 2), (100, FLOOR - 10)], (132, 98, 66))   # a hide curtain
        c.line((128, EAVE + 50), (124, FLOOR - 10), 2, shade((132, 98, 66), 0.75), shadow=False)
        _net(c, 8, EAVE + 50, 70, EAVE + 190)
        _fish_string(c, 210, EAVE + 50, 4, rng)
    return _hut("m", 3430, d)


def elder_hut():
    def d(c, rng):
        _door(c, 80, 176, MARSH_DARK, rng)
        c.cut([(80, EAVE + 44), (176, EAVE + 44), (172, FLOOR + 2), (84, FLOOR + 2)], (74, 60, 70))   # a dark woven hanging
        for k in range(5):
            c.line((84, EAVE + 70 + k * 40), (172, EAVE + 70 + k * 40), 4, (130, 100, 70), shadow=False)
        for x in (52, 190):                                                   # carved posts
            c.rect(x, EAVE - 10, x + 16, FLOOR + 2, shade(POST, 1.1))
            for k in range(4):
                c.ellipse(x + 8, EAVE + 30 + k * 66, 11, 9, shade(POST, 1.5), n=10)
                c.ellipse(x + 8, EAVE + 30 + k * 66, 4, 4, MARSH_DARK, n=8, shadow=False)
        c.ellipse(128, EAVE + 38, 30, 27, BONE, n=24)                         # a great shell disc
        c.ellipse(128, EAVE + 38, 20, 16, shade(BONE, 0.85), n=20, shadow=False)
        c.ellipse(128, EAVE + 38, 7, 6, (120, 100, 70), n=10, shadow=False)
        for k, x in enumerate((20, 34, 222, 236)):                            # bone charms on cords
            c.line((x, EAVE + 10), (x, EAVE + 60 + k % 2 * 14), 1.5, (80, 70, 50), shadow=False)
            c.cut([(x - 3, EAVE + 60 + k % 2 * 14), (x + 3, EAVE + 60 + k % 2 * 14), (x + 2, EAVE + 90 + k % 2 * 14), (x - 2, EAVE + 90 + k % 2 * 14)], BONE)
    return _hut("m", 3440, d)


def marsh_water():
    """Black marsh water as paper: a dark sheet with slivers of lighter paper for ripples and a few
    lily pads, tiling."""
    w = 256
    rng = np.random.default_rng(3450)
    c = Card(w, w, 3450, bg=(66, 82, 74))
    for k in range(26):
        x, y = rng.uniform(0, w), rng.uniform(0, w)
        ln = rng.uniform(16, 44)
        col = shade((104, 124, 112), rng.uniform(0.9, 1.15)) if k % 3 else (52, 64, 58)
        for ox in (-w, 0, w):
            for oy in (-w, 0, w):
                xx, yy = x + ox, y + oy
                c.cut([(xx, yy), (xx + ln / 2, yy - 2.5), (xx + ln, yy), (xx + ln / 2, yy - 0.5)], col, shadow=False, jitter=0.3)
    for k in range(3):
        x, y = rng.uniform(20, w - 20), rng.uniform(20, w - 20)
        r = rng.uniform(7, 11)
        a = rng.uniform(0, 6)
        c.ellipse(x, y, r, r * 0.6, (78, 104, 66), n=14, a0=a, a1=a + 5.6, off=(1, 1.4))
    return c.finish(0.05).convert("RGB")


def boardwalk():
    """Planks across the boardwalk, dark gaps between, nails at the ends; tiling."""
    w = 256
    rng = np.random.default_rng(3460)
    c = Card(w, w, 3460, bg=(42, 36, 28))
    for k in range(4):
        y0 = k * 64 + 3
        col = shade((150, 120, 84), rng.uniform(0.85, 1.08))
        c.rect(-6, y0, w + 6, y0 + 57, col, off=(1, 1.6), jitter=0.8)
        for j in range(3):
            yy = y0 + 12 + j * 15 + rng.uniform(-3, 3)
            x0 = rng.uniform(0, 120)
            c.line((x0, yy), (x0 + rng.uniform(60, 130), yy + rng.uniform(-2, 2)), 2, shade(col, 0.86), shadow=False)
        for x in (12, w - 12):
            for yy in (y0 + 12, y0 + 44):
                c.ellipse(x, yy, 2.5, 2.5, (60, 52, 44), n=6, shadow=False)
    return c.finish(0.06).convert("RGB")


def marsh_backdrop():
    """The marsh beyond the village, as layers of flats in the mist: far grey hills, reed beds, dead
    trees, another village's stilt huts far off. 2048 px around (it wraps), 512 high."""
    w, h = 2048, 512
    rng = np.random.default_rng(3470)
    c = Card(w, h, 3470)

    def band(base, amp, col, seed, step=48, spiky=False):
        r = np.random.default_rng(seed)
        ys = [base + r.uniform(-amp, amp) for _ in range(w // step)]
        pts = [(0, h + 2)]
        for k in range(w // step + 1):
            pts.append((k * step, ys[k % len(ys)]))
            if spiky and k < w // step:
                for j in range(1, 6):
                    pts.append((k * step + j * step / 6, ys[k % len(ys)] - r.uniform(4, 22) * (j % 2)))
        pts.append((w, h + 2))
        c.cut(pts, col, clip=False, jitter=1.0, off=(2, 3), dark=0.2)
    band(300, 50, (186, 196, 188), 11, step=96)      # far hills in the mist
    # Dead trees standing in the water, far off.
    for k in range(9):
        x = rng.uniform(0, w)
        base = rng.uniform(380, 410)
        ht = rng.uniform(90, 170)
        col = (150, 152, 140)
        c.line((x, base), (x + rng.uniform(-8, 8), base - ht), 7, col, clip=False)
        for j in range(4):
            y = base - ht * rng.uniform(0.45, 0.95)
            d = rng.choice([-1, 1])
            c.line((x, y), (x + d * rng.uniform(20, 46), y - rng.uniform(16, 40)), 3, col, clip=False)
    band(370, 16, (164, 176, 156), 12, spiky=True)   # reed beds
    # Another stilt village far off across the water.
    for k, x in enumerate((420, 470, 1330, 1720)):
        col = (130, 136, 124)
        for sx in (4, 40):
            c.rect(x + sx, 360, x + sx + 4, 400, col, clip=False)
        c.rect(x, 334, x + 48, 362, col, clip=False)
        c.cut([(x - 10, 338), (x + 24, 306), (x + 58, 338)], shade(col, 0.92), clip=False)
    # Mist lying low over the water.
    for k in range(6):
        x = rng.uniform(0, w)
        y = rng.uniform(372, 404)
        lw = rng.uniform(240, 460)
        c.cut([(x, y), (x + lw * 0.2, y - 9), (x + lw * 0.8, y - 7), (x + lw, y), (x + lw * 0.7, y + 6), (x + lw * 0.2, y + 6)],
              (214, 220, 212), shadow=False, jitter=1.5)
    band(420, 14, (112, 128, 94), 13, spiky=True)    # the near reed beds, darker
    band(470, 6, (86, 100, 86), 14)                  # the water's edge
    return c.finish(0.04)


def reeds(i):
    rng = np.random.default_rng(3480 + i)
    c = Card(256, 384, 3480 + i)
    cols = [(118, 132, 70), (140, 146, 80), (100, 116, 60), (160, 150, 90)]
    for k in range(22):
        x = rng.uniform(30, 226)
        ht = rng.uniform(170, 360)
        lean = rng.uniform(-40, 40)
        wd = rng.uniform(5, 9)
        col = shade(cols[k % 4], rng.uniform(0.9, 1.08))
        c.cut([(x - wd / 2, 386), (x + wd / 2, 386), (x + lean + 1, 384 - ht), (x + lean - 1, 384 - ht + 4)], col, clip=False, off=(1, 1.2), dark=0.2, jitter=0.3)
        if k % 4 == 0:   # a cattail
            tx, ty = x + lean * 0.8, 384 - ht * 0.8
            c.cut([(tx - 6, ty), (tx + 6, ty), (tx + 7, ty + 34), (tx - 5, ty + 34)], (104, 70, 44), clip=False, off=(1, 1.4))
    return c.finish(0.05)


def boat():
    c = Card(384, 160, 3490)
    c.line((300, 20), (220, 150), 5, (110, 86, 56), clip=False)                           # a pole, leaning
    c.cut([(10, 70), (60, 104), (330, 104), (376, 66), (330, 84), (60, 84)], (66, 50, 36), clip=False)   # the hull
    c.cut([(20, 74), (62, 98), (326, 98), (366, 70), (326, 90), (62, 90)], (96, 74, 50))
    for k in range(5):
        c.line((70 + k * 60, 88), (70 + k * 60, 102), 3, (60, 46, 32), shadow=False)
    c.cut([(0, 104), (384, 104), (384, 114), (0, 114)], (80, 100, 90), clip=False, shadow=False, jitter=1.2)   # its reflection
    return c.finish(0.05)


def rack():
    rng = np.random.default_rng(3500)
    c = Card(256, 288, 3500)
    for x in (24, 220):
        c.rect(x, 30, x + 12, 288, POST, clip=False)
    c.rect(10, 40, 246, 50, shade(POST, 1.2), clip=False)
    c.rect(10, 120, 246, 128, shade(POST, 1.2), clip=False)
    for row, y in enumerate((50, 128)):
        for k in range(7):
            _fish_string(c, 48 + k * 27, y + 6, 2 - row, rng)
    return c.finish()


def way_frame():
    """Where the causeway leaves the village: two tall posts with a crossbar, bones and shells hung
    on cords, and rags of cloth."""
    rng = np.random.default_rng(3510)
    c = Card(320, 420, 3510)
    for x in (40, 266):
        c.rect(x, 20, x + 16, 420, (58, 48, 36), clip=False)
        c.cut([(x - 4, 20), (x + 8, 4), (x + 20, 20)], (58, 48, 36), clip=False)
    c.rect(16, 50, 304, 64, (64, 52, 38), clip=False)
    for k in range(9):
        x = 64 + k * 24
        ln = rng.uniform(30, 90)
        c.line((x, 62), (x, 62 + ln), 1.5, (80, 70, 50), shadow=False)
        if k % 3 == 0:
            c.ellipse(x, 70 + ln, 9, 8, BONE, n=12)
        elif k % 3 == 1:
            c.cut([(x - 3, 62 + ln), (x + 3, 62 + ln), (x + 2, 90 + ln), (x - 2, 90 + ln)], BONE)
        else:
            c.cut([(x - 6, 62 + ln * 0.4), (x + 6, 62 + ln * 0.4), (x + 8, 62 + ln), (x - 2, 66 + ln)], [(150, 60, 50), (70, 96, 120), (180, 150, 80)][k % 3 + (k // 3) % 2 - 1] if k else (150, 60, 50))
    return c.finish()


def oggal():
    _hut("s", 3400, _plain_decor(0)).save(OUT / "paper_hut_s.png")
    _hut("l", 3401, _plain_decor(1)).save(OUT / "paper_hut_l.png")
    _hut("m", 3402, _plain_decor(2)).save(OUT / "paper_hut_m.png")
    _hut("m", 3403, _plain_decor(3)).save(OUT / "paper_hut_m2.png")
    _hut("r", 3404, _plain_decor(1)).save(OUT / "paper_hut_r.png")
    trader_hut().save(OUT / "paper_hut_trader.png")
    guest_hut().save(OUT / "paper_hut_guest.png")
    door_hut().save(OUT / "paper_hut_door.png")
    elder_hut().save(OUT / "paper_hut_elder.png")
    marsh_water().save(OUT / "paper_marsh_water.png")
    boardwalk().save(OUT / "paper_boardwalk.png")
    marsh_backdrop().save(OUT / "paper_marsh_backdrop.png")
    for i in range(2):
        reeds(i).save(OUT / f"paper_reeds_{i}.png")
    for i in range(2):
        roof_sheet(i).save(OUT / f"paper_roof_{i}.png")
    gable().save(OUT / "paper_gable.png")
    boat().save(OUT / "paper_boat.png")
    rack().save(OUT / "paper_rack.png")
    way_frame().save(OUT / "paper_wayframe.png")


# ---------------------------------------------------------------- Aubermont, soot and stone

A_MORTAR = (30, 29, 33)
A_STONE = (64, 64, 72)
A_GRAND = (106, 104, 110)
A_BLACK = (44, 42, 48)
A_TIMBER = (42, 32, 28)
A_PLASTER = (92, 86, 80)
A_PANE = (24, 26, 34)
A_LIT = (246, 192, 104)
A_DOOR = (82, 54, 40)
A_IRON = (28, 28, 32)
A_BRASS = (196, 160, 90)
A_PLANK = (58, 46, 40)

# Every Aubermont texture is a 256 px square laid on one storey's face (2 m wide; 2.3 m for the
# ground floor, 1.9 m above), so it is drawn whole, edge to edge, without a cut-out.


def _a_card(seed, base=A_STONE, mortar=A_MORTAR, rows=6, cols=3):
    """A sheet of soot-dark stone: blocks of card laid in courses on darker paper."""
    rng = np.random.default_rng(seed)
    c = Card(256, 256, seed, bg=mortar)
    bh = 256 / rows
    for r in range(rows + 1):
        off = (r % 2) * (256 / cols / 2)
        for k in range(-1, cols + 1):
            x = k * 256 / cols + off
            c.rect(x + 3, r * bh + 3, x + 256 / cols - 3, (r + 1) * bh - 3, shade(base, rng.uniform(0.82, 1.12)), off=(1.0, 1.4), dark=0.4)
    return c, rng


def _a_planks(seed, base=A_PLANK):
    rng = np.random.default_rng(seed)
    c = Card(256, 256, seed, bg=(22, 18, 16))
    for k in range(8):
        x = k * 32
        c.rect(x + 2, -4, x + 30, 260, shade(base, rng.uniform(0.8, 1.15)), off=(1, 1.2), jitter=0.6)
        c.ellipse(x + 16, 20, 2, 2, (20, 18, 16), n=6, shadow=False)
        c.ellipse(x + 16, 236, 2, 2, (20, 18, 16), n=6, shadow=False)
    return c, rng


def _pointed(x0, y0, x1, y1, n=8):
    """The outline of a pointed (gothic) arch from (x0, y1) round to (x1, y1), its point at y0."""
    w = x1 - x0
    spring = y0 + w * 0.75
    pts = [(x0, y1), (x0, spring)]
    for i in range(1, n + 1):   # the left curve up to the point
        a = np.pi - (np.pi / 3) * i / n
        pts.append((x1 + np.cos(a) * w, spring - np.sin(a) * w * 0.87))
    for i in range(n + 1):
        a = np.pi / 3 - (np.pi / 3) * i / n
        pts.append((x0 + np.cos(a) * w, spring - np.sin(a) * w * 0.87))
    pts.append((x1, y1))
    return pts


def _a_window(c, x0, y0, x1, y1, lit, frame=A_TIMBER, bars=True):
    c.cut(_pointed(x0 - 6, y0 - 6, x1 + 6, y1 + 6), frame)
    c.cut(_pointed(x0, y0, x1, y1), A_LIT if lit else A_PANE, shadow=False)
    if bars:
        mid = (x0 + x1) / 2
        c.line((mid, y0 + (x1 - x0) * 0.3), (mid, y1), 3, frame, shadow=False)
        for k in range(1, 4):
            y = y0 + (y1 - y0) * (0.25 + k * 0.2)
            c.line((x0, y), (x1, y), 2.5, frame, shadow=False)
    c.rect(x0 - 10, y1 + 4, x1 + 10, y1 + 12, shade(A_STONE, 1.2))


def _a_door(c, x0, y0, x1, y1=258, col=A_DOOR, studs=False):
    c.cut(_pointed(x0 - 8, y0 - 8, x1 + 8, y1), shade(A_STONE, 0.7))
    c.cut(_pointed(x0, y0, x1, y1), col)
    for k in range(1, 4):
        x = x0 + (x1 - x0) * k / 4
        c.line((x, y0 + (x1 - x0) * 0.5), (x, y1), 2, shade(col, 0.7), shadow=False)
    if studs:
        for r in range(5):
            for k in range(3):
                c.ellipse(x0 + (x1 - x0) * (k + 0.5) / 3, y0 + 70 + r * 32, 3, 3, shade(col, 1.6), n=6, shadow=False)
    else:
        c.ellipse(x1 - 12, (y0 + y1) / 2 + 20, 4, 4, A_BRASS, n=8)


def _a_board(c, x0, y0, x1, y1, draw):
    c.line((x0 + 12, y0 - 20), (x0 + 12, y0), 2, A_IRON)
    c.line((x1 - 12, y0 - 20), (x1 - 12, y0), 2, A_IRON)
    c.rect(x0, y0, x1, y1, (60, 44, 32))
    c.rect(x0 + 4, y0 + 4, x1 - 4, y1 - 4, (38, 28, 22), shadow=False)
    draw(c)


def _a_bars(c, x0, y0, x1, y1, n=9):
    for k in range(n):
        x = x0 + (x1 - x0) * (k + 0.5) / n
        c.line((x, y0 + 14), (x, y1), 5, A_IRON)
        c.cut([(x - 5, y0 + 16), (x, y0), (x + 5, y0 + 16)], A_IRON)
    for y in (y0 + 40, (y0 + y1) / 2 + 20, y1 - 20):
        c.line((x0, y), (x1, y), 5, A_IRON)


def _a_shield(c, x, y, draw):
    c.cut([(x - 22, y - 26), (x + 22, y - 26), (x + 22, y), (x, y + 26), (x - 22, y)], (40, 38, 42))
    c.cut([(x - 17, y - 21), (x + 17, y - 21), (x + 17, y - 2), (x, y + 20), (x - 17, y - 2)], (150, 142, 128))
    draw(c, x, y)


def aub_low(i):
    c, rng = _a_card(4000 + i)
    left = i % 2 == 0
    if i in (0, 2):
        _a_door(c, 22 if left else 150, 70, 104 if left else 232)
        _a_window(c, 150 if left else 30, 80, 226 if left else 106, 190, lit=i == 0)
    else:
        c.rect(14, 76, 242, 200, A_TIMBER)
        for k in range(4):
            _a_window(c, 26 + k * 56, 92, 66 + k * 56, 188, lit=(k + i) % 3 == 0, bars=False)
    return c.finish(0.05).convert("RGB")


def aub_up(i):
    rng = np.random.default_rng(4010 + i)
    c = Card(256, 256, 4010 + i, bg=A_PLASTER)
    c.rect(-4, -4, 260, 260, shade(A_PLASTER, rng.uniform(0.9, 1.05)), shadow=False)
    for x in (4, 126, 248):
        c.rect(x - 6, -4, x + 6, 260, A_TIMBER)
    c.rect(-4, -4, 260, 10, A_TIMBER)
    c.rect(-4, 244, 260, 260, A_TIMBER)
    for (x0, x1) in ((12, 120), (136, 244)):
        c.line((x0, 240), (x0 + 30, 200), 7, A_TIMBER)
        c.line((x1, 240), (x1 - 30, 200), 7, A_TIMBER)
    lit = [(1, 0), (0, 0), (0, 1), (0, 0)][i]   # most of the city keeps its shutters dark
    for k, x in enumerate((36, 160)):
        _a_window(c, x, 30, x + 60, 196, lit=bool(lit[k]))
    return c.finish(0.05).convert("RGB")


def aub_gate():
    c, rng = _a_card(4020)
    c.cut(_pointed(30, 30, 226, 262), shade(A_STONE, 0.6))
    c.cut(_pointed(44, 46, 212, 262), (150, 154, 160))                    # the road beyond, in the mist
    c.cut([(44, 200), (212, 200), (212, 262), (44, 262)], (110, 108, 104), shadow=False)
    for k in range(7):                                                      # the portcullis, raised
        x = 60 + k * 23
        c.line((x, 60), (x, 110), 4, A_IRON)
        c.cut([(x - 4, 108), (x, 120), (x + 4, 108)], A_IRON, shadow=False)
    c.line((50, 80), (206, 80), 4, A_IRON)
    return c.finish(0.05).convert("RGB")


def aub_arch():
    c, rng = _a_card(4021)
    c.cut(_pointed(36, 36, 220, 262), shade(A_STONE, 0.6))
    c.cut(_pointed(50, 52, 206, 262), (14, 14, 16))
    return c.finish(0.05).convert("RGB")


def aub_docks_arch():
    c, rng = _a_card(4022)
    c.cut(_pointed(36, 36, 220, 262), shade(A_STONE, 0.6))
    c.cut(_pointed(50, 52, 206, 262), (150, 160, 166))                    # the sky over the harbour
    c.cut([(50, 150), (206, 150), (206, 262), (50, 262)], (60, 82, 92), shadow=False)   # the sea
    c.cut([(70, 150), (190, 150), (176, 138), (84, 138)], (40, 34, 30), shadow=False)    # a hull
    for x, t in ((100, 70), (150, 84)):
        c.line((x, 138), (x, t), 3, (40, 34, 30), shadow=False)
        c.line((x - 20, t + 20), (x + 20, t + 20), 2, (40, 34, 30), shadow=False)
    for k in range(6):                                                      # the steps down
        y = 180 + k * 14
        c.rect(50, y, 206, y + 8, shade(A_STONE, 1.3 - k * 0.07), off=(0.6, 1))
    _a_board(c, 98, 10, 158, 34, lambda c: (c.line((128, 14), (128, 30), 3, A_BRASS, shadow=False),
             c.line((120, 18), (136, 18), 2, A_BRASS, shadow=False), c.ellipse(128, 27, 7, 4, A_BRASS, n=8, a0=0, a1=np.pi, shadow=False)))
    return c.finish(0.05).convert("RGB")


def aub_inn():
    c, rng = _a_card(4023)
    _a_door(c, 20, 70, 100)
    _a_window(c, 150, 80, 228, 190, lit=True)
    c.line((150, 30), (236, 30), 4, A_IRON)                                 # the lamp it is named for
    c.line((200, 30), (200, 44), 2, A_IRON, shadow=False)
    c.cut([(190, 44), (210, 44), (206, 70), (194, 70)], A_LIT)
    return c.finish(0.05).convert("RGB")


def aub_shop():
    c, rng = _a_card(4024)
    _a_board(c, 20, 30, 170, 70, lambda c: (c.line((40, 62), (90, 38), 3, (230, 226, 210), shadow=False),
             c.ellipse(130, 50, 16, 12, A_BRASS, n=12, shadow=False)))
    c.rect(20, 92, 136, 200, A_TIMBER)
    for k in range(3):
        _a_window(c, 30 + k * 36, 108, 56 + k * 36, 192, lit=k == 1, bars=False)
    _a_door(c, 164, 90, 236)
    return c.finish(0.05).convert("RGB")


def aub_tavern():
    c, rng = _a_planks(4025)
    _a_door(c, 24, 80, 104, col=(70, 46, 34))
    c.rect(140, 96, 236, 190, A_TIMBER)
    c.rect(148, 104, 228, 182, A_LIT, shadow=False)
    c.line((188, 104), (188, 182), 4, A_TIMBER, shadow=False)
    c.line((148, 143), (228, 143), 4, A_TIMBER, shadow=False)
    _a_board(c, 156, 30, 220, 80, lambda c: (c.line((188, 38), (188, 72), 4, (220, 210, 190), shadow=False),
             c.line((176, 46), (200, 46), 3, (220, 210, 190), shadow=False),
             c.ellipse(188, 64, 14, 8, (220, 210, 190), n=10, a0=0, a1=np.pi, shadow=False)))
    return c.finish(0.05).convert("RGB")


def aub_hill_gate():
    c, rng = _a_card(4026, base=A_GRAND)
    c.cut(_pointed(34, 40, 222, 262), (20, 20, 22))
    _a_bars(c, 40, 50, 216, 262)
    c.ellipse(128, 22, 16, 16, A_BRASS, n=16)
    c.ellipse(128, 22, 10, 10, (90, 70, 40), n=12, shadow=False)
    return c.finish(0.05).convert("RGB")


def aub_hill_wall():
    c, rng = _a_card(4027, base=shade(A_GRAND, 0.85), rows=5, cols=2)
    return c.finish(0.05).convert("RGB")


def aub_hill_door():
    """A kitchen door in a hill garden wall, a lit window over it: somewhere to listen."""
    c, rng = _a_card(4028, base=shade(A_GRAND, 0.85), rows=5, cols=2)
    c.arch(84, 110, 172, 256, (40, 30, 24))
    c.rect(92, 126, 164, 256, A_DOOR)
    c.rect(122, 126, 134, 256, shade(A_DOOR, 0.7), shadow=False)
    c.rect(96, 36, 160, 84, (40, 30, 24))
    c.rect(102, 42, 154, 78, A_LIT, shadow=False)
    c.line((128, 42), (128, 78), 3, (40, 30, 24), shadow=False)
    c.ellipse(80, 240, 14, 10, (110, 90, 60), n=12)   # a pail by the door
    return c.finish(0.05).convert("RGB")


def _pilasters(c, col):
    for x in (0, 240):
        c.rect(x - 4, -4, x + 20, 260, shade(col, 1.15))
        c.line((x + 8, -4), (x + 8, 260), 2, shade(col, 0.85), shadow=False)


def aub_grand(kind):
    """The grand fronts: library, temple, Morvane, the noble houses and the warehouse."""
    seed = 4030 + ["library", "library_door", "library_up", "temple", "temple_door", "temple_up", "morvane_wall", "morvane_gate",
                   "morvane_up", "servants_gate", "noble", "noble_gate", "noble_up", "lion_gate", "warehouse", "warehouse_door",
                   "warehouse_up"].index(kind)
    if kind.startswith("warehouse"):
        c, rng = _a_planks(seed, base=(50, 42, 36))
    elif kind.startswith(("morvane", "servants")):
        c, rng = _a_card(seed, base=A_BLACK, mortar=(18, 17, 20))
    else:
        c, rng = _a_card(seed, base=A_GRAND, rows=5, cols=2)
    if kind == "library":
        _pilasters(c, A_GRAND)
        _a_window(c, 50, 70, 106, 220, lit=False, frame=(50, 48, 54))
        _a_window(c, 150, 70, 206, 220, lit=False, frame=(50, 48, 54))
    elif kind == "library_door":
        _pilasters(c, A_GRAND)
        _a_door(c, 52, 70, 204)
        c.rect(94, 20, 162, 50, (54, 50, 56))
        for x in (102, 130):
            c.rect(x, 26, x + 24, 44, (200, 186, 150), shadow=False)
            c.line((x + 12, 26), (x + 12, 44), 1.5, (110, 90, 60), shadow=False)
    elif kind == "library_up":
        _pilasters(c, A_GRAND)
        _a_window(c, 50, 14, 106, 236, lit=True, frame=(50, 48, 54))
        _a_window(c, 150, 14, 206, 236, lit=False, frame=(50, 48, 54))
    elif kind == "temple":
        _pilasters(c, A_GRAND)
        _a_window(c, 84, 30, 172, 236, lit=False, frame=(50, 48, 54))
    elif kind == "temple_door":
        _pilasters(c, A_GRAND)
        c.ellipse(128, 120, 90, 90, shade(A_GRAND, 0.7), n=24, a0=np.pi, a1=2 * np.pi)
        c.rect(38, 118, 218, 262, shade(A_GRAND, 0.7))
        c.ellipse(128, 124, 78, 78, (54, 34, 30), n=24, a0=np.pi, a1=2 * np.pi)
        c.rect(50, 122, 206, 262, (54, 34, 30))
        c.line((128, 50), (128, 262), 3, (34, 22, 20), shadow=False)
    elif kind == "temple_up":   # the rose window, the Hours' clock in its heart
        _pilasters(c, A_GRAND)
        c.ellipse(128, 128, 96, 96, (50, 48, 54), n=32)
        c.ellipse(128, 128, 86, 86, (110, 30, 40), n=32)
        for k in range(12):
            a = k * np.pi / 6
            c.line((128, 128), (128 + np.cos(a) * 86, 128 + np.sin(a) * 86), 4, (50, 48, 54), shadow=False)
        c.ellipse(128, 128, 40, 40, (226, 214, 180), n=24)
        for k in range(12):
            a = k * np.pi / 6
            c.line((128 + np.cos(a) * 32, 128 + np.sin(a) * 32), (128 + np.cos(a) * 38, 128 + np.sin(a) * 38), 2, (40, 36, 30), shadow=False)
        c.line((128, 128), (128, 100), 3, (40, 36, 30), shadow=False)
        c.line((128, 128), (148, 136), 3, (40, 36, 30), shadow=False)
    elif kind == "morvane_wall":
        pass
    elif kind == "morvane_gate":
        _a_door(c, 40, 60, 216, col=(26, 24, 28), studs=True)
        _a_shield(c, 128, 32, lambda c, x, y: (c.rect(x - 6, y - 16, x + 6, y + 8, (40, 38, 42), shadow=False),
                  c.ellipse(x, y - 18, 8, 6, (40, 38, 42), n=8, shadow=False)))
    elif kind == "morvane_up":
        c.cut(_pointed(116, 40, 140, 200), (12, 12, 14))
        for x in (40, 210):
            c.rect(x, 100, x + 8, 150, (12, 12, 14))
    elif kind == "servants_gate":
        c.rect(84, 120, 172, 262, shade(A_BLACK, 0.7))
        c.rect(92, 128, 164, 262, (58, 42, 32))
        c.ellipse(152, 200, 4, 4, A_BRASS, n=8)
    elif kind == "noble":
        for x in (0, 240):
            c.rect(x - 4, -4, x + 20, 260, shade(A_GRAND, 0.7))
        _a_window(c, 92, 60, 164, 220, lit=False, frame=(50, 48, 54))
    elif kind == "noble_up":
        for x in (0, 240):
            c.rect(x - 4, -4, x + 20, 260, shade(A_GRAND, 0.7))
        _a_window(c, 84, 30, 172, 230, lit=True, frame=(50, 48, 54))
    elif kind in ("noble_gate", "lion_gate"):
        c.cut(_pointed(40, 70, 216, 262), (20, 20, 22))
        _a_bars(c, 46, 80, 210, 262)
        if kind == "noble_gate":
            _a_shield(c, 128, 40, lambda c, x, y: c.ellipse(x, y - 4, 8, 8, (40, 38, 42), n=12, shadow=False))
        else:
            _a_shield(c, 128, 40, lambda c, x, y: (c.ellipse(x, y - 4, 10, 10, (170, 120, 50), n=12, shadow=False),
                      c.ellipse(x, y - 2, 6, 6, (120, 80, 40), n=10, shadow=False)))
    elif kind == "warehouse":
        c.rect(98, 90, 158, 160, A_TIMBER)
        c.rect(104, 96, 152, 154, A_PANE, shadow=False)
        c.line((128, 96), (128, 154), 3, A_TIMBER, shadow=False)
    elif kind == "warehouse_door":
        c.rect(70, 14, 186, 38, (60, 44, 32))
        c.rect(30, 60, 226, 262, (30, 24, 20))
        for x in (36, 132):
            c.rect(x, 66, x + 88, 262, (70, 52, 40))
            c.line((x + 4, 70), (x + 84, 250), 6, (52, 38, 30), shadow=False)
        for k in range(6):                                                  # the chain
            c.ellipse(80 + k * 19, 150 + abs(k - 2.5) * 4, 10, 6, (150, 150, 156), n=10)
        c.rect(118, 160, 138, 184, (110, 110, 116))
    elif kind == "warehouse_up":
        c.rect(84, 30, 172, 220, A_TIMBER)
        c.rect(92, 38, 164, 212, (24, 20, 18), shadow=False)
        c.line((128, 0), (128, 150), 3, (120, 104, 80))
        c.cut([(122, 150), (134, 150), (128, 166)], (120, 120, 126))
    return c.finish(0.05).convert("RGB")


# ---------------------------------------------------------------- the great houses' entrances

def _crest_ship(c, x, y):
    c.cut([(x - 12, y - 2), (x + 12, y - 2), (x + 8, y + 5), (x - 8, y + 5)], (170, 140, 80), shadow=False)
    c.line((x, y - 2), (x, y - 16), 1.5, (90, 70, 40), shadow=False)
    c.cut([(x - 8, y - 4), (x, y - 16), (x + 8, y - 4)], (226, 216, 186), shadow=False)


def _crest_wheel(c, x, y):
    c.ellipse(x, y - 4, 12, 12, (170, 150, 100), n=16, shadow=False)
    c.ellipse(x, y - 4, 8, 8, (110, 100, 80), n=16, shadow=False)
    for i in range(4):
        a = i * np.pi / 4
        c.line((x - np.cos(a) * 11, y - 4 - np.sin(a) * 11), (x + np.cos(a) * 11, y - 4 + np.sin(a) * 11), 1.6, (170, 150, 100), shadow=False)


def _crest_sheaf(c, x, y):
    for k in range(-3, 4):
        c.line((x + k * 1.5, y + 10), (x + k * 4, y - 14), 1.6, (190, 160, 80), shadow=False)
    c.rect(x - 7, y - 1, x + 7, y + 2, (120, 90, 50), shadow=False)


def _crest_lion(c, x, y):
    c.ellipse(x, y - 4, 11, 11, (196, 150, 60), n=14, shadow=False)
    c.ellipse(x, y - 3, 6, 6, (130, 84, 40), n=10, shadow=False)
    c.cut([(x - 10, y - 12), (x - 4, y - 18), (x - 2, y - 10)], (196, 150, 60), shadow=False)
    c.cut([(x + 10, y - 12), (x + 4, y - 18), (x + 2, y - 10)], (196, 150, 60), shadow=False)


def _crest_tower(c, x, y):
    c.rect(x - 8, y - 18, x + 2, y + 10, (40, 38, 42), shadow=False)
    c.ellipse(x + 9, y - 12, 4, 4, (40, 38, 42), n=8, shadow=False)
    c.line((x + 9, y - 8), (x + 9, y + 6), 2, (40, 38, 42), shadow=False)


ENTRANCE_CRESTS = {"calder": _crest_ship, "ferrant": _crest_wheel, "hollin": _crest_sheaf, "aldane": _crest_lion,
                   "morvane": _crest_tower}


def _cut_out(img, pts):
    """Make the inside of `pts` see-through (an arch to look through)."""
    m = Image.new("L", img.size, 255)
    ImageDraw.Draw(m).polygon([(float(x), float(y)) for x, y in pts], fill=0)
    img.putalpha(m)
    return img


def aub_entrance(kind):
    """The back of each great house's entrance (a door) and the fronts cut open (arches): see
    AubermontStreets._entrance."""
    seed = 4200 + ["door_calder", "door_ferrant", "door_hollin", "door_aldane", "arch_hollin", "arch_morvane", "cloth"].index(kind)
    if kind == "door_calder":   # tarred timber, a broad double door, the ship over it
        c, rng = _a_planks(seed, base=(48, 38, 32))
        c.rect(36, 52, 220, 262, (30, 24, 20))
        for x0 in (44, 130):
            c.rect(x0, 60, x0 + 82, 262, (78, 52, 36))
            for y in (100, 170, 230):
                c.rect(x0, y, x0 + 82, y + 6, A_IRON, shadow=False)
        c.ellipse(120, 180, 4, 4, A_BRASS, n=8)
        c.ellipse(136, 180, 4, 4, A_BRASS, n=8)
        _a_shield(c, 128, 28, _crest_ship)
    elif kind == "door_ferrant":   # pale dressed stone, a panelled door painted green, brass
        c, rng = _a_card(seed, base=(138, 136, 140), rows=5, cols=2)
        c.rect(54, 56, 202, 262, shade((138, 136, 140), 0.75))
        c.rect(64, 66, 192, 262, (40, 70, 56))
        for x0 in (72, 132):
            for y0 in (78, 168):
                c.rect(x0, y0, x0 + 52, y0 + 76, (32, 58, 46), shadow=False)
        c.ellipse(128, 150, 7, 7, A_BRASS, n=12)
        _a_shield(c, 128, 28, _crest_wheel)
    elif kind == "door_hollin":   # grey stone, a plain grey door, and the bread hatch by it
        c, rng = _a_card(seed, base=(112, 114, 108), rows=5, cols=2)
        _a_door(c, 120, 70, 220, col=(96, 92, 86))
        c.rect(26, 120, 98, 176, shade((112, 114, 108), 0.6))
        c.rect(32, 126, 92, 170, (40, 36, 32))
        c.rect(22, 172, 102, 182, (140, 120, 90))   # the shelf, and a loaf on it
        c.ellipse(52, 168, 12, 6, (190, 150, 90), n=12)
        c.ellipse(74, 168, 10, 5, (176, 136, 80), n=12)
        _a_shield(c, 64, 60, _crest_sheaf)
    elif kind == "door_aldane":   # red stone, a heavy door under the lion
        c, rng = _a_card(seed, base=(124, 72, 56), rows=5, cols=2)
        _a_door(c, 60, 66, 196, col=(70, 40, 30), studs=True)
        _a_shield(c, 128, 30, _crest_lion)
    elif kind == "arch_hollin":   # a cloister screen of grey stone, a round arch cut through it
        c, rng = _a_card(seed, base=(112, 114, 108), rows=6, cols=2)
        n = 16
        hole = [(48, 262)] + [(128 - np.cos(np.pi * i / n) * 80, 112 - np.sin(np.pi * i / n) * 80) for i in range(n + 1)] + [(208, 262)]
        rim = [(40, 262)] + [(128 - np.cos(np.pi * i / n) * 88, 112 - np.sin(np.pi * i / n) * 88) for i in range(n + 1)] + [(216, 262)]
        c.cut(rim, shade((112, 114, 108), 1.25))
        c.cut(hole, (30, 30, 30), shadow=False)
        _a_shield(c, 128, 22, _crest_sheaf)
        return _cut_out(c.finish(0.05), hole)
    elif kind == "arch_morvane":   # the black wall, a deep pointed arch cut into it
        c, rng = _a_card(seed, base=A_BLACK, mortar=(18, 17, 20))
        hole = _pointed(50, 40, 206, 262)
        c.cut(_pointed(40, 28, 216, 262), shade(A_BLACK, 1.4))
        c.cut(hole, (10, 10, 12), shadow=False)
        return _cut_out(c.finish(0.05), hole)
    elif kind == "cloth":   # mourning grey, hung in folds
        c = Card(256, 256, seed, bg=(120, 120, 122))
        for k in range(8):
            c.rect(k * 32 + 4, -4, k * 32 + 20, 260, (104, 104, 108), shadow=False)
    return c.finish(0.05).convert("RGB")


def aub_garden(kind):
    """The garden lanes' gates on the hill: an open iron gate leaf (cut out) and the board on the post."""
    if kind == "garden_gate":
        c = Card(128, 256, 4230)
        for k in range(7):
            x = 10 + k * 18
            c.line((x, 30), (x, 250), 4, A_IRON)
            c.cut([(x - 4, 32), (x, 16), (x + 4, 32)], A_IRON)
        for y in (60, 150, 240):
            c.line((6, y), (122, y), 5, A_IRON)
        for k in range(6):   # crossed bars between the top rails
            x = 10 + k * 18
            c.line((x, 66), (x + 18, 144), 2.5, A_IRON, shadow=False)
        img = c.finish(0.03)
        a = np.array(img)
        mask = (a[..., 3] > 40)
        a[..., 3] = np.where(mask, 255, 0)
        return Image.fromarray(a, "RGBA")
    # A painted board: PRIVATE, the houses' gardens.
    from PIL import ImageFont
    c = Card(256, 128, 4231, bg=(70, 50, 36))
    c.rect(8, 8, 248, 120, (52, 36, 26))
    c.rect(14, 14, 242, 114, (196, 180, 140))
    img = c.finish(0.04)
    d = ImageDraw.Draw(img)
    big = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf", 40)
    small = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf", 17)
    for text, font, y in (("PRIVATE", big, 22), ("The houses' gardens", small, 72), ("Keep out", small, 92)):
        w = d.textlength(text, font=font)
        d.text(((256 - w) / 2, y), text, font=font, fill=(110, 30, 24))
    return img.convert("RGB")


def aub_lane(kind):
    """The hill's garden lanes: gravel underfoot, fruit trees nailed flat to the walls, ivy in
    flower, beds of flowers at the foot of the walls, small trees in the corners, a bee skep."""
    rng = np.random.default_rng(4240 + len(kind))
    leaf = [(52, 84, 46), (62, 98, 52), (44, 72, 40), (74, 108, 58)]
    if kind == "gravel":   # raked gravel, a weed or two
        c = Card(256, 256, 4241, bg=(112, 106, 96))
        for k in range(260):
            x, y = rng.uniform(0, 256), rng.uniform(0, 256)
            r = rng.uniform(2, 5)
            c.ellipse(x, y, r, r * 0.8, shade((120, 114, 104), rng.uniform(0.75, 1.2)), n=7, shadow=False)
        return c.finish(0.05).convert("RGB")
    if kind == "espalier":   # a pear tree trained flat on wires: tiers of arms, fruit
        c = Card(256, 256, 4242)
        bark = (58, 44, 34)
        c.rect(122, 60, 134, 256, bark)
        for y in (80, 130, 180):
            for e in (-1, 1):
                c.line((128, y), (128 + e * 112, y - 4), 6, bark)
                for k in range(9):
                    x = 128 + e * (16 + k * 11)
                    c.ellipse(x, y - 9 + rng.uniform(-3, 3), 8, 5, leaf[k % 4], n=8)
                    c.ellipse(x + 4, y + 7, 7, 4, leaf[(k + 2) % 4], n=8)
                for k in range(3):
                    c.ellipse(128 + e * rng.uniform(30, 100), y + 12, 5, 7, (196, 168, 70) if k % 2 else (176, 70, 50), n=10)
        for k in range(14):
            c.ellipse(128 + rng.uniform(-8, 8), rng.uniform(40, 70), 8, 5, leaf[k % 4], n=8)
    elif kind == "vine":   # ivy climbing the wall, with purple flowers
        c = Card(128, 256, 4243)
        stem = (60, 50, 36)
        x = 64.0
        for y in range(256, 0, -16):
            nx = x + rng.uniform(-14, 14)
            c.line((x, y), (nx, y - 16), 3, stem)
            for e in (-1, 1):
                c.ellipse(nx + e * rng.uniform(8, 22), y - rng.uniform(0, 16), 9, 7, leaf[int(rng.integers(4))], n=7)
            if rng.random() < 0.45:
                c.ellipse(nx + rng.uniform(-16, 16), y - 8, 5, 5, (130, 80, 150), n=8)
            x = min(max(nx, 30), 98)
    elif kind == "bed":   # a bed of flowers at the foot of the wall, edged with stone
        c = Card(256, 96, 4244)
        for k in range(46):
            x = rng.uniform(4, 252)
            h = rng.uniform(26, 70)
            c.line((x, 96), (x + rng.uniform(-6, 6), 96 - h), 2, (60, 90, 50))
            col = [(196, 60, 60), (226, 196, 80), (226, 220, 210), (150, 90, 170), (220, 130, 60)][k % 5]
            c.ellipse(x, 96 - h, rng.uniform(5, 8), rng.uniform(5, 8), col, n=8)
        for k in range(12):
            c.ellipse(rng.uniform(0, 256), 86, 16, 10, leaf[k % 4], n=9)
        c.rect(0, 84, 256, 96, (130, 124, 116))
    elif kind == "tree":   # a small apple tree, round-headed
        c = Card(256, 320, 4245)
        bark = (58, 44, 34)
        c.cut([(118, 320), (122, 180), (110, 140), (124, 150), (128, 120), (136, 150), (148, 138), (138, 180), (142, 320)], bark)
        for k in range(70):
            a = rng.uniform(0, 2 * np.pi)
            r = rng.uniform(0, 1) ** 0.6 * 100
            c.ellipse(128 + np.cos(a) * r, 110 + np.sin(a) * r * 0.75, rng.uniform(12, 20), rng.uniform(9, 15), leaf[k % 4], n=9)
        for k in range(14):
            a = rng.uniform(0, 2 * np.pi)
            r = rng.uniform(20, 90)
            c.ellipse(128 + np.cos(a) * r, 110 + np.sin(a) * r * 0.75, 6, 6, (186, 52, 40), n=10)
    elif kind == "skep":   # a straw bee skep on a stone
        c = Card(128, 128, 4246)
        c.rect(20, 104, 108, 128, (120, 116, 110))
        for k in range(6):
            w = 40 - k * 5
            c.ellipse(64, 98 - k * 13, w, 9, shade((196, 160, 90), 1.0 - k * 0.03), n=14)
        c.ellipse(64, 96, 6, 4, (30, 24, 18), n=8, shadow=False)
    img = c.finish(0.04)
    a = np.array(img)
    a[..., 3] = np.where(a[..., 3] > 60, 255, 0)
    return Image.fromarray(a, "RGBA")


def aub_side():
    c, rng = _a_card(4060)
    return c.finish(0.05).convert("RGB")


def aub_slate():
    rng = np.random.default_rng(4061)
    c = Card(256, 256, 4061, bg=(26, 28, 34))
    for r in range(9):
        y = r * 30 - 6
        off = (r % 2) * 16
        for k in range(-1, 9):
            x = k * 32 + off
            col = shade((62, 66, 78), rng.uniform(0.8, 1.15))
            c.cut([(x + 2, y), (x + 30, y), (x + 30, y + 30), (x + 16, y + 36), (x + 2, y + 30)], col, off=(1, 1.6), dark=0.45)
    return c.finish(0.05).convert("RGB")


def aub_cobbles():
    w = 256
    rng = np.random.default_rng(4062)
    c = Card(w, w, 4062, bg=(32, 32, 36))
    n = 7
    for r in range(n):
        for k in range(n):
            x = (k + 0.5 * (r % 2)) * w / n + rng.uniform(-5, 5)
            y = r * w / n + rng.uniform(-4, 4)
            col = shade([(84, 86, 94), (74, 76, 82), (92, 90, 96)][int(rng.integers(0, 3))], rng.uniform(0.85, 1.1))
            m = int(rng.integers(5, 8))
            rx, ry = w / n * rng.uniform(0.36, 0.46), w / n * rng.uniform(0.32, 0.42)
            a0 = rng.uniform(0, 6.28)
            shape = [(np.cos(a0 + 6.28 * j / m) * rx * rng.uniform(0.8, 1.1), np.sin(a0 + 6.28 * j / m) * ry * rng.uniform(0.8, 1.1)) for j in range(m)]
            for ox in (-w, 0, w):
                for oy in (-w, 0, w):
                    c.cut([(x + ox + px, y + oy + py) for px, py in shape], col, off=(1.0, 1.4), dark=0.45)
                    if (r + k) % 3 == 0:   # wet: a sliver of sky caught on the stone
                        c.cut([(x + ox - rx * 0.4, y + oy - ry * 0.3), (x + ox + rx * 0.2, y + oy - ry * 0.45), (x + ox, y + oy - ry * 0.2)],
                              shade(col, 1.35), shadow=False, jitter=0.2)
    return c.finish(0.05).convert("RGB")


def aub_planks():
    rng = np.random.default_rng(4063)
    c = Card(256, 256, 4063, bg=(20, 16, 14))
    for k in range(4):
        y0 = k * 64 + 3
        col = shade((96, 80, 64), rng.uniform(0.85, 1.1))
        c.rect(-6, y0, 262, y0 + 57, col, off=(1, 1.6), jitter=0.8)
        for x in (12, 244):
            for yy in (y0 + 12, y0 + 44):
                c.ellipse(x, yy, 2.5, 2.5, (40, 34, 30), n=6, shadow=False)
    return c.finish(0.05).convert("RGB")


def aub_grass():
    rng = np.random.default_rng(4064)
    c = Card(256, 256, 4064, bg=(38, 54, 38))
    for k in range(60):
        x, y = rng.uniform(0, 256), rng.uniform(0, 256)
        col = shade((58, 80, 52), rng.uniform(0.8, 1.2))
        for ox in (-256, 0, 256):
            for oy in (-256, 0, 256):
                xx, yy = x + ox, y + oy
                c.cut([(xx - 6, yy + 6), (xx - 3, yy - 8), (xx, yy + 2), (xx + 3, yy - 10), (xx + 6, yy + 6)], col, off=(0.8, 1), dark=0.3, jitter=0.3)
    return c.finish(0.05).convert("RGB")


def aub_quay():
    c, rng = _a_card(4065)
    for k in range(5):   # green slime where the tide comes up
        x = k * 60 + rng.uniform(-10, 10)
        c.cut([(x - 20, 262), (x - 14, 140 + rng.uniform(-20, 20)), (x + 10, 120 + rng.uniform(-20, 20)), (x + 40, 150), (x + 50, 262)], (48, 72, 52), off=(1, 1.4))
    return c.finish(0.05).convert("RGB")


def aub_backdrop(sea=False):
    """The city beyond the streets: rows of roofs and chimneys, spires, and smoke going up into a
    low sky; or (`sea`) the harbour's horizon: grey water, the breakwater, a far ship and the
    lighthouse. 2048 x 512, transparent above."""
    w, h = 2048, 512
    rng = np.random.default_rng(4070 + sea)
    c = Card(w, h, 4070 + sea)
    if sea:
        c.cut([(0, 330), (w, 330), (w, h + 2), (0, h + 2)], (70, 86, 92), clip=False, shadow=False)
        for k in range(40):
            x, y = rng.uniform(0, w), rng.uniform(340, 500)
            ln = rng.uniform(20, 70)
            c.cut([(x, y), (x + ln / 2, y - 2), (x + ln, y), (x + ln / 2, y - 0.5)], (100, 116, 122), shadow=False, jitter=0.3)
        c.cut([(300, 330), (330, 318), (900, 318), (960, 330)], (52, 54, 58), clip=False, off=(2, 3))   # the breakwater
        c.rect(860, 200, 890, 322, (150, 148, 144), clip=False)                                    # the lighthouse
        c.cut([(852, 204), (875, 180), (898, 204)], (40, 40, 44), clip=False)
        c.rect(864, 206, 886, 222, A_LIT, shadow=False)
        c.cut([(1400, 330), (1520, 330), (1508, 318), (1412, 318)], (40, 36, 34), clip=False)      # a far ship
        for x in (1440, 1480):
            c.line((x, 318), (x, 268), 3, (40, 36, 34), clip=False)
        return c.finish(0.04)
    def roofs(base, hi, col, seed, chim):
        r = np.random.default_rng(seed)
        x = 0
        while x < w:
            bw = r.uniform(50, 110)
            top = base - r.uniform(0, hi)
            c.cut([(x, h + 2), (x, top + 26), (x + bw / 2, top - 22), (x + bw, top + 26), (x + bw, h + 2)], shade(col, r.uniform(0.85, 1.1)), clip=False, off=(2, 3))
            if r.random() < chim:
                cx = x + bw * r.uniform(0.2, 0.7)
                c.rect(cx, top - 30, cx + 12, top + 10, shade(col, 0.8), clip=False)
                for k in range(4):   # smoke going up
                    c.ellipse(cx + 6 + k * 9 + r.uniform(-3, 3), top - 44 - k * 26, 10 + k * 5, 8 + k * 4, (120, 122, 128), n=12, clip=False, shadow=False)
            x += bw * r.uniform(0.75, 0.95)
    roofs(330, 50, (88, 90, 98), 1, 0.15)
    for k in range(6):   # spires and towers
        x = rng.uniform(0, w)
        top = rng.uniform(120, 220)
        c.rect(x, top + 40, x + 30, 360, (70, 72, 80), clip=False)
        c.cut([(x - 6, top + 44), (x + 15, top), (x + 36, top + 44)], (56, 58, 66), clip=False)
    roofs(390, 40, (62, 62, 70), 2, 0.35)
    roofs(450, 30, (40, 40, 46), 3, 0.5)
    for k in range(30):   # lit windows in the near rows
        x, y = rng.uniform(0, w), rng.uniform(460, 500)
        c.rect(x, y, x + 6, y + 9, A_LIT, shadow=False)
    return c.finish(0.04)


def aub_prop(kind):
    """Aubermont's street furniture as cut-outs."""
    rng = np.random.default_rng(4080 + len(kind))
    if kind == "lamp":
        c = Card(128, 512, 4081)
        c.rect(58, 90, 70, 512, A_IRON, clip=False)
        c.rect(48, 490, 80, 512, A_IRON, clip=False)
        c.cut([(40, 40), (88, 40), (82, 92), (46, 92)], A_IRON, clip=False)
        c.cut([(48, 48), (80, 48), (76, 86), (52, 86)], A_LIT)
        c.cut([(34, 40), (64, 14), (94, 40)], A_IRON, clip=False)
    elif kind == "lantern":
        c = Card(96, 128, 4082)
        c.line((48, 0), (48, 30), 4, A_IRON, clip=False)
        c.cut([(22, 30), (74, 30), (66, 110), (30, 110)], A_IRON, clip=False)
        c.cut([(30, 38), (66, 38), (60, 102), (36, 102)], A_LIT)
        c.cut([(16, 32), (48, 8), (80, 32)], A_IRON, clip=False)
    elif kind == "founders":
        c = Card(384, 448, 4083)
        stone = (128, 126, 130)
        c.cut([(10, 448), (20, 380), (364, 380), (374, 448)], shade(stone, 0.8), clip=False)    # the fountain's rim
        c.cut([(30, 392), (354, 392), (350, 404), (34, 404)], (30, 34, 40), shadow=False)       # still black water
        c.rect(130, 280, 254, 384, shade(stone, 0.9), clip=False)                               # the plinth
        for k in range(5):   # five lords, swords point-down
            x = 92 + k * 50
            ht = 150 + (k % 2) * 14
            top = 280 - ht
            c.cut([(x - 16, 282), (x - 18, top + 50), (x - 10, top + 30), (x + 10, top + 30), (x + 18, top + 50), (x + 16, 282)], shade(stone, 1.0 + (k % 2) * 0.08), clip=False)
            c.ellipse(x, top + 16, 13, 15, shade(stone, 1.06), n=12, clip=False)
            c.line((x + 22, top + 60), (x + 22, 286), 3, shade(stone, 0.7))
            c.line((x + 12, top + 70), (x + 32, top + 70), 3, shade(stone, 0.7))
        c.cut([(150, 284), (164, 268), (172, 282), (184, 264), (192, 284)], (150, 130, 80))    # the broken crown
        c.cut([(206, 286), (214, 272), (226, 286)], (150, 130, 80))
    elif kind == "stall":
        c = Card(256, 288, 4084)
        for x in (20, 224):
            c.rect(x, 40, x + 12, 288, (40, 30, 26), clip=False)
        c.cut([(6, 70), (250, 70), (236, 30), (20, 30)], (70, 50, 60), clip=False)
        for k in range(7):
            c.cut([(6 + k * 35, 70), (41 + k * 35, 70), (24 + k * 35, 86)], (54, 38, 48), off=(1, 1.4))
        c.rect(10, 180, 246, 288, (54, 42, 36), clip=False)
        for k in range(8):
            c.ellipse(30 + k * 28, 170, 12, 9, [(120, 110, 80), (90, 100, 70), (140, 120, 90)][k % 3], n=10, clip=False)
    elif kind == "barrels":
        c = Card(256, 192, 4085)
        for (x, y, sc) in ((40, 30, 1.0), (140, 40, 0.95), (90, 70, 1.05)):
            ww, hh = 80 * sc, 120 * sc
            c.cut([(x, y + 10), (x + ww * 0.1, y), (x + ww * 0.9, y), (x + ww, y + 10), (x + ww * 1.06, y + hh / 2), (x + ww, y + hh - 10),
                   (x + ww * 0.9, y + hh), (x + ww * 0.1, y + hh), (x, y + hh - 10), (x - ww * 0.06, y + hh / 2)], (76, 56, 44), clip=False)
            for k in (0.18, 0.5, 0.82):
                c.line((x - 2, y + hh * k), (x + ww + 2, y + hh * k), 6, (34, 32, 34))
    elif kind == "crates":
        c = Card(256, 224, 4086)
        for (x, y, s_) in ((20, 100, 110), (130, 120, 96), (60, 10, 92)):
            c.rect(x, y, x + s_, y + s_, (84, 66, 46), clip=False)
            c.rect(x + 6, y + 6, x + s_ - 6, y + s_ - 6, (100, 80, 56), shadow=False)
            c.line((x + 6, y + 6), (x + s_ - 6, y + s_ - 6), 6, (70, 54, 38), shadow=False)
    elif kind == "grave":
        c = Card(128, 192, 4087)
        c.cut([(16, 192), (16, 60)] + [(64 + np.cos(a) * 48, 60 - np.sin(a) * 48) for a in np.linspace(np.pi, 0, 12)] + [(112, 192)], (70, 72, 76), clip=False)
        c.line((64, 70), (64, 130), 5, (44, 46, 50), shadow=False)
        c.line((44, 90), (84, 90), 5, (44, 46, 50), shadow=False)
    elif kind == "yew":
        c = Card(320, 448, 4088)
        bark = (26, 22, 20)
        c.cut([(140, 448), (148, 200), (156, 120), (172, 120), (178, 220), (188, 448)], bark, clip=False)
        for k in range(9):
            a = rng.uniform(-2.6, -0.5)
            x0, y0 = 162 + rng.uniform(-10, 10), rng.uniform(120, 260)
            ln = rng.uniform(70, 140)
            x1, y1 = x0 + np.cos(a) * ln, y0 + np.sin(a) * ln
            c.line((x0, y0), (x1, y1), rng.uniform(5, 9), bark, clip=False)
            c.line((x1, y1), (x1 + rng.uniform(-30, 30), y1 - rng.uniform(15, 40)), 3, bark, clip=False)
    elif kind == "well":
        c = Card(256, 288, 4089)
        stone = (96, 96, 102)
        for x in (36, 204):
            c.rect(x, 40, x + 14, 200, (40, 30, 24), clip=False)
        c.rect(26, 34, 230, 46, (40, 30, 24), clip=False)
        c.line((128, 46), (128, 140), 2, (90, 80, 60), shadow=False)
        c.cut([(116, 140), (140, 140), (136, 166), (120, 166)], (70, 54, 40))
        c.cut([(16, 288), (20, 180), (236, 180), (240, 288)], stone, clip=False)
        for r in range(3):
            for k in range(5):
                c.rect(22 + k * 44 + (r % 2) * 20, 188 + r * 34, 60 + k * 44 + (r % 2) * 20, 216 + r * 34, shade(stone, rng.uniform(0.85, 1.15)), off=(0.8, 1.2))
    elif kind in ("ship", "black_ship"):
        black = kind == "black_ship"
        c = Card(768, 640, 4090 + black)
        hull = (22, 22, 26) if black else (82, 56, 38)
        sail = (60, 60, 66) if black else (176, 166, 142)
        wood = (40, 30, 24)
        c.cut([(20, 470), (80, 560), (650, 560), (740, 430), (740, 380), (620, 380), (620, 470)], hull, clip=False)    # the hull, the stern castle high at the right
        c.line((30, 476), (700, 476), 6, shade(hull, 1.4), shadow=False)
        for k in range(6):
            c.rect(150 + k * 70, 500, 168 + k * 70, 516, shade(hull, 0.6), shadow=False)
        c.line((20, 470), (-30, 400), 6, wood, clip=False)                                   # the bowsprit
        for (x, top) in ((260, 40), (500, 110)):
            c.line((x, 470), (x, top), 9, wood, clip=False)
            for k, f in enumerate((0.3, 0.62)):
                y = top + (470 - top) * f
                sp = 180 - k * 40
                c.line((x - sp / 2, y), (x + sp / 2, y), 6, wood)
                c.cut([(x - sp / 2 + 6, y + 4), (x + sp / 2 - 6, y + 4), (x + sp / 2 - 16, y + 26), (x - sp / 2 + 16, y + 26)], sail)
            c.line((x, top), (20, 470) if x == 260 else (740, 380), 2, wood, shadow=False)
        c.cut([(260, 40), (260, 70), (320, 56)], (14, 14, 16) if black else (150, 40, 34))     # the pennant
    elif kind == "fountain":   # the hill's fountain: a round basin, a column, water running from a lion's mouth
        c = Card(384, 416, 4093)
        stone = (150, 146, 150)
        c.cut([(10, 416), (24, 340), (360, 340), (374, 416)], shade(stone, 0.85), clip=False)
        c.cut([(30, 352), (354, 352), (350, 364), (34, 364)], (80, 110, 130), shadow=False)
        c.rect(160, 150, 224, 346, shade(stone, 0.95), clip=False)
        c.cut([(120, 150), (264, 150), (240, 126), (144, 126)], stone, clip=False)
        c.ellipse(192, 96, 34, 34, shade(stone, 1.05), n=20, clip=False)   # a ball on top
        for dx in (-1, 1):   # two jets of water falling into the basin
            c.cut([(192 + dx * 50, 140), (192 + dx * 58, 140), (192 + dx * 120, 350), (192 + dx * 108, 350)], (170, 200, 220), shadow=False)
        c.ellipse(192, 140, 60, 10, shade(stone, 0.8), n=16, shadow=False)
    elif kind in ("stand", "stand_done"):   # the stands for Founders' Night: scaffolding, then seats and cloth
        c = Card(320, 256, 4094 + (kind == "stand_done"))
        wood = (150, 116, 74)
        for x in (20, 110, 200, 290):
            c.rect(x, 40, x + 10, 256, wood, clip=False)
        for k in range(4):
            y = 80 + k * 44
            c.rect(10, y, 310, y + 10, shade(wood, 1.1), clip=False)
        c.line((20, 250), (300, 50), 6, shade(wood, 0.8), clip=False)
        if kind == "stand_done":
            c.cut([(6, 40), (314, 40), (314, 110), (6, 110)], (130, 34, 30), clip=False)
            for k in range(8):
                c.cut([(10 + k * 38, 110), (48 + k * 38, 110), (29 + k * 38, 140)], [(200, 160, 60), (240, 230, 210), (60, 80, 130)][k % 3], clip=False)
            c.line((6, 40), (314, 40), 4, (200, 160, 60), clip=False)
        else:
            c.rect(40, 200, 120, 214, shade(wood, 1.2), clip=False)   # planks waiting to go up
            c.rect(60, 214, 150, 228, shade(wood, 1.15), clip=False)
    elif kind == "gull":
        c = Card(128, 64, 4092)
        c.cut([(4, 30), (40, 14), (64, 34), (88, 14), (124, 30), (88, 24), (64, 44), (40, 24)], (230, 230, 226), clip=False, dark=0.15)
    return c.finish(0.05)


def aubermont():
    for i in range(4):
        aub_low(i).save(OUT / f"paper_aub_low_{i}.png")
        aub_up(i).save(OUT / f"paper_aub_up_{i}.png")
    for name, fn in (("gate", aub_gate), ("arch", aub_arch), ("docks_arch", aub_docks_arch), ("inn", aub_inn), ("shop", aub_shop),
                     ("tavern", aub_tavern), ("hill_gate", aub_hill_gate), ("hill_wall", aub_hill_wall), ("hill_door", aub_hill_door), ("side", aub_side),
                     ("slate", aub_slate), ("cobbles", aub_cobbles), ("planks", aub_planks), ("grass", aub_grass), ("quay", aub_quay)):
        fn().save(OUT / f"paper_aub_{name}.png")
    for kind in ("library", "library_door", "library_up", "temple", "temple_door", "temple_up", "morvane_wall", "morvane_gate",
                 "morvane_up", "servants_gate", "noble", "noble_gate", "noble_up", "lion_gate", "warehouse", "warehouse_door", "warehouse_up"):
        aub_grand(kind).save(OUT / f"paper_aub_{kind}.png")
    for kind in ("door_calder", "door_ferrant", "door_hollin", "door_aldane", "arch_hollin", "arch_morvane", "cloth"):
        aub_entrance(kind).save(OUT / f"paper_aub_{kind}.png")
    for kind in ("garden_gate", "private"):
        aub_garden(kind).save(OUT / f"paper_aub_{kind}.png")
    for kind in ("gravel", "espalier", "vine", "bed", "tree", "skep"):
        aub_lane(kind).save(OUT / f"paper_aub_lane_{kind}.png")
    aub_backdrop().save(OUT / "paper_aub_backdrop.png")
    aub_backdrop(sea=True).save(OUT / "paper_aub_sea.png")
    for kind in ("lamp", "lantern", "founders", "stall", "barrels", "crates", "grave", "yew", "well", "ship", "black_ship", "gull", "fountain", "stand", "stand_done"):
        aub_prop(kind).save(OUT / f"paper_aub_{kind}.png")


# ---------------------------------------------------------------- the world map

def _batch(img, polys, scale, off=(3, 4), blur=3.0, dark=0.35, clip=True):
    """Lay many cut pieces at once (trees, mountains): one shadow for all, then the pieces.
    `polys`: [(points, fill)], points in final px times `scale`."""
    sh = Image.new("L", img.size, 0)
    d = ImageDraw.Draw(sh)
    for pts, _ in polys:
        d.polygon([(x + off[0], y + off[1]) for x, y in pts], fill=int(255 * dark))
    sh = sh.filter(ImageFilter.GaussianBlur(blur))
    if clip:
        sh = Image.fromarray((np.array(sh, float) * np.array(img, float)[..., 3] / 255.0).astype(np.uint8), "L")
    layer = Image.new("RGBA", img.size, (20, 12, 8, 0))
    layer.putalpha(sh)
    img = Image.alpha_composite(img, layer)
    d = ImageDraw.Draw(img)
    for pts, fill in polys:
        d.polygon(pts, fill=tuple(fill) + (255,))
    return img


def world_map():
    """The known lands as layered cut paper: the same land as the inked chart (make_textures'
    height field, so every place stays where it was), a sea of blue-grey paper with cut waves,
    the land laid on in sheets, one for each step up, each casting its shadow on the one below,
    paper mountains and woods, and a cut compass rose. Drawn at twice the map's size (1200 x 740)
    for crisp edges on the screen."""
    import make_textures as mt
    w, h = 600, 370
    k = 2
    W, H = w * k, h * k
    yy, xx = np.mgrid[0:h, 0:w]
    n = mt.tile_noise(w, h, 4, 73, 6)
    dx, dy = (xx - w * 0.47) / (w * 0.55), (yy - h * 0.52) / (h * 0.62)
    fall = 1 - np.sqrt(dx * dx + dy * dy)
    height = n * 0.75 + fall * 0.55
    ridge = np.exp(-(((yy - (h * 0.30 + 0.0009 * (xx - w * 0.6) ** 2)) / 26.0) ** 2)) * np.clip((xx - w * 0.3) / (w * 0.15), 0, 1)
    height += ridge * 0.25 * mt.tile_noise(w, h, 6, 79, 3)
    big = np.array(Image.fromarray(height.astype(np.float32), "F").resize((W, H), Image.BICUBIC))
    big += (tile_noise(W, H, 60, 4101, 2) - 0.5) * 0.012   # a hand-cut edge, never a smooth curve
    rng = np.random.default_rng(4100)

    img = Image.new("RGBA", (W, H), (120, 146, 150, 255))
    a = np.array(img, float)   # the sea: a little darker out in the deep
    deep = np.clip((0.5 - big) * 3, 0, 1)
    a[..., :3] *= (1 - deep * 0.18)[..., None]
    img = Image.fromarray(a.astype(np.uint8), "RGBA")
    waves = []
    for _ in range(900):
        x, y = rng.uniform(0, W), rng.uniform(0, H)
        if big[int(y), int(x)] > 0.44:
            continue
        ln = rng.uniform(10, 22)
        waves.append(([(x, y), (x + ln / 2, y - 3), (x + ln, y), (x + ln / 2, y - 1)], (160, 182, 184)))
    img = _batch(img, waves[:260], k, off=(1, 1), blur=1, dark=0.15)
    layers = [(0.49, (150, 176, 172)),    # the shallows
              (0.52, (230, 214, 172)),    # the shore
              (0.565, (204, 200, 146)),   # the lowlands
              (0.64, (186, 186, 128)),
              (0.72, (200, 176, 130)),    # the hills
              (0.80, (182, 156, 116)),    # the high ground
              (0.88, (164, 138, 104))]
    for t, col in layers:
        m = big > t
        mask = Image.fromarray((m * 255).astype(np.uint8), "L")
        sh = mask.transform(mask.size, Image.AFFINE, (1, 0, -3, 0, 1, -4)).filter(ImageFilter.GaussianBlur(3))
        sh = Image.fromarray((np.array(sh, float) * 0.4).astype(np.uint8), "L")
        shl = Image.new("RGBA", img.size, (20, 12, 8, 0))
        shl.putalpha(sh)
        img = Image.alpha_composite(img, shl)
        g = (tile_noise(W, H, 8, int(t * 1000), 3) - 0.5) * 16
        lay = np.zeros((H, W, 4))
        lay[..., :3] = np.array(col, float) + g[..., None]
        lay[..., 3] = m * 255
        img = Image.alpha_composite(img, Image.fromarray(np.clip(lay, 0, 255).astype(np.uint8), "RGBA"))
    # Woods: little paper trees on the lowlands, in clumps.
    forest = mt.tile_noise(w, h, 5, 89, 4)
    trees = []
    for _ in range(9000):
        x, y = int(rng.integers(6, w - 6)), int(rng.integers(6, h - 6))
        if not (0.57 < height[y, x] < 0.76) or forest[y, x] < 0.6 or rng.random() < 0.8:
            continue
        X, Y = x * k, y * k
        col = shade((92, 124, 72), rng.uniform(0.85, 1.12))
        if rng.random() < 0.5:   # a fir
            trees.append(([(X - 5, Y + 4), (X, Y - 9), (X + 5, Y + 4)], col))
        else:                    # a round tree on its stem
            trees.append(([(X - 0.8, Y + 6), (X + 0.8, Y + 6), (X + 0.8, Y), (X - 0.8, Y)], (90, 70, 50)))
            trees.append(([(X + np.cos(q) * 5, Y - 3 + np.sin(q) * 5) for q in np.linspace(0, 6.28, 10)], col))
    trees.sort(key=lambda tr: tr[0][0][1])
    img = _batch(img, trees, k, off=(1.5, 2), blur=1.5, dark=0.4)
    # Mountains: cut paper peaks, the sunlit side and the shadowed side, the far ones first.
    peaks = []
    for _ in range(2600):
        x, y = int(rng.integers(8, w - 8)), int(rng.integers(10, h - 6))
        if height[y, x] < 0.80 or rng.random() < 0.8:
            continue
        sz = min(10, 4 + int((height[y, x] - 0.80) * 30) + int(rng.integers(0, 3))) * k * 1.2
        X, Y = x * k, y * k
        peaks.append((Y, X, sz))
    peaks.sort()
    polys = []
    for Y, X, sz in peaks:
        top = (X + rng.uniform(-2, 2), Y - sz * 1.15)
        polys.append(([(X - sz, Y), top, (X + sz, Y)], (214, 196, 160)))
        polys.append(([top, (X + sz, Y), (X + sz * 0.15, Y)], (156, 132, 100)))
        if sz > 12 * k:   # snow on the tallest
            polys.append(([(top[0] - sz * 0.25, top[1] + sz * 0.3), top, (top[0] + sz * 0.25, top[1] + sz * 0.3)], (246, 244, 236)))
    img = _batch(img, polys, k, off=(2, 3), blur=2, dark=0.4)
    # The compass rose, in the north-west sea.
    cx, cy, r = 52 * k, 52 * k, 28 * k
    rose = []
    for ang, ln in ((45, 0.55), (135, 0.55), (225, 0.55), (315, 0.55), (0, 1), (90, 1), (180, 1), (270, 1)):
        t = np.radians(ang)
        tip = (cx + np.sin(t) * r * ln, cy - np.cos(t) * r * ln)
        l = (cx + np.sin(t - np.pi / 2) * 6 * k, cy - np.cos(t - np.pi / 2) * 6 * k)
        rr = (cx + np.sin(t + np.pi / 2) * 6 * k, cy - np.cos(t + np.pi / 2) * 6 * k)
        rose.append(([l, tip, (cx, cy)], (236, 224, 190) if ang % 90 else (150, 52, 40)))
        rose.append(([(cx, cy), tip, rr], (200, 186, 150) if ang % 90 else (110, 36, 30)))
    rose.append(([(cx + np.cos(q) * 5 * k, cy + np.sin(q) * 5 * k) for q in np.linspace(0, 6.28, 14)], (236, 224, 190)))
    img = _batch(img, rose, k, off=(3, 4), blur=2.5, dark=0.4, clip=False)
    # Paper grain over it all.
    a = np.array(img, float)
    g = tile_noise(W, H, 40, 4102, 3) - 0.5
    fibre = np.random.default_rng(4103).normal(0, 0.5, (H, W))
    a[..., :3] *= (1 + (g * 2 + fibre * 0.4)[..., None] * 0.05)
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), "RGBA").convert("RGB")


def paper_sheet():
    """A sheet of cream drawing paper for the maps and the message boxes: a faint fibre and a
    few laid lines, tiling."""
    w = 512
    a = np.zeros((w, w, 3))
    a[...] = (236, 226, 196)
    g = tile_noise(w, w, 16, 4110, 4) - 0.5
    fibre = np.random.default_rng(4111).normal(0, 0.5, (w, w))
    a *= (1 + (g * 2.2 + fibre * 0.5)[..., None] * 0.045)
    for y in range(0, w, 16):   # laid lines, barely there
        a[y] *= 0.985
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), "RGB")


def world():
    world_map().save(OUT / "paper_world_map.png")
    paper_sheet().save(OUT / "paper_sheet.png")


# ---------------------------------------------------------------- the dungeons: a tunnel book

def _wrap_profile(rng, n, amp, freqs=(1, 2, 3, 5, 8)):
    """A jagged edge across the tile that meets itself at the sides: n heights, periodic."""
    t = np.arange(n) / n
    y = np.zeros(n)
    for f in freqs:
        y += np.sin(2 * np.pi * (f * t + rng.uniform(0, 1))) * amp * rng.uniform(0.3, 1.0) / f ** 0.6
    return y + rng.normal(0, amp * 0.08, n)


def d_rock(seed, pal, dark, bands=7, chips=(0, 0, 0), crack=True):
    """Rock as torn strata: bands of paper with ragged edges laid one over the next, a few chips of
    lighter stone and dark cracks; tiling both ways."""
    w = 256
    rng = np.random.default_rng(seed)
    c = Card(w, w, seed, bg=dark)
    n = 33
    xs = np.linspace(0, w, n, endpoint=False)
    step = w / bands
    layers = []
    for k in range(bands):
        top = k * step + rng.uniform(-6, 6)
        prof = _wrap_profile(rng, n, step * 0.32)
        col = shade(pal[k % len(pal)], rng.uniform(0.9, 1.08))
        layers.append((top, prof, col))
    for oy in (-w, 0, w):
        for top, prof, col in layers:
            for ox in (-w, 0, w):
                upper = [(ox + xs[i], oy + top + prof[i]) for i in range(n)] + [(ox + w, oy + top + prof[0])]
                lower = [(ox + w + 2, oy + top + step * 1.9), (ox - 2, oy + top + step * 1.9)]
                c.cut(upper + lower, col, off=(1.2, 2.6), dark=0.5, jitter=0.6)
    for k in range(18 if chips != (0, 0, 0) else 0):
        x, y = rng.uniform(0, w), rng.uniform(0, w)
        r = rng.uniform(4, 10)
        m = int(rng.integers(4, 7))
        a0 = rng.uniform(0, 6)
        pts = [(x + np.cos(a0 + 6.28 * j / m) * r * rng.uniform(0.6, 1.1), y + np.sin(a0 + 6.28 * j / m) * r * rng.uniform(0.5, 0.9)) for j in range(m)]
        col = shade(chips, rng.uniform(0.85, 1.15))
        for ox in (-w, 0, w):
            for oy in (-w, 0, w):
                c.cut([(px + ox, py + oy) for px, py in pts], col, off=(0.8, 1.4), dark=0.45)
    if crack:
        for k in range(3):
            x, y = rng.uniform(0, w), rng.uniform(0, w)
            pts = [(x, y)]
            for j in range(5):
                x += rng.uniform(-10, 10)
                y += rng.uniform(8, 18)
                pts.append((x, y))
            back = [(px + rng.uniform(1.5, 3), py) for px, py in reversed(pts)]
            for ox in (-w, 0, w):
                for oy in (-w, 0, w):
                    c.cut([(px + ox, py + oy) for px, py in pts + back], shade(dark, 0.7), shadow=False, jitter=0.3)
    return c


def d_blocks(seed, pal, mortar, rows=6, cols=3, chip=0.25, gap=4):
    """Dressed stone or brick: cut card blocks in courses, each a little askew, some with a corner
    torn off; tiling."""
    w = 256
    rng = np.random.default_rng(seed)
    c = Card(w, w, seed, bg=mortar)
    bh = w / rows
    bw = w / cols
    for r in range(rows):
        off = (r % 2) * bw / 2
        for k in range(-1, cols + 1):
            x0, y0 = k * bw + off + gap / 2, r * bh + gap / 2
            x1, y1 = x0 + bw - gap, y0 + bh - gap
            col = shade(pal[int(rng.integers(0, len(pal)))], rng.uniform(0.86, 1.1))
            j = 1.5
            pts = [(x0 + rng.uniform(-j, j), y0 + rng.uniform(-j, j)), (x1 + rng.uniform(-j, j), y0 + rng.uniform(-j, j)),
                   (x1 + rng.uniform(-j, j), y1 + rng.uniform(-j, j)), (x0 + rng.uniform(-j, j), y1 + rng.uniform(-j, j))]
            if rng.random() < chip:   # a torn corner
                i = int(rng.integers(0, 4))
                a, b = np.array(pts[i]), np.array(pts[(i + 1) % 4])
                p = a + (b - a) * rng.uniform(0.15, 0.3)
                q = np.array(pts[i]) + (np.array(pts[i - 1]) - np.array(pts[i])) * rng.uniform(0.2, 0.4)
                pts = pts[:i] + [tuple(q), tuple(p)] + pts[i + 1:]
            for ox in (-w, 0, w):
                c.cut([(px + ox, py) for px, py in pts], col, off=(1.4, 2.2), dark=0.5)
                if rng.random() < 0.3:   # a lighter scrap pasted on: wear
                    cx, cy = (x0 + x1) / 2 + ox + rng.uniform(-bw / 5, bw / 5), (y0 + y1) / 2 + rng.uniform(-bh / 6, bh / 6)
                    rr = min(bw, bh) * rng.uniform(0.12, 0.22)
                    c.ellipse(cx, cy, rr * 1.4, rr * 0.7, shade(col, 1.1), n=7, shadow=False, jitter=0.8)
    return c


def d_flags(seed, pal, mortar, n=2, size=128):
    """Flagstones: a few big irregular slabs of card per tile."""
    rng = np.random.default_rng(seed)
    c = Card(size, size, seed, bg=mortar)
    s = size / n
    for r in range(n):
        for k in range(n):
            x0, y0 = k * s + 2.5, r * s + 2.5
            x1, y1 = x0 + s - 5, y0 + s - 5
            j = s * 0.05
            col = shade(pal[int(rng.integers(0, len(pal)))], rng.uniform(0.88, 1.1))
            pts = [(x0 + rng.uniform(-j, j), y0 + rng.uniform(-j, j)), (x1 + rng.uniform(-j, j), y0 + rng.uniform(-j, j)),
                   (x1 + rng.uniform(-j, j), y1 + rng.uniform(-j, j)), (x0 + rng.uniform(-j, j), y1 + rng.uniform(-j, j))]
            c.cut(pts, col, off=(1, 1.6), dark=0.5)
            if rng.random() < 0.5:   # a crack: a sliver of the dark beneath
                a = (x0 + rng.uniform(0, s * 0.6), y0)
                b = (a[0] + rng.uniform(-8, 14), y0 + s * rng.uniform(0.4, 0.9))
                c.cut([a, b, (b[0] + 2, b[1]), (a[0] + 2.5, a[1])], mortar, shadow=False, jitter=0.4)
    return c


def d_earth(seed, base, stones, size=128, n=26):
    """A trodden earth floor: one sheet with gravel and flat stones cut and laid on it; tiling."""
    rng = np.random.default_rng(seed)
    c = Card(size, size, seed, bg=base)
    for k in range(n):
        x, y = rng.uniform(0, size), rng.uniform(0, size)
        r = rng.uniform(2, 9) if k % 4 else rng.uniform(9, 15)
        m = int(rng.integers(4, 7))
        a0 = rng.uniform(0, 6)
        pts = [(np.cos(a0 + 6.28 * j / m) * r * rng.uniform(0.7, 1.1), np.sin(a0 + 6.28 * j / m) * r * rng.uniform(0.6, 1.0)) for j in range(m)]
        col = shade(stones[k % len(stones)], rng.uniform(0.85, 1.15))
        for ox in (-size, 0, size):
            for oy in (-size, 0, size):
                c.cut([(x + ox + px, y + oy + py) for px, py in pts], col, off=(0.8, 1.2), dark=0.45, jitter=0.4)
    return c


def d_timber(rock):
    """The mine's rock with a pit prop and a cap beam of cut timber, pegged."""
    c = rock
    rng = np.random.default_rng(5011)
    wood = (120, 84, 52)
    c.cut([(-4, 10), (262, 4), (262, 34), (-4, 38)], wood, off=(2, 4), dark=0.6, jitter=0.8)
    for x0 in (8, 214):
        c.cut([(x0, 30), (x0 + 34, 30), (x0 + 32, 262), (x0 + 2, 262)], shade(wood, rng.uniform(0.85, 1.0)), off=(3, 2), dark=0.6, jitter=0.8)
        for y in range(60, 256, 46):   # the grain: thin slivers of darker card
            c.line((x0 + 8, y), (x0 + 10, y + 30), 2, shade(wood, 0.72), shadow=False)
        c.ellipse(x0 + 17, 22, 3, 3, (60, 44, 30), n=6, shadow=False)
    return c


def mine_mouth():
    """The mouth of the mines, seen from inside: daylight through a timbered opening in the rock,
    the cart track running out and down the slope, green hills and Lehan's roofs far off."""
    rng = np.random.default_rng(5060)
    c = Card(256, 256, 5060, bg=SKY)
    for cx, cy, rx in ((70, 58, 26), (92, 50, 20), (112, 60, 22), (196, 84, 18), (212, 78, 14)):   # paper clouds
        c.ellipse(cx, cy, rx, rx * 0.55, (246, 244, 236), n=14, off=(0.8, 1.2), dark=0.18)
    c.cut([(-4, 150), (40, 128), (96, 138), (150, 118), (210, 132), (262, 122), (262, 180), (-4, 180)], (132, 158, 150), off=(0.8, 1.0), dark=0.2)
    for k in range(6):   # Lehan, far off on its hill: a huddle of red roofs and a tower
        x = 160 + k * 7
        y = 130 - (k % 3) * 2
        c.rect(x, y, x + 6, y + 6, (224, 210, 186), shadow=False)
        c.cut([(x - 1, y), (x + 3, y - 5), (x + 7, y)], (178, 84, 58), shadow=False)
    c.rect(180, 116, 185, 130, (200, 192, 176), shadow=False)
    c.cut([(-4, 170), (60, 150), (128, 160), (200, 146), (262, 156), (262, 262), (-4, 262)], (112, 146, 84), off=(1, 1.4), dark=0.22)
    c.cut([(-4, 196), (80, 178), (170, 190), (262, 176), (262, 262), (-4, 262)], (136, 168, 98), off=(1, 1.4), dark=0.22)
    # The track: beaten earth going away down the slope, with the rails of the cart road on it.
    c.cut([(116, 158), (132, 158), (190, 262), (60, 262)], (184, 160, 120), off=(1, 1.4), dark=0.2)
    for a, b in (((121, 160), (94, 262)), ((127, 160), (156, 262))):
        c.line(a, b, 2.4, (86, 70, 58), shadow=False)
    for y in range(176, 262, 14):   # sleepers
        t = (y - 158) / 104
        c.line((121 - 27 * t - 4, y), (127 + 29 * t + 4, y), 2 + t * 2, (110, 80, 54), shadow=False)
    # The rock round the opening, cut ragged, and the timber frame that holds it up.
    rock = [(122, 92, 66), (138, 104, 72), (108, 80, 58)]
    edge = []
    for k in range(9):   # the opening's outline, going round, a little uneven
        a = np.pi + np.pi * k / 8
        edge.append((128 + np.cos(a) * (96 + rng.uniform(-6, 6)), 120 + np.sin(a) * (96 + rng.uniform(-6, 6))))
    c.cut([(-4, -4), (262, -4), (262, 262), (236, 262)] + [(224 + rng.uniform(-4, 4), 120 + (262 - 120) * (1 - k / 4)) for k in range(4)]
          + edge[::-1][:-1] + [(32 + rng.uniform(-4, 4), 120 + (262 - 120) * k / 4) for k in range(4)] + [(20, 262), (-4, 262)],
          rock[0], off=(2.4, 3.0), dark=0.5, jitter=1.2, clip=False)
    for k in range(10):   # chips in the rock either side of the frame
        x, y = rng.choice([rng.uniform(-6, 12), rng.uniform(226, 244)]), rng.uniform(56, 250)
        c.cut([(x, y), (x + rng.uniform(10, 22), y + rng.uniform(-3, 3)), (x + rng.uniform(4, 12), y + rng.uniform(5, 10))], rock[k % 3], off=(1, 1.4), dark=0.3)
    wood = (120, 84, 52)
    for x0 in (30, 196):
        c.cut([(x0, 34), (x0 + 30, 34), (x0 + 28, 262), (x0 + 2, 262)], shade(wood, rng.uniform(0.85, 1.0)), off=(3, 2), dark=0.6, jitter=0.8)
        for y in range(64, 256, 46):
            c.line((x0 + 8, y), (x0 + 10, y + 30), 2, shade(wood, 0.72), shadow=False)
    c.cut([(14, 22), (242, 18), (242, 46), (14, 50)], wood, off=(2, 4), dark=0.6, jitter=0.8)
    for x in (45, 211):
        c.ellipse(x, 34, 3, 3, (60, 44, 30), n=6, shadow=False)
    return c


def d_vines(c, seed, count=6):
    """Hanging vines of cut leaves over a wall."""
    rng = np.random.default_rng(seed)
    for k in range(count):
        x = rng.uniform(0, 256)
        y = -10
        end = rng.uniform(110, 250)
        while y < end:
            for ox in (-256, 0, 256):
                xx = x + ox
                a = rng.uniform(-0.9, 0.9) + (np.pi / 2)
                L = rng.uniform(9, 14)
                tip = (xx + np.cos(a) * L * rng.choice([-1, 1]), y + np.sin(a) * L * 0.6)
                mid = ((xx + tip[0]) / 2, (y + tip[1]) / 2)
                nrm = np.array([-(tip[1] - y), tip[0] - xx]) / (L + 1e-9) * 3.5
                col = shade((74, 112, 58), rng.uniform(0.8, 1.2))
                c.cut([(xx, y), tuple(np.array(mid) + nrm), tip, tuple(np.array(mid) - nrm)], col, off=(1, 1.6), dark=0.4, jitter=0.3)
            x += rng.uniform(-3, 3)
            y += rng.uniform(6, 10)
    return c


def d_wing(seed, back, front, kind="rock", w=256):
    """A tunnel-book frame for the passages: two side wings and a top border cut from card, the
    middle open (transparent), hung across the passage at every step so the way ahead reads as layer
    behind layer going off into the dark. kind: rock (ragged), block (stepped stones) or brick."""
    rng = np.random.default_rng(seed)
    c = Card(w, w, seed)
    def side(x_out, sign, depth, col, n=14):
        pts = [(x_out, w + 4), (x_out, -4)]
        for i in range(n + 1):
            y = -4 + (w + 8) * i / n
            if kind == "rock":
                dx = depth * (0.55 + 0.45 * np.sin(i * 1.7 + seed) * rng.uniform(0.4, 1.0)) + rng.uniform(-6, 6)
            else:
                dx = depth * (1.0 if (i // 2) % 2 == 0 else 0.6)
            pts.append((x_out + sign * dx, y))
        pts.append((x_out + sign * depth * 0.5, w + 4))
        return pts
    def top(depth, col, n=12):
        pts = [(-4, -4), (w + 4, -4)]
        for i in range(n + 1):
            x = w + 4 - (w + 8) * i / n
            if kind == "rock":
                dy = depth * (0.5 + 0.5 * np.abs(np.sin(i * 0.9 + seed))) * rng.uniform(0.6, 1.1)
                dy += depth * 0.8 * np.exp(-((x - w / 2) / (w * 0.35)) ** 2) * -0.6
            else:
                dy = depth * (1.0 if (i // 2) % 2 == 0 else 0.7)
            pts.append((x, -4 + dy))
        return pts
    if kind == "rock":
        c.cut(top(60, back), back, jitter=1.2)
        c.cut(side(-4, 1, 48, back), back, jitter=1.2)
        c.cut(side(w + 4, -1, 48, back), back, jitter=1.2)
        c.cut(top(40, front), front, off=(2, 4), dark=0.55, jitter=1.0)
        c.cut(side(-4, 1, 30, front), front, off=(3, 2), dark=0.55, jitter=1.0)
        c.cut(side(w + 4, -1, 30, front), front, off=(-3, 2), dark=0.55, jitter=1.0)
    else:
        # a dressed arch: stones round a pointed or round head, cut as separate blocks
        c.cut([(-4, -4), (w + 4, -4), (w + 4, w + 4), (w - 26, w + 4), (w - 26, 70), (w / 2, 24), (26, 70), (26, w + 4), (-4, w + 4)],
              back, jitter=0.8)
        for i in range(9):   # voussoirs round the head
            a0, a1 = np.pi + np.pi * i / 9, np.pi + np.pi * (i + 1) / 9
            r0, r1 = w * 0.40, w * 0.50
            cx, cy = w / 2, 104
            pts = [(cx + np.cos(a0) * r0, cy + np.sin(a0) * r0 * 0.9), (cx + np.cos(a0) * r1, cy + np.sin(a0) * r1 * 0.9),
                   (cx + np.cos(a1) * r1, cy + np.sin(a1) * r1 * 0.9), (cx + np.cos(a1) * r0, cy + np.sin(a1) * r0 * 0.9)]
            pts = [(x + (0.5 if x > cx else -0.5), y) for x, y in pts]
            c.cut(pts, shade(front, rng.uniform(0.9, 1.1)), off=(1.5, 3), dark=0.55)
        for x0, x1 in ((-4, 26), (w - 26, w + 4)):   # the jambs, block on block
            y = 104
            while y < w:
                hgt = rng.uniform(26, 40)
                c.rect(x0 + (2 if x0 > 0 else 0), y + 2, x1 - (2 if x0 < 0 else 0), y + hgt, shade(front, rng.uniform(0.88, 1.1)), off=(1.5, 2.5), dark=0.55)
                y += hgt + 2
        # clear the opening to the round head
        m = Image.new("L", c.img.size, 0)
        r = w * 0.40 * SS
        cx, cy = w / 2 * SS, 104 * SS
        pts = [(cx + np.cos(np.pi + np.pi * i / 24) * r, cy + np.sin(np.pi + np.pi * i / 24) * r * 0.9) for i in range(25)]
        pts += [(cx + r, (w + 4) * SS), (cx - r, (w + 4) * SS)]
        ImageDraw.Draw(m).polygon(pts, fill=255)
        a = np.array(c.img)
        a[..., 3] = np.where(np.array(m) > 0, 0, a[..., 3])
        c.img = Image.fromarray(a, "RGBA")
    return c


def _kmeans(px, k, seed, iters=12):
    rng = np.random.default_rng(seed)
    lum = px @ np.array([0.3, 0.59, 0.11])
    order = np.argsort(lum)
    cent = np.array([px[order[int(len(order) * (i + 0.5) / k)]] for i in range(k)], float)
    for _ in range(iters):
        d = ((px[:, None, :] - cent[None, :, :]) ** 2).sum(-1)
        lab = d.argmin(1)
        for i in range(k):
            if (lab == i).any():
                cent[i] = px[lab == i].mean(0)
    return cent, lab


def paperize(name, k=5, blur=2.0, lit=None, size=256):
    """An existing painted texture recut as paper: smoothed, reduced to k flat colours, and laid as
    layers of card, lightest on top, each throwing a soft shadow on the darker layer below.
    `lit`: a colour for the darkest layer instead (the carvings that glow)."""
    src = Image.open(OUT / f"{name}.png").convert("RGB").resize((size * SS, size * SS), Image.BICUBIC)
    src = src.filter(ImageFilter.GaussianBlur(blur * SS))
    a = np.array(src, float)
    h, w = a.shape[:2]
    small = a[::4, ::4].reshape(-1, 3)
    cent, _ = _kmeans(small, k, 77)
    d = ((a.reshape(-1, 3)[:, None, :] - cent[None]) ** 2).sum(-1)
    lab = d.argmin(1).reshape(h, w)
    lum = cent @ np.array([0.3, 0.59, 0.11])
    rank = np.argsort(np.argsort(lum))   # cluster -> rank, 0 darkest
    rk = rank[lab].astype(np.uint8)
    rk = np.array(Image.fromarray(rk * 40).filter(ImageFilter.ModeFilter(7)), int) // 40
    cols = cent[np.argsort(lum)]
    if lit is not None:
        cols[0] = lit
    out = np.zeros((h, w, 3))
    out[:] = cols[0]
    for i in range(1, k):
        m = (rk >= i).astype(float)
        sh = Image.fromarray((m * 255).astype(np.uint8)).transform((w, h), Image.AFFINE, (1, 0, -1.5 * SS, 0, 1, -2.5 * SS))
        sh = np.array(sh.filter(ImageFilter.GaussianBlur(1.8 * SS)), float) / 255
        out *= (1 - 0.45 * sh * (1 - m))[..., None]
        out = np.where(m[..., None] > 0, cols[i], out)
    img = Image.fromarray(np.clip(out, 0, 255).astype(np.uint8), "RGB").convert("RGBA")
    c = Card(size, size, hash(name) % 9999)
    c.img = img
    return c.finish(0.06).convert("RGB")


def overlay_lines(base, name, mode="dark", col=(30, 30, 34), thr=0.07, light_edge=True, ref=None):
    """Lift the drawn lines (carvings, scratched pictures, chalk tallies) off a painted texture and
    lay them on a paper card: dark grooves cut into it, or (`light`) pale chalk marks pasted on."""
    src = np.array(Image.open(OUT / f"{name}.png").convert("L").resize((256 * SS, 256 * SS), Image.BICUBIC), float) / 255
    if ref:   # the plain wall the picture was drawn on: the lines are what differs
        mean = np.array(Image.open(OUT / f"{ref}.png").convert("L").resize((256 * SS, 256 * SS), Image.BICUBIC), float) / 255
    else:
        mean = np.array(Image.fromarray((src * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(7 * SS)), float) / 255
    diff = (mean - src) if mode == "dark" else (src - mean)
    m = Image.fromarray(((diff > thr) * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(3)).filter(ImageFilter.GaussianBlur(0.8 * SS))
    m = np.array(m, float) / 255 > 0.5
    a = np.array(base.img, float)
    if light_edge:   # the lit lip of a groove, or the shadow under a pasted mark
        sh = np.roll(np.roll(m, int(1.2 * SS), 0), int(0.8 * SS), 1) & ~m
        k = 1.35 if mode == "dark" else 0.55
        a[sh, :3] = np.clip(a[sh, :3] * k, 0, 255)
    a[m, :3] = col
    base.img = Image.fromarray(a.astype(np.uint8), "RGBA")
    return base


def ward_slab(seed, kind, lit=False):
    """A ward carving on a slab of the gaol's blue stone: chain rings, the eye, or the seal; cut
    as grooves, or glowing blue when touched in the right order."""
    c = d_flags(seed, [(92, 98, 116)], (26, 28, 34), n=1, size=256)
    groove = (140, 200, 255) if lit else (34, 36, 44)
    def ring(cx, cy, rx, ry, wdt):
        c.ellipse(cx, cy, rx + wdt, ry + wdt, groove, n=36, shadow=False, jitter=0.3)
        c.ellipse(cx, cy, rx - wdt, ry - wdt, shade((92, 98, 116), 1.02), n=36, off=(1, 1.6), dark=0.5, jitter=0.3)
    if kind == "chain":
        for i in range(4):
            ring(128, 66 + i * 42, 22, 20, 3.5)
    elif kind == "eye":
        c.cut([(40, 128), (128, 88), (216, 128), (128, 168)], groove, shadow=False, jitter=0.3)
        c.cut([(52, 128), (128, 96), (204, 128), (128, 160)], (92, 98, 116), off=(1, 1.6), dark=0.5, jitter=0.3)
        c.ellipse(128, 128, 18, 18, groove, n=24, shadow=False)
        c.ellipse(128, 128, 8, 8, (92, 98, 116), n=16, off=(1, 1.6), dark=0.5)
        c.rect(36, 125, 220, 131, groove, shadow=False)
    else:
        ring(128, 128, 56, 56, 4)
        ring(128, 128, 24, 24, 4)
        c.rect(125, 40, 131, 216, groove, shadow=False)
    if lit:   # a cold halo pasted round the cut lines
        a = np.array(c.img, float)
        m = (np.abs(a[..., :3] - np.array(groove)).sum(-1) < 30).astype(np.uint8) * 255
        halo = np.array(Image.fromarray(m).filter(ImageFilter.GaussianBlur(5 * SS)), float) / 255
        a[..., :3] = a[..., :3] * (1 - halo[..., None] * 0.6) + np.array([110, 170, 240]) * halo[..., None] * 0.6
        a[m > 0, :3] = groove
        c.img = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), "RGBA")
    return c


def dungeons():
    S = lambda c: c.finish(0.06).convert("RGB")
    mine_pal = [(122, 92, 66), (138, 104, 72), (108, 80, 58), (146, 116, 82)]
    S(d_rock(5001, mine_pal, (46, 32, 24), chips=(170, 140, 100))).save(OUT / "paper_mine_rock.png")
    S(d_timber(d_rock(5001, mine_pal, (46, 32, 24), chips=(170, 140, 100)))).save(OUT / "paper_mine_timber.png")
    dig_pal = [(132, 122, 104), (118, 110, 96), (146, 134, 112), (124, 114, 100)]
    S(d_rock(5002, dig_pal, (44, 40, 34), chips=(176, 168, 150))).save(OUT / "paper_dig_rock.png")
    vein = d_rock(5002, dig_pal, (44, 40, 34), chips=(176, 168, 150))
    rng = np.random.default_rng(5003)
    for x in range(-10, 270, 9):   # a seam of ore: a band of dark card set with chips of gold and silver
        y = 130 + 26 * np.sin(x / 40)
        vein.cut([(x, y - 10), (x + 11, y - 12 + 26 * np.sin((x + 11) / 40) - 26 * np.sin(x / 40)), (x + 11, y + 12), (x, y + 10)], (54, 46, 40), shadow=False, jitter=0.6)
    for k in range(46):
        x = rng.uniform(0, 256)
        y = 130 + 26 * np.sin(x / 40) + rng.uniform(-9, 9)
        col = [(232, 196, 92), (214, 214, 220), (200, 168, 80)][k % 3]
        r = rng.uniform(2.5, 5)
        vein.cut([(x - r, y), (x, y - r), (x + r, y), (x, y + r * 0.8)], col, off=(0.8, 1.2), dark=0.5)
    S(vein).save(OUT / "paper_ore_vein.png")
    S(d_rock(5004, [(70, 66, 62), (60, 56, 54), (78, 72, 66)], (24, 22, 20), bands=6, crack=False)).save(OUT / "paper_rock.png")
    S(d_rock(5005, [(112, 116, 120), (98, 104, 110), (124, 126, 128), (104, 108, 112)], (34, 36, 40), chips=(150, 154, 160))).save(OUT / "paper_try2.png")
    S(d_blocks(5006, [(96, 102, 118), (86, 92, 108), (104, 108, 122)], (26, 28, 34), rows=5, cols=3)).save(OUT / "paper_jail_stone.png")
    temple = d_blocks(5007, [(132, 146, 136), (120, 134, 126), (142, 152, 140)], (36, 44, 40), rows=4, cols=2)
    S(temple).save(OUT / "paper_temple_wall.png")
    S(d_vines(d_blocks(5007, [(132, 146, 136), (120, 134, 126), (142, 152, 140)], (36, 44, 40), rows=4, cols=2), 5008)).save(OUT / "paper_vine_wall.png")
    S(d_blocks(5009, [(150, 72, 52), (132, 62, 46), (160, 84, 60), (120, 58, 44)], (40, 26, 22), rows=10, cols=4, chip=0.15, gap=3)).save(OUT / "paper_drain_brick.png")
    S(d_blocks(5010, [(56, 110, 106), (48, 96, 94), (66, 120, 112)], (16, 34, 34), rows=6, cols=3)).save(OUT / "paper_deep_wall.png")
    S(d_flags(5012, [(98, 104, 118), (88, 94, 108)], (26, 28, 34))).save(OUT / "paper_jail_floor.png")
    S(d_flags(5013, [(118, 132, 122), (108, 122, 114)], (34, 42, 38))).save(OUT / "paper_temple_floor.png")
    S(d_vines(d_flags(5014, [(132, 136, 112), (120, 126, 104)], (52, 56, 40), n=3, size=256), 5015, 0)).save(OUT / "paper_shrine_floor.png")
    S(d_flags(5016, [(96, 84, 74), (86, 76, 68)], (30, 24, 22))).save(OUT / "paper_drain_floor.png")
    S(d_flags(5017, [(150, 136, 118), (138, 126, 110)], (52, 46, 40))).save(OUT / "paper_floor_tiles.png")
    S(d_earth(5018, (110, 84, 62), [(142, 112, 82), (90, 68, 50), (156, 128, 96)])).save(OUT / "paper_mine_floor.png")
    S(d_earth(5019, (118, 110, 96), [(150, 140, 122), (96, 88, 76), (164, 154, 134)])).save(OUT / "paper_dig_floor.png")
    deep = d_earth(5020, (54, 70, 58), [(70, 92, 76), (44, 58, 50)], n=14)
    rng = np.random.default_rng(5021)
    for k in range(12):   # pale cave mushrooms
        x, y = rng.uniform(8, 120), rng.uniform(8, 120)
        deep.ellipse(x, y, 5, 3.2, (214, 204, 176), n=10, a0=np.pi, a1=2 * np.pi, off=(0.8, 1.2))
        deep.rect(x - 1.2, y, x + 1.2, y + 4, (196, 186, 160), shadow=False)
    S(deep).save(OUT / "paper_deep_floor.png")
    mine_mouth().finish(0.06).convert("RGB").save(OUT / "paper_mine_mouth.png")
    for name, k in (("mine_door", 5), ("tomb_gate", 5), ("shrine_carving", 6), ("shrine_door", 6), ("shrine_door_open", 6),
                    ("temple_steps", 6), ("drain_bricked", 5), ("sea_gate", 6), ("shell_record", 6)):
        paperize(name, k).save(OUT / f"paper_{name}.png")
    temple_pal = ([(132, 146, 136), (120, 134, 126), (142, 152, 140)], (36, 44, 40))
    for name in ("reign_east", "reign_west"):
        S(overlay_lines(d_blocks(5030, *temple_pal, rows=4, cols=2), name, col=(36, 44, 40))).save(OUT / f"paper_{name}.png")
    brick = ([(150, 72, 52), (132, 62, 46), (160, 84, 60), (120, 58, 44)], (40, 26, 22))
    S(overlay_lines(d_blocks(5031, *brick, rows=10, cols=4, chip=0.15, gap=3), "drain_drawing", col=(28, 18, 16), thr=0.08, ref="drain_brick")).save(OUT / "paper_drain_drawing.png")
    S(overlay_lines(d_blocks(5032, *brick, rows=10, cols=4, chip=0.15, gap=3), "drain_tally", mode="light", col=(222, 210, 180), thr=0.12)).save(OUT / "paper_drain_tally.png")
    S(overlay_lines(d_flags(5033, [(92, 98, 116)], (26, 28, 34), n=1, size=256), "ward_words", col=(34, 36, 44), thr=0.06)).save(OUT / "paper_ward_words.png")
    for i, name in enumerate(("chain", "eye", "seal")):
        S(ward_slab(5040 + i, name)).save(OUT / f"paper_ward_{name}.png")
        S(ward_slab(5040 + i, name, lit=True)).save(OUT / f"paper_ward_{name}_lit.png")
    wings = {"mine": ((70, 50, 36), (112, 84, 60), "rock"), "dig": ((66, 60, 52), (116, 108, 94), "rock"),
             "cave": ((58, 60, 64), (100, 104, 110), "rock"), "jail": ((40, 42, 50), (92, 98, 114), "block"),
             "temple": ((50, 60, 56), (124, 138, 128), "block"), "brick": ((56, 34, 28), (140, 68, 50), "block"),
             "deep": ((24, 46, 46), (58, 108, 104), "block")}
    for key, (back, front, kind) in wings.items():
        for v in range(3 if kind == "rock" else 1):
            d_wing(5100 + v * 7 + len(key), back, front, kind).finish(0.06).save(OUT / f"paper_wing_{key}_{v}.png")



# ---------------------------------------------------------------- the dungeons' props: cut-outs

WOOD = (118, 80, 48)
D_IRON = (58, 60, 66)
D_BONE = (222, 212, 186)


def _stones(c, x0, x1, base_y, top_y, pal, rng, n=26, rmin=12, rmax=30):
    """A heap of broken stone: jagged pieces piled from the sides up to a crown."""
    body = [(x0 + (x1 - x0) * t, base_y - (base_y - top_y) * 0.8 * (1 - (2 * t - 1) ** 2) + rng.uniform(-4, 4)) for t in np.linspace(0, 1, 16)]
    c.cut(body, shade(pal[0], 0.62), off=(2, 3), dark=0.5, jitter=1.5)
    for k in range(n):
        t = rng.uniform(0, 1)
        x = x0 + (x1 - x0) * t
        hump = 1 - (2 * t - 1) ** 2
        y = base_y - (base_y - top_y) * 0.85 * hump * rng.uniform(0.5, 1.0)
        r = rng.uniform(rmin, rmax)
        m = int(rng.integers(4, 7))
        a0 = rng.uniform(0, 6)
        pts = [(x + np.cos(a0 + 6.28 * j / m) * r * rng.uniform(0.7, 1.1), y + np.sin(a0 + 6.28 * j / m) * r * rng.uniform(0.5, 0.8)) for j in range(m)]
        pts = [(px, min(py, base_y)) for px, py in pts]
        c.cut(pts, shade(pal[k % len(pal)], rng.uniform(0.85, 1.15)), off=(1.5, 2.5), dark=0.45, jitter=0.8)


def _bone(c, a, b, w=5, col=D_BONE):
    c.line(a, b, w, col, off=(1, 1.5), dark=0.4)
    for p in (a, b):
        c.ellipse(p[0], p[1], w * 0.8, w * 0.8, col, n=8, shadow=False)


def _skull(c, x, y, s=1.0):
    c.ellipse(x, y, 14 * s, 12 * s, D_BONE, n=14, off=(1, 1.6), dark=0.4)
    c.rect(x - 8 * s, y + 6 * s, x + 8 * s, y + 14 * s, D_BONE, shadow=False)
    for ex in (-5, 5):
        c.ellipse(x + ex * s, y + 1 * s, 3.5 * s, 3 * s, (40, 34, 30), n=8, shadow=False)


def prop_chest(open_, style):
    c = Card(256, 200, 6001 + open_ + len(style))
    rng = c.rng
    body = {"wood": WOOD, "stone": (128, 138, 122), "brick": (150, 74, 54)}[style]
    band = D_IRON if style == "wood" else shade(body, 0.7)
    if open_:   # the lid thrown back, the inside empty and dark
        c.cut([(34, 92), (222, 92), (232, 26), (24, 26)], shade(body, 0.85), jitter=0.8)
        c.rect(32, 84, 224, 102, (30, 22, 18), shadow=False)
    c.rect(28, 96, 228, 194, body, off=(2, 3), dark=0.5)
    if style == "wood":
        for x in (60, 100, 140, 180):
            c.line((x, 100), (x, 190), 2, shade(body, 0.75), shadow=False)
        for x in (36, 206):
            c.rect(x, 96, x + 14, 194, band, off=(1, 1.5))
    elif style == "brick":
        for r in range(4):
            y = 100 + r * 24
            for k in range(5):
                x = 32 + k * 40 + (r % 2) * 20
                c.rect(max(32, x), y, min(224, x + 36), y + 20, shade(body, rng.uniform(0.85, 1.1)), off=(1, 1.4), dark=0.4)
    else:
        c.rect(40, 110, 216, 180, shade(body, 0.9), off=(1, 1.6))
        c.ellipse(128, 145, 18, 18, shade(body, 0.75), n=14, shadow=False)
    if not open_:
        c.cut([(24, 100), (24, 70), (60, 56), (196, 56), (232, 70), (232, 100)], shade(body, 1.08), off=(2, 3), dark=0.5)
        if style == "wood":
            c.rect(36, 58, 50, 100, band, off=(1, 1.5))
            c.rect(206, 58, 220, 100, band, off=(1, 1.5))
            c.rect(116, 88, 140, 116, (190, 160, 90), off=(1, 1.5))
    return c


def prop_cart():
    c = Card(320, 240, 6010)
    rng = c.rng
    c.rect(-4, 220, 324, 228, D_IRON, shadow=False)
    _stones(c, 50, 270, 92, 26, [(110, 104, 96), (90, 86, 80), (130, 122, 110)], rng, n=22, rmin=10, rmax=20)
    for k in range(9):
        x, y = rng.uniform(70, 250), rng.uniform(40, 86)
        c.cut([(x - 4, y), (x, y - 4), (x + 4, y), (x, y + 3)], (232, 196, 92), off=(0.8, 1.2))
    c.cut([(30, 80), (290, 80), (270, 190), (50, 190)], WOOD, off=(2, 3), dark=0.5)
    for y in (108, 136, 164):
        c.line((40, y), (280, y), 2, shade(WOOD, 0.72), shadow=False)
    for x in (34, 270):
        c.cut([(x, 80), (x + 16, 80), (x + 12, 190), (x + 4, 190)], D_IRON, off=(1, 1.5))
    for x in (96, 224):
        c.ellipse(x, 196, 28, 28, D_IRON, n=20, off=(2, 3), dark=0.5)
        c.ellipse(x, 196, 10, 10, (96, 98, 104), n=12, shadow=False)
    return c


def prop_camp():
    c = Card(256, 120, 6011)
    rng = c.rng
    c.ellipse(128, 86, 92, 26, (40, 34, 30), n=24, shadow=False)
    for k in range(10):
        x, y = 128 + rng.uniform(-60, 60), 86 + rng.uniform(-14, 10)
        c.cut([(x - 6, y), (x, y - 4), (x + 7, y), (x, y + 3)], [(240, 140, 60), (200, 80, 40), (90, 80, 72)][k % 3], shadow=False)
    c.line((110, 88), (150, 70), 7, (70, 50, 34), off=(1, 1.5))
    c.line((150, 90), (106, 72), 7, (82, 58, 38), off=(1, 1.5))
    c.cut([(116, 76), (124, 40), (130, 60), (136, 30), (144, 76)], (244, 168, 72), off=(1, 1.5), dark=0.3)
    c.cut([(124, 76), (130, 54), (136, 76)], (252, 222, 140), shadow=False)
    for i in range(9):   # the ring of stones, the front ones last
        a = np.pi * 0.05 + np.pi * 0.9 * i / 8
        for side in (-1, 1):
            x, y = 128 + np.cos(a) * 100 * side, 84 + np.sin(a) * 26
            r = rng.uniform(13, 18)
            c.cut([(x - r, y + 8), (x - r * 0.7, y - r * 0.6), (x + r * 0.5, y - r * 0.7), (x + r, y + 8)],
                  shade((110, 102, 94), rng.uniform(0.8, 1.15)), off=(1.5, 2), dark=0.45)
    return c


def prop_lift(working):
    c = Card(300, 420, 6012 + working)
    for x in (24, 256):
        c.rect(x, 0, x + 20, 420, D_IRON, off=(2, 2), dark=0.5)
    c.rect(10, 0, 290, 22, shade(D_IRON, 1.15), off=(2, 3), dark=0.5)
    c.ellipse(150, 16, 18, 18, (96, 98, 104), n=14, off=(1, 1.5))
    if working:
        c.line((150, 22), (150, 372), 3, (176, 150, 100))
        c.rect(20, 372, 280, 404, WOOD, off=(2, 3), dark=0.5)
        for x in (70, 130, 190, 240):
            c.line((x, 374), (x, 402), 2, shade(WOOD, 0.7), shadow=False)
        c.line((150, 60), (40, 372), 2, (150, 128, 90), shadow=False)
        c.line((150, 60), (260, 372), 2, (150, 128, 90), shadow=False)
    else:   # the cage down and smashed, the rope cut
        c.line((150, 22), (156, 170), 3, (176, 150, 100))
        c.cut([(150, 168), (162, 168), (158, 182)], (176, 150, 100), shadow=False)
        c.cut([(20, 404), (40, 380), (280, 396), (276, 418), (24, 418)], WOOD, off=(2, 3), dark=0.5)
        c.line((60, 400), (110, 330), 10, shade(WOOD, 0.9))
    return c


def prop_ladder(kind):
    c = Card(128, 512, 6014 + len(kind))
    col = WOOD if kind == "wood" else (70, 62, 56)
    for x in (18, 98):
        c.rect(x, -4, x + 12, 516, col, off=(2, 2), dark=0.5, jitter=0.6)
    for y in range(30, 512, 62):
        c.rect(24, y, 104, y + 10, shade(col, 1.1), off=(1.5, 2.5), dark=0.5)
    return c


def prop_lever(down):
    c = Card(160, 256, 6016 + down)
    c.rect(48, 80, 112, 200, (92, 76, 58), off=(2, 3), dark=0.5)
    for y in (92, 188):
        c.ellipse(80, y, 4, 4, D_IRON, n=6, shadow=False)
    if down:
        c.line((80, 140), (124, 236), 10, D_IRON, off=(2, 3), dark=0.5)
        c.ellipse(126, 238, 12, 12, (40, 40, 44), n=12)
    else:
        c.line((80, 140), (124, 30), 10, D_IRON, off=(2, 3), dark=0.5)
        c.ellipse(126, 26, 12, 12, (40, 40, 44), n=12)
    c.ellipse(80, 140, 10, 10, (96, 98, 104), n=10)
    return c


def prop_wheel():
    c = Card(256, 256, 6018)
    c.rect(118, -4, 138, 128, (70, 72, 78), off=(1, 1.5))
    for i in range(8):
        a = i * np.pi / 4
        c.line((128, 128), (128 + np.cos(a) * 92, 128 + np.sin(a) * 92), 9, D_IRON, off=(1.5, 2.5), dark=0.45)
    c.ellipse(128, 128, 104, 104, D_IRON, n=40, off=(2, 3), dark=0.5)
    c.ellipse(128, 128, 88, 88, (0, 0, 0, 0), n=40, shadow=False)
    for i in range(8):   # the spokes again, over the cleared middle
        a = i * np.pi / 4
        c.line((128, 128), (128 + np.cos(a) * 92, 128 + np.sin(a) * 92), 9, shade(D_IRON, 1.1), shadow=False)
    c.ellipse(128, 128, 22, 22, (96, 98, 104), n=16, off=(1.5, 2))
    return c


def prop_warden():
    c = Card(240, 420, 6020)
    plate, edge = (48, 52, 64), (96, 102, 118)
    for x0 in (66, 124):   # legs
        c.cut([(x0, 250), (x0 + 50, 250), (x0 + 46, 404), (x0 + 4, 404)], plate, off=(2, 3), dark=0.5)
        c.rect(x0 - 4, 330, x0 + 54, 350, edge, off=(1, 2))
        c.cut([(x0 - 6, 404), (x0 + 56, 404), (x0 + 56, 418), (x0 - 10, 418)], shade(plate, 0.8))
    c.cut([(52, 96), (188, 96), (176, 260), (64, 260)], plate, off=(2, 3), dark=0.5)   # the body
    for y in (140, 180, 220):
        c.line((62, y), (180, y), 4, edge, shadow=False)
    c.cut([(78, 180), (162, 180), (150, 300), (90, 300)], (60, 40, 44), off=(1.5, 2))   # tabard
    for x, s in ((40, -1), (200, 1)):   # pauldrons and arms
        c.ellipse(x, 104, 34, 22, edge, n=16, off=(2, 3), dark=0.5)
        c.cut([(x - 16, 110), (x + 16, 110), (x + 12 * 1, 240), (x - 12, 240)], plate, off=(1.5, 2.5))
    c.rect(200, 196, 212, 246, (60, 46, 36), off=(1, 1.5))   # the great sword, point down by its side
    c.rect(180, 240, 232, 252, (110, 100, 80), off=(1, 1.5))
    c.cut([(200, 252), (212, 252), (210, 404), (206, 414), (202, 404)], (156, 162, 174), off=(2, 3), dark=0.5)
    c.ellipse(206, 230, 16, 13, edge, n=12)
    c.cut([(92, 30), (148, 30), (156, 94), (84, 94)], plate, off=(2, 3), dark=0.5)   # the helm
    c.cut([(84, 30), (156, 30), (120, 4)], edge, off=(1, 2))
    c.rect(94, 54, 146, 64, (12, 14, 20), shadow=False)
    for x in (106, 134):
        c.ellipse(x, 59, 6, 4, (170, 220, 255), n=10, shadow=False)
    return c


def prop_rubble(pal, seed, w=420, h=200, bodies=False):
    c = Card(w, h, seed)
    rng = c.rng
    _stones(c, 20, w - 20, h - 6, 30, pal, rng, n=34, rmin=14, rmax=36)
    if bodies:   # the dead, wrapped in their cloaks, at the foot of the heap
        for x, col, ang in ((110, (86, 64, 44), 0.08), (290, (66, 66, 84), -0.06)):
            pts = [(x - 90, h - 8), (x - 84, h - 34), (x + 70, h - 40 + ang * 100), (x + 90, h - 14)]
            c.cut(pts, col, off=(2, 3), dark=0.5)
            c.ellipse(x + 92, h - 26, 16, 14, shade(col, 0.8), n=12)
    return c


def prop_bricks(seed):
    c = Card(400, 160, seed)
    rng = c.rng
    for k in range(30):
        t = rng.uniform(0, 1)
        x = 30 + 340 * t
        y = 150 - 100 * (1 - (2 * t - 1) ** 2) * rng.uniform(0.3, 1.0)
        a = rng.uniform(-0.6, 0.6)
        w, h = 44, 20
        pts = [(x + np.cos(a) * dx - np.sin(a) * dy, y + np.sin(a) * dx + np.cos(a) * dy) for dx, dy in ((-w / 2, -h / 2), (w / 2, -h / 2), (w / 2, h / 2), (-w / 2, h / 2))]
        c.cut(pts, shade((150, 74, 54), rng.uniform(0.8, 1.15)), off=(1.5, 2.5), dark=0.45)
    return c


def prop_bones(seed):
    c = Card(256, 80, seed)
    rng = c.rng
    for k in range(7):
        x, y = rng.uniform(30, 226), rng.uniform(46, 72)
        a = rng.uniform(-0.5, 0.5)
        L = rng.uniform(24, 44)
        _bone(c, (x - np.cos(a) * L / 2, y - np.sin(a) * L / 4), (x + np.cos(a) * L / 2, y + np.sin(a) * L / 4))
    _skull(c, rng.uniform(80, 180), 52)
    return c


def prop_broken_ward():
    c = Card(256, 200, 6030)
    slab = (92, 98, 116)
    c.cut([(20, 196), (34, 70), (120, 40), (140, 120), (110, 196)], slab, off=(2, 3), dark=0.5)
    c.cut([(130, 196), (150, 130), (236, 110), (244, 196)], shade(slab, 0.9), off=(2, 3), dark=0.5)
    c.ellipse(96, 118, 40, 40, (34, 36, 44), n=20, a0=2.6, a1=5.2, shadow=False)
    c.ellipse(96, 118, 32, 32, slab, n=20, a0=2.6, a1=5.2, shadow=False)
    c.cut([(60, 196), (66, 186), (80, 190), (76, 196)], shade(slab, 0.8))
    return c


def prop_statue(whole):
    c = Card(400 if whole else 256, 200 if whole else 170, 6031 + whole)
    stone = (150, 156, 136)
    if whole:   # a robed figure lying on its side, and its head rolled apart
        c.cut([(30, 190), (40, 120), (90, 96), (250, 104), (280, 140), (270, 190)], stone, off=(2, 3), dark=0.5)
        for x in (90, 140, 190, 240):
            c.line((x, 108), (x + 8, 186), 3, shade(stone, 0.8), shadow=False)
        c.ellipse(340, 160, 36, 32, shade(stone, 1.05), n=20, off=(2, 3), dark=0.5)
        c.cut([(318, 150), (330, 146), (328, 156)], shade(stone, 0.7), shadow=False)
        c.cut([(352, 150), (364, 146), (362, 156)], shade(stone, 0.7), shadow=False)
    else:
        c.cut([(40, 166), (52, 70), (110, 50), (150, 80), (200, 60), (214, 166)], stone, off=(2, 3), dark=0.5)
        c.line((52, 110), (210, 120), 3, shade(stone, 0.75), shadow=False)
    return d_vines(c, 6033 + whole, count=3) if False else c


def prop_pens():
    c = Card(380, 170, 6035)
    wood = (106, 84, 50)
    for i in range(13):   # stakes round the front of the ring
        x = 20 + i * 28
        top = 20 + np.sin(i) * 6
        c.rect(x, top, x + 9, 168, shade(wood, 0.85), off=(1.5, 2), dark=0.4)
    for y in (70, 112):
        for k in range(12):
            x = 22 + k * 28
            c.cut([(x, y + (k % 2) * 6), (x + 30, y + ((k + 1) % 2) * 6), (x + 30, y + 14 + ((k + 1) % 2) * 6), (x, y + 14 + (k % 2) * 6)],
                  shade(wood, 1.05 + (k % 2) * 0.1), off=(1, 1.5), dark=0.4)
    return c


def prop_mound():
    c = Card(320, 120, 6036)
    c.ellipse(160, 120, 150, 70, (80, 72, 48), n=30, a0=np.pi, a1=2 * np.pi, off=(2, 3), dark=0.5)
    c.ellipse(140, 120, 110, 50, (96, 86, 56), n=24, a0=np.pi, a1=2 * np.pi, shadow=False)
    rng = c.rng
    for k in range(10):
        x = rng.uniform(40, 280)
        y = 120 - 60 * np.sqrt(max(0, 1 - ((x - 160) / 150) ** 2)) + 6
        c.cut([(x - 8, y + 4), (x - 4, y - 12), (x, y), (x + 4, y - 14), (x + 8, y + 4)], (90, 112, 60), off=(1, 1.2), dark=0.3)
    return c


def prop_boat():
    c = Card(256, 140, 6037)
    shell = (214, 190, 156)
    c.line((150, 20), (152, 92), 4, (110, 86, 60))
    c.cut([(152, 26), (196, 70), (154, 74)], (220, 210, 186), off=(1, 1.5))
    c.ellipse(140, 92, 76, 34, shell, n=26, a0=0, a1=np.pi, off=(2, 3), dark=0.5)
    for k in range(6):
        a = np.pi * (k + 0.5) / 6
        c.line((140, 92), (140 + np.cos(a) * 70, 92 + np.sin(a) * 30), 2, shade(shell, 0.8), shadow=False)
    for k in range(4):
        _bone(c, (20 + k * 10, 130 - (k % 2) * 6), (50 + k * 8, 120 + (k % 2) * 4), w=4)
    return c


def prop_clam(open_):
    c = Card(256, 170, 6038 + open_)
    shell = (186, 178, 156)
    if open_:
        c.ellipse(128, 100, 100, 70, shade(shell, 0.92), n=28, a0=np.pi, a1=2 * np.pi, off=(2, 3), dark=0.5)
        c.ellipse(128, 100, 84, 56, (70, 64, 58), n=24, a0=np.pi, a1=2 * np.pi, shadow=False)
    c.ellipse(128, 120, 104, 46, shell, n=28, a0=0, a1=np.pi, off=(2, 3), dark=0.5)
    c.rect(24, 112, 232, 124, shade(shell, 1.1), shadow=False)
    for k in range(9):
        a = np.pi * (k + 0.5) / 9
        c.line((128, 120), (128 + np.cos(a) * 98, 120 + np.sin(a) * 42), 3, shade(shell, 0.8), shadow=False)
    if not open_:
        c.ellipse(128, 70, 100, 50, shade(shell, 1.05), n=28, a0=np.pi, a1=2 * np.pi, off=(2, 3), dark=0.5)
        c.rect(26, 66, 230, 120, shade(shell, 1.05), shadow=False)
        for k in range(9):
            x = 40 + k * 22
            c.line((x, 30 + abs(k - 4) * 6), (x, 118), 3, shade(shell, 0.85), shadow=False)
        c.ellipse(128, 122, 10, 10, (246, 246, 252), n=12, off=(1, 1.5))
    return c


def prop_trail():
    c = Card(320, 90, 6040)
    for k in range(4):
        x = 30 + k * 64
        c.cut([(x, 80), (x + 10, 50), (x + 60, 44), (x + 70, 72)], shade((108, 78, 46), 0.9 + k * 0.05), off=(1.5, 2), dark=0.45)
    for k in range(4):   # a fish's spine and ribs
        x = 40 + k * 70
        c.line((x, 66), (x + 40, 62), 3, (200, 196, 176), shadow=False)
        for j in range(5):
            c.line((x + 6 + j * 7, 58), (x + 8 + j * 7, 72), 1.5, (200, 196, 176), shadow=False)
    return c


def prop_elder():
    c = Card(320, 400, 6041)
    skin, dark = (96, 122, 116), (62, 82, 78)
    c.rect(30, 270, 290, 398, (58, 108, 104), off=(2, 3), dark=0.5)   # the stone seat
    c.rect(20, 256, 300, 278, (70, 120, 114), off=(1.5, 2.5))
    c.cut([(110, 270), (210, 270), (230, 380), (190, 380), (160, 300), (130, 380), (90, 380)], dark, off=(2, 3), dark=0.5)
    c.cut([(100, 130), (220, 130), (236, 270), (84, 270)], skin, off=(2, 3), dark=0.5)
    for y in (160, 190, 220, 250):
        c.line((108, y), (212, y + 4), 2, dark, shadow=False)
    c.line((214, 140), (262, 20), 22, skin, off=(2, 3), dark=0.5)   # the arm raised to the wheel
    c.cut([(250, 24), (258, 0), (266, 18), (276, 2), (278, 30)], skin, off=(1, 1.5))
    c.line((106, 146), (72, 260), 20, skin, off=(2, 3), dark=0.5)
    c.cut([(120, 136), (126, 60), (160, 34), (196, 60), (200, 136)], skin, off=(2, 3), dark=0.5)   # the long head
    c.cut([(126, 70), (110, 50), (134, 60)], dark)
    c.cut([(194, 70), (210, 50), (186, 60)], dark)
    for x in (146, 174):
        c.ellipse(x, 90, 6, 4, (190, 255, 236), n=10, shadow=False)
    c.cut([(140, 116), (180, 116), (160, 124)], dark, shadow=False)
    return c


def prop_remains():
    c = Card(256, 100, 6042)
    for k in range(7):
        a = np.pi * (0.15 + 0.7 * k / 6)
        x, y = 128 + np.cos(a) * 92, 86 - np.sin(a) * 34
        _bone(c, (x, y), (x + np.cos(a + 1.6) * 22, y - np.sin(a + 1.6) * 8), w=4)
    for k in range(6):
        c.ellipse(96 + (k % 3) * 32 + (k // 3) * 12, 80 - (k // 3) * 14, 13, 17, (226, 230, 214), n=14, off=(1, 1.5), dark=0.35)
    return c


def prop_kelp(i):
    rng = np.random.default_rng(6050 + i)
    c = Card(120, 360, 6050 + i)
    for k in range(3):
        x = 30 + k * 30 + rng.uniform(-6, 6)
        pts_l, pts_r = [], []
        for j in range(13):
            y = 356 - j * (300 - k * 40) / 12
            w = 9 - j * 0.5
            sx = x + np.sin(j * 0.7 + k + i) * 12
            pts_l.append((sx - w, y))
            pts_r.append((sx + w, y))
        c.cut(pts_l + list(reversed(pts_r)), shade((48, 92, 56), rng.uniform(0.8, 1.2)), off=(1.5, 2), dark=0.4, jitter=0.5)
    return c


def prop_sack():
    c = Card(160, 150, 6055)
    sack = (150, 122, 80)
    c.cut([(20, 146), (14, 90), (40, 40), (70, 30), (64, 12), (96, 12), (90, 30), (120, 40), (146, 92), (140, 146)], sack, off=(2, 3), dark=0.5)
    c.rect(60, 26, 100, 34, (90, 66, 40), shadow=False)
    c.line((40, 80), (60, 130), 2, shade(sack, 0.8), shadow=False)
    c.line((112, 76), (100, 136), 2, shade(sack, 0.8), shadow=False)
    return c


def prop_broken_figure():
    c = Card(320, 220, 6056)
    stone, lit = (112, 116, 120), (140, 190, 250)
    rng = c.rng
    c.rect(60, 170, 260, 216, shade(stone, 0.9), off=(2, 3), dark=0.5)
    c.cut([(110, 172), (114, 90), (150, 66), (172, 100), (196, 84), (204, 172)], stone, off=(2, 3), dark=0.5)
    for k in range(12):
        x, y = rng.uniform(20, 300), rng.uniform(186, 214)
        r = rng.uniform(7, 15)
        col = lit if k % 4 == 1 else shade(stone, rng.uniform(0.85, 1.1))
        c.cut([(x - r, y + 4), (x - r * 0.4, y - r * 0.7), (x + r * 0.7, y - r * 0.5), (x + r, y + 4)], col, off=(1, 1.5), dark=0.45)
    c.line((150, 110), (162, 150), 3, lit, shadow=False)
    return c


def dungeon_props():
    out = {
        "chest_wood": prop_chest(0, "wood"), "chest_wood_open": prop_chest(1, "wood"),
        "chest_stone": prop_chest(0, "stone"), "chest_stone_open": prop_chest(1, "stone"),
        "chest_brick": prop_chest(0, "brick"), "chest_brick_open": prop_chest(1, "brick"),
        "cart": prop_cart(), "camp": prop_camp(), "lift": prop_lift(1), "lift_broken": prop_lift(0),
        "ladder_wood": prop_ladder("wood"), "ladder_iron": prop_ladder("iron"),
        "lever_up": prop_lever(0), "lever_down": prop_lever(1), "wheel": prop_wheel(), "warden": prop_warden(),
        "rubble_mine": prop_rubble([(118, 108, 96), (98, 90, 82), (134, 122, 108)], 6060, bodies=True),
        "rubble_cave": prop_rubble([(112, 116, 120), (96, 100, 106), (126, 128, 130)], 6061),
        "bricks": prop_bricks(6062), "bones_0": prop_bones(6063), "bones_1": prop_bones(6064),
        "broken_ward": prop_broken_ward(), "statue": prop_statue(1), "statue_broken": prop_statue(0),
        "pens": prop_pens(), "mound": prop_mound(), "boat": prop_boat(), "clam": prop_clam(0), "clam_open": prop_clam(1),
        "trail": prop_trail(), "elder": prop_elder(), "remains": prop_remains(),
        "kelp_0": prop_kelp(0), "kelp_1": prop_kelp(1), "kelp_2": prop_kelp(2),
        "sack": prop_sack(), "broken_figure": prop_broken_figure(),
    }
    for k, c in out.items():
        c.finish(0.05).save(OUT / f"paper_dp_{k}.png")


# ---------------------------------------------------------------- the inns of Aubermont and the shopkeepers

def _lamp(c, x, y0, y1):
    c.line((x, y0), (x, y1), 2, (40, 36, 34))
    c.rect(x - 8, y1, x + 8, y1 + 4, (50, 44, 40))
    c.cut([(x - 7, y1 + 4), (x + 7, y1 + 4), (x + 5, y1 + 18), (x - 5, y1 + 18)], A_LIT)


def _round_table(c, x, y, candle=True):
    c.ellipse(x, y, 34, 9, (58, 44, 36), n=20)
    c.rect(x - 4, y + 6, x + 4, y + 40, (44, 34, 28))
    c.rect(x - 16, y + 38, x + 16, y + 42, (44, 34, 28), shadow=False)
    if candle:
        c.rect(x - 2, y - 14, x + 2, y - 2, (236, 226, 196))
        c.cut([(x - 3, y - 14), (x, y - 22), (x + 3, y - 14)], (250, 200, 90), shadow=False)


def _stone_wall(c, x0, y0, x1, y1, base, rng, rows=6, cols=4):
    c.rect(x0, y0, x1, y1, shade(base, 0.6))
    bh, bw = (y1 - y0) / rows, (x1 - x0) / cols
    for r in range(rows):
        for k in range(-1, cols + 1):
            xa = x0 + k * bw + (r % 2) * bw / 2 + 1.5
            xb = min(x1, xa + bw - 3)
            xa = max(x0, xa)
            if xb - xa < 4:
                continue
            c.rect(xa, y0 + r * bh + 1.5, xb, y0 + (r + 1) * bh - 1.5, shade(base, rng.uniform(0.88, 1.1)), off=(0.6, 0.9))


def inn_aubermont(docks):
    """An Aubermont common room as a paper stage: soot-dark stone and beams, the fire, lamps hung
    low, a counter with barrels. The Lamplighter has a tall pointed window on the night; the Gull
    and Anchor (`docks`) a round porthole on the sea, a net, an anchor, a ship's wheel."""
    w, h = 280, 226
    rng = np.random.default_rng(4500 + docks)
    c = Card(w, h, 4500 + docks, bg=(52, 48, 50))
    for x in range(0, w, 24):   # dark plank wall
        c.rect(x, 0, x + 22, h, shade((70, 60, 56) if docks else (62, 60, 66), rng.uniform(0.9, 1.1)), off=(0.6, 0.8))
    c.rect(0, 150, w, h, (86, 64, 48))   # the floor
    for k in range(4):
        c.rect(0, 156 + k * 18, w, 158 + k * 18, (64, 48, 36), shadow=False)
    c.rect(0, 0, w, 14, (34, 26, 22))
    for x in (8, 132, 272):
        c.rect(x - 6, 0, x + 6, 150, (40, 30, 26))
    # The fireplace, sooty stone, and the fire.
    _stone_wall(c, 14, 30, 116, 152, (110, 108, 112), rng, rows=5, cols=3)
    c.rect(6, 26, 124, 38, (80, 78, 82))
    c.arch(38, 84, 92, 152, (24, 18, 16))
    for dx, hh, col in ((0, 38, (232, 120, 50)), (-10, 24, (240, 170, 70)), (12, 28, (240, 170, 70)), (0, 16, (252, 226, 140))):
        c.cut([(65 + dx - 12, 150), (65 + dx, 150 - hh), (65 + dx + 12, 150)], col, shadow=False)
    if docks:   # the porthole on the sea, the net, the anchor
        c.ellipse(186, 64, 30, 30, (176, 140, 70), n=28)
        c.ellipse(186, 64, 23, 23, (70, 96, 116), n=28, shadow=False)
        c.rect(163, 66, 209, 87, (40, 56, 70), shadow=False)
        c.cut([(170, 66), (182, 60), (196, 66)], (230, 230, 230), shadow=False)
        for i in range(6):   # a net hung in loops across the beam
            c.line((140 + i * 9, 16), (150 + i * 9, 56), 1.5, (170, 156, 120), shadow=False)
            c.line((150 + i * 9, 16), (140 + i * 9, 56), 1.5, (170, 156, 120), shadow=False)
        c.line((240, 30), (240, 96), 6, (40, 40, 44))   # the anchor
        c.ellipse(240, 28, 8, 8, (40, 40, 44), n=12)
        c.rect(226, 42, 254, 48, (40, 40, 44))
        c.ellipse(240, 92, 18, 12, (40, 40, 44), n=14, a0=0, a1=np.pi)
    else:   # a tall pointed window on the night, and the lamplighter's pole by it
        c.cut(_pointed(162, 26, 210, 104), (40, 30, 26))
        c.cut(_pointed(168, 32, 204, 100), (40, 52, 90), shadow=False)
        c.line((186, 40), (186, 100), 3, (40, 30, 26), shadow=False)
        c.line((168, 70), (204, 70), 3, (40, 30, 26), shadow=False)
        c.ellipse(196, 50, 5, 5, (230, 230, 210), n=10, shadow=False)   # the moon
        c.line((226, 20), (232, 146), 3, (110, 84, 52))
        c.cut([(226, 14), (238, 14), (236, 26), (228, 26)], A_LIT)
    # Shelves of bottles.
    for y in (100, 124):
        c.rect(244 if docks else 246, y, 280, y + 5, (40, 30, 26))
        for k in range(3):
            c.rect(250 + k * 9, y - 15, 256 + k * 9, y, [(70, 100, 70), (120, 56, 46), (64, 74, 120)][k], off=(0.6, 0.8))
    # The counter with barrels and tankards.
    c.rect(150, 116, 236, 150, (64, 46, 36), off=(1.5, 2))
    c.rect(146, 110, 240, 118, (84, 62, 46))
    for x in (166, 210):
        c.ellipse(x, 98, 12, 13, (110, 76, 46), n=14)
        c.line((x - 12, 92), (x + 12, 92), 2, (50, 44, 40), shadow=False)
        c.line((x - 12, 104), (x + 12, 104), 2, (50, 44, 40), shadow=False)
    for x in (188, 226):
        c.rect(x, 100, x + 9, 110, (200, 190, 170))
    for x in (98, 214):
        _round_table(c, x, 176, candle=(x == 98) or docks)
    for x in (12, 150, 252):
        c.rect(x, 190, x + 20, 195, (60, 44, 34))
        c.rect(x + 2, 195, x + 6, 214, (50, 38, 30))
        c.rect(x + 14, 195, x + 18, 214, (50, 38, 30))
    for x in (60, 140, 230):
        _lamp(c, x, 14, 30 + (x % 3) * 6)
    img = c.finish(0.06)
    a = np.array(img, float)   # the warm pools of lamplight in the dark room
    yy, xx = np.mgrid[0:h, 0:w]
    glow = np.zeros((h, w))
    for gx, gy, r in ((65, 130, 70), (60, 50, 40), (140, 56, 40), (230, 56, 40), (98, 160, 40)):
        glow += np.exp(-(((xx - gx) / r) ** 2 + ((yy - gy) / r) ** 2))
    glow = np.clip(glow, 0, 1)
    a[..., :3] = a[..., :3] * (0.72 + 0.4 * glow[..., None]) + np.array([40, 22, 0]) * glow[..., None] * 0.5
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), "RGBA").convert("RGB")


def _bust(c, cx, skin, cloth, apron=None, wide=44):
    """Shoulders and neck for a shop portrait (the head is drawn by the caller)."""
    c.ellipse(cx, 124, wide, 40, cloth, n=28, a0=np.pi, a1=2 * np.pi, off=(2, 3), dark=0.5)
    c.rect(cx - 9, 60, cx + 9, 88, shade(skin, 0.85))
    if apron:
        c.cut([(cx - 24, 113), (cx - 20, 92), (cx + 20, 92), (cx + 24, 113)], apron, off=(1, 1.5))
        c.line((cx - 20, 92), (cx - 10, 80), 3, shade(apron, 0.8), shadow=False)
        c.line((cx + 20, 92), (cx + 10, 80), 3, shade(apron, 0.8), shadow=False)


def shop_smith():
    """Lehan's smith at his forge: a big man in a leather apron, bald and bearded, the forge
    glowing behind him and his hammer on his shoulder."""
    w, h = 140, 113
    c = Card(w, h, 4600, bg=(70, 52, 40))
    rng = c.rng
    _stone_wall(c, 0, 0, 52, 80, (110, 100, 92), rng, rows=4, cols=2)
    c.arch(10, 34, 44, 80, (30, 20, 16))
    c.cut([(14, 80), (22, 50), (28, 64), (34, 44), (40, 80)], (240, 140, 60), shadow=False)
    c.cut([(20, 80), (27, 60), (34, 80)], (252, 220, 130), shadow=False)
    for i, x in enumerate((100, 112, 124)):   # tools hung on the wall
        c.line((x, 10), (x + (i - 1) * 3, 52), 3, (60, 46, 36), shadow=False)
        c.rect(x - 5 + (i - 1) * 3, 48, x + 5 + (i - 1) * 3, 56, (70, 72, 78), shadow=False)
    c.rect(0, 92, 140, 113, (54, 40, 32))
    skin, beard = (196, 146, 108), (110, 60, 36)
    _bust(c, 74, skin, (150, 100, 70), apron=(96, 64, 40), wide=50)
    c.line((112, 112), (124, 42), 6, (110, 80, 50))   # the hammer over his shoulder
    c.rect(114, 30, 140, 46, (70, 72, 80), off=(1, 1.5))
    c.ellipse(74, 44, 21, 25, skin, n=24, off=(2, 3), dark=0.5)
    c.ellipse(53, 46, 4, 7, shade(skin, 0.9), n=10, shadow=False)
    c.ellipse(95, 46, 4, 7, shade(skin, 0.9), n=10, shadow=False)
    c.cut([(54, 50), (94, 50), (90, 70), (74, 84), (58, 70)], beard, off=(1, 1.5))
    c.rect(64, 37, 70, 40, (40, 26, 20), shadow=False)
    c.rect(78, 37, 84, 40, (40, 26, 20), shadow=False)
    c.ellipse(67, 44, 2.5, 2.5, (30, 20, 16), n=8, shadow=False)
    c.ellipse(81, 44, 2.5, 2.5, (30, 20, 16), n=8, shadow=False)
    c.cut([(71, 46), (77, 46), (76, 54), (72, 54)], shade(skin, 0.85), shadow=False)
    c.rect(68, 60, 80, 62, (60, 30, 22), shadow=False)
    img = c.finish(0.06)
    a = np.array(img, float)
    yy, xx = np.mgrid[0:h, 0:w]
    g = np.exp(-(((xx - 26) / 50) ** 2 + ((yy - 64) / 50) ** 2))
    a[..., :3] = a[..., :3] * (0.8 + 0.3 * g[..., None]) + np.array([50, 20, 0]) * g[..., None] * 0.4
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), "RGBA").convert("RGB")


def shop_hett():
    """Hett, the Thuug at the marsh stall: a broad green face under a brown shell-ridge, an apron,
    and the stall behind: hanging fish, coils of rope, a reed awning."""
    w, h = 140, 113
    c = Card(w, h, 4601, bg=(120, 132, 116))
    for i in range(9):   # the reed awning
        x = i * 16
        c.cut([(x - 2, 0), (x + 18, 0), (x + 14, 20), (x + 2, 20)], shade(STRAW, 0.9 + (i % 2) * 0.12), off=(1, 1.6))
    c.line((0, 22), (140, 22), 3, BIND, shadow=False)
    for i, x in enumerate((14, 26, 116, 128)):   # fish hung on strings
        c.line((x, 22), (x, 36), 1, (60, 50, 40), shadow=False)
        c.cut([(x, 36), (x + 5, 46), (x, 62), (x - 5, 46)], (150, 166, 170), off=(1, 1.5))
        c.cut([(x, 60), (x + 5, 66), (x - 5, 66)], (150, 166, 170), shadow=False)
    for y in (78, 86):   # coils of rope on the counter
        c.ellipse(20, y, 14, 5, (176, 150, 100), n=16, off=(0.8, 1.2))
    c.rect(0, 92, 140, 113, (106, 82, 54))
    skin, shell = (118, 128, 78), (90, 70, 48)
    _bust(c, 72, skin, (122, 90, 58), apron=(150, 130, 96), wide=48)
    c.ellipse(72, 36, 34, 24, shell, n=26, a0=np.pi, a1=2 * np.pi, off=(2, 3), dark=0.5)   # the shell ridge
    for k in range(5):
        c.line((44 + k * 14, 18 + abs(k - 2) * 3), (46 + k * 14, 34), 2, shade(shell, 0.75), shadow=False)
    c.ellipse(72, 52, 27, 22, skin, n=24, off=(2, 3), dark=0.5)
    for x in (61, 83):
        c.ellipse(x, 47, 6, 5, (236, 226, 170), n=12, shadow=False)
        c.ellipse(x, 47, 2.5, 3, (30, 26, 20), n=8, shadow=False)
    c.cut([(58, 62), (86, 62), (80, 66), (64, 66)], shade(skin, 0.6), shadow=False)
    c.ellipse(69, 56, 1.5, 1.5, (40, 40, 30), n=6, shadow=False)
    c.ellipse(75, 56, 1.5, 1.5, (40, 40, 30), n=6, shadow=False)
    return c.finish(0.06).convert("RGB")


def shop_corvin():
    """Corvin of Corvin's Arms: grey-haired and grey-bearded in a dark coat and leather apron,
    racks of city steel and a shield on the soot-dark wall behind."""
    w, h = 140, 113
    c = Card(w, h, 4602, bg=(54, 52, 58))
    rng = c.rng
    _stone_wall(c, 0, 0, 140, 92, (72, 72, 80), rng, rows=5, cols=4)
    for x in (12, 24, 112, 124):   # swords on the rack
        c.line((x, 8), (x, 70), 4, (176, 182, 192))
        c.rect(x - 6, 58, x + 6, 62, (110, 90, 60), shadow=False)
        c.rect(x - 1.5, 62, x + 1.5, 76, (70, 50, 36), shadow=False)
    c.rect(4, 74, 36, 78, (60, 44, 32))
    c.rect(104, 74, 136, 78, (60, 44, 32))
    c.rect(0, 92, 140, 113, (44, 36, 32))
    skin, hair = (208, 168, 136), (138, 138, 138)
    _bust(c, 70, skin, (46, 42, 42), apron=(90, 64, 44), wide=46)
    c.ellipse(70, 44, 20, 24, skin, n=24, off=(2, 3), dark=0.5)
    c.ellipse(70, 30, 22, 14, hair, n=20, a0=np.pi, a1=2 * np.pi, shadow=False)
    c.rect(48, 30, 54, 50, hair, shadow=False)
    c.rect(86, 30, 92, 50, hair, shadow=False)
    c.cut([(52, 50), (88, 50), (84, 66), (70, 78), (56, 66)], hair, off=(1, 1.5))
    c.rect(60, 40, 67, 42, (70, 70, 70), shadow=False)
    c.rect(73, 40, 80, 42, (70, 70, 70), shadow=False)
    c.ellipse(64, 46, 2.3, 2.3, (30, 26, 24), n=8, shadow=False)
    c.ellipse(76, 46, 2.3, 2.3, (30, 26, 24), n=8, shadow=False)
    c.cut([(68, 48), (72, 48), (72, 55), (67, 55)], shade(skin, 0.85), shadow=False)
    c.rect(64, 60, 76, 62, (90, 80, 76), shadow=False)
    return c.finish(0.06).convert("RGB")


def inns_and_shops():
    inn_aubermont(0).save(OUT / "paper_inn_lamplighter.png")
    inn_aubermont(1).save(OUT / "paper_inn_tavern.png")
    shop_smith().save(OUT / "paper_shop_smith.png")
    shop_hett().save(OUT / "paper_shop_hett.png")
    shop_corvin().save(OUT / "paper_shop_corvin.png")


# ---------------------------------------------------------------- the title scene and the last portraits

def _sitter(c, x, y, kind, col, s=1.0, face=1):
    """One of the five travellers sitting by the fire, as a dark cut silhouette lit at the edge
    turned to the fire (`face`: +1 the fire is to the right)."""
    rim = shade(col, 1.6)
    if kind == "nisk":   # small, round ears, a tail
        c.ellipse(x, y - 16 * s, 12 * s, 16 * s, col, n=16)
        c.ellipse(x, y - 38 * s, 9 * s, 9 * s, col, n=14)
        for ex in (-7, 7):
            c.ellipse(x + ex * s, y - 47 * s, 5 * s, 5 * s, col, n=10)
        c.line((x - 10 * s * face, y - 4 * s), (x - 26 * s * face, y - 14 * s), 2.5 * s, col)
    elif kind == "thuug":   # broad, a shell on the back
        c.ellipse(x - 6 * s * face, y - 26 * s, 24 * s, 26 * s, shade(col, 0.8), n=20)
        c.cut([(x - 18 * s, y), (x - 14 * s, y - 34 * s), (x + 14 * s, y - 34 * s), (x + 20 * s, y)], col)
        c.ellipse(x + 2 * s * face, y - 44 * s, 12 * s, 11 * s, col, n=14)
    elif kind == "aeldroe":   # tall and thin, long hair, a pointed ear
        c.cut([(x - 12 * s, y), (x - 8 * s, y - 52 * s), (x + 8 * s, y - 52 * s), (x + 12 * s, y)], col)
        c.ellipse(x, y - 62 * s, 9 * s, 12 * s, col, n=14)
        c.cut([(x - 9 * s * face, y - 66 * s), (x - 10 * s * face, y - 34 * s), (x - 3 * s * face, y - 52 * s)], col)
        c.cut([(x + 6 * s * face, y - 64 * s), (x + 16 * s * face, y - 74 * s), (x + 8 * s * face, y - 58 * s)], col)
    else:   # a human: the warrior with a sword across the knees, or the ranger with her bow
        c.cut([(x - 16 * s, y), (x - 12 * s, y - 40 * s), (x + 12 * s, y - 40 * s), (x + 16 * s, y)], col)
        c.ellipse(x, y - 50 * s, 10 * s, 11 * s, col, n=14)
        if kind == "warrior":
            c.line((x - 26 * s, y - 10 * s), (x + 28 * s, y - 16 * s), 3 * s, (150, 150, 160))
        elif kind == "robed":   # a hood over the head, the robe to the ground
            c.cut([(x - 13 * s, y - 46 * s), (x, y - 66 * s), (x + 13 * s, y - 46 * s)], col)
            c.cut([(x - 20 * s, y), (x - 14 * s, y - 20 * s), (x + 14 * s, y - 20 * s), (x + 20 * s, y)], shade(col, 0.85))
        else:
            c.ellipse(x - 14 * s * face, y - 30 * s, 6 * s, 30 * s, (0, 0, 0, 0), n=16, a0=-np.pi / 2, a1=np.pi / 2, shadow=False)
            c.line((x - 14 * s * face, y - 60 * s), (x - 14 * s * face, y), 1.5 * s, (120, 90, 60))
    c.line((x + 10 * s * face, y - 2 * s), (x + 10 * s * face, y - 36 * s), 2 * s, rim, shadow=False)   # firelight on the near edge


def _landmark(c, chapter, rng):
    """What stands on the left of the title scene, by the chapter of the latest save."""
    if chapter == "prologue":   # the roadside shrine, an old stone hut with a pointed roof
        stone = (78, 84, 90)
        c.cut([(40, 330), (52, 250), (150, 250), (162, 330)], stone, off=(3, 4), dark=0.55)
        c.cut([(30, 256), (101, 196), (172, 256)], shade(stone, 0.8), off=(3, 4), dark=0.55)
        c.arch(82, 270, 120, 330, (14, 18, 18))
        for r in range(3):
            c.line((52, 270 + r * 20), (78, 270 + r * 20), 2, shade(stone, 0.75), shadow=False)
            c.line((124, 270 + r * 20), (150, 270 + r * 20), 2, shade(stone, 0.75), shadow=False)
        c.cut([(96, 214), (106, 214), (106, 236), (96, 236)], (120, 200, 160), shadow=False)
    elif chapter == "lehan":   # the town wall and its gate, gables and lit windows behind
        for k, x in enumerate((6, 52, 96, 150)):
            top = 214 + (k % 2) * 16
            col = shade((70, 60, 62), 0.9 + 0.08 * (k % 3))
            c.cut([(x, 300), (x, top + 30), (x + 22, top), (x + 44, top + 30), (x + 44, 300)], col, off=(2, 3), dark=0.5)
            c.rect(x + 16, top + 36, x + 28, top + 50, A_LIT, shadow=False)
        wall = (88, 84, 82)
        c.rect(-4, 268, 230, 334, wall, off=(3, 4), dark=0.55)
        for x in range(-4, 230, 22):
            c.rect(x, 256, x + 12, 270, wall, off=(2, 3), dark=0.5)
        c.arch(88, 282, 134, 334, (20, 18, 20))
        c.rect(84, 274, 138, 282, shade(wall, 1.15))
        c.cut([(140, 300), (146, 290), (152, 300)], A_LIT, shadow=False)   # a torch by the gate
        c.line((146, 300), (146, 318), 3, (70, 50, 34), shadow=False)
    elif chapter == "mines":   # the hillside and the mine's timbered mouth, a cart on its rails
        c.cut([(-4, 334), (-4, 210), (60, 196), (140, 220), (230, 270), (260, 334)], (52, 46, 42), off=(3, 4), dark=0.55, jitter=1.5)
        c.arch(70, 262, 138, 334, (10, 8, 8))
        wood = (110, 76, 46)
        c.rect(62, 258, 74, 334, wood, off=(2, 3))
        c.rect(134, 258, 146, 334, wood, off=(2, 3))
        c.rect(54, 250, 154, 262, shade(wood, 1.1), off=(2, 3))
        c.cut([(150, 266), (164, 266), (162, 284), (152, 284)], A_LIT)   # a lantern on the post
        c.line((160, 334), (240, 334), 3, (70, 70, 76), shadow=False)
        c.cut([(176, 300), (226, 300), (220, 326), (182, 326)], (90, 66, 44), off=(2, 3))
        for x in (188, 214):
            c.ellipse(x, 328, 7, 7, (50, 50, 56), n=12)
        _stones(c, 180, 222, 302, 288, [(110, 104, 96), (90, 86, 80)], rng, n=8, rmin=5, rmax=9)
    elif chapter == "marsh":   # Oggal's huts on stilts over black water, and reeds
        c.rect(-4, 318, 250, 346, (30, 40, 40), shadow=False)
        for k in range(8):
            x = rng.uniform(0, 240)
            c.cut([(x, 330 + k % 3 * 4), (x + 20, 328 + k % 3 * 4), (x + 40, 330 + k % 3 * 4)], (60, 76, 72), shadow=False)
        for x0, top in ((20, 240), (120, 256)):
            for sx in (x0 + 8, x0 + 60):
                c.rect(sx, top + 50, sx + 5, 330, (60, 48, 36), shadow=False)
            c.rect(x0, top + 30, x0 + 74, top + 56, (120, 104, 70), off=(2, 3), dark=0.5)
            c.cut([(x0 - 12, top + 34), (x0 + 37, top - 6), (x0 + 86, top + 34)], shade(STRAW, 0.55), off=(2, 3), dark=0.5)
            c.rect(x0 + 30, top + 36, x0 + 42, top + 48, A_LIT, shadow=False)
        for k in range(14):
            x = rng.uniform(-4, 240)
            c.cut([(x - 2, 336), (x, 280 + rng.uniform(0, 30)), (x + 2, 336)], (50, 60, 40), shadow=False)
    else:   # Aubermont: tall leaning houses, a spire, lit windows, the sea and a ship beyond
        c.rect(-4, 300, 260, 312, (40, 52, 64), shadow=False)
        c.cut([(206, 300), (240, 300), (234, 308), (212, 308)], (24, 22, 26), shadow=False)
        c.line((223, 300), (223, 270), 2, (24, 22, 26), shadow=False)
        c.cut([(224, 272), (238, 296), (224, 296)], (60, 60, 66), shadow=False)
        c.cut([(124, 334), (124, 210), (134, 150), (144, 210), (144, 334)], (46, 46, 54), off=(2, 3), dark=0.5)   # the temple spire
        for k, x in enumerate((-4, 38, 74, 150, 180)):
            top = 236 + (k * 13) % 30
            col = shade(A_STONE, 0.75 + 0.1 * (k % 3))
            c.cut([(x, 334), (x + 2, top + 20), (x + 20, top), (x + 40, top + 22), (x + 40, 334)], col, off=(2, 3), dark=0.5)
            c.rect(x + 26, top - 14, x + 32, top + 8, col, shadow=False)   # a chimney
            for wy in (top + 34, top + 62):
                if (k + wy) % 3:
                    c.rect(x + 14, wy, x + 24, wy + 12, A_LIT, shadow=False)


def title_scene(chapter="prologue"):
    """The title: a paper theatre at night. Stars and a moon cut from foil, hills laid one before
    the other, on the left where the story has got to (the roadside shrine at the start, then
    Lehan's wall, the mines, Oggal in the marshes, Aubermont by the sea), and on the right the
    company's fire: the travellers themselves are cut-outs placed by the title screen
    (paper_sitter_*), so they are the party of the latest save. The middle is left open for the menu."""
    w, h = 640, 480
    c = Card(w, h, 4700, bg=(18, 22, 40))
    rng = c.rng
    for k, col in enumerate([(24, 30, 56), (30, 38, 68), (38, 48, 80)]):   # the sky, in bands
        y = 130 + k * 50
        pts = [(-4, h)] + [(x, y + 14 * np.sin(x / 70 + k)) for x in range(-4, w + 20, 20)] + [(w + 4, h)]
        c.cut(pts, col, shadow=False, jitter=1.0)
    for k in range(60):
        x, y = rng.uniform(0, w), rng.uniform(0, 230)
        r = rng.uniform(1.2, 2.6)
        c.cut([(x - r, y), (x, y - r * 1.6), (x + r, y), (x, y + r * 1.6)], (236, 226, 180), shadow=False, jitter=0.1)
    c.ellipse(520, 70, 26, 26, (238, 230, 196), n=28, off=(2, 3), dark=0.4)
    c.ellipse(530, 64, 22, 22, (18, 22, 40), n=28, shadow=False)   # a thin moon
    for k, (base, amp, col) in enumerate(((250, 40, (34, 40, 58)), (280, 30, (28, 34, 46)), (318, 22, (24, 28, 34)))):
        pts = [(-4, h)]
        for x in range(-4, w + 40, 32):
            pts.append((x, base - amp * (0.5 + 0.5 * np.sin(x / (90 + k * 30) + k * 2)) + rng.uniform(-4, 4)))
        pts.append((w + 4, h))
        c.cut(pts, col, off=(2, 4), dark=0.5, jitter=1.2)
    lrng = np.random.default_rng(4720)
    _landmark(c, chapter, lrng)
    c.rect(-4, 330, w + 4, h + 4, (22, 24, 26), off=(0, -2), dark=0.4)   # the near ground
    for k in range(40):
        x = rng.uniform(0, w)
        c.cut([(x - 6, 334), (x - 2, 318 - rng.uniform(0, 10)), (x, 332), (x + 3, 316 - rng.uniform(0, 10)), (x + 6, 334)], (30, 36, 30), shadow=False)
    # The road, a pale strip winding off between them.
    c.cut([(170, h + 4), (260, 372), (330, 336), (352, 336), (300, 374), (300, h + 4)], (64, 58, 50), shadow=False, jitter=1.5)
    fx = 530   # the fire
    c.line((fx - 22, 360), (fx + 22, 348), 7, (70, 50, 34))
    c.line((fx + 22, 360), (fx - 22, 348), 7, (82, 58, 38))
    c.cut([(fx - 18, 354), (fx - 8, 306), (fx, 326), (fx + 8, 296), (fx + 18, 354)], (244, 150, 64), shadow=False)
    c.cut([(fx - 9, 354), (fx, 320), (fx + 9, 354)], (252, 222, 140), shadow=False)
    img = c.finish(0.05)
    a = np.array(img, float)
    yy, xx = np.mgrid[0:h, 0:w]
    fire = np.exp(-(((xx - fx) / 140) ** 2 + ((yy - 330) / 80) ** 2))
    a[..., :3] += fire[..., None] * np.array([90, 46, 10])
    glow = {"prologue": ((101, 336, 70, 26), (20, 90, 60)), "lehan": ((110, 300, 120, 50), (50, 30, 0)),
            "mines": ((157, 280, 50, 40), (70, 40, 0)), "marsh": ((90, 300, 110, 50), (40, 30, 0)),
            "aubermont": ((100, 290, 130, 60), (50, 30, 0))}[chapter]
    (gx, gy, rx, ry), col = glow
    g = np.exp(-(((xx - gx) / rx) ** 2 + ((yy - gy) / ry) ** 2))
    a[..., :3] += g[..., None] * np.array(col)
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), "RGBA").convert("RGB")


def sitter(kind):
    """One traveller by the fire as a cut-out, the fire to the right (flipped for the other side)."""
    c = Card(100, 130, 4730 + len(kind))
    _sitter(c, 50, 126, kind, (58, 40, 34), 1.4, 1)
    return c.finish(0.05)


def face_man():
    """The dark-haired swordsman of the old painting, as paper: lean face lit gold from one side,
    hair swept back, black plate at the shoulders, a red cloak behind."""
    w = 128
    c = Card(w, w, 4710, bg=(30, 22, 20))
    c.cut([(0, 128), (6, 70), (40, 50), (88, 50), (122, 70), (128, 128)], (110, 34, 28), off=(2, 3))   # the cloak
    for k, x in enumerate((14, 40, 66, 92)):   # the shoulder plates
        c.cut([(x - 4, 128), (x, 98 - (k % 2) * 4), (x + 30, 96), (x + 34, 128)], shade((44, 46, 54), 1 + k * 0.06), off=(2, 3), dark=0.5)
    c.rect(54, 72, 74, 100, (150, 100, 60))
    c.cut([(42, 40), (64, 18), (86, 40), (82, 72), (64, 88), (46, 72)], (196, 140, 80), off=(2, 3), dark=0.5)   # the face
    c.cut([(64, 18), (86, 40), (82, 72), (64, 88)], (120, 74, 44), shadow=False)   # the shadowed half
    c.cut([(38, 44), (50, 14), (70, 8), (90, 20), (92, 52), (84, 34), (64, 22), (46, 34), (42, 60)], (24, 20, 22), off=(1.5, 2.5), dark=0.5)
    c.rect(50, 46, 60, 49, (40, 26, 18), shadow=False)
    c.rect(68, 46, 78, 49, (30, 20, 14), shadow=False)
    c.cut([(62, 50), (66, 50), (64, 64), (58, 64)], (150, 100, 60), shadow=False)
    c.rect(56, 72, 70, 74, (90, 50, 36), shadow=False)
    return c.finish(0.06).convert("RGB")


def face_elder():
    """The old bald mage of the old painting, as paper: a hooked nose and a long face, a black
    robe, a staff with a golden head, on cold grey-blue."""
    w = 128
    c = Card(w, w, 4711, bg=(118, 132, 146))
    for k in range(14):
        x, y = c.rng.uniform(0, 128), c.rng.uniform(0, 128)
        c.ellipse(x, y, 10, 7, (106, 120, 136), n=8, shadow=False)
    c.line((26, 128), (34, 30), 6, (150, 110, 60))   # the staff
    c.cut([(24, 36), (28, 10), (34, 26), (40, 8), (44, 36), (34, 44)], (214, 168, 70), off=(1.5, 2.5))
    c.cut([(30, 128), (40, 70), (70, 56), (110, 70), (128, 128)], (30, 30, 38), off=(2, 3), dark=0.5)   # the robe
    c.ellipse(36, 74, 9, 8, (206, 182, 160), n=12)   # the hand on the staff
    c.cut([(64, 64), (60, 30), (74, 12), (94, 16), (102, 40), (96, 70), (80, 80)], (210, 186, 164), off=(2, 3), dark=0.5)
    c.cut([(94, 16), (102, 40), (96, 70), (84, 50)], (168, 146, 128), shadow=False)
    c.cut([(66, 40), (56, 52), (66, 54)], (190, 166, 146), off=(1, 1.5))   # the hooked nose
    c.rect(70, 34, 78, 37, (50, 40, 36), shadow=False)
    c.cut([(68, 62), (80, 60), (78, 64)], (110, 80, 70), shadow=False)
    return c.finish(0.06).convert("RGB")


def face_renegade():
    """A renegade: a deep red hood, a scarred and stubbled face half in its shadow, a blade."""
    w = 128
    c = Card(w, w, 4712, bg=(40, 24, 22))
    c.line((96, 128), (118, 40), 5, (176, 180, 190))
    c.rect(88, 100, 112, 106, (90, 70, 50))
    c.cut([(6, 128), (20, 60), (64, 16), (108, 60), (122, 128)], (110, 30, 30), off=(2, 3), dark=0.5)
    c.cut([(40, 70), (64, 40), (88, 70), (82, 98), (64, 108), (46, 98)], (30, 18, 18), shadow=False)
    c.cut([(46, 76), (64, 56), (82, 76), (78, 98), (64, 106), (50, 98)], (176, 130, 100), off=(1, 1.5))
    c.cut([(46, 76), (64, 56), (82, 76), (82, 82), (46, 82)], (70, 40, 34), shadow=False)   # the hood's shadow
    for x in (56, 72):
        c.ellipse(x, 80, 3, 2, (230, 200, 120), n=8, shadow=False)
    c.line((70, 86), (78, 100), 2, (120, 60, 50), shadow=False)   # the scar
    c.rect(58, 96, 70, 98, (80, 40, 34), shadow=False)
    return c.finish(0.06).convert("RGB")


def title_and_faces():
    for ch in ("prologue", "lehan", "mines", "marsh", "aubermont"):
        title_scene(ch).save(OUT / f"paper_title_{ch}.png")
    for kind in ("warrior", "ranger", "robed", "thuug", "aeldroe", "nisk"):
        sitter(kind).save(OUT / f"paper_sitter_{kind}.png")
    face_man().save(OUT / "paper_face_0.png")
    face_elder().save(OUT / "paper_face_1.png")
    face_renegade().save(OUT / "paper_face_renegade.png")


# ---------------------------------------------------------------- Aubermont's places (a strip over the talk)

PW, PH = 600, 136   # a wide strip over the dialogue when the party goes into a place


def _figure(c, x, y, col, s=1.0, hood=False, skirt=False):
    """A small standing figure seen across the room: a cut silhouette, `y` the feet."""
    c.cut([(x - 7 * s, y), (x - 6 * s, y - 26 * s), (x - 8 * s if skirt else x - 5 * s, y - 2 * s) if False else (x - 5 * s, y - 30 * s),
           (x + 5 * s, y - 30 * s), (x + 6 * s, y - 26 * s), (x + (9 if skirt else 7) * s, y)], col)
    c.ellipse(x, y - 35 * s, 4.6 * s, 5.4 * s, shade(col, 1.25) if not hood else col, n=12)
    if hood:
        c.cut([(x - 6 * s, y - 32 * s), (x, y - 43 * s), (x + 6 * s, y - 32 * s)], col)


def _floor(c, y, col, lines=3):
    c.rect(0, y, PW, PH, col)
    for k in range(lines):
        yy = y + 6 + k * (PH - y) / lines
        c.rect(0, yy, PW, yy + 1.5, shade(col, 0.8), shadow=False)


def place_library():
    """The Great Library: a vaulted hall of chained books, lamps on long chains, desks."""
    rng = np.random.default_rng(5100)
    c = Card(PW, PH, 5100, bg=(40, 34, 32))
    for k in range(7):   # bays of shelves under pointed vaults
        x0 = k * 88 - 10
        c.cut(_pointed(x0, 8, x0 + 80, 110), (58, 46, 38))
        for y in range(34, 108, 13):
            c.rect(x0 + 6, y, x0 + 74, y + 2.5, (34, 24, 20), off=(0.4, 0.6))
            x = x0 + 8
            while x < x0 + 72:
                bw = rng.uniform(3, 6)
                c.rect(x, y - 10, x + bw, y, shade([(120, 50, 40), (60, 80, 60), (70, 60, 110), (150, 120, 70), (90, 60, 40)][int(rng.integers(5))], rng.uniform(0.8, 1.1)),
                       shadow=False)
                x += bw + 0.6
        c.line((x0 + 40, 0), (x0 + 40, 44 + (k % 2) * 10), 1.2, (30, 28, 30), shadow=False)   # a lamp on its chain
        c.cut([(x0 + 35, 44 + (k % 2) * 10), (x0 + 45, 44 + (k % 2) * 10), (x0 + 43, 54 + (k % 2) * 10), (x0 + 37, 54 + (k % 2) * 10)], A_LIT)
    c.rect(0, 0, PW, 8, (30, 24, 22))
    _floor(c, 108, (78, 66, 56))
    for x in (90, 300, 500):   # long desks, a reader, a chained book open
        c.rect(x - 50, 104, x + 50, 110, (70, 46, 32))
        c.rect(x - 46, 110, x - 42, 128, (50, 34, 24))
        c.rect(x + 42, 110, x + 46, 128, (50, 34, 24))
        c.cut([(x - 12, 104), (x, 100), (x + 12, 104)], (226, 214, 184))
        c.line((x, 104), (x + 20, 110), 1, (110, 108, 110), shadow=False)
    _figure(c, 330, 122, (24, 22, 24), 1.0)   # the scholar in black
    _figure(c, 520, 124, (60, 50, 44), 0.9, hood=True)
    return c.finish()


def place_temple():
    """The Temple of the Hours: height and shadow, the great clock over the altar, candles."""
    c = Card(PW, PH, 5110, bg=(30, 26, 30))
    for x in (40, 160, 440, 560):   # pillars into the dark
        c.rect(x - 14, 0, x + 14, PH, (74, 70, 72))
        c.rect(x - 18, 112, x + 18, 120, (84, 80, 82))
    c.cut(_pointed(250, 2, 350, 100), (50, 44, 52))   # the window behind the clock
    c.cut(_pointed(258, 10, 342, 98), (60, 70, 110), shadow=False)
    c.ellipse(300, 54, 40, 40, (150, 120, 60), n=36)   # the clock
    c.ellipse(300, 54, 33, 33, (226, 214, 180), n=36, shadow=False)
    for i in range(12):
        a = i * np.pi / 6
        c.line((300 + np.cos(a) * 27, 54 + np.sin(a) * 27), (300 + np.cos(a) * 31, 54 + np.sin(a) * 31), 2, (60, 40, 30), shadow=False)
    c.line((300, 54), (300, 30), 3, (40, 30, 24))
    c.line((300, 54), (318, 62), 3, (40, 30, 24))
    _floor(c, 112, (70, 62, 58))
    c.rect(240, 96, 360, 116, (110, 90, 60))   # the altar
    c.rect(236, 92, 364, 98, (140, 120, 80))
    for k, x in enumerate((180, 196, 212, 388, 404, 420)):   # candles
        hh = 10 + (k % 3) * 5
        c.rect(x - 2, 112 - hh, x + 2, 112, (230, 220, 190))
        c.cut([(x - 2.5, 112 - hh), (x, 104 - hh), (x + 2.5, 112 - hh)], A_LIT, shadow=False)
    _figure(c, 210, 124, (170, 110, 40), 1.0, skirt=True)   # the priestess in ochre
    return c.finish()


def place_lion():
    """The Lion house's yard: raked sand behind bars, the house beyond, a woman at sword forms."""
    c = Card(PW, PH, 5120, bg=(150, 160, 170))
    c.rect(60, 10, 540, 90, (120, 70, 50))   # the house: red stone, a lion over the door
    for x in range(90, 520, 60):
        _a_window(c, x, 26, x + 22, 56, lit=False)
    c.rect(270, 50, 330, 92, A_DOOR)
    c.ellipse(300, 30, 16, 14, (196, 160, 90), n=16)
    c.cut([(286, 18), (300, 8), (314, 18)], (196, 160, 90))
    c.rect(0, 88, PW, PH, (210, 190, 150))   # the raked sand
    for k in range(8):
        c.rect(0, 94 + k * 5, PW, 95 + k * 5, (190, 170, 130), shadow=False)
    for x in (120, 140, 160, 470, 486, 502, 518):   # hired swords drilling by the stables
        _figure(c, x, 106, (150, 40, 34), 0.7)
    _figure(c, 300, 124, (220, 220, 220), 1.0)   # Ysolde, in white, at her forms
    c.line((306, 96), (330, 84), 2, (220, 220, 230))
    for x in range(0, PW + 1, 22):   # the bars of the gate, in front
        c.line((x, 0), (x, PH), 3, A_IRON)
    c.rect(0, 4, PW, 9, A_IRON)
    return c.finish()


def place_morvane():
    """House Morvane's gate: black iron in a black wall, the tower and the key carved over it."""
    c = Card(PW, PH, 5130, bg=(90, 96, 110))
    c.rect(400, 0, 470, PH, (40, 38, 44))   # the old tower behind
    c.rect(412, 20, 424, 40, A_LIT)
    _stone_wall(c, 0, 30, PW, PH, A_BLACK, np.random.default_rng(5131), rows=5, cols=12)
    c.cut(_pointed(240, 26, 360, PH), (30, 28, 32))   # the deep gate
    for x in range(250, 352, 14):
        c.line((x, 40), (x, PH), 4, A_IRON)
    for y in (70, 100):
        c.line((240, y), (360, y), 4, A_IRON)
    for x in range(254, 350, 14):   # studs
        for y in (56, 86, 116):
            c.ellipse(x + 7, y, 2, 2, (80, 76, 80), n=6, shadow=False)
    c.rect(286, 60, 314, 74, (20, 18, 22))   # the grille
    c.rect(282, 4, 318, 22, (60, 58, 64))   # the tower and key, carved
    c.rect(292, 6, 300, 20, (40, 38, 44), shadow=False)
    c.ellipse(308, 10, 3, 3, (40, 38, 44), n=8, shadow=False)
    c.line((308, 13), (308, 20), 2, (40, 38, 44), shadow=False)
    for x in (120, 150, 176):   # the bread line
        _figure(c, x, 132, (70, 64, 60), 0.9, hood=True)
    return c.finish()


def place_servants():
    """The servants' gate: a low wooden door in the black wall, coal, a girl with a bucket."""
    c = Card(PW, PH, 5140, bg=(90, 96, 110))
    _stone_wall(c, 0, 0, PW, PH, A_BLACK, np.random.default_rng(5141), rows=6, cols=12)
    c.rect(250, 44, 330, PH, (24, 20, 18))
    c.rect(256, 50, 296, PH, A_DOOR)   # the door, half open
    for y in (64, 104):
        c.rect(256, y, 296, y + 4, A_IRON)
    c.cut([(380, PH), (400, 110), (440, 104), (470, 116), (480, PH)], (30, 30, 32))   # a heap of coal
    c.rect(150, 100, 210, 126, (80, 60, 40))   # a cart
    c.ellipse(160, 128, 8, 8, (50, 36, 26), n=12)
    c.ellipse(200, 128, 8, 8, (50, 36, 26), n=12)
    _figure(c, 318, 130, (120, 100, 80), 0.95, skirt=True)   # the girl with the ashes
    c.rect(326, 108, 336, 120, (110, 110, 110))
    return c.finish()


def _noble_front(c, wall, crest):
    """A noble house behind its gate: the front, the gate pillars, the crest over the gate."""
    c.rect(40, 8, 560, 96, wall)
    for x in range(70, 540, 56):
        _a_window(c, x, 22, x + 22, 54, lit=False)
    c.rect(0, 90, PW, PH, (150, 140, 124))   # the drive
    for x in (220, 380):   # gate pillars
        c.rect(x - 12, 40, x + 12, PH, (130, 124, 116))
        c.rect(x - 15, 36, x + 15, 42, (150, 144, 136))
    c.rect(210, 18, 390, 38, (110, 100, 80))   # the crest board
    crest(c)


def place_ship():
    c = Card(PW, PH, 5150, bg=(150, 170, 190))
    def crest(c):   # a ship in full sail, gilt nearly gone
        c.cut([(270, 32), (330, 32), (320, 37), (280, 37)], (170, 140, 80))
        c.line((300, 32), (300, 19), 1.5, (170, 140, 80), shadow=False)
        c.cut([(290, 30), (300, 20), (310, 30)], (210, 200, 170), shadow=False)
    _noble_front(c, (160, 140, 110), crest)
    c.rect(420, 92, 520, 118, (100, 74, 48))   # the cart, bales
    for k in range(4):
        c.rect(424 + k * 24, 74, 444 + k * 24, 92, (190, 176, 140))
    c.ellipse(440, 120, 9, 9, (60, 44, 30), n=12)
    c.ellipse(500, 120, 9, 9, (60, 44, 30), n=12)
    _figure(c, 400, 128, (70, 50, 40), 1.0)   # Quayle in his fur collar
    c.ellipse(400, 98, 7, 3, (150, 120, 90), n=10)
    _figure(c, 540, 126, (90, 80, 70), 0.9)
    return c.finish()


def place_wheel():
    c = Card(PW, PH, 5160, bg=(150, 160, 175))
    def crest(c):   # a wheel
        c.ellipse(300, 28, 9, 9, (170, 150, 100), n=16)
        c.ellipse(300, 28, 6, 6, (110, 100, 80), n=16, shadow=False)
        for i in range(4):
            a = i * np.pi / 4
            c.line((300 - np.cos(a) * 8, 28 - np.sin(a) * 8), (300 + np.cos(a) * 8, 28 + np.sin(a) * 8), 1.2, (170, 150, 100), shadow=False)
    _noble_front(c, (150, 150, 156), crest)
    c.rect(120, 60, 170, 100, (70, 66, 64))   # the barred window with the ledger
    c.rect(124, 64, 166, 96, (40, 34, 30), shadow=False)
    _figure(c, 145, 100, (100, 70, 40), 0.9)   # the clerk in brown, behind it
    for x in range(126, 166, 8):
        c.line((x, 64), (x, 96), 2, A_IRON, shadow=False)
    c.cut([(116, 100), (174, 100), (170, 106), (120, 106)], (226, 216, 186))
    return c.finish()


def place_sheaf(shut):
    c = Card(PW, PH, 5170 + shut, bg=(160, 170, 170))
    def crest(c):   # a sheaf of wheat
        for dx in (-6, -3, 0, 3, 6):
            c.line((300, 34), (300 + dx * 1.6, 20), 1.4, (200, 170, 90), shadow=False)
            c.ellipse(300 + dx * 1.6, 20, 1.8, 3.2, (220, 190, 100), n=8, shadow=False)
        c.rect(296, 27, 304, 29, (140, 110, 60), shadow=False)
    _noble_front(c, (190, 170, 140), crest)
    if shut:   # the gate shut and hung with grey cloth, a notice
        c.rect(232, 44, 368, PH, (60, 58, 56))
        for x in range(232, 368, 17):
            c.cut([(x, 44), (x + 17, 44), (x + 14, 120), (x + 3, 118)], (150, 150, 152), off=(0.8, 1))
        c.rect(386, 70, 404, 92, (226, 216, 190))
    else:   # standing open, the almoner in grey handing out loaves to a line
        c.rect(232, 44, 244, PH, (60, 58, 56))
        c.rect(356, 44, 368, PH, (60, 58, 56))
        _figure(c, 300, 126, (130, 130, 134), 1.0, hood=True)
        c.ellipse(312, 100, 5, 3, (200, 160, 100), n=8)
        for x in (340, 364, 390, 414, 440):
            _figure(c, x, 130, (90, 76, 64), 0.85)
    return c.finish()


def place_warehouse(inside):
    """Grell's warehouse: the chained doors on the quay, or inside, barrels and the grating."""
    rng = np.random.default_rng(5180 + inside)
    c = Card(PW, PH, 5180 + inside, bg=(30, 28, 28))
    if not inside:
        for x in range(0, PW, 20):
            c.rect(x, 0, x + 18, PH, shade((40, 34, 30), rng.uniform(0.85, 1.15)), off=(0.5, 0.7))
        c.rect(200, 20, 400, PH, (46, 36, 28))
        c.line((300, 20), (300, PH), 4, (16, 14, 14))
        for y in (50, 90):
            c.line((204, y), (396, y), 6, (22, 22, 24))
        for k in range(9):   # the chain and the padlock
            c.ellipse(276 + k * 6, 70 + (k % 2) * 3, 4, 3, (110, 104, 96), n=10)
        c.rect(290, 74, 310, 96, (70, 66, 60))
        for k in range(5):   # something grey-green dragged in under the doors
            x = 240 + k * 28
            c.line((x, 126), (x + rng.uniform(-14, 14), PH), 4, (40, 62, 54), shadow=False)
        c.rect(0, 126, PW, PH, (56, 48, 40))
    else:
        for x in range(0, PW, 20):
            c.rect(x, 0, x + 18, PH, shade((44, 38, 34), rng.uniform(0.85, 1.15)), off=(0.5, 0.7))
        for x in (60, 300, 540):
            c.rect(x - 8, 0, x + 8, PH, (30, 24, 20))
        c.rect(0, 100, PW, PH, (60, 50, 42))
        for k in range(10):   # barrels, stacked
            x = 40 + (k % 5) * 34 + (k // 5) * 17
            y = 112 - (k // 5) * 26
            c.ellipse(x, y, 15, 14, (100, 66, 36), n=16)
            c.rect(x - 15, y - 2, x + 15, y + 2, (40, 30, 24), shadow=False)
        c.cut([(380, 118), (500, 118), (520, 132), (360, 132)], (20, 18, 18))   # the grating
        for x in range(380, 504, 12):
            c.line((x, 118), (x - 8, 132), 2, A_IRON, shadow=False)
        c.line((300, 0), (300, 30), 1.2, (30, 28, 30), shadow=False)
        c.cut([(295, 30), (305, 30), (303, 40), (297, 40)], A_LIT)
    return c.finish()


# ---------------------------------------------------------------- Lehan's places

def _beams(c, col, rng, y=14):
    """A plank wall with a roof beam and posts: the inside of a Lehan building."""
    for x in range(0, PW, 22):
        c.rect(x, 0, x + 20, PH, shade(col, rng.uniform(0.85, 1.12)), off=(0.5, 0.7))
    c.rect(0, y - 8, PW, y, shade(col, 0.55))


def place_lehan_warehouse(gell):
    """Gell's warehouse: sacks and barrels, a hoist, porters, the clerk's high desk and the wage
    book; or Master Gell himself at the desk, rings on every finger."""
    rng = np.random.default_rng(5200 + gell)
    c = Card(PW, PH, 5200 + gell, bg=(48, 36, 26))
    _beams(c, (92, 66, 44), rng)
    for x in (130, 330, 520):   # posts
        c.rect(x - 7, 6, x + 7, PH, (60, 42, 28))
    c.cut([(380, 0), (440, 0), (440, 70), (380, 70)], (196, 170, 120))   # light from the loading door
    c.line((410, 6), (410, 52), 1.4, (40, 34, 30), shadow=False)   # the hoist rope and hook
    c.cut([(404, 52), (416, 52), (414, 60), (408, 64), (406, 58)], A_IRON)
    _floor(c, 104, (104, 80, 56))
    for k in range(9):   # barrels, stacked against the wall
        x = 30 + (k % 5) * 30 + (k // 5) * 15
        y = 114 - (k // 5) * 26
        c.ellipse(x, y, 14, 13, shade((120, 78, 42), rng.uniform(0.9, 1.1)), n=16)
        c.rect(x - 14, y - 2, x + 14, y + 1.5, (50, 36, 26), shadow=False)
    for k in range(7):   # sacks, heaped
        x = 200 + k * 20 + (k % 2) * 6
        y = 120 - (k % 3) * 10
        c.ellipse(x, y, 13, 10, shade((176, 150, 104), rng.uniform(0.88, 1.08)), n=14)
    _figure(c, 272, 134, (70, 56, 46), 1.8)   # a porter with a sack on his shoulder
    c.ellipse(286, 66, 16, 11, (176, 150, 104), n=14)
    _figure(c, 356, 132, (84, 64, 50), 1.6)
    if not gell:
        _figure(c, 512, 96, (60, 54, 70), 1.4)   # the clerk, perched behind the desk, quill up
        c.line((526, 52), (532, 36), 1.6, (230, 226, 214), shadow=False)
    # the high desk, the ledger, a candle
    c.cut([(452, 76), (566, 70), (566, 80), (452, 86)], (100, 66, 40))
    c.rect(458, 86, 464, 126, (70, 48, 30))
    c.rect(556, 80, 562, 126, (70, 48, 30))
    c.cut([(488, 72), (530, 70), (532, 78), (490, 80)], (230, 216, 180))   # the wage book, open
    c.line((509, 71), (510, 79), 1, (120, 100, 80), shadow=False)
    c.rect(546, 60, 550, 70, (236, 226, 200))
    c.ellipse(548, 56, 2.5, 4, A_LIT, n=8, shadow=False)
    if gell:
        # Master Gell: a heavy man in a rich coat, standing at the desk, gold at his fingers
        c.cut([(484, 126), (488, 80), (494, 70), (530, 70), (536, 80), (540, 126)], (110, 40, 36))
        c.ellipse(512, 60, 9, 10, (214, 168, 132), n=14)
        c.cut([(503, 56), (512, 48), (521, 56)], (80, 60, 44))
        for x, y in ((490, 96), (494, 100), (532, 96), (528, 101)):
            c.ellipse(x, y, 2.2, 2.2, (230, 190, 70), n=8, shadow=False)
    return c.finish()


def place_lehan_tannery(open_):
    """The tannery yard: vats, hides on frames, the lime pit, the tanner with brown arms, and the
    iron grate over the old cellar steps (lifted once the way down is open)."""
    rng = np.random.default_rng(5210 + open_)
    c = Card(PW, PH, 5210 + open_, bg=(150, 156, 150))   # an overcast sky over the yard
    for x in range(0, PW, 26):   # the yard's wooden fence
        c.rect(x, 30 + (x // 26 % 3) * 3, x + 24, 96, shade((96, 76, 54), rng.uniform(0.85, 1.12)), off=(0.5, 0.7))
    c.cut([(380, 34), (600, 20), (600, 70), (380, 70)], (84, 68, 52))   # the shed roof
    c.rect(390, 70, 600, 100, (62, 50, 40))
    _floor(c, 96, (120, 104, 80), lines=2)
    for k, x in enumerate((70, 150, 230)):   # hides stretched on frames
        c.rect(x - 30, 24, x - 26, 100, (70, 52, 36))
        c.rect(x + 26, 24, x + 30, 100, (70, 52, 36))
        c.line((x - 30, 28), (x + 30, 28), 3, (70, 52, 36))
        c.cut([(x - 22, 32), (x + 22, 32), (x + 18, 60), (x + 24, 88), (x - 4, 82), (x - 24, 90), (x - 18, 58)],
              shade([(170, 120, 80), (140, 96, 62), (190, 150, 110)][k], 1.0))
    for k, (x, col) in enumerate(((300, (110, 70, 40)), (360, (70, 84, 110)), (420, (120, 96, 60)))):   # the vats
        c.ellipse(x, 108, 26, 8, (60, 46, 34), n=20)
        c.ellipse(x, 107, 22, 6, col, n=20, shadow=False)
    c.ellipse(480, 120, 34, 8, (232, 228, 214), n=20)   # the lime pit
    if not open_:
        c.cut([(520, 104), (590, 104), (596, 128), (514, 128)], (26, 22, 20))   # the grate, shut
        for x in range(520, 594, 9):
            c.line((x, 104), (x - 4, 128), 2.4, A_IRON, shadow=False)
        c.ellipse(560, 116, 4, 4, (110, 100, 90), n=10)   # its padlock
    else:
        c.cut([(520, 104), (590, 104), (596, 128), (514, 128)], (12, 10, 10))   # steps going down
        for k in range(3):
            c.rect(524 + k * 4, 110 + k * 6, 586 - k * 4, 112 + k * 6, (60, 54, 48), shadow=False)
        c.cut([(516, 70), (592, 70), (590, 104), (518, 104)], (40, 36, 34))   # the grate, propped up
        for x in range(520, 590, 9):
            c.line((x, 72), (x, 102), 2.4, A_IRON, shadow=False)
    # the tanner, arms brown to the elbow, with a long paddle
    _figure(c, 250, 134, (90, 80, 70), 1.9, skirt=True)
    c.line((240, 82), (222, 108), 6, (110, 70, 40), shadow=False)
    c.line((260, 82), (282, 104), 6, (110, 70, 40), shadow=False)
    c.line((300, 40), (276, 126), 3, (100, 80, 56))
    c.cut([(272, 120), (282, 122), (278, 134), (268, 132)], (100, 80, 56))
    return c.finish()


def place_lehan_employer(kind):
    """The employer's house. "room": the bare room inside, a table, two chairs, a cold hearth, the
    man in the grey coat; "door": the door open a crack, a grey sleeve and an eye; "shut": the
    shutters closed, nobody home."""
    rng = np.random.default_rng(5220 + ["room", "door", "shut"].index(kind))
    if kind == "room":
        c = Card(PW, PH, 5220, bg=(70, 64, 58))
        for x in range(0, PW, 24):   # bare plaster, streaked
            c.rect(x, 0, x + 23, PH, shade((150, 140, 124), rng.uniform(0.92, 1.06)), off=(0.3, 0.5))
        c.rect(0, 0, PW, 8, (60, 50, 40))
        c.rect(70, 30, 170, 104, (110, 100, 90))   # the cold hearth
        c.rect(84, 50, 156, 104, (30, 26, 24))
        c.cut([(96, 104), (144, 104), (136, 96), (104, 96)], (70, 66, 62))   # dead ash
        c.rect(430, 26, 500, 74, (96, 104, 112))   # a shuttered window, grey light in the cracks
        for x in (446, 464, 482):
            c.line((x, 28), (x, 72), 1.2, (210, 210, 200), shadow=False)
        _floor(c, 104, (110, 86, 60))
        c.rect(250, 86, 380, 92, (96, 66, 42))   # the table, bare
        c.rect(258, 92, 264, 124, (70, 48, 30))
        c.rect(366, 92, 372, 124, (70, 48, 30))
        for x in (226, 404):   # two chairs
            c.rect(x - 10, 96, x + 10, 100, (90, 62, 40))
            c.rect(x - 10, 70, x - 7, 124, (70, 48, 30))
            c.rect(x + 7, 100, x + 10, 124, (70, 48, 30))
        _figure(c, 530, 134, (120, 120, 124), 2.0)   # the man in the plain grey coat
        for x in (456, 472):   # boots by the door, caked with the red mud of the shrine road
            c.cut([(x - 5, 108), (x + 3, 108), (x + 3, 124), (x + 10, 124), (x + 10, 130), (x - 5, 130)], (60, 44, 32))
            c.rect(x - 5, 124, x + 10, 130, (150, 70, 50), shadow=False)
        return c.finish()
    c = Card(PW, PH, 5221 if kind == "door" else 5222, bg=(140, 132, 118))
    for y in range(0, PH, 14):   # the narrow house's plain stone front
        for x in range(-((y // 14) % 2) * 20, PW, 40):
            c.rect(x, y, x + 38, y + 12, shade((150, 140, 124), rng.uniform(0.88, 1.08)), off=(0.3, 0.5))
    for x in (110, 490):   # shuttered windows either side
        c.rect(x - 34, 26, x + 34, 84, (70, 56, 42))
        c.line((x, 26), (x, 84), 2, (40, 32, 26), shadow=False)
    c.rect(240, 10, 360, PH, (52, 42, 34))   # the doorway
    c.rect(248, 16, 352, PH, (84, 62, 42))   # the door
    for y in (40, 96):
        c.line((250, y), (350, y), 3, (50, 38, 28), shadow=False)
    if kind == "door":
        c.rect(334, 16, 352, PH, (14, 12, 12))   # open a crack
        c.cut([(334, 64), (344, 62), (346, 92), (334, 94)], (120, 120, 124))   # a grey sleeve
        c.ellipse(343, 46, 3.6, 2.4, (230, 226, 214), n=10, shadow=False)   # an eye
        c.ellipse(343.5, 46, 1.4, 1.4, (30, 26, 24), n=8, shadow=False)
    else:
        c.rect(296, 70, 304, 76, (40, 36, 34))   # a bolted door, the step unswept
        for k in range(6):
            c.ellipse(rng.uniform(250, 350), rng.uniform(124, 134), 6, 2, (120, 100, 60), n=8, shadow=False)
    c.rect(0, 128, PW, PH, (110, 100, 86))
    return c.finish()


def lehan_places():
    place_lehan_warehouse(0).save(OUT / "paper_place_lehan_warehouse.png")
    place_lehan_warehouse(1).save(OUT / "paper_place_lehan_warehouse_gell.png")
    place_lehan_tannery(0).save(OUT / "paper_place_lehan_tannery.png")
    place_lehan_tannery(1).save(OUT / "paper_place_lehan_tannery_open.png")
    for k in ("room", "door", "shut"):
        place_lehan_employer(k).save(OUT / ("paper_place_lehan_employer_%s.png" % k))


def place_feast():
    """Founders' Night in the Morvane hall: hammer beams in the dark, a great fire, the long table."""
    c = Card(PW, PH, 5150, bg=(26, 22, 24))
    for x in range(30, PW, 90):   # the hammer-beam roof
        c.line((x, 0), (x + 30, 34), 6, (44, 34, 30))
        c.line((x + 60, 0), (x + 30, 34), 6, (44, 34, 30))
        c.rect(x + 26, 30, x + 34, 52, (50, 38, 32))
    _stone_wall(c, 0, 50, PW, PH, A_BLACK, np.random.default_rng(5151), rows=3, cols=14)
    c.rect(500, 58, 580, 112, (30, 22, 18))   # the fireplace
    c.cut([(510, 112), (522, 80), (532, 96), (542, 70), (552, 94), (566, 84), (570, 112)], (236, 140, 60))
    c.cut([(526, 112), (536, 92), (546, 104), (556, 90), (562, 112)], (250, 210, 110), shadow=False)
    for x in (70, 210, 350):   # banners of the five houses
        c.cut([(x, 52), (x + 26, 52), (x + 26, 84), (x + 13, 76), (x, 84)], [(120, 40, 34), (60, 80, 50), (40, 60, 90)][(x // 140) % 3])
    looks = [(110, 40, 36), (60, 90, 60), (110, 110, 110), (40, 60, 100), (30, 28, 32), (130, 120, 70), (110, 40, 36), (110, 110, 110)]
    for i, x in enumerate(range(40, 480, 54)):   # the guests behind the table
        _figure(c, x, 110, looks[i % len(looks)], 0.85)
    c.rect(20, 108, 490, 120, (70, 50, 36))   # the table
    c.rect(20, 104, 490, 109, (220, 210, 190), shadow=False)   # the cloth
    for x in range(36, 480, 38):   # the Founders' gold
        c.ellipse(x, 102, 4, 3, A_BRASS, n=8, shadow=False)
        c.rect(x + 12, 96, x + 15, 104, A_LIT, shadow=False)
    c.rect(36, 120, 44, PH, (50, 36, 26))
    c.rect(466, 120, 474, PH, (50, 36, 26))
    return c.finish()


def place_cellar():
    """Under the old tower: crates of shrine stones in rows, and the iron door with no keyhole."""
    c = Card(PW, PH, 5160, bg=(20, 18, 20))
    _stone_wall(c, 0, 0, PW, PH, (40, 38, 42), np.random.default_rng(5161), rows=6, cols=14)
    c.cut(_pointed(240, 14, 360, PH), (14, 12, 14))   # the arch the door stands in
    c.rect(254, 34, 346, PH, (34, 34, 38))   # the iron door
    for y in (50, 120):
        c.line((254, y), (346, y), 3, (24, 24, 28))
    c.ellipse(300, 82, 16, 16, (22, 22, 26), n=24)   # the hollow
    for r in (12, 8, 4):
        c.ellipse(300, 82, r, r, (60, 58, 64), n=20, shadow=False)
        c.ellipse(300, 82, r - 1.5, r - 1.5, (22, 22, 26), n=20, shadow=False)
    c.cut([(296, 84), (297, 78), (299, 81), (301, 77), (303, 81), (304, 84)], A_BRASS, shadow=False)   # the tiny crown
    for row, y in enumerate((112, 124)):   # crates in rows, like the dead
        for x in list(range(16, 220, 46)) + list(range(372, PW - 20, 46)):
            c.rect(x + row * 8, y - 18, x + row * 8 + 38, y + 6, (92, 70, 48))
            c.line((x + row * 8, y - 6), (x + row * 8 + 38, y - 6), 2, (60, 44, 30), shadow=False)
    c.rect(150, 54, 158, 70, (50, 40, 30))   # a lantern on the wall
    c.ellipse(154, 62, 4, 6, A_LIT, n=10, shadow=False)
    return c.finish()


def places():
    place_library().save(OUT / "paper_place_library.png")
    place_temple().save(OUT / "paper_place_temple.png")
    place_lion().save(OUT / "paper_place_lion.png")
    place_morvane().save(OUT / "paper_place_morvane.png")
    place_servants().save(OUT / "paper_place_servants.png")
    place_ship().save(OUT / "paper_place_ship.png")
    place_wheel().save(OUT / "paper_place_wheel.png")
    place_sheaf(0).save(OUT / "paper_place_sheaf.png")
    place_sheaf(1).save(OUT / "paper_place_sheaf_shut.png")
    place_warehouse(0).save(OUT / "paper_place_warehouse.png")
    place_warehouse(1).save(OUT / "paper_place_warehouse_in.png")
    place_feast().save(OUT / "paper_place_feast.png")
    place_cellar().save(OUT / "paper_place_cellar.png")
    lehan_places()


if __name__ == "__main__":
    import sys
    parts = sys.argv[1:] or ["lehan", "screens", "oggal", "aubermont", "world", "dungeons", "dungeon_props", "inns_and_shops", "title_and_faces", "places"]
    for part in parts:
        globals()[part]()
    print("wrote paper textures to", OUT)
