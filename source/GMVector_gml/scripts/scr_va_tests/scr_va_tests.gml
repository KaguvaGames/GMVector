// The self-test: every function, wrong input, damaged files, and what is on the screen. va_tests_step does a little of it in
// each frame, in a Draw event.

#macro VA_CHECKS 374 // all checks of the self-test
#macro VA_DIR "vectorart_demo/"

function va_tests_start()
{
    global.va_state = {
        lines: [], passed: 0, failed: 0, bad: 0, done: false, part: "", index: -1, at: 0, steps: [], wait: undefined, since: 0, seed: 1, shared: {}, began: current_time,
        parts: [
            ["Basics", va_basics], ["SVG", va_svg], ["Lottie", va_lottie], ["Playing", va_playing], ["Elements", va_elements], ["Colours", va_colours],
            ["Slots", va_slots], [".lottie and themes", va_themes], ["Paths", va_paths], ["Styles and gradients", va_styles], ["Groups, clips, masks", va_groups],
            ["Text", va_text], ["Pictures in drawings", va_pictures], ["Drawing", va_drawing], ["Where the mouse is", va_mouse], ["Sprites and buffers", va_sprites],
            ["In the background", va_background], ["Wrong input", va_wrong], ["Damaged files", va_damaged], ["Small programs in files", va_programs], ["Nothing left over", va_left]]
    };
}
function va_tests_step()
{
    var _t = global.va_state;
    if (_t.done) return;
    if (_t.wait != undefined)
    {
        var _ready = _t.wait();
        if (!_ready && current_time - _t.since < 60000) return;
        va_ok(_ready, "waited a minute in vain");
        _t.wait = undefined;
    }
    var _began = current_time;
    while (_t.wait == undefined && current_time - _began < 12)
    {
        if (_t.at < array_length(_t.steps))
        {
            var _step = _t.steps[_t.at];
            _t.at++;
            _step();
            continue;
        }
        if (_t.index >= 0) va_log($"{_t.part}: {_t.failed == _t.bad ? "ok" : "FAILED"}");
        _t.index++;
        if (_t.index >= array_length(_t.parts))
        {
            _t.done = true;
            va_log($"{_t.passed} passed, {_t.failed} failed, {(current_time - _t.began) div 1000} seconds");
            return;
        }
        _t.part = _t.parts[_t.index][0];
        _t.bad = _t.failed;
        _t.at = 0;
        _t.steps = [_t.parts[_t.index][1]];
    }
}
function va_log(_line)
{
    array_push(global.va_state.lines, _line);
    show_debug_message("GMV: " + _line);
}
function va_ok(_good, _what)
{
    if (_good)
    {
        global.va_state.passed++;
        return true;
    }
    global.va_state.failed++;
    va_log($"  FAILED: {_what}   [{vectorart_last_error_code()} {vectorart_last_error()}]");
    return false;
}
/// It must fail with this code, and say something
function va_bad(_result, _code, _what)
{
    va_ok(_result == _code && vectorart_last_error_code() == _code && vectorart_last_error() != "", $"{_what}: {_result} instead of {_code}");
}
function va_near(_a, _b, _tolerance = 0.01) { return is_numeric(_a) && abs(_a - _b) <= _tolerance; }
function va_later(_function)
{
    global.va_state.wait = _function;
    global.va_state.since = current_time;
}
/// The colour of pixels of an art, drawn w x h: _points is [x, y, colour, alpha (0 to 255), ...]. A colour of -1 doesn't matter
function va_pixels(_art, _w, _h, _frame, _points, _what, _tolerance = 3)
{
    var _b = vectorart_to_buffer(_art, _w, _h, _frame);
    if (!va_ok(_b >= 0, $"{_what}: a picture")) return;
    for (var _i = 0; _i < array_length(_points); _i += 4)
    {
        var _at = (_points[_i + 1] * _w + _points[_i]) * 4, _c = _points[_i + 2], _a = buffer_peek(_b, _at + 3, buffer_u8);
        var _r = buffer_peek(_b, _at, buffer_u8), _g = buffer_peek(_b, _at + 1, buffer_u8), _bl = buffer_peek(_b, _at + 2, buffer_u8);
        var _good = abs(_a - _points[_i + 3]) <= _tolerance;
        if (_c >= 0) _good = _good && abs(_r - colour_get_red(_c)) <= _tolerance && abs(_g - colour_get_green(_c)) <= _tolerance && abs(_bl - colour_get_blue(_c)) <= _tolerance;
        va_ok(_good, $"{_what}: at {_points[_i]}, {_points[_i + 1]} there is {_r} {_g} {_bl} {_a}");
    }
    buffer_delete(_b);
}
function va_file(_name)
{
    var _b = buffer_load(VA_DIR + _name);
    return _b;
}

// ------------------------------------------------------------------------------------------------------------------- the parts

function va_basics()
{
    va_ok(vectorart_get_version() == "GMVector 1.0.0", vectorart_get_version());
    va_ok(vectorart_library_version() == "ThorVG 1.1.4", vectorart_library_version());
    va_ok(vectorart_is_ready(), "ready");
    va_ok(vectorart_get_count() == 0, "nothing loaded");
    va_ok(vectorart_load(VA_DIR + "nothing.svg") == undefined && vectorart_last_error_code() == VectorArtError.InvalidFile, "a file that isn't there");
    va_ok(vectorart_get_count() == 0, "still nothing");
}

function va_svg()
{
    var _a = vectorart_load(VA_DIR + "rocket.svg");
    if (!va_ok(_a != undefined, "rocket.svg")) return;
    va_ok(vectorart_exists(_a) && vectorart_get_count() == 1, "it is there");
    va_ok(_a.kind == VectorArtKind.Svg && _a.width == 400 && _a.height == 400 && _a.frames == 1, "its size");
    var _names = vectorart_get_elements(_a);
    va_ok(array_get_index(_names, "rocket") >= 0 && array_get_index(_names, "window") >= 0 && array_get_index(_names, "stars") >= 0, $"its elements: {_names}");
    va_ok(array_length(vectorart_get_markers(_a)) == 0 && array_length(vectorart_get_slots(_a)) == 0, "no markers, no slots");
    va_pixels(_a, 400, 400, 0, [2, 2, -1, 0, 80, 120, c_white, 255, 200, 12, -1, 255], "rocket");
    va_pixels(_a, 100, 100, 0, [0, 0, -1, 0, 20, 30, -1, 255], "a small one", 3);
    va_ok(vectorart_get_milliseconds(_a) >= 0, "a time");
    va_ok(vectorart_free(_a) == 0 && !vectorart_exists(_a) && vectorart_get_count() == 0, "free");
    va_bad(vectorart_free(_a) == VectorArtError.InvalidHandle ? __vectorart_free(1) : 0, VectorArtError.InvalidHandle, "free it twice");

    var _s = vectorart_load_string("<svg xmlns='http://www.w3.org/2000/svg' width='10' height='20'><rect id='r' width='10' height='10' fill='#0a141e'/></svg>");
    if (!va_ok(_s != undefined, "from a string")) return;
    va_ok(_s.width == 10 && _s.height == 20, "the size of the string");
    va_pixels(_s, 10, 20, 0, [5, 5, make_colour_rgb(10, 20, 30), 255, 5, 15, -1, 0], "string");
    vectorart_free(_s);
}

