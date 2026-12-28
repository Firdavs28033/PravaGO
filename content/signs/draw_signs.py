# ruff: noqa: E501 (the tables of drawings read better in one line per sign)
"""Draws the road signs of YHQ Annex 1 as SVG files (our own artwork).

    python content/signs/draw_signs.py

writes assets/*.svg and signs.json, the import file made from texts.json and
the drawings (docs/ROAD_SIGNS.md).

Shapes, colours and layout follow the official descriptions and the
GOST R 52290 family the Uzbek signs belong to. Small pictograms come from two
free icon sets (icons.json names the set and licence of each one). Text is
converted to outlines, so the app needs no font for it.

A sign is in `UNKNOWN` when we have no reliable source for its official
picture. It gets no drawing and stays out of the app until somebody supplies
one: a guessed sign would teach the wrong thing.

Needs fonttools (`pip install fonttools`); the app and the backend do not.
"""

from __future__ import annotations

import hashlib
import json
import math
from pathlib import Path

from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.ttLib import TTFont

HERE = Path(__file__).resolve().parent
ICONS = json.loads((HERE / "icons.json").read_text(encoding="utf-8"))["icons"]
FONT = TTFont(HERE.parents[1] / "mobile/assets/fonts/Inter-Bold.ttf")
GLYPHS, CMAP = FONT.getGlyphSet(), FONT.getBestCmap()
UPM, CAP = FONT["head"].unitsPerEm, FONT["OS/2"].sCapHeight

RED, BLUE, GREEN = "#D3201F", "#0F5FB4", "#0B7A3E"
YELLOW, ORANGE = "#FFD21A", "#F58220"
K, W, GREY = "#151515", "#FFFFFF", "#8A8F98"

LICENCE = "PRAVAGO-ORIGINAL"

UNKNOWN = {
    "1.25.2", "1.25.3", "1.33", "1.35", "3.35", "5.15.2", "5.15.3", "5.15.4",
    "5.20.5", "5.42", "5.43", "5.44", "5.45", "5.46", "5.47", "5.47.1", "5.47.2",
    "5.48", "6.3.2", "7.20", "7.23", "7.24", "7.25", "7.26",
    # The meaning is clear, but not which picture carries which number.
    "5.20.4", "6.17", "6.21", "6.24", "6.26", "6.27", "6.28", "7.2.5", "7.2.6",
    "7.6.2", "7.6.3", "7.6.4", "7.6.5", "7.6.6", "7.6.7", "7.6.8", "7.6.9",
    "7.22.1", "7.22.2",
}  # fmt: skip


# --- primitives -----------------------------------------------------------


def n(v: float) -> str:
    return f"{v:.1f}".rstrip("0").rstrip(".")


def pts(points) -> str:
    return " ".join(f"{n(x)},{n(y)}" for x, y in points)


def poly(points, fill=K, stroke=None, sw=0) -> str:
    s = f' stroke="{stroke}" stroke-width="{n(sw)}" stroke-linejoin="round"' if stroke else ""
    return f'<polygon points="{pts(points)}" fill="{fill}"{s}/>'


def rect(x, y, w, h, fill=K, r=0, stroke=None, sw=0) -> str:
    s = f' stroke="{stroke}" stroke-width="{n(sw)}"' if stroke else ""
    return (
        f'<rect x="{n(x)}" y="{n(y)}" width="{n(w)}" height="{n(h)}" rx="{n(r)}" fill="{fill}"{s}/>'
    )


def circle(x, y, r, fill=K, stroke=None, sw=0) -> str:
    s = f' stroke="{stroke}" stroke-width="{n(sw)}"' if stroke else ""
    return f'<circle cx="{n(x)}" cy="{n(y)}" r="{n(r)}" fill="{fill}"{s}/>'


def path(d, fill="none", stroke=K, sw=8, cap="butt") -> str:
    s = (
        f' stroke="{stroke}" stroke-width="{n(sw)}" stroke-linecap="{cap}" stroke-linejoin="round"'
        if stroke
        else ""
    )
    return f'<path d="{d}" fill="{fill}"{s}/>'


def line(points, color=K, sw=8, cap="butt") -> str:
    return path("M" + " L".join(f"{n(x)} {n(y)}" for x, y in points), "none", color, sw, cap)


def text(s, x, y, size, fill=K, max_w=None) -> str:
    """Outlined text centred on (x, y); `size` is the capital height."""
    k = size / CAP
    width = sum(GLYPHS[CMAP[ord(c)]].width for c in s) * k
    if max_w and width > max_w:
        k *= max_w / width
        width = max_w
    pen = SVGPathPen(GLYPHS, ntos=n)
    cx = x - width / 2
    for c in s:
        g = GLYPHS[CMAP[ord(c)]]
        g.draw(TransformPen(pen, (k, 0, 0, -k, cx, y + CAP * k / 2)))
        cx += g.width * k
    return f'<path d="{pen.getCommands()}" fill="{fill}"/>'


def ico(name, x, y, size, fill=K, flip=False, rot=0) -> str:
    """Pictogram centred on (x, y)."""
    icon = ICONS[name]
    k = size / icon["size"]
    half = icon["size"] / 2
    t = f"translate({n(x)} {n(y)})"
    if rot:
        t += f" rotate({n(rot)})"
    t += f" scale({-k if flip else k:.3f} {k:.3f}) translate({n(-half)} {n(-half)})"
    return f'<path transform="{t}" d="{icon["d"]}" fill="{fill}"/>'


def arrow(points, color=K, sw=14, head=None) -> str:
    """Polyline with an arrow head at the last point."""
    head = head or sw * 2.4
    (x0, y0), (x1, y1) = points[-2], points[-1]
    d = math.hypot(x1 - x0, y1 - y0)
    ux, uy = (x1 - x0) / d, (y1 - y0) / d
    bx, by = x1 - ux * head * 0.85, y1 - uy * head * 0.85
    tip = [
        (x1, y1),
        (bx - uy * head / 2, by + ux * head / 2),
        (bx + uy * head / 2, by - ux * head / 2),
    ]
    body = [*points[:-1], (bx + ux * 1, by + uy * 1)]
    return line(body, color, sw) + poly(tip, color)


def arc_arrow(cx, cy, r, a0, a1, color, sw, head=None) -> str:
    """Arc from angle a0 to a1 (degrees, clockwise when a1 > a0)."""
    head = head or sw * 2.3
    sgn = 1 if a1 > a0 else -1
    end = a1 - sgn * math.degrees(head * 0.8 / r)

    def p(a, rr=r):
        return cx + rr * math.cos(math.radians(a)), cy + rr * math.sin(math.radians(a))

    (x0, y0), (x1, y1) = p(a0), p(end)
    big = int(abs(end - a0) > 180)
    out = path(
        f"M{n(x0)} {n(y0)} A{n(r)} {n(r)} 0 {big} {int(sgn > 0)} {n(x1)} {n(y1)}", "none", color, sw
    )
    return out + poly([p(end, r - head / 2), p(end, r + head / 2), p(a1)], color)


def move(body, dx=0, dy=0, k=1.0) -> str:
    return f'<g transform="translate({n(dx)} {n(dy)}) scale({k:g})">{body}</g>'


def mirror(body, width=200) -> str:
    return f'<g transform="translate({n(width)} 0) scale(-1 1)">{body}</g>'


