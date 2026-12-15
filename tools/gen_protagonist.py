"""Generate high-craft anatomical Belle Epoque Phantom Duelist 15x10 sprite atlases (lam0..2.png, 1440x1120).

Uses full 2-segment limb kinematics (hip->knee->ankle->boot, shoulder->elbow->wrist),
layered tailored tailcoat lapels, flowing multi-point coattails & scarf, tousled hair strands,
Kintsugi porcelain half-mask, and dynamic 3-hit saber slash arcs.
"""
import math
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
ART = ROOT / "art"

INK = "#0c0b19"
IVORY = "#f5ead4"
GOLD = "#ffcb88"
BRASS = "#d49b4b"
TEAL = "#5bdfd8"

STYLES = [
    {"coat": "#1f1933", "shade": "#120e21", "lining": "#92243d", "trim": "#d49b4b", "scarf": "#ed3042", "pants": "#161326"},
    {"coat": "#182b4a", "shade": "#0e192e", "lining": "#4088c7", "trim": "#83efed", "scarf": "#5bdfd8", "pants": "#121f36"},
    {"coat": "#3d1c30", "shade": "#240f1d", "lining": "#ed3042", "trim": "#ffcb88", "scarf": "#f5ead4", "pants": "#291422"},
]


def thick_seg(d, p0, p1, w, fill, outline=INK):
    d.line((p0[0], p0[1], p1[0], p1[1]), fill=outline, width=w + 4)
    d.line((p0[0], p0[1], p1[0], p1[1]), fill=fill, width=w)


def draw_boot(d, ankle, angle, near, pal):
    ax, ay = ankle
    ca, sa = math.cos(angle), math.sin(angle)
    def rot(dx, dy):
        return (ax + dx * ca - dy * sa, ay + dx * sa + dy * ca)
    col = pal["coat"] if near else pal["shade"]
    sole = pal["trim"] if near else pal["pants"]
    pts = [rot(-4, -3), rot(4, -3), rot(9, 2), rot(10, 5), rot(-5, 5)]
    d.polygon(pts, fill=INK)
    d.polygon([rot(-3, -2), rot(3, -2), rot(7, 2), rot(7, 4), rot(-4, 4)], fill=col)
    d.line((rot(-4, 4), rot(8, 4)), fill=sole, width=2)


