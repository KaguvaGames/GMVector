# GMVector guide

- [The idea](#the-idea)
- [Loading](#loading)
- [Drawing](#drawing)
- [Playing a Lottie animation](#playing-a-lottie-animation)
- [Changing what is in a file](#changing-what-is-in-a-file)
- [Mouse and touch](#mouse-and-touch)
- [Slots and themes](#slots-and-themes)
- [Your own drawings](#your-own-drawings)
- [Fonts](#fonts)
- [Speed](#speed)
- [What files can hold](#what-files-can-hold)
- [Errors](#errors)
- [Files from players](#files-from-players)
- [All functions](#all-functions)

## The idea

An **art** is an SVG picture, a Lottie animation, or a drawing of your own. All three work the same way.

```gml
// Create
coin = vectorart_load("coin.json");     // an Included File
if (coin == undefined) show_debug_message(vectorart_last_error());
else vectorart_play(coin);

// Step
if (coin != undefined) vectorart_update(coin);

// Draw
if (coin != undefined) vectorart_draw(coin, x, y, 128, 128);

// Clean Up
vectorart_free(coin);
```

`vectorart_draw` asks for a picture in the size it needs, puts it into a surface and draws that. While size, frame and content stay the same, it uses the surface again. That is why a picture that stands still costs almost nothing.

One art has one surface. If you draw the same art in two sizes in every frame, its picture is made twice in every frame. Load it twice, or [make a sprite](#speed).

## Loading

| What you have | What to call |
|---|---|
| a file: `.svg`, `.json`, `.lottie` | `vectorart_load(filename)` |
| a file in a buffer | `vectorart_load_buffer(buffer, [offset], [size])` |
| text, for example made in GML | `vectorart_load_string(text)` |
| a big file, without a pause | `vectorart_load_async(filename, callback)` |
| nothing yet | `vectorart_create(width, height)` |

```gml
vectorart_load_async("map.svg", function(_art, _error)
{
    if (_art == undefined) show_debug_message(_error);
    else map = _art;
});
```

On HTML5 the reading itself still happens in one go: browsers give this extension no second thread.

What an art tells you:

| | |
|---|---|
| `art.kind` | `VectorArtKind.Svg`, `.Lottie` or `.Drawing` |
| `art.width`, `art.height` | the size in the file. Positions and widths of elements are in these units |
| `art.frames`, `art.fps_file` | length and speed of a Lottie; 1 frame for the others |

A `.lottie` file is a package with several animations, pictures and themes. `vectorart_get_animations(art)` has the names, and `vectorart_load("faces.lottie", "sad")` loads one of them.

## Drawing

`vectorart_draw(art, x, y, [width], [height], [angle], [colour], [alpha])`

- Without a size it has the one of the file. With only a width it keeps its form.
- A negative width or height mirrors it.
- `art.origin_x` and `art.origin_y` say which part of it is at x, y: 0 to 1, so 0.5 and 0.5 is the middle.
- `vectorart_draw_fit(art, x, y, width, height, [cover])` puts it into a rectangle without stretching it.

**With a camera or a scaled GUI** the extension doesn't know how large a unit is on the screen. Tell it, or the picture is blurred:

```gml
coin.resolution = window_get_width() / camera_get_view_width(view_camera[0]);
```

**The picture is made in the background,** so it can be a frame late. For most games nobody sees that. Set `art.background = false` when it must be exact; then the game waits for it. The first picture is always waited for.

**For shaders** use `vectorart_get_surface(art, width, height)`. Its colours are multiplied with the alpha, so draw it with `gpu_set_blendmode_ext(bm_one, bm_inv_src_alpha)`.

Smooth changes of size make a new picture in every frame. For a short zoom, draw the surface scaled, or change `width` in steps.

## Playing a Lottie animation

```gml
vectorart_play(art);                                    // over and over
vectorart_play(art, VectorArtLoop.Once);                // to the end, then on_finish
vectorart_play(art, VectorArtLoop.PingPong, 10, 40);    // frames 10 to 39, there and back
vectorart_play_marker(art, "jump");                     // a part that has a name in the file
```

`vectorart_update(art)` in the Step event moves it on by the time that has passed. For slow motion or a fixed step give the seconds: `vectorart_update(art, 1 / 60)`.

| | |
|---|---|
| `art.frame` | where it is. Set it yourself for a dial, a door or a progress bar, without `vectorart_play` |
| `art.playing` | false stops it, true goes on |
| `art.rate` | 1; 2 is twice as fast, -1 backwards |
| `art.smooth` | true: pictures between the frames of the file too. False: only whole frames. A file with 30 frames a second is then made only 30 times a second |
| `art.on_finish`, `art.on_loop` | functions that get the art |

## Changing what is in a file

Give an element a name in your drawing program: an `id` in SVG, the name of a layer in Lottie. `vectorart_get_elements(art)` lists them.

```gml
vectorart_element_fill(ship, "window", c_yellow);
vectorart_element_stroke(ship, "hull", c_black, 3);
vectorart_element_alpha(ship, "glass", 0.5);
vectorart_element_visible(ship, "shield", false);
vectorart_element_transform(ship, "door", 0, -20, 15);  // moved up and turned
vectorart_element_reset(ship);                          // everything as in the file
```

Moving, turning and scaling come on top of what the file does. An element turns around its middle unless you give a pivot.

**Team colours:** `vectorart_recolour(ship, [c_red, c_blue])` makes everything blue that has exactly this red in the file, in gradients too. It costs a little for each picture that is made. Pictures (PNG, JPEG) inside a file keep their colours.

If a layer of a Lottie isn't there in a frame, `vectorart_element_get_bounds` gives `undefined`, and `vectorart_element_hit` false. Changes come back when the layer does.

## Mouse and touch

```gml
if (vectorart_hit(ship, mouse_x, mouse_y))                              // to the pixel
{
    if (vectorart_element_hit(ship, "window", mouse_x, mouse_y)) { }    // this part of it
}
```

Both use the place where the art was drawn last, with its angle and size. `vectorart_hit` looks into the picture that is on the screen, costs nothing worth speaking of, and counts what is fainter than `min_alpha` as empty. `vectorart_element_hit` asks the renderer and waits for it.

`vectorart_to_local(art, x, y)` gives the point in units of the file, for sliders and drawing tools.

For `vectorart_get_surface` or `vectorart_draw_fit` in the Draw GUI event use `device_mouse_x_to_gui(0)` in place of `mouse_x`.

## Slots and themes

A slot is a value that the maker of a Lottie file left open: a colour, a number, a position, a text.

```gml
vectorart_slot_colour(coin, "gold", c_aqua);
vectorart_slot_number(coin, "glow", 40);
vectorart_slot_vector(coin, "spark", 150, 150);
vectorart_slot_text(coin, "gain", "+250");
vectorart_slot_json(coin, "gold", "{\"a\":0,\"k\":[1,0,0,1]}");         // as in the file, animated ones too
vectorart_slots_reset(coin);
```

Give a slot the kind of value it has in the file. A `.lottie` can bring themes: `vectorart_theme(art, "night")`, and `""` takes it off. Themes change colours, numbers, positions and texts, not pictures.

## Your own drawings

```gml
gauge = vectorart_create(200, 200);
var _style = new VectorArtStyle(undefined, c_lime, 16);     // no fill, a green line
_style.cap = VectorArtCap.Round;
bar = vectorart_shape_add(gauge, new VectorArtPath().arc(100, 100, 80, 80, 225, -270), _style);
label = vectorart_text_add(gauge, "0 %", 100, 100, new VectorArtStyle(c_white), { size: 40, halign: fa_center, valign: fa_middle });
```

What you add stays in the drawing. You get a number for it, to change it later. Change only what is new: then only that costs time.

```gml
_style.trim_end = hp / hp_max;                              // how much of the line is drawn
vectorart_shape_set_style(gauge, bar, _style);
vectorart_text_set(gauge, label, string(hp));
```

All `vectorart_element_...` functions, `vectorart_hit` and `vectorart_draw` work with drawings too.

### Paths

`new VectorArtPath()` has these functions, and each gives the path back, so you can chain them:

| | |
|---|---|
| `move_to(x, y)`, `line_to(x, y)`, `close()` | |
| `curve_to(x1, y1, x2, y2, x, y)` | a curve with two control points |
| `quad_to(x1, y1, x, y)` | with one |
| `arc(x, y, radius_x, radius_y, from, sweep, [join])` | GameMaker's angles: 0 is right, 90 is up |
| `rect(x, y, width, height, [corner])`, `ellipse(x, y, radius_x, [radius_y])` | |
| `polygon([x, y, x, y...], [closed])`, `star(x, y, points, outer, inner, [angle])` | |
| `clear()` | starts again |

Everywhere a path is asked for, the text of an SVG path works too: `"M0 0 L100 0 L50 80 Z"`.

### Styles

`new VectorArtStyle([fill], [stroke], [stroke_width])`, and then its fields:

| | |
|---|---|
| `fill`, `stroke` | a colour, a gradient, or `undefined` for none |
| `fill_alpha`, `stroke_alpha`, `stroke_width` | |
| `cap`, `corners`, `miter` | ends (`VectorArtCap`), corners (`VectorArtJoin`), and how far a sharp corner may stick out |
| `dash`, `dash_offset` | `[10, 5]` = a line of 10, a gap of 5. Change the offset to make it run |
| `trim_start`, `trim_end` | only a part of the line: 0 to 1 |
| `even_odd` | holes where a path crosses itself |
| `stroke_first` | the fill lies over the line: good for texts |

Gradients: `vectorart_gradient_linear(x1, y1, x2, y2, stops)`, `vectorart_gradient_radial(x, y, radius, stops)`, `vectorart_gradient_conic(x, y, angle, stops)`, with stops as `[[0, c_red], [1, c_blue, 0.5]]`: place, colour, alpha.

### Groups, clips, masks, blur

- `vectorart_group_add(art)` gives a group. Give its number as the last argument of the add functions. A group moves, hides and fades as one.
- `vectorart_clip(art, element, path)` cuts an element or a group to a path.
- `vectorart_mask(art, element, by, [method])` uses another element as a mask: soft edges, or holes with `VectorArtMask.InvAlpha`.
- `vectorart_blend(art, element, VectorArtBlend.Multiply)` mixes it with what is under it in the same drawing. For blending with your game use `gpu_set_blendmode`.
- `vectorart_group_blur` and `vectorart_group_shadow` cost far more than shapes. Use them on things that change rarely.

## Fonts

ThorVG doesn't use the fonts of the system, so a text without a font isn't drawn. Add one, `.ttf` or `.otf`:

```gml
vectorart_font_add("Noto Sans", "notosans.ttf");            // before the file is loaded
```

SVG and Lottie files look for the name that they use themselves. If you can, turn texts into paths in your drawing program: then no font is needed.

Texts go from left to right, with one shape for each letter. Arabic, Hindi and other scripts that join their letters need another tool.

## Speed

A picture is made by the processor, then copied to the graphics card. Both grow with the number of pixels. The [README](../README.md#what-it-costs) has measured times. On your own device: the page "Speed" of the demo, and `vectorart_get_milliseconds(art)`.

**Use a sprite instead** when a size never changes, or for many copies:

```gml
spr_coin = vectorart_to_sprite(coin, 64, 64, 30, 32, 32);   // 30 images, origin in the middle
```

One sprite of 64 x 64 with 30 images takes 0.5 MB of memory on the graphics card, and can be drawn hundreds of times. A coin of 512 x 512 with 90 images takes 94 MB: that one is better played.

To make it faster:

- `art.smooth = false`
- a `resolution` below 1 for something large and soft
- no blur, no masks, no huge pictures inside a file
- play what is seen, and skip `vectorart_draw` for the rest

## What files can hold

**SVG:** paths, shapes, groups, gradients, patterns, clips, masks, texts, pictures inside the file, `<use>`, and simple style sheets. Of the filters only the Gaussian blur. No animation, no scripts, no `<foreignObject>`, no links to other files. That is about SVG Tiny 1.2; [ThorVG](https://www.thorvg.org) keeps the exact list. If something is missing, save it from Inkscape as "Plain SVG" or "Optimized SVG", with texts as paths.

**Lottie:** shapes, masks, mattes, texts, precompositions, repeaters, gradients, trim paths, blur, shadows, slots, markers, and most expressions. Pictures must be inside the file (`data:`) or in a `.lottie`: a `.json` that points to files beside it is drawn without them. No sound, no 3D, no state machines of `.lottie`.

**Limits:** a file 64 MB, a picture 8192 x 8192 pixels, 100000 elements, 100 groups inside each other, 100000 dashes for each line, a blur of 500 pixels.

## Errors

Functions that can fail return a negative number from `VectorArtError`, or `undefined` where you expect a struct. `vectorart_last_error()` says why in words.

```gml
if (vectorart_element_fill(ship, "windw", c_red) < 0) show_debug_message(vectorart_last_error());
```

A freed art, a wrong number or a damaged file gives an error, not a crash.

## Files from players

We gave the reader millions of damaged files, and it has limits against files that never end. A file made on purpose can still take long, for example one that repeats itself millions of times with `<use>`. If players send files to other players:

- check the size of the file first
- load it with `vectorart_load_async`
- pass `false` for `expressions`: these are small programs inside a Lottie

## All functions

<!-- made by tools/make_reference.py from the comments in GMVector_Tools.gml -->

### Load and free

**`vectorart_load(filename, [animation], [expressions])`**

Loads an SVG picture, a Lottie animation (.json) or a .lottie file. The game waits until it is read.

- `filename` (String): an Included File, or any other that the game can read
- `[animation]` (String): which one of a .lottie that has several ("" = its first)
- `[expressions]` (Bool): false: small programs inside a Lottie don't run

Returns Struct.VectorArt or undefined.

**`vectorart_load_buffer(buffer, [offset], [size], [animation], [expressions])`**

Loads a file that is in a buffer. The buffer can be deleted right after.

- `buffer` (Id.Buffer)
- `[offset]` (Real): in bytes
- `[size]` (Real): in bytes, -1 = to the end
- `[animation]` (String)
- `[expressions]` (Bool)

Returns Struct.VectorArt or undefined.

**`vectorart_load_string(text)`**

Loads an SVG or a Lottie that is in a string.

- `text` (String)

Returns Struct.VectorArt or undefined.

**`vectorart_load_async(filename, callback, [animation], [expressions])`**

Loads a file in the background: for big ones.

- `filename` (String)
- `callback` (Function): function(art, error). When it fails, art is undefined and error says why
- `[animation]` (String)
- `[expressions]` (Bool)

Returns Real: 0, or a negative VectorArtError: then the callback isn't called.

**`vectorart_free(art)`**

Frees an art and its surface.

- `art` (Struct.VectorArt): undefined is fine

Returns Real: a VectorArtError.

**`vectorart_exists(art)`**

- `art` (Struct.VectorArt)

Returns Bool.

**`vectorart_get_elements(art)`**

The names in the file: ids of an SVG, layers of a Lottie. For a drawing use the numbers that its functions gave you.

- `art` (Struct.VectorArt)

Returns Array<String>.

**`vectorart_get_markers(art)`**

The named parts of a Lottie, for vectorart_play_marker.

- `art` (Struct.VectorArt)

Returns Array<Struct>: { label, from, to }, in frames.

**`vectorart_get_slots(art)`**

What a Lottie lets you change: see vectorart_slot_colour and its neighbours.

- `art` (Struct.VectorArt)

Returns Array<String>.

**`vectorart_get_themes(art)`**

- `art` (Struct.VectorArt)

Returns Array<String>: of a .lottie.

**`vectorart_get_animations(art)`**

- `art` (Struct.VectorArt)

Returns Array<String>: of a .lottie: names for vectorart_load.

**`vectorart_get_milliseconds(art)`**

How long its last picture took to make, without the way to the graphics card.

- `art` (Struct.VectorArt)

Returns Real.

### Draw

**`vectorart_draw(art, x, y, [width], [height], [angle], [colour], [alpha])`**

Draws it, as sharp as the size asks for. Its picture is kept in a surface and only made again when the size, the frame or something in it changes: one that stands still costs as much as a sprite. Only in Draw events.

- `art` (Struct.VectorArt)
- `x` (Real): where its origin_x, origin_y is: the top left unless you changed them
- `y` (Real)
- `[width]` (Real): the size on the screen; undefined = the one of the file. Negative = mirrored
- `[height]` (Real): undefined = what the width needs to keep the form
- `[angle]` (Real): in degrees, against the clock
- `[colour]` (Constant.Colour)
- `[alpha]` (Real)

Returns Bool: false: nothing was drawn.

**`vectorart_draw_fit(art, x, y, width, height, [cover])`**

Draws it as big as a rectangle allows, in its middle, without stretching it. The origin doesn't matter here.

- `art` (Struct.VectorArt)
- `x` (Real): the rectangle's left side
- `y` (Real): its top
- `width` (Real)
- `height` (Real)
- `[cover]` (Bool): true: it fills the rectangle, and may stick out

Returns Bool.

**`vectorart_get_surface(art, [width], [height])`**

Its newest picture as a surface, for shaders and particles. Its colours are multiplied with its alpha: draw it with gpu_set_blendmode_ext(bm_one, bm_inv_src_alpha). Don't free it, and ask again in every Draw event.

- `art` (Struct.VectorArt)
- `[width]` (Real): in pixels
- `[height]` (Real)

Returns Id.Surface: -1 when there is none.

**`vectorart_to_buffer(art, width, height, [frame], [premultiplied])`**

A picture as a new buffer: 4 bytes for each pixel, red, green, blue, alpha. The game waits for it. Delete the buffer.

- `art` (Struct.VectorArt)
- `width` (Real): in pixels
- `height` (Real)
- `[frame]` (Real): the present one
- `[premultiplied]` (Bool): true: the colours are multiplied with the alpha

Returns Id.Buffer or a negative VectorArtError.

**`vectorart_to_sprite(art, width, height, [images], [origin_x], [origin_y], [from], [to])`**

Makes a sprite: the best choice for a size that never changes, and for many copies at once. The game waits for it. Free it with sprite_delete.

- `art` (Struct.VectorArt)
- `width` (Real): in pixels
- `height` (Real)
- `[images]` (Real): how many, spread over the animation
- `[origin_x]` (Real): in pixels
- `[origin_y]` (Real)
- `[from]` (Real): first frame
- `[to]` (Real): the frame after the last one

Returns Asset.GMSprite or a negative VectorArtError.

### Play

**`vectorart_play(art, [loop], [from], [to])`**

Plays a Lottie from the beginning, or a part of it. vectorart_update moves it on. art.playing = false stops it, true goes on; art.rate is its speed.

- `art` (Struct.VectorArt)
- `[loop]` (Enum.VectorArtLoop)
- `[from]` (Real): first frame
- `[to]` (Real): the frame after the last one

**`vectorart_play_marker(art, marker, [loop])`**

Plays the part of a Lottie that has this name.

- `art` (Struct.VectorArt)
- `marker` (String)
- `[loop]` (Enum.VectorArtLoop)

Returns Real: a VectorArtError.

**`vectorart_update(art, [seconds])`**

Moves a playing Lottie on. Call it once in a Step event.

- `art` (Struct.VectorArt)
- `[seconds]` (Real): the time since the last step

### Change what is in it

**`vectorart_element_visible(art, element, visible)`**

Shows or hides an element: an id of an SVG, a layer of a Lottie, or a number of a drawing.

- `art` (Struct.VectorArt)
- `element` (String\|Real)
- `visible` (Bool)

Returns Real: a VectorArtError.

**`vectorart_element_alpha(art, element, alpha)`**

- `art` (Struct.VectorArt)
- `element` (String\|Real)
- `alpha` (Real): 0 to 1, times the one of the file

Returns Real: a VectorArtError.

**`vectorart_element_fill(art, element, colour)`**

Fills everything of the element that is filled with one colour. undefined = as it was

- `art` (Struct.VectorArt)
- `element` (String\|Real)
- `colour` (Constant.Colour)

Returns Real: a VectorArtError.

**`vectorart_element_stroke(art, element, colour, [width])`**

The colour of its lines, and how wide they are. undefined = as it was

- `art` (Struct.VectorArt)
- `element` (String\|Real)
- `colour` (Constant.Colour)
- `[width]` (Real): in units of the file

Returns Real: a VectorArtError.

**`vectorart_element_transform(art, element, move_x, move_y, [angle], [xscale], [yscale], [pivot_x], [pivot_y])`**

Moves, turns and scales an element, on top of what the file does with it. All in units of the file.

- `art` (Struct.VectorArt)
- `element` (String\|Real)
- `move_x` (Real)
- `move_y` (Real)
- `[angle]` (Real): in degrees, against the clock
- `[xscale]` (Real)
- `[yscale]` (Real)
- `[pivot_x]` (Real): what it turns and grows around: the middle of the element unless you say both
- `[pivot_y]` (Real)

Returns Real: a VectorArtError.

**`vectorart_element_reset(art, [element])`**

Takes back what the vectorart_element functions changed.

- `art` (Struct.VectorArt)
- `[element]` (String\|Real): all of them

Returns Real: a VectorArtError.

**`vectorart_recolour(art, colours)`**

Changes colours wherever they are, in gradients too: team colours, for example. vectorart_recolour(ship, [c_red, c_blue, c_white, c_yellow]) makes red blue, and white yellow. [] = as it was

- `art` (Struct.VectorArt)
- `colours` (Array<Constant.Colour>): from, to, from, to...

Returns Real: a VectorArtError.

### Mouse and touch

**`vectorart_to_local(art, x, y)`**

From the room to units of the file, for the place where it was drawn last.

- `art` (Struct.VectorArt)
- `x` (Real)
- `y` (Real)

Returns Array<Real>: [x, y], or undefined when it wasn't drawn yet.

**`vectorart_hit(art, x, y, [min_alpha])`**

Is there something of its picture at this point, for example under the mouse? To the pixel, where it was drawn last.

- `art` (Struct.VectorArt)
- `x` (Real): in the room
- `y` (Real)
- `[min_alpha]` (Real): what is fainter doesn't count

Returns Bool.

**`vectorart_element_hit(art, element, x, y, [visible_only])`**

Is this element at the point, whatever lies over it? The game waits for the answer: ask vectorart_hit first.

- `art` (Struct.VectorArt)
- `element` (String\|Real)
- `x` (Real): in the room
- `y` (Real)
- `[visible_only]` (Bool): false: hidden ones count too

Returns Bool.

**`vectorart_element_get_bounds(art, element)`**

The rectangle around an element as it is now, in units of the file.

- `art` (Struct.VectorArt)
- `element` (String\|Real)

Returns Array<Real>: [x, y, width, height], or undefined when it isn't there in this frame.

### Slots and themes

**`vectorart_slot_colour(art, slot, colour, [alpha])`**

Gives a slot another colour. Slots are what the maker of a Lottie left open: vectorart_get_slots has their names.

- `art` (Struct.VectorArt)
- `slot` (String)
- `colour` (Constant.Colour)
- `[alpha]` (Real)

Returns Real: a VectorArtError.

**`vectorart_slot_number(art, slot, value)`**

- `art` (Struct.VectorArt)
- `slot` (String)
- `value` (Real): a width, an angle, an opacity from 0 to 100...

Returns Real: a VectorArtError.

**`vectorart_slot_vector(art, slot, x, y)`**

- `art` (Struct.VectorArt)
- `slot` (String)
- `x` (Real): of a position, or a scale from 0 to 100
- `y` (Real)

Returns Real: a VectorArtError.

**`vectorart_slot_text(art, slot, text)`**

Other words for a text that has a slot, in the look it has.

- `art` (Struct.VectorArt)
- `slot` (String)
- `text` (String)

Returns Real: a VectorArtError.

**`vectorart_slot_json(art, slot, json)`**

Any value, animated ones too: what the file has in "p", for example {"a":0,"k":[1,0,0,1]}

- `art` (Struct.VectorArt)
- `slot` (String)
- `json` (String)

Returns Real: a VectorArtError.

**`vectorart_slots_json(art, json)`**

Many slots at once, as tools write them: {"slot": {"p": ...}, ...}

- `art` (Struct.VectorArt)
- `json` (String)

Returns Real: a VectorArtError.

**`vectorart_slots_reset(art)`**

All slots as they are in the file.

- `art` (Struct.VectorArt)

Returns Real: a VectorArtError.

**`vectorart_theme(art, theme)`**

Another look that a .lottie file brings. "" = none

- `art` (Struct.VectorArt)
- `theme` (String)

Returns Real: a VectorArtError.

### Your own drawings

**`vectorart_create(width, height)`**

An empty drawing. Add shapes, texts and pictures to it, and draw it as every other art. What you add stays: change it with the number you get for it.

- `width` (Real): in units of your own: it can be drawn at every size
- `height` (Real)

Returns Struct.VectorArt or undefined.

**`VectorArtPath()`**

The outline of a shape. Its functions can be chained: new VectorArtPath().move_to(0, 0).line_to(9, 9).close() Angles are GameMaker's: 0 is right, 90 is up.

**`VectorArtStyle([fill], [stroke], [stroke_width])`**

How a shape or a text looks. Change its fields as you like, then give it to a shape: later changes need vectorart_shape_set_style.

- `[fill]` (Constant.Colour\|Struct): a colour, a gradient, or undefined: not filled
- `[stroke]` (Constant.Colour\|Struct): of its line, the same
- `[stroke_width]` (Real)

**`vectorart_gradient_linear(x1, y1, x2, y2, stops, [spread])`**

A gradient for a VectorArtStyle, in units of the drawing.

- `x1` (Real)
- `y1` (Real)
- `x2` (Real)
- `y2` (Real)
- `stops` (Array): [[0, colour, alpha], [1, colour, alpha]...]: 0 is the beginning, 1 the end; alpha can be left out
- `[spread]` (Enum.VectorArtSpread)

Returns Struct.

**`vectorart_gradient_radial(x, y, radius, stops, [spread], [focus_x], [focus_y])`**

- `x` (Real)
- `y` (Real)
- `radius` (Real)
- `stops` (Array)
- `[spread]` (Enum.VectorArtSpread)
- `[focus_x]` (Real): where it begins: the middle
- `[focus_y]` (Real)

Returns Struct.

**`vectorart_gradient_conic(x, y, angle, stops)`**

The colours go around a point, with the clock.

- `x` (Real)
- `y` (Real)
- `angle` (Real): where it begins, as GameMaker's angles
- `stops` (Array)

Returns Struct.

**`vectorart_shape_add(art, path, style, [group])`**

Adds a shape on top of what is there.

- `art` (Struct.VectorArt): made with vectorart_create
- `path` (Struct.VectorArtPath\|String): or the text of an SVG path: "M0 0 L10 10"
- `style` (Struct.VectorArtStyle)
- `[group]` (Real): from vectorart_group_add

Returns Real: the number of the shape, or a negative VectorArtError.

**`vectorart_shape_set_path(art, shape, path)`**

- `art` (Struct.VectorArt)
- `shape` (Real)
- `path` (Struct.VectorArtPath\|String)

Returns Real: a VectorArtError.

**`vectorart_shape_set_style(art, shape, style)`**

Another look for a shape or a text.

- `art` (Struct.VectorArt)
- `shape` (Real)
- `style` (Struct.VectorArtStyle)

Returns Real: a VectorArtError.

**`vectorart_group_add(art, [group])`**

A group holds other elements: move, hide, clip or blur them together.

- `art` (Struct.VectorArt)
- `[group]` (Real): the one it is in

Returns Real: its number, or a negative VectorArtError.

**`vectorart_font_add(name, filename)`**

Loads a font (.ttf or .otf) for texts in drawings, SVG and Lottie files. Files find it by the name they use for it.

- `name` (String)
- `filename` (String)

Returns Real: a VectorArtError.

**`vectorart_text_add(art, text, x, y, style, [options], [group])`**

Adds a text. Its letters are shapes: they can have gradients, and stay sharp.

- `art` (Struct.VectorArt)
- `text` (String)
- `x` (Real)
- `y` (Real)
- `style` (Struct.VectorArtStyle): its fill, and the colour and width of its line
- `[options]` (Struct): { font, size (24), halign, valign, box_width, box_height, wrap (a VectorArtWrap), letter_spacing (1), line_spacing (1), slant (0 to 0.5) }
- `[group]` (Real)

Returns Real: its number, or a negative VectorArtError.

**`vectorart_text_set(art, element, text)`**

- `art` (Struct.VectorArt)
- `element` (Real)
- `text` (String)

Returns Real: a VectorArtError.

**`vectorart_picture_add(art, source, x, y, [width], [height], [group])`**

Adds a PNG, JPEG or WebP picture.

- `art` (Struct.VectorArt)
- `source` (String\|Id.Buffer): the name of a file, or a buffer with one
- `x` (Real)
- `y` (Real)
- `[width]` (Real): 0 = what keeps its form
- `[height]` (Real)
- `[group]` (Real)

Returns Real: its number, or a negative VectorArtError.

**`vectorart_clip(art, element, path, [even_odd])`**

Only what is inside the path is drawn of an element or a group. undefined = everything again

- `art` (Struct.VectorArt)
- `element` (Real)
- `path` (Struct.VectorArtPath\|String)
- `[even_odd]` (Bool)

Returns Real: a VectorArtError.

**`vectorart_mask(art, element, by, [method])`**

An element or a group becomes the mask of another one. It isn't drawn any more, and goes when that one goes.

- `art` (Struct.VectorArt)
- `element` (Real)
- `by` (Real): the mask. 0 = none
- `[method]` (Enum.VectorArtMask)

Returns Real: a VectorArtError.

**`vectorart_blend(art, element, mode)`**

How an element mixes with what is under it in the same drawing.

- `art` (Struct.VectorArt)
- `element` (Real)
- `mode` (Enum.VectorArtBlend)

Returns Real: a VectorArtError.

**`vectorart_group_blur(art, group, amount)`**

Blurs a group. Effects add up until vectorart_group_clear_effects. They cost much more than shapes.

- `art` (Struct.VectorArt)
- `group` (Real)
- `amount` (Real): 0 to 200

Returns Real: a VectorArtError.

**`vectorart_group_shadow(art, group, colour, alpha, move_x, move_y, blur)`**

- `art` (Struct.VectorArt)
- `group` (Real)
- `colour` (Constant.Colour)
- `alpha` (Real)
- `move_x` (Real)
- `move_y` (Real)
- `blur` (Real)

Returns Real: a VectorArtError.

**`vectorart_group_clear_effects(art, group)`**

- `art` (Struct.VectorArt)
- `group` (Real)

Returns Real: a VectorArtError.

**`vectorart_remove(art, [element])`**

Takes an element out of a drawing, a group with all that is in it.

- `art` (Struct.VectorArt)
- `[element]` (Real): everything

Returns Real: a VectorArtError.

### General

- `vectorart_get_version()`: The version of GMVector.
- `vectorart_library_version()`: The version of ThorVG.
- `vectorart_is_ready()`: True, except for a moment at the start in browsers that load the extension late: then wait for it before the first file.
- `vectorart_last_error_code()`: A `VectorArtError`.
- `vectorart_last_error()`: What went wrong last, in words.
- `vectorart_get_count()`: How many arts there are: to find forgotten ones.
- `vectorart_font_remove(name)`: Forgets a font.
- `vectorart_shutdown()`: Frees everything. GameMaker calls it when the game ends.

### Constants

- `VectorArtError`: `Ok`, `InvalidHandle`, `InvalidArgument`, `InvalidFile`, `TooBig`, `OutOfMemory`, `NotSupported`, `NotFound`, `NothingDrawn`, `Internal`
- `VectorArtKind`: `Svg`, `Lottie`, `Drawing`
- `VectorArtCap`: `Butt`, `Round`, `Square`
- `VectorArtJoin`: `Miter`, `Round`, `Bevel`
- `VectorArtSpread`: `Pad`, `Reflect`, `Repeat`
- `VectorArtMask`: `None`, `Alpha`, `InvAlpha`, `Luma`, `InvLuma`
- `VectorArtBlend`: `Normal`, `Multiply`, `Screen`, `Overlay`, `Darken`, `Lighten`, `ColourDodge`, `ColourBurn`, `HardLight`, `SoftLight`, `Difference`, `Exclusion`, `Hue`, `Saturation`, `Colour`, `Luminosity`, `Add`
- `VectorArtWrap`: `None`, `Character`, `Word`, `Smart`, `Ellipsis`
- `VectorArtLoop`: `Once`, `Loop`, `PingPong`