def svg(body, w=200, h=200) -> str:
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {n(w)} {n(h)}" '
        f'width="{n(w)}" height="{n(h)}">{body}</svg>\n'
    )


# --- blanks ---------------------------------------------------------------


def tri(body) -> str:
    return svg(poly([(100, 22), (184, 170), (16, 170)], W, RED, 20) + body)


def ban(body, bg=W, slash=False) -> str:
    bar = line([(46, 46), (154, 154)], RED, 15) if slash else ""
    return svg(circle(100, 100, 85, bg, RED, 20) + body + bar)


def end(body) -> str:
    """End of a zone: grey symbol, thin black stripes."""
    stripes = "".join(
        line([(150 + d, 50 + d), (50 + d, 150 + d)], K, 4) for d in (-14, -7, 0, 7, 14)
    )
    return svg(circle(100, 100, 92, W, K, 3) + body + stripes)


def must(body) -> str:
    return svg(circle(100, 100, 95, BLUE) + body)


def board(body, w=200, h=200, bg=BLUE) -> str:
    return svg(
        rect(2, 2, w - 4, h - 4, bg, 14) + rect(6, 6, w - 12, h - 12, "none", 11, W, 3) + body, w, h
    )


def plate(body, w=240, h=120, bg=W) -> str:
    return svg(rect(3, 3, w - 6, h - 6, bg, 12, K, 5) + body, w, h)


def service(body) -> str:
    return svg(rect(2, 2, 176, 256, BLUE, 14) + rect(22, 26, 136, 136, W, 6) + body, 180, 260)


def crossed(body, w=200, h=200) -> str:
    """Red bar over a finished information sign."""
    return body + line([(14, h - 14), (w - 14, 14)], RED, 15)


# --- pictures -------------------------------------------------------------


def st_andrew(double=False) -> str:
    def cross(cy):
        out = ""
        for ends in (((22, cy - 48), (198, cy + 48)), ((198, cy - 48), (22, cy + 48))):
            out += line(ends, RED, 34)
        for ends in (((29, cy - 44.2), (191, cy + 44.2)), ((191, cy - 44.2), (29, cy + 44.2))):
            out += line(ends, W, 18)
        return out

    if not double:
        return svg(cross(68), 220, 136)
    lower = line([(110, 134), (22, 182)], RED, 34) + line([(110, 134), (198, 182)], RED, 34)
    lower += line([(110, 134), (29, 178.2)], W, 18) + line([(110, 134), (191, 178.2)], W, 18)
    return svg(lower + cross(68), 220, 206)


def approach(count, left=False) -> str:
    stripes = "".join(
        poly([(9, 96 + i * 62), (91, 56 + i * 62), (91, 84 + i * 62), (9, 124 + i * 62)], RED)
        for i in {3: (0, 1, 2), 2: (0.5, 1.5), 1: (1,)}[count]
    )
    body = rect(4, 4, 92, 262, W, 12, K, 5) + stripes
    return svg(mirror(body, 100) if left else body, 100, 270)


def road_curve(d, head) -> str:
    return path(d, sw=15) + poly(head)


def chevrons(points_right=True, w=260) -> str:
    out = rect(0, 0, w, 90, RED, 8)
    for i in range(3):
        x = 28 + i * 76
        out += poly([(x, 10), (x + 26, 10), (x + 58, 45), (x + 26, 80), (x, 80), (x + 32, 45)], W)
    return svg(out if points_right else mirror(out, w), w, 90)


def chevrons_both() -> str:
    left = "".join(
        poly([(x + 58, 10), (x + 32, 10), (x, 45), (x + 32, 80), (x + 58, 80), (x + 26, 45)], W)
        for x in (12, 74)
    )
    return svg(rect(0, 0, 300, 90, RED, 8) + left + mirror(left, 300), 300, 90)


def narrowing(left, right) -> str:
    straight = line([(78, 160), (78, 84)], K, 12)
    bent = path("M66 160 L66 132 Q66 124 74 118 Q82 112 82 104 L82 84", sw=12)
    body = bent if left else straight
    body += mirror(bent if right else straight)
    return tri(body)


def barrier() -> str:
    bars = rect(64, 104, 72, 9) + rect(64, 128, 72, 9)
    return tri(bars + "".join(rect(x, 92, 9, 60) for x in (67, 86, 105, 124)))


def swing_bridge() -> str:
    water = "".join(
        path(f"M52 {y} q8 -8 16 0 t16 0 t16 0 t16 0 t16 0 t16 0", sw=5) for y in (148, 158)
    )
    left = poly([(58, 138), (58, 120), (72, 120), (92, 88), (98, 92), (78, 126), (78, 138)])
    return tri(left + mirror(left) + water)


def quay() -> str:
    water = "".join(path(f"M96 {y} q7 -7 14 0 t14 0 t14 0 t14 0", sw=5) for y in (146, 157))
    return tri(
        poly([(44, 160), (44, 126), (92, 126), (92, 160)])
        + ico("car-side", 112, 110, 46, rot=22)
        + water
    )


def slope(up) -> str:
    wedge = poly([(42, 160), (158, 160), (158, 108)] if up else [(42, 160), (158, 160), (42, 108)])
    return tri(wedge + text("12%", 86 if up else 114, 105, 19))


def skid() -> str:
    marks = path("M80 122 C70 134 96 142 80 160", sw=6) + path(
        "M112 122 C102 134 128 142 112 160", sw=6
    )
    return tri(ico("car-back", 100, 98, 54, rot=10) + marks)


def bumps() -> str:
    return tri(
        path(
            "M42 158 L42 148 Q50 148 58 134 Q74 104 90 134 Q100 150 110 134 Q126 104 142 134 "
            "Q150 148 158 148 L158 158 Z",
            K,
            None,
        )
    )


def gravel() -> str:
    stones = [(64, 118), (54, 130), (66, 138), (48, 146), (60, 152)]
    return tri(ico("car-back", 108, 122, 66) + "".join(circle(x, y, 4.5) for x, y in stones))


def two_way() -> str:
    return tri(
        arrow([(82, 84), (82, 158)], sw=11, head=28)
        + arrow([(118, 158), (118, 84)], sw=11, head=28)
    )


def rocks() -> str:
    cliff = poly([(66, 160), (112, 160), (104, 138), (94, 130), (92, 112), (82, 100), (66, 126)])
    cliff = poly([(42, 160), (96, 160), (90, 140), (80, 128), (78, 108), (72, 100)])
    return tri(
        cliff
        + poly([(96, 104), (106, 100), (112, 108), (104, 116), (96, 112)])
        + poly([(112, 124), (124, 122), (128, 132), (118, 138), (110, 134)])
        + poly([(120, 148), (134, 146), (138, 156), (128, 160), (118, 158)])
    )


def digging() -> str:
    man = circle(92, 86, 8.5) + line([(88, 98), (78, 126)], K, 15, "round")
    man += line([(78, 126), (90, 140), (86, 158)], K, 9, "round") + line(
        [(76, 128), (66, 158)], K, 9, "round"
    )
    man += line([(90, 102), (102, 116), (112, 114)], K, 7, "round")
    shovel = line([(92, 106), (124, 142)], K, 5) + poly([(116, 142), (126, 134), (134, 152)])
    return tri(man + shovel + path("M118 160 Q136 128 154 160 Z", K, None))


