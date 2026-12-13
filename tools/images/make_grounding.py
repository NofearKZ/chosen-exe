"""
Screen vignette and the "grime" gradient that grounds props in the arena.

    python tools/images/make_grounding.py

vignette_cinematic.png  1024x1024, black with a smooth radial alpha (stretched to the
                        screen it becomes an oval that is darkest in the corners).
grime_bottom.png        128x1024, white with alpha: only the bottom 1/8 of the tile is
                        filled (dense at the very bottom, ragged noisy top edge), the rest
                        is transparent. Used as a Texture on side faces with a tall tile
                        so the band sits at the foot of a part (tint it per material).
"""

import os

import numpy as np
from PIL import Image, ImageFilter

OUT = os.path.join(os.path.dirname(__file__), "..", "..", "assets", "images")
rng = np.random.default_rng(7)


def save(arr, name):
    os.makedirs(OUT, exist_ok=True)
    img = Image.fromarray(arr.astype(np.uint8), "RGBA")
    img.save(os.path.join(OUT, f"{name}.png"))
    print(name, img.size)


def vignette():
    n = 1024
    y, x = np.mgrid[0:n, 0:n] / (n - 1) * 2 - 1
    # superellipse distance: wider clear centre, stronger corners
    d = (np.abs(x) ** 2.4 + np.abs(y) ** 2.4) ** (1 / 2.4)
    t = np.clip((d - 0.45) / (1.32 - 0.45), 0, 1)
    a = t * t * (3 - 2 * t)  # smoothstep
    a = a ** 1.15
    # a touch of dither so the gradient never bands on 8-bit screens
    a = np.clip(a * 255 + rng.uniform(-1.2, 1.2, a.shape), 0, 255)
    rgba = np.zeros((n, n, 4))
    rgba[..., 3] = a
    save(rgba, "vignette_cinematic")


def noise(h, w, scale):
    small = rng.random((max(2, h // scale), max(2, w // scale)))
    img = Image.fromarray((small * 255).astype(np.uint8)).resize((w, h), Image.BICUBIC)
    return np.asarray(img) / 255.0


def grime():
    h, w = 1024, 128
    band = h // 8  # bottom 128 px
    v = np.zeros((h, w))
    rows = np.arange(band)[:, None] / (band - 1)  # 0 at band top .. 1 at the bottom
    n = 0.55 * noise(band, w, 6) + 0.3 * noise(band, w, 18) + 0.15 * noise(band, w, 2)
    # ragged top edge: the noise pushes the fade up and down
    t = np.clip(rows * 1.25 + (n - 0.5) * 0.7, 0, 1)
    a = t ** 1.6 * (0.55 + 0.45 * n)
    a = np.clip(a * 1.15, 0, 1)
    v[h - band:, :] = a
    alpha = Image.fromarray((v * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(0.8))
    rgba = np.zeros((h, w, 4))
    lum = 200 + 55 * noise(h, w, 4)  # slight mottling in the colour itself
    rgba[..., 0] = lum
    rgba[..., 1] = lum
    rgba[..., 2] = lum
    rgba[..., 3] = np.asarray(alpha)
    save(rgba, "grime_bottom")


vignette()
grime()
