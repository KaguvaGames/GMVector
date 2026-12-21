"""Puts ThorVG's sources into the extension (source/third_party/thorvg), only the parts that are used, and patches them.

    python tools/vendor.py <thorvg-1.1.4.tar.gz>      from https://github.com/thorvg/thorvg/archive/refs/tags/v1.1.4.tar.gz

The patches (each stops the script when ThorVG's text has changed):
  1. ThorVG replaces the global operator new and delete. In an iOS game that would replace the game's own: removed.
  2. An expression that needs too much memory left the script engine in an endless loop: now that expression is switched off.
  3. An expression that never ends hung the game: it is stopped after GMVECTOR_SCRIPT_STEPS loops or calls.
  3b. A file can be loaded without running its expressions.
  4. Expressions with values of another kind than expected, or without arguments, broke memory.
  5. Faults that damaged files showed (tests/fuzz.cpp).
  6. Limits: points far outside the picture, dashes, pattern tiles, pieces of curves.
  7. More faults of damaged Lottie files, and a limit for blurs.
"""
import hashlib, pathlib, re, sys, tarfile

VERSION = '1.1.4'
SHA256 = 'efd8162187992d2ab33851a6da1668f05e2b5e725b307b344d2c1bdff44d7b0d'
ROOT = pathlib.Path(__file__).resolve().parents[1]
OUT = ROOT / 'source/GMVector_gml/extensions/GMVector/source/third_party/thorvg'
KEEP = re.compile(r'^(LICENSE|inc/thorvg\.h|src/common/.*|src/renderer/[^/]*|src/renderer/cpu_engine/.*'
                  r'|src/modules/(svg|raw|sfnt|lottie)/.*|src/modules/(png|jpg|webp)/static/.*)$')
DROP = re.compile(r'(meson\.build|\.ini)$')

CONFIG = '''// Which parts of ThorVG are built. tools/vendor.py writes this file.
#pragma once
#define THORVG_VERSION_STRING "%s"
#define THORVG_CPU_ENGINE_SUPPORT 1
#define THORVG_PARTIAL_RENDER_SUPPORT 1
#define THORVG_SVG_LOADER_SUPPORT 1
#define THORVG_LOTTIE_LOADER_SUPPORT 1
#define THORVG_LOTTIE_EXPRESSIONS_SUPPORT 1
#define THORVG_PNG_LOADER_SUPPORT 1
#define THORVG_JPG_LOADER_SUPPORT 1
#define THORVG_WEBP_LOADER_SUPPORT 1
#define THORVG_SFNT_LOADER_SUPPORT 1
#define THORVG_TTF_LOADER_SUPPORT 1
#define THORVG_OTF_LOADER_SUPPORT 1
// Not THORVG_FILE_IO_SUPPORT: a picture never opens files by itself, GameMaker gives it the bytes.
// Not THORVG_THREAD_SUPPORT: everything happens on GMVector's one thread.
#if defined(__x86_64__) || defined(_M_X64)
#define THORVG_AVX_SUPPORT 1   // used only on a processor that has it: ThorVG asks when it starts
#elif defined(__aarch64__) || defined(_M_ARM64) || defined(__ARM_NEON) || defined(__ARM_NEON__)
#define THORVG_NEON_SUPPORT 1
#endif

// The limits for expressions in Lottie files (scripts): how much stack, and how many loops and calls, one expression may use.
#define JERRY_VM_HALT 1
#ifdef __EMSCRIPTEN__
#define JERRY_STACK_LIMIT (512)
#else
#define JERRY_STACK_LIMIT (1024)
#endif
#define GMVECTOR_SCRIPT_STEPS 200000
#ifdef __cplusplus
extern void* gmvector_script_escape;        // a jmp_buf while an expression runs
extern unsigned gmvector_script_calls;      // how many calls it still has
extern bool gmvector_expressions;           // whether files that are loaded now may run their expressions
#endif
// Browsers have a stack of their own that can't be measured, less than 1 MB: there the depth of the calls is counted.
#if defined(__cplusplus) && defined(__EMSCRIPTEN__)
extern unsigned gmvector_script_depth;
struct gmvector_deeper
{
    unsigned was;
    explicit gmvector_deeper(unsigned n) : was(gmvector_script_depth) { gmvector_script_depth += n; }
    ~gmvector_deeper() { gmvector_script_depth = was; }
};
#define GMVECTOR_DEEPER(n) gmvector_deeper gmvector_here(n)
#define GMVECTOR_TOO_DEEP (gmvector_script_depth > 1000)
#else
#define GMVECTOR_DEEPER(n) static_cast<void>(0)
#define GMVECTOR_TOO_DEEP false
#endif
'''

