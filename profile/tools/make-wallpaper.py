"""Fond « Brume » : crêtes de sapins dans le brouillard, généré, libre de droits."""
import sys, numpy as np
from PIL import Image, ImageDraw, ImageFilter
W, H = 2560, 1440
rng = np.random.default_rng(7)

def noise(n, octaves):
    x, out = np.linspace(0, 1, n), np.zeros(n)
    for o in octaves:
        out += np.interp(x, np.linspace(0, 1, o + 1), rng.uniform(-1, 1, o + 1)) / o ** .75
    return out

def cloud(lo, hi):
    a = np.zeros((H, W))
    for s, w in ((4, .55), (9, .3), (20, .15)):
        im = Image.fromarray((rng.random((s, s * 2)) * 255).astype("uint8")).resize((W, H), Image.BICUBIC)
        a += np.asarray(im) / 255 * w
    return lo + (hi - lo) * a

t = np.linspace(0, 1, H)[:, None, None]
img = (1 - t) * np.array([150, 158, 157.]) + t * np.array([84, 98, 98.])
img = np.repeat(img, W, 1) * cloud(.86, 1.14)[..., None]

far, near = np.array([118, 130, 129.]), np.array([13, 20, 21.])
L = 7
for i in range(L):
    k = i / (L - 1)
    base = H * (.36 + .52 * k ** 1.1) + noise(W, (3, 7, 16)) * H * (.10 - .03 * k)
    mask = Image.new("L", (W, H))
    d = ImageDraw.Draw(mask)
    d.polygon([(0, H), *enumerate(base.tolist()), (W, H)], fill=255)
    size, x = 34 + 250 * k ** 1.6, 0.
    while x < W:
        h = size * rng.uniform(.55, 1.35)
        y0 = base[min(int(x), W - 1)] + size * .15
        tiers = 9 + int(9 * k)
        for j in range(tiers):                       # étages de branches irréguliers
            f = j / tiers
            y = y0 - h + h * f
            w = h * .21 * (f + .06) * rng.uniform(.75, 1.2)
            d.polygon([(x, y - h * .07), (x - w, y + h * .10 * rng.uniform(.7, 1.3)), (x, y + h * .06),
                       (x + w * rng.uniform(.8, 1.1), y + h * .10)], fill=255)
        x += size * rng.uniform(.10, .42)
    m = np.asarray(mask.filter(ImageFilter.GaussianBlur(1.8 - 1.1 * k)))[..., None] / 255
    yy = np.arange(H)[:, None]
    fog = np.clip((yy - base[None, :]) / (H * .30), 0, 1) * (.75 - .55 * k) * cloud(.55, 1.45)
    fog = np.clip(fog, 0, 1)[..., None]
    col = far * (1 - k ** .8) + near * k ** .8
    img = img * (1 - m) + (col * (1 - fog) + np.array([128, 139, 138.]) * fog) * m

glow = np.exp(-(((np.arange(W) / W - .68) / .42) ** 2)[None, :] - ((np.arange(H) / H - .12) / .36)[:, None] ** 2)
img += glow[..., None] * np.array([46, 38, 24.])      # lumière chaude très douce
img += rng.normal(0, 1.6, (H, W, 1))                  # grain, évite les bandes
Image.fromarray(np.clip(img, 0, 255).astype("uint8")).save(sys.argv[1], quality=92)
