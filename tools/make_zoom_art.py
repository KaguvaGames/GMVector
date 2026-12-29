"""Draws the four posters of the demo's endless zoom: python tools/make_zoom_art.py

Every poster has a hole of 32 x 18 units at the same place (a window, a painting, a TV), and the next poster is in it, 40 times
larger. The last one shows the first. All shapes are made here by hand: no pictures, no fonts.
"""
import math, os, random

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "source", "GMVector_gml", "datafiles", "vectorart_demo")
X, Y, W, H = 741.0, 321.75, 32.0, 18.0     # the hole. Its fixed point is (760, 330): scr_va_zoom has the same numbers
CX, CY = X + W / 2, Y + H / 2


class Art:
    def __init__(self, seed):
        self.defs, self.body, self.n = [], [], 0
        self.r = random.Random(seed)

    def add(self, text):
        self.body.append(text)

    def lin(self, *stops, x1=0, y1=0, x2=0, y2=1):
        self.n += 1
        s = "".join(f'<stop offset="{o}" stop-color="{c}" stop-opacity="{a}"/>' for o, c, a in [(t + (1,))[:3] for t in stops])
        self.defs.append(f'<linearGradient id="g{self.n}" x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}">{s}</linearGradient>')
        return f"url(#g{self.n})"

    def rad(self, *stops, cx=0.5, cy=0.5, r=0.5):
        self.n += 1
        s = "".join(f'<stop offset="{o}" stop-color="{c}" stop-opacity="{a}"/>' for o, c, a in [(t + (1,))[:3] for t in stops])
        self.defs.append(f'<radialGradient id="g{self.n}" cx="{cx}" cy="{cy}" r="{r}">{s}</radialGradient>')
        return f"url(#g{self.n})"

    def rect(self, x, y, w, h, fill, r=0, more=""):
        self.add(f'<rect x="{x:.2f}" y="{y:.2f}" width="{w:.2f}" height="{h:.2f}" rx="{r}" fill="{fill}" {more}/>')

    def circle(self, x, y, r, fill, more=""):
        self.add(f'<circle cx="{x:.2f}" cy="{y:.2f}" r="{r:.2f}" fill="{fill}" {more}/>')

    def oval(self, x, y, rx, ry, fill, more=""):
        self.add(f'<ellipse cx="{x:.2f}" cy="{y:.2f}" rx="{rx:.2f}" ry="{ry:.2f}" fill="{fill}" {more}/>')

    def path(self, d, fill="none", more=""):
        self.add(f'<path d="{d}" fill="{fill}" {more}/>')

    def line(self, d, colour, width, more=""):
        self.add(f'<path d="{d}" fill="none" stroke="{colour}" stroke-width="{width}" stroke-linecap="round" stroke-linejoin="round" {more}/>')

    def open(self, name="", more=""):
        self.add(f'<g {f"id={chr(34)}{name}{chr(34)}" if name else ""} {more}>')

    def close(self):
        self.add("</g>")

    def hole(self, colour):
        """what is seen for a moment while the next poster is smaller than a few pixels"""
        self.rect(X - 0.3, Y - 0.3, W + 0.6, H + 0.6, colour)

    def save(self, name):
        text = ('<svg xmlns="http://www.w3.org/2000/svg" width="1280" height="720" viewBox="0 0 1280 720"><defs>' + "".join(self.defs)
                + '</defs><g id="all">\n' + "\n".join(self.body) + "\n</g></svg>\n")
        with open(os.path.join(OUT, name), "w", newline="\n", encoding="utf-8") as f:
            f.write(text)
        print(name, len(text) // 1024, "KB")


def space():
    a = Art(4)
    a.rect(-40, -40, 1360, 800, a.lin((0, "#070b24"), (0.55, "#1b1f57"), (1, "#4a2a73")))
    a.oval(980, 520, 620, 260, a.rad((0, "#c2478f", 0.42), (1, "#c2478f", 0)), 'transform="rotate(-18 980 520)"')
    a.oval(420, 190, 560, 200, a.rad((0, "#2f8fc9", 0.35), (1, "#2f8fc9", 0)), 'transform="rotate(-14 420 190)"')
    for i in range(3):
        a.open(f"stars{i}")
        for _ in range(75):
            a.circle(a.r.uniform(0, 1280), a.r.uniform(0, 720), a.r.choice([0.8, 1, 1.3, 1.9]), a.r.choice(["#fff", "#cfe6ff", "#ffe9c9"]), f'opacity="{a.r.uniform(0.4, 1):.2f}"')
        for _ in range(4):
            x, y, s = a.r.uniform(60, 1220), a.r.uniform(40, 420), a.r.uniform(6, 13)
            a.path(f"M{x} {y - s}Q{x} {y} {x + s} {y}Q{x} {y} {x} {y + s}Q{x} {y} {x - s} {y}Q{x} {y} {x} {y - s}Z", "#fff")
        a.close()
    # a moon and a planet with a ring
    a.circle(1090, 140, 118, a.rad((0.5, "#ffe9c4", 0.35), (1, "#ffe9c4", 0)))
    a.circle(1090, 140, 72, a.lin((0, "#fff3d6"), (1, "#d9a98a"), x2=1))
    for x, y, r in [(1066, 116, 15), (1112, 160, 21), (1070, 168, 9), (1122, 110, 8), (1095, 132, 6)]:
        a.circle(x, y, r, "#cf9f86", 'opacity="0.55"'); a.circle(x + 1.5, y + 1.5, r * 0.82, "#e7bd9d", 'opacity="0.7"')
    a.open("ringed", 'transform="rotate(-20 250 170)"')
    a.path("M130 170A120 26 0 0 1 370 170", "none", 'stroke="#f5b36a" stroke-width="13" opacity="0.75"')
    a.circle(250, 170, 58, a.lin((0, "#ffb98a"), (0.5, "#f2719a"), (1, "#8a3f9c")))
    for k, c in [(-24, "#ffd2a8"), (-6, "#ff9db0"), (14, "#d8609f")]:
        w = math.sqrt(58 * 58 - k * k); a.path(f"M{250 - w:.1f} {170 + k}Q250 {180 + k} {250 + w:.1f} {170 + k}L{250 + w * 0.985:.1f} {176 + k}Q250 {188 + k} {250 - w * 0.985:.1f} {176 + k}Z", c, 'opacity="0.6"')
    a.path("M130 170A120 26 0 0 0 370 170", "none", 'stroke="#ffd08a" stroke-width="13"')
    a.path("M142 171A108 21 0 0 0 358 171", "none", 'stroke="#c9774f" stroke-width="2.5"')
    a.close()
    # the home planet
    a.circle(330, 930, 505, a.rad((0.86, "#6fd6ff", 0.55), (1, "#6fd6ff", 0)))
    a.circle(330, 930, 440, a.lin((0, "#5fd0f2"), (0.35, "#2587c9"), (0.7, "#173a86")))
    a.defs.append('<clipPath id="ball"><circle cx="330" cy="930" r="440"/></clipPath>')
    a.open("", 'clip-path="url(#ball)"')
    land = a.lin((0, "#8fe08a"), (0.6, "#2f9c74"))
    a.path("M60 610Q120 560 190 545Q230 520 262 548Q300 560 282 596Q250 612 262 640Q236 690 180 680Q150 712 108 690Q60 670 60 610Z", land)
    a.path("M360 512Q430 490 500 524Q560 540 604 590Q640 640 600 668Q560 660 540 690Q480 720 452 676Q400 660 420 620Q380 590 392 560Q350 540 360 512Z", land)
    a.path("M300 700Q340 676 366 706Q372 740 330 740Q296 730 300 700Z", land)
    a.path("M430 545Q480 540 520 570Q500 590 460 580Z", "#d8f3a0", 'opacity="0.55"')
    a.open("clouds")
    for x, y, w in [(140, 640, 150), (330, 580, 190), (520, 630, 130), (250, 520, 90), (440, 700, 160), (620, 700, 90)]:
        a.path(f"M{x - w / 2} {y}q0 -14 18 -14q8 -18 30 -12q14 -14 32 -2q22 -6 26 12q20 0 {w - 120} 8q14 4 8 8Z", "#fff", 'opacity="0.82"')
    a.close(); a.close()
    # the station: its window is the hole
    a.open("station")
    for s in (-1, 1):
        for k in range(3):
            x = CX + s * (112 + k * 74) - 34
            a.rect(x, CY - 62, 68, 124, a.lin((0, "#2b4fb0"), (1, "#152a6b"), x2=1), 3, 'stroke="#c9d8ff" stroke-width="2.4"')
            for q in range(1, 3): a.line(f"M{x + q * 22.7:.1f} {CY - 61}v122", "#7f9be8", 1)
            for q in range(1, 6): a.line(f"M{x + 1} {CY - 62 + q * 20.7:.1f}h66", "#7f9be8", 1)
            a.path(f"M{x + 4} {CY - 58}h26l-20 50h-6Z", "#fff", 'opacity="0.16"')
        a.rect(CX + s * 68 - 24, CY - 5, 48, 10, "#aab4cc"); a.rect(CX + s * 144 - 4, CY - 4, 8, 8, "#e6ebf7"); a.rect(CX + s * 218 - 4, CY - 4, 8, 8, "#e6ebf7")
    a.rect(CX - 13, CY - 118, 26, 80, "#8b96b3"); a.rect(CX - 24, CY - 98, 48, 34, a.lin((0, "#f7f9ff"), (1, "#a9b4cf")), 7)
    a.line(f"M{CX} {CY - 118}v-26", "#c8d0e4", 3); a.path(f"M{CX - 26} {CY - 162}Q{CX} {CY - 128} {CX + 26} {CY - 162}Z", "#e9eefb"); a.circle(CX, CY - 166, 4, "#ff6b5e")
    a.rect(CX - 13, CY + 38, 26, 60, "#8b96b3"); a.path(f"M{CX - 30} {CY + 92}h60l-10 34h-40Z", "#d9dfee"); a.path(f"M{CX - 20} {CY + 126}h40l-4 8h-32Z", "#59627d")
    a.rect(CX - 66, CY - 43, 132, 86, a.lin((0, "#ffffff"), (0.45, "#dfe5f4"), (1, "#8f9bbb")), 30, 'stroke="#5a6484" stroke-width="1.2"')
    for x in (-46, 46): a.line(f"M{CX + x} {CY - 41}q{5 if x > 0 else -5} 41 0 82", "#9ca7c4", 1)
    a.rect(CX - 40, CY - 34, 24, 5, "#ff7a4d", 1.5); a.rect(CX - 14, CY - 34, 8, 5, "#ffd166", 1.5)
    for k in range(9): a.circle(CX - 40 + k * 10, CY + 33, 0.9, "#6d7899")
    for k in range(4): a.rect(CX + 16 + k * 6, CY - 34, 4, 5, ["#59c3ff", "#59c3ff", "#7be3a0", "#c5cee4"][k], 1)
    a.rect(CX - 24, CY - 17, 48, 34, "#69749a", 7); a.rect(CX - 22.5, CY - 15.5, 45, 31, a.lin((0, "#f4f7ff"), (1, "#b6c0da")), 6)
    for x in range(-2, 3):
        for y in (-12.6, 12.6): a.circle(CX + x * 9, CY + y, 0.75, "#7884a8"); a.line(f"M{CX + x * 9 - 0.45} {CY + y}h0.9", "#404a6b", 0.16)
    for y in (-5, 5):
        for x in (-19.6, 19.6): a.circle(CX + x, CY + y, 0.75, "#7884a8")
    a.rect(X - 1.4, Y - 1.4, W + 2.8, H + 2.8, "#2b3352", 2.2)
    a.rect(X - 0.7, Y - 0.7, W + 1.4, H + 1.4, "#ffcf7d", 1.2)
    a.hole("#f3b26a"); a.close()
    # an astronaut on a line
    a.open("astronaut")
    a.line("M823 352Q880 470 940 430Q985 405 1004 470", "#e8edf9", 2)
    a.open("", 'transform="rotate(14 1020 505)"')
    a.rect(988, 484, 64, 62, "#aeb8d3", 12)
    a.rect(996, 540, 21, 46, "#f3f6ff", 9); a.rect(1024, 540, 21, 46, "#e2e8f7", 9); a.rect(994, 574, 25, 13, "#ff8a5c", 5); a.rect(1022, 574, 25, 13, "#ff8a5c", 5)
    a.line("M1000 510Q972 500 966 470", "#eef2fd", 17); a.line("M1042 510Q1066 530 1080 512", "#dfe6f6", 17); a.circle(965, 465, 9.5, "#ff8a5c"); a.circle(1083, 508, 9.5, "#ff8a5c")
    a.rect(994, 494, 54, 54, a.lin((0, "#ffffff"), (1, "#d3dbee")), 13); a.rect(1008, 518, 26, 15, "#5a6b9c", 3); a.circle(1014, 525, 2.4, "#7be3a0"); a.circle(1021, 525, 2.4, "#ffd166"); a.circle(1028, 525, 2.4, "#ff6b5e")
    a.circle(1021, 470, 30, a.lin((0, "#ffffff"), (1, "#cfd8ec"))); a.rect(1000, 453, 43, 34, a.lin((0, "#3a57a8"), (0.6, "#17244f"), x2=1), 15); a.path("M1007 463q6 -8 16 -7q-9 3 -12 12Z", "#fff", 'opacity="0.8"')
    a.close(); a.close()
    a.save("zoom_space.svg")


def room():
    a = Art(8)
    a.rect(-40, -40, 1360, 800, a.lin((0, "#1f5a63"), (1, "#2f7d7c")))
    for k in range(0, 1400, 46): a.line(f"M{k - 30} -40v620", "#2a6c72", 2)
    for y in range(20, 560, 62):
        for x in range(0, 1300, 92):
            u = x + (46 if (y // 62) % 2 else 0) - 7; a.path(f"M{u} {y}q9 -13 18 0q-9 13 -18 0Z", "#3d9089", 'opacity="0.5"')
    a.oval(1010, 260, 430, 330, a.rad((0, "#ffd98a", 0.55), (1, "#ffd98a", 0)))
    a.rect(-40, 556, 1360, 220, a.lin((0, "#a8623c"), (1, "#6d3a2b"))); a.rect(-40, 540, 1360, 18, "#f4e3c5"); a.rect(-40, 556, 1360, 3, "#c9a87c")
    for y, o in [(590, 0), (632, 90), (682, 30)]:
        a.line(f"M-40 {y}H1320", "#7f4730", 2)
        for x in range(-40, 1320, 180): a.line(f"M{x + o} {y}v{42 if y < 632 else 50}", "#7f4730", 2)
    a.oval(620, 662, 440, 52, "#e8d6b5"); a.oval(620, 660, 405, 44, "#c8504a"); a.oval(620, 658, 330, 33, "#e8d6b5"); a.oval(620, 657, 300, 28, "#d96a4c")
    # the window with the night
    a.rect(60, 90, 200, 290, "#f7ead0", 6); a.rect(74, 104, 172, 262, a.lin((0, "#1b2659"), (1, "#5a4a8f"))); a.circle(196, 160, 20, "#fff2c9")
    for x, y in [(100, 130), (130, 190), (160, 125), (112, 250), (220, 230), (90, 320)]: a.circle(x, y, 1.6, "#fff")
    a.path("M74 366V318l24 -26 22 26V300h30v24l26 -34 24 34h46V366Z", "#241f4d"); a.rect(156, 104, 7, 262, "#f7ead0"); a.rect(74, 228, 172, 7, "#f7ead0")
    a.path("M40 78h54q10 160 -22 318h-32Z", "#e07a5f"); a.path("M280 78h-54q-10 160 22 318h32Z", "#e07a5f"); a.line("M30 78H290", "#8a5a3c", 8)
    for x in (52, 64, 76): a.line(f"M{x} 84q4 150 -14 306", "#c5614a", 2)
    for x in (244, 256, 268): a.line(f"M{x} 84q-4 150 14 306", "#c5614a", 2)
    # the gallery: small and large frames around the hole
    def frame(x, y, w, h, colour, inside):
        a.rect(x + 4, y + 6, w, h, "#0f3a42", 3, 'opacity="0.45"'); a.rect(x, y, w, h, colour, 3); a.rect(x + 7, y + 7, w - 14, h - 14, "#fbf3e2"); a.open("", f'transform="translate({x + 12} {y + 12})"'); inside(w - 24, h - 24); a.close()
    def tree(w, h):
        a.rect(0, 0, w, h, "#bfe3d6"); a.rect(0, h * 0.75, w, h * 0.25, "#6fae7f"); a.rect(w / 2 - 4, h * 0.45, 8, h * 0.38, "#7a4b35"); a.circle(w / 2, h * 0.36, h * 0.27, "#2f8f6b"); a.circle(w / 2 - 14, h * 0.44, h * 0.17, "#3da57c")
    def cat(w, h):
        a.rect(0, 0, w, h, "#f3c969"); a.circle(w / 2, h * 0.58, h * 0.3, "#3b3350"); a.path(f"M{w / 2 - 26} {h * 0.5}l2 -30 20 14ZM{w / 2 + 26} {h * 0.5}l-2 -30 -20 14Z", "#3b3350")
        for s in (-1, 1): a.oval(w / 2 + s * 11, h * 0.55, 5, 6.5, "#d9f26b"); a.oval(w / 2 + s * 11, h * 0.55, 1.6, 5.5, "#1b1626")
    def wave(w, h):
        a.rect(0, 0, w, h, "#f6d9b0"); a.circle(w * 0.7, h * 0.35, h * 0.2, "#e0604a")
        for k, c in enumerate(["#69b7c6", "#3a8ba8", "#235f86"]): y = h * (0.55 + 0.14 * k); a.path(f"M0 {y}q{w / 8} -12 {w / 4} 0t{w / 4} 0t{w / 4} 0t{w / 4} 0V{h}H0Z", c)
    def shapes(w, h):
        a.rect(0, 0, w, h, "#fbf3e2"); a.circle(w * 0.35, h * 0.4, h * 0.22, "#e0604a"); a.path(f"M{w * 0.45} {h * 0.85}l{w * 0.22} -{h * 0.5} {w * 0.22} {h * 0.5}Z", "#2f7d8c"); a.rect(w * 0.15, h * 0.65, w * 0.3, h * 0.12, "#f3c969")
    frame(560, 70, 150, 190, "#5b3428", tree); frame(728, 96, 190, 138, "#d9a441", wave); frame(548, 288, 132, 132, "#d9a441", cat); frame(826, 262, 118, 150, "#5b3428", shapes)
    frame(700, 384, 112, 92, "#7d3f36", lambda w, h: (a.rect(0, 0, w, h, "#38507d"), a.path(f"M0 {h}l{w * .3} -{h * .6} {w * .2} {h * .3} {w * .2} -{h * .45} {w * .3} {h * .75}Z", "#e8edf8"), a.circle(w * .8, h * .22, 6, "#ffd98a")))
    # the hole: a very small painting with a golden frame, its name, and an ant that looks at it
    a.line(f"M{CX - 9} {Y - 5}L{CX} {Y - 16}L{CX + 9} {Y - 5}", "#cbb58a", 0.7); a.circle(CX, Y - 16, 1.5, "#e6e6ee"); a.circle(CX - 0.4, Y - 16.4, 0.5, "#fff")
    a.rect(X - 6.5, Y - 5, W + 14, H + 13, "#0f3a42", 1, 'opacity="0.4"')
    a.rect(X - 6.5, Y - 6.5, W + 13, H + 13, a.lin((0, "#ffe08a"), (0.5, "#c98a2b"), (1, "#f3c55e"), x2=1), 1.2); a.rect(X - 4.6, Y - 4.6, W + 9.2, H + 9.2, "none", 0.6, 'stroke="#8d5a17" stroke-width="0.5"')
    for k in range(18): a.circle(X - 4 + k * 2.35, Y - 3.4, 0.55, "#fff0b8"); a.circle(X - 4 + k * 2.35, Y + H + 3.4, 0.55, "#8d5a17")
    for k in range(9): a.circle(X - 3.4, Y - 0.6 + k * 2.4, 0.55, "#fff0b8"); a.circle(X + W + 3.4, Y - 0.6 + k * 2.4, 0.55, "#8d5a17")
    for x, y in [(X - 5.3, Y - 5.3), (X + W + 5.3, Y - 5.3), (X - 5.3, Y + H + 5.3), (X + W + 5.3, Y + H + 5.3)]: a.circle(x, y, 1.5, "#fff0b8"); a.circle(x, y, 0.8, "#b87a22")
    a.rect(X - 1.6, Y - 1.6, W + 3.2, H + 3.2, "#5a3410"); a.rect(X - 0.8, Y - 0.8, W + 1.6, H + 1.6, "#fff4d8")
    a.rect(CX - 6, Y + H + 8.6, 12, 3.4, "#f3d489", 0.5); a.line(f"M{CX - 4} {Y + H + 10.3}h8", "#8d5a17", 0.5)
    a.open("ant"); u, v = X - 13, Y + 10
    for k, r in [(0, 0.8), (1.5, 0.55), (2.8, 0.7)]: a.circle(u + k, v - k * 0.25, r, "#2b1712")
    for k in (0.9, 1.5, 2.1): a.line(f"M{u + k} {v - 0.3}l-0.5 1.7M{u + k} {v - 0.3}l0.3 -1.8", "#2b1712", 0.16)
    a.line(f"M{u + 3.2} {v - 1}l0.9 -0.9M{u + 3.3} {v - 0.8}l1.2 -0.3", "#2b1712", 0.14); a.close()
    a.hole("#f08a5c")
    # lamp, sofa with the cat, plant, shelf
    a.line("M1010 640V300", "#3a2a2f", 8); a.oval(1010, 644, 52, 9, "#3a2a2f"); a.path("M962 302l22 -92h52l22 92Z", a.lin((0, "#fff0c2"), (1, "#ffc861"))); a.oval(1010, 302, 48, 7, "#fff8df")
    a.path("M958 306L820 640H1200L1062 306Z", a.lin((0, "#ffe6a3", 0.34), (1, "#ffe6a3", 0)))
    a.rect(330, 450, 460, 150, "#c9503f", 34); a.rect(300, 486, 74, 136, "#b04233", 26); a.rect(746, 486, 74, 136, "#b04233", 26); a.rect(362, 538, 196, 62, "#dd6a52", 16); a.rect(562, 538, 196, 62, "#dd6a52", 16); a.rect(340, 596, 440, 26, "#97362b", 8)
    for x in (326, 774): a.rect(x, 618, 14, 26, "#4a2a22", 3)
    a.rect(384, 486, 70, 62, "#f3c969", 12, 'transform="rotate(-9 419 517)"'); a.path("M398 500l14 14 14 -16 14 14", "none", 'stroke="#c98a2b" stroke-width="4"')
    a.open("tail"); a.line("M700 532Q742 530 738 492Q734 470 748 462", "#f2a24b", 13); a.close()
    a.oval(660, 520, 46, 30, "#f2a24b"); a.path("M630 528Q612 470 640 448Q672 440 680 476L684 524Z", "#f2a24b"); a.circle(646, 440, 25, "#f5ab57"); a.path("M625 428l-2 -26 19 11ZM668 428l3 -26 -20 11Z", "#f5ab57"); a.path("M628 424l0 -13 9 6ZM664 424l1 -13 -10 6Z", "#f7c9a0")
    for d in ("M640 424v8", "M648 422v9", "M656 424v8", "M690 504q10 -8 8 -20", "M676 498q8 -8 6 -18"): a.line(d, "#c9742d", 4)
    a.line("M634 548h22M664 548h22", "#f5ab57", 11)
    a.path("M1120 560h104l-14 88h-76Z", "#e8b04b"); a.rect(1112, 548, 120, 20, "#f3c969", 4)
    for ang, l in [(-62, 150), (-38, 190), (-14, 215), (12, 205), (36, 180), (60, 140)]:
        x2, y2 = 1172 + l * math.sin(math.radians(ang)), 552 - l * math.cos(math.radians(ang)); mx, my = (1172 + x2) / 2, (552 + y2) / 2; nx, ny = math.cos(math.radians(ang)) * 24, math.sin(math.radians(ang)) * 24
        a.path(f"M1172 552Q{mx + nx:.1f} {my + ny:.1f} {x2:.1f} {y2:.1f}Q{mx - nx:.1f} {my - ny:.1f} 1172 552Z", a.r.choice(["#3da36f", "#2f8a5f", "#54b87f"])); a.line(f"M1172 552L{x2:.1f} {y2:.1f}", "#1f6b4a", 2)
    a.rect(1000, 130, 240, 12, "#7d4a33", 3); x = 1012
    while x < 1150:
        w, h = a.r.choice([12, 15, 18, 22]), a.r.uniform(52, 82); a.rect(x, 130 - h, w - 2, h, a.r.choice(["#e07a5f", "#f3c969", "#3d8b9c", "#f4e3c5", "#7a5296", "#d4574a"]), 1.5); a.rect(x + 2, 130 - h + 9, w - 6, 3, "#fff", 0, 'opacity="0.5"'); x += w
    a.circle(1194, 100, 29, "#5fb0d8"); a.path("M1172 92q14 -16 24 -8q4 10 -8 14q-10 10 -16 -6ZM1198 112q12 -10 20 -2q-6 12 -16 12Z", "#7bdc9a"); a.path("M1186 128h16l4 4h-24Z", "#5b3428")
    a.save("zoom_room.svg")


def lake():
    a = Art(15)
    a.rect(-40, -40, 1360, 520, a.lin((0, "#2b2a63"), (0.4, "#a34a86"), (0.72, "#ff8c6b"), (1, "#ffd08a")))
    a.circle(420, 330, 210, a.rad((0, "#fff0b8", 0.75), (1, "#ffb36b", 0))); a.circle(420, 330, 62, "#fff3cf")
    for _ in range(40): a.circle(a.r.uniform(0, 1280), a.r.uniform(0, 150), a.r.choice([0.8, 1.2]), "#fff", f'opacity="{a.r.uniform(0.3, 0.9):.2f}"')
    for i, (x, y, s, o) in enumerate([(180, 150, 1.5, 0.75), (640, 110, 1.1, 0.6), (1040, 190, 1.7, 0.7)]):
        a.open(f"cloud{i}"); a.path(f"M{x} {y}q0 -{16 * s} {22 * s} -{16 * s}q{10 * s} -{24 * s} {38 * s} -{15 * s}q{20 * s} -{16 * s} {40 * s} 2q{34 * s} -{6 * s} {36 * s} {16 * s}q{24 * s} 0 {22 * s} {13 * s}Z", "#ffd7c2", f'opacity="{o}"'); a.close()
    def ridge(base, high, step, colour, seed, snow=None):
        r = random.Random(seed); pts = []; x = -60
        while x < 1360: pts.append((x, base - high * r.uniform(0.35, 1))); x += step * r.uniform(0.7, 1.3); pts.append((x, base - high * r.uniform(0, 0.3))); x += step * r.uniform(0.6, 1.1)
        a.path(f"M-60 {base + 60}" + "".join(f"L{x:.0f} {y:.0f}" for x, y in pts) + f"L1400 {base + 60}Z", colour)
        for k in range(0, len(pts) - 1, 2):
            x, y = pts[k]; x2, y2 = pts[k + 1]; a.path(f"M{x:.0f} {y:.0f}L{x2:.0f} {y2:.0f}L{x + 12:.0f} {base + 60}Z", "#000", 'opacity="0.13"')
            if snow and base - y > high * 0.6:
                xl, yl = pts[k - 1] if k else (x - step, base); f = 0.26
                a.path(f"M{x:.0f} {y:.0f}L{x + (x2 - x) * f:.0f} {y + (y2 - y) * f:.0f}l-9 -8 -10 13 -9 -10 -9 7L{x + (xl - x) * f:.0f} {y + (yl - y) * f:.0f}Z", snow)
    ridge(420, 250, 95, "#8d5596", 3, "#ffe3d6"); ridge(436, 170, 80, "#63407f", 11); ridge(446, 84, 60, "#432f66", 21)
    # the lake
    a.rect(-40, 440, 1360, 330, a.lin((0, "#ffb27a"), (0.25, "#c8658c"), (1, "#2c2659")))
    a.path("M360 440h120l70 200h-260Z", a.lin((0, "#fff3cf", 0.8), (1, "#fff3cf", 0)))
    for i in range(3):
        a.open(f"ripples{i}")
        for _ in range(26):
            y = 446 + (a.r.random() ** 1.5) * 250; w = 20 + (y - 440) * a.r.uniform(0.15, 0.5); x = a.r.uniform(-20, 1240); a.line(f"M{x:.0f} {y:.0f}h{w:.0f}", a.r.choice(["#ffe0b5", "#ffc6a0", "#e58aa0"]), 1 + (y - 440) / 130, f'opacity="{a.r.uniform(0.25, 0.7):.2f}"')
        a.close()
    a.open("boat"); a.path("M236 540h104q-10 28 -30 28h-46q-20 0 -28 -28Z", "#5b2c3f"); a.rect(234, 535, 108, 7, "#f4e3c5", 3); a.line("M290 536V430", "#f4e3c5", 5); a.path("M296 434Q352 480 346 526H296Z", "#fff1dc"); a.path("M284 446Q246 490 244 526H284Z", "#e8604c"); a.close()
    # the shore, with the cabin whose window is the hole
    a.path("M560 520Q600 440 700 408Q780 384 900 398Q1080 380 1330 420V770H700Q640 640 560 520Z", a.lin((0, "#3f6b56"), (1, "#1d3340"))); a.path("M600 512Q700 440 830 432Q1000 420 1330 462V500Q1000 450 840 462Q700 470 620 540Z", "#5b8f62", 'opacity="0.7"')
    def pine(x, y, h, c):
        a.rect(x - h * 0.03, y - h * 0.1, h * 0.06, h * 0.13, "#3a2430")
        for k in range(4): t = y - h * (0.08 + k * 0.22); w = h * (0.25 - k * 0.048); a.path(f"M{x - w:.1f} {t:.1f}Q{x:.1f} {t + h * 0.045:.1f} {x + w:.1f} {t:.1f}L{x:.1f} {t - h * 0.34:.1f}Z", c); a.path(f"M{x:.1f} {t - h * 0.34:.1f}L{x + w:.1f} {t:.1f}Q{x + w / 2:.1f} {t + h * 0.03:.1f} {x:.1f} {t + h * 0.02:.1f}Z", "#000", 'opacity="0.16"')
    for x, y, h in [(620, 470, 90), (655, 446, 130), (884, 420, 190), (930, 432, 150), (985, 420, 210), (1050, 434, 170), (1110, 426, 230), (1180, 440, 190), (1240, 430, 250)]: pine(x, y, h, a.r.choice(["#2c5a4e", "#24504a", "#356a55"]))
    a.open("smoke")
    for x, y, r in [(803, 216, 9), (812, 194, 13), (806, 166, 17), (822, 134, 22)]: a.circle(x, y, r, "#ffe9dc", f'opacity="{0.55 - (216 - y) / 260:.2f}"')
    a.close()
    a.rect(792, 226, 22, 52, "#8a4a40"); a.rect(788, 222, 30, 9, "#6a352f")
    for k in range(4): a.line(f"M792 {238 + k * 11}h22", "#6a352f", 1.5)
    a.rect(696, 296, 122, 116, "#a85f3d")
    for k in range(9): a.rect(692, 296 + k * 13, 130, 12, a.lin((0, "#c97a4c"), (1, "#8f4b33")), 5.5); a.circle(697, 302 + k * 13, 3.6, "#efb27c"); a.circle(697, 302 + k * 13, 1.8, "#b06a43"); a.circle(817, 302 + k * 13, 3.6, "#efb27c"); a.circle(817, 302 + k * 13, 1.8, "#b06a43")
    a.path("M676 304L757 232L838 304L828 312L757 250L686 312Z", "#4b2637"); a.path("M694 298L757 243L820 298Z", "#b56a45"); a.circle(757, 276, 9, "#ffdf8f", 'stroke="#4b2637" stroke-width="2.5"'); a.line("M748 276h18M757 267v18", "#4b2637", 1.4)
    a.path("M672 306L757 230L842 306", "none", 'stroke="#fff1dc" stroke-width="5" stroke-linejoin="round"')
    a.rect(742, 356, 30, 56, "#4b2637", 3); a.rect(745, 359, 24, 53, "#7a3f3a", 2); a.circle(765, 386, 1.8, "#ffd98a")
    a.oval(CX, CY + 4, 60, 40, a.rad((0, "#ffd98a", 0.6), (1, "#ffd98a", 0)))
    # the window: shutters, a flower box, a ladybird
    a.rect(X - 14.5, Y - 2.5, 10.5, H + 5, "#2f8a7a", 0.8); a.rect(X + W + 4, Y - 2.5, 10.5, H + 5, "#2f8a7a", 0.8)
    for k in range(9): a.rect(X - 13.2, Y - 1 + k * 2.3, 7.9, 1.3, "#46b29c", 0.4); a.rect(X + W + 5.3, Y - 1 + k * 2.3, 7.9, 1.3, "#46b29c", 0.4)
    a.rect(X - 3.4, Y - 3.4, W + 6.8, H + 6.8, "#fff1dc", 0.8); a.rect(X - 1, Y - 1, W + 2, H + 2, "#d9b58a"); a.rect(X - 5, Y + H + 2.6, W + 10, 2.4, "#fff1dc", 0.6)
    a.rect(X - 1, Y + H + 5, W + 2, 6, "#8f4b33", 0.8)
    for k in range(15):
        x = X + k * 2.3; y = Y + H + 3.9 - (k % 3) * 0.7; a.line(f"M{x} {Y + H + 5.4}V{y}", "#3da36f", 0.4); c = ["#ff6b6b", "#ffd166", "#ff9ecb", "#ffffff"][k % 4]
        for q in range(5): a.circle(x + 0.62 * math.cos(q * 1.257), y + 0.62 * math.sin(q * 1.257), 0.46, c)
        a.circle(x, y, 0.36, "#e08a2b")
    u, v = X + W + 1.2, Y + 4; a.circle(u, v, 0.85, "#e0392f"); a.circle(u, v - 0.75, 0.42, "#1d1420"); a.line(f"M{u} {v - 0.8}v1.6", "#1d1420", 0.13)
    for x, y in [(-0.4, -0.15), (0.4, -0.15), (-0.35, 0.4), (0.35, 0.4)]: a.circle(u + x, v + y, 0.15, "#1d1420")
    a.hole("#5a2f3a")
    a.path("M742 412h30l26 60q-60 40 -190 76l-20 -26q120 -40 154 -110Z", "#d9b58a", 'opacity="0.85"')
    a.rect(560, 520, 70, 8, "#7a4b3a", 2); [a.rect(x, 520, 6, 34, "#5b3428") for x in (566, 594, 618)]
    for x, y, h in [(1010, 700, 260), (1130, 730, 330), (1262, 740, 400)]: pine(x, y, h, "#183a3d")
    # a deer, and birds
    a.path("M900 520q-6 -26 14 -28l44 2q14 2 16 18l3 44h-6l-6 -30 -8 0 -2 30h-6l-3 -32 -26 -2 -3 34h-6l-2 -30 -4 30h-6Z", "#b5714b"); a.path("M914 496q-14 -20 -12 -38l-16 -4q-2 -8 8 -10l10 -6q14 0 14 16l10 30Z", "#b5714b"); a.line("M900 440q-8 -14 -4 -28M897 424l-8 -8M904 438q0 -16 8 -26M906 424l10 -4", "#6a3b2f", 3); a.circle(897, 448, 1.7, "#1d1420"); a.circle(976, 506, 5, "#fff1dc")
    a.open("birds")
    for x, y, s in [(560, 210, 1), (596, 192, 0.8), (524, 188, 0.7), (612, 226, 0.6)]: a.line(f"M{x - 15 * s} {y - 5 * s}q{8 * s} -{7 * s} {15 * s} {5 * s}q{7 * s} -{12 * s} {15 * s} -{5 * s}", "#3a2450", 3 * s)
    a.close()
    a.save("zoom_lake.svg")


def cabin():
    a = Art(23)
    a.rect(-40, -40, 1360, 800, "#5a3327")
    for k in range(10): a.rect(-40, -30 + k * 62, 1360, 58, a.lin((0, "#8a5238"), (0.5, "#74422e"), (1, "#55301f")), 6); a.line(f"M{a.r.uniform(0, 500):.0f} {-4 + k * 62}h{a.r.uniform(60, 240):.0f}M{a.r.uniform(600, 1000):.0f} {6 + k * 62}h{a.r.uniform(60, 200):.0f}", "#9c6446", 2)
    a.oval(330, 470, 470, 330, a.rad((0, "#ff9d4a", 0.75), (0.5, "#ff7a3a", 0.3), (1, "#ff7a3a", 0)))
    a.rect(-40, 560, 1360, 220, a.lin((0, "#6b3a29"), (1, "#3a1f1c")))
    for x in range(-200, 1500, 130): a.line(f"M{640 + (x - 640) * 0.8:.0f} 560L{x} 770", "#4a281f", 3)
    # the fireplace
    a.rect(140, -40, 330, 610, "#6f7486")
    for y in range(-30, 560, 44):
        x = 140 - (22 if (y // 44) % 2 else 0)
        while x < 470:
            w = a.r.uniform(48, 84); l, rr = max(x, 142), min(x + w, 468)
            if rr - l > 8: a.rect(l + 2, y + 2, rr - l - 4, 40, a.r.choice(["#8d93a6", "#7e8497", "#9aa0b1", "#858a9c"]), 9)
            x += w
    a.path("M190 562V372Q305 290 420 372V562Z", "#1f1418"); a.path("M190 562V372Q305 290 420 372V562", "none", 'stroke="#5a5f70" stroke-width="14"')
    a.open("fire"); a.path("M226 556Q206 470 262 430Q262 468 288 474Q276 402 326 358Q322 420 352 440Q366 424 362 404Q412 470 384 556Z", "#ff6a2b"); a.path("M246 556Q236 500 276 470Q280 494 300 496Q296 446 328 414Q330 460 352 478Q380 510 364 556Z", "#ffae3b"); a.path("M270 556Q266 520 296 506Q312 470 322 466Q324 502 340 516Q352 536 342 556Z", "#fff0a8"); a.close()
    a.rect(222, 540, 170, 20, "#6b3a29", 10, 'transform="rotate(5 305 550)"'); a.rect(222, 540, 170, 20, "#4a281f", 10, 'transform="rotate(-6 305 550)"')
    a.rect(110, 268, 390, 26, "#a8643f", 5); a.rect(110, 290, 390, 6, "#5a3327")
    a.rect(150, 214, 40, 54, "#e8c06a", 5); a.circle(170, 236, 14, "#fff8e2"); a.line("M170 236v-9M170 236h7", "#3a1f1c", 2.4)
    a.rect(226, 226, 12, 42, "#fff1dc", 2); a.rect(252, 240, 12, 28, "#fff1dc", 2)
    for x, y in [(232, 214), (258, 228)]: a.path(f"M{x} {y + 12}q-7 -9 0 -20q7 11 0 20Z", "#ffd166")
    a.rect(330, 200, 74, 68, "#5a2f3a", 3); a.rect(337, 207, 60, 54, "#9fd3e6"); a.circle(367, 238, 13, "#f0b48a"); a.path("M349 261q18 -20 36 0Z", "#d4574a"); a.path("M353 232q2 -16 16 -14q14 0 12 16q-14 -8 -28 -2Z", "#5b3428")
    a.path("M440 268q-12 -26 4 -40h20q16 14 4 40Z", "#3d8b9c")
    for d, c in [(-16, "#ff9ecb"), (0, "#ffd166"), (16, "#ff6b6b")]: a.line(f"M454 230Q{454 + d * 0.4} 205 {454 + d} 190", "#3da36f", 3); a.circle(454 + d, 186, 9, c); a.circle(454 + d, 186, 3.5, "#fff8e2")
    for x, c in [(214, "#d4574a"), (394, "#3da36f")]: a.path(f"M{x} 296h26v44q0 14 14 16q10 14 -8 16h-22q-10 -4 -10 -20Z", c); a.rect(x - 3, 294, 32, 13, "#fff8e2", 4)
    # the window with snow
    a.rect(964, 96, 226, 236, "#a8643f", 5); a.rect(980, 112, 194, 204, a.lin((0, "#1c2450"), (1, "#4f5a9c"))); a.path("M980 316v-52l40 -48 34 40 38 -66 46 70 36 -34v90Z", "#2b356b"); a.path("M980 316v-22q90 -22 194 0v22Z", "#e6edff")
    a.open("snow")
    for _ in range(46): a.circle(a.r.uniform(984, 1170), a.r.uniform(116, 310), a.r.uniform(1.2, 2.9), "#fff", 'opacity="0.9"')
    a.close(); a.rect(1072, 112, 9, 204, "#a8643f"); a.rect(980, 208, 194, 9, "#a8643f"); a.rect(950, 328, 254, 15, "#c07a4d", 4)
    # a string of lights
    a.line("M470 40Q640 130 800 60Q960 0 1120 70Q1220 100 1320 50", "#2b1a1a", 3)
    a.open("bulbs")
    for k in range(17):
        t = k / 16; x = 480 + t * 820; y = (40 + 90 * math.sin(t / 0.4 * math.pi) * 0.62 if t < 0.4 else 60 - 26 * math.sin((t - 0.4) / 0.38 * math.pi) if t < 0.78 else 68 + 18 * math.sin((t - 0.78) / 0.22 * math.pi)); c = ["#ff6b6b", "#ffd166", "#59c3ff", "#7be3a0"][k % 4]; a.circle(x, y + 12, 17, a.rad((0, c, 0.6), (1, c, 0))); a.oval(x, y + 12, 5.5, 7.5, c)
    a.close()
    # the cupboard with the old TV: its screen is the hole
    a.rect(560, 392, 390, 190, a.lin((0, "#b5714b"), (1, "#7f4730")), 6); a.rect(548, 380, 414, 18, "#d08a5c", 5)
    for x in (574, 700, 826): a.rect(x, 412, 112, 148, "#93553a", 4, 'stroke="#6b3a29" stroke-width="2.5"'); a.circle(x + (98 if x < 800 else 14), 486, 4.5, "#ffd98a")
    a.oval(CX, CY, 170, 110, a.rad((0, "#7fb6ff", 0.5), (1, "#7fb6ff", 0)))
    a.line(f"M{CX - 3} 304L{CX - 30} 262M{CX + 3} 304L{CX + 26} 256", "#c8d0e4", 1.8); a.circle(CX - 30, 262, 2.6, "#ff6b5e"); a.circle(CX + 26, 256, 2.6, "#ff6b5e")
    a.rect(CX - 34, CY - 24, 80, 62, "#2b1a1a", 8, 'opacity="0.35"'); a.rect(CX - 37, CY - 27, 80, 62, a.lin((0, "#ffa24d"), (1, "#c9502f")), 8); a.rect(CX - 34.5, CY - 24.5, 75, 57, "none", 6.5, 'stroke="#ffcf94" stroke-width="0.8"')
    for x in (CX - 26, CX + 26): a.rect(x, CY + 35, 8, 6, "#3a1f1c", 1)
    a.rect(X - 6, Y - 6, W + 12, H + 12, "#2a2230", 4); a.rect(X - 3, Y - 3, W + 6, H + 6, "#4a4254", 2.6); a.rect(X - 1, Y - 1, W + 2, H + 2, "#0c0a14", 1)
    a.circle(CX + 32, CY - 13, 5.4, "#f7ead0"); a.circle(CX + 32, CY - 13, 4.2, "#5a3327"); a.line(f"M{CX + 32} {CY - 13}l2 -3", "#f7ead0", 0.8)
    for k in range(12): u = k * math.pi / 6; a.line(f"M{CX + 32 + 4.5 * math.cos(u):.2f} {CY - 13 + 4.5 * math.sin(u):.2f}l{0.6 * math.cos(u):.2f} {0.6 * math.sin(u):.2f}", "#93553a", 0.2)
    a.circle(CX + 32, CY + 1, 3, "#f7ead0"); a.circle(CX + 32, CY + 1, 2.2, "#5a3327"); a.circle(CX + 32, CY + 10.5, 1.1, "#ff5a4a")
    for k in range(5): a.rect(CX - 24 + k * 2, CY + 20, 1.1, 9, "#7f2f1c", 0.5)
    for k in range(4): a.rect(CX - 8 + k * 6, CY + 22, 4.6, 3.4, ["#f7ead0", "#f7ead0", "#ffd166", "#f7ead0"][k], 0.6)
    a.hole("#1b1f57")
    a.path("M852 380q-4 -34 22 -34h16q26 0 22 34Z", "#3d8b9c"); a.line("M862 358q18 8 44 0", "#7fd0d8", 4); a.path("M596 380v-46h50v46Z", "#e8d6b5"); a.path("M590 336h62l-8 -14h-46Z", "#d4574a"); a.rect(612, 350, 18, 30, "#5a3327", 2)
    # the rug, with a child and a dog who look at the TV
    a.oval(700, 664, 360, 50, "#efe0c0"); a.oval(700, 662, 330, 43, "#3d8b9c"); a.oval(700, 660, 270, 32, "#efe0c0"); a.oval(700, 659, 240, 27, "#d4574a")
    a.path("M622 676Q606 590 640 556Q672 536 704 556Q738 590 722 676Z", a.lin((0, "#ffd166"), (1, "#e0963b")))
    for y in (590, 618, 646): a.line(f"M{622 if y > 600 else 628} {y}q50 14 {100 if y > 600 else 88} 0", "#fff1dc", 7)
    a.path("M600 684q10 -26 72 -22q62 -4 74 22q-74 22 -146 0Z", "#3a4a86"); a.oval(672, 508, 44, 46, "#7a4430"); a.path("M628 512Q622 452 672 450Q724 452 716 512Q712 544 700 552Q672 540 644 552Q632 540 628 512Z", "#5b2f23"); a.oval(627, 514, 7, 11, "#f0b48a"); a.oval(717, 514, 7, 11, "#f0b48a"); a.path("M664 452q-2 -16 12 -20q-4 12 4 20Z", "#5b2f23")
    a.open("dogtail"); a.line("M880 660Q914 650 910 622", "#f4e3c5", 12); a.close()
    a.path("M800 684Q784 610 812 578Q838 562 866 578Q894 612 880 684Z", "#f4e3c5"); a.path("M812 600q24 -14 30 10q-10 30 -30 20Z", "#b5714b"); a.oval(838, 548, 34, 32, "#f4e3c5"); a.path("M806 536Q790 548 796 588Q812 586 816 556ZM870 536Q886 548 880 588Q864 586 860 556Z", "#b5714b"); a.path("M806 540Q812 512 838 514Q838 540 820 548Z", "#b5714b"); a.rect(812, 574, 52, 9, "#d4574a", 4)
    a.oval(792, 684, 16, 8, "#f4e3c5"); a.oval(886, 684, 16, 8, "#f4e3c5")
    a.path("M1010 640h70v30q0 18 -18 18h-34q-18 0 -18 -18Z", "#e8604c"); a.line("M1080 648q22 0 18 16q-4 12 -20 10", "#e8604c", 7); a.oval(1045, 641, 35, 7, "#5b2f23"); a.circle(1034, 640, 5, "#fff8e2"); a.circle(1050, 642, 4.5, "#fff8e2")
    a.open("steam"); a.line("M1034 624q-10 -14 0 -26t0 -26M1056 624q-10 -14 0 -26t0 -26", "#fff", 4, 'opacity="0.4"'); a.close()
    a.save("zoom_cabin.svg")


space(); room(); lake(); cabin()