FILES = {}  # name -> bytes


def replace(path, old, new, count=1):
    t = FILES[path].decode('utf-8')
    if t.count(old) != count:
        sys.exit(f'vendor.py: ThorVG has changed: {path}: {old[:70]!r} is there {t.count(old)} times, not {count}')
    FILES[path] = t.replace(old, new).encode('utf-8')


def patch():
    # 1
    p = 'src/renderer/tvgInitializer.cpp'
    t = FILES[p].decode('utf-8')
    at = t.index('void* operator new(std::size_t size)')
    rest = t[at:]
    if len(re.findall(r'^void\*? operator', rest, re.M)) != 4 or 'namespace' in rest:
        sys.exit('vendor.py: tvgInitializer.cpp has changed')
    FILES[p] = (t[:at].rstrip() + '\n').encode('utf-8')

    # 2
    replace('src/modules/lottie/jerryscript/jerry-core/jrt/jrt-fatals.cpp',
            '  /* to make compiler happy for some RTOS: \'control reaches end of non-void function\' */\n',
            '  if (gmvector_script_escape) longjmp(*static_cast<jmp_buf*>(gmvector_script_escape), 1); // GMVector: tools/vendor.py\n'
            '  /* to make compiler happy for some RTOS: \'control reaches end of non-void function\' */\n')
    replace('src/modules/lottie/jerryscript/jerry-core/jrt/jrt-fatals.cpp', '#include "jrt.h"\n',
            '#include "jrt.h"\n\n#include <csetjmp>\nvoid* gmvector_script_escape = nullptr;\nunsigned gmvector_script_calls = 0;\nunsigned gmvector_script_depth = 0;\n')

    # 2 and 3
    f = 'src/modules/lottie/tvgLottieExpressions.cpp'
    replace(f, '''    auto& context = this->context();

    buildGlobal(context, frameNo, exp);
''', '''    auto& context = this->context();

    // GMVector (tools/vendor.py): an expression without end or with too much memory is stopped and switched off
    jmp_buf escape;
    gmvector_script_escape = &escape;
    if (setjmp(escape)) {
        gmvector_script_escape = nullptr;
        exp->disabled = true;
        jerry_port_context_free();
        delete(contexts.first());
        contexts.clear();  // the next expression makes a new one
        return jerry_undefined();
    }
    volatile int here;
    gmvector_script_begin((uintptr_t)&here);

    buildGlobal(context, frameNo, exp);
''')
    replace(f, '    if (jerry_value_is_exception(eval)) {\n        TVGERR("LOTTIE", "Failed to dispatch',
            '    gmvector_script_escape = nullptr;\n    if (jerry_value_is_exception(eval)) {\n        TVGERR("LOTTIE", "Failed to dispatch')
    replace(f, '#ifdef THORVG_THREAD_SUPPORT\n    #include "jerryscript-port.h"\n#endif\n',
            '#include <csetjmp>\n#include "jerryscript-port.h"\nvoid gmvector_script_begin(uintptr_t stack);\n')
    # the engine counts its loops (vm.cpp); calls and steps of regular expressions pass through the check of the stack
    h = 'src/modules/lottie/jerryscript/jerry-core/ecma/base/ecma-helpers.cpp'
    replace(h, '  volatile int __sp;\n  return (uintptr_t) (JERRY_CONTEXT (stack_base) - (uintptr_t) &__sp);\n} /* ecma_get_current_stack_usage */\n',
            '''  if (gmvector_script_escape && (gmvector_script_calls == 0 || --gmvector_script_calls == 0))
  {
    return UINTPTR_MAX;  /* GMVector: too many calls, the same error as a full stack */
  }
  if (GMVECTOR_TOO_DEEP)
  {
    return UINTPTR_MAX;
  }
  volatile int __sp;
  uintptr_t here = (uintptr_t) &__sp;
  return JERRY_CONTEXT (stack_base) > here ? JERRY_CONTEXT (stack_base) - here : 0;
} /* ecma_get_current_stack_usage */

static ecma_value_t
gmvector_too_long (void *user_p)
{
  JERRY_UNUSED (user_p);
  return ECMA_VALUE_TRUE;
}

/* GMVector (tools/vendor.py): called before each expression */
void
gmvector_script_begin (uintptr_t stack)
{
  JERRY_DEFINE_CURRENT_CONTEXT ();
  JERRY_CONTEXT (stack_base) = stack;
  JERRY_CONTEXT (vm_exec_stop_cb) = gmvector_too_long;
  JERRY_CONTEXT (vm_exec_stop_user_p) = NULL;
  JERRY_CONTEXT (vm_exec_stop_frequency) = GMVECTOR_SCRIPT_STEPS;
  JERRY_CONTEXT (vm_exec_stop_counter) = GMVECTOR_SCRIPT_STEPS;
  gmvector_script_calls = GMVECTOR_SCRIPT_STEPS;
#ifdef __EMSCRIPTEN__
  gmvector_script_depth = 0;
#endif
}
''')
    j = 'src/modules/lottie/jerryscript/jerry-core/'
    replace(j + 'ecma/base/ecma-globals.h', '#define ECMA_CHECK_STACK_USAGE_RETURN(RETURN_VALUE)               \\\n  do ', '#define ECMA_CHECK_STACK_USAGE_RETURN(RETURN_VALUE)               \\\n  GMVECTOR_DEEPER (10);                                           \\\n  do ')
    for x, n in (('ecma/operations/ecma-regexp-object.cpp', 1), ('parser/js/js-lexer.cpp', 10)):
        a = '#if (JERRY_STACK_LIMIT != 0)\n  if (JERRY_UNLIKELY (ecma_get_current_stack_usage () >'
        replace(j + x, a, a.replace('\n', f'\n  GMVECTOR_DEEPER ({n});\n'))
    replace('src/modules/lottie/tvgLottieBuilder.h', 'exps = LottieExpressions::instance();',
            'exps = gmvector_expressions ? LottieExpressions::instance() : nullptr;  // GMVector: tools/vendor.py')
    replace('src/modules/lottie/tvgLottieBuilder.h', 'LottieExpressions::retrieve(exps);', 'if (exps) LottieExpressions::retrieve(exps);')

    # 4. Expressions with values of another kind than expected (a word for a number, a missing argument) read and wrote wild memory
    a = 'src/modules/lottie/jerryscript/jerry-core/api/jerryscript.cpp'
    replace(a, '  return (float) ecma_get_number_from_value (value);\n',
            '  return ecma_is_value_number (value) ? (float) ecma_get_number_from_value (value) : 0.0f;  /* GMVector: tools/vendor.py */\n')
    for k in ('int32', 'uint32'):
        replace(a, f'  return ecma_number_to_{k} (ecma_get_number_from_value (value));\n',
                f'  return ecma_is_value_number (value) ? ecma_number_to_{k} (ecma_get_number_from_value (value)) : 0;  /* GMVector */\n')
    replace(a, '  ecma_string_t *str_p = ecma_op_to_string (value);\n  return ecma_make_string_value (str_p);\n',
            '  ecma_string_t *str_p = ecma_is_value_exception (value) ? NULL : ecma_op_to_string (value);\n'
            '  if (str_p == NULL)  /* GMVector: it has no text, or making it failed */\n  {\n'
            '    if (jcontext_has_pending_exception ())\n    {\n      jcontext_release_exception ();\n    }\n'
            '    return ecma_make_magic_string_value (LIT_MAGIC_STRING__EMPTY);\n  }\n  return ecma_make_string_value (str_p);\n')
    replace(a, '  return ecma_string_get_length (ecma_get_string_from_value (value));\n',
            '  return ecma_is_value_string (value) ? ecma_string_get_length (ecma_get_string_from_value (value)) : 0;\n')
    replace(a, '  ecma_string_t *str_p = ecma_get_string_from_value (value);\n  return ecma_string_copy_to_buffer',
            '  if (!ecma_is_value_string (value))\n  {\n    return 0;\n  }\n  ecma_string_t *str_p = ecma_get_string_from_value (value);\n  return ecma_string_copy_to_buffer')
    guard = '  if (!ecma_is_value_object (object))  /* GMVector */\n  {\n    return ECMA_VALUE_UNDEFINED;\n  }\n'
    for old in ('  jerry_value_t ret_value = ecma_op_object_get (', '  ecma_value_t ret_value = ecma_op_object_get_by_index (',
                '  return jerry_return (ecma_op_object_put (', '  ecma_value_t ret_value = ecma_op_object_put_by_index ('):
        replace(a, old, guard + old)
    replace('src/modules/lottie/jerryscript/jerry-core/ecma/operations/ecma-function-object.cpp',
            '  ecma_value_t ret_value = native_function_p->native_handler_cb (&call_info, arguments_list_p, arguments_list_len);\n',
            '''  /* GMVector: the functions of ThorVG read their arguments without a look at how many there are */
  ecma_value_t padded[8];
  if (arguments_list_len < 8)
  {
    for (uint32_t i = 0; i < 8; i++)
    {
      padded[i] = i < arguments_list_len ? arguments_list_p[i] : ECMA_VALUE_UNDEFINED;
    }
    arguments_list_p = padded;
  }
  ecma_value_t ret_value = native_function_p->native_handler_cb (&call_info, arguments_list_p, arguments_list_len);
''')
    replace(f, '    for (int o = 0; o < octaves; ++o) {', '    for (int o = 0; o < octaves && o < 16; ++o) {  // GMVector: a limit', 2)
    replace(f, '        for (int i = 0; i < repeat; ++i) {', '        for (int i = 0; i < repeat && i < 10000; ++i) {')

    # 5. Damaged files
    replace('src/modules/lottie/tvgLottieBuilder.cpp', '                    auto len2 = strlen(font->name);\n',
            '                    if (!font->name) continue;  // GMVector\n                    auto len2 = strlen(font->name);\n')

    b = 'src/modules/lottie/tvgLottieBuilder.cpp'
    replace(b, '    auto ptsCnt = star->ptsCnt(frameNo, tween, exps);\n',
            '    auto ptsCnt = star->ptsCnt(frameNo, tween, exps);\n    if (!(ptsCnt >= 1.0f && ptsCnt <= 5000.0f)) return;  // GMVector\n')
    replace(b, '    auto ptsCnt = int(floor(star->ptsCnt(frameNo, tween, exps)));\n',
            '    auto ptsCount = star->ptsCnt(frameNo, tween, exps);\n    if (!(ptsCount >= 1.0f && ptsCount <= 5000.0f)) return;  // GMVector\n    auto ptsCnt = int(floor(ptsCount));\n')
    replace(b, '    r.cnt = static_cast<int>(repeater->copies(frameNo, tween, exps));\n',
            '    auto copies = repeater->copies(frameNo, tween, exps);\n    r.cnt = copies > 0.0f ? static_cast<int>(copies < 1000.0f ? copies : 1000.0f) : 0;  // GMVector\n')
    replace(b, '    auto frequency = zigzag->frequency(frameNo, tween, exps);\n',
            '    auto frequency = zigzag->frequency(frameNo, tween, exps);\n    frequency = frequency < 0 ? 0 : frequency > 1000 ? 1000 : frequency;  // GMVector\n')
    replace('src/modules/lottie/tvgLottieParser.cpp', '            if (!strcmp(font->family, glyph->family)',
            '            if (!font->family || !font->style || !glyph->family || !glyph->style) continue;  // GMVector\n            if (!strcmp(font->family, glyph->family)')
    replace('src/renderer/cpu_engine/tvgSwFill.cpp', '    auto i = static_cast<int32_t>(pos * (SW_COLOR_TABLE - 1) + 0.5f);\n',
            '    if (!(pos > -1e6f && pos < 1e6f)) pos = pos > 0.0f ? 1e6f : pos < 0.0f ? -1e6f : 0.0f;  // GMVector: numbers that are none\n'
            '    auto i = static_cast<int32_t>(pos * (SW_COLOR_TABLE - 1) + 0.5f);\n')

    # 6. Points far outside the picture made it look for hours for the lines between them; dashes and tiles without number
    r = 'src/renderer/cpu_engine/tvgSwRle.cpp'
    replace(r, '#include <limits.h>\n', '#include <limits.h>\n#include <algorithm>\n')
    replace(r, 'static bool _decomposeOutline(RleWorker& rw)\n{\n',
            '// GMVector: nothing is further away than 32768 pixels\nstatic inline SwPoint _near(const SwPoint& p)\n{\n'
            '    constexpr int32_t edge = 32768 * 64;\n    return {std::clamp(p.x, -edge, edge), std::clamp(p.y, -edge, edge)};\n}\n\n'
            'static bool _decomposeOutline(RleWorker& rw)\n{\n')
    replace(r, 'start = UPSCALE(*pts)', 'start = UPSCALE(_near(*pts))')
    replace(r, 'UPSCALE(*pts++)', 'UPSCALE(_near(*pts++))', 2)
    replace(r, 'UPSCALE(pts[0]), UPSCALE(pts[1]), UPSCALE(pts[2])', 'UPSCALE(_near(pts[0])), UPSCALE(_near(pts[1])), UPSCALE(_near(pts[2]))')
    h = 'src/renderer/cpu_engine/tvgSwShape.cpp'
    replace('src/renderer/cpu_engine/tvgSwCommon.h', '    bool curOpGap = false;\n    bool move = true;\n};', '    bool curOpGap = false;\n    bool move = true;\n    int budget = 100000;  // GMVector: no more dashes than this in a shape\n};')
    replace(h, '        while (len - dash.curLen > DASH_PATTERN_THRESHOLD) {', '        while (len - dash.curLen > DASH_PATTERN_THRESHOLD && --dash.budget > 0) {')
    replace(h, '        while ((len - dash.curLen) > DASH_PATTERN_THRESHOLD) {', '        while ((len - dash.curLen) > DASH_PATTERN_THRESHOLD && --dash.budget > 0) {')
    # longer and longer steps: 60 points at a time was slow for many dashes
    replace('src/renderer/cpu_engine/tvgSwStroke.cpp', 'border->pts.grow(newPts * 20);', 'border->pts.grow(std::max(newPts * 20, border->pts.count / 2));')
    # a curve in each of 100000 dashes, and many pieces for each curve
    replace('src/renderer/cpu_engine/tvgSwStroke.cpp', 'const Point& ctrl2, const Point& to)\n{\n    Point bezStack[37];',
            'const Point& ctrl2, const Point& to)\n{\n    if (stroke.borders[0]->pts.count > 1000000 || stroke.borders[1]->pts.count > 1000000) {  // GMVector\n'
            '        stroke.center = to;\n        return;\n    }\n    auto splits = 0;\n\n    Point bezStack[37];')
    # a curve that ends very far away was split without end: only the depth was limited
    replace('src/renderer/cpu_engine/tvgSwStroke.cpp', 'if (valid > 0 && arc < limit) {', 'if (valid > 0 && arc < limit && ++splits < 2000) {')
    # the length of a curve with huge numbers never got exact enough
    k = 'src/common/tvgMath.cpp'
    replace(k, 'float _bezLength(const Bezier& cur, LengthFunc lineLengthFunc)\n', 'float _bezLength(const Bezier& cur, LengthFunc lineLengthFunc, int deep = 0)\n')
    replace(k, '    if (fabsf(len - chord) > BEZIER_EPSILON) {', '    if (deep < 12 && fabsf(len - chord) > BEZIER_EPSILON) {')
    replace(k, 'return _bezLength(left, lineLengthFunc) + _bezLength(right, lineLengthFunc);', 'return _bezLength(left, lineLengthFunc, deep + 1) + _bezLength(right, lineLengthFunc, deep + 1);')
    replace('src/modules/svg/tvgSvgBuilder.cpp', '    auto contentTransform = _patternContentTransform(pat, bbox, cell);\n',
            '    if (cols < 1 || rows < 1 || float(cols) * float(rows) > 20000.0f) return nullptr;  // GMVector\n\n'
            '    auto contentTransform = _patternContentTransform(pat, bbox, cell);\n')

    # 7. Damaged Lottie files: an expression without text, letters on a path without points, a layer whose children are no layers; huge blurs
    e = 'src/modules/lottie/tvgLottieExpressions.cpp'
    replace(e, '    volatile int here;\n    gmvector_script_begin(', '    if (!exp->code) return jerry_undefined();\n    volatile int here;\n    gmvector_script_begin(')
    o = 'src/modules/lottie/tvgLottieModifier.cpp'
    replace(o, 'float outerRoundness, bool hasRoundness)\n{\n', 'float outerRoundness, bool hasRoundness)\n{\n    if (in.pts.count < 4) return;  // GMVector: a star without corners\n')
    replace(o, 'i < in.pts.count; i += 6) {', 'i + 2 < in.pts.count; i += 6) {')
    replace(o, '(i < in.pts.count - start) ?', '(i < in.pts.count - start && i + 5 < in.pts.count) ?', 2)
    m = 'src/modules/lottie/tvgLottieModel.cpp'
    replace(m, 'Point LottieTextFollowPath::position(float lenSearched, float& angle)\n{\n',
            'Point LottieTextFollowPath::position(float lenSearched, float& angle)\n{\n'
            '    if (path.cmds.empty() || path.pts.empty() || !(totalLen > 0.0f) || !(fabsf(lenSearched) < 1e9f)) {\n'
            '        angle = 0.0f;\n        return path.pts.empty() ? Point{} : path.pts[0];\n    }\n')
    replace(m, 'while (lenSearched < 0.0f) lenSearched += totalLen;', 'if (lenSearched < 0.0f) lenSearched = fmodf(lenSearched, totalLen) + totalLen;')
    replace(m, 'while (lenSearched > totalLen) lenSearched -= totalLen;', 'if (lenSearched > totalLen) lenSearched = fmodf(lenSearched, totalLen);')
    b = 'src/modules/lottie/tvgLottieBuilder.cpp'
    replace(b, '        auto child = static_cast<LottieLayer*>(*c);\n        if (!child->matteSrc) updateLayer(comp, precomp->scene, child, frameNo',
            '        if ((*c)->type != LottieObject::Layer) continue;\n'
            '        auto child = static_cast<LottieLayer*>(*c);\n        if (!child->matteSrc) updateLayer(comp, precomp->scene, child, frameNo', 1)
    replace(b, '        auto child = static_cast<LottieLayer*>(*p);\n\n        //attach the precomp layer.',
            '        if ((*p)->type != LottieObject::Layer) continue;\n        auto child = static_cast<LottieLayer*>(*p);\n\n        //attach the precomp layer.')
    replace(b, '                if (p > parent->children.begin()) {', '                if (p > parent->children.begin() && (*(p - 1))->type == LottieObject::Layer) {')
    w = 'src/renderer/cpu_engine/tvgSwPostEffect.cpp'
    replace(w, '    if (tvg::zero(sigma)) return 0;\n', '    if (!(sigma > 0.0f) || tvg::zero(sigma)) return 0;\n    sigma = std::min(sigma, 250000.0f);  // GMVector: 500 pixels\n')


