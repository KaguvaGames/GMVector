"""Writes the demo's .yy files and GMVector.yyp by hand (never gm-cli resourcetool): python tools/gen_demo_yy.py"""
import os, sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
G = os.path.join(ROOT, 'source', 'GMVector_gml')
sys.path.insert(0, os.path.join(ROOT, 'tools'))
from demo_templates import *

# event file -> (number, type)
EV = {"Create_0": (0, 0), "Step_0": (0, 3), "Draw_0": (0, 8), "Draw_64": (64, 8), "Draw_75": (75, 8), "CleanUp_0": (0, 12)}
d = os.path.join(G, 'objects', 'obj_va_app')
write(os.path.join(d, 'obj_va_app.yy'), object_yy('obj_va_app', [EV[f[:-4]] for f in sorted(os.listdir(d)) if f.endswith('.gml')], None))
SCRIPTS = ["scr_va_demo", "scr_va_pages", "scr_va_zoom", "scr_va_show", "scr_va_tests"]
for s in SCRIPTS + ['GMVector_Tools']:
    write(os.path.join(G, 'scripts', s, s + '.yy'), script_yy(s))
write(os.path.join(G, 'rooms', 'rm_va_demo', 'rm_va_demo.yy'), room_yy('rm_va_demo', ['obj_va_app']))

res = [("ExtensionCore", "extensions/ExtensionCore/ExtensionCore.yy"), ("GMVector", "extensions/GMVector/GMVector.yy")]
res += [(s, f"scripts/{s}/{s}.yy") for s in ["ExtensionCore_api", "ExtensionCore_exports", "GMVector_API", "GMVector_Tools"] + SCRIPTS]
res += [("obj_va_app", "objects/obj_va_app/obj_va_app.yy"), ("rm_va_demo", "rooms/rm_va_demo/rm_va_demo.yy")]
res += [(f, f"fonts/{f}/{f}.yy") for f in ["fnt_va", "fnt_va_mono"]]  # tools/make_fonts.py
files = [(f, n) for f in ["vectorart_demo"] for n in sorted(os.listdir(os.path.join(G, 'datafiles', f)))]
write(os.path.join(G, 'GMVector.yyp'), project_yy('GMVector', res, ['rm_va_demo'], files))
print('ok', len(res), 'resources')
