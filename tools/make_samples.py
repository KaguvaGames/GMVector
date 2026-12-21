"""Makes the sample pictures and animations of the demo and the self-test (all ours, CC0): python tools/make_samples.py [folder]"""
import json, math, pathlib, struct, sys, zipfile, zlib

ROOT = pathlib.Path(__file__).resolve().parents[1]
OUT = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / 'source/GMVector_gml/datafiles/vectorart_demo'

ROCKET = '''<svg xmlns="http://www.w3.org/2000/svg" width="400" height="400" viewBox="0 0 400 400">
  <defs>
    <linearGradient id="hull" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#ffffff"/><stop offset="0.6" stop-color="#dfe7f5"/><stop offset="1" stop-color="#9fb0d0"/></linearGradient>
    <linearGradient id="fire" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fff3a0"/><stop offset="0.4" stop-color="#ffb020"/><stop offset="1" stop-color="#ff4010" stop-opacity="0"/></linearGradient>
    <radialGradient id="glass" cx="0.35" cy="0.3" r="0.9"><stop offset="0" stop-color="#c8f4ff"/><stop offset="1" stop-color="#2070c0"/></radialGradient>
    <radialGradient id="space" cx="0.5" cy="0.45" r="0.6"><stop offset="0" stop-color="#4a3fa0"/><stop offset="1" stop-color="#171040"/></radialGradient>
  </defs>
  <circle id="sky" cx="200" cy="200" r="190" fill="url(#space)"/>
  <g id="stars" fill="#ffffff">
    <circle cx="80" cy="120" r="4"/><circle cx="120" cy="70" r="3"/><circle cx="310" cy="90" r="5"/><circle cx="340" cy="190" r="3"/>
    <circle cx="70" cy="240" r="3"/><circle cx="300" cy="300" r="4"/><circle cx="110" cy="310" r="5"/>
    <path d="M330 130l4 10 10 4-10 4-4 10-4-10-10-4 10-4z"/><path d="M60 180l3 8 8 3-8 3-3 8-3-8-8-3 8-3z"/>
  </g>
  <path id="orbit" d="M40 260C120 340 300 330 365 210" fill="none" stroke="#8f86e0" stroke-width="3" stroke-dasharray="12 9" stroke-linecap="round"/>
  <g id="rocket" transform="rotate(35 200 200)">
    <path id="flame" d="M176 292C170 330 188 350 200 384 212 350 230 330 224 292z" fill="url(#fire)"/>
    <path id="fin_left" d="M158 226L118 290 122 306 168 284z" fill="#e8425a" stroke="#8c1f36" stroke-width="4" stroke-linejoin="round"/>
    <path id="fin_right" d="M242 226L282 290 278 306 232 284z" fill="#e8425a" stroke="#8c1f36" stroke-width="4" stroke-linejoin="round"/>
    <path id="body" d="M200 56C250 100 262 190 236 294H164C138 190 150 100 200 56z" fill="url(#hull)" stroke="#3a4668" stroke-width="5"/>
    <path id="nose" d="M200 56C222 75 237 104 244 138H156C163 104 178 75 200 56z" fill="#e8425a" stroke="#8c1f36" stroke-width="4"/>
    <circle id="window" cx="200" cy="184" r="27" fill="url(#glass)" stroke="#3a4668" stroke-width="8"/>
    <path id="shine" d="M182 178a20 20 0 0 1 16-13" fill="none" stroke="#fff" stroke-width="5" stroke-linecap="round"/>
    <rect id="band" x="161" y="250" width="78" height="14" fill="#e8425a"/>
  </g>
</svg>
'''

