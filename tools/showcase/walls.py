"""Draws the wallpapers for the pictures in the README, so that no one else's are in them. Usage: walls.py OUTPUT_DIR"""
import colorsys, math, os, sys
from concurrent.futures import ProcessPoolExecutor
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

W, H, K = 1920, 1080, 2     # drawn twice as large, for smooth edges
def rgb(h, s, v): return tuple(round(c * 255) for c in colorsys.hsv_to_rgb(h % 1, max(0, min(1, s)), max(0, min(1, v))))
def sky(stops):
    at, colors = [s[0] for s in stops], np.array([s[1] for s in stops], float)
    y = np.linspace(0, 1, H * K)
    rows = np.stack([np.interp(y, at, colors[:, i]) for i in range(3)], 1)
    return Image.fromarray(np.repeat(rows[:, None], W * K, 1).round().astype("uint8"))
def line(r, base, height, rough, step):
    """A ridge: waves on waves, each half as high and twice as fast."""
    x = np.arange(0, W * K + step, step); y = np.zeros(len(x)); a, f = 1, rough
    for _ in range(7): y += a * np.sin(x / (W * K) * f * math.tau + r.uniform(0, math.tau)); a *= .5; f *= r.uniform(1.8, 2.3)
    return list(zip(x.tolist(), ((base - y * height) * H * K).tolist()))
