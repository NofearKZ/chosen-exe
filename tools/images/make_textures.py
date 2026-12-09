"""
Draws the CHOSEN.EXE interface textures and the 14 hero/killer emblems as PNGs into
assets/images. Everything is procedural (Pillow + numpy), drawn at 4x and downscaled.

    python tools/images/make_textures.py

Emblems use codenames only (brand-safety rule): each one is a single recognisable
detail on a dark badge, never a portrait or a logo.
"""

import math
import os

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

OUT = os.path.join(os.path.dirname(__file__), "..", "..", "assets", "images")
S = 1024  # working size for emblems (downscaled to 256)
rng = np.random.default_rng(11)


def save(img, name, size=None):
    os.makedirs(OUT, exist_ok=True)
    if size:
        img = img.resize((size, size), Image.LANCZOS)
    path = os.path.join(OUT, f"{name}.png")
    img.save(path)
    print(name, img.size)


# ---------------------------------------------------------------- interface textures

def noise_texture():
    a = rng.integers(0, 256, (512, 512), dtype=np.uint8)
    # a few horizontal tear lines, like a weak signal
    for _ in range(18):
        y = rng.integers(0, 512)
        h = int(rng.integers(1, 3))
        a[y : y + h] = np.clip(a[y : y + h].astype(int) + 90, 0, 255)
    save(Image.fromarray(a, "L").convert("RGB"), "CHOSEN_TEX_Static")


