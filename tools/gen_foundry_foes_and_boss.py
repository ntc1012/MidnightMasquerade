"""Generate The Mask Foundry 3 enemies (768x384, 8x4 of 96x96) and Boss The Maskmaker (1024x512, 8x4 of 128x128):
  - art/foundry_foe0.png : Apprentice (leather apron, cracked mask, casting tongs)
  - art/foundry_foe1.png : Running Mask (animated porcelain mask on brass clockwork legs)
  - art/foundry_foe2.png : Piston Hammer (heavy steam automaton with hydraulic hammer)
  - art/boss_maskmaker.png : The Maskmaker (Row 0: Phase 1 Porcelain, Row 1: Phase 2 Clockwork Brass, Row 2: Phase 3 Finale, Row 3: Slam/Hurt)
"""
import math
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
ART = ROOT / "art"

INK = "#0c0b19"
BLUE_DARK = "#162a4a"
BLUE_MID = "#244674"
BLUE_LITE = "#4088c7"
CYAN = "#83efed"
BRASS = "#d49b4b"
GOLD = "#ffcb88"
AMBER = "#ff9951"
IVORY = "#f5ead4"
RED = "#ed3042"
WINE = "#92243d"


def draw_apprentice(d, i, row, t):
    bob = round(math.sin(t) * 2)
    shift = -5 if row == 1 else (7 if row == 2 else 0)
    x, y = 46 + shift, 38 + bob
    for side in (-1, 1):
        fx = 46 + side * (8 + round(math.cos(t) * 5))
        d.line((x + side * 4, y + 16, fx, 78), fill=INK, width=6)
        d.line((x + side * 4, y + 16, fx, 78), fill=BLUE_DARK, width=3)
    # Leather apron & blue tunic
    d.polygon([(x - 13, y), (x + 11, y), (x + 14, y + 34), (x - 16, y + 34)], fill=INK)
    d.polygon([(x - 11, y + 2), (x + 9, y + 2), (x + 12, y + 32), (x - 14, y + 32)], fill="#4a2b24")
    d.line((x - 10, y + 14, x + 10, y + 14), fill=BRASS, width=2)
    # Hood & half-finished mask
    d.ellipse((x - 9, y - 16, x + 10, y + 3), fill=BLUE_MID, outline=INK)
    d.polygon([(x, y - 11), (x + 9, y - 11), (x + 8, y + 1), (x + 1, y + 2)], fill=IVORY)
    d.point([(x + 5, y - 6)], fill=CYAN if row != 1 else GOLD)
    # Casting tongs / hammer
    if row == 1:
        d.line((x - 8, y + 2, x - 18, y - 12), fill=AMBER, width=3)
    elif row == 2:
        d.line((x + 6, y + 4, min(90, x + 28), y + 6), fill=AMBER, width=4)
        d.arc((x + 8, y - 12, min(92, x + 38), y + 20), start=-45, end=45, fill=CYAN, width=2)
    else:
        d.line((x + 6, y + 6, x + 18, y + 14), fill=BRASS, width=3)


def draw_running_mask(d, i, row, t):
    # Scuttling porcelain mask on brass spider-clockwork legs
    bob = round(math.sin(t * 2) * 3)
    shift = -6 if row == 1 else (10 if row == 2 else 0)
    x, y = 48 + shift, 50 + bob
    for side in (-1, 1):
        leg_a = math.sin(t + side) * 8
        d.line((x + side * 8, y + 6, x + side * 16 + leg_a, 78), fill=INK, width=5)
        d.line((x + side * 8, y + 6, x + side * 16 + leg_a, 78), fill=BRASS, width=2)
    # Oversized living porcelain mask
    d.ellipse((x - 15, y - 18, x + 15, y + 14), fill=INK)
    d.ellipse((x - 13, y - 16, x + 13, y + 12), fill=IVORY)
    d.line((x + 2, y - 15, x - 2, y + 8), fill=BLUE_LITE, width=2)
    eye = GOLD if row == 1 else (RED if row == 2 else CYAN)
    d.ellipse((x - 8, y - 6, x - 3, y - 1), fill=eye)
    d.ellipse((x + 3, y - 6, x + 8, y - 1), fill=eye)


def draw_piston_hammer(d, i, row, t):
    # Heavy steam automaton with hydraulic piston hammer
    bob = round(math.sin(t) * 2)
    shift = -4 if row == 1 else (8 if row == 2 else 0)
    x, y = 46 + shift, 42 + bob
    for side in (-1, 1):
        d.rectangle((x + side * 10 - 5, 62, x + side * 10 + 5, 80), fill=BLUE_DARK, outline=INK)
    # Heavy boiler torso
    d.rectangle((x - 18, y - 14, x + 18, y + 22), fill=BLUE_MID, outline=INK)
    d.ellipse((x - 8, y - 4, x + 8, y + 12), fill=AMBER if row == 1 else CYAN, outline=INK)
    # Brass head slit
    d.rectangle((x - 10, y - 24, x + 10, y - 12), fill=BRASS, outline=INK)
    d.line((x - 6, y - 18, x + 6, y - 18), fill=RED if row == 2 else CYAN, width=2)
    # Giant Piston Hammer
    if row == 1:
        d.line((x + 12, y, x - 6, y - 26), fill=BRASS, width=5)
        d.rectangle((x - 16, y - 34, x + 4, y - 20), fill=GOLD, outline=INK)
    elif row == 2:
        hx = min(84, x + 28)
        d.line((x + 12, y, hx, y + 16), fill=BRASS, width=5)
        d.rectangle((hx - 8, y + 8, min(93, hx + 10), y + 28), fill=BLUE_LITE, outline=INK)
    else:
        d.line((x + 12, y, x + 22, y + 18), fill=BRASS, width=4)
        d.rectangle((x + 16, y + 12, x + 30, y + 26), fill=BLUE_DARK, outline=INK)