BADGE = '''<?xml version="1.0" encoding="UTF-8"?>
<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" viewBox="0 0 320 240" width="320" height="240">
  <style>.ring{fill:none;stroke:#7a4b00;stroke-width:6} .leaf{fill:#3f9c4f}</style>
  <defs>
    <clipPath id="half"><rect x="0" y="0" width="320" height="120"/></clipPath>
    <path id="ray" d="M160 120L150 20H170z"/>
    <linearGradient id="gold" gradientUnits="userSpaceOnUse" x1="90" y1="50" x2="230" y2="190"><stop offset="0" stop-color="#fff0a0"/><stop offset="0.5" stop-color="#ffc83c"/><stop offset="1" stop-color="#c07800"/></linearGradient>
  </defs>
  <rect id="card" x="6" y="6" width="308" height="228" rx="26" ry="26" fill="#25406e"/>
  <g id="rays" fill="#ffffff" fill-opacity="0.14">
    <use xlink:href="#ray"/><use xlink:href="#ray" transform="rotate(45 160 120)"/><use xlink:href="#ray" transform="rotate(90 160 120)"/>
    <use xlink:href="#ray" transform="rotate(135 160 120)"/><use xlink:href="#ray" transform="rotate(180 160 120)"/><use xlink:href="#ray" transform="rotate(225 160 120)"/>
    <use xlink:href="#ray" transform="rotate(270 160 120)"/><use xlink:href="#ray" transform="rotate(315 160 120)"/>
  </g>
  <g id="medal">
    <circle cx="160" cy="120" r="72" fill="url(#gold)"/>
    <circle class="ring" cx="160" cy="120" r="60" stroke-dasharray="4 8"/>
    <polygon id="star" points="160,66 175,103 215,106 184,131 194,170 160,149 126,170 136,131 105,106 145,103" fill="#fff" stroke="#7a4b00" stroke-width="5" stroke-linejoin="round"/>
    <circle id="gleam" cx="160" cy="120" r="72" fill="#fff" opacity="0.25" clip-path="url(#half)"/>
  </g>
  <g id="leaves">
    <path class="leaf" d="M70 180q-30-60 6-118q18 58-6 118z"/><path class="leaf" d="M250 180q30-60-6-118q-18 58 6 118z"/>
    <path class="leaf" d="M84 200q-52-26-56-84q46 26 56 84z" fill-rule="evenodd"/><path class="leaf" d="M236 200q52-26 56-84q-46 26-56 84z"/>
  </g>
  <g id="lines" stroke="#ffd257" stroke-width="4" stroke-linecap="square" fill="none"><polyline points="110,214 125,206 140,214 155,206 170,214 185,206 200,214"/><line x1="96" y1="22" x2="224" y2="22"/></g>
</svg>
'''


# ---- Lottie, in few words

def still(v):
    return {'a': 0, 'k': v}


def keys(*points, ease=True):
    """(frame, value), ..."""
    out = []
    for i, (t, v) in enumerate(points):
        k = {'t': t, 's': v if isinstance(v, list) else [v]}
        if i < len(points) - 1:
            n = len(k['s'])
            a, b = (0.4, 0.6) if ease else (0.333, 0.667)
            k['o'] = {'x': [a] * n, 'y': [0 if ease else 0.333] * n}
            k['i'] = {'x': [b] * n, 'y': [1 if ease else 0.667] * n}
        out.append(k)
    return {'a': 1, 'k': out}


def rgb(h):
    return [round(int(h[i:i + 2], 16) / 255, 4) for i in (1, 3, 5)] + [1]


def transform(p=(0, 0), a=(0, 0), s=(100, 100), r=0, o=100):
    w = lambda v: v if isinstance(v, dict) else still(list(v) if isinstance(v, tuple) else v)
    return {'p': w(p), 'a': w(a), 's': w(s), 'r': w(r), 'o': w(o)}


def group(name, *items, **tr):
    t = transform(**tr)
    t['ty'] = 'tr'
    return {'ty': 'gr', 'nm': name, 'it': list(items) + [t]}


def fill(c, o=100):
    return {'ty': 'fl', 'c': c if isinstance(c, dict) else still(rgb(c)), 'o': still(o), 'r': 1}


def stroke(c, w, o=100):
    return {'ty': 'st', 'c': c if isinstance(c, dict) else still(rgb(c)), 'o': still(o), 'w': still(w), 'lc': 2, 'lj': 2}


def ellipse(x, y, w, h):
    return {'ty': 'el', 'p': still([x, y]), 's': still([w, h])}


def rect(x, y, w, h, r=0):
    return {'ty': 'rc', 'p': still([x, y]), 's': still([w, h]), 'r': still(r)}


def star(x, y, outer, inner, points=5, r=0):
    return {'ty': 'sr', 'sy': 1, 'pt': still(points), 'p': still([x, y]), 'r': still(r), 'ir': still(inner), 'or': still(outer), 'is': still(0), 'os': still(0)}


def path(points, closed=True):
    z = [[0, 0]] * len(points)
    return {'ty': 'sh', 'ks': still({'v': [list(p) for p in points], 'i': z, 'o': z, 'c': closed})}


def layer(name, index, shapes, op, ip=0, **tr):
    return {'ty': 4, 'nm': name, 'ind': index, 'ip': ip, 'op': op, 'st': 0, 'ks': transform(**tr), 'shapes': shapes, 'sr': 1, 'bm': 0, 'ddd': 0}


def lottie(name, w, h, frames, layers, fps=30, **more):
    return {'v': '5.9.0', 'fr': fps, 'ip': 0, 'op': frames, 'w': w, 'h': h, 'nm': name, 'ddd': 0, 'assets': [], 'layers': layers, **more}


