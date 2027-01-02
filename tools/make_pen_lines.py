"""Takes the outlines out of the poster zoom_room.svg for the demo's page "Pencils": python tools/make_pen_lines.py

Writes vectorart_demo/pen_room.json: for each outline the pencil that draws it and its points, x, y, x, y...
"""
import json, math, os, re

D = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "source", "GMVector_gml", "datafiles", "vectorart_demo")
PENCILS = 5


def curve(p):
    """points on a curve with one or two control points"""
    n = max(3, min(24, int(sum(math.dist(p[i], p[i + 1]) for i in range(len(p) - 1)) / 9)))
    out = []
    for i in range(1, n + 1):
        t = i / n; q = list(p)
        while len(q) > 1: q = [(a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t) for a, b in zip(q, q[1:])]
        out.append(q[0])
    return out


def path(d):
    """the parts of an SVG path, each a list of points"""
    t = re.findall(r"[A-Za-z]|-?\d*\.?\d+(?:e-?\d+)?", d); i = 0; c = ""; at = (0, 0); parts = []; turn = None
    while i < len(t):
        if t[i].isalpha(): c = t[i]; i += 1
        rel = c.islower(); k = c.upper()
        if k == "Z":
            parts[-1].append(parts[-1][0]); at = parts[-1][0]; continue
        n = {"M": 2, "L": 2, "H": 1, "V": 1, "Q": 4, "T": 2, "C": 6}[k]; v = [float(x) for x in t[i:i + n]]; i += n
        if k == "H": v = [v[0] + (at[0] if rel else 0), at[1]]
        elif k == "V": v = [at[0], v[0] + (at[1] if rel else 0)]
        elif rel: v = [x + at[j % 2] for j, x in enumerate(v)]
        p = [(v[j], v[j + 1]) for j in range(0, len(v), 2)]
        if k == "M": parts.append([p[0]]); c = "l" if rel else "L"
        elif k in "LHV": parts[-1].append(p[0])
        else:
            if k == "T": p = [(2 * at[0] - turn[0], 2 * at[1] - turn[1]) if turn else at] + p
            parts[-1] += curve([at] + p)
        turn = p[-2] if k in "QT" else None; at = p[-1]
    return parts


def oval(x, y, rx, ry):
    n = max(10, min(48, int((rx + ry) * 0.5))); return [(x + rx * math.cos(i * math.tau / n - 1.57), y + ry * math.sin(i * math.tau / n - 1.57)) for i in range(n + 1)]


def rect(x, y, w, h, r):
    r = min(r, w / 2, h / 2)
    if r < 1: return [(x, y), (x + w, y), (x + w, y + h), (x, y + h), (x, y)]
    out = []
    for cx, cy, a in ((x + w - r, y + r, -90), (x + w - r, y + h - r, 0), (x + r, y + h - r, 90), (x + r, y + r, 180)):
        for i in range(5): b = math.radians(a + i * 22.5); out.append((cx + r * math.cos(b), cy + r * math.sin(b)))
    return out + [out[0]]


def main():
    text = open(os.path.join(D, "zoom_room.svg"), encoding="utf-8").read(); shapes = []
    moved = [(0, 0)]    # where each open group is
    for close, group, tag, more in re.findall(r"<(?:(/g)|(g)|(rect|circle|ellipse|path))\b([^>]*)>", text[text.index('<g id="all">'):]):
        if close: moved.pop(); continue
        if group:
            m = re.search(r"translate\(([-\d.]+) ([-\d.]+)\)", more); x, y = moved[-1]
            moved.append((x + float(m[1]), y + float(m[2])) if m else (x, y)); continue
        a = dict(re.findall(r'([\w-]+)="([^"]*)"', more)); f = lambda k: float(a.get(k, 0))
        # not the wall paper, shadows and light
        if a.get("fill") == "#3d9089" or a.get("stroke") == "#2a6c72" or "opacity" in a or (a["fill"].startswith("url") and tag == "ellipse") or a["fill"] == "url(#g7)": continue
        if tag == "rect": parts = [rect(f("x"), f("y"), f("width"), f("height"), f("rx"))]
        elif tag == "circle": parts = [oval(f("cx"), f("cy"), f("r"), f("r"))]
        elif tag == "ellipse": parts = [oval(f("cx"), f("cy"), f("rx"), f("ry"))]
        else: parts = path(a["d"])
        turn = re.search(r"rotate\(([-\d.]+) ([-\d.]+) ([-\d.]+)\)", a.get("transform", ""))
        if turn:
            c, n, x, y = math.cos(math.radians(float(turn[1]))), math.sin(math.radians(float(turn[1]))), float(turn[2]), float(turn[3])
            parts = [[(x + (q[0] - x) * c - (q[1] - y) * n, y + (q[0] - x) * n + (q[1] - y) * c) for q in p] for p in parts]
        for p in parts:
            p = [(q[0] + moved[-1][0], q[1] + moved[-1][1]) for q in p]
            xs, ys = [q[0] for q in p], [q[1] for q in p]; w, h = max(xs) - min(xs), max(ys) - min(ys)
            if len(p) < 2 or w + h < 9 or w > 1300: continue
            shapes.append({"fill": a["fill"] != "none" and p[0] == p[-1], "x": (min(xs) + max(xs)) / 2, "long": sum(math.dist(p[i], p[i + 1]) for i in range(len(p) - 1)), "points": p})
    # from left to right, as much work for each pencil
    order = sorted(range(len(shapes)), key=lambda i: shapes[i]["x"]); cost = lambda s: s["long"] + 60; total = sum(cost(s) for s in shapes); done = 0
    for i in order: shapes[i]["pen"] = min(PENCILS - 1, int(done / total * PENCILS)); done += cost(shapes[i])
    out = [{"pen": s["pen"], "fill": s["fill"], "points": [round(v, 1) for q in s["points"] for v in q]} for s in shapes]
    with open(os.path.join(D, "pen_room.json"), "w", newline="\n") as f: f.write(json.dumps({"pencils": PENCILS, "lines": out}, separators=(",", ":")) + "\n")
    print(len(out), "outlines,", round(total), "units,", os.path.getsize(os.path.join(D, "pen_room.json")), "bytes")


main()