def deer() -> str:
    antlers = move(
        path("M72 94 Q58 86 60 72 M64 88 Q54 88 50 78 M74 93 Q84 86 80 72 M81 84 Q90 82 90 74", sw=4.5),
        20, 14.5, 0.9,
    )  # fmt: skip
    return tri(ico("horse", 104, 124, 70, flip=True) + antlers)


def tunnel() -> str:
    return tri(
        path(
            "M56 160 L56 120 A44 44 0 0 1 144 120 L144 160 L128 160 L128 122 A28 28 0 0 0 72 122 L72 160 Z",
            K,
            None,
        )
        + poly([(92, 160), (108, 160), (103, 124), (97, 124)])
    )


def hump() -> str:
    return tri(
        path(
            "M46 158 L46 148 L62 148 C78 148 80 116 100 116 C120 116 122 148 138 148 L154 148 L154 158 Z",
            K,
            None,
        )
    )


def jam() -> str:
    return tri(ico("car", 80, 92, 32) + ico("car", 98, 116, 40) + ico("car", 124, 144, 48))


def lifting_barrier() -> str:
    return tri(line([(54, 154), (146, 154)], K, 10) + line([(66, 143), (140, 114)], K, 10))


def lights(x, y, k=1.0) -> str:
    out = rect(x - 14 * k, y - 38 * k, 28 * k, 76 * k, K, 8 * k)
    for dy, c in ((-23, "#E2231A"), (0, "#FFC20E"), (23, "#18A558")):
        out += circle(x, y + dy * k, 9 * k, c)
    return out


def secondary(sides) -> str:
    out = arrow([(100, 162), (100, 78)], sw=17, head=36)
    for s in sides:
        out += line([(100, 128), (100 + s * 36, 128)], K, 8)
    return tri(out)


def diamond(crossed_out=False) -> str:
    out = poly([(100, 6), (194, 100), (100, 194), (6, 100)], W, K, 4)
    out += poly([(100, 42), (158, 100), (100, 158), (42, 100)], YELLOW, K, 3)
    if crossed_out:
        out += "".join(
            line([(62 + d, 138 + d), (138 + d, 62 + d)], K, 4) for d in (-14, -7, 0, 7, 14)
        )
    return svg(out)


def give_way() -> str:
    return svg(poly([(16, 30), (184, 30), (100, 178)], W, RED, 22))


def stop() -> str:
    octa = [(100 + 97 * math.cos(math.radians(22.5 + 45 * i)), 100 + 97 * math.sin(math.radians(22.5 + 45 * i)))
            for i in range(8)]  # fmt: skip
    inner = [(100 + (x - 100) * 0.93, 100 + (y - 100) * 0.93) for x, y in octa]
    return svg(poly(octa, RED) + poly(inner, "none", W, 4) + text("STOP", 100, 100, 50, W, 150))


def oncoming_first() -> str:
    return ban(
        arrow([(76, 52), (76, 150)], K, 15, 38) + arrow([(126, 146), (126, 66)], RED, 13, 34)
    )


def priority_over() -> str:
    return board(
        arrow([(70, 44), (70, 150)], RED, 16, 40) + arrow([(130, 164), (130, 40)], W, 22, 56)
    )


def weight(label, axle=False) -> str:
    out = text(label, 100, 78 if axle else 100, 40 if axle else 48, max_w=112)
    if axle:
        out += (
            line([(62, 126), (138, 126)], K, 9)
            + rect(52, 108, 15, 36, K, 4)
            + rect(133, 108, 15, 36, K, 4)
        )
    return ban(out)


def size_limit(kind) -> str:
    if kind == "h":
        a = poly([(100, 58), (84, 34), (116, 34)]) + poly([(100, 142), (84, 166), (116, 166)])
        return ban(a + text("3,5m", 100, 100, 38, max_w=112))
    if kind == "w":
        a = poly([(56, 100), (32, 84), (32, 116)]) + poly([(144, 100), (168, 84), (168, 116)])
        return ban(a + text("2,2m", 100, 100, 34, max_w=78))
    dims = arrow([(100, 134), (44, 134)], sw=6, head=20) + arrow(
        [(100, 134), (156, 134)], sw=6, head=20
    )
    return ban(
        ico("truck", 72, 88, 54, flip=False)
        + ico("truck-trailer", 124, 88, 50)
        + dims
        + text("10m", 100, 54, 22)
    )


def distance_min() -> str:
    a = arrow([(100, 134), (62, 134)], sw=7, head=20) + arrow(
        [(100, 134), (138, 134)], sw=7, head=20
    )
    return ban(
        ico("car-back", 58, 100, 42) + ico("car-back", 142, 100, 42) + text("70m", 100, 66, 24) + a
    )


def control(top, bottom) -> str:
    return ban(
        line([(24, 100), (176, 100)], K, 10)
        + text(top, 100, 76, 24, max_w=112)
        + text(bottom, 100, 126, 24, max_w=112)
    )


def no_turn(right) -> str:
    body = path("M78 146 L78 92 Q78 78 92 78 L112 78", sw=17) + poly(
        [(110, 54), (110, 102), (148, 78)]
    )
    return ban(body if right else mirror(body), slash=False).replace(
        "</svg>",
        (line([(46, 46), (154, 154)] if right else [(154, 46), (46, 154)], RED, 15)) + "</svg>",
    )


def no_u_turn() -> str:
    body = path("M126 148 L126 88 A25 25 0 0 0 76 88 L76 112", sw=17) + poly(
        [(52, 108), (100, 108), (76, 146)]
    )
    return ban(body, slash=True)


def overtaking(truck=False, colours=(RED, K)) -> str:
    left = ico("truck-front" if truck else "car-back", 68, 100, 62, colours[0])
    return left + ico("car-back", 132, 100, 62, colours[1])


def parking_ban(body="", both=False) -> str:
    bars = line([(44, 44), (156, 156)], RED, 17)
    if both:
        bars += line([(156, 44), (44, 156)], RED, 17)
    return svg(circle(100, 100, 85, BLUE, RED, 20) + body + bars)


def numeral(two) -> str:
    return (
        rect(88, 50, 24, 100, W)
        if not two
        else rect(72, 50, 18, 100, W) + rect(110, 50, 18, 100, W)
    )


def lorry_rear(color) -> str:
    return (
        rect(66, 54, 68, 56, color, 3)
        + rect(94, 110, 12, 16)
        + rect(56, 124, 88, 8)
        + rect(48, 114, 18, 30, K, 4)
        + rect(134, 114, 18, 30, K, 4)
    )


def explosion() -> str:
    star = []
    for i in range(16):
        r = 34 if i % 2 == 0 else 17
        star.append(
            (100 + r * 1.15 * math.cos(math.pi * i / 8), 70 + r * math.sin(math.pi * i / 8))
        )
    return ban(poly(star, ORANGE) + ico("car", 100, 128, 62))