function va_lottie()
{
    var _a = vectorart_load(VA_DIR + "coin.json");
    if (!va_ok(_a != undefined, "coin.json")) return;
    va_ok(_a.kind == VectorArtKind.Lottie && _a.width == 300 && _a.frames == 90 && va_near(_a.fps_file, 30), "its facts");
    var _names = vectorart_get_elements(_a);
    va_ok(array_get_index(_names, "coin") >= 0 && array_get_index(_names, "shadow") >= 0 && array_get_index(_names, "sparks") >= 0, $"its layers: {_names}");
    var _m = vectorart_get_markers(_a);
    va_ok(array_length(_m) == 2 && _m[0].label == "turn" && va_near(_m[0].to, 60) && va_near(_m[1].from, 60) && va_near(_m[1].to, 90), $"its markers: {_m}");
    var _s = vectorart_get_slots(_a);
    va_ok(array_length(_s) == 3 && array_get_index(_s, "gold") >= 0, $"its slots: {_s}");
    va_pixels(_a, 300, 300, 0, [150, 74, #ffc83c, 255, 5, 5, -1, 0, 110, 74, -1, 255], "frame 0");
    va_pixels(_a, 300, 300, 15, [110, 100, -1, 0], "frame 15, from the side");
    va_pixels(_a, 300, 300, 1000, [5, 5, -1, 0], "beyond the end");
    vectorart_free(_a);
}

function va_playing()
{
    var _a = vectorart_load(VA_DIR + "coin.json");
    vectorart_update(_a, 1);
    va_ok(_a.frame == 0 && !_a.playing, "it stands still");
    vectorart_play(_a);
    vectorart_update(_a, 0.5);
    va_ok(va_near(_a.frame, 15) && _a.playing, $"half a second: {_a.frame}");
    vectorart_update(_a, 3);
    va_ok(va_near(_a.frame, 15), $"once around: {_a.frame}");
    _a.rate = -2;
    vectorart_update(_a, 0.5);
    va_ok(va_near(_a.frame, 75), $"backwards: {_a.frame}");
    _a.rate = 1;

    global.va_seen = [];
    _a.on_finish = function(_art) { array_push(global.va_seen, "end"); };
    _a.on_loop = function(_art) { array_push(global.va_seen, "loop"); };
    vectorart_play(_a, VectorArtLoop.Once, 10, 20);
    vectorart_update(_a, 0.2);
    va_ok(va_near(_a.frame, 16) && array_length(global.va_seen) == 0, $"a part: {_a.frame}");
    vectorart_update(_a, 0.2);
    va_ok(va_near(_a.frame, 19) && !_a.playing && array_length(global.va_seen) == 1 && global.va_seen[0] == "end", $"its end: {_a.frame} {global.va_seen}");
    vectorart_update(_a, 0.2);
    va_ok(array_length(global.va_seen) == 1, "only once");
    vectorart_play(_a, VectorArtLoop.Loop, 10, 20);
    vectorart_update(_a, 0.4);
    va_ok(va_near(_a.frame, 12) && array_length(global.va_seen) == 2 && global.va_seen[1] == "loop", $"around: {_a.frame}");
    vectorart_play(_a, VectorArtLoop.PingPong, 0, 31);
    vectorart_update(_a, 0.9);
    va_ok(va_near(_a.frame, 27), $"there: {_a.frame}");
    vectorart_update(_a, 0.2);
    va_ok(va_near(_a.frame, 27), $"and back: {_a.frame}");
    vectorart_update(_a, 0.5);
    va_ok(va_near(_a.frame, 12), $"further back: {_a.frame}");
    vectorart_update(_a, 0.5);
    va_ok(va_near(_a.frame, 3) && array_length(global.va_seen) == 3, $"there again: {_a.frame}");
    va_ok(vectorart_play_marker(_a, "sparks") == 0 && _a.frame == 60 && _a.loop == VectorArtLoop.Once, "a marker");
    vectorart_update(_a, 5);
    va_ok(va_near(_a.frame, 89), $"the marker's end: {_a.frame}");
    va_bad(vectorart_play_marker(_a, "jump"), VectorArtError.NotFound, "no such marker");
    _a.rate = -1;
    vectorart_play(_a, VectorArtLoop.Once, 30, 40);
    va_ok(_a.frame == 39, "backwards from the end");
    vectorart_update(_a, 1);
    va_ok(_a.frame == 30 && !_a.playing, "backwards to the beginning");
    vectorart_free(_a);
}

function va_elements()
{
    var _a = vectorart_load_string("<svg xmlns='http://www.w3.org/2000/svg' width='100' height='100'><rect id='left' x='10' y='10' width='20' height='20' fill='#ff0000'/><g id='right'><rect x='60' y='10' width='20' height='20' fill='#00ff00' stroke='#0000ff' stroke-width='4'/></g></svg>");
    va_pixels(_a, 100, 100, 0, [20, 20, c_red, 255, 70, 20, c_lime, 255, 60, 20, c_blue, 255], "as it is");
    va_ok(vectorart_element_visible(_a, "left", false) == 0, "hide");
    va_pixels(_a, 100, 100, 0, [20, 20, -1, 0, 70, 20, c_lime, 255], "hidden");
    vectorart_element_visible(_a, "left", true);
    va_ok(vectorart_element_alpha(_a, "left", 0.5) == 0, "alpha");
    va_pixels(_a, 100, 100, 0, [20, 20, c_red, 128], "half there");
    va_ok(vectorart_element_fill(_a, "right", c_yellow) == 0 && vectorart_element_stroke(_a, "right", c_fuchsia, 8) == 0, "fill and stroke");
    va_pixels(_a, 100, 100, 0, [70, 20, c_yellow, 255, 57, 20, c_fuchsia, 255], "other colours");
    vectorart_element_fill(_a, "right", undefined);
    va_pixels(_a, 100, 100, 0, [70, 20, c_lime, 255, 57, 20, c_fuchsia, 255], "the fill as it was");
    va_ok(vectorart_element_transform(_a, "left", 0, 50) == 0, "move");
    va_pixels(_a, 100, 100, 0, [20, 20, -1, 0, 20, 70, c_red, 128], "moved");
    vectorart_element_transform(_a, "left", 0, 0, 0, 2, 2);
    va_pixels(_a, 100, 100, 0, [3, 3, c_red, 128, 37, 37, c_red, 128, 43, 20, -1, 0], "twice as big, around its middle");
    vectorart_element_transform(_a, "left", 0, 0, -90, 1, 1, 50, 50);
    va_pixels(_a, 100, 100, 0, [80, 20, -1, 255, 20, 20, -1, 0], "turned with the clock around 50, 50");
    var _box = vectorart_element_get_bounds(_a, "left");
    va_ok(is_array(_box) && va_near(_box[0], 70, 0.5) && va_near(_box[1], 10, 0.5) && va_near(_box[2], 20, 0.5), $"its rectangle: {_box}");
    va_ok(vectorart_element_reset(_a, "left") == 0, "reset one");
    va_pixels(_a, 100, 100, 0, [20, 20, c_red, 255, 57, 20, c_fuchsia, 255], "one as it was");
    va_ok(vectorart_element_reset(_a) == 0, "reset all");
    va_pixels(_a, 100, 100, 0, [20, 20, c_red, 255, 57, 20, -1, 0, 60, 20, c_blue, 255], "all as it was");
    va_bad(vectorart_element_visible(_a, "middle", false), VectorArtError.NotFound, "no such element");
    va_ok(vectorart_element_get_bounds(_a, "middle") == undefined, "no rectangle");
    vectorart_free(_a);

    _a = vectorart_load(VA_DIR + "coin.json");
    vectorart_element_visible(_a, "coin", false);
    va_pixels(_a, 300, 300, 0, [150, 74, -1, 0, 150, 246, -1, 89], "a layer of a Lottie", 6);
    va_pixels(_a, 300, 300, 30, [150, 74, -1, 0], "in another frame too");
    vectorart_element_reset(_a);
    va_pixels(_a, 300, 300, 0, [150, 74, #ffc83c, 255], "back");
    vectorart_free(_a);
}

function va_colours()
{
    var _a = vectorart_load_string("<svg xmlns='http://www.w3.org/2000/svg' width='40' height='20'><linearGradient id='g'><stop offset='0' stop-color='#ff0000'/><stop offset='1' stop-color='#ff0000'/></linearGradient><rect width='10' height='20' fill='#ff0000'/><rect x='10' width='10' height='20' fill='url(#g)'/><rect x='20' width='10' height='20' fill='#ffffff'/></svg>");
    va_ok(vectorart_recolour(_a, [c_red, c_blue, c_white, c_yellow]) == 0, "recolour");
    va_pixels(_a, 40, 20, 0, [5, 10, c_blue, 255, 15, 10, c_blue, 255, 25, 10, c_yellow, 255], "red is blue, in the gradient too");
    va_ok(vectorart_recolour(_a, []) == 0, "as it was");
    va_pixels(_a, 40, 20, 0, [5, 10, c_red, 255, 15, 10, c_red, 255, 25, 10, c_white, 255], "red again");
    va_bad(vectorart_recolour(_a, [c_red]), VectorArtError.InvalidArgument, "half a pair");
    vectorart_free(_a);
}

function va_slots()
{
    var _a = vectorart_load(VA_DIR + "coin.json");
    va_ok(vectorart_slot_colour(_a, "gold", c_blue) == 0, "a colour");
    va_pixels(_a, 300, 300, 0, [150, 74, c_blue, 255], "blue gold");
    va_ok(vectorart_slot_vector(_a, "spark", 0, 0) == 0, "a scale");
    va_ok(vectorart_slot_json(_a, "gold", "{\"a\":0,\"k\":[0,1,0,1]}") == 0, "JSON");
    va_pixels(_a, 300, 300, 0, [150, 74, c_lime, 255], "green gold");
    va_ok(vectorart_slots_json(_a, "{\"gold\":{\"p\":{\"a\":0,\"k\":[1,0,0,1]}}}") == 0, "all in one");
    va_pixels(_a, 300, 300, 0, [150, 74, c_red, 255], "red gold");
    va_ok(vectorart_slots_reset(_a) == 0, "reset");
    va_pixels(_a, 300, 300, 0, [150, 74, #ffc83c, 255], "gold");
    va_bad(vectorart_slot_colour(_a, "silver", c_blue), VectorArtError.NotFound, "no such slot");
    va_ok(vectorart_slot_json(_a, "gold", "{\"a\":") < 0 && vectorart_last_error() != "", "damaged JSON");
    va_pixels(_a, 300, 300, 0, [150, 74, #ffc83c, 255], "still gold");
    // a text needs a font
    va_ok(vectorart_font_add("NotoSans", VA_DIR + "notosans.ttf") == 0, "a font");
    var _t = vectorart_load(VA_DIR + "coin.json");
    var _one = va_ink(_t, 76), _two = 0;
    va_ok(vectorart_slot_text(_t, "word", "+1000000") == 0, "a text");
    _two = va_ink(_t, 76);
    va_ok(_one > 50 && _two > _one * 1.3, $"more letters are more pixels: {_one} {_two}");
    vectorart_free(_t);
    vectorart_free(_a);
}
/// How many pixels the word of the coin has: the lowest rows, where nothing else is
function va_ink(_art, _frame)
{
    var _b = vectorart_to_buffer(_art, 300, 300, _frame), _n = 0;
    for (var _i = 262 * 300; _i < 298 * 300; _i++) if (buffer_peek(_b, _i * 4 + 3, buffer_u8) > 100) _n++;
    buffer_delete(_b);
    return _n;
}

function va_themes()
{
    var _a = vectorart_load(VA_DIR + "faces.lottie");
    if (!va_ok(_a != undefined, "faces.lottie")) return;
    va_ok(array_equals(vectorart_get_animations(_a), ["happy", "sad"]), $"its animations: {vectorart_get_animations(_a)}");
    va_ok(array_equals(vectorart_get_themes(_a), ["frog", "night"]), $"its themes: {vectorart_get_themes(_a)}");
    va_pixels(_a, 240, 240, 0, [120, 90, #ffd257, 255, 20, 120, #3a7bd5, 255, 196, 40, -1, 255], "happy");
    va_ok(vectorart_theme(_a, "frog") == 0, "a theme");
    va_pixels(_a, 240, 240, 0, [120, 90, #7ad35a, 255, 20, 120, #245c3a, 255], "a frog");
    va_ok(vectorart_theme(_a, "") == 0, "no theme");
    va_pixels(_a, 240, 240, 0, [120, 90, #ffd257, 255], "as it was");
    va_bad(vectorart_theme(_a, "sea"), VectorArtError.NotFound, "no such theme");
    vectorart_free(_a);
    _a = vectorart_load(VA_DIR + "faces.lottie", "sad");
    va_ok(_a != undefined && __vectorart_name(_a.handle, 5, 0) == "sad", "the other one");
    vectorart_free(_a);
    va_ok(vectorart_load(VA_DIR + "faces.lottie", "angry") == undefined && vectorart_last_error_code() == VectorArtError.NotFound, "no such animation");
}

function va_paths()
{
    var _a = vectorart_create(200, 100), _red = new VectorArtStyle(c_red);
    if (!va_ok(_a != undefined && _a.kind == VectorArtKind.Drawing && _a.width == 200, "a drawing")) return;
    va_pixels(_a, 200, 100, 0, [50, 50, -1, 0], "empty");
    var _n = vectorart_shape_add(_a, new VectorArtPath().rect(10, 10, 30, 30), _red);
    va_ok(_n == 1, "a rectangle");
    va_pixels(_a, 200, 100, 0, [12, 12, c_red, 255, 8, 12, -1, 0, 42, 12, -1, 0], "rectangle");
    vectorart_shape_set_path(_a, _n, new VectorArtPath().rect(10, 10, 30, 30, 15));
    va_pixels(_a, 200, 100, 0, [12, 12, -1, 0, 25, 25, c_red, 255], "round corners");
    vectorart_shape_set_path(_a, _n, new VectorArtPath().ellipse(100, 50, 40, 20));
    va_pixels(_a, 200, 100, 0, [63, 50, c_red, 255, 100, 32, c_red, 255, 65, 35, -1, 0], "ellipse");
    vectorart_shape_set_path(_a, _n, new VectorArtPath().move_to(100, 50).arc(100, 50, 40, 40, 0, 90, true).close());
    va_pixels(_a, 200, 100, 0, [115, 35, c_red, 255, 85, 35, -1, 0, 115, 65, -1, 0], "a quarter, up and right");
    vectorart_shape_set_path(_a, _n, new VectorArtPath().move_to(0, 100).line_to(100, 0).line_to(200, 100).close());
    va_pixels(_a, 200, 100, 0, [100, 50, c_red, 255, 20, 20, -1, 0], "lines");
    vectorart_shape_set_path(_a, _n, new VectorArtPath().move_to(0, 100).quad_to(100, -100, 200, 100).close());
    va_pixels(_a, 200, 100, 0, [100, 10, c_red, 255, 10, 10, -1, 0], "one control point");
    vectorart_shape_set_path(_a, _n, new VectorArtPath().move_to(0, 100).curve_to(0, 0, 200, 0, 200, 100).close());
    va_pixels(_a, 200, 100, 0, [100, 30, c_red, 255, 100, 15, -1, 0], "two control points");
    vectorart_shape_set_path(_a, _n, new VectorArtPath().polygon([10, 10, 90, 10, 90, 90, 10, 90]));
    va_pixels(_a, 200, 100, 0, [50, 50, c_red, 255, 95, 50, -1, 0], "polygon");
    vectorart_shape_set_path(_a, _n, new VectorArtPath().star(100, 50, 5, 45, 18));
    va_pixels(_a, 200, 100, 0, [100, 10, c_red, 255, 100, 90, -1, 0, 100, 50, c_red, 255], "star");
    vectorart_shape_set_path(_a, _n, "M20 20h40v40h-40z M30 30h20v20h-20z");
    va_pixels(_a, 200, 100, 0, [22, 22, c_red, 255, 65, 40, -1, 0], "the text of an SVG path");
    vectorart_shape_set_path(_a, _n, new VectorArtPath().rect(1, 1, 5, 5).clear().rect(100, 0, 10, 10));
    va_pixels(_a, 200, 100, 0, [3, 3, -1, 0, 105, 5, c_red, 255], "clear");
    va_pixels(_a, 400, 200, 0, [210, 10, c_red, 255, 198, 10, -1, 0], "twice as big");
    va_bad(vectorart_shape_add(_a, new VectorArtPath().line_to(5, 5), _red), VectorArtError.InvalidArgument, "it begins with a line");
    va_bad(vectorart_shape_add(_a, "Hello", _red), VectorArtError.InvalidArgument, "no path");
    va_bad(vectorart_shape_add(_a, new VectorArtPath().move_to(NaN, 5), _red), VectorArtError.InvalidArgument, "no number");
    va_bad(vectorart_shape_add(_a, new VectorArtPath().move_to(1000000000, 5), _red), VectorArtError.InvalidArgument, "too far");
    vectorart_free(_a);
}

function va_styles()
{
    var _a = vectorart_create(200, 100), _s = new VectorArtStyle(undefined, c_blue, 10);
    var _n = vectorart_shape_add(_a, new VectorArtPath().move_to(20, 50).line_to(180, 50), _s);
    va_pixels(_a, 200, 100, 0, [100, 47, c_blue, 255, 100, 43, -1, 0, 17, 50, -1, 0], "a line");
    _s.cap = VectorArtCap.Square;
    vectorart_shape_set_style(_a, _n, _s);
    va_pixels(_a, 200, 100, 0, [17, 47, c_blue, 255], "square ends");
    _s.cap = VectorArtCap.Butt;
    _s.dash = [20, 20];
    vectorart_shape_set_style(_a, _n, _s);
    va_pixels(_a, 200, 100, 0, [30, 50, c_blue, 255, 50, 50, -1, 0, 70, 50, c_blue, 255], "dashes");
    _s.dash_offset = 20;
    vectorart_shape_set_style(_a, _n, _s);
    va_pixels(_a, 200, 100, 0, [30, 50, -1, 0, 50, 50, c_blue, 255], "moved dashes");
    _s.dash = [];
    _s.trim_end = 0.5;
    vectorart_shape_set_style(_a, _n, _s);
    va_pixels(_a, 200, 100, 0, [60, 50, c_blue, 255, 140, 50, -1, 0], "half of it");
    _s.trim_end = 1;
    _s.stroke_alpha = 0.5;
    vectorart_shape_set_style(_a, _n, _s);
    va_pixels(_a, 200, 100, 0, [60, 50, c_blue, 128], "half transparent");
    vectorart_shape_set_path(_a, _n, "M10 10h80v80h-80z M30 30h40v40h-40z");
    vectorart_shape_set_style(_a, _n, new VectorArtStyle(undefined, c_blue, 6));
    va_pixels(_a, 200, 100, 0, [20, 20, -1, 0, 10, 50, c_blue, 255], "a line without a fill");
    _s = new VectorArtStyle(c_red);
    vectorart_shape_set_style(_a, _n, _s);
    va_pixels(_a, 200, 100, 0, [50, 50, c_red, 255], "one in the other");
    _s.even_odd = true;
    vectorart_shape_set_style(_a, _n, _s);
    va_pixels(_a, 200, 100, 0, [50, 50, -1, 0, 20, 20, c_red, 255], "even-odd: a hole");
    vectorart_shape_set_path(_a, _n, new VectorArtPath().rect(0, 0, 200, 100));
    _s.fill = vectorart_gradient_linear(50, 0, 150, 0, [[0, c_black], [1, c_white]]);
    vectorart_shape_set_style(_a, _n, _s);
    va_pixels(_a, 200, 100, 0, [10, 50, c_black, 255, 190, 50, c_white, 255, 100, 50, #808080, 255], "linear", 6);
    _s.fill = vectorart_gradient_linear(0, 0, 50, 0, [[0, c_black, 1], [1, c_white, 0]], VectorArtSpread.Reflect);
    vectorart_shape_set_style(_a, _n, _s);
    va_pixels(_a, 200, 100, 0, [1, 50, -1, 251, 99, 50, -1, 251, 50, 50, -1, 2], "there and back", 8);
    _s.fill = vectorart_gradient_radial(100, 50, 40, [[0, c_yellow], [0.5, c_yellow], [0.51, c_blue], [1, c_blue]]);
    vectorart_shape_set_style(_a, _n, _s);
    va_pixels(_a, 200, 100, 0, [100, 50, c_yellow, 255, 130, 50, c_blue, 255, 5, 5, c_blue, 255], "radial");
    _s.fill = vectorart_gradient_conic(100, 50, 0, [[0, c_red], [0.49, c_red], [0.51, c_lime], [1, c_lime]]);
    vectorart_shape_set_style(_a, _n, _s);
    va_pixels(_a, 200, 100, 0, [100, 80, c_red, 255, 100, 20, c_lime, 255], "conic, with the clock");
    _s.fill_alpha = 0.5;
    vectorart_shape_set_style(_a, _n, _s);
    va_pixels(_a, 200, 100, 0, [100, 80, c_red, 128], "a gradient and alpha");
    _s.fill = vectorart_gradient_linear(0, 0, 1, 1, []);
    va_bad(vectorart_shape_set_style(_a, _n, _s), VectorArtError.InvalidArgument, "a gradient without colours");
    _s.fill = -5;
    va_bad(vectorart_shape_set_style(_a, _n, _s), VectorArtError.InvalidArgument, "no colour");
    va_bad(vectorart_shape_set_style(_a, 99, new VectorArtStyle()), VectorArtError.NotFound, "no such shape");
    vectorart_free(_a);
}

function va_groups()
{
    var _a = vectorart_create(100, 100), _red = new VectorArtStyle(c_red), _blue = new VectorArtStyle(c_blue);
    var _g = vectorart_group_add(_a), _r = vectorart_shape_add(_a, new VectorArtPath().rect(0, 0, 100, 100), _red, _g);
    va_ok(_g == 1 && _r == 2, "a group");
    va_ok(vectorart_clip(_a, _g, new VectorArtPath().rect(0, 0, 50, 100)) == 0, "clip");
    va_pixels(_a, 100, 100, 0, [25, 50, c_red, 255, 75, 50, -1, 0], "clipped");
    va_ok(vectorart_clip(_a, _g, undefined) == 0, "no clip");
    va_pixels(_a, 100, 100, 0, [75, 50, c_red, 255], "all of it");
    var _m = vectorart_shape_add(_a, new VectorArtPath().rect(20, 20, 60, 60), _blue);
    va_pixels(_a, 100, 100, 0, [50, 50, c_blue, 255], "on top");
    va_ok(vectorart_mask(_a, _g, _m) == 0, "mask");
    va_pixels(_a, 100, 100, 0, [50, 50, c_red, 255, 10, 10, -1, 0], "masked");
    va_bad(vectorart_mask(_a, _m, _g), VectorArtError.InvalidArgument, "in a circle");
    va_ok(vectorart_mask(_a, _g, 0) == 0 && __vectorart_info(_a.handle, 5, 0) == 2, "no mask: it is gone");
    va_pixels(_a, 100, 100, 0, [10, 10, c_red, 255], "without it");
    _m = vectorart_shape_add(_a, new VectorArtPath().rect(20, 20, 60, 60), _blue);
    vectorart_mask(_a, _g, _m, VectorArtMask.InvAlpha);
    va_pixels(_a, 100, 100, 0, [50, 50, -1, 0, 10, 10, c_red, 255], "the other way round");
    vectorart_remove(_a);
    va_ok(__vectorart_info(_a.handle, 5, 0) == 0, "all gone");
    va_pixels(_a, 100, 100, 0, [50, 50, -1, 0], "empty again");

    vectorart_shape_add(_a, new VectorArtPath().rect(0, 0, 100, 100), new VectorArtStyle(#808080));
    _r = vectorart_shape_add(_a, new VectorArtPath().rect(0, 0, 50, 100), new VectorArtStyle(#404040));
    va_ok(vectorart_blend(_a, _r, VectorArtBlend.Add) == 0, "blend");
    va_pixels(_a, 100, 100, 0, [25, 50, #c0c0c0, 255, 75, 50, #808080, 255], "added", 4);
    vectorart_remove(_a);

    _g = vectorart_group_add(_a);
    _r = vectorart_shape_add(_a, new VectorArtPath().rect(30, 30, 40, 40), _red, _g);
    va_ok(vectorart_group_shadow(_a, _g, c_black, 1, 20, 20, 0) == 0, "shadow");
    va_pixels(_a, 100, 100, 0, [50, 50, c_red, 255, 80, 80, c_black, 255, 20, 20, -1, 0], "shadow", 12);
    va_ok(vectorart_group_clear_effects(_a, _g) == 0, "no effects");
    va_pixels(_a, 100, 100, 0, [80, 80, -1, 0], "no shadow");
    va_ok(vectorart_group_blur(_a, _g, 5) == 0, "blur");
    var _b = vectorart_to_buffer(_a, 100, 100), _at = buffer_peek(_b, (50 * 100 + 30) * 4 + 3, buffer_u8);
    buffer_delete(_b);
    va_ok(_at > 60 && _at < 200, $"a soft side: {_at}");
    va_bad(vectorart_group_blur(_a, _r, 5), VectorArtError.InvalidArgument, "only groups");
    var _deep = 0, _error = 0;
    for (var _i = 0; _i < 120 && _error == 0; _i++)
    {
        _deep = vectorart_group_add(_a, _deep);
        if (_deep < 0) _error = _deep;
    }
    va_bad(_error, VectorArtError.TooBig, "too deep");
    vectorart_free(_a);
}

function va_text()
{
    var _a = vectorart_create(300, 100), _s = new VectorArtStyle(c_white);
    var _n = vectorart_text_add(_a, "Hello", 10, 10, _s, { size: 40, font: "NotoSans" });
    va_ok(_n == 1, "a text");
    var _box = vectorart_element_get_bounds(_a, _n);
    va_ok(is_array(_box) && _box[2] > 60 && _box[2] < 140 && _box[3] > 15 && _box[3] < 70 && _box[0] > 5 && _box[0] < 25, $"its rectangle: {_box}");
    va_ok(vectorart_text_set(_a, _n, "Hello Hello") == 0, "another text");
    var _long = vectorart_element_get_bounds(_a, _n);
    va_ok(is_array(_long) && _long[2] > _box[2] * 1.8, $"longer: {_long}");
    vectorart_shape_set_style(_a, _n, new VectorArtStyle(c_red));
    vectorart_remove(_a, _n);
    _n = vectorart_text_add(_a, "I", 150, 50, new VectorArtStyle(c_red), { size: 80, halign: fa_center, valign: fa_middle });
    va_pixels(_a, 300, 100, 0, [150, 50, c_red, 255, 120, 50, -1, 0], "in the middle, with the first font there is");
    va_bad(vectorart_text_add(_a, "x", 0, 0, _s, { font: "Nothing" }), VectorArtError.NotFound, "no such font");
    va_bad(vectorart_shape_set_path(_a, _n, "M0 0L5 5"), VectorArtError.InvalidArgument, "a text has no path");
    va_bad(vectorart_font_add("Bad", VA_DIR + "rocket.svg"), VectorArtError.InvalidFile, "no font");
    va_bad(vectorart_font_add("Bad", VA_DIR + "nothing.ttf"), VectorArtError.InvalidFile, "no file");
    vectorart_free(_a);
    va_ok(vectorart_font_remove("NotoSans") == 0, "away with the font");
    va_bad(vectorart_font_remove("NotoSans"), VectorArtError.NotFound, "twice");
}

function va_pictures()
{
    // a picture of our own: 2 x 1, red and green, as PNG
    var _bytes = [137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13, 73, 72, 68, 82, 0, 0, 0, 2, 0, 0, 0, 1, 8, 2, 0, 0, 0, 123, 64, 232, 221, 0, 0, 0, 15, 73, 68, 65, 84, 120, 156, 99, 248, 207, 192, 192, 240, 159, 1, 0, 7, 255, 1, 255, 1, 127, 137, 167, 0, 0, 0, 0, 73, 69, 78, 68, 174, 66, 96, 130];
    var _b = buffer_create(array_length(_bytes), buffer_fixed, 1);
    for (var _i = 0; _i < array_length(_bytes); _i++) buffer_write(_b, buffer_u8, _bytes[_i]);
    var _a = vectorart_create(100, 100), _n = vectorart_picture_add(_a, _b, 0, 0, 100);
    if (va_ok(_n == 1, "a PNG")) va_pixels(_a, 100, 100, 0, [10, 25, c_red, 255, 90, 25, c_lime, 255, 50, 75, -1, 0], "it keeps its form");
    buffer_resize(_b, 50);
    va_bad(vectorart_picture_add(_a, _b, 0, 0), VectorArtError.InvalidFile, "half a PNG");
    va_bad(vectorart_picture_add(_a, VA_DIR + "rocket.svg", 0, 0), VectorArtError.InvalidFile, "no PNG");
    va_bad(vectorart_picture_add(_a, VA_DIR + "nothing.png", 0, 0), VectorArtError.InvalidFile, "no file");
    buffer_delete(_b);
    vectorart_free(_a);
}

/// The colour in the middle of a surface that _draw fills
function va_screen(_w, _h, _draw, _points)
{
    var _s = surface_create(_w, _h), _colours = [];
    surface_set_target(_s);
    draw_clear_alpha(c_black, 1);
    _draw();
    surface_reset_target();
    for (var _i = 0; _i < array_length(_points); _i += 2) array_push(_colours, surface_getpixel(_s, _points[_i], _points[_i + 1]) & $ffffff);
    surface_free(_s);
    return _colours;
}
function va_same(_c, _d, _tolerance = 6)
{
    return abs(colour_get_red(_c) - colour_get_red(_d)) <= _tolerance && abs(colour_get_green(_c) - colour_get_green(_d)) <= _tolerance && abs(colour_get_blue(_c) - colour_get_blue(_d)) <= _tolerance;
}

function va_drawing()
{
    var _a = vectorart_create(100, 50);
    vectorart_shape_add(_a, new VectorArtPath().rect(0, 0, 50, 50), new VectorArtStyle(c_red));
    var _half = new VectorArtStyle(c_white);
    _half.fill_alpha = 0.5;
    vectorart_shape_add(_a, new VectorArtPath().rect(50, 0, 50, 50), _half);
    global.va_art = _a;
    _a.background = false;
    var _c = va_screen(200, 200, function() { va_ok(vectorart_draw(global.va_art, 20, 20), "draw"); }, [30, 30, 100, 30, 10, 30, 130, 30]);
    va_ok(va_same(_c[0], c_red) && va_same(_c[1], #808080) && _c[2] == 0 && _c[3] == 0, $"drawn: {_c}");
    _c = va_screen(200, 200, function() { vectorart_draw(global.va_art, 0, 0, 200); }, [50, 50, 150, 90, 150, 110]);
    va_ok(va_same(_c[0], c_red) && va_same(_c[1], #808080) && _c[2] == 0, $"twice as big: {_c}");
    va_ok(surface_get_width(_a.__surface) == 200, "and sharp");
    _c = va_screen(200, 200, function() { vectorart_draw(global.va_art, 100, 100, 100, 50, 0, c_white, 0.5); }, [120, 120, 180, 120]);
    va_ok(va_same(_c[0], #800000) && va_same(_c[1], #404040), $"alpha: {_c}");
    _c = va_screen(200, 200, function() { vectorart_draw(global.va_art, 100, 100, 100, 50, 0, c_blue); }, [120, 120, 180, 120]);
    va_ok(va_same(_c[0], c_black) && va_same(_c[1], #000080), $"a colour: {_c}");
    _c = va_screen(200, 200, function() { vectorart_draw(global.va_art, 100, 100, 100, 50, 90); }, [125, 80, 125, 20, 80, 80]);
    va_ok(va_same(_c[0], c_red) && va_same(_c[1], #808080) && _c[2] == 0, $"turned: {_c}");
    _a.origin_x = 0.5;
    _a.origin_y = 0.5;
    _c = va_screen(200, 200, function() { vectorart_draw(global.va_art, 100, 100, 100, 50, 180); }, [130, 100, 70, 100]);
    va_ok(va_same(_c[0], c_red) && va_same(_c[1], #808080), $"around its middle: {_c}");
    _c = va_screen(200, 200, function() { vectorart_draw(global.va_art, 100, 100, -100, 50); }, [130, 100, 70, 100]);
    va_ok(va_same(_c[0], c_red) && va_same(_c[1], #808080), $"mirrored: {_c}");
    _c = va_screen(200, 200, function() { vectorart_draw_fit(global.va_art, 0, 0, 200, 200); }, [50, 100, 50, 40, 150, 100]);
    va_ok(va_same(_c[0], c_red) && _c[1] == 0 && va_same(_c[2], #808080), $"fit: {_c}");
    var _stamp = _a.__serial;
    va_screen(200, 200, function() { repeat (10) vectorart_draw_fit(global.va_art, 0, 0, 200, 200); }, []);
    va_ok(_a.__serial == _stamp, "it stands still: nothing was asked for");
    _c = va_screen(200, 200, function() { surface_free(global.va_art.__surface); vectorart_draw_fit(global.va_art, 0, 0, 200, 200); }, [50, 100]);
    va_ok(va_same(_c[0], c_red) && _a.__serial == _stamp, "a lost surface comes back without work");
    va_ok(surface_exists(vectorart_get_surface(_a, 64, 32)) && surface_get_width(vectorart_get_surface(_a, 64, 32)) > 0, "its surface");
    _a.background = false;
    vectorart_shape_set_style(_a, 1, new VectorArtStyle(c_lime));
    _c = va_screen(200, 200, function() { vectorart_draw_fit(global.va_art, 0, 0, 200, 200); }, [50, 100]);
    va_ok(va_same(_c[0], c_lime), "a change at once");
    vectorart_shape_set_style(_a, 1, new VectorArtStyle(c_red));
    _c = va_screen(200, 200, function() // a new picture between two shapes: browsers mix up their textures if nobody takes care
    {
        draw_rectangle_colour(0, 140, 60, 199, c_aqua, c_aqua, c_aqua, c_aqua, false);
        draw_flush(); // one shape is on the graphics card, the next one waits when the picture arrives
        draw_rectangle_colour(0, 0, 60, 60, c_yellow, c_yellow, c_yellow, c_yellow, false);
        vectorart_draw(global.va_art, 120, 95, 100, 50); // around its middle
        draw_rectangle_colour(140, 0, 199, 60, c_fuchsia, c_fuchsia, c_fuchsia, c_fuchsia, false);
        draw_flush();
        draw_rectangle_colour(180, 80, 199, 99, c_fuchsia, c_fuchsia, c_fuchsia, c_fuchsia, false);
        vectorart_shape_set_style(global.va_art, 1, new VectorArtStyle(c_lime));
        vectorart_draw(global.va_art, 120, 165, 100, 50);
    }, [30, 30, 30, 170, 80, 160, 170, 30, 190, 90]);
    va_ok(va_same(_c[0], c_yellow) && va_same(_c[1], c_aqua) && va_same(_c[2], c_lime) && va_same(_c[3], c_fuchsia) && va_same(_c[4], c_fuchsia), $"shapes around it: {_c}");
    _a.background = true;
    vectorart_shape_set_style(_a, 1, new VectorArtStyle(c_blue));
    va_later(function()
    {
        var _now = va_screen(200, 200, function() { vectorart_draw_fit(global.va_art, 0, 0, 200, 200); }, [50, 100]);
        if (!va_same(_now[0], c_blue)) return false;
        vectorart_free(global.va_art);
        return true;
    });
}

function va_mouse()
{
    var _a = vectorart_load_string("<svg xmlns='http://www.w3.org/2000/svg' width='100' height='100'><circle id='ball' cx='50' cy='50' r='40' fill='#ff0000'/><rect id='lid' x='40' y='0' width='20' height='40' fill='#00ff00'/></svg>");
    va_ok(!vectorart_hit(_a, 50, 50) && vectorart_to_local(_a, 0, 0) == undefined, "not drawn yet");
    global.va_art = _a;
    va_screen(300, 300, function() { vectorart_draw(global.va_art, 100, 100, 200, 200); }, []);
    va_ok(vectorart_hit(_a, 200, 200) && !vectorart_hit(_a, 102, 102) && !vectorart_hit(_a, 50, 50), "to the pixel");
    var _p = vectorart_to_local(_a, 200, 150);
    va_ok(va_near(_p[0], 50) && va_near(_p[1], 25), $"in its units: {_p}");
    va_ok(vectorart_element_hit(_a, "ball", 200, 200) && !vectorart_element_hit(_a, "lid", 200, 200), "the ball");
    va_ok(vectorart_element_hit(_a, "lid", 200, 160) && vectorart_element_hit(_a, "ball", 200, 160), "both");
    vectorart_element_visible(_a, "lid", false);
    va_ok(!vectorart_element_hit(_a, "lid", 200, 160) && vectorart_element_hit(_a, "lid", 200, 160, false), "a hidden one");
    va_screen(300, 300, function() { vectorart_draw(global.va_art, 200, 200, 100, 100, 90); }, []);
    va_ok(vectorart_hit(_a, 250, 150) && !vectorart_hit(_a, 250, 250), "turned");
    _p = vectorart_to_local(_a, 250, 150);
    va_ok(va_near(_p[0], 50) && va_near(_p[1], 50), $"turned, in its units: {_p}");
    vectorart_free(_a);
}

function va_sprites()
{
    var _a = vectorart_load(VA_DIR + "coin.json"), _s = vectorart_to_sprite(_a, 64, 64, 6, 32, 32);
    if (!va_ok(_s >= 0 && sprite_exists(_s), "a sprite")) return;
    va_ok(sprite_get_number(_s) == 6 && sprite_get_width(_s) == 64 && sprite_get_xoffset(_s) == 32, "its facts");
    global.va_sprite = _s;
    var _c = va_screen(100, 100, function() { draw_sprite(global.va_sprite, 0, 50, 50); }, [50, 33, 2, 2]);
    va_ok(va_same(_c[0], #ffc83c) && _c[1] == 0, $"drawn: {_c}");
    sprite_delete(_s);
    var _b = vectorart_to_buffer(_a, 10, 12, 0, true);
    va_ok(_b >= 0 && buffer_get_size(_b) == 480, "a buffer");
    buffer_delete(_b);
    va_bad(vectorart_to_buffer(_a, 0, 10), VectorArtError.InvalidArgument, "no width");
    va_bad(vectorart_to_buffer(_a, 9000, 10), VectorArtError.InvalidArgument, "too wide");
    vectorart_free(_a);
}

function va_background()
{
    global.va_seen = [];
    va_ok(vectorart_load_async(VA_DIR + "rocket.svg", function(_art, _error) { array_push(global.va_seen, _art, _error); }) == 0, "load later");
    va_ok(vectorart_load_async(VA_DIR + "notosans.ttf", function(_art, _error) { array_push(global.va_seen, _art, _error); }) == 0, "a file that is none");
    va_ok(vectorart_load_async(VA_DIR + "nothing.svg", function(_art, _error) {}) == VectorArtError.InvalidFile, "no file");
    va_ok(array_length(global.va_seen) == 0, "not at once");
    va_later(function()
    {
        if (array_length(global.va_seen) < 4) return false;
        var _s = global.va_seen;
        va_ok(vectorart_exists(_s[0]) && _s[0].width == 400 && _s[1] == "", "there it is");
        va_ok(_s[2] == undefined && _s[3] != "", $"an error: {_s[3]}");
        vectorart_free(_s[0]);
        va_ok(vectorart_get_count() == 0, "nothing left");
        return true;
    });
}

function va_wrong()
{
    va_bad(__vectorart_create(0, 10), VectorArtError.InvalidArgument, "no size");
    va_bad(__vectorart_create(NaN, 10), VectorArtError.InvalidArgument, "no number");
    va_bad(__vectorart_info(12345, 0, 0), VectorArtError.InvalidHandle, "no such art");
    va_bad(__vectorart_request(-1, 10, 10, 0, true), VectorArtError.InvalidHandle, "no such art to draw");
    var _b = buffer_create(16, buffer_fixed, 1);
    va_bad(__vectorart_load(_b, 17, -1, "", true), VectorArtError.InvalidArgument, "behind the buffer");
    va_bad(__vectorart_load(_b, 0, 17, "", true), VectorArtError.InvalidArgument, "longer than the buffer");
    va_bad(__vectorart_load(_b, 0, 0, "", true), VectorArtError.InvalidFile, "nothing");
    va_bad(__vectorart_load(_b, 0, -1, "", true), VectorArtError.InvalidFile, "zeros");
    var _a = vectorart_load(VA_DIR + "rocket.svg");
    va_bad(__vectorart_request(_a.handle, 0, 10, 0, true), VectorArtError.InvalidArgument, "no width");
    va_bad(__vectorart_request(_a.handle, 10000, 10, 0, true), VectorArtError.TooBig, "too wide");
    va_bad(__vectorart_render(_a.handle, 10, 10, 0, true, _b, 0), VectorArtError.InvalidArgument, "a small buffer");
    va_bad(vectorart_shape_add(_a, "M0 0L5 5", new VectorArtStyle()), VectorArtError.InvalidArgument, "an SVG is no drawing");
    va_bad(vectorart_slot_number(_a, "x", 1), VectorArtError.NotFound, "an SVG has no slots");
    va_bad(vectorart_element_alpha(_a, 1000, 1), VectorArtError.NotFound, "no such number");
    va_bad(vectorart_element_transform(_a, "rocket", infinity, 0), VectorArtError.InvalidArgument, "no place");
    buffer_delete(_b);
    vectorart_free(_a);
}

function va_random(_n)
{
    var _t = global.va_state;
    _t.seed = (_t.seed * 16807) mod 2147483647;
    return _t.seed mod _n;
}
function va_damaged()
{
    var _names = ["rocket.svg", "badge.svg", "coin.json", "loader.json", "faces.lottie"], _t = global.va_state;
    _t.shared = { crashed: 0, loaded: 0 };
    for (var _i = 0; _i < 5; _i++) array_push(_t.steps, method({ file: _names[_i] }, function()
    {
        var _s = global.va_state.shared;
        repeat (30)
        {
            var _b = va_file(file), _n = buffer_get_size(_b);
            repeat (1 + va_random(4)) buffer_poke(_b, va_random(_n), buffer_u8, va_random(256));
            var _a = vectorart_load_buffer(_b, 0, va_random(3) == 0 ? 1 + va_random(_n) : -1);
            buffer_delete(_b);
            if (_a == undefined)
            {
                if (vectorart_last_error() == "") _s.crashed++;
                continue;
            }
            _s.loaded++;
            var _p = vectorart_to_buffer(_a, 40, 40, _a.frames / 2);
            if (_p >= 0) buffer_delete(_p);
            vectorart_free(_a);
        }
    }));
    array_push(_t.steps, function() { va_ok(global.va_state.shared.crashed == 0 && vectorart_get_count() == 0, $"150 damaged files, {global.va_state.shared.loaded} of them could still be read"); });
}

/// A Lottie whose square turns by an expression
function va_program(_code)
{
    return "{\"v\":\"5.9.0\",\"fr\":30,\"ip\":0,\"op\":60,\"w\":100,\"h\":100,\"layers\":[{\"ty\":4,\"nm\":\"a\",\"ind\":1,\"ip\":0,\"op\":60,\"st\":0,\"ks\":{\"p\":{\"a\":0,\"k\":[50,50],\"x\":\"" + _code
        + "\"},\"a\":{\"a\":0,\"k\":[0,0]},\"s\":{\"a\":0,\"k\":[100,100]},\"r\":{\"a\":0,\"k\":0},\"o\":{\"a\":0,\"k\":100}},\"shapes\":[{\"ty\":\"rc\",\"p\":{\"a\":0,\"k\":[0,0]},\"s\":{\"a\":0,\"k\":[20,20]},\"r\":{\"a\":0,\"k\":0}},{\"ty\":\"fl\",\"c\":{\"a\":0,\"k\":[1,0,0,1]},\"o\":{\"a\":0,\"k\":100}}]}]}";
}
function va_programs()
{
    var _a = vectorart_load_string(va_program("var $bm_rt; $bm_rt = [20, 80];"));
    va_pixels(_a, 100, 100, 0, [20, 80, c_red, 255, 50, 50, -1, 0], "it runs");
    vectorart_free(_a);
    var _text = va_program("var $bm_rt; $bm_rt = [20, 80];"), _b = buffer_create(string_byte_length(_text), buffer_fixed, 1);
    buffer_write(_b, buffer_text, _text);
    _a = vectorart_load_buffer(_b, 0, -1, "", false);
    buffer_delete(_b);
    va_pixels(_a, 100, 100, 0, [50, 50, c_red, 255, 20, 80, -1, 0], "not when you say so");
    vectorart_free(_a);
    var _wild = ["while(true){}", "for(;;){try{while(true){}}catch(e){}}", "function f(n){return f(n+1)} f(0);", "var x=[];while(true){x.push('aaaaaaaa')}", "var s='a';while(true){s+=s}",
        "syntax error here (((", "$bm_rt = undefined.foo;", "$bm_rt='text';", "$bm_rt = loopOut();", "$bm_rt = add();"];
    var _began = current_time;
    for (var _i = 0; _i < array_length(_wild); _i++)
    {
        _a = vectorart_load_string(va_program(_wild[_i]));
        var _p = _a == undefined ? 0 : vectorart_to_buffer(_a, 50, 50, 10);
        if (_a != undefined && _p >= 0) buffer_delete(_p);
        vectorart_free(_a);
    }
    va_ok(current_time - _began < 10000, $"10 wild ones in {current_time - _began} ms");
    _a = vectorart_load_string(va_program("var $bm_rt; $bm_rt = [20, 80];"));
    va_pixels(_a, 100, 100, 0, [20, 80, c_red, 255], "it still runs");
    vectorart_free(_a);
}

function va_left()
{
    va_ok(vectorart_get_count() == 0, $"{vectorart_get_count()} left");
    var _a = vectorart_load(VA_DIR + "rocket.svg");
    vectorart_shutdown();
    va_ok(vectorart_get_count() == 0, "shut down");
    vectorart_free(_a);
    _a = vectorart_load(VA_DIR + "coin.json");
    va_pixels(_a, 300, 300, 0, [150, 74, #ffc83c, 255], "and up again");
    vectorart_free(_a);
    vectorart_font_add("NotoSans", VA_DIR + "notosans.ttf"); // for the demo
}
