"""Generate The Mask Foundry (Blue Accent) Dead Cells-style environment assets:
  - art/tiles_foundry.png (256x32, 8 tiles of 32x32)
  - art/props_foundry.png (256x64, 8 props: hanging masks, casting molds, gears, crystal, sconce)
  - art/foundry0.png..foundry3.png (4 parallax layers: 820, 1140, 1472, 1920 x 360)
  - fx/env_foundry_fx.png (192x32, 6 frames of 32x32 blue ember & steam particles)
"""
import math
import random
from pathlib import Path
from PIL import Image, ImageDraw, ImageColor

ROOT = Path(__file__).resolve().parents[1]
ART = ROOT / "art"
FX = ROOT / "fx"
R = random.Random(3301)

INK = (12, 11, 25, 255)
NAVY_DEEP = (13, 22, 46, 255)   # #0d162e
BLUE_DARK = (22, 42, 74, 255)   # #162a4a
BLUE_MID = (36, 70, 116, 255)   # #244674
BLUE_LITE = (64, 136, 199, 255) # #4088c7
CYAN_RIM = (131, 239, 237, 255) # #83efed
BRASS = (212, 155, 75, 255)
AMBER = (255, 153, 81, 255)
IVORY = (245, 234, 212, 255)
TRANSPARENT = (0, 0, 0, 0)


def put(im, x, y, c):
    if 0 <= x < im.width and 0 <= y < im.height:
        im.putpixel((x, y), c)


def rect(im, x, y, w, h, c):
    for yy in range(y, y + h):
        for xx in range(x, x + w):
            put(im, xx, yy, c)


def build_foundry_tiles():
    im = Image.new("RGBA", (256, 32), TRANSPARENT)
    # 0..3: Industrial blue-steel floor with cyan rim-light & brass rivets
    for v in range(4):
        ox = v * 32
        rect(im, ox, 0, 32, 32, NAVY_DEEP)
        rect(im, ox, 0, 32, 1, CYAN_RIM)
        rect(im, ox, 1, 32, 1, BLUE_LITE)
        rect(im, ox, 2, 32, 5, BLUE_MID)
        rect(im, ox, 7, 32, 1, INK)
        for rx in (4 + v * 2, 16, 27 - v):
            rect(im, ox + rx % 32, 3, 2, 2, BRASS)
        for ry in (9, 17, 25):
            rect(im, ox, ry, 32, 1, BLUE_DARK)
            rect(im, ox, ry + 7, 32, 1, INK)
            for bx in range((v * 6) % 16, 32, 16):
                rect(im, ox + bx, ry, 1, 7, INK)
    # 4..5: Sub-floor boiler plates
    for v in range(2):
        ox = (4 + v) * 32
        rect(im, ox, 0, 32, 32, INK)
        for ry in (1, 17):
            rect(im, ox + 1, ry, 30, 14, NAVY_DEEP)
            rect(im, ox + 1, ry, 30, 1, BLUE_DARK)
            for rx in (4, 26):
                put(im, ox + rx, ry + 2, BLUE_MID)
                put(im, ox + rx, ry + 11, BLUE_MID)
    # 6..7: Conveyor / Steel grate platforms
    for v in range(2):
        ox = (6 + v) * 32
        rect(im, ox, 0, 32, 1, CYAN_RIM)
        rect(im, ox, 1, 32, 1, BLUE_LITE)
        rect(im, ox, 2, 32, 4, BLUE_MID)
        rect(im, ox, 6, 32, 2, INK)
        for gx in range(2, 30, 6):
            rect(im, ox + gx, 3, 3, 2, BRASS if v == 0 else NAVY_DEEP)
        # Underside gear/hook
        rect(im, ox + 13, 8, 6, 5, BLUE_DARK)
        rect(im, ox + 14, 9, 4, 3, AMBER if v == 1 else BRASS)
    im.save(ART / "tiles_foundry.png")


def build_foundry_props():
    im = Image.new("RGBA", (256, 64), TRANSPARENT)
    d = ImageDraw.Draw(im)
    # 0: Hanging porcelain masks cluster
    for mx, my in [(10, 26), (22, 38), (34, 22)]:
        d.line((mx, 0, mx, my), fill="#4088c7", width=1)
        d.ellipse((mx - 5, my, mx + 5, my + 12), fill="#f5ead4", outline="#0c0b19")
        d.point([(mx - 2, my + 5), (mx + 2, my + 5)], fill="#0c0b19")
    # 1: Molten brass casting mold
    d.rectangle((72, 34, 116, 60), fill="#162a4a", outline="#0c0b19")
    d.rectangle((78, 38, 110, 44), fill="#ff9951")
    d.line((72, 34, 116, 34), fill="#83efed", width=2)
    # 2: Clockwork gear cluster
    d.ellipse((134, 14, 178, 58), outline="#d49b4b", width=4)
    d.ellipse((146, 26, 166, 46), outline="#4088c7", width=3)
    # 3: Blue spirit healing crystal + sconce
    d.polygon([(224, 16), (234, 34), (224, 54), (214, 34)], fill="#5bdfd8", outline="#0c0b19")
    d.polygon([(224, 20), (229, 34), (224, 48), (219, 34)], fill="#f5ead4")
    im.save(ART / "props_foundry.png")