def coin():
    """A coin that turns, with a shadow, sparks and a word. Slots: the gold, the size of the sparks, the word. Markers: turn, sparks"""
    gold = {'sid': 'gold', **still(rgb('#ffc83c'))}
    turn = keys((0, [100, 100]), (15, [6, 100]), (30, [100, 100]), (45, [6, 100]), (60, [100, 100]), ease=False)
    face = [group('sign', star(0, 0, 38, 17), fill('#fff2b8')), group('inside', ellipse(0, 0, 116, 116), stroke('#a86a00', 6)),
            group('disc', ellipse(0, 0, 150, 150), fill(gold)), group('edge', ellipse(0, 0, 166, 166), fill('#a86a00'))]
    size = {'sid': 'spark', **still([100, 100])}
    sparks = []
    for i in range(6):
        a = math.radians(i * 60 + 20)
        sparks.append(group(f'spark{i}', star(0, 0, 13, 4, 4), fill('#fff8d0'),
                            p=(round(math.cos(a) * 118, 2), round(math.sin(a) * 104, 2)),
                            s=keys((60, [0, 0]), (68 + i * 2, [110, 110]), (84 + i, [0, 0]))))
    word = {'ty': 5, 'nm': 'word', 'ind': 5, 'ip': 60, 'op': 90, 'st': 0, 'ks': transform(p=(150, 278), o=keys((60, 0), (66, 100), (84, 100), (89, 0))),
            't': {'d': {'sid': 'word', 'k': [{'t': 0, 's': {'s': 34, 'f': 'NotoSans', 't': '+100', 'j': 2, 'tr': 0, 'lh': 40, 'ls': 0, 'fc': [1, 0.95, 0.7]}}]},
                  'p': {}, 'm': {'g': 1, 'a': still([0, 0])}, 'a': []}}
    layers = [word,
              layer('sparks', 1, sparks, 90, ip=60, p=(150, 140), s=size),
              layer('coin', 2, face, 90, p=keys((0, [150, 140]), (30, [150, 118]), (60, [150, 140]), (89, [150, 140])), s=turn),
              layer('shadow', 3, [group('oval', ellipse(0, 0, 130, 20), fill('#000000', 35))], 90, p=(150, 246),
                    s=keys((0, [100, 100]), (30, [78, 78]), (60, [100, 100])))]
    fonts = {'list': [{'fName': 'NotoSans', 'fFamily': 'Noto Sans', 'fStyle': 'Regular', 'ascent': 75}]}
    return lottie('coin', 300, 300, 90, layers, fonts=fonts,
                  markers=[{'cm': 'turn', 'tm': 0, 'dr': 60}, {'cm': 'sparks', 'tm': 60, 'dr': 30}],
                  slots={'gold': {'p': still(rgb('#ffc83c'))}, 'spark': {'p': still([100, 100])}, 'word': {'p': word['t']['d']['k'] and {'k': word['t']['d']['k']}}})


def loader():
    """Rings that chase each other: trimmed strokes, a gradient, a repeater, and one layer that turns by an expression"""
    def ring(name, i, r, c, off):
        return layer(name, i, [ellipse(0, 0, r, r),
                               {'ty': 'tm', 's': keys((0, 0), (40, 65), (60, 100)), 'e': keys((0, 5), (30, 90), (60, 105)), 'o': still(off), 'm': 1},
                               stroke(c, 14)], 60, p=(120, 120), r=keys((0, 0), (60, 360), ease=False))
    dots = layer('dots', 4, [group('dot', ellipse(0, -34, 12, 12), fill('#5ad1ff')),
                             {'ty': 'rp', 'c': still(8), 'o': still(0), 'm': 1, 'tr': {**transform(r=45), 'so': still(100), 'eo': still(15)}}], 60, p=(120, 120))
    dots['ks']['r'] = {**still(0), 'x': 'var $bm_rt; $bm_rt = time * 180;'}
    grad = layer('back', 5, [ellipse(0, 0, 230, 230),
                             {'ty': 'gf', 'o': still(100), 'r': 1, 't': 2, 's': still([0, 0]), 'e': still([115, 0]), 'g': {'p': 2, 'k': still([0, 0.16, 0.2, 0.36, 1, 0.07, 0.09, 0.18])}}],
                 60, p=(120, 120))
    return lottie('loader', 240, 240, 60, [ring('outer', 1, 180, '#ff5a7a', 0), ring('middle', 2, 140, '#ffc83c', 120), dots, grad])