def go(kind, color=W) -> str:
    """Direction arrows of the mandatory signs, on 200 x 200."""
    right = path("M70 160 L70 118 Q70 100 88 100 L118 100", "none", color, 22) + poly(
        [(114, 68), (114, 132), (164, 100)], color
    )
    straight_right = (
        arrow([(82, 168), (82, 32)], color, 20, 50)
        + path("M82 150 L82 134 Q82 118 98 118 L124 118", "none", color, 20)
        + poly([(122, 92), (122, 144), (166, 118)], color)
    )
    both = (
        line([(100, 166), (100, 96)], color, 22)
        + arrow([(100, 96), (28, 96)], color, 22, 54)
        + arrow([(100, 96), (172, 96)], color, 22, 54)
    )
    return {
        "s": arrow([(100, 170), (100, 30)], color, 24, 60),
        "r": right, "l": mirror(right),
        "sr": straight_right, "sl": mirror(straight_right), "lr": both,
    }[kind]  # fmt: skip


def around(kind) -> str:
    right = arrow([(58, 58), (142, 142)], W, 24, 62)
    if kind == "r":
        return right
    if kind == "l":
        return mirror(right)
    return arrow([(100, 48), (42, 142)], W, 20, 50) + arrow([(100, 48), (158, 142)], W, 20, 50)


def roundabout(cx, cy, r, color, sw) -> str:
    # Traffic circulates anticlockwise.
    return "".join(arc_arrow(cx, cy, r, a, a - 100, color, sw) for a in (-30, 90, 210))


def shared(kind, finished=False) -> str:
    if kind == "joint":
        body = (
            ico("pedestrian", 100, 58, 72, W)
            + ico("bicycle", 100, 134, 84, W)
            + rect(40, 97, 120, 5, W)
        )
    else:
        body = (
            ico("bicycle", 57, 100, 70, W)
            + ico("pedestrian", 143, 100, 78, W)
            + rect(97, 24, 6, 152, W)
        )
        if kind == "mirrored":
            body = (
                ico("pedestrian", 57, 100, 78, W)
                + ico("bicycle", 143, 100, 70, W)
                + rect(97, 24, 6, 152, W)
            )
    return must(body + (line([(34, 166), (166, 34)], RED, 15) if finished else ""))


def dangerous(kind) -> str:
    left = kind == "l"
    lorry = move(
        rect(0, 14, 44, 34, ORANGE, 2)
        + rect(47, 22, 20, 26, W, 3)
        + circle(12, 52, 8, W)
        + circle(54, 52, 8, W),
        96 if left else 40 if kind == "r" else 104,
        76 if kind == "s" else 108,
    )
    if kind == "s":
        return must(arrow([(70, 160), (70, 40)], W, 20, 50) + lorry)
    a = path("M56 104 L56 84 Q56 66 74 66 L116 66", "none", W, 18) + poly(
        [(114, 40), (114, 92), (160, 66)], W
    )
    return must((mirror(a) if left else a) + lorry)


def motorway() -> str:
    side = poly([(28, 164), (56, 164), (88, 40), (76, 40)], W)
    return (
        side
        + mirror(side)
        + rect(50, 88, 100, 12, W)
        + rect(96, 40, 8, 40, W)
        + rect(96, 110, 8, 54, W)
    )


def oneway(right) -> str:
    a = arrow([(18, 40), (222, 40)], W, 22, 54)
    return board(a if right else mirror(a, 240), 240, 80)


def lane_line(x, y0=16, y1=184) -> str:
    return "".join(rect(x - 2.5, y, 5, 16, W) for y in range(y0, y1 - 8, 27))


def lanes_directions() -> str:
    left = path("M52 164 L52 104 Q52 86 40 74", "none", W, 14) + poly(
        [(20, 92), (22, 50), (56, 66)], W
    )
    right = (
        arrow([(208, 164), (208, 40)], W, 14, 36)
        + path("M208 150 Q208 124 226 116", "none", W, 12)
        + poly([(222, 98), (254, 108), (230, 134)], W)
    )
    return board(
        left
        + arrow([(130, 164), (130, 40)], W, 14, 36)
        + right
        + rect(87, 20, 5, 160, W)
        + rect(168, 20, 5, 160, W),
        268,
        200,
    )


def lane_start(kind) -> str:
    """5.8.3 - 5.8.6: a lane begins or ends."""
    up = arrow([(140, 174), (140, 30)], W, 18, 44)
    if kind == "start":  # an extra lane opens on the right
        up = arrow([(64, 174), (64, 30)], W, 18, 44)
        return board(
            up
            + path("M64 170 L64 140 Q66 118 104 100 Q140 84 140 62", "none", W, 18)
            + poly([(116, 66), (164, 66), (140, 28)], W)
            + lane_line(102, 20, 92)
        )
    if kind == "end":
        return board(
            arrow([(64, 174), (64, 30)], W, 18, 44)
            + path("M140 174 L140 130 Q140 112 118 96 L104 86", "none", W, 18)
            + poly([(84, 68), (92, 104), (122, 78)], W)
            + lane_line(102, 118, 180)
        )
    down = arrow([(40, 30), (40, 174)], W, 14, 36)
    if kind == "mid-start":
        return board(
            down
            + arrow([(158, 174), (158, 30)], W, 14, 36)
            + path("M158 170 L158 146 Q156 126 128 112 Q100 98 100 66", "none", W, 14)
            + poly([(82, 68), (118, 68), (100, 34)], W)
            + rect(66, 16, 5, 168, W)
        )
    return board(
        down
        + arrow([(158, 174), (158, 30)], W, 14, 36)
        + path("M100 174 L100 140 Q100 122 122 106 L132 99", "none", W, 14)
        + poly([(150, 84), (142, 116), (118, 90)], W)
        + rect(66, 16, 5, 168, W)
    )


def small_ban(x, y, r, body="") -> str:
    return circle(x, y, r, W, RED, r * 0.26) + body


def lanes_opposite(no_trucks) -> str:
    down, up1, up2 = (
        arrow([(44, 34), (44, 170)], W, 14, 36),
        arrow([(118, 170), (118, 34)], W, 14, 36),
        arrow([(186, 170), (186, 34)], W, 14, 36),
    )
    extra = ""
    if no_trucks:
        extra = small_ban(118, 110, 25, ico("truck", 118, 110, 30))
    else:
        up1 = arrow([(118, 34), (118, 170)], W, 14, 36)
    return board(
        down
        + up1
        + up2
        + extra
        + rect(79 if no_trucks else 150, 16, 5, 168, W)
        + lane_line(152 if no_trucks else 81),
        230,
        200,
    )


def bus_lane() -> str:
    return board(ico("bus", 100, 66, 86, W) + arrow([(100, 116), (100, 180)], W, 20, 48))


def contraflow(kind="road") -> str:
    if kind == "road":
        return board(
            ico("bus", 54, 56, 62, W)
            + arrow([(54, 96), (54, 172)], W, 18, 44)
            + arrow([(146, 172), (146, 32)], W, 18, 44)
            + rect(98, 12, 4, 176, W)
        )
    body = (
        arrow([(20, 134), (220, 134)], W, 16, 40)
        + ico("bus-side", 178, 52, 62, W, flip=True)
        + arrow([(138, 52), (22, 52)], W, 16, 40)
        + rect(14, 90, 212, 4, W)
    )
    if kind == "right":
        return board(body, 240, 180)
    body = (
        arrow([(220, 134), (20, 134)], W, 16, 40)
        + ico("bus-side", 62, 52, 62, W)
        + arrow([(102, 52), (218, 52)], W, 16, 40)
        + rect(14, 90, 212, 4, W)
    )
    return board(body, 240, 180)