def glow(im, x, y, r, hex_col):
    layer = Image.new("RGBA", (2 * r + 1, 2 * r + 1), (0, 0, 0, 0))
    b = ImageDraw.Draw(layer)
    rgb = ImageColor.getrgb(hex_col)
    for j in range(r, 0, -1):
        b.ellipse((r - j, r - j, r + j, r + j), rgb + (round(140 * (1 - j / r) ** 2),))
    im.alpha_composite(layer, (x - r, y - r))


def build_foundry_parallax():
    # Layer 0: Sky / Vaulted Blue Abyss (820x360)
    im0 = Image.new("RGBA", (820, 360), (0, 0, 0, 255))
    d0 = ImageDraw.Draw(im0)
    for y in range(360):
        q = min(y / 280, 1.0)
        c = (round(10 + 18 * q), round(16 + 44 * q), round(38 + 68 * q), 255)
        d0.line((0, y, 820, y), fill=c)
    for x in range(40, 820, 160):
        d0.arc((x - 70, 20, x + 70, 220), start=180, end=360, fill="#244674", width=3)
    im0.save(ART / "foundry0.png")

    # Layer 1: Giant Clockwork Gears & Hanging Masks (1140x360)
    im1 = Image.new("RGBA", (1140, 360), TRANSPARENT)
    d1 = ImageDraw.Draw(im1)
    for gx, gy, gr in [(160, 140, 72), (480, 110, 90), (860, 150, 68)]:
        d1.ellipse((gx - gr, gy - gr, gx + gr, gy + gr), outline="#182f54", width=8)
        for k in range(8):
            a = k * math.pi / 4
            d1.line((gx, gy, gx + int(gr * math.cos(a)), gy + int(gr * math.sin(a))), fill="#182f54", width=4)
    for mx in range(30, 1140, 48):
        my = R.randint(40, 180)
        d1.line((mx, 0, mx, my), fill="#244674", width=1)
        d1.ellipse((mx - 4, my, mx + 4, my + 10), fill="#8ba8c7")
    im1.save(ART / "foundry1.png")

    # Layer 2: Casting Furnaces & Conveyor Bridges (1472x360)
    im2 = Image.new("RGBA", (1472, 360), TRANSPARENT)
    d2 = ImageDraw.Draw(im2)
    d2.rectangle((0, 220, 1472, 232), fill="#12213d")
    for fx in range(80, 1472, 220):
        d2.rectangle((fx - 26, 130, fx + 26, 288), fill="#101c36")
        d2.rectangle((fx - 12, 185, fx + 12, 215), fill="#ff9951")
        glow(im2, fx, 200, 42, "#ff6c31")
    im2.save(ART / "foundry2.png")

    # Layer 3: Foreground Iron Pillars & Hanging Mask Chains (1920x360)
    im3 = Image.new("RGBA", (1920, 360), TRANSPARENT)
    d3 = ImageDraw.Draw(im3)
    for px in range(0, 1920, 240):
        d3.rectangle((px, 0, px + 14, 300), fill="#0c1326")
        d3.line((px + 14, 0, px + 14, 300), fill="#4088c7", width=1)
        for m in range(3):
            mx = px + 60 + m * 55
            my = 35 + (m % 2) * 28
            d3.line((mx, 0, mx, my), fill="#162a4a", width=2)
            d3.ellipse((mx - 6, my, mx + 6, my + 14), fill="#d9e4f0", outline="#0c0b19")
            glow(im3, mx, my + 7, 14, "#5bdfd8")
    im3.save(ART / "foundry3.png")


def build_env_fx():
    im = Image.new("RGBA", (192, 32), TRANSPARENT)
    d = ImageDraw.Draw(im)
    for f in range(6):
        ox = f * 32
        r = 4 + (f % 3) * 2
        d.ellipse((ox + 16 - r, 16 - r, ox + 16 + r, 16 + r), fill=(131, 239, 237, 180 - f * 22))
        d.ellipse((ox + 14, 14, ox + 18, 18), fill=(255, 234, 180, 220 - f * 30))
    im.save(FX / "env_foundry_fx.png")


if __name__ == "__main__":
    build_foundry_tiles()
    build_foundry_props()
    build_foundry_parallax()
    build_env_fx()
    print("Generated all Mask Foundry environment & FX assets.")
