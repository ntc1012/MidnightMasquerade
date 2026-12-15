"""Generate Persona-inspired UI/HUD kit, ONE MORE! cut-in strip, and Asset Manifest helper:
  - art/ui_persona_hud.png (256x128): angled HP bar, Identity gauge, Mask slots, ONE MORE! badge
  - art/onemore_cutin.png (640x120): dramatic Persona-style eye/mask cut-in strip
  - art/portraits_sheet.png (512x160): 4x 128x160 crisp pixel bust-ups (Duelist, Maskmaker, Stagehand, Seamstress)
"""
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
ART = ROOT / "art"

INK = "#0c0b19"
BG = "#141026"
IVORY = "#f5ead4"
BRASS = "#d49b4b"
GOLD = "#ffcb88"
RED = "#ed3042"
WINE = "#92243d"
CYAN = "#83efed"
BLUE = "#4088c7"


def build_ui_hud():
    im = Image.new("RGBA", (256, 128), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    # Angled HP Bar Frame (0,0 -> 180,28)
    d.polygon([(8, 4), (176, 4), (168, 24), (2, 24)], fill=INK, outline=IVORY)
    d.polygon([(11, 7), (170, 7), (164, 21), (6, 21)], fill=WINE)
    # Angled Identity Gauge (0,32 -> 160,52)
    d.polygon([(8, 34), (158, 34), (150, 50), (2, 50)], fill=INK, outline=CYAN)
    d.polygon([(11, 37), (152, 37), (146, 47), (6, 47)], fill=BLUE)
    # Primary & Secondary Mask Diamond Frames (184,4 -> 250,60)
    d.polygon([(216, 4), (244, 30), (216, 56), (188, 30)], fill=INK, outline=GOLD)
    d.polygon([(216, 10), (238, 30), (216, 50), (194, 30)], outline=BRASS)
    # ONE MORE! Starburst Banner (0,64 -> 256,128)
    d.polygon([(12, 74), (248, 66), (238, 118), (4, 124)], fill=RED, outline=INK)
    d.polygon([(18, 78), (242, 70), (234, 114), (10, 119)], fill=INK, outline=GOLD)
    d.polygon([(36, 95), (44, 82), (52, 95), (44, 108)], fill=GOLD)
    im.save(ART / "ui_persona_hud.png")


def build_onemore_cutin():
    im = Image.new("RGBA", (640, 120), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    # Diagonal Persona cut-in ribbon
    d.polygon([(0, 18), (640, 0), (640, 102), (0, 120)], fill=INK)
    d.polygon([(0, 24), (640, 6), (640, 96), (0, 114)], fill=WINE)
    # Graphic crimson/gold slashes
    for sx in range(40, 600, 90):
        d.polygon([(sx, 110), (sx + 48, 10), (sx + 74, 10), (sx + 26, 110)], fill=RED)
        d.line((sx + 50, 10, sx + 28, 110), fill=GOLD, width=2)
    # Center dramatic half-mask eyes
    cx, cy = 320, 60
    d.polygon([(cx - 70, cy - 36), (cx + 70, cy - 36), (cx + 54, cy + 36), (cx - 54, cy + 36)], fill=IVORY, outline=INK)
    d.line((cx, cy - 36, cx - 8, cy + 34), fill=BRASS, width=3)
    d.polygon([(cx - 44, cy - 6), (cx - 14, cy - 12), (cx - 18, cy + 4)], fill=INK)
    d.ellipse((cx - 32, cy - 8, cx - 22, cy + 2), fill=CYAN)
    d.polygon([(cx + 14, cy - 12), (cx + 44, cy - 6), (cx + 18, cy + 4)], fill=INK)
    d.ellipse((cx + 22, cy - 8, cx + 32, cy + 2), fill=RED)
    im.save(ART / "onemore_cutin.png")


def build_portraits_sheet():
    im = Image.new("RGBA", (512, 160), (0, 0, 0, 0))
    # 4 bust-up pixel portraits (128x160): Duelist, Maskmaker, Stagehand, Seamstress
    configs = [
        ("#1b162e", "#92243d", IVORY, CYAN),    # Phantom Duelist
        ("#162a4a", "#d49b4b", IVORY, AMBER := "#ff9951"),  # The Maskmaker
        ("#241a38", "#4088c7", "#e8c4a4", CYAN),  # The Stagehand
        ("#381526", "#ed3042", "#f0ccb0", GOLD),  # The Seamstress
    ]
    for idx, (coat, trim, face, eye) in enumerate(configs):
        cell = Image.new("RGBA", (128, 160), (0, 0, 0, 0))
        d = ImageDraw.Draw(cell)
        # Persona diagonal slash backdrop
        d.polygon([(8, 152), (48, 8), (120, 8), (88, 152)], fill=trim)
        d.polygon([(18, 148), (54, 14), (112, 14), (82, 148)], fill=INK)
        # Shoulders & coat
        d.polygon([(22, 158), (38, 100), (90, 100), (106, 158)], fill=coat, outline=INK)
        d.line((38, 100, 64, 130, 90, 100), fill=trim, width=3)
        # Head / Mask
        d.ellipse((44, 38, 84, 88), fill=face, outline=INK)
        d.ellipse((52, 56, 60, 64), fill=eye)
        d.ellipse((68, 56, 76, 64), fill=eye)
        if idx == 0:
            d.line((64, 38, 60, 86), fill=BRASS, width=2)
        im.paste(cell, (idx * 128, 0))
    im.save(ART / "portraits_sheet.png")


if __name__ == "__main__":
    build_ui_hud()
    build_onemore_cutin()
    build_portraits_sheet()
    print("Generated Persona UI HUD, ONE MORE! cut-in, and 4-character portrait sheet.")
