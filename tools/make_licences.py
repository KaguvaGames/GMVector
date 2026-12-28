"""Writes LICENSE-THIRD-PARTY.txt (here and in the extension) from the licences in the sources: python tools/make_licences.py"""
import pathlib, re

ROOT = pathlib.Path(__file__).resolve().parents[1]
E = ROOT / 'source/GMVector_gml/extensions/GMVector'
T = E / 'source/third_party/thorvg'
read = lambda p: (T / p).read_text(encoding='utf-8', errors='replace')


def comment(path, start, end):
    """A licence in a comment, without its stars and slashes"""
    t = read(path)
    i = t.index(start)
    lines = t[i:t.index(end, i) + len(end)].split('\n')
    lines = [lines[0]] + [re.sub(r'^\s*(\*|//)? ?( (?=\S))?', '', x) for x in lines[1:]]
    return '\n'.join(x.rstrip() for x in lines).strip().rstrip('/').rstrip('*').rstrip()


FTL = comment('src/renderer/cpu_engine/tvgSwRle.cpp', 'The FreeType Project LICENSE', 'www.freetype.org\n') if 'www.freetype.org\n' in read('src/renderer/cpu_engine/tvgSwRle.cpp') \
    else comment('src/renderer/cpu_engine/tvgSwRle.cpp', 'The FreeType Project LICENSE', '*/')
FTL = FTL.replace('\ufffd', '(c)')
rapid = re.sub(r'^(#.*\n)+\s*', '', read('src/modules/lottie/rapidjson/LICENSE'))
PARTS = [
    ('ThorVG 1.1.4', 'https://www.thorvg.org', 'Draws everything. Changed by us: tools/vendor.py says what.', read('LICENSE')),
    ('Parts of FreeType, in ThorVG', 'https://www.freetype.org', 'Portions of this software are copyright (c) 1996-2002, 2006 The FreeType Project (www.freetype.org). All rights reserved.', FTL),
    ('RapidJSON, in ThorVG', 'https://rapidjson.org', 'Reads Lottie files.', rapid),
    ('msinttypes, in RapidJSON', 'https://github.com/chemeris/msinttypes', 'Only for old Microsoft compilers.', comment('src/modules/lottie/rapidjson/msinttypes/stdint.h', 'Copyright (c) 2006-2013', 'SUCH DAMAGE.')),
    ('JerryScript, in ThorVG', 'https://jerryscript.net', 'Copyright JS Foundation and other contributors. Runs the expressions in Lottie files. Changed by ThorVG and by us.', (ROOT / 'tools/assets/apache-2.0.txt').read_text()),
    ('Errol, in JerryScript', 'https://github.com/marcandrysco/Errol', 'Writes numbers.', comment('src/modules/lottie/jerryscript/jerry-core/ecma/base/ecma-helpers-errol.cpp', 'Copyright (c) 2016 Marc Andrysco', 'DEALINGS IN THE\n *   SOFTWARE.')),
    ('LodePNG, in ThorVG', 'https://lodev.org/lodepng', 'Reads PNG pictures.', comment('src/modules/png/static/tvgLodePng.cpp', 'Copyright (c) 2005-2020 Lode Vandevenne', 'source\n * distribution.' if 'source\n * distribution.' in read('src/modules/png/static/tvgLodePng.cpp') else 'distribution.')),
    ('jpgd, in ThorVG', 'https://github.com/richgel999/jpeg-compressor', 'Reads JPEG pictures.', 'By Richard Geldreich. Public domain.'),
    ('libwebp, in ThorVG', 'https://chromium.googlesource.com/webm/libwebp', 'Reads WebP pictures.', read('src/modules/webp/static/LICENSE')),
]
out = ('The work of others inside GMVector. Give this text with your game: these licences ask for it.\n'
       'ThorVG, Lottie and the other names belong to their owners. GMVector is not made, endorsed by or connected with them.\n\n')
for name, url, what, text in PARTS:
    text = text.replace('any sourcedistribution', 'any source\ndistribution')
    out += '=' * 100 + f'\n{name}   {url}\n{what}\n' + '-' * 100 + '\n' + '\n'.join(x.rstrip() for x in text.strip().split('\n')) + '\n\n'
out += '=' * 100 + '\nOnly in the demo: the font Noto Sans, copyright 2022 The Noto Project Authors (https://github.com/notofonts/latin-greek-cyrillic),\nSIL Open Font License 1.1 (https://openfontlicense.org, text in tools/assets/OFL.txt of the repository)\n'
for p in (ROOT / 'LICENSE-THIRD-PARTY.txt', E / 'LICENSE-THIRD-PARTY.txt'):
    p.write_text(out, encoding='utf-8', newline='\n')
print(len(out), 'characters')