def draw_duelist_frame(d, row, i, pal):
    t = i / 15.0
    ang = t * math.tau
    cx, ground = 48, 90

    run_w = 1.0 if row == 1 else 0.0
    air_w = 1.0 if row in (2, 3) else 0.0
    rush_w = math.sin(t * math.pi) if row == 4 else 0.0
    land_w = math.sin(t * math.pi) if row == 7 else 0.0
    recoil_w = math.sin(t * math.pi) if row == 6 else 0.0
    strike = [-0.2, -0.44, -0.52, 0.45, 1.0, 1.0, 0.95, 0.9, 0.82, 0.72, 0.58, 0.38, 0.22, 0.1, 0.0][i] if row in (5, 8, 9) else 0.0

    # Kinematic body posture
    bob = math.sin(ang * 2) * (1.5 if row == 0 else 2.5 * run_w)
    tilt = 0.18 * run_w + 0.42 * rush_w + 0.28 * max(strike, 0) - 0.30 * recoil_w
    hip = (cx + tilt * 6, ground - 26 + bob + land_w * 5 + rush_w * 3)
    sh = (hip[0] + tilt * 18, hip[1] - 20 + land_w * 2)

    # Dash speed lines
    if rush_w > 0.15:
        for sy in (sh[1] - 4, hip[1] - 4, ground - 10):
            d.line((4, sy, 28, sy), fill=TEAL if i % 2 == 0 else pal["scarf"], width=2)

    # Far & Near Leg Kinematics (hip -> knee -> ankle -> boot)
    for near, phase_off in [(False, math.pi), (True, 0.0)]:
        leg_col = pal["pants"] if near else pal["shade"]
        if row == 0:
            sx = 5 if near else -5
            knee = (hip[0] + sx, hip[1] + 12)
            ankle = (hip[0] + sx + (2 if near else -1), ground - 4)
            b_ang = 0.0
        elif row == 1:
            p = ang + phase_off
            knee = (hip[0] + math.sin(p) * 10 + 3, hip[1] + 11 - math.cos(p) * 3)
            ankle = (hip[0] + math.sin(p - 0.45) * 14, ground - 4 - max(0, -math.cos(p)) * 7)
            b_ang = math.cos(p) * 0.25
        elif row in (2, 3):
            bend = 1.0 if near else -0.6
            knee = (hip[0] + 6 * bend, hip[1] + 9)
            ankle = (hip[0] + 2 * bend, hip[1] + 20)
            b_ang = 0.25 if row == 2 else -0.2
        elif row == 4:
            knee = (hip[0] + (10 if near else -10), hip[1] + 9)
            ankle = (hip[0] + (6 if near else -16), ground - 5)
            b_ang = 0.35
        else:
            sx = (7 if near else -8) + strike * 4
            knee = (hip[0] + sx * 0.6, hip[1] + 12)
            ankle = (hip[0] + sx, ground - 4)
            b_ang = 0.0

        thick_seg(d, hip, knee, 5, leg_col)
        thick_seg(d, knee, ankle, 4, leg_col)
        draw_boot(d, ankle, b_ang, near, pal)

    # Flowing tattered Belle Epoque coat-tails
    wave = math.sin(ang + 1.1) * 4
    drag = -14 * run_w - 22 * rush_w - 6
    d.polygon([
        (hip[0] - 6, hip[1] - 4), (hip[0] + 4, hip[1] - 3),
        (hip[0] + drag + 4, ground - 6 + wave),
        (hip[0] + drag - 4, ground - 12 + wave),
        (hip[0] + drag - 8, ground - 5 + wave),
    ], fill=INK)
    d.polygon([
        (hip[0] - 4, hip[1] - 2), (hip[0] + 2, hip[1] - 2),
        (hip[0] + drag + 2, ground - 8 + wave),
        (hip[0] + drag - 5, ground - 7 + wave),
    ], fill=pal["lining"])

    # Tailored Tailcoat Torso + Crimson Waistcoat + Brass Buttons
    d.polygon([
        (sh[0] - 9, sh[1] - 2), (sh[0] + 9, sh[1] - 2),
        (hip[0] + 7, hip[1] + 4), (hip[0] - 8, hip[1] + 4),
    ], fill=INK)
    d.polygon([
        (sh[0] - 7, sh[1]), (sh[0] + 7, sh[1]),
        (hip[0] + 5, hip[1] + 2), (hip[0] - 6, hip[1] + 2),
    ], fill=pal["coat"])
    # Crimson vest & gold lapels
    d.polygon([(sh[0] - 1, sh[1] + 2), (sh[0] + 6, sh[1] + 2), (hip[0] + 4, hip[1] + 1), (hip[0], hip[1] + 1)], fill=pal["lining"])
    d.line((sh[0] - 4, sh[1] + 1, hip[0], hip[1] + 1), fill=pal["trim"], width=2)
    # Popped collar
    d.polygon([(sh[0] - 8, sh[1] + 2), (sh[0] - 11, sh[1] - 6), (sh[0] + 6, sh[1] - 5), (sh[0] + 5, sh[1] + 2)], fill=INK)
    d.line((sh[0] - 10, sh[1] - 5, sh[0] + 5, sh[1] - 4), fill=pal["lining"], width=2)

    # Flowing Scarf
    d.line((sh[0] - 3, sh[1], sh[0] - 16 + drag * 0.4, sh[1] + 5 + wave), fill=pal["scarf"], width=3)

    # Head, Tousled Hair Strands & Kintsugi Half-Mask
    hx, hy = sh[0] + 2, sh[1] - 12
    d.ellipse((hx - 8, hy - 8, hx + 8, hy + 8), fill=INK)
    # Multi-strand windswept hair
    for spx, spy in [(-12, -8), (-14, -2), (-8, -12), (2, -13)]:
        d.polygon([(hx - 3, hy - 5), (hx + spx, hy + spy), (hx + 3, hy - 6)], fill=INK)
    # Ivory Kintsugi half-mask
    d.polygon([(hx - 1, hy - 6), (hx + 8, hy - 6), (hx + 7, hy + 5), (hx + 1, hy + 7), (hx - 2, hy + 2)], fill=IVORY)
    d.line((hx + 2, hy - 5, hx + 1, hy, hx + 4, hy + 4), fill=BRASS, width=1)
    d.line((hx + 3, hy - 2, hx + 7, hy - 2), fill=TEAL, width=2)
    d.point([(hx + 4, hy + 1), (hx + 4, hy + 2)], fill=pal["scarf"])

    # Near Arm + Gilded Saber / Spirit Lantern
    if row in (5, 8, 9):
        elb = (sh[0] + 6 + strike * 6, sh[1] + 7 - strike * 3)
        hand = (elb[0] + 9 + strike * 6, elb[1] - strike * 5)
        thick_seg(d, (sh[0] + 3, sh[1] + 2), elb, 4, pal["coat"])
        thick_seg(d, elb, hand, 3, pal["coat"])
        d.ellipse((hand[0] - 2, hand[1] - 2, hand[0] + 2, hand[1] + 2), fill=IVORY)
        # Gilded Saber & dynamic crescent slash
        tip_x = min(93, hand[0] + (24 if row == 9 else 18))
        tip_y = hand[1] - (8 if row == 8 else 2)
        d.line((hand[0], hand[1], tip_x, tip_y), fill=GOLD, width=2)
        if strike > 0.35:
            d.arc((sh[0] + 6, sh[1] - 18, min(94, sh[0] + 44), sh[1] + 20), start=-55, end=50, fill=pal["scarf"], width=3)
            d.arc((sh[0] + 8, sh[1] - 16, min(92, sh[0] + 42), sh[1] + 18), start=-45, end=40, fill=IVORY, width=1)
    else:
        swing_a = math.sin(ang) * 7 * run_w
        elb = (sh[0] + 4 - swing_a * 0.4, sh[1] + 8)
        hand = (elb[0] + 6 + swing_a * 0.6, elb[1] + 5)
        thick_seg(d, (sh[0] + 3, sh[1] + 2), elb, 4, pal["coat"])
        thick_seg(d, elb, hand, 3, pal["coat"])
        d.ellipse((hand[0] - 2, hand[1] - 2, hand[0] + 2, hand[1] + 2), fill=IVORY)
        # Off-hand glowing spirit lantern
        lx, ly = sh[0] - 8, sh[1] + 12
        d.line((sh[0] - 3, sh[1] + 3, lx, ly - 4), fill=INK, width=3)
        d.rectangle((lx - 3, ly - 3, lx + 3, ly + 4), fill=TEAL, outline=INK)


def main():
    for style_idx, pal in enumerate(STYLES):
        sheet = Image.new("RGBA", (1440, 1120), (0, 0, 0, 0))
        for row in range(10):
            for i in range(15):
                cell = Image.new("RGBA", (96, 112), (0, 0, 0, 0))
                d = ImageDraw.Draw(cell)
                draw_duelist_frame(d, row, i, pal)
                sheet.paste(cell, (96 * i, 112 * row))
        out = ART / f"lam{style_idx}.png"
        sheet.save(out)
        print(f"Saved upgraded {out} ({sheet.size})")


if __name__ == "__main__":
    main()
