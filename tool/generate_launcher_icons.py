#!/usr/bin/env python3
"""Draws the SMS Insight app mark and writes every Android icon asset.

The mark is a message bubble with a rising bar chart inside it: the whole app
is bank and telecom SMS turned into something you can read, and that is the
shortest way to draw it. The tallest bar is gold while the others are teal,
so the eye is taken to the growth rather than to the middle of the bubble.

Kept as a script rather than as checked-in artwork nobody can change, so the
geometry and the palette are editable and every density is regenerated
together. Run it from the project root:

    python3 tool/generate_launcher_icons.py

Everything is drawn in a 108-unit space — the Android adaptive icon canvas —
at sixteen times the final size, then reduced with a good filter. Drawing
small and sharpening never looks as clean as drawing large and reducing.
"""

from __future__ import annotations

import os
from PIL import Image, ImageDraw

# The adaptive icon canvas, and the circle inside it the launcher promises to
# keep visible. Art outside that circle may be cropped by the system mask.
CANVAS = 108
SAFE_DIAMETER = 66
SCALE = 16
MASTER = CANVAS * SCALE

# From the app palette (lib/shared/theme/app_colors.dart).
INK_START = (0x00, 0x37, 0x37)
INK_END = (0x00, 0x1A, 0x1F)
BUBBLE = (0xFF, 0xFF, 0xFF)
BAR_TEAL = (0x0A, 0x6A, 0x60)
# Deeper than the UI's #EFCA61: that gold is set on dark ink, and on a white
# bubble at 48px it washes out to cream.
BAR_GOLD = (0xE0, 0xA8, 0x2E)

# The bubble, in 108-space.
BUBBLE_BOX = (30, 26, 78, 68)
BUBBLE_RADIUS = 13
BUBBLE_TAIL = [(39, 67), (39, 80), (53, 67)]

# Three ascending bars on a shared baseline, centred under the bubble.
BAR_BASELINE = 60
BAR_WIDTH = 8
BAR_RADIUS = 2
BARS = [
    (37, 52, BAR_TEAL),
    (50, 45, BAR_TEAL),
    (63, 37, BAR_GOLD),
]

LAUNCHER_DENSITIES = {
    "mdpi": 48,
    "hdpi": 72,
    "xhdpi": 96,
    "xxhdpi": 144,
    "xxxhdpi": 192,
}

# Adaptive layers are always the full 108-unit canvas.
ADAPTIVE_DENSITIES = {
    "mdpi": 108,
    "hdpi": 162,
    "xhdpi": 216,
    "xxhdpi": 324,
    "xxxhdpi": 432,
}

NOTIFICATION_DENSITIES = {
    "mdpi": 24,
    "hdpi": 36,
    "xhdpi": 48,
    "xxhdpi": 72,
    "xxxhdpi": 96,
}

SPLASH_DENSITIES = {
    "mdpi": 96,
    "hdpi": 144,
    "xhdpi": 192,
    "xxhdpi": 288,
    "xxxhdpi": 384,
}

RES = os.path.join("android", "app", "src", "main", "res")


def ink_gradient(size: int) -> Image.Image:
    """The ink gradient, running top-left to bottom-right like the app's cards.

    Built small and enlarged: a gradient is exactly the kind of image that
    survives being scaled up, and computing three million pixels in Python
    to get the same result would be a waste.
    """
    seed = Image.new("RGB", (64, 64))
    pixels = seed.load()
    for y in range(64):
        for x in range(64):
            t = (x + y) / 126
            pixels[x, y] = tuple(
                round(start + (end - start) * t)
                for start, end in zip(INK_START, INK_END)
            )
    return seed.resize((size, size), Image.Resampling.BICUBIC)


def transform(point: tuple[float, float], zoom: float) -> tuple[float, float]:
    """Scales a 108-space point about the canvas centre, then to master pixels."""
    centre = CANVAS / 2
    x, y = point
    return (
        (centre + (x - centre) * zoom) * SCALE,
        (centre + (y - centre) * zoom) * SCALE,
    )


def bubble_mask(zoom: float, with_bars_cut_out: bool = False) -> Image.Image:
    """The bubble silhouette, optionally with the bars punched out of it.

    The cut-out version is for the monochrome and notification icons, where
    the whole mark is painted in one colour: bars drawn in that same colour
    would vanish into the bubble, while bars removed from it stay readable
    whatever the system tints it.
    """
    mask = Image.new("L", (MASTER, MASTER), 0)
    draw = ImageDraw.Draw(mask)

    left, top, right, bottom = BUBBLE_BOX
    draw.rounded_rectangle(
        [*transform((left, top), zoom), *transform((right, bottom), zoom)],
        radius=BUBBLE_RADIUS * SCALE * zoom,
        fill=255,
    )
    draw.polygon([transform(p, zoom) for p in BUBBLE_TAIL], fill=255)

    if with_bars_cut_out:
        for x, top_y, _ in BARS:
            draw.rounded_rectangle(
                [
                    *transform((x, top_y), zoom),
                    *transform((x + BAR_WIDTH, BAR_BASELINE), zoom),
                ],
                radius=BAR_RADIUS * SCALE * zoom,
                fill=0,
            )

    return mask