def land(d, points, color): d.polygon(points + [(W * K, H * K), (0, H * K)], fill=color)
def disc(im, x, y, rad, color, glow=0):
    x, y, rad = x * W * K, y * H * K, rad * H * K
    if glow:
        small = Image.new("L", (W // 4, H // 4)); q = 4 * K
        ImageDraw.Draw(small).ellipse(((x - rad * 1.5) / q, (y - rad * 1.5) / q, (x + rad * 1.5) / q, (y + rad * 1.5) / q), fill=glow)
        im.paste(color, (0, 0), small.filter(ImageFilter.GaussianBlur(rad / q)).resize(im.size))
    ImageDraw.Draw(im).ellipse((x - rad, y - rad, x + rad, y + rad), fill=color)
def stars(d, r, n, top=.6):
    for _ in range(n):
        x, y, s = r.uniform(0, W * K), r.uniform(0, H * K * top), r.choice([1, 1, 2, 3]) * K / 2
        d.ellipse((x - s, y - s, x + s, y + s), fill=(235, 235, 245))

def mountains(r, h, h2, dark):
    im = sky([(0, rgb(h2, .5, .22 if dark else .45)), (.5, rgb(h, .5, .6 if dark else .85)), (1, rgb(h, .4, .8 if dark else .97))])
    if dark: stars(ImageDraw.Draw(im), r, 120, .35)
    disc(im, r.uniform(.25, .75), r.uniform(.28, .42), .1, rgb(h, .2, 1), 120); d = ImageDraw.Draw(im)
    for i in range(6): land(d, line(r, .5 + i * .09, .05 + i * .006, 1.5 + i * .4, 6), rgb(h + (h2 - h) * i / 5, .42 + i * .06, .66 - i * .11))
    return im
def dunes(r, h, h2, dark):
    im = sky([(0, rgb(h2, .45, .3 if dark else .8)), (.6, rgb(h, .35, .7 if dark else .98)), (1, rgb(h, .3, .9))])
    disc(im, r.uniform(.15, .85), .25, .07, rgb(h, .12, 1), 90); d = ImageDraw.Draw(im)
    for i in range(5):
        x = np.arange(0, W * K + 8, 8); p, f = r.uniform(0, 6), r.uniform(.6, 1.2)
        y = (.52 + i * .11 - .08 * np.abs(np.sin(x / (W * K) * math.pi * f * 2 + p)) ** 1.5) * H * K
        land(d, list(zip(x.tolist(), y.tolist())), rgb(h, .5 + i * .07, .86 - i * .15))
    return im
def sea(r, h, h2, dark):
    im = sky([(0, rgb(h2, .6, .18 if dark else .55)), (.55, rgb(h, .5, .6 if dark else .95))] + [(1, rgb(h, .4, .8))])
    x = r.uniform(.3, .7); disc(im, x, .4, .12, rgb(h, .15, 1), 140); d = ImageDraw.Draw(im)
    d.rectangle((0, .55 * H * K, W * K, H * K), fill=rgb(h2, .65, .3))
    for i in range(46):
        y = (.555 + (i / 46) ** 1.5 * .44) * H * K; w = (.05 + .1 * r.random() + i * .002) * W * K; c = (x + r.uniform(-.03, .03)) * W * K
        d.rounded_rectangle((c - w, y, c + w, y + 3 * K + i * K * .12), 4 * K, fill=rgb(h, .35, .95 - i * .009))
    return im
def city(r, h, h2, dark):
    im = sky([(0, rgb(h2, .6, .16)), (1, rgb(h, .6, .75))]); stars(ImageDraw.Draw(im), r, 90, .4)
    disc(im, r.uniform(.2, .8), .3, .09, rgb(h, .15, 1), 80); d = ImageDraw.Draw(im)
    for i in range(3):
        x = -40
        while x < W * K:
            w, top = r.integers(70, 190) * K, (.42 + i * .14 + r.uniform(0, .2)) * H * K
            d.rounded_rectangle((x, top, x + w, H * K + 40), 10 * K, fill=rgb(h2, .5, .42 - i * .15))
            if i:
                for a in range(int(x + 16 * K), int(x + w - 20 * K), 24 * K):
                    for b in range(int(top + 20 * K), H * K, 34 * K):
                        if r.random() < .22: d.rounded_rectangle((a, b, a + 10 * K, b + 15 * K), 2 * K, fill=rgb(h, .35, .95))
            x += w + r.integers(-6, 14) * K
    return im
def pines(r, h, h2, dark):
    im = sky([(0, rgb(h2, .35, .35 if dark else .75)), (1, rgb(h, .25, .7 if dark else .96))]); disc(im, r.uniform(.2, .8), .3, .08, rgb(h, .1, 1), 110)
    d = ImageDraw.Draw(im)
    for i in range(5):
        base = .6 + i * .1; ridge = line(r, base, .025, 1.5, 6); tone = rgb(h + (h2 - h) * i / 4, .3 + i * .1, .62 - i * .125); land(d, ridge, tone)
        for _ in range(46 - i * 6):
            x, y = ridge[r.integers(0, len(ridge))]; t = (.05 + .035 * i) * H * K * r.uniform(.6, 1.2)
            for k in range(4): w = t * (.12 + k * .05); top = y - t + k * t * .22; d.polygon([(x, top), (x - w, top + t * .36), (x + w, top + t * .36)], fill=tone)
    return im
def waves(r, h, h2, dark):
    im = Image.new("RGB", (W * K, H * K), rgb(h, .25 if not dark else .6, .95 if not dark else .2)); d = ImageDraw.Draw(im); n = 7
    for i in range(n):
        x = np.arange(0, W * K + 8, 8); p, t = r.uniform(0, 6), i / (n - 1)
        y = (.1 + i * .14 + .07 * np.sin(x / (W * K) * math.tau * r.uniform(.7, 1.2) + p)) * H * K
        land(d, list(zip(x.tolist(), y.tolist())), rgb(h + (h2 - h) * t, .45 + .35 * t, (.95 - .5 * t) if not dark else .3 + .45 * t))
    return im
def planet(r, h, h2, dark):
    im = sky([(0, rgb(h2, .7, .07)), (1, rgb(h2, .6, .2))]); stars(ImageDraw.Draw(im), r, 420, 1)
    x, y, rad = r.uniform(.35, .65), .5, .27; disc(im, x, y, rad, rgb(h, .5, .95), 110)
    ball = Image.new("L", im.size); cx, cy, R = x * W * K, y * H * K, rad * H * K; ImageDraw.Draw(ball).ellipse((cx - R, cy - R, cx + R, cy + R), fill=255)
    bands = im.copy(); d = ImageDraw.Draw(bands)
    for i in range(9): top = cy - R + i * R * 2 / 9; d.rectangle((cx - R, top, cx + R, top + R * r.uniform(.08, .2)), fill=rgb(h + r.uniform(-.04, .04), .55, r.uniform(.6, .9)))
    im.paste(bands, (0, 0), ball); return im

# name: picture, main colour, second colour, dark
WALLS = {
    "ember": (mountains, .07, .92, 1), "coral": (waves, .02, .95, 0), "rust": (dunes, .05, .0, 1), "lantern": (city, .08, .97, 1), "mars": (planet, .03, .9, 1),
    "amber": (dunes, .1, .06, 0), "harvest": (pines, .11, .05, 0), "honey": (waves, .13, .07, 0), "noon": (mountains, .14, .1, 0),
    "meadow": (mountains, .24, .36, 0), "moss": (pines, .3, .4, 1), "lime": (waves, .22, .36, 0), "fern": (dunes, .33, .42, 1),
    "lagoon": (sea, .47, .52, 0), "mint": (mountains, .44, .5, 0), "teal": (pines, .5, .56, 1), "reef": (waves, .48, .58, 1),
    "harbour": (city, .55, .63, 1), "glacier": (mountains, .56, .6, 0), "deep": (sea, .58, .64, 1), "neptune": (planet, .6, .68, 1), "cobalt": (waves, .58, .68, 1),
    "dusk": (mountains, .74, .68, 1), "violet": (sea, .78, .72, 1), "iris": (pines, .72, .76, 0), "neon": (city, .86, .73, 1),
    "blossom": (dunes, .93, .85, 0), "orchid": (waves, .88, .76, 0), "rose": (sea, .95, .84, 0), "venus": (planet, .9, .76, 1),
}
def draw(job):
    i, (name, (how, h, h2, dark)) = job
    if h2 - h > .5: h2 -= 1
    how(np.random.default_rng(7 + i), h, h2, dark).resize((W, H), Image.LANCZOS).save(f"{sys.argv[1]}/{name}.png")
if __name__ == "__main__":
    os.makedirs(sys.argv[1], exist_ok=True)
    with ProcessPoolExecutor(4) as pool: list(pool.map(draw, enumerate(WALLS.items())))