def u_turn(color=W) -> str:
    return path("M136 168 L136 82 A34 34 0 0 0 68 82 L68 112", "none", color, 24) + poly(
        [(34, 106), (102, 106), (68, 156)], color
    )


def zebra(right) -> str:
    walker = ico("pedestrian", 100, 100, 92, flip=not right)
    stripes = "".join(rect(x, 146, 9, 12) for x in (58, 76, 94, 112, 130))
    return svg(
        rect(2, 2, 196, 196, BLUE, 14)
        + poly([(100, 22), (182, 168), (18, 168)], W)
        + move(walker, 14, 18, 0.86)
        + stripes
    )


def stairs(down, right) -> str:
    steps = "M30 84 L62 84 L62 108 L90 108 L90 132 L118 132 L118 156 L172 156"
    body = path(steps, "none", W, 11) + ico("pedestrian", 112, 74, 74, W)
    if not down:
        body = path(
            "M30 156 L62 156 L62 132 L90 132 L90 108 L118 108 L118 84 L172 84", "none", W, 11
        ) + ico("pedestrian", 62, 76, 74, W)
    return board(body if right else mirror(body))


def dead_end(kind) -> str:
    if kind == "s":
        return board(rect(86, 72, 28, 108, W) + rect(48, 44, 104, 28, RED))
    if kind == "r":
        return board(
            rect(56, 20, 24, 160, W) + rect(80, 88, 56, 24, W) + rect(136, 56, 24, 88, RED)
        )
    if kind == "l":
        return board(
            mirror(rect(56, 20, 24, 160, W) + rect(80, 88, 56, 24, W) + rect(136, 56, 24, 88, RED))
        )
    return board(
        path("M44 100 L92 100 Q114 100 114 122 L114 180", "none", W, 24)
        + rect(102, 52, 24, 60, W)
        + rect(74, 30, 80, 24, RED)
    )


def guide(kind, bg=BLUE) -> str:
    if kind == "advance":
        body = (
            arrow([(130, 172), (130, 34)], W, 14, 36)
            + arrow([(130, 110), (218, 110)], W, 12, 32)
            + arrow([(130, 134), (42, 134)], W, 12, 32)
        )
        return board(
            body
            + text("Toshkent", 194, 44, 16, W, 104)
            + text("Jizzax", 210, 86, 15, W, 80)
            + text("Guliston", 58, 108, 15, W, 88)
            + text("300 m", 194, 176, 15, W),
            260,
            200,
            bg,
        )
    if kind == "advance-lane":
        return board(
            text("Samarqand", 120, 34, 20, W, 200)
            + text("Buxoro", 120, 72, 20, W, 200)
            + arrow([(120, 100), (120, 160)], W, 14, 36),
            240,
            174,
            bg,
        )
    if kind == "one":
        w, h = 260, 80
        body = poly([(4, 4), (218, 4), (256, 40), (218, 76), (4, 76)], bg, W, 4)
        return svg(body + text("Samarqand", 92, 40, 22, W, 148) + text("25", 196, 40, 22, W), w, h)
    rows = [("Toshkent", "s"), ("Guliston", "l"), ("Jizzax", "r")]
    out = ""
    for i, (name, way) in enumerate(rows):
        y = 34 + i * 56
        ax = 226 if way == "r" else 30
        ends = {
            "s": [(ax, y + 20), (ax, y - 20)],
            "l": [(ax + 18, y), (ax - 18, y)],
            "r": [(ax - 18, y), (ax + 18, y)],
        }
        out += arrow(ends[way], W, 8, 22) + text(name, 128, y, 19, W, 140)
        if i:
            out += rect(8, y - 29, 244, 3, W)
    return board(out, 260, 180, bg)


def scheme() -> str:
    return board(
        arrow([(100, 172), (100, 92)], W, 16, 0.1)
        + rect(92, 60, 16, 112, W)
        + path("M100 74 Q100 34 134 34 Q164 34 164 66 Q164 96 134 96 L64 96", "none", W, 14)
        + poly([(66, 74), (66, 118), (28, 96)], W)
    )


def town(bg, fg, border, finished=False) -> str:
    body = rect(3, 3, 254, 84, bg, 10, border, 5) + text("Toshkent", 130, 45, 34, fg, 210)
    return svg(body + (line([(12, 80), (248, 10)], RED, 12) if finished else ""), 260, 90)


def distances() -> str:
    rows = [("Guliston", "35"), ("Jizzax", "110"), ("Samarqand", "210")]
    out = "".join(
        text(a, 86, 32 + i * 42, 19, W, 132) + text(b, 214, 32 + i * 42, 19, W)
        for i, (a, b) in enumerate(rows)
    )
    return board(out, 260, 148)


def road_no(with_arrow) -> str:
    w = 200
    if not with_arrow:
        return board(text("M39", 100, 50, 46, W, 150), w, 100, GREEN)
    return board(
        text("M39", 78, 50, 38, W, 104) + arrow([(142, 50), (188, 50)], W, 12, 32), w, 100, GREEN
    )


def truck_way(kind) -> str:
    lorry = ico("truck", 78, 54, 78, W)
    if kind == "s":
        return board(lorry + arrow([(172, 88), (172, 18)], W, 14, 36), 220, 108)
    a = arrow([(136, 54), (206, 54)], W, 14, 36)
    if kind == "r":
        return board(lorry + a, 220, 108)
    return board(ico("truck", 142, 54, 78, W, flip=True) + mirror(a, 220), 220, 108)


def detour_scheme() -> str:
    return plate(
        arrow([(66, 180), (66, 24)], K, 13, 34)
        + path("M66 150 L140 150 L140 60 L84 60", "none", K, 10)
        + poly([(90, 46), (90, 74), (68, 60)])
        + line([(50, 92), (82, 118)], RED, 9)
        + line([(82, 92), (50, 118)], RED, 9),
        200,
        200,
        YELLOW,
    )


def detour(kind) -> str:
    if kind == "s":
        return plate(
            text("Aylanib o‘tish", 110, 34, 17, K, 170) + arrow([(110, 112), (110, 58)], K, 13, 34),
            220,
            126,
            YELLOW,
        )
    body = poly([(5, 5), (184, 5), (225, 48), (184, 91), (5, 91)], YELLOW, K, 5)
    label = text("Aylanib o‘tish", 98 if kind == "r" else 132, 48, 18, K, 160)
    return svg((body if kind == "r" else mirror(body, 230)) + label, 230, 96)


def carriageway(back=False) -> str:
    """5.34.1 crosses to the opposite carriageway, 5.34.2 returns."""
    divider = rect(82, 14, 13, 62) + rect(82, 150, 13, 56)
    if not back:
        body = (
            arrow([(44, 24), (44, 124)], K, 9, 26)
            + path("M128 204 L128 138 L78 100", "none", K, 9)
            + poly([(58, 86), (88, 92), (72, 114)])
            + circle(126, 48, 21, W, RED, 7)
        )
    else:
        body = (
            path("M44 204 L44 148 L98 106", "none", K, 9)
            + poly([(118, 90), (104, 120), (88, 98)])
            + line([(44, 206), (44, 146)], K, 9)
            + circle(44, 48, 21, RED)
            + rect(31, 44, 26, 8, W)
        )
    return plate(divider + body, 168, 220, YELLOW)


