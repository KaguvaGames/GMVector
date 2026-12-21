"""Writes "All functions" of docs/GUIDE.md from the comments in the sources: python tools/make_reference.py"""
import pathlib, re

ROOT = pathlib.Path(__file__).resolve().parents[1]
G = ROOT / 'source/GMVector_gml'
MARK = '<!-- made by tools/make_reference.py from the comments in GMVector_Tools.gml -->\n'
TITLES = {'the art': 'Load and free', 'draw': 'Draw', 'play': 'Play', 'change what is in it': 'Change what is in it', 'where the mouse is': 'Mouse and touch',
          'slots and themes of Lottie': 'Slots and themes', 'your own shapes': 'Your own drawings'}
out, block = '', []
clean = lambda t: re.sub(r'\s+', ' ', t).strip().replace('|', '\\|')
for line in (G / 'scripts/GMVector_Tools/GMVector_Tools.gml').read_text(encoding='utf-8').split('\n'):
    title = re.match(r'// -{20,} (.+)$', line)
    if title:
        out += f'\n### {TITLES[title[1].strip()]}\n'
    elif line.startswith('///'):
        block.append(line[3:].rstrip())
    elif block:
        text = '\n'.join(block)
        block = []
        name = re.search(r'@func (.+)', text)
        if not name or '@ignore' in text:
            continue
        parts = [clean(p) for p in re.split(r'\n\s*(?=@)', text)]
        out += f'\n**`{name[1].strip()}`**\n'
        for p in parts:
            if p.startswith('@desc '):
                out += f'\n{p[6:]}\n'
        rows = [re.match(r'@param \{([^}]+)\} (\S+) ?(.*)', p) for p in parts if p.startswith('@param')]
        out += '\n' * bool(rows) + ''.join(f'- `{m[2]}` ({m[1]}){": " + m[3] if m[3] else ""}\n' for m in rows)
        for p in parts:
            if p.startswith('@returns'):
                m = re.match(r'@returns \{([^}]+)\} ?(.*)', p)
                out += f'\nReturns {m[1]}{(" " if m[2].startswith("or ") else ": ") + m[2] if m[2] else ""}.\n'
MORE = {'vectorart_get_version': 'The version of GMVector.', 'vectorart_library_version': 'The version of ThorVG.', 'vectorart_is_ready': 'True, except for a moment at the start in browsers that load the extension late: then wait for it before the first file.',
        'vectorart_last_error_code': 'A `VectorArtError`.', 'vectorart_last_error': 'What went wrong last, in words.', 'vectorart_get_count': 'How many arts there are: to find forgotten ones.',
        'vectorart_font_remove': 'Forgets a font.', 'vectorart_shutdown': 'Frees everything. GameMaker calls it when the game ends.'}
spec = (G / 'extensions/GMVector/source/spec.gmidl').read_text(encoding='utf-8')
out += '\n### General\n\n'
for n, a, r in re.findall(r'^function (vectorart_\w+)\(([^)]*)\) : (\w+)', spec, re.M):
    out += f'- `{n}({", ".join(x.split(":")[0].strip() for x in a.split(",") if x.strip())})`: {MORE.pop(n)}\n'
assert not MORE, MORE
out += '\n### Constants\n\n'
for n, b in re.findall(r'^enum (\w+) : int32\n\{(.*?)\n\}', spec, re.M | re.S):
    out += f'- `{n}`: ' + ', '.join(f'`{x}`' for x in re.findall(r'^\s*(\w+) =', b, re.M)) + '\n'
out += '- `VectorArtLoop`: `Once`, `Loop`, `PingPong`\n'
p = ROOT / 'docs/GUIDE.md'
p.write_text(p.read_text(encoding='utf-8').split(MARK)[0] + MARK + out, encoding='utf-8', newline='\n')
print(len(re.findall(r'^\*\*`', out, re.M)), 'functions')