def draw_bars(canvas: Image.Image, zoom: float) -> None:
    draw = ImageDraw.Draw(canvas)
    for x, top_y, colour in BARS:
        draw.rounded_rectangle(
            [
                *transform((x, top_y), zoom),
                *transform((x + BAR_WIDTH, BAR_BASELINE), zoom),
            ],
            radius=BAR_RADIUS * SCALE * zoom,
            fill=(*colour, 255),
        )


def mark(zoom: float) -> Image.Image:
    """The mark in full colour, on transparency."""
    canvas = Image.new("RGBA", (MASTER, MASTER), (0, 0, 0, 0))
    white = Image.new("RGBA", (MASTER, MASTER), (*BUBBLE, 255))
    canvas.paste(white, (0, 0), bubble_mask(zoom))
    draw_bars(canvas, zoom)
    return canvas


def silhouette(zoom: float, colour: tuple[int, int, int]) -> Image.Image:
    """One flat colour, bars punched out. For monochrome and notifications."""
    canvas = Image.new("RGBA", (MASTER, MASTER), (0, 0, 0, 0))
    flat = Image.new("RGBA", (MASTER, MASTER), (*colour, 255))
    canvas.paste(flat, (0, 0), bubble_mask(zoom, with_bars_cut_out=True))
    return canvas


def legacy_icon() -> Image.Image:
    """The pre-Android-8 icon: the mark on its own rounded-square ground.

    Zoomed in, because this bitmap is the whole icon rather than the middle
    of a larger canvas the launcher will crop. At the adaptive icon's own
    proportions the mark would sit in a wide empty border.
    """
    ground = Image.new("RGBA", (MASTER, MASTER), (0, 0, 0, 0))
    shape = Image.new("L", (MASTER, MASTER), 0)
    ImageDraw.Draw(shape).rounded_rectangle(
        [0, 0, MASTER - 1, MASTER - 1],
        radius=22 * SCALE,
        fill=255,
    )
    ground.paste(ink_gradient(MASTER), (0, 0), shape)
    art = mark(zoom=1.3)
    return Image.alpha_composite(ground, art)


def write(image: Image.Image, folder: str, name: str, size: int) -> None:
    directory = os.path.join(RES, folder)
    os.makedirs(directory, exist_ok=True)
    path = os.path.join(directory, name)
    image.resize((size, size), Image.Resampling.LANCZOS).save(path)
    print(f"  {path}")


def main() -> None:
    if not os.path.isdir(RES):
        raise SystemExit(
            "Run this from the project root: android/app/src/main/res not found."
        )

    safe_zoom = SAFE_DIAMETER / 72
    print("Launcher icon, for launchers without adaptive icons:")
    legacy = legacy_icon()
    for density, size in LAUNCHER_DENSITIES.items():
        write(legacy, f"mipmap-{density}", "ic_launcher.png", size)

    print("Adaptive icon layers:")
    background = Image.new("RGBA", (MASTER, MASTER), (0, 0, 0, 0))
    background.paste(ink_gradient(MASTER), (0, 0))
    foreground = mark(zoom=safe_zoom)
    mono = silhouette(zoom=safe_zoom, colour=(0xFF, 0xFF, 0xFF))
    for density, size in ADAPTIVE_DENSITIES.items():
        write(background, f"mipmap-{density}", "ic_launcher_background.png", size)
        write(foreground, f"mipmap-{density}", "ic_launcher_foreground.png", size)
        write(mono, f"mipmap-{density}", "ic_launcher_monochrome.png", size)

    print("Notification icon, which Android paints in one colour:")
    # Larger than the launcher art: the status bar gives this 24dp in total,
    # and the adaptive icon's safe-zone padding would waste a third of it.
    notification = silhouette(zoom=1.42, colour=(0xFF, 0xFF, 0xFF))
    for density, size in NOTIFICATION_DENSITIES.items():
        write(notification, f"drawable-{density}", "ic_notification.png", size)

    print("Splash mark:")
    splash = mark(zoom=1.3)
    for density, size in SPLASH_DENSITIES.items():
        write(splash, f"drawable-{density}", "splash_logo.png", size)


if __name__ == "__main__":
    main()
