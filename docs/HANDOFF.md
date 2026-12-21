# Notes for developers

## Where things are

E = `source/GMVector_gml/extensions/GMVector`, S = `E/source`.

| | |
|---|---|
| `S/spec.gmidl` | the functions. extgen makes `S/code_gen`, the script `GMVector_API` and most of `E/*.yy` from it |
| `S/src/core/art.*` | an art: loading, frames, elements, slots, recolouring, hit-testing. No GameMaker in it |
| `S/src/core/drawing.cpp` | drawings: paths, styles, groups, texts, clips, masks, effects |
| `S/src/core/paints.h` | the look into ThorVG's own structures |
| `S/src/native/GMVector_native.cpp` | the functions of the spec: checks of arguments, buffers, handles, the thread, callbacks |
| `S/third_party/thorvg` | ThorVG, patched. `tools/vendor.py` puts it there |
| `tools/web` | the same C++ as WebAssembly: `build_wasm.sh` (needs emsdk), `bridge.js`, `make_web.py` -> `E/GMVector.js` |
| `scripts/GMVector_Tools` | what games use: the struct `VectorArt`, surfaces, playing, styles, paths |
| `scripts/scr_va_*`, `objects/obj_va_app` | demo and self-test. `tools/gen_demo_yy.py` makes their .yy files |
| `tools/make_samples.py` | makes the demo's files |
| `tools/make_reference.py`, `make_licences.py` | the function list of the guide, LICENSE-THIRD-PARTY.txt |

## How it works

- **One thread** does all work of ThorVG, in order. Its stack has 8 MB, as files can nest deeply. On HTML5 the calls go straight through.
- **Pictures for the screen are wishes:** GML asks for size and frame, and a newer wish of the same art replaces the older one. `__vectorart_done` says when one is ready, `__vectorart_take` swaps it out, and GML copies it into a new buffer and a surface.
- **A still picture makes no native call:** GML compares size, frame and a flag for changes.
- **Elements** of files are numbers from 1, found by name. Drawings give their own.
- **Changes** of elements are kept in the art and put onto ThorVG's paints after each frame is built, as a Lottie frame overwrites them.
- **Recolouring** goes over all fills after each frame.
- **`.lottie`** is a zip file: our own small reader, with limits for what it unpacks.
- **Expressions** in Lottie files run in JerryScript, with limits for steps, calls and stack. One that goes too far is switched off.
- **iOS:** all extensions land in one program. `S/src/ios/hide_symbols.sh` makes ThorVG's names local, so another extension can have its own.

## The patches

`tools/vendor.py` holds all of them, with the reason for each, and stops when ThorVG's text has changed. Never edit `S/third_party/thorvg` by hand. For a newer ThorVG: change version and checksum there, run it, look at each patch that doesn't fit, then run all tests. Many of these faults could be reported to ThorVG. We haven't done that.

ThorVG is built without threads and without its file reader.

## Build

| | |
|---|---|
| glue code, after a change of the spec | `tools/mac/extgen.sh` (also puts the HTML5 fixes back) |
| Windows | `tools/windows/va_build.ps1`; with Igor and the self-test: `va_task.ps1` |
| Linux | `tools/linux/va_build.sh` (Ubuntu 22.04 for its older glibc) |
| macOS, with the self-test | `tools/mac/va_run_mac.sh` |
| Android | `tools/windows/va_android.ps1` or `tools/mac/va_android.sh`, then `va_apk.ps1` |
| iOS | `tools/mac/va_ios_build.sh`, then `va_ios_sim.sh` |
| HTML5 | `tools/web/build_wasm.sh`, then `run_web.sh` |

Never run `gm-cli resourcetool` on the project. Igor builds a copy, never this folder. Don't copy sources to a machine while it compiles them.

## Test

- `bash tests/run.sh` and `SAN=address,undefined bash tests/run.sh`: the C++ alone. It writes pictures (`.pam`).
- `python tests/compare.py <pictures> <lottie.min.js> <work folder>`: those pictures against a browser and lottie-web.
- `tests/fuzz_many.sh`: damaged files. `tests/again.sh` runs the ones that failed once more.
- The demo tests itself with `GMVECTOR_AUTOTEST=1`, `-autotest` or `?autotest=1`, writes `gmvector_autotest_log.txt` (last line `RESULT=PASS` or `FAIL`) and a picture of each page.
- `GMVECTOR_SPEED=1` or `-speed`: the measurements with 60 rounds. Let nothing else run.
- `VA_CHECKS` is the number of checks. A run that leaves something out is no pass.

## Traps that cost time

- `undefined` as an argument with a default gives the default. So `VectorArtStyle` has `undefined` as the default of `fill`.
- GML reads `[#c9d3e4` as access to a grid. Write `[ #c9d3e4`.
- ThorVG's partial drawing misses changes of colour: each picture is drawn completely.
- ThorVG's list of names in an SVG also holds parts that it has freed. We walk the living ones first.
- ThorVG accepts a damaged PNG and half of a damaged slot. We check both before.
- `far` and `near` are macros on Windows.
- HTML5: `buffer_set_surface` also binds the surface's texture at once, while the shapes drawn before it still wait in a queue. Without care those shapes (filled with a white pixel) get the picture as their filling. So `__vectorart_look` calls `draw_flush()` before, and draws the surface with no size after. The self-test checks it ("shapes around it").
- HTML5: numbers of freed surfaces are used again. A script that keeps one can meet somebody else's surface.
- Browsers have a stack of their own for WebAssembly calls (under 1 MB, not to be measured). The depth of scripts is counted there (`GMVECTOR_DEEPER`).
- A new buffer for each picture: on HTML5 the browser may read it later than `buffer_set_surface` returns.
- Names of Included Files in lower case, for Linux and iPhones.
