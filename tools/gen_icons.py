"""Generate 24x24 pixel-art icon sheet (art/icons_gdd.png) aligned with GDD.

Grid: 8 columns x 3 rows of 24x24 px (192x72 total):
  Row 0 (6 Masks): Fox(Fire), Oni(Ice), Raijin(Lightning), Zephyr(Wind), Nyx(Dark), Blank(None)
  Row 1 (8 Weapons): Short Sword, Greatsword, Twin Daggers, Rapier, Halberd, Whip-Chain, Scythe, Scepter
  Row 2 (Rarity + Traits + ONE MORE!): Common, Rare, Legendary, Bleed, Lifesteal, Burn, ONE MORE!
"""
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "art" / "icons_gdd.png"

INK = "#0c0b19"
BG = "#161229"
IVORY = "#f5ead4"
BRASS = "#d49b4b"
GOLD = "#ffcb88"
AMBER = "#ff9951"
RED = "#ed3042"
WINE = "#92243d"
ICE = "#83efed"
BLUE = "#4088c7"
GREEN = "#6ee7b7"
PURPLE = "#a855f7"
SILVER = "#a6b0c8"


def new_cell(border_col=BRASS):
    im = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    # Persona-inspired angled dark badge
    d.polygon([(2, 1), (22, 1), (21, 22), (1, 22)], fill=BG, outline=INK)
    d.polygon([(3, 2), (21, 2), (20, 21), (2, 21)], outline=border_col)
    return im, d


def draw_masks():
    cells = []
    # 0: Fox (Fire)
    im, d = new_cell(AMBER)
    d.polygon([(5, 10), (7, 4), (10, 8), (14, 8), (17, 4), (19, 10), (16, 17), (12, 20), (8, 17)], fill=IVORY, outline=INK)
    d.line((8, 12, 10, 13), fill=RED, width=2)
    d.line((16, 12, 14, 13), fill=RED, width=2)
    d.line((12, 8, 12, 12), fill=AMBER, width=1)
    cells.append(im)

    # 1: Oni (Ice)
    im, d = new_cell(ICE)
    d.polygon([(7, 6), (8, 3), (10, 6)], fill=ICE)
    d.polygon([(17, 6), (16, 3), (14, 6)], fill=ICE)
    d.polygon([(6, 8), (18, 8), (17, 17), (12, 20), (7, 17)], fill=BLUE, outline=INK)
    d.line((8, 11, 10, 12), fill=IVORY, width=2)
    d.line((16, 11, 14, 12), fill=IVORY, width=2)
    d.line((9, 16, 15, 16), fill=ICE, width=1)
    cells.append(im)

    # 2: Raijin (Lightning)
    im, d = new_cell("#ffe066")
    d.arc((4, 3, 20, 19), start=180, end=360, fill="#ffe066", width=2)
    d.ellipse((7, 7, 17, 18), fill=IVORY, outline=INK)
    d.polygon([(12, 7), (10, 12), (13, 12), (11, 17)], fill="#ffe066")
    cells.append(im)

    # 3: Zephyr (Wind)
    im, d = new_cell(GREEN)
    d.polygon([(5, 9), (12, 6), (19, 9), (16, 17), (12, 19), (8, 17)], fill=IVORY, outline=INK)
    d.line((4, 9, 8, 6), fill=GREEN, width=2)
    d.line((20, 9, 16, 6), fill=GREEN, width=2)
    d.line((8, 12, 10, 12), fill=BLUE, width=2)
    d.line((14, 12, 16, 12), fill=BLUE, width=2)
    cells.append(im)

    # 4: Nyx (Dark)
    im, d = new_cell(PURPLE)
    d.ellipse((6, 6, 18, 19), fill="#2a1640", outline=INK)
    d.arc((8, 7, 16, 15), start=30, end=210, fill=PURPLE, width=2)
    d.point([(9, 12), (15, 12)], fill=RED)
    cells.append(im)

    # 5: Blank (Porcelain Kintsugi)
    im, d = new_cell(IVORY)
    d.polygon([(7, 6), (17, 6), (17, 15), (12, 19), (7, 15)], fill=IVORY, outline=INK)
    d.line((13, 6, 11, 11, 14, 15), fill=BRASS, width=1)
    d.point([(9, 11), (15, 11)], fill=INK)
    cells.append(im)
    return cells


