"""Compares pictures of the C++ tests with a browser: SVG files as the browser draws them, Lottie files as lottie-web does.

    python tests/compare.py <folder with the .pam pictures of core_test> <lottie.min.js> <work folder> [browser program]
Writes compare.png (GMVector, browser, difference) and prints how far each one is off.
"""
import base64, json, pathlib, subprocess, sys, zipfile
from PIL import Image, ImageChops, ImageDraw

ROOT = pathlib.Path(__file__).resolve().parents[1]
DATA = ROOT / 'source/GMVector_gml/datafiles/vectorart_demo'
PAMS, PLAYER, WORK = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2]).resolve(), pathlib.Path(sys.argv[3]).resolve()
BROWSER = sys.argv[4] if len(sys.argv) > 4 else r'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe'


def pam(name):
    data = (PAMS / f'{name}.pam').read_bytes()
    head, body = data.split(b'ENDHDR\n', 1)
    size = {k: int(v) for k, v in (line.split() for line in head.decode().splitlines() if line.split()[0] in ('WIDTH', 'HEIGHT'))}
    return Image.frombytes('RGBA', (size['WIDTH'], size['HEIGHT']), body)


def lottie(name):
    if name in ('happy', 'sad'):
        z = zipfile.ZipFile(DATA / 'faces.lottie')
        d = json.loads(z.read(f'a/{name}.json'))
        d['assets'][0].update(u='', e=1, p='data:image/png;base64,' + base64.b64encode(z.read('i/sun.png')).decode())
        return d
    return json.loads((DATA / f'{name}.json').read_text())


LIST = [('rocket', 'svg', 0), ('badge', 'svg', 0), ('coin_0', 'coin', 0), ('coin_8', 'coin', 8), ('coin_76', 'coin', 76), ('loader_30', 'loader', 30), ('face_happy', 'happy', 0), ('face_sad', 'sad', 0)]
WORK.mkdir(parents=True, exist_ok=True)
ours, body, script, wide, y = {}, '', '', 600, 0  # all in one page, one below the other: a browser starts slowly
place = {}
for name, kind, frame in LIST:
    ours[name] = pam(name)
    w, h = ours[name].size
    place[name] = (0, y, w, y + h)
    box = f'style="position:absolute;left:0;top:{y}px;width:{w}px;height:{h}px"'
    if kind == 'svg':
        body += f'<img {box} src="data:image/svg+xml;base64,{base64.b64encode((DATA / f"{name}.svg").read_bytes()).decode()}">'
    else:
        body += f'<div id="{name}" {box}></div>'
        script += f'show("{name}",{frame},{json.dumps(lottie(kind))});'
    y += h
    wide = max(wide, w)
page, out = WORK / 'page.html', WORK / 'page.png'
out.unlink(missing_ok=True)
page.write_text(f'<!DOCTYPE html><meta charset="utf-8"><style>@font-face{{font-family:"Noto Sans";src:url("{(DATA / "notosans.ttf").as_uri()}")}}html,body{{margin:0;overflow:hidden;background:transparent}}</style>{body}'
                f'<script src="{PLAYER.as_uri()}"></script><script>function show(id,f,d){{var p=lottie.loadAnimation({{container:document.getElementById(id),renderer:"svg",loop:false,autoplay:false,animationData:d}});'
                f'p.addEventListener("DOMLoaded",function(){{p.goToAndStop(f,true)}})}}document.fonts.load("20px \'Noto Sans\'").then(function(){{{script}}})</script>', encoding='utf-8')
subprocess.run([BROWSER, '--headless=new', '--disable-gpu', '--hide-scrollbars', '--no-first-run', '--allow-file-access-from-files', '--force-device-scale-factor=1', '--default-background-color=00000000',
                f'--user-data-dir={WORK / "profile"}', f'--window-size={wide},{y + 200}', '--virtual-time-budget=5000', f'--screenshot={out}', page.as_uri()], capture_output=True, timeout=100)
picture = Image.open(out).convert('RGBA')
rows = []
for name, _, _ in LIST:
    mine, theirs = ours[name], picture.crop(place[name])
    grey = Image.new('RGBA', mine.size, (90, 100, 120, 255))
    a, b = Image.alpha_composite(grey, mine).convert('RGB'), Image.alpha_composite(grey, theirs).convert('RGB')
    d = ImageChops.difference(a, b)
    r, g, bl = d.split()
    h = ImageChops.lighter(ImageChops.lighter(r, g), bl).histogram()
    n = sum(h)
    print(f'{name:12} mean {sum(i * c for i, c in enumerate(h)) / n:5.2f} of 255, {100 * sum(h[49:]) / n:5.2f} % of the pixels off by more than 48')
    rows.append((name, a, b, d.point(lambda v: min(255, v * 3))))
S = 260
sheet = Image.new('RGB', (S * 6 + 20, (S + 24) * ((len(rows) + 1) // 2)), (20, 24, 32))
for i, (name, *pictures) in enumerate(rows):
    x, y = (i % 2) * (S * 3 + 20), (i // 2) * (S + 24)
    ImageDraw.Draw(sheet).text((x + 6, y + 6), f'{name}: GMVector, browser, difference x 3', fill=(220, 230, 245))
    for k, p in enumerate(pictures):
        p = p.copy()
        p.thumbnail((S, S), Image.LANCZOS)
        sheet.paste(p, (x + k * S, y + 24))
sheet.save(WORK / 'compare.png')
