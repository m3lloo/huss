"""Draws the HUSS launcher icon. Run: python tool/make_icon.py, then dart run flutter_launcher_icons."""
from PIL import Image, ImageDraw, ImageFilter
import math

S = 4                      # supersampling
N = 1024 * S
DARK = (11, 13, 13, 255)
LIME_TOP = (214, 255, 110)
LIME_BOT = (140, 226, 84)


def gradient():
    g = Image.new("RGBA", (N, N))
    px = g.load()
    for y in range(N):
        t = y / (N - 1)
        c = tuple(int(LIME_TOP[i] + (LIME_BOT[i] - LIME_TOP[i]) * t) for i in range(3)) + (255,)
        for x in range(N):
            px[x, y] = c
    return g


def mark(scale):
    """The character head with sound arcs, on a transparent layer. scale=1 fills ~72% of the canvas."""
    L = Image.new("RGBA", (N, N), (0, 0, 0, 0))
    d = ImageDraw.Draw(L)
    c = N / 2
    u = N / 1024 * scale

    # sound arcs left and right of the head
    for r, w in ((330, 40), (415, 40)):
        for side in (0, 1):
            cx, cy = c, c
            box = [cx - r * u, cy - r * u, cx + r * u, cy + r * u]
            a0, a1 = (-30, 30) if side == 1 else (150, 210)
            d.arc(box, a0, a1, fill=DARK, width=int(w * u))
            for a in (a0, a1):
                rad = (r - w / 2) * u
                x = cx + math.cos(math.radians(a)) * rad
                y = cy + math.sin(math.radians(a)) * rad
                d.ellipse([x - w * u / 2, y - w * u / 2, x + w * u / 2, y + w * u / 2], fill=DARK)

    # head
    hw = 205 * u
    top = c - hw
    d.rounded_rectangle([c - hw, top, c + hw, c + hw], radius=70 * u, fill=DARK)
    # face
    ink = LIME_TOP + (255,)
    for ex in (-92, 92):
        d.rounded_rectangle([c + (ex - 24) * u, c - 80 * u, c + (ex + 24) * u, c + 6 * u], radius=24 * u, fill=ink)
    d.arc([c - 100 * u, c - 60 * u, c + 100 * u, c + 120 * u], 28, 152, fill=ink, width=int(30 * u))
    for a in (28, 152):
        rad = (120 - 17 + 0) * u
        x = c + math.cos(math.radians(a)) * (100 * u - 15 * u)
        y = c + 30 * u + math.sin(math.radians(a)) * (90 * u - 15 * u)
        d.ellipse([x - 15 * u, y - 15 * u, x + 15 * u, y + 15 * u], fill=ink)
    return L


def save(img, path):
    img.resize((1024, 1024), Image.LANCZOS).save(path)


full = gradient()
# soft shadow under the mark
m = mark(0.92)
sh = Image.new("RGBA", (N, N), (0, 0, 0, 0))
sh.paste((0, 40, 0, 90), mask=m.split()[3].filter(ImageFilter.GaussianBlur(26 * S)).transform((N, N), Image.AFFINE, (1, 0, 0, 0, 1, -18 * S)))
full = Image.alpha_composite(full, sh)
full = Image.alpha_composite(full, m)
save(full, "assets/icon/icon.png")

fg = mark(1.12)
save(fg, "assets/icon/icon_foreground.png")
print("ok")