def draw_weapons():
    cells = []
    # 0: Short Sword
    im, d = new_cell(SILVER)
    d.line((6, 18, 17, 7), fill=IVORY, width=2)
    d.line((8, 14, 10, 16), fill=BRASS, width=2)
    cells.append(im)

    # 1: Greatsword
    im, d = new_cell(AMBER)
    d.polygon([(6, 18), (16, 5), (19, 5), (9, 18)], fill=SILVER, outline=INK)
    d.line((6, 14, 11, 19), fill=BRASS, width=3)
    cells.append(im)

    # 2: Twin Daggers
    im, d = new_cell(SILVER)
    d.line((5, 17, 13, 7), fill=IVORY, width=2)
    d.line((11, 18, 19, 8), fill=IVORY, width=2)
    d.line((6, 15, 8, 17), fill=RED, width=1)
    d.line((12, 16, 14, 18), fill=RED, width=1)
    cells.append(im)

    # 3: Rapier / Estoc
    im, d = new_cell(GOLD)
    d.line((6, 18, 19, 5), fill=IVORY, width=1)
    d.ellipse((5, 14, 10, 19), outline=BRASS, width=2)
    cells.append(im)

    # 4: Halberd / Pike
    im, d = new_cell(ICE)
    d.line((5, 19, 18, 6), fill=BRASS, width=2)
    d.polygon([(14, 6), (19, 5), (18, 11)], fill=ICE)
    d.line((13, 11, 15, 14), fill=RED, width=2)
    cells.append(im)

    # 5: Whip-Chain
    im, d = new_cell(BRASS)
    d.arc((5, 6, 18, 18), start=0, end=270, fill=GOLD, width=2)
    d.line((6, 17, 9, 14), fill=WINE, width=2)
    cells.append(im)

    # 6: Crescent Scythe
    im, d = new_cell(PURPLE)
    d.line((7, 19, 16, 6), fill=BRASS, width=2)
    d.arc((8, 4, 20, 14), start=190, end=350, fill=IVORY, width=3)
    cells.append(im)

    # 7: Scepter / Cane-Pistol
    im, d = new_cell(GOLD)
    d.line((6, 18, 16, 8), fill=BRASS, width=2)
    d.ellipse((14, 5, 19, 10), fill=RED, outline=GOLD)
    cells.append(im)
    return cells


def draw_meta():
    cells = []
    # Rarity: Common, Rare, Legendary
    for col in (SILVER, ICE, AMBER):
        im, d = new_cell(col)
        d.polygon([(12, 5), (18, 12), (12, 19), (6, 12)], fill=col, outline=INK)
        d.polygon([(12, 7), (15, 12), (12, 17), (9, 12)], fill=IVORY)
        cells.append(im)

    # Bleed
    im, d = new_cell(RED)
    d.polygon([(12, 5), (17, 14), (12, 19), (7, 14)], fill=RED, outline=INK)
    cells.append(im)

    # Lifesteal
    im, d = new_cell(PURPLE)
    d.polygon([(7, 8), (12, 12), (17, 8), (17, 14), (12, 19), (7, 14)], fill=WINE, outline=INK)
    d.point([(10, 11), (14, 11)], fill=IVORY)
    cells.append(im)

    # Burn
    im, d = new_cell(AMBER)
    d.polygon([(12, 4), (17, 13), (14, 19), (10, 19), (7, 13)], fill=AMBER, outline=INK)
    d.polygon([(12, 9), (14, 15), (10, 15)], fill=GOLD)
    cells.append(im)

    # ONE MORE! Emblem
    im, d = new_cell(GOLD)
    d.polygon([(12, 4), (14, 10), (20, 12), (14, 14), (12, 20), (10, 14), (4, 12), (10, 10)], fill=GOLD, outline=INK)
    cells.append(im)
    return cells


def main():
    sheet = Image.new("RGBA", (192, 72), (0, 0, 0, 0))
    rows = [draw_masks(), draw_weapons(), draw_meta()]
    for r_idx, items in enumerate(rows):
        for c_idx, cell in enumerate(items):
            sheet.paste(cell, (c_idx * 24, r_idx * 24))
    sheet.save(OUT)
    print(f"Saved GDD icon sheet to {OUT} ({sheet.size})")


if __name__ == "__main__":
    main()
