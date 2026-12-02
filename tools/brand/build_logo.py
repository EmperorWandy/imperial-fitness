"""Build Imperial Fitness logo SVGs (text converted to outlines)."""
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
import sys

SRC = "/usr/share/fonts/truetype/google-fonts/ofl/montserrat/Montserrat[wght].ttf"
GOLD, PURPLE = "#D4A017", "#4B2A7B"
OUT = sys.argv[1]

def font(wght):
    f = TTFont(SRC)
    return instantiateVariableFont(f, {"wght": wght})

def text_path(f, s, size, cx, baseline, tracking=0.0):
    """Return (svg path d, width) for string s centred at cx."""
    gs, cmap, hmtx = f.getGlyphSet(), f.getBestCmap(), f["hmtx"]
    upm = f["head"].unitsPerEm
    sc = size / upm
    names = [cmap[ord(c)] for c in s]
    advs = [hmtx[n][0] * sc + tracking * size for n in names]
    width = sum(advs) - tracking * size
    x = cx - width / 2
    pen = SVGPathPen(gs)
    for n, a in zip(names, advs):
        tp = TransformPen(pen, (sc, 0, 0, -sc, x, baseline))
        gs[n].draw(tp)
        x += a
    return pen.getCommands(), width

# Crown symbol drawn in a 1000 x 1000 box, leaning right (like the approved sketch).
CROWN_BODY = (
    "M 92 262 "          # left point (under ball)
    "L 372 474 "         # first valley
    "L 512 210 "         # middle point
    "L 640 456 "         # second valley
    "L 888 128 "         # right point (tallest, leaning out)
    "L 832 640 "         # right edge down to band
    "L 832 760 Q 832 780 812 780 "
    "L 172 780 Q 152 780 152 760 "
    "L 152 640 Z"
)
BALLS = [(88, 236, 30), (512, 184, 30), (896, 104, 30)]
PULSE = ("M 152 655 L 418 655 L 446 610 L 476 700 L 518 548 L 560 742 "
         "L 594 610 L 620 655 L 832 655")

def crown(transform="", line_color=PURPLE, gold=GOLD):
    balls = "".join(f'<circle cx="{x}" cy="{y}" r="{r}" fill="{gold}"/>' for x, y, r in BALLS)
    return (f'<g transform="{transform}">'
            f'<path d="{CROWN_BODY}" fill="{gold}" stroke="{gold}" stroke-width="10" stroke-linejoin="round"/>'
            f'{balls}'
            f'<path d="{PULSE}" fill="none" stroke="{line_color}" stroke-width="26" '
            f'stroke-linecap="round" stroke-linejoin="round"/></g>')

def svg(w, h, body, bg=None):
    rect = f'<rect width="{w}" height="{h}" fill="{bg}"/>' if bg else ""
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" width="{w}" height="{h}">'
            f'{rect}{body}</svg>\n')

bold, medium = font(800), font(600)

# 1. Symbol only
open(f"{OUT}/imperial-fitness-symbol.svg", "w").write(svg(1000, 1000, crown("translate(0,60)")))

# 2. Full logo, stacked
name_d, name_w = text_path(bold, "IMPERIAL FITNESS", 120, 800, 690, tracking=0.06)
tag_d, _ = text_path(medium, "Measure. Move. Master.", 58, 800, 790, tracking=0.08)
body = (crown("translate(500,40) scale(0.6)") +
        f'<path d="{name_d}" fill="{PURPLE}"/><path d="{tag_d}" fill="{GOLD}"/>')
open(f"{OUT}/imperial-fitness-logo.svg", "w").write(svg(1600, 900, body, "#FFFFFF"))

# 3. Full logo, horizontal (for headers and banners)
n2, nw = text_path(bold, "IMPERIAL FITNESS", 110, 0, 0, tracking=0.06)
body = (crown("translate(40,20) scale(0.44)") +
        f'<g transform="translate({560 + nw/2},245)"><path d="{n2}" fill="{PURPLE}"/></g>')
t2, tw = text_path(medium, "Measure. Move. Master.", 54, 0, 0, tracking=0.08)
body += f'<g transform="translate({560 + tw/2},340)"><path d="{t2}" fill="{GOLD}"/></g>'
open(f"{OUT}/imperial-fitness-logo-horizontal.svg", "w").write(svg(int(600 + max(nw, tw)), 480, body, "#FFFFFF"))

# 4. Android app icon: gold crown on purple rounded square
icon = (f'<rect width="1024" height="1024" rx="220" fill="{PURPLE}"/>' +
        crown("translate(152,200) scale(0.72)", line_color=PURPLE))
open(f"{OUT}/imperial-fitness-app-icon.svg", "w").write(svg(1024, 1024, icon))

# 5. One-colour versions (black, white on black)
open(f"{OUT}/imperial-fitness-symbol-black.svg", "w").write(
    svg(1000, 1000, crown("translate(0,60)", line_color="#FFFFFF", gold="#000000"), "#FFFFFF"))
open(f"{OUT}/imperial-fitness-symbol-white.svg", "w").write(
    svg(1000, 1000, crown("translate(0,60)", line_color="#000000", gold="#FFFFFF"), "#000000"))
print("built")