def reversible(kind) -> str:
    if kind == "start":
        return board(
            arrow([(58, 38), (58, 162)], RED, 16, 42) + arrow([(142, 162), (142, 38)], W, 18, 46)
        )
    return arrow([(100, 100), (100, 26)], W, 20, 52) + arrow([(100, 100), (100, 174)], W, 20, 52)


def side_reversible() -> str:
    return board(
        arrow([(60, 40), (18, 40)], W, 14, 38) + arrow([(60, 40), (182, 40)], W, 14, 38), 200, 80
    )


def living() -> str:
    house = (
        poly([(132, 78), (166, 48), (200, 78)], W)
        + rect(140, 78, 52, 60, W)
        + rect(158, 104, 16, 34, BLUE)
    )
    return (
        house
        + ico("car-side", 200, 150, 58, W)
        + ico("run", 56, 104, 70, W)
        + ico("human-child", 104, 122, 56, W)
        + circle(36, 146, 9, W)
        + rect(14, 172, 212, 6, W)
    )


def escape_lane() -> str:
    dots = [
        (150, 44),
        (136, 62),
        (152, 74),
        (126, 84),
        (142, 98),
        (118, 108),
        (132, 122),
        (112, 134),
        (122, 150),
    ]
    return board(
        rect(44, 24, 26, 152, W)
        + path("M84 176 L84 156 C84 110 122 88 130 26 L176 40 C164 100 134 118 132 176 Z", W, None)
        + "".join(circle(x, y, 5, BLUE) for x, y in dots)
    )


def parking_by_kerb() -> str:
    pavement = rect(178, 8, 54, 104, "#C9CDD3") + rect(175, 8, 6, 104)
    car = rect(135, 26, 34, 68, K, 9) + rect(140, 42, 24, 12, W, 2) + rect(140, 78, 24, 8, W, 2)
    return plate(pavement + car)


def hammers(x, y, k=1.0, color=K) -> str:
    one = line([(-18, 18), (14, -14)], color, 6) + line([(4, -24), (24, -4)], color, 11)
    return f'<g transform="translate({x} {y}) scale({k})">{one}<g transform="scale(-1 1)">{one}</g></g>'


def obstacle() -> str:
    out = rect(4, 4, 92, 252, W, 10)
    for y in range(-62, 249, 62):
        ys = (max(8, min(252, y + d)) for d in (50, 8, 80, 38))
        side, top, side_low, top_low = ys
        out += poly(
            [(8, side), (50, top), (92, side), (92, side_low), (50, top_low), (8, side_low)]
        )
    return svg(out + rect(5, 5, 90, 250, "none", 12, K, 4), 100, 260)


def main_way(kind="r") -> str:
    return plate(
        path("M100 184 L100 118 Q100 100 118 100 L184 100", "none", K, 20)
        + line([(100, 16), (100, 100)], K, 7)
        + line([(16, 100), (100, 100)], K, 7),
        200,
        200,
    )


