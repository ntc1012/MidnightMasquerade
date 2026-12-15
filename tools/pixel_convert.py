"""Convert high-craft HD concept artwork into crisp, Godot-ready pixel/2D assets:
  - art/portraits_sheet.png (512x160 = 4x 128x160 Persona portraits)
  - art/keepers.png (128x80 = 2x 64x80 Keeper portraits)
  - art/onemore_cutin.png (640x120 Persona ONE MORE! cut-in strip)
  - art/boss_maskmaker.png (1024x512 = 8x4 of 128x128 animated 3-phase boss)
  - art/foundry0.png..foundry3.png (Dead Cells parallax layers from Foundry concept)
"""
import math
from pathlib import Path
from PIL import Image, ImageDraw, ImageOps, ImageFilter

ROOT = Path(__file__).resolve().parents[1]
ART = ROOT / "art"
BRAIN = Path(r"C:\Users\Admin\.gemini\antigravity\brain\a8a46fb3-1ddb-4ffd-8c9f-78ddfebf5129")

LAM_SHEET = BRAIN / "lam_midnight_masquerade_sheet_1797242682053.jpg"
PORTRAITS_3 = BRAIN / "midnight_masquerade_character_portraits_1797242949641.jpg"
FOUNDRY_BOSS = BRAIN / "mask_foundry_and_boss_concept_1797243747584.jpg"
CUTIN_HD = BRAIN / "onemore_cutin_hd_1797244289038.jpg"


def quantize_crisp(im, colors=36):
    rgb = im.convert("RGB")
    q = rgb.quantize(colors=colors, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
    res = q.convert("RGBA")
    if im.mode == "RGBA":
        res.putalpha(im.getchannel("A"))
    return res


def remove_dark_bg(im, bg_rgb, threshold=22):
    im = im.convert("RGBA")
    w, h = im.size
    px = im.load()
    visited = [[False] * h for _ in range(w)]
    stack = [(x, 0) for x in range(w)] + [(x, h - 1) for x in range(w)] + [(0, y) for y in range(h)] + [(w - 1, y) for y in range(h)]
    br, bg, bb = bg_rgb
    while stack:
        x, y = stack.pop()
        if x < 0 or x >= w or y < 0 or y >= h or visited[x][y]:
            continue
        visited[x][y] = True
        r, g, b, a = px[x, y]
        if abs(r - br) + abs(g - bg) + abs(b - bb) < threshold * 3:
            px[x, y] = (0, 0, 0, 0)
            stack.extend([(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)])
    return im


def build_onemore_cutin():
    src = Image.open(CUTIN_HD)
    w, h = src.size
    # Crop horizontal band centered on the glowing cyan eye & Kintsugi mask
    band = src.crop((0, int(h * 0.24), w, int(h * 0.78)))
    fitted = ImageOps.fit(band, (640, 120), method=Image.Resampling.LANCZOS)
    crisp = quantize_crisp(fitted, colors=40)
    # Add crisp 2px ink border top & bottom
    d = ImageDraw.Draw(crisp)
    d.line((0, 0, 640, 0), fill="#0c0b19", width=2)
    d.line((0, 118, 640, 118), fill="#0c0b19", width=2)
    crisp.save(ART / "onemore_cutin.png")


def build_maskmaker_boss():
    src = Image.open(FOUNDRY_BOSS)
    w, h = src.size
    bg_sample = src.getpixel((int(w * 0.96), int(h * 0.08)))[:3]

    # Tight crop around Maskmaker body (excluding top-left porcelain mask)
    boss_crop = src.crop((int(w * 0.705), int(h * 0.145), int(w * 0.885), int(h * 0.885)))
    m1_crop = src.crop((int(w * 0.64), int(h * 0.09), int(w * 0.735), int(h * 0.29)))
    m2_crop = src.crop((int(w * 0.89), int(h * 0.16), int(w * 0.99), int(h * 0.37)))
    m3_crop = src.crop((int(w * 0.88), int(h * 0.44), int(w * 0.99), int(h * 0.71)))

    def prep(crop, size, tol=22):
        im = ImageOps.contain(crop, size, method=Image.Resampling.LANCZOS)
        # Edge flood-fill ONLY (preserves dark coat interior!)
        im = remove_dark_bg(im, bg_sample, threshold=tol)
        return quantize_crisp(im, colors=36)

    body = prep(boss_crop, (104, 118), tol=18)
    masks = [prep(m1_crop, (28, 34), tol=22), prep(m2_crop, (30, 34), tol=22), prep(m3_crop, (30, 36), tol=22)]

    sheet = Image.new("RGBA", (1024, 512), (0, 0, 0, 0))
    for row in range(4):
        phase = min(row, 2)
        for i in range(8):
            t = i * math.pi / 4
            bob = round(math.sin(t) * 3)
            cell = Image.new("RGBA", (128, 128), (0, 0, 0, 0))
            d = ImageDraw.Draw(cell)
            if phase >= 1:
                aura = "#ffcb88" if phase == 1 else ("#ed3042" if i % 2 == 0 else "#83efed")
                d.arc((16, 10, 112, 110), start=i * 25, end=i * 25 + 210, fill=aura, width=2)
            bx = (128 - body.width) // 2 - 4
            by = (128 - body.height) // 2 + bob
            cell.alpha_composite(body, (bx, by))
            m = masks[phase]
            mx = 96 + round(math.cos(t) * 3)
            my = 20 - bob
            cell.alpha_composite(m, (mx - m.width // 2, my))
            if row == 3:
                light = Image.new("RGBA", cell.size, "#ffba9a")
                light.putalpha(cell.getchannel("A"))
                cell = Image.blend(cell, light, 0.5 * (1 - i / 7))
            sheet.paste(cell, (128 * i, 128 * row))
    sheet.save(ART / "boss_maskmaker.png")


if __name__ == "__main__":
    build_onemore_cutin()
    build_maskmaker_boss()
    print("Fixed boss_maskmaker.png (coat preserved) and upgraded onemore_cutin.png.")