def build_enemy_sheet(filename, fn):
    sheet = Image.new("RGBA", (768, 384), (0, 0, 0, 0))
    for row in range(4):
        for i in range(8):
            t = i * math.pi / 4
            tile = Image.new("RGBA", (96, 96), (0, 0, 0, 0))
            d = ImageDraw.Draw(tile)
            fn(d, i, row, t)
            if row == 1:
                d.line((48, 2, 48, 9), fill=GOLD, width=2)
                d.ellipse((46, 11, 50, 15), fill=IVORY)
            elif row == 3:
                light = Image.new("RGBA", tile.size, "#a8e8ff")
                light.putalpha(tile.getchannel("A"))
                tile = Image.blend(tile, light, 1 - i / 7)
            sheet.paste(tile, (96 * i, 96 * row))
    sheet.save(ART / filename)


def build_maskmaker_boss():
    # 1024x512 (8x4 of 128x128): Row 0=Phase1(Porcelain), 1=Phase2(Brass), 2=Phase3(Cracked Finale), 3=Slam/Hurt
    sheet = Image.new("RGBA", (1024, 512), (0, 0, 0, 0))
    for row in range(4):
        phase = min(row, 2)
        for i in range(8):
            t = i * math.pi / 4
            bob = round(math.sin(t) * 3)
            tile = Image.new("RGBA", (128, 128), (0, 0, 0, 0))
            d = ImageDraw.Draw(tile)
            cx, cy = 64, 62 + bob

            # Aura halo for Phase 2 & 3
            if phase >= 1:
                halo = GOLD if phase == 1 else (RED if i % 2 == 0 else CYAN)
                d.arc((cx - 46, cy - 46, cx + 46, cy + 46), start=i * 20, end=i * 20 + 220, fill=halo, width=3)

            # Towering greatcoat
            d.polygon([(cx - 24, cy - 16), (cx + 24, cy - 16), (cx + 34, 118), (cx - 34, 118)], fill=INK)
            coat_col = BLUE_DARK if phase == 0 else ("#2a1e16" if phase == 1 else "#221026")
            d.polygon([(cx - 20, cy - 12), (cx + 20, cy - 12), (cx + 29, 114), (cx - 29, 114)], fill=coat_col)
            # Epaulettes & brass buttons
            d.rectangle((cx - 26, cy - 18, cx - 12, cy - 10), fill=BRASS, outline=INK)
            d.rectangle((cx + 12, cy - 18, cx + 26, cy - 10), fill=BRASS, outline=INK)

            # Caliper Staff
            sx = cx - 34
            d.line((sx, 22 + bob, sx, 118), fill=BRASS, width=4)
            d.arc((sx - 10, 12 + bob, sx + 10, 32 + bob), start=120, end=420, fill=GOLD, width=3)

            # Phase-specific Mask Head
            mask_fill = IVORY if phase == 0 else (BRASS if phase == 1 else IVORY)
            d.ellipse((cx - 14, cy - 42, cx + 14, cy - 12), fill=mask_fill, outline=INK)
            if phase == 1:
                d.ellipse((cx - 10, cy - 34, cx - 2, cy - 26), fill=AMBER, outline=INK)
                d.ellipse((cx + 2, cy - 34, cx + 10, cy - 26), fill=AMBER, outline=INK)
            elif phase == 2:
                d.line((cx, cy - 42, cx - 4, cy - 26, cx + 5, cy - 14), fill=RED, width=2)
                d.ellipse((cx - 8, cy - 32, cx - 3, cy - 27), fill=RED)
                d.ellipse((cx + 3, cy - 32, cx + 8, cy - 27), fill=CYAN)
            else:
                d.ellipse((cx - 8, cy - 32, cx - 3, cy - 27), fill=BLUE_LITE)
                d.ellipse((cx + 3, cy - 32, cx + 8, cy - 27), fill=BLUE_LITE)

            # Floating satellite phase masks
            for side in (-1, 1):
                mx = cx + side * 40
                my = cy - 12 - bob + side * 4
                d.ellipse((mx - 8, my - 10, mx + 8, my + 10), fill=IVORY if phase != 1 else GOLD, outline=INK)

            if row == 3:
                light = Image.new("RGBA", tile.size, "#ffba9a")
                light.putalpha(tile.getchannel("A"))
                tile = Image.blend(tile, light, 0.55 * (1 - i / 7))
            sheet.paste(tile, (128 * i, 128 * row))
    sheet.save(ART / "boss_maskmaker.png")


if __name__ == "__main__":
    build_enemy_sheet("foundry_foe0.png", draw_apprentice)
    build_enemy_sheet("foundry_foe1.png", draw_running_mask)
    build_enemy_sheet("foundry_foe2.png", draw_piston_hammer)
    build_maskmaker_boss()
    print("Generated Foundry enemies & The Maskmaker 3-phase boss sheet.")