def build() -> dict[str, str]:
    bike = "bicycle"
    s: dict[str, str] = {
        # 1. Warning
        "1.1": barrier(),
        "1.2": tri(ico("train_steam_side", 100, 124, 74)),
        "1.3.1": st_andrew(), "1.3.2": st_andrew(True),
        "1.4.1": approach(3), "1.4.2": approach(2), "1.4.3": approach(1),
        "1.4.4": approach(3, True), "1.4.5": approach(2, True), "1.4.6": approach(1, True),
        "1.5": tri(ico("tram", 100, 122, 72)),
        "1.6": tri(line([(74, 96), (126, 154)], K, 15) + line([(126, 96), (74, 154)], K, 15)),
        "1.7": tri(roundabout(100, 124, 27, K, 9)),
        "1.8": tri(lights(100, 122)),
        "1.9": swing_bridge(), "1.10": quay(),
        "1.11.1": tri(path("M88 160 L88 128 Q88 114 98 106 L112 95", sw=14) + poly([(126, 84), (118, 112), (98, 92)])),
        "1.12.1": tri(path("M92 162 L92 148 Q92 140 100 135 Q112 128 104 118 Q92 110 98 100 L100 97", sw=12)
                      + poly([(106, 74), (116, 102), (86, 98)])),
        "1.13": slope(False), "1.14": slope(True), "1.15": skid(), "1.16": bumps(), "1.17": gravel(),
        "1.18.1": narrowing(True, True), "1.18.2": narrowing(False, True), "1.18.3": narrowing(True, False),
        "1.19": two_way(),
        "1.20": tri(ico("pedestrian", 100, 110, 64) + "".join(rect(x, 148, 9, 12) for x in (52, 70, 88, 106, 124, 142))),
        "1.21": tri(ico("run", 82, 126, 62) + ico("run", 118, 130, 54)),
        "1.22": tri(ico(bike, 100, 128, 72)),
        "1.23": digging(),
        "1.24": tri(ico("cow_side", 100, 126, 76)),
        "1.25.1": deer(), "1.26": rocks(),
        "1.27": tri(ico("windsock", 102, 126, 66)),
        "1.28": tri(ico("airplane", 100, 122, 66)),
        "1.29": tunnel(),
        "1.30": tri(poly([(90, 76), (110, 76), (106, 132), (94, 132)]) + circle(100, 149, 9)),
        "1.31": hump(),
        "1.31.1": chevrons(True), "1.31.2": chevrons(False), "1.31.3": chevrons_both(),
        "1.32": jam(), "1.34": lifting_barrier(),
        # 2. Priority
        "2.1": diamond(), "2.2": diamond(True),
        "2.3.1": secondary((-1, 1)), "2.3.2": secondary((1,)), "2.3.3": secondary((-1,)),
        "2.4": give_way(), "2.5": stop(), "2.6": oncoming_first(), "2.7": priority_over(),
        # 3. Prohibitory
        "3.1": svg(circle(100, 100, 95, RED) + rect(36, 82, 128, 36, W, 4)),
        "3.2": ban(""), "3.3": ban(ico("car", 100, 98, 96)), "3.4": ban(ico("truck", 100, 98, 104)),
        "3.5": ban(ico("motorcycle", 100, 100, 104)), "3.5.1": ban(ico("moped", 100, 98, 98)),
        "3.6": ban(ico("tractor", 100, 98, 100)),
        "3.7": ban(rect(56, 66, 82, 50) + line([(136, 110), (160, 110)], K, 8) + circle(97, 122, 18, K, W, 5)),
        "3.8": ban(ico("horse", 72, 98, 68, flip=True) + rect(106, 86, 46, 14) + circle(130, 116, 17, "none", K, 7)
                   + line([(70, 96), (108, 96)], K, 5)),
        "3.9": ban(ico(bike, 100, 100, 108)), "3.10": ban(ico("pedestrian", 100, 100, 108)),
        "3.11": weight("7t"), "3.12": weight("7t", True),
        "3.13": size_limit("h"), "3.14": size_limit("w"), "3.15": size_limit("l"), "3.16": distance_min(),
        "3.17.1": control("Bojxona", "CUSTOMS"), "3.17.2": control("Xatar", "DANGER"),
        "3.17.3": control("Nazorat", "CONTROL"),
        "3.18.1": no_turn(True), "3.18.2": no_turn(False), "3.19": no_u_turn(),
        "3.20": ban(overtaking()), "3.21": end(overtaking(colours=(GREY, GREY))),
        "3.22": ban(overtaking(True)), "3.23": end(overtaking(True, (GREY, GREY))),
        "3.24": ban(text("50", 100, 100, 66)), "3.25": end(text("50", 100, 100, 66, GREY)),
        "3.26": ban(ico("horn", 98, 100, 104), slash=True),
        "3.27": parking_ban(both=True), "3.28": parking_ban(),
        "3.29": parking_ban(numeral(False)), "3.30": parking_ban(numeral(True)),
        "3.31": end(""), "3.32": ban(lorry_rear(ORANGE)), "3.33": explosion(),
        "3.34": ban(ico("kick_scooter", 100, 100, 96)),
        # 4. Mandatory
        "4.1.1": must(go("s")), "4.1.2": must(go("r")), "4.1.3": must(go("l")), "4.1.4": must(go("sr")),
        "4.1.5": must(go("sl")), "4.1.6": must(go("lr")),
        "4.2.1": must(around("l")), "4.2.2": must(around("r")), "4.2.3": must(around("b")),
        "4.3": must(roundabout(100, 100, 52, W, 17)),
        "4.4": must(ico("car-side", 100, 100, 130, W)), "4.5": must(ico(bike, 100, 100, 124, W)),
        "4.6": must(ico("pedestrian", 100, 100, 128, W)),
        "4.6.1": shared("joint"), "4.6.2": shared("joint", True),
        "4.6.3": shared("split"), "4.6.4": shared("split", True),
        "4.6.5": shared("mirrored"), "4.6.6": shared("mirrored", True),
        "4.7": must(text("50", 100, 100, 72, W)),
        "4.8": must(text("50", 100, 100, 72, W) + line([(34, 166), (166, 34)], RED, 15)),
        "4.9.1": dangerous("s"), "4.9.2": dangerous("l"), "4.9.3": dangerous("r"),
        # 5. Information
        "5.1": board(motorway(), bg=GREEN), "5.3": board(ico("car", 100, 100, 144, W)),
        "5.5": board(arrow([(100, 176), (100, 26)], W, 34, 86)),
        "5.7.1": oneway(True), "5.7.2": oneway(False),
        "5.8.1": lanes_directions(),
        "5.8.2": board(move(go("sr"), 20, 20, 0.8)),
        "5.8.3": lane_start("start"), "5.8.4": lane_start("mid-start"), "5.8.5": lane_start("end"),
        "5.8.6": lane_start("mid-end"), "5.8.7": lanes_opposite(True), "5.8.8": lanes_opposite(False),
        "5.9": bus_lane(), "5.10.1": contraflow(), "5.10.2": contraflow("right"), "5.10.3": contraflow("left"),
        "5.11.1": board(u_turn()),
        "5.11.2": board(move(u_turn(), 30, 0, 0.7) + arrow([(100, 164), (24, 164)], W, 10, 30)
                        + arrow([(100, 164), (176, 164)], W, 10, 30)),
        "5.12": service(ico("bus", 90, 94, 112)), "5.13": service(ico("tram", 90, 94, 116)),
        "5.14": service(ico("taxi", 90, 86, 96) + text("TAXI", 90, 146, 17)),
        "5.15": board(text("P", 100, 100, 118, W)),
        "5.15.1": board(text("P", 72, 100, 104, W) + "".join(circle(x, y, 17, W, BLUE, 3) for x, y in ((146, 132), (156, 104), (142, 78)))),
        "5.16.1": zebra(True), "5.16.2": zebra(False),
        "5.17.1": stairs(True, True), "5.17.2": stairs(True, False),
        "5.17.3": stairs(False, True), "5.17.4": stairs(False, False),
        "5.18": board(text("60", 100, 100, 78, W)),
        "5.19.1": dead_end("s"), "5.19.2": dead_end("r"), "5.19.3": dead_end("l"), "5.19.4": dead_end("b"),
        "5.20.1": guide("advance"), "5.20.2": guide("advance-lane"), "5.20.3": scheme(),
        "5.21.1": guide("one"), "5.21.2": guide("many"),
        "5.22": town(W, K, K), "5.23": town(W, K, K, True), "5.24": town(BLUE, W, W), "5.25": town(BLUE, W, W, True),
        "5.26": board(text("Zarafshon", 130, 45, 28, W, 220), 260, 90),
        "5.27": distances(),
        "5.28": board(text("125", 80, 45, 42, W), 160, 90),
        "5.29.1": road_no(False), "5.29.2": road_no(True),
        "5.30.1": truck_way("s"), "5.30.2": truck_way("r"), "5.30.3": truck_way("l"),
        "5.31": detour_scheme(), "5.32.1": detour("s"), "5.32.2": detour("r"), "5.32.3": detour("l"),
        "5.33": plate(text("STOP", 110, 45, 38), 220, 90),
        "5.34.1": carriageway(), "5.34.2": carriageway(True),
        "5.35": reversible("start"), "5.36": board(reversible("end")), "5.37": side_reversible(),
        "5.38": board(living(), 240, 200), "5.40": escape_lane(),
        "5.41": service(ico("camera", 90, 94, 112)),
        # 6. Service
        "6.1": service(rect(76, 48, 28, 92, RED) + rect(44, 80, 92, 28, RED)),
        "6.2": service(ico("bed", 90, 108, 104) + rect(84, 38, 12, 34, RED) + rect(73, 49, 34, 12, RED)),
    }  # fmt: skip
    s["1.11.2"] = tri(mirror(path("M88 160 L88 128 Q88 114 98 106 L112 95", sw=14)
                             + poly([(126, 84), (118, 112), (98, 92)])))  # fmt: skip
    s["1.12.2"] = tri(mirror(path("M92 162 L92 148 Q92 140 100 135 Q112 128 104 118 Q92 110 98 100 L100 97", sw=12)
                             + poly([(106, 74), (116, 102), (86, 98)])))  # fmt: skip

    def finished(code, w=200, h=200):
        return s[code].replace("</svg>", line([(14, h - 14), (w - 14, 14)], RED, 15) + "</svg>")

    s["5.2"], s["5.4"], s["5.6"] = finished("5.1"), finished("5.3"), finished("5.5")
    s["5.10.4"], s["5.36"], s["5.39"] = finished("5.10.1"), finished("5.36"), finished("5.38", 240)

    services = {
        "6.3.1": "gas-station", "6.3.3": "ev-station", "6.4": "wrench", "6.5": "car-wash", "6.6": "phone",
        "6.7": "silverware-fork-knife", "6.8": "water_tap_drinkable", "6.9": "bed", "6.11": "tree_and_bench",
        "6.15": "trash-can", "6.16": "swim", "6.19": "mosque", "6.20": "church",
        "6.22": "train", "6.23": "airplane", "6.25": "information",
    }  # fmt: skip
    for code, icon in services.items():
        s[code] = service(ico(icon, 90, 94, 108))
    s["6.10"] = service(
        poly([(90, 46), (146, 142), (34, 142)]) + poly([(90, 96), (108, 142), (72, 142)], W)
    )
    s["6.12"] = service(text("YPX", 90, 94, 38, K, 116))
    s["6.13"] = service(ico("truck", 90, 74, 92) + text("NAZORAT", 90, 134, 17, K, 116))
    s["6.14"] = service(text("WC", 90, 94, 42, K, 108))
    s["6.18"] = service(text("RADIO", 90, 72, 22, K, 112) + text("102 FM", 90, 118, 22, K, 112))

    # 7. Additional information
    up_down = arrow([(50, 100), (50, 16)], K, 10, 30), arrow([(50, 100), (50, 184)], K, 10, 30)
    s |= {
        "7.1.1": plate(text("300 m", 120, 60, 42)),
        "7.1.2": plate(text("STOP", 120, 40, 28) + text("250 m", 120, 84, 28)),
        "7.1.3": plate(text("100 m", 92, 60, 32, K, 130) + arrow([(170, 60), (224, 60)], K, 11, 32)),
        "7.1.4": plate(text("100 m", 148, 60, 32, K, 130) + arrow([(70, 60), (16, 60)], K, 11, 32)),
        "7.2.1": plate(text("300 m", 120, 60, 32, K, 116) + arrow([(40, 100), (40, 18)], K, 9, 28)
                       + arrow([(200, 100), (200, 18)], K, 9, 28)),
        "7.2.2": plate(arrow([(60, 128), (60, 18)], K, 11, 34) + text("30 m", 60, 164, 26, K, 92), 120, 200),
        "7.2.3": plate(arrow([(50, 20), (50, 180)], K, 11, 34), 100, 200),
        "7.2.4": plate(up_down[0] + up_down[1], 100, 200),
        "7.3.1": plate(arrow([(28, 50), (212, 50)], K, 14, 40), 240, 100),
        "7.3.2": plate(arrow([(212, 50), (28, 50)], K, 14, 40), 240, 100),
        "7.3.3": plate(arrow([(120, 50), (212, 50)], K, 14, 40) + arrow([(120, 50), (28, 50)], K, 14, 40), 240, 100),
        "7.4.1": plate(ico("truck", 120, 58, 104)),
        "7.4.2": plate(rect(56, 28, 100, 48) + line([(154, 70), (188, 70)], K, 8) + circle(106, 82, 17, K, W, 5)),
        "7.4.3": plate(ico("car-side", 120, 58, 122)), "7.4.4": plate(ico("bus-side", 120, 60, 116)),
        "7.4.5": plate(ico("tractor", 120, 58, 96)), "7.4.6": plate(ico("motorcycle", 120, 60, 108)),
        "7.4.7": plate(ico(bike, 120, 60, 104)),
        "7.4.8": plate(rect(76, 24, 70, 50, ORANGE) + rect(150, 38, 26, 36, K, 3) + circle(96, 82, 11) + circle(160, 82, 11)),
        "7.4.9": plate(ico("car-side", 92, 58, 112) + ico("flash", 190, 58, 60)),
        "7.4.10": plate(ico("car-side", 120, 70, 108) + rect(96, 16, 48, 22, K, 3) + text("TAXI", 120, 27, 11, W)),
        "7.5.1": plate(circle(60, 60, 11, RED) + circle(120, 60, 11, RED) + circle(180, 60, 11, RED)),
        "7.5.2": plate(hammers(120, 60, 1.5)),
        "7.5.3": plate(text("Se, Pa, Sh", 120, 60, 30, K, 200)),
        "7.5.4": plate(text("8:00-17:30", 120, 60, 28, K, 208)),
        "7.5.5": plate("".join(circle(x, 36, 9, RED) for x in (80, 120, 160)) + text("8:00-17:30", 120, 84, 24, K, 200)),
        "7.5.6": plate(hammers(120, 36, 0.85) + text("8:00-17:30", 120, 86, 24, K, 200)),
        "7.5.7": plate(text("Se, Pa, Sh", 120, 36, 22, K, 200) + text("8:00-17:30", 120, 84, 24, K, 200)),
        "7.6.1": parking_by_kerb(),
        "7.7": plate(rect(86, 40, 62, 40, K, 5) + rect(100, 28, 32, 12) + rect(148, 50, 14, 22) + rect(72, 46, 14, 26)
                     + line([(56, 104), (184, 16)], RED, 11)),
        "7.8": plate("".join(circle(x, 60, 21, "none", K, 7) + circle(x, 60, 6) for x in (62, 120, 178))),
        "7.9": plate(text("30 min", 120, 60, 38, K, 200)),
        "7.10": plate(ico("car-side", 120, 40, 88) + line([(40, 72), (84, 72)], K, 9) + line([(156, 72), (200, 72)], K, 9)
                      + line([(84, 68), (84, 104), (156, 104), (156, 68)], K, 7)),
        "7.11": plate(ico("truck", 120, 58, 116) + text("10t", 105, 52, 17, W)),
        "7.12": plate(ico("car-side", 112, 50, 82, rot=16) + poly([(16, 72), (96, 72), (140, 104), (16, 104)])),
        "7.13": main_way(), "7.14": plate(arrow([(50, 20), (50, 124)], K, 14, 42), 100, 140),
        "7.15": plate(ico("glasses", 120, 62, 118)),
        "7.16": plate(ico("wet", 120, 60, 88)),
        "7.17": plate(ico("wheelchair", 120, 60, 92)),
        "7.18": plate(ico("wheelchair", 120, 60, 92) + line([(66, 106), (174, 14)], RED, 12)),
        "7.19": plate(ico("camera", 120, 58, 96)),
        "7.21": plate(ico("tow-truck", 78, 62, 92) + ico("car-side", 178, 48, 76, rot=-18)),
        "7.22.3": obstacle(),
    }  # fmt: skip
    return s


