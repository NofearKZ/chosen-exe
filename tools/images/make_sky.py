"""Red Eclipse skybox for the CHOSEN.EXE lobby.

Writes three faces into assets/images:
  CHOSEN_SKY_EclipseSide.png  used for all four sides (horizon in the middle)
  CHOSEN_SKY_EclipseUp.png
  CHOSEN_SKY_EclipseDown.png

Near-black night above, a deep red glow at the horizon, sparse stars. The side face is
uniform left to right, so the four sides join without seams.
"""

from pathlib import Path

import numpy as np
from PIL import Image

OUT = Path(__file__).resolve().parents[2] / "assets" / "images"
SIZE = 1024
rng = np.random.default_rng(1993)

TOP = np.array([5, 2, 8], dtype=np.float32)
HORIZON = np.array([132, 22, 28], dtype=np.float32)
BELOW = np.array([70, 10, 16], dtype=np.float32)
BOTTOM = np.array([10, 2, 5], dtype=np.float32)


def stars(img: np.ndarray, rows: slice, count: int) -> None:
    h0 = rows.start or 0
    h1 = rows.stop or img.shape[0]
    ys = rng.integers(h0, h1, count)
    xs = rng.integers(0, img.shape[1], count)
    level = rng.uniform(90, 255, count)
    big = rng.random(count) < 0.08
    for y, x, v, b in zip(ys, xs, level, big):
        tint = np.array([v, v * rng.uniform(0.85, 1.0), v * rng.uniform(0.8, 1.0)])
        img[y, x] = np.maximum(img[y, x], tint)
        if b:
            for dy, dx in ((0, 1), (1, 0), (0, -1), (-1, 0)):
                yy, xx = y + dy, (x + dx) % img.shape[1]
                if 0 <= yy < img.shape[0]:
                    img[yy, xx] = np.maximum(img[yy, xx], tint * 0.55)


def side() -> np.ndarray:
    y = np.linspace(0.0, 1.0, SIZE, dtype=np.float32)[:, None]
    above = np.clip(y / 0.5, 0, 1) ** 3.2  # dark most of the way, glow near the horizon
    below = np.clip((y - 0.5) / 0.5, 0, 1) ** 0.6
    col = np.where(
        y <= 0.5,
        TOP + (HORIZON - TOP) * above,
        HORIZON + (BELOW - HORIZON) * np.clip(below * 2, 0, 1) + (BOTTOM - BELOW) * np.clip(below * 2 - 1, 0, 1),
    )
    img = np.repeat(col[:, None, :], SIZE, axis=1).reshape(SIZE, SIZE, 3).copy()
    # Faint horizontal haze bands just above the horizon (uniform across x: no seams).
    band_y = np.arange(SIZE)[:, None]
    for centre, strength in ((0.44, 10), (0.47, 16), (0.485, 12)):
        img += strength * np.exp(-((band_y / SIZE - centre) ** 2) / 0.00004)[:, :, None] * np.array([1.0, 0.18, 0.2])
    stars(img, slice(0, int(SIZE * 0.36)), 260)
    return img


def up() -> np.ndarray:
    img = np.tile(TOP, (SIZE, SIZE, 1)).astype(np.float32)
    stars(img, slice(0, SIZE), 520)
    return img


def down() -> np.ndarray:
    return np.tile(BOTTOM, (SIZE, SIZE, 1)).astype(np.float32)


def write(name: str, img: np.ndarray) -> None:
    Image.fromarray(np.clip(img, 0, 255).astype(np.uint8), "RGB").save(OUT / name)
    print("wrote", name)


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    write("CHOSEN_SKY_EclipseSide.png", side())
    write("CHOSEN_SKY_EclipseUp.png", up())
    write("CHOSEN_SKY_EclipseDown.png", down())
