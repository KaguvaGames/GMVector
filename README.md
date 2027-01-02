# GMVector

SVG pictures, Lottie animations and shapes of your own for GameMaker, sharp at every size, with [ThorVG](https://www.thorvg.org). Every function starts with `vectorart_`.

![A picture inside a picture inside a picture, still sharp 2,247 times closer](docs/pictures/zoom.jpg)

- **SVG and Lottie while the game runs:** `.svg`, `.json` and `.lottie`, from Included Files, downloads, buffers or strings.
- **Play Lottie:** speed, backwards, once, over and over, there and back, parts with a name, any single frame.
- **Change them:** colours, lines, alpha, position and angle of each named part, team colours, Lottie slots, themes and texts.
- **Touch them:** which part is under the mouse, to the pixel.
- **Draw your own:** curves, stars, arcs, gradients, dashed and partly drawn lines, texts, clips, masks, blend modes, blur and shadows.
- **Sprites from them:** make a sprite in the size that this screen needs.

```gml
// Create
coin = vectorart_load("coin.json");
vectorart_play(coin);
// Step
vectorart_update(coin);
// Draw
vectorart_draw(coin, x, y, 128, 128);
// Clean Up
vectorart_free(coin);
```

![The same picture small and large](docs/pictures/sharp.png)

[The guide](docs/GUIDE.md) explains every function. [Notes for developers](docs/HANDOFF.md) say how it is built and tested.

The demo also has pages that only show what is possible: pencils that draw a room before colour flows over it, one SVG file by day, at night and in winter, and a crowd of Lottie files. In the endless zoom, B shows a sprite beside it. `GMVECTOR_SHOW` set to `dive`, `beside`, `pencils`, `hours`, `faces`, `coins` or `deeper` writes that scene as raw pictures (1920x1080, 60 for each second) to the folder `vectorart_clip` of the save folder.

## When to use it

**A good choice for:**

- Menus, logos, maps and gauges that must be sharp on every screen size.
- SVG and Lottie files that are loaded while the game runs, also from players or your server.
- Pictures whose colours, texts or parts change during play, or that react to a touch on one part.

**Better with something else:**

- Enemies, particles, tiles and icons in one size: normal sprites are faster (under 1 µs to draw, against 8 µs on our Windows PC).
- An SVG picture that never changes: GameMaker can import many SVG files itself when the game is built.
- Text in Arabic or Hindi: the letters don't join correctly here, but GMHarfBuzz does it right.

## When a normal sprite is better

A picture is made by the processor and copied to the graphics card. A sprite is there already. So:

| | Use |
|---|---|
| An icon in one size, many enemies, particles, a tile | a sprite |
| An SVG that you have when you build the game, and that needs nothing from the list above | GameMaker's own SVG import (below) |
| Something that plays all the time, small, many copies | `vectorart_to_sprite` once, then draw the sprite |
| Menus, logos, maps, gauges: any size, any screen | GMVector. Standing still costs almost nothing |
| Long or large animations, which would need too much memory as sprites | GMVector |
| Files that players or your server bring | GMVector |
| Colours, texts and parts that change | GMVector |

## What it costs

Middle value of 60 rounds in milliseconds: making the picture in the background, then handing it to the graphics card. A picture that stands still costs neither.

| Windows PC (i7-7700HQ, 2017, Intel HD 630) | 64 x 64 | 128 x 128 | 256 x 256 | 512 x 512 | 1024 x 1024 |
|---|---:|---:|---:|---:|---:|
| rocket.svg, 3 KB: gradients, dashes | 0.34 + 0.09 | 0.49 + 0.11 | 0.93 + 0.15 | 2.26 + 0.98 | 7.11 + 3.86 |
| coin.json: a simple Lottie | 0.11 + 0.11 | 0.17 + 0.12 | 0.26 + 0.17 | 0.50 + 0.72 | 1.26 + 2.79 |
| loader.json: trimmed lines, a repeater, an expression | 0.25 + 0.11 | 0.34 + 0.12 | 0.64 + 0.16 | 1.62 + 0.65 | 5.39 + 2.72 |

| Mac mini (Apple M1) | 64 x 64 | 128 x 128 | 256 x 256 | 512 x 512 | 1024 x 1024 |
|---|---:|---:|---:|---:|---:|
| rocket.svg, 3 KB: gradients, dashes | 0.12 + 0.03 | 0.18 + 0.05 | 0.33 + 0.09 | 0.81 + 0.26 | 2.40 + 1.03 |
| coin.json: a simple Lottie | 0.03 + 0.03 | 0.05 + 0.04 | 0.08 + 0.09 | 0.19 + 0.27 | 0.53 + 0.97 |
| loader.json: trimmed lines, a repeater, an expression | 0.08 + 0.03 | 0.12 + 0.05 | 0.23 + 0.09 | 0.61 + 0.26 | 2.09 + 1.02 |

- **The size counts:** 1024 x 1024 has 16 times as many pixels as 256 x 256.
- **Standing still:** each `vectorart_draw` takes 8 microseconds on the PC and 4 on the Mac. A `draw_sprite` takes less than 1. So 100 still pictures cost less than a millisecond.
- **Memory:** 4 bytes for each pixel on the graphics card, and a few times that in normal memory.

`GMVECTOR_SPEED=1` measures the same on your own device, and so does the page "Speed" of the demo. On a real iPhone 13 and Pixel 9 a still picture took 6 and 8 microseconds for each draw, and rocket.svg at 256 x 256 took 1.1 + 0.4 and 0.7 + 0.9 ms. Expect several times as much on a cheap phone.

## Results of the tests

The demo tests itself: every function, wrong arguments, damaged files, changes in the background, and the colours of single pixels.

| | Result | On |
|---|---|---|
| Windows x64 | 374 checks passed, 0 failed | Windows 10 PC; again on a Windows 11 laptop on 2 January 2027 |
| macOS | 374 passed, 0 failed | Mac mini M1 |
| Linux x64 | 374 passed, 0 failed | Ubuntu 24.04, virtual machine; again on 2 January 2027 |
| HTML5 | 374 passed, 0 failed | Edge without a window; again on 2 January 2027 |
| Android arm64 | 374 passed, 0 failed | emulator with Android 15, on the Mac |
| iOS | 374 passed, 0 failed | simulator |
| iOS, real phone | 374 passed, 0 failed | iPhone 13 |
| Android, real phone | 374 passed, 0 failed | Pixel 9, Android 17 |

- **Compared with a browser:** the two SVG files as Edge draws them, and six frames of the Lottie files as [lottie-web](https://github.com/airbnb/lottie-web) does. The pictures differ by 0.2 to 1 of 255 levels, only at edges. `tests/compare.py` does it.
- **The C++ alone:** 709 checks passed, 0 failed, also with checks for memory faults and undefined behaviour switched on (`tests/run.sh`, on the Mac).
- **Damaged files:** 2.8 million in 15 minutes, made from our samples by changing bytes, cutting and mixing, with the same memory checks: no crash and no hang. Earlier runs found faults in ThorVG and its script engine; `tools/vendor.py` repairs them, and the changed places are marked in the sources (`tests/fuzz_many.sh`).

![GMVector and the browser](docs/pictures/compare.png)

**Never tried:** a tablet, a cheap or older phone, an Intel Mac, 32-bit and x86 Android, Firefox, Safari and Chrome, games compiled with YYC, and Lottie files of many different tools: most of our samples are our own.

## Install

Copy these into your project: the extensions `GMVector` and `ExtensionCore`, and the scripts `GMVector_API`, `GMVector_Tools`, `ExtensionCore_api` and `ExtensionCore_exports`. GameMaker 2024.14.

With the game, give the text of [LICENSE-THIRD-PARTY.txt](LICENSE-THIRD-PARTY.txt).

It adds to a game:

| Windows | macOS (both processors) | Linux | Android, each processor | HTML5 |
|---|---|---|---|---|
| 1.3 MB | 3.4 MB | 2.0 MB | 1.9 to 2.8 MB | 0.5 MB, 0.4 MB gzipped |

## Limits

- **SVG** as in SVG Tiny 1.2 with some more: no animation, no scripts, only simple style sheets, and of the filters only the blur. Something missing? Save it as "Plain SVG", with texts as paths.
- **Lottie:** no sound, no 3D, no state machines. A `.json` must have its pictures inside. Most expressions work, not all.
- **Texts need a font** that you give. The fonts of the system aren't used, and scripts that join letters (Arabic, Hindi) come out wrong.
- **In the background,** a new picture can come a frame late. `art.background = false` waits for it.
- **HTML5** has no second thread here: making a picture takes time from the game.
- A picture has at most 8192 x 8192 pixels, a file 64 MB. [More in the guide](docs/GUIDE.md#what-files-can-hold).

## What GameMaker does itself

Looked up in December 2026, in the manual, the release notes and YoYo's bug list.

**SVG:** since 2024.11 the IDE imports SVG files, as a bitmap or as a "vector sprite" made of triangles. The release notes of 2026.0 say "some SVG images". This happens when the game is built. For a picture that you have then, and that never changes, it needs no extension and is faster than this one. It doesn't do this:

- `sprite_add` doesn't load SVG files while the game runs.
- Vector sprites can't be resized in the editor and have no nine-slice.
- You can't change or touch the parts of a picture, or draw paths with gradients in code.

**Lottie:** nothing, neither in the IDE nor in the runtime. YoYo's repositories on GitHub have no extension for SVG or Lottie.

## Other tools

- [ThorVG-GameMaker](https://github.com/BenjaminHalko/ThorVG-GameMaker) by Benjamin Halko, an early version (0.1.1, 2025) without a licence. None of its code is in here.
- [SVG Loader for GameMaker](https://meseta.itch.io/gm-svg) by meseta reads simple SVG files in GML.
- For Rive files there is our GMRive, for Spine GameMaker itself.

We found no Lottie extension on itch.io or in web searches, but one may exist.

## The name

The functions start with `vectorart_`, as GameMaker already has functions with `vector_`, for its vector sprites. No built-in name starts with `vectorart_`.

GMVector is not made, endorsed by or connected with ThorVG, LottieFiles, Airbnb, the Lottie Animation Community or YoYo Games. Their names only say what it works with. We found no naming rules of ThorVG or the Lottie format that forbid this.

## Demo

[source/GMVector_gml/GMVector.yyp](source/GMVector_gml/GMVector.yyp) starts with an endless zoom: four SVG pictures inside each other, drawn again in every frame.

| | |
|---|---|
| ![Lottie](docs/pictures/lottie.png) | ![Your own shapes](docs/pictures/shapes.png) |
| ![Touch](docs/pictures/touch.png) | ![Self-test](docs/pictures/tests.png) |

The pictures and animations are our own (`tools/make_samples.py`). The font is Noto Sans, SIL Open Font License 1.1.

## Support

GMVector is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## Licence

[LICENSE](LICENSE): free, also in games that you sell, with the line "Uses GMVector by Kaguva" in the credits.

Inside are, with [their licences](LICENSE-THIRD-PARTY.txt): ThorVG and RapidJSON (MIT), parts of FreeType (FreeType licence), JerryScript (Apache 2.0), LodePNG (zlib), libwebp (BSD), jpgd (public domain).