def import_file(signs: dict[str, str]) -> dict:
    texts = json.loads((HERE / "texts.json").read_text(encoding="utf-8"))
    codes = {t["code"] for t in texts}
    if codes != set(signs) | UNKNOWN or UNKNOWN & set(signs):
        raise SystemExit(f"Texts and drawings differ: {sorted(codes ^ (set(signs) | UNKNOWN))}")
    drawn = [t for t in texts if t["code"] in signs]
    media = []
    for t in drawn:
        data = signs[t["code"]].encode()
        media.append(
            {
                "key": f"sign/{t['code']}",
                "kind": "svg",
                "file": f"signs/assets/{t['code']}.svg",
                "sha256": hashlib.sha256(data).hexdigest(),
                "bytes": len(data),
                "license": LICENCE,
                "alt": {lang: f"{t['code']}. {name}" for lang, name in t["name"].items()},
            }
        )
    return {
        "format": "pravago-content-import/1",
        "licenses": [{"code": LICENCE, "allows_commercial_use": True, "allows_modification": True}],
        "source": {
            "kind": "in_house",
            "name": "PravaGO: YHQ 1-ilova belgilari",
            "license": LICENCE,
            "agreement_ref": "docs/ROAD_SIGNS.md",
        },
        "media": media,
        "signs": [
            {k: t[k] for k in ("code", "group", "name", "description")}
            | {"media": f"sign/{t['code']}"}
            for t in drawn
        ],
    }


def main() -> None:
    out = HERE / "assets"
    out.mkdir(exist_ok=True)
    signs = build()
    data = import_file(signs)
    for old in out.glob("*.svg"):
        old.unlink()
    for code, body in signs.items():
        (out / f"{code}.svg").write_bytes(body.encode())
    (HERE / "signs.json").write_text(
        json.dumps(data, ensure_ascii=False, indent=1) + "\n", encoding="utf-8"
    )
    print(f"{len(signs)} signs drawn, {len(UNKNOWN)} without a reliable picture")


if __name__ == "__main__":
    main()
