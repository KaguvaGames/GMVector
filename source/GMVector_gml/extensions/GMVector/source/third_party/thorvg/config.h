// Which parts of ThorVG are built. tools/vendor.py writes this file.
#pragma once
#define THORVG_VERSION_STRING "1.1.4"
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