def scanline_texture():
    img = Image.new("RGBA", (8, 8), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.rectangle([0, 0, 7, 1], fill=(0, 0, 0, 255))
    d.rectangle([0, 4, 7, 5], fill=(0, 0, 0, 255))
    save(img, "CHOSEN_TEX_Scanlines")


def vignette_texture():
    n = 512
    y, x = np.mgrid[0:n, 0:n] / (n - 1) * 2 - 1
    r = np.sqrt((x * 0.92) ** 2 + (y * 1.0) ** 2)
    alpha = np.clip((r - 0.55) / 0.75, 0, 1) ** 1.6 * 255
    img = np.zeros((n, n, 4), np.uint8)
    img[..., 3] = alpha.astype(np.uint8)
    save(Image.fromarray(img, "RGBA"), "CHOSEN_TEX_Vignette")


def eclipse_texture():
    n = 1024
    y, x = np.mgrid[0:n, 0:n] / (n - 1) * 2 - 1
    r = np.sqrt(x * x + y * y)
    ang = np.arctan2(y, x)
    disk_r = 0.42
    # corona: bright rim fading out, with streamers
    streak = 0.55 + 0.45 * np.abs(np.sin(ang * 7 + np.sin(ang * 3) * 1.5)) ** 3
    corona = np.clip(1 - (r - disk_r) / (0.55 * streak), 0, 1) ** 2.2
    corona[r < disk_r] = 0
    rim = np.exp(-((r - disk_r) / 0.012) ** 2)
    col = np.zeros((n, n, 4))
    col[..., 0] = np.clip(corona * 1.0 + rim, 0, 1)
    col[..., 1] = np.clip(corona * 0.18 + rim * 0.55, 0, 1)
    col[..., 2] = np.clip(corona * 0.10 + rim * 0.35, 0, 1)
    col[..., 3] = np.clip(corona + rim, 0, 1)
    inside = r < disk_r
    col[inside] = [0.02, 0.0, 0.01, 1.0]
    img = Image.fromarray((col * 255).astype(np.uint8), "RGBA")
    save(img, "CHOSEN_TEX_EclipseSun", 512)


# ---------------------------------------------------------------- emblem helpers

def badge(fill=(18, 16, 24), rim=(90, 90, 110)):
    img = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    pad = 36
    d.ellipse([pad, pad, S - pad, S - pad], fill=rim)
    d.ellipse([pad + 22, pad + 22, S - pad - 22, S - pad - 22], fill=fill)
    return img, d


def glow(img, color, radius=40, strength=1.0):
    """Adds a soft glow of the given colour behind everything already drawn."""
    alpha = img.split()[3]
    g = Image.new("RGBA", img.size, color + (0,))
    blurred = alpha.filter(ImageFilter.GaussianBlur(radius))
    g.putalpha(blurred.point(lambda v: int(min(255, v * strength))))
    return Image.alpha_composite(g, img)


def layer():
    im = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    return im, ImageDraw.Draw(im)


def compose(base, top, glow_color=None, radius=30):
    if glow_color:
        top = glow(top, glow_color, radius)
    mask = Image.new("L", (S, S), 0)
    ImageDraw.Draw(mask).ellipse([58, 58, S - 58, S - 58], fill=255)
    top.putalpha(Image.fromarray(np.minimum(np.array(top.split()[3]), np.array(mask))))
    return Image.alpha_composite(base, top)


def poly_star(cx, cy, r_out, r_in, points, rot=0.0):
    pts = []
    for i in range(points * 2):
        r = r_out if i % 2 == 0 else r_in
        a = rot + math.pi * i / points
        pts.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    return pts


# ---------------------------------------------------------------- emblems

def emblem_speedster():
    base, _ = badge(rim=(40, 90, 210))
    top, d = layer()
    cx, cy, r = 600, 512, 230
    # speed lines
    for i, (y, ln, w) in enumerate([(400, 360, 26), (470, 430, 30), (545, 470, 32), (620, 420, 28), (690, 330, 22)]):
        d.rounded_rectangle([cx - r - ln, y - w // 2, cx - r * 0.4, y + w // 2], radius=w // 2, fill=(120, 190, 255, 200 - i * 20))
    # ball with spikes curling back
    spikes = poly_star(cx, cy, r * 1.22, r * 0.9, 7, rot=0.4)
    d.polygon(spikes, fill=(25, 70, 200, 255))
    d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(40, 105, 245, 255))
    d.ellipse([cx - r * 0.75, cy - r * 0.8, cx + r * 0.2, cy - r * 0.05], fill=(110, 170, 255, 255))
    d.ellipse([cx - r * 0.55, cy - r * 0.62, cx - r * 0.15, cy - r * 0.32], fill=(220, 240, 255, 255))
    # spin arcs
    for k in range(3):
        d.arc([cx - r * 0.85 + k * 20, cy - r * 0.85 + k * 20, cx + r * 0.85 - k * 20, cy + r * 0.85 - k * 20], 200 + k * 25, 300 + k * 25, fill=(20, 50, 160, 255), width=14)
    return compose(base, top, (80, 150, 255), 34)


def emblem_twintail():
    base, _ = badge(rim=(220, 150, 40))
    top, d = layer()
    bx, by = 512, 800

    def tail(side):
        # centre line bends outward, then curls back in at the tip
        cl = []
        for i in range(48):
            t = i / 47
            ang = math.radians(90 + side * (14 + 26 * t - 10 * t * t))
            ln = 520 * t
            cl.append((bx + side * 18 + math.cos(ang) * ln, by - math.sin(ang) * ln, t))
        def outline(t0, t1):
            pts = [(x, y, t) for x, y, t in cl if t0 <= t <= t1]
            left, right = [], []
            for k, (x, y, t) in enumerate(pts):
                nx, ny = (pts[min(k + 1, len(pts) - 1)][0] - pts[max(k - 1, 0)][0]), (pts[min(k + 1, len(pts) - 1)][1] - pts[max(k - 1, 0)][1])
                ln = math.hypot(nx, ny) or 1
                nx, ny = -ny / ln, nx / ln
                w = 18 + 78 * math.sin(math.pi * min(1, t * 1.02)) ** 0.6
                left.append((x + nx * w, y + ny * w))
                right.append((x - nx * w, y - ny * w))
            return left + right[::-1]
        d.polygon(outline(0, 1), fill=(245, 165, 40, 255), outline=(140, 80, 15, 255))
        d.polygon(outline(0.7, 1), fill=(255, 250, 240, 255))
        # fur lines
        for k in range(3):
            x, y, _ = cl[14 + k * 9]
            d.line([x - side * 30, y + 10, x + side * 25, y - 30], fill=(190, 110, 25, 255), width=10)

    tail(-1)
    tail(1)
    d.ellipse([bx - 80, by - 60, bx + 80, by + 60], fill=(235, 150, 35, 255), outline=(140, 80, 15, 255), width=8)
    return compose(base, top, (255, 190, 80), 30)


def emblem_overdrive():
    base, _ = badge(fill=(12, 10, 12), rim=(255, 120, 30))
    top, d = layer()
    for side in (-1, 1):
        cx = 512 + side * 190
        cy = 520
        # slanted black sclera (an angular almond)
        pts = [(cx - 170, cy + side * 40 - 20), (cx - 40 * side, cy - 120), (cx + 170, cy - side * 40 - 10), (cx + 40 * side, cy + 110)]
        d.polygon(pts, fill=(5, 5, 5, 255), outline=(255, 110, 20, 255))
        # orange ring iris with stripes
        d.ellipse([cx - 78, cy - 78, cx + 78, cy + 78], fill=(255, 120, 20, 255))
        d.ellipse([cx - 52, cy - 52, cx + 52, cy + 52], fill=(5, 5, 5, 255))
        for k in range(8):
            a = k * math.pi / 4
            d.line([cx + math.cos(a) * 52, cy + math.sin(a) * 52, cx + math.cos(a) * 78, cy + math.sin(a) * 78], fill=(10, 10, 10, 255), width=10)
        d.ellipse([cx - 22, cy - 22, cx + 22, cy + 22], fill=(255, 140, 40, 255))
    return compose(base, top, (255, 120, 30), 26)


def emblem_project50():
    base, _ = badge(fill=(16, 12, 14), rim=(200, 40, 50))
    top, d = layer()
    # golden ring
    d.ellipse([280, 280, 744, 744], outline=(255, 205, 60, 255), width=46)
    d.ellipse([300, 300, 724, 724], outline=(255, 240, 160, 255), width=8)
    # black feather crossing the ring
    pts = []
    for i in range(30):
        t = i / 29
        x = 300 + 460 * t
        y = 760 - 520 * t + math.sin(t * math.pi) * -60
        w = 90 * math.sin(math.pi * t) ** 0.8 + 6
        pts.append((x, y, w))
    left = [(x - w * 0.6, y - w * 0.8) for x, y, w in pts]
    right = [(x + w * 0.6, y + w * 0.8) for x, y, w in pts[::-1]]
    d.polygon(left + right, fill=(15, 15, 18, 255), outline=(220, 40, 50, 255))
    for x, y, w in pts[4:-4:2]:
        d.line([x, y, x - w * 0.6, y - w * 0.8], fill=(200, 40, 50, 255), width=5)
    d.line([pts[0][0], pts[0][1], pts[-1][0], pts[-1][1]], fill=(220, 40, 50, 255), width=8)
    return compose(base, top, (255, 200, 80), 26)


def emblem_guardian():
    base, _ = badge(rim=(200, 40, 50))
    top, d = layer()
    # fist: rounded block with knuckles and spikes
    d.rounded_rectangle([300, 400, 720, 720], radius=90, fill=(225, 40, 55, 255), outline=(120, 10, 20, 255), width=10)
    for i in range(4):
        x = 330 + i * 96
        d.rounded_rectangle([x, 330, x + 92, 470], radius=40, fill=(235, 55, 70, 255), outline=(120, 10, 20, 255), width=8)
    d.rounded_rectangle([250, 500, 360, 640], radius=40, fill=(225, 40, 55, 255), outline=(120, 10, 20, 255), width=8)
    for i in range(2):
        x = 380 + i * 190
        d.polygon([(x, 340), (x + 50, 200), (x + 100, 340)], fill=(240, 240, 245, 255), outline=(120, 120, 130, 255))
    d.rectangle([330, 720, 690, 790], fill=(240, 240, 245, 255))
    return compose(base, top, (255, 80, 90), 28)


def emblem_hammer():
    base, _ = badge(rim=(240, 90, 160))
    top, d = layer()
    cx, cy = 512, 512
    ang = math.radians(-35)

    def rot(px, py):
        x, y = px - cx, py - cy
        return (cx + x * math.cos(ang) - y * math.sin(ang), cy + x * math.sin(ang) + y * math.cos(ang))

    handle = [rot(490, 380), rot(534, 380), rot(534, 820), rot(490, 820)]
    d.polygon(handle, fill=(255, 220, 80, 255), outline=(140, 100, 20, 255))
    head = [rot(330, 230), rot(694, 230), rot(694, 420), rot(330, 420)]
    d.polygon(head, fill=(250, 80, 150, 255), outline=(120, 20, 70, 255))
    band = [rot(470, 230), rot(554, 230), rot(554, 420), rot(470, 420)]
    d.polygon(band, fill=(255, 220, 80, 255))
    return compose(base, top, (255, 120, 190), 28)


def emblem_crocodile():
    base, _ = badge(rim=(60, 170, 80))
    top, d = layer()
    # headphones arc
    d.arc([250, 230, 774, 754], 190, 350, fill=(230, 230, 235, 255), width=46)
    for x in (250, 662):
        d.rounded_rectangle([x, 470, x + 112, 650], radius=40, fill=(220, 190, 40, 255), outline=(90, 70, 10, 255), width=8)
    # jaw with teeth
    d.rounded_rectangle([380, 520, 644, 740], radius=60, fill=(60, 160, 70, 255), outline=(20, 70, 25, 255), width=8)
    for i in range(6):
        x = 395 + i * 42
        d.polygon([(x, 560), (x + 21, 610), (x + 42, 560)], fill=(250, 250, 250, 255))
        d.polygon([(x, 710), (x + 21, 662), (x + 42, 710)], fill=(250, 250, 250, 255))
    return compose(base, top, (100, 230, 110), 26)


def emblem_rabbit():
    base, _ = badge(rim=(150, 120, 230))
    top, d = layer()
    for side in (-1, 1):
        cx = 512 + side * 110
        pts = [(cx - 70, 640), (cx - 90 + side * 30, 330), (cx + side * 40, 170), (cx + 90 + side * 30, 330), (cx + 70, 640)]
        d.polygon(pts, fill=(245, 235, 225, 255), outline=(150, 120, 110, 255))
        d.polygon([(cx - 35, 600), (cx - 45 + side * 25, 350), (cx + side * 35, 240), (cx + 45 + side * 25, 350), (cx + 35, 600)], fill=(250, 190, 200, 255))
    # bow
    d.polygon([(512, 690), (380, 620), (380, 780)], fill=(230, 50, 80, 255))
    d.polygon([(512, 690), (644, 620), (644, 780)], fill=(230, 50, 80, 255))
    d.ellipse([472, 650, 552, 730], fill=(255, 90, 120, 255))
    return compose(base, top, (190, 160, 255), 26)


def emblem_sol():
    base, _ = badge(fill=(20, 12, 10), rim=(255, 140, 40))
    top, d = layer()
    flame = []
    for i in range(60):
        t = i / 59 * 2 * math.pi
        rr = 260 + 70 * math.sin(t * 5) * (0.5 + 0.5 * math.sin(t))
        flame.append((512 + math.sin(t) * rr * 0.75, 560 - math.cos(t) * rr * (1.15 if math.cos(t) > 0 else 0.7)))
    d.polygon(flame, fill=(255, 110, 20, 255))
    inner = [(512 + (x - 512) * 0.65, 600 + (y - 560) * 0.65) for x, y in flame]
    d.polygon(inner, fill=(255, 210, 60, 255))
    # gem
    d.polygon([(512, 520), (580, 600), (512, 700), (444, 600)], fill=(220, 30, 60, 255), outline=(255, 230, 230, 255))
    d.polygon([(512, 540), (550, 600), (512, 620)], fill=(255, 120, 140, 255))
    return compose(base, top, (255, 140, 40), 36)


def emblem_psychic():
    base, _ = badge(rim=(40, 220, 200))
    top, d = layer()
    # glow rings
    for k, a in enumerate([140, 90, 50]):
        rr = 300 + k * 40
        d.ellipse([512 - rr, 380 - rr * 0.35, 512 + rr, 380 + rr * 0.35], outline=(80, 255, 230, a), width=14)
    # open palm
    d.rounded_rectangle([390, 470, 640, 760], radius=70, fill=(235, 240, 245, 255), outline=(60, 120, 130, 255), width=8)
    for i, (x, h) in enumerate([(390, 300), (452, 250), (514, 240), (576, 270)]):
        d.rounded_rectangle([x, 760 - h - 200, x + 58, 560], radius=29, fill=(235, 240, 245, 255), outline=(60, 120, 130, 255), width=8)
    d.rounded_rectangle([300, 560, 420, 640], radius=36, fill=(235, 240, 245, 255), outline=(60, 120, 130, 255), width=8)
    d.ellipse([470, 560, 560, 650], fill=(80, 255, 230, 255))
    return compose(base, top, (60, 255, 220), 34)


def emblem_originalx():
    base, _ = badge(fill=(8, 4, 6), rim=(160, 10, 20))
    top, d = layer()
    for side in (-1, 1):
        cx = 512 + side * 170
        d.ellipse([cx - 120, 380, cx + 120, 560], fill=(0, 0, 0, 255), outline=(60, 0, 5, 255), width=6)
        d.ellipse([cx - 26, 444, cx + 26, 496], fill=(255, 20, 30, 255))
        # drips
        for k in range(2):
            x = cx - 50 + k * 70
            d.rounded_rectangle([x, 540, x + 22, 640 + k * 70], radius=11, fill=(170, 0, 15, 255))
            d.ellipse([x - 6, 620 + k * 70, x + 28, 660 + k * 70], fill=(170, 0, 15, 255))
    return compose(base, top, (255, 20, 30), 30)


def emblem_ancientx():
    base, _ = badge(fill=(14, 10, 8), rim=(150, 120, 60))
    top, d = layer()
    crown = [(270, 700), (270, 420), (380, 540), (450, 330), (512, 520), (574, 330), (644, 540), (754, 420), (754, 700)]
    d.polygon(crown, fill=(200, 160, 70, 255), outline=(90, 70, 25, 255))
    d.rectangle([270, 640, 754, 700], fill=(170, 130, 50, 255))
    # crack
    d.line([(560, 360), (520, 470), (560, 560), (500, 660), (530, 700)], fill=(15, 10, 8, 255), width=18)
    for x in (360, 512, 664):
        d.ellipse([x - 28, 640, x + 28, 696], fill=(120, 20, 25, 255))
    return compose(base, top, (230, 180, 80), 26)


def emblem_cursedplush():
    base, _ = badge(fill=(16, 12, 18), rim=(170, 60, 160))
    top, d = layer()
    d.ellipse([310, 380, 714, 760], fill=(150, 110, 170, 255), outline=(70, 40, 80, 255), width=10)
    # antenna + gem
    d.line([(512, 380), (512, 240)], fill=(70, 40, 80, 255), width=16)
    d.polygon([(512, 150), (570, 230), (512, 310), (454, 230)], fill=(230, 40, 60, 255), outline=(255, 200, 200, 255))
    # stitches
    d.line([(370, 570), (654, 570)], fill=(30, 20, 30, 255), width=10)
    for x in range(390, 650, 44):
        d.line([(x, 545), (x + 16, 595)], fill=(30, 20, 30, 255), width=10)
    # button eyes
    for x in (440, 584):
        d.ellipse([x - 34, 470, x + 34, 538], fill=(20, 15, 20, 255))
        d.line([(x - 20, 490), (x + 20, 518)], fill=(200, 200, 210, 255), width=6)
    return compose(base, top, (220, 80, 200), 26)


def emblem_mimic():
    base, _ = badge(fill=(10, 10, 12), rim=(200, 200, 210))
    top, d = layer()
    mask = []
    for i in range(48):
        t = i / 47 * 2 * math.pi
        mask.append((512 + math.sin(t) * 230, 520 - math.cos(t) * 290))
    d.polygon(mask, fill=(235, 232, 225, 255), outline=(90, 90, 95, 255))
    # split: dark wedge through the middle
    d.polygon([(500, 220), (540, 230), (500, 450), (560, 560), (520, 820), (480, 815), (515, 560), (455, 450)], fill=(10, 10, 12, 255))
    for x in (420, 610):
        d.polygon([(x - 60, 450), (x + 60, 430), (x + 40, 500), (x - 50, 505)], fill=(10, 10, 12, 255))
    d.arc([400, 560, 640, 720], 20, 160, fill=(10, 10, 12, 255), width=16)
    return compose(base, top, (230, 230, 240), 22)


EMBLEMS = {
    "Speedster": emblem_speedster,
    "TwinTail": emblem_twintail,
    "Overdrive": emblem_overdrive,
    "Project50": emblem_project50,
    "Guardian": emblem_guardian,
    "Hammer": emblem_hammer,
    "Crocodile": emblem_crocodile,
    "Rabbit": emblem_rabbit,
    "Sol": emblem_sol,
    "Psychic": emblem_psychic,
    "OriginalX": emblem_originalx,
    "AncientX": emblem_ancientx,
    "CursedPlush": emblem_cursedplush,
    "Mimic": emblem_mimic,
}


def contact_sheet(images):
    sheet = Image.new("RGBA", (256 * 7, 256 * 2), (40, 40, 48, 255))
    for i, (name, img) in enumerate(images.items()):
        sheet.alpha_composite(img.resize((256, 256), Image.LANCZOS), ((i % 7) * 256, (i // 7) * 256))
    sheet.save(os.path.join(OUT, "_emblems_preview.png"))


if __name__ == "__main__":
    noise_texture()
    scanline_texture()
    vignette_texture()
    eclipse_texture()
    made = {}
    for name, fn in EMBLEMS.items():
        img = fn()
        made[name] = img
        save(img, f"CHOSEN_EMB_{name}", 256)
    contact_sheet(made)
