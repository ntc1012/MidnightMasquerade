"""Generate Belle Epoque Dead Cells-inspired 256x32 pixel-art tileset.

Drop-in compatible with scripts/market.gd (8 tiles of 32x32 in row 0):
  0..3 : Wet cobblestone promenade surface variants (y == 9)
  4..5 : Sub-floor Belle Epoque brick & wrought-iron arch masonry (y == 10..11)
  6..7 : Wrought-iron balcony & hanging gaslight ledge variants
"""
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "art" / "tiles.png"

INK = (12, 11, 25, 255)         # #0c0b19
SLATE_DARK = (20, 15, 36, 255)  # #140f24
SLATE_MID = (36, 26, 56, 255)   # #241a38
SLATE_LITE = (58, 44, 84, 255)  # #3a2c54
IRON_MID = (44, 48, 68, 255)    # #2c3044
IRON_LITE = (86, 94, 122, 255)  # #565e7a
BRASS = (212, 155, 75, 255)     # #d49b4b
RIM = (255, 203, 136, 255)      # #ffcb88
IVORY = (245, 234, 212, 255)    # #f5ead4
CRIMSON = (146, 36, 61, 255)    # #92243d
TEAL = (91, 223, 216, 255)      # #5bdfd8
TRANSPARENT = (0, 0, 0, 0)


def put(img, x, y, col):
    if 0 <= x < img.width and 0 <= y < img.height:
        img.putpixel((x, y), col)


def rect(img, x, y, w, h, col):
    for yy in range(y, y + h):
        for xx in range(x, x + w):
            put(img, xx, yy, col)


def draw_ground_tile(img, tx, variant):
    ox = tx * 32
    rect(img, ox, 0, 32, 32, SLATE_DARK)

    # Top wet cobblestone rim highlight (gold/gaslight reflection)
    rect(img, ox, 0, 32, 1, RIM)
    rect(img, ox, 1, 32, 1, BRASS)
    for rx in (3 + variant * 4, 14, 25 - variant * 2):
        put(img, ox + rx % 32, 0, IVORY)
        # Subtle teal spirit-puddle sheen on wet stone
        if variant in (1, 3) and rx == 14:
            rect(img, ox + 12, 0, 5, 1, TEAL)
            rect(img, ox + 13, 1, 3, 1, (54, 130, 140, 255))

    # Carved Parisian curbstone (rows 2..7)
    rect(img, ox, 2, 32, 5, SLATE_MID)
    rect(img, ox, 7, 32, 1, INK)
    rect(img, ox, 8, 32, 1, IRON_LITE)

    seams = [0, 11, 23] if variant % 2 == 0 else [5, 17, 28]
    for sx in seams:
        rect(img, ox + sx, 2, 1, 5, INK)
        rect(img, ox + (sx + 1) % 32, 2, 1, 4, SLATE_LITE)

    # Small brass rivet / filigree inlay on curb
    bx = 16 if variant % 2 == 0 else 10
    rect(img, ox + bx, 4, 3, 2, BRASS)
    put(img, ox + bx + 1, 4, IVORY)

    # Lower arched masonry courses (rows 9..31)
    for row_y, bw, off in [(9, 16, 0), (17, 16, 8), (25, 16, 4)]:
        rect(img, ox, row_y, 32, 1, SLATE_LITE if row_y == 9 else SLATE_MID)
        rect(img, ox, row_y + 7, 32, 1, INK)
        for k in range(off, 32, bw):
            rect(img, ox + k, row_y, 1, 7, INK)
            put(img, ox + (k + 1) % 32, row_y + 1, SLATE_LITE)

    if variant == 2:
        for dx, dy in [(7, 12), (8, 13), (8, 14), (9, 15)]:
            put(img, ox + dx, dy, INK)


def draw_subfloor_tile(img, tx, variant):
    ox = tx * 32
    rect(img, ox, 0, 32, 32, INK)
    for idx, (row_y, bw, off) in enumerate([(0, 16, 0), (8, 16, 8), (16, 16, 4), (24, 16, 12)]):
        rect(img, ox, row_y + 1, 32, 6, SLATE_DARK)
        rect(img, ox, row_y + 1, 32, 1, SLATE_MID if (idx + variant) % 2 == 0 else (26, 20, 42, 255))
        for bx in range(off, 32, bw):
            rect(img, ox + bx, row_y, 1, 8, INK)
            put(img, ox + (bx + 1) % 32, row_y + 2, SLATE_LITE)
            if (bx + idx + variant) % 3 == 0:
                put(img, ox + (bx + 6) % 32, row_y + 4, SLATE_MID)


def draw_platform_tile(img, tx, variant):
    ox = tx * 32
    rect(img, ox, 0, 32, 32, TRANSPARENT)

    # Walkable iron-and-brass balcony deck (rows 0..7)
    rect(img, ox, 0, 32, 1, IVORY)
    rect(img, ox, 1, 32, 1, RIM)
    rect(img, ox, 2, 32, 2, BRASS)
    rect(img, ox, 4, 32, 3, IRON_MID)
    rect(img, ox, 7, 32, 1, INK)

    # Iron filigree lattice & rivets
    for px in (0, 15, 31):
        rect(img, ox + px, 2, 1, 5, INK)
    for rx in (7, 23):
        rect(img, ox + rx, 4, 2, 2, BRASS)

    if variant == 0:
        # Wrought-iron scroll bracket
        rect(img, ox + 2, 8, 28, 2, IRON_MID)
        rect(img, ox + 4, 10, 24, 1, INK)
        for i in range(6):
            put(img, ox + 6 + i, 10 + i, IRON_MID)
            put(img, ox + 25 - i, 10 + i, IRON_MID)
            put(img, ox + 7 + i, 10 + i, BRASS if i % 2 == 0 else INK)
            put(img, ox + 24 - i, 10 + i, BRASS if i % 2 == 0 else INK)
        rect(img, ox + 13, 10, 6, 4, CRIMSON)
        rect(img, ox + 15, 11, 2, 2, RIM)
    else:
        # Hanging Belle Epoque gaslight lantern under balcony
        rect(img, ox + 2, 8, 28, 2, IRON_MID)
        rect(img, ox + 15, 10, 2, 3, INK)
        rect(img, ox + 12, 13, 8, 1, BRASS)
        rect(img, ox + 13, 14, 6, 7, INK)
        rect(img, ox + 14, 15, 4, 5, TEAL)
        rect(img, ox + 15, 16, 2, 3, IVORY)
        rect(img, ox + 14, 21, 4, 1, BRASS)


def main():
    img = Image.new("RGBA", (256, 32), TRANSPARENT)
    for v in range(4):
        draw_ground_tile(img, v, v)
    for v in range(2):
        draw_subfloor_tile(img, 4 + v, v)
    for v in range(2):
        draw_platform_tile(img, 6 + v, v)
    img.save(OUT)
    print(f"Saved Belle Epoque tileset to {OUT} ({img.size})")


if __name__ == "__main__":
    main()
