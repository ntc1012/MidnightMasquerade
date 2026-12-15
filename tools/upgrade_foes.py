"""Generate Belle Epoque enemy sprite sheets (768x384, 8x4 of 96x96).

Drop-in replacement for art/foe0.png, art/foe1.png, art/foe2.png:
  foe0: Top-Hat Clockwork Duelist (melee saber + mask)
  foe1: Floating Gaslight Chandelier (aerial spirit-flame turret)
  foe2: Armored Opera Carriage (heavy charging automaton)
Rows: 0=Patrol, 1=Telegraph/Warn, 2=Attack, 3=Hurt
"""
import math
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
ART = ROOT / "art"

INK = "#0c0b19"
OBSIDIAN = "#18142b"
TAILCOAT = "#271d3d"
IRON = "#3e4663"
WINE = "#92243d"
CRIMSON = "#ed3042"
BRASS = "#d49b4b"
GOLD = "#ffcb88"
IVORY = "#f5ead4"
TEAL = "#5bdfd8"


def draw_foe0(d, i, row, t):
    # Top-Hat Belle Epoque Duelist
    bob = round(math.sin(t) * 2)
    stride = round(math.cos(t) * 6)
    shift = -5 if row == 1 else (7 if row == 2 else 0)
    x = 44 + shift
    y = 38 + bob + (2 if row == 1 else (-2 if row == 2 else 0))

    # Boots & legs
    for j, col in [(-1, OBSIDIAN), (1, TAILCOAT)]:
        fx = 46 + j * (8 + (stride if row == 0 else shift // 2))
        d.line((x + j * 4, y + 16, fx, 78), fill=INK, width=7)
        d.line((x + j * 4, y + 16, fx, 78), fill=col, width=3)
        d.rectangle((fx - 4, 75, fx + 5, 79), fill=INK)
        d.rectangle((fx - 3, 76, fx + 4, 78), fill=BRASS if j == 1 else OBSIDIAN)

    # Tailcoat & crimson vest
    d.polygon([(x - 14, y), (x + 11, y - 1), (x + 15, y + 34), (x - 22, y + 32)], fill=INK)
    d.polygon([(x - 12, y + 2), (x + 9, y + 1), (x + 12, y + 31), (x - 19, y + 29)], fill=TAILCOAT)
    d.polygon([(x + 1, y + 2), (x + 9, y + 2), (x + 8, y + 18), (x + 1, y + 18)], fill=WINE)
    d.line((x - 12, y + 15, x + 11, y + 14), fill=BRASS, width=2)

    # Head & Porcelain Half-Mask
    d.ellipse((x - 9, y - 16, x + 11, y + 4), fill=INK)
    d.polygon([(x - 2, y - 11), (x + 10, y - 11), (x + 9, y + 1), (x + 3, y + 4), (x - 1, y + 1)], fill=IVORY)
    d.line((x + 3, y - 5, x + 10, y - 6), fill=GOLD if row == 1 else CRIMSON, width=2)

    # Tall Victorian Top Hat with brass band
    d.rectangle((x - 16, y - 14, x + 16, y - 11), fill=INK)
    d.polygon([(x - 10, y - 14), (x - 8, y - 30), (x + 9, y - 30), (x + 11, y - 14)], fill=INK)
    d.rectangle((x - 7, y - 28, x + 8, y - 16), fill=OBSIDIAN)
    d.line((x - 9, y - 15, x + 10, y - 15), fill=BRASS, width=2)
    d.line((x - 15, y - 13, x + 15, y - 13), fill=GOLD, width=1)

    # Cane-Saber arm & Telegraph/Attack
    if row == 1:
        bx, by = x - 11, y + 2
        d.line((x + 3, y + 4, bx, by), fill=INK, width=5)
        d.line((bx, by, bx - 12, by - 13), fill=GOLD, width=2)
        d.ellipse((bx - 15, by - 16, bx - 9, by - 10), fill=IVORY)
    elif row == 2:
        ax, ay = x + 21, y + 7
        d.line((x + 5, y + 4, ax, ay), fill=INK, width=6)
        d.line((x + 5, y + 4, ax, ay), fill=IVORY, width=2)
        # Saber blade + crisp slash inside 96px frame
        d.line((ax, ay, min(92, ax + 16), ay - 5), fill=GOLD, width=2)
        d.arc((x + 4, y - 14, min(93, x + 40), y + 22), start=-50, end=45, fill=CRIMSON, width=3)
        d.arc((x + 6, y - 12, min(91, x + 38), y + 20), start=-40, end=35, fill=IVORY, width=1)
    else:
        ax = x + 14
        d.line((x + 5, y + 4, ax, y + 10), fill=INK, width=5)
        d.line((ax, y + 10, ax + 8, y + 20), fill=BRASS, width=2)


def draw_foe1(d, i, row, t):
    # Floating Belle Epoque Gaslight Chandelier
    bob = round(math.sin(t) * 3)
    x = 48 + (-3 if row == 1 else (3 if row == 2 else 0))
    y = 42 + bob

    if row == 1:
        r_ring = 22 + (i % 2) * 2
        d.ellipse((x - r_ring, y - r_ring, x + r_ring, y + r_ring), outline=GOLD, width=2)
    elif row == 2:
        d.ellipse((x - 24, y - 24, x + 24, y + 24), outline=TEAL, width=3)

    # Top suspension ring & brass crown
    d.ellipse((x - 5, y - 25, x + 5, y - 15), outline=BRASS, width=2)
    d.polygon([(x - 14, y - 10), (x, y - 18), (x + 14, y - 10)], fill=INK)
    d.line((x - 13, y - 10, x + 13, y - 10), fill=BRASS, width=2)

    # Glass spirit core
    d.ellipse((x - 13, y - 10, x + 13, y + 16), fill=INK)
    d.ellipse((x - 10, y - 7, x + 10, y + 13), fill=TEAL if row != 1 else GOLD)
    d.ellipse((x - 6, y - 3, x + 6, y + 9), fill=IVORY)
    for rx in (-6, 0, 6):
        d.line((x + rx, y - 9, x + rx, y + 15), fill=INK, width=1)

    # Twin side candle-arms
    for side in (-1, 1):
        cx = x + side * 17
        d.line((x + side * 11, y + 3, cx, y + 1, cx, y - 5), fill=BRASS, width=2)
        d.ellipse((cx - 3, y - 10, cx + 3, y - 4), fill=CRIMSON if row == 2 else GOLD)

    # Hanging crystal prism drops
    for j in (-1, 0, 1):
        px = x + j * 7
        d.line((px, y + 16, px, y + 24 + (j % 2) * 3), fill=TEAL, width=2)


def draw_foe2(d, i, row, t):
    # Armored Opera Carriage / Clockwork Automaton
    bob = round(math.sin(t) * 2)
    shift = -5 if row == 1 else (7 if row == 2 else 0)
    x = 48 + shift
    y = 48 + bob

    # Brass-spoked carriage wheels
    for j in (-16, 16):
        wx = x + j
        d.ellipse((wx - 10, 60, wx + 10, 80), fill=INK)
        d.ellipse((wx - 7, 63, wx + 7, 77), fill=IRON)
        for k in range(4):
            ang = t + k * 1.57
            d.line((wx, 70, wx + int(7 * math.cos(ang)), 70 + int(7 * math.sin(ang))), fill=BRASS, width=2)

    # Lacquered Opera Coach body
    d.polygon([(x - 28, y - 22), (x + 22, y - 24), (x + 28, 61), (x - 24, 62)], fill=INK)
    d.polygon([(x - 24, y - 18), (x + 19, y - 20), (x + 24, 57), (x - 20, 58)], fill=WINE)
    for rx in range(-16, 18, 8):
        d.line((x + rx, y - 16, x + rx, 56), fill=OBSIDIAN, width=2)
    d.line((x - 24, y + 2, x + 24, y + 2), fill=BRASS, width=2)

    # Mansard Belle Epoque roof
    d.polygon([(x - 31, y - 18), (x - 16, y - 31), (x + 14, y - 31), (x + 28, y - 18)], fill=IRON)
    d.line((x - 31, y - 18, x + 28, y - 18), fill=GOLD, width=2)

    # Twin brass headlamps
    for j in (-1, 1):
        ex = x + 10 + j * 7
        d.ellipse((ex - 5, y - 10, ex + 5, y), fill=INK)
        d.ellipse((ex - 3, y - 8, ex + 3, y - 2), fill=GOLD if row == 1 else TEAL)

    if row == 2:
        for sy in (y - 6, y + 4, y + 14):
            d.line((x - 35, sy, x - 24, sy), fill=TEAL, width=2)


def build_sheet(kind, draw_fn):
    sheet = Image.new("RGBA", (768, 384), (0, 0, 0, 0))
    for row in range(4):
        for i in range(8):
            t = i * math.pi / 4
            tile = Image.new("RGBA", (96, 96), (0, 0, 0, 0))
            d = ImageDraw.Draw(tile)
            draw_fn(d, i, row, t)
            if row == 1:
                d.line((48, 2, 48, 9), fill=GOLD, width=2)
                d.ellipse((46, 11, 50, 15), fill=IVORY)
            elif row == 3:
                light = Image.new("RGBA", tile.size, "#ffba9a")
                light.putalpha(tile.getchannel("A"))
                tile = Image.blend(tile, light, 1 - i / 7)
            sheet.paste(tile, (96 * i, row * 96))
    out = ART / f"foe{kind}.png"
    sheet.save(out)
    print(f"Saved {out} ({sheet.size})")


def main():
    build_sheet(0, draw_foe0)
    build_sheet(1, draw_foe1)
    build_sheet(2, draw_foe2)


if __name__ == "__main__":
    main()