def png(w, h, pixel):
    rows = b''.join(b'\0' + b''.join(bytes(pixel(x, y)) for x in range(w)) for y in range(h))
    chunk = lambda k, d: struct.pack('>I', len(d)) + k + d + struct.pack('>I', zlib.crc32(k + d))
    return b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', struct.pack('>IIBBBBB', w, h, 8, 6, 0, 0, 0)) + chunk(b'IDAT', zlib.compress(rows, 9)) + chunk(b'IEND', b'')


def face(name, mouth, brow):
    skin, back = {'sid': 'skin', **still(rgb('#ffd257'))}, {'sid': 'back', **still(rgb('#3a7bd5'))}
    mouth_path = {'ty': 'sh', 'ks': still({'v': [[-46, mouth[0]], [0, mouth[1]], [46, mouth[0]]], 'i': [[0, 0], [-26, 0], [0, 0]], 'o': [[0, 0], [26, 0], [0, 0]], 'c': False})}
    blink = keys((0, [100, 100]), (40, [100, 100]), (44, [100, 8]), (48, [100, 100]))
    eyes = [group('eye' + side, ellipse(0, 0, 20, 30), fill('#33261a'), p=(x, -22), s=blink) for side, x in (('L', -34), ('R', 34))]
    brows = [group('brow' + side, path([(-14, brow * d), (14, -brow * d)], False), stroke('#33261a', 6), p=(x, -52)) for side, x, d in (('L', -34, 1), ('R', 34, -1))]
    image = {'ty': 2, 'nm': 'badge', 'ind': 3, 'refId': 'img', 'ip': 0, 'op': 60, 'st': 0, 'ks': transform(p=(196, 40), a=(16, 16), r=keys((0, 0), (60, 360), ease=False))}
    head = layer('head', 1, [group('mouth', mouth_path, stroke('#33261a', 8))] + eyes + brows + [group('skin', ellipse(0, 0, 170, 170), fill(skin), stroke('#33261a', 6))], 60,
                 p=keys((0, [120, 124]), (15, [120, 116]), (30, [120, 124]), (45, [120, 116]), (60, [120, 124])), r=keys((0, -5), (30, 5), (60, -5)))
    d = lottie(name, 240, 240, 60, [image, head, layer('back', 2, [group('card', rect(0, 0, 232, 232, 40), fill(back))], 60, p=(120, 120))],
               slots={'skin': {'p': still(rgb('#ffd257'))}, 'back': {'p': still(rgb('#3a7bd5'))}})
    d['assets'] = [{'id': 'img', 'w': 32, 'h': 32, 'u': '', 'p': 'sun.png', 'e': 0}]
    return d


def faces(file):
    def sun(x, y):
        d = math.hypot(x - 15.5, y - 15.5)
        a = max(0, min(1, 15 + 2 * math.cos(math.atan2(y - 15.5, x - 15.5) * 8) - 1.5 - d))
        return (255, 240 - int(d * 4), 120, int(a * 255))
    theme = lambda skin, back: {'rules': [{'id': 'skin', 'type': 'Color', 'value': rgb(skin)}, {'id': 'back', 'type': 'Color', 'value': rgb(back)}]}
    files = {
        'manifest.json': {'version': '2', 'generator': 'GMVector tools/make_samples.py', 'animations': [{'id': 'happy'}, {'id': 'sad'}],
                          'themes': [{'id': 'frog'}, {'id': 'night'}], 'initial': {'animation': 'happy'}},
        'a/happy.json': face('happy', (30, 58), 0), 'a/sad.json': face('sad', (52, 30), 7),
        't/frog.json': theme('#7ad35a', '#245c3a'), 't/night.json': theme('#b9a7ff', '#1b1740'),
    }
    with zipfile.ZipFile(file, 'w', zipfile.ZIP_DEFLATED) as z:
        for name, data in {**files, 'i/sun.png': png(32, 32, sun)}.items():
            info = zipfile.ZipInfo(name, (2026, 1, 1, 0, 0, 0))
            info.compress_type = zipfile.ZIP_STORED if name.endswith('.png') else zipfile.ZIP_DEFLATED
            z.writestr(info, data if isinstance(data, bytes) else json.dumps(data, separators=(',', ':')))


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / 'rocket.svg').write_text(ROCKET, encoding='utf-8', newline='\n')
    (OUT / 'badge.svg').write_text(BADGE, encoding='utf-8', newline='\n')
    for name, d in (('coin', coin()), ('loader', loader())):
        (OUT / f'{name}.json').write_text(json.dumps(d, separators=(',', ':')), encoding='utf-8', newline='\n')
    faces(OUT / 'faces.lottie')
    for p in sorted(OUT.glob('*')):
        print(p.name, p.stat().st_size)


main()