def main():
    data = pathlib.Path(sys.argv[1]).read_bytes()
    if hashlib.sha256(data).hexdigest() != SHA256:
        sys.exit('vendor.py: this is not the file that was checked')
    with tarfile.open(sys.argv[1]) as tar:
        for m in tar:
            name = m.name.split('/', 1)[-1]
            if m.isfile() and KEEP.match(name) and not DROP.search(name):
                FILES[name] = tar.extractfile(m).read().replace(b'\r\n', b'\n')
    FILES['config.h'] = (CONFIG % VERSION).encode()
    patch()
    for p in [p for p in OUT.rglob('*') if p.is_file() and p.relative_to(OUT).as_posix() not in FILES]:
        p.unlink()
    n = 0
    for name, data in FILES.items(): # only what differs: the others needn't be compiled again
        p = OUT / name
        if not p.exists() or p.read_bytes() != data:
            p.parent.mkdir(parents=True, exist_ok=True)
            p.write_bytes(data)
            n += 1
    (OUT.parent / 'VERSION.txt').write_text(
        f'ThorVG {VERSION}, https://github.com/thorvg/thorvg/archive/refs/tags/v{VERSION}.tar.gz\nsha256 {SHA256}\n'
        'Only the parts that GMVector uses, changed as tools/vendor.py says.\n', encoding='utf-8', newline='\n')
    print(len(FILES), 'files,', n, 'written')


main()
