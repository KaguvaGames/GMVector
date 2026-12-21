// GMVector: the functions games use, on top of GMVector_API. Copy this script with the extension.
//
//     Create:    coin = vectorart_load("coin.json");
//                vectorart_play(coin);
//     Step:      vectorart_update(coin);
//     Draw:      vectorart_draw(coin, x, y, 128, 128);
//     Clean Up:  vectorart_free(coin);
//
// An art is a struct (VectorArt). Functions that can fail return a negative VectorArtError, or undefined where a struct or an
// array is expected, and vectorart_last_error() says why.

enum VectorArtLoop
{
    Once = 0,
    Loop = 1,
    PingPong = 2
}

// ------------------------------------------------------------------------------------------------------------------- the art

/// @func VectorArt(handle)
/// @desc Made by vectorart_load and vectorart_create: don't make one yourself.
/// @ignore
function VectorArt(_handle) constructor
{
    // To read
    handle = _handle;
    kind = __vectorart_info(_handle, 0, 0);     // a VectorArtKind
    width = __vectorart_info(_handle, 1, 0);    // the size of the file: the units of its elements
    height = __vectorart_info(_handle, 2, 0);
    frames = __vectorart_info(_handle, 3, 0);
    fps_file = __vectorart_info(_handle, 4, 0); // frames each second
    // To read and to change
    frame = 0;
    playing = false;
    rate = 1;               // 2 = twice as fast, -1 = backwards
    loop = VectorArtLoop.Loop;
    on_finish = undefined;  // function(art): a VectorArtLoop.Once came to its end
    on_loop = undefined;    // function(art)
    resolution = 1;         // pixels for each unit of the size it is drawn with: 2 when the camera makes everything twice as big
    background = true;      // false: every change is on the screen at once, and the game waits for it
    smooth = true;          // false: only whole frames of the file, so that it is drawn less often
    origin_x = 0;           // which part of it is at x, y: 0 to 1
    origin_y = 0;
    // Not to touch
    __from = 0;
    __to = frames;
    __way = 1;
    __surface = -1;
    __w = 0;                // what was asked for last
    __h = 0;
    __f = -1;
    __stale = true;         // something else than size and frame changed
    __serial = 0;
    __waiting = false;
    __stamp = 0;            // the picture in the surface
    __changes = {};
    __at = undefined;       // where it was drawn last
}

/// @ignore
function __vectorart_changed(_art, _result)
{
    if (_result >= 0) _art.__stale = true;
    return _result;
}

/// @func vectorart_load(filename, [animation], [expressions])
/// @desc Loads an SVG picture, a Lottie animation (.json) or a .lottie file. The game waits until it is read.
/// @param {String} filename an Included File, or any other that the game can read
/// @param {String} [animation] which one of a .lottie that has several ("" = its first)
/// @param {Bool} [expressions] false: small programs inside a Lottie don't run
/// @returns {Struct.VectorArt} or undefined
function vectorart_load(_filename, _animation = "", _expressions = true)
{
    var _buffer = __vectorart_file(_filename);
    if (_buffer < 0) return undefined;
    var _art = vectorart_load_buffer(_buffer, 0, -1, _animation, _expressions);
    buffer_delete(_buffer);
    return _art;
}

/// @func vectorart_load_buffer(buffer, [offset], [size], [animation], [expressions])
/// @desc Loads a file that is in a buffer. The buffer can be deleted right after.
/// @param {Id.Buffer} buffer
/// @param {Real} [offset] in bytes
/// @param {Real} [size] in bytes, -1 = to the end
/// @param {String} [animation]
/// @param {Bool} [expressions]
/// @returns {Struct.VectorArt} or undefined
function vectorart_load_buffer(_buffer, _offset = 0, _size = -1, _animation = "", _expressions = true)
{
    var _handle = __vectorart_load(_buffer, _offset, _size, _animation, _expressions);
    return _handle > 0 ? new VectorArt(_handle) : undefined;
}

/// @func vectorart_load_string(text)
/// @desc Loads an SVG or a Lottie that is in a string.
/// @param {String} text
/// @returns {Struct.VectorArt} or undefined
function vectorart_load_string(_text)
{
    var _buffer = buffer_create(max(1, string_byte_length(_text)), buffer_fixed, 1);
    buffer_write(_buffer, buffer_text, _text);
    var _art = vectorart_load_buffer(_buffer, 0, string_byte_length(_text));
    buffer_delete(_buffer);
    return _art;
}

/// @func vectorart_load_async(filename, callback, [animation], [expressions])
/// @desc Loads a file in the background: for big ones.
/// @param {String} filename
/// @param {Function} callback function(art, error). When it fails, art is undefined and error says why
/// @param {String} [animation]
/// @param {Bool} [expressions]
/// @returns {Real} 0, or a negative VectorArtError: then the callback isn't called
function vectorart_load_async(_filename, _callback, _animation = "", _expressions = true)
{
    var _buffer = __vectorart_file(_filename);
    if (_buffer < 0) return VectorArtError.InvalidFile;
    var _handle = __vectorart_load_async(_buffer, 0, -1, _animation, _expressions, method({ callback: _callback }, function(_id, _code, _message)
    {
        if (_code == VectorArtError.Ok)
        {
            callback(new VectorArt(_id), "");
            return;
        }
        __vectorart_free(_id);
        callback(undefined, _message);
    }));
    buffer_delete(_buffer);
    return min(_handle, 0);
}

/// @ignore
function __vectorart_file(_filename)
{
    var _buffer = file_exists(_filename) ? buffer_load(_filename) : -1;
    if (_buffer < 0) __vectorart_error(VectorArtError.InvalidFile, $"there is no file \"{_filename}\"");
    return _buffer;
}

/// @func vectorart_free(art)
/// @desc Frees an art and its surface.
/// @param {Struct.VectorArt} art undefined is fine
/// @returns {Real} a VectorArtError
function vectorart_free(_art)
{
    if (_art == undefined || _art.handle == 0) return VectorArtError.InvalidHandle;
    if (surface_exists(_art.__surface)) surface_free(_art.__surface);
    _art.__surface = -1;
    _art.playing = false;
    var _result = __vectorart_free(_art.handle);
    _art.handle = 0;
    return _result;
}

/// @func vectorart_exists(art)
/// @param {Struct.VectorArt} art
/// @returns {Bool}
function vectorart_exists(_art) { return is_struct(_art) && _art.handle != 0; }

/// @ignore
function __vectorart_names(_art, _what)
{
    var _n = __vectorart_info(_art.handle, 5 + _what, 0), _names = [];
    for (var _i = 0; _i < _n; _i++) _names[_i] = __vectorart_name(_art.handle, _what, _i);
    return _names;
}

/// @func vectorart_get_elements(art)
/// @desc The names in the file: ids of an SVG, layers of a Lottie. For a drawing use the numbers that its functions gave you.
/// @param {Struct.VectorArt} art
/// @returns {Array<String>}
function vectorart_get_elements(_art) { return _art.kind == VectorArtKind.Drawing ? [] : __vectorart_names(_art, 0); }

/// @func vectorart_get_markers(art)
/// @desc The named parts of a Lottie, for vectorart_play_marker.
/// @param {Struct.VectorArt} art
/// @returns {Array<Struct>} { label, from, to }, in frames
function vectorart_get_markers(_art)
{
    var _names = __vectorart_names(_art, 1), _markers = [];
    for (var _i = 0; _i < array_length(_names); _i++)
    {
        _markers[_i] = { label: _names[_i], from: __vectorart_info(_art.handle, 10, _i), to: __vectorart_info(_art.handle, 11, _i) };
    }
    return _markers;
}

/// @func vectorart_get_slots(art)
/// @desc What a Lottie lets you change: see vectorart_slot_colour and its neighbours.
/// @param {Struct.VectorArt} art
/// @returns {Array<String>}
function vectorart_get_slots(_art) { return __vectorart_names(_art, 2); }

/// @func vectorart_get_themes(art)
/// @param {Struct.VectorArt} art
/// @returns {Array<String>} of a .lottie
function vectorart_get_themes(_art) { return __vectorart_names(_art, 3); }

/// @func vectorart_get_animations(art)
/// @param {Struct.VectorArt} art
/// @returns {Array<String>} of a .lottie: names for vectorart_load
function vectorart_get_animations(_art) { return __vectorart_names(_art, 4); }

/// @func vectorart_get_milliseconds(art)
/// @desc How long its last picture took to make, without the way to the graphics card.
/// @param {Struct.VectorArt} art
/// @returns {Real}
function vectorart_get_milliseconds(_art) { return __vectorart_info(_art.handle, 12, 0); }

// ---------------------------------------------------------------------------------------------------------------------- draw

/// Makes sure that the surface has the newest picture there is. False: there is none yet
/// @ignore
function __vectorart_look(_art, _w, _h)
{
    if (_art.handle == 0) return false;
    var _f = _art.smooth ? round(_art.frame * 100) / 100 : floor(_art.frame);
    if (_art.kind != VectorArtKind.Lottie) _f = 0;
    var _new = _art.__stale || _w != _art.__w || _h != _art.__h || _f != _art.__f, _lost = !surface_exists(_art.__surface);
    if (!_new && !_art.__waiting && !_lost) return true; // it stands still: nothing to do
    if (_new)
    {
        // the first one is waited for: nothing would be there otherwise
        var _serial = __vectorart_request(_art.handle, _w, _h, _f, !_art.background || _art.__stamp == 0);
        if (_serial < 0) return !_lost;
        _art.__serial = _serial;
        _art.__waiting = true;
        _art.__stale = false;
        _art.__w = _w;
        _art.__h = _h;
        _art.__f = _f;
    }
    if (_art.__waiting && __vectorart_done(_art.handle) >= _art.__serial) _art.__waiting = false;
    var _stamp = __vectorart_take(_art.handle);
    if (_stamp <= 0) return false;
    if (_stamp == _art.__stamp && !_lost) return true;
    var _pw = __vectorart_info(_art.handle, 13, 0), _ph = __vectorart_info(_art.handle, 14, 0);
    if (!_lost && (surface_get_width(_art.__surface) != _pw || surface_get_height(_art.__surface) != _ph))
    {
        surface_free(_art.__surface);
        _lost = true;
    }
    if (_lost)
    {
        var _depth = surface_get_depth_disable();
        surface_depth_disable(true);
        _art.__surface = surface_create(_pw, _ph);
        surface_depth_disable(_depth);
        if (!surface_exists(_art.__surface)) return false;
    }
    // a new buffer each time: browsers may read it later
    var _buffer = buffer_create(_pw * _ph * 4, buffer_fixed, 1);
    __vectorart_taken_read(_art.handle, _buffer);
    // Browsers: GameMaker puts the picture in at once, before shapes that were drawn earlier and still wait. Those would then be
    // filled with it. So they go first; and drawing it (with no size) tells GameMaker which texture is there now
    var _web = os_browser != browser_not_a_browser;
    if (_web) draw_flush();
    buffer_set_surface(_buffer, _art.__surface, 0);
    if (_web) draw_surface_ext(_art.__surface, 0, 0, 0, 0, 0, c_white, 0);
    buffer_delete(_buffer);
    _art.__stamp = _stamp;
    return true;
}

/// @func vectorart_draw(art, x, y, [width], [height], [angle], [colour], [alpha])
/// @desc Draws it, as sharp as the size asks for. Its picture is kept in a surface and only made again when the size, the frame
///       or something in it changes: one that stands still costs as much as a sprite. Only in Draw events.
/// @param {Struct.VectorArt} art
/// @param {Real} x where its origin_x, origin_y is: the top left unless you changed them
/// @param {Real} y
/// @param {Real} [width] the size on the screen; undefined = the one of the file. Negative = mirrored
/// @param {Real} [height] undefined = what the width needs to keep the form
/// @param {Real} [angle] in degrees, against the clock
/// @param {Constant.Colour} [colour]
/// @param {Real} [alpha]
/// @returns {Bool} false: nothing was drawn
function vectorart_draw(_art, _x, _y, _width = undefined, _height = undefined, _angle = 0, _colour = c_white, _alpha = 1)
{
    if (_width == undefined) _width = _height == undefined ? _art.width : _height * _art.width / _art.height;
    if (_height == undefined) _height = abs(_width) * _art.height / _art.width;
    var _pw = clamp(round(abs(_width) * _art.resolution), 1, 8192), _ph = clamp(round(abs(_height) * _art.resolution), 1, 8192);
    if (!__vectorart_look(_art, _pw, _ph)) return false;
    // its top left corner
    var _ox = -_width * _art.origin_x, _oy = -_height * _art.origin_y;
    var _left = _x + lengthdir_x(_ox, _angle) + lengthdir_x(_oy, _angle - 90), _top = _y + lengthdir_y(_ox, _angle) + lengthdir_y(_oy, _angle - 90);
    _art.__at = [_left, _top, _width, _height, _angle];
    var _s = _art.__surface, _sw = surface_get_width(_s), _sh = surface_get_height(_s);
    var _c = merge_colour(c_black, _colour, clamp(_alpha, 0, 1));
    gpu_push_state();
    gpu_set_blendenable(true);
    gpu_set_blendmode_ext(bm_one, bm_inv_src_alpha); // its colours are already multiplied with its alpha
    if (_sw != _width || _sh != _height || _angle != 0 || frac(_left) != 0 || frac(_top) != 0) gpu_set_tex_filter(true);
    draw_surface_ext(_s, _left, _top, _width / _sw, _height / _sh, _angle, _c, clamp(_alpha, 0, 1));
    gpu_pop_state();
    return true;
}

/// @func vectorart_draw_fit(art, x, y, width, height, [cover])
/// @desc Draws it as big as a rectangle allows, in its middle, without stretching it. The origin doesn't matter here.
/// @param {Struct.VectorArt} art
/// @param {Real} x the rectangle's left side
/// @param {Real} y its top
/// @param {Real} width
/// @param {Real} height
/// @param {Bool} [cover] true: it fills the rectangle, and may stick out
/// @returns {Bool}
function vectorart_draw_fit(_art, _x, _y, _width, _height, _cover = false)
{
    var _a = _width / _art.width, _b = _height / _art.height, _k = _cover ? max(_a, _b) : min(_a, _b), _w = _art.width * _k, _h = _art.height * _k;
    return vectorart_draw(_art, _x + (_width - _w) / 2 + _w * _art.origin_x, _y + (_height - _h) / 2 + _h * _art.origin_y, _w, _h);
}

/// @func vectorart_get_surface(art, [width], [height])
/// @desc Its newest picture as a surface, for shaders and particles. Its colours are multiplied with its alpha: draw it with
///       gpu_set_blendmode_ext(bm_one, bm_inv_src_alpha). Don't free it, and ask again in every Draw event.
/// @param {Struct.VectorArt} art
/// @param {Real} [width] in pixels
/// @param {Real} [height]
/// @returns {Id.Surface} -1 when there is none
function vectorart_get_surface(_art, _width = _art.width, _height = _art.height)
{
    return __vectorart_look(_art, clamp(round(_width), 1, 8192), clamp(round(_height), 1, 8192)) ? _art.__surface : -1;
}

/// @func vectorart_to_buffer(art, width, height, [frame], [premultiplied])
/// @desc A picture as a new buffer: 4 bytes for each pixel, red, green, blue, alpha. The game waits for it. Delete the buffer.
/// @param {Struct.VectorArt} art
/// @param {Real} width in pixels
/// @param {Real} height
/// @param {Real} [frame] the present one
/// @param {Bool} [premultiplied] true: the colours are multiplied with the alpha
/// @returns {Id.Buffer} or a negative VectorArtError
function vectorart_to_buffer(_art, _width, _height, _frame = _art.frame, _premultiplied = false)
{
    if (!(_width >= 1 && _height >= 1 && _width <= 8192 && _height <= 8192))
    {
        return __vectorart_error(VectorArtError.InvalidArgument, "a picture has 1 to 8192 pixels on each side");
    }
    _width = floor(_width);
    _height = floor(_height);
    var _buffer = buffer_create(_width * _height * 4, buffer_fixed, 1);
    var _result = __vectorart_render(_art.handle, _width, _height, _frame, _premultiplied, _buffer, 0);
    if (_result < 0)
    {
        buffer_delete(_buffer);
        return _result;
    }
    _art.__stale = true; // it has another size now
    return _buffer;
}

/// @func vectorart_to_sprite(art, width, height, [images], [origin_x], [origin_y], [from], [to])
/// @desc Makes a sprite: the best choice for a size that never changes, and for many copies at once. The game waits for it.
///       Free it with sprite_delete.
/// @param {Struct.VectorArt} art
/// @param {Real} width in pixels
/// @param {Real} height
/// @param {Real} [images] how many, spread over the animation
/// @param {Real} [origin_x] in pixels
/// @param {Real} [origin_y]
/// @param {Real} [from] first frame
/// @param {Real} [to] the frame after the last one
/// @returns {Asset.GMSprite} or a negative VectorArtError
function vectorart_to_sprite(_art, _width, _height, _images = 1, _origin_x = 0, _origin_y = 0, _from = undefined, _to = undefined)
{
    _width = floor(_width);
    _height = floor(_height);
    _images = max(1, floor(_images));
    _from ??= _images == 1 ? _art.frame : 0;
    _to ??= _art.frames;
    var _sprite = -1, _surface = -1;
    for (var _i = 0; _i < _images; _i++)
    {
        var _buffer = vectorart_to_buffer(_art, _width, _height, _from + (_to - _from) * _i / _images);
        if (_buffer < 0)
        {
            if (surface_exists(_surface)) surface_free(_surface);
            if (_sprite >= 0) sprite_delete(_sprite);
            return _buffer;
        }
        if (!surface_exists(_surface)) _surface = surface_create(_width, _height);
        buffer_set_surface(_buffer, _surface, 0);
        buffer_delete(_buffer);
        if (_i == 0) _sprite = sprite_create_from_surface(_surface, 0, 0, _width, _height, false, false, _origin_x, _origin_y);
        else sprite_add_from_surface(_sprite, _surface, 0, 0, _width, _height, false, false);
    }
    surface_free(_surface);
    return _sprite;
}

// ---------------------------------------------------------------------------------------------------------------------- play

/// @func vectorart_play(art, [loop], [from], [to])
/// @desc Plays a Lottie from the beginning, or a part of it. vectorart_update moves it on. art.playing = false stops it,
///       true goes on; art.rate is its speed.
/// @param {Struct.VectorArt} art
/// @param {Enum.VectorArtLoop} [loop]
/// @param {Real} [from] first frame
/// @param {Real} [to] the frame after the last one
function vectorart_play(_art, _loop = VectorArtLoop.Loop, _from = 0, _to = _art.frames)
{
    _art.__from = clamp(min(_from, _to), 0, _art.frames);
    _art.__to = clamp(max(_from, _to), 0, _art.frames);
    _art.__way = 1;
    _art.loop = _loop;
    _art.playing = true;
    _art.frame = _art.rate < 0 ? __vectorart_last(_art) : _art.__from;
}

/// @func vectorart_play_marker(art, marker, [loop])
/// @desc Plays the part of a Lottie that has this name.
/// @param {Struct.VectorArt} art
/// @param {String} marker
/// @param {Enum.VectorArtLoop} [loop]
/// @returns {Real} a VectorArtError
function vectorart_play_marker(_art, _marker, _loop = VectorArtLoop.Once)
{
    var _i = __vectorart_find(_art.handle, 1, _marker);
    if (_i < 0) return _i;
    var _from = __vectorart_info(_art.handle, 10, _i), _to = __vectorart_info(_art.handle, 11, _i);
    vectorart_play(_art, _loop, _from, _to > _from ? _to : min(_from + 1, _art.frames));
    return VectorArtError.Ok;
}

/// The last frame of the part that plays: the end itself would be the beginning again
/// @ignore
function __vectorart_last(_art) { return max(_art.__from, _art.__to - 1); }

/// @func vectorart_update(art, [seconds])
/// @desc Moves a playing Lottie on. Call it once in a Step event.
/// @param {Struct.VectorArt} art
/// @param {Real} [seconds] the time since the last step
function vectorart_update(_art, _seconds = delta_time / 1000000)
{
    if (!_art.playing) return;
    var _from = _art.__from, _last = __vectorart_last(_art), _step = _seconds * _art.fps_file * _art.rate, _event = undefined;
    if (_art.loop == VectorArtLoop.PingPong)
    {
        var _way = max(_last - _from, 0.001), _at = clamp(_art.frame - _from, 0, _way);
        _at = (_art.__way > 0 ? _at : 2 * _way - _at) + _step;
        var _turns = floor(_at / (2 * _way));
        if (_turns != 0) _event = _art.on_loop;
        _at -= _turns * 2 * _way;
        _art.__way = _at <= _way ? 1 : -1;
        _art.frame = _from + (_at <= _way ? _at : 2 * _way - _at);
    }
    else if (_art.loop == VectorArtLoop.Loop)
    {
        var _long = max(_art.__to - _from, 0.001), _pos = _art.frame - _from + _step, _times = floor(_pos / _long);
        if (_times != 0) _event = _art.on_loop;
        _art.frame = _from + _pos - _times * _long;
    }
    else
    {
        _art.frame += _step;
        if ((_step > 0 && _art.frame >= _last) || (_step < 0 && _art.frame <= _from))
        {
            _art.frame = _step > 0 ? _last : _from;
            _art.playing = false;
            _event = _art.on_finish;
        }
    }
    if (_event != undefined) _event(_art);
}

// ------------------------------------------------------------------------------------------------------ change what is in it

/// The number of an element: a name of a file, or the number that a function of a drawing gave
/// @ignore
function __vectorart_element(_art, _element)
{
    if (is_numeric(_element)) return _element;
    var _i = __vectorart_find(_art.handle, 0, _element);
    return _i < 0 ? _i : _i + 1;
}

/// @ignore
function __vectorart_set(_art, _element, _at, _values)
{
    var _i = __vectorart_element(_art, _element);
    if (_i < 0) return _i;
    var _key = $"e{_i}", _all = _art.__changes[$ _key];
    if (_all == undefined)
    {
        _all = [-1, -1, 0, 0, 0, 0, -1, 0, 0, 0, 0, 1, 1, 0, 0, 0];
        _art.__changes[$ _key] = _all;
    }
    for (var _k = 0; _k < array_length(_values); _k++) _all[_at + _k] = _values[_k];
    return __vectorart_changed(_art, __vectorart_element_set(_art.handle, _i, _all));
}

/// @func vectorart_element_visible(art, element, visible)
/// @desc Shows or hides an element: an id of an SVG, a layer of a Lottie, or a number of a drawing.
/// @param {Struct.VectorArt} art
/// @param {String|Real} element
/// @param {Bool} visible
/// @returns {Real} a VectorArtError
function vectorart_element_visible(_art, _element, _visible) { return __vectorart_set(_art, _element, 0, [_visible ? 1 : 0]); }

/// @func vectorart_element_alpha(art, element, alpha)
/// @param {Struct.VectorArt} art
/// @param {String|Real} element
/// @param {Real} alpha 0 to 1, times the one of the file
/// @returns {Real} a VectorArtError
function vectorart_element_alpha(_art, _element, _alpha) { return __vectorart_set(_art, _element, 1, [clamp(_alpha, 0, 1)]); }

/// @func vectorart_element_fill(art, element, colour)
/// @desc Fills everything of the element that is filled with one colour. undefined = as it was
/// @param {Struct.VectorArt} art
/// @param {String|Real} element
/// @param {Constant.Colour} colour
/// @returns {Real} a VectorArtError
function vectorart_element_fill(_art, _element, _colour) { return __vectorart_set(_art, _element, 2, _colour == undefined ? [0, 0] : [1, _colour]); }

/// @func vectorart_element_stroke(art, element, colour, [width])
/// @desc The colour of its lines, and how wide they are. undefined = as it was
/// @param {Struct.VectorArt} art
/// @param {String|Real} element
/// @param {Constant.Colour} colour
/// @param {Real} [width] in units of the file
/// @returns {Real} a VectorArtError
function vectorart_element_stroke(_art, _element, _colour, _width = undefined)
{
    return __vectorart_set(_art, _element, 4, [_colour == undefined ? 0 : 1, _colour ?? 0, _width ?? -1]);
}

/// @func vectorart_element_transform(art, element, move_x, move_y, [angle], [xscale], [yscale], [pivot_x], [pivot_y])
/// @desc Moves, turns and scales an element, on top of what the file does with it. All in units of the file.
/// @param {Struct.VectorArt} art
/// @param {String|Real} element
/// @param {Real} move_x
/// @param {Real} move_y
/// @param {Real} [angle] in degrees, against the clock
/// @param {Real} [xscale]
/// @param {Real} [yscale]
/// @param {Real} [pivot_x] what it turns and grows around: the middle of the element unless you say both
/// @param {Real} [pivot_y]
/// @returns {Real} a VectorArtError
function vectorart_element_transform(_art, _element, _move_x, _move_y, _angle = 0, _xscale = 1, _yscale = 1, _pivot_x = undefined, _pivot_y = undefined)
{
    var _pivot = _pivot_x != undefined && _pivot_y != undefined;
    return __vectorart_set(_art, _element, 7, [1, _move_x, _move_y, _angle, _xscale, _yscale, _pivot ? 1 : 0, _pivot ? _pivot_x : 0, _pivot ? _pivot_y : 0]);
}

/// @func vectorart_element_reset(art, [element])
/// @desc Takes back what the vectorart_element functions changed.
/// @param {Struct.VectorArt} art
/// @param {String|Real} [element] all of them
/// @returns {Real} a VectorArtError
function vectorart_element_reset(_art, _element = undefined)
{
    var _none = [-1, -1, 0, 0, 0, 0, -1, 0, 0, 0, 0, 1, 1, 0, 0, 0];
    if (_element != undefined)
    {
        var _i = __vectorart_element(_art, _element);
        if (_i < 0) return _i;
        struct_remove(_art.__changes, $"e{_i}");
        return __vectorart_changed(_art, __vectorart_element_set(_art.handle, _i, _none));
    }
    var _keys = struct_get_names(_art.__changes);
    for (var _k = 0; _k < array_length(_keys); _k++) __vectorart_element_set(_art.handle, real(string_delete(_keys[_k], 1, 1)), _none);
    _art.__changes = {};
    _art.__stale = true;
    return VectorArtError.Ok;
}

/// @func vectorart_recolour(art, colours)
/// @desc Changes colours wherever they are, in gradients too: team colours, for example.
///       vectorart_recolour(ship, [c_red, c_blue, c_white, c_yellow]) makes red blue, and white yellow. [] = as it was
/// @param {Struct.VectorArt} art
/// @param {Array<Constant.Colour>} colours from, to, from, to...
/// @returns {Real} a VectorArtError
function vectorart_recolour(_art, _colours) { return __vectorart_changed(_art, __vectorart_recolour(_art.handle, _colours)); }

// ----------------------------------------------------------------------------------------------------------- where the mouse is

/// @func vectorart_to_local(art, x, y)
/// @desc From the room to units of the file, for the place where it was drawn last.
/// @param {Struct.VectorArt} art
/// @param {Real} x
/// @param {Real} y
/// @returns {Array<Real>} [x, y], or undefined when it wasn't drawn yet
function vectorart_to_local(_art, _x, _y)
{
    var _at = _art.__at;
    if (_at == undefined || _at[2] == 0 || _at[3] == 0) return undefined;
    var _dx = _x - _at[0], _dy = _y - _at[1], _cos = dcos(_at[4]), _sin = dsin(_at[4]);
    return [(_dx * _cos - _dy * _sin) / _at[2] * _art.width, (_dx * _sin + _dy * _cos) / _at[3] * _art.height];
}

/// @func vectorart_hit(art, x, y, [min_alpha])
/// @desc Is there something of its picture at this point, for example under the mouse? To the pixel, where it was drawn last.
/// @param {Struct.VectorArt} art
/// @param {Real} x in the room
/// @param {Real} y
/// @param {Real} [min_alpha] what is fainter doesn't count
/// @returns {Bool}
function vectorart_hit(_art, _x, _y, _min_alpha = 0.1)
{
    var _p = vectorart_to_local(_art, _x, _y);
    return _p != undefined && __vectorart_taken_alpha(_art.handle, _p[0] / _art.width, _p[1] / _art.height) >= max(_min_alpha, 0.001);
}

/// @func vectorart_element_hit(art, element, x, y, [visible_only])
/// @desc Is this element at the point, whatever lies over it? The game waits for the answer: ask vectorart_hit first.
/// @param {Struct.VectorArt} art
/// @param {String|Real} element
/// @param {Real} x in the room
/// @param {Real} y
/// @param {Bool} [visible_only] false: hidden ones count too
/// @returns {Bool}
function vectorart_element_hit(_art, _element, _x, _y, _visible_only = true)
{
    var _p = vectorart_to_local(_art, _x, _y), _i = __vectorart_element(_art, _element);
    return _p != undefined && _i > 0 && __vectorart_element_hit(_art.handle, _i, _p[0], _p[1], _visible_only) > 0;
}

/// @func vectorart_element_get_bounds(art, element)
/// @desc The rectangle around an element as it is now, in units of the file.
/// @param {Struct.VectorArt} art
/// @param {String|Real} element
/// @returns {Array<Real>} [x, y, width, height], or undefined when it isn't there in this frame
function vectorart_element_get_bounds(_art, _element)
{
    var _i = __vectorart_element(_art, _element);
    if (_i < 0) return undefined;
    var _box = __vectorart_element_bounds(_art.handle, _i);
    return array_length(_box) == 4 ? _box : undefined;
}

// ------------------------------------------------------------------------------------------------- slots and themes of Lottie

/// @func vectorart_slot_colour(art, slot, colour, [alpha])
/// @desc Gives a slot another colour. Slots are what the maker of a Lottie left open: vectorart_get_slots has their names.
/// @param {Struct.VectorArt} art
/// @param {String} slot
/// @param {Constant.Colour} colour
/// @param {Real} [alpha]
/// @returns {Real} a VectorArtError
function vectorart_slot_colour(_art, _slot, _colour, _alpha = 1) { return __vectorart_changed(_art, __vectorart_slot_set(_art.handle, _slot, 2, [_colour, _alpha], "")); }

/// @func vectorart_slot_number(art, slot, value)
/// @param {Struct.VectorArt} art
/// @param {String} slot
/// @param {Real} value a width, an angle, an opacity from 0 to 100...
/// @returns {Real} a VectorArtError
function vectorart_slot_number(_art, _slot, _value) { return __vectorart_changed(_art, __vectorart_slot_set(_art.handle, _slot, 0, [_value], "")); }

/// @func vectorart_slot_vector(art, slot, x, y)
/// @param {Struct.VectorArt} art
/// @param {String} slot
/// @param {Real} x of a position, or a scale from 0 to 100
/// @param {Real} y
/// @returns {Real} a VectorArtError
function vectorart_slot_vector(_art, _slot, _x, _y) { return __vectorart_changed(_art, __vectorart_slot_set(_art.handle, _slot, 1, [_x, _y], "")); }

/// @func vectorart_slot_text(art, slot, text)
/// @desc Other words for a text that has a slot, in the look it has.
/// @param {Struct.VectorArt} art
/// @param {String} slot
/// @param {String} text
/// @returns {Real} a VectorArtError
function vectorart_slot_text(_art, _slot, _text) { return __vectorart_changed(_art, __vectorart_slot_set(_art.handle, _slot, 3, [], string(_text))); }

/// @func vectorart_slot_json(art, slot, json)
/// @desc Any value, animated ones too: what the file has in "p", for example {"a":0,"k":[1,0,0,1]}
/// @param {Struct.VectorArt} art
/// @param {String} slot
/// @param {String} json
/// @returns {Real} a VectorArtError
function vectorart_slot_json(_art, _slot, _json) { return __vectorart_changed(_art, __vectorart_slot_set(_art.handle, _slot, 4, [], _json)); }

/// @func vectorart_slots_json(art, json)
/// @desc Many slots at once, as tools write them: {"slot": {"p": ...}, ...}
/// @param {Struct.VectorArt} art
/// @param {String} json
/// @returns {Real} a VectorArtError
function vectorart_slots_json(_art, _json) { return __vectorart_changed(_art, __vectorart_slots(_art.handle, 1, _json)); }

/// @func vectorart_slots_reset(art)
/// @desc All slots as they are in the file.
/// @param {Struct.VectorArt} art
/// @returns {Real} a VectorArtError
function vectorart_slots_reset(_art) { return __vectorart_changed(_art, __vectorart_slots(_art.handle, 0, "")); }

/// @func vectorart_theme(art, theme)
/// @desc Another look that a .lottie file brings. "" = none
/// @param {Struct.VectorArt} art
/// @param {String} theme
/// @returns {Real} a VectorArtError
function vectorart_theme(_art, _theme) { return __vectorart_changed(_art, __vectorart_slots(_art.handle, 2, _theme)); }

// ------------------------------------------------------------------------------------------------------------- your own shapes

/// @func vectorart_create(width, height)
/// @desc An empty drawing. Add shapes, texts and pictures to it, and draw it as every other art. What you add stays: change it
///       with the number you get for it.
/// @param {Real} width in units of your own: it can be drawn at every size
/// @param {Real} height
/// @returns {Struct.VectorArt} or undefined
function vectorart_create(_width, _height)
{
    var _handle = __vectorart_create(_width, _height);
    return _handle > 0 ? new VectorArt(_handle) : undefined;
}

/// @func VectorArtPath()
/// @desc The outline of a shape. Its functions can be chained: new VectorArtPath().move_to(0, 0).line_to(9, 9).close()
///       Angles are GameMaker's: 0 is right, 90 is up.
function VectorArtPath() constructor
{
    numbers = [];

    static move_to = function(_x, _y)
    {
        array_push(numbers, 1, _x, _y);
        return self;
    };
    static line_to = function(_x, _y)
    {
        array_push(numbers, 2, _x, _y);
        return self;
    };
    /// A curve with two control points
    static curve_to = function(_x1, _y1, _x2, _y2, _x, _y)
    {
        array_push(numbers, 3, _x1, _y1, _x2, _y2, _x, _y);
        return self;
    };
    /// A curve with one control point
    static quad_to = function(_x1, _y1, _x, _y)
    {
        array_push(numbers, 4, _x1, _y1, _x, _y);
        return self;
    };
    /// A part of an ellipse. join: a line leads to its beginning
    static arc = function(_x, _y, _radius_x, _radius_y, _from, _sweep, _join = false)
    {
        array_push(numbers, 5, _x, _y, _radius_x, _radius_y, _from, _sweep, _join ? 1 : 0);
        return self;
    };
    static rect = function(_x, _y, _width, _height, _corner = 0)
    {
        array_push(numbers, 6, _x, _y, _width, _height, _corner);
        return self;
    };
    static ellipse = function(_x, _y, _radius_x, _radius_y = _radius_x)
    {
        array_push(numbers, 7, _x, _y, _radius_x, _radius_y);
        return self;
    };
    /// points: [x, y, x, y...]
    static polygon = function(_points, _closed = true)
    {
        for (var _i = 0; _i + 1 < array_length(_points); _i += 2) array_push(numbers, _i == 0 ? 1 : 2, _points[_i], _points[_i + 1]);
        if (_closed) array_push(numbers, 0);
        return self;
    };
    static star = function(_x, _y, _points, _outer, _inner, _angle = 90)
    {
        _points = clamp(floor(_points), 2, 1000);
        for (var _i = 0; _i < _points * 2; _i++)
        {
            var _r = _i mod 2 == 0 ? _outer : _inner, _a = _angle + 180 * _i / _points;
            array_push(numbers, _i == 0 ? 1 : 2, _x + lengthdir_x(_r, _a), _y + lengthdir_y(_r, _a));
        }
        array_push(numbers, 0);
        return self;
    };
    static close = function()
    {
        array_push(numbers, 0);
        return self;
    };
    static clear = function()
    {
        numbers = [];
        return self;
    };
}

/// @func VectorArtStyle([fill], [stroke], [stroke_width])
/// @desc How a shape or a text looks. Change its fields as you like, then give it to a shape: later changes need
///       vectorart_shape_set_style.
/// @param {Constant.Colour|Struct} [fill] a colour, a gradient, or undefined: not filled
/// @param {Constant.Colour|Struct} [stroke] of its line, the same
/// @param {Real} [stroke_width]
function VectorArtStyle(_fill = undefined, _stroke = undefined, _stroke_width = 1) constructor
{
    fill = _fill;
    fill_alpha = 1;
    stroke = _stroke;
    stroke_alpha = 1;
    stroke_width = _stroke_width;
    cap = VectorArtCap.Butt;
    corners = VectorArtJoin.Miter;
    miter = 4;              // how far a sharp corner may stick out
    dash = [];              // [line, gap, line, gap...]
    dash_offset = 0;
    trim_start = 0;         // only a part of the line is drawn: 0 to 1
    trim_end = 1;
    even_odd = false;       // where a path crosses itself there are holes
    stroke_first = false;   // true: the fill lies over the line
}

/// @func vectorart_gradient_linear(x1, y1, x2, y2, stops, [spread])
/// @desc A gradient for a VectorArtStyle, in units of the drawing.
/// @param {Real} x1
/// @param {Real} y1
/// @param {Real} x2
/// @param {Real} y2
/// @param {Array} stops [[0, colour, alpha], [1, colour, alpha]...]: 0 is the beginning, 1 the end; alpha can be left out
/// @param {Enum.VectorArtSpread} [spread]
/// @returns {Struct}
function vectorart_gradient_linear(_x1, _y1, _x2, _y2, _stops, _spread = VectorArtSpread.Pad)
{
    return { shape: [2, _x1, _y1, _x2, _y2, 0, 0], spread: _spread, stops: _stops };
}

/// @func vectorart_gradient_radial(x, y, radius, stops, [spread], [focus_x], [focus_y])
/// @param {Real} x
/// @param {Real} y
/// @param {Real} radius
/// @param {Array} stops
/// @param {Enum.VectorArtSpread} [spread]
/// @param {Real} [focus_x] where it begins: the middle
/// @param {Real} [focus_y]
/// @returns {Struct}
function vectorart_gradient_radial(_x, _y, _radius, _stops, _spread = VectorArtSpread.Pad, _focus_x = _x, _focus_y = _y)
{
    return { shape: [3, _x, _y, _radius, _focus_x, _focus_y, 0], spread: _spread, stops: _stops };
}

/// @func vectorart_gradient_conic(x, y, angle, stops)
/// @desc The colours go around a point, with the clock.
/// @param {Real} x
/// @param {Real} y
/// @param {Real} angle where it begins, as GameMaker's angles
/// @param {Array} stops
/// @returns {Struct}
function vectorart_gradient_conic(_x, _y, _angle, _stops)
{
    return { shape: [4, _x, _y, -_angle, 0, 0, 0], spread: VectorArtSpread.Pad, stops: _stops };
}

/// @ignore
function __vectorart_ink(_to, _ink, _alpha)
{
    if (_ink == undefined)
    {
        array_push(_to, 0);
        return;
    }
    if (!is_struct(_ink))
    {
        array_push(_to, 1, _ink, _alpha);
        return;
    }
    for (var _i = 0; _i < 7; _i++) array_push(_to, _ink.shape[_i]);
    var _n = array_length(_ink.stops);
    array_push(_to, _ink.spread, _n);
    for (var _k = 0; _k < _n; _k++)
    {
        var _stop = _ink.stops[_k];
        array_push(_to, _stop[0], _stop[1], _alpha * (array_length(_stop) > 2 ? _stop[2] : 1));
    }
}

/// The numbers as readStyle in drawing.cpp wants them
/// @ignore
function __vectorart_style(_style)
{
    var _v = [], _n = array_length(_style.dash);
    __vectorart_ink(_v, _style.fill, _style.fill_alpha);
    __vectorart_ink(_v, _style.stroke, _style.stroke_alpha);
    array_push(_v, _style.stroke_width, _style.cap, _style.corners, _style.miter, _style.trim_start, _style.trim_end, _style.even_odd ? 1 : 0, _style.stroke_first ? 1 : 0,
        _style.dash_offset, _n);
    for (var _i = 0; _i < _n; _i++) array_push(_v, _style.dash[_i]);
    return _v;
}

/// @ignore
function __vectorart_path(_path) { return is_struct(_path) ? _path.numbers : []; }

/// @ignore
function __vectorart_path_text(_path) { return is_string(_path) ? (_path == "" ? " " : _path) : ""; }

/// @func vectorart_shape_add(art, path, style, [group])
/// @desc Adds a shape on top of what is there.
/// @param {Struct.VectorArt} art made with vectorart_create
/// @param {Struct.VectorArtPath|String} path or the text of an SVG path: "M0 0 L10 10"
/// @param {Struct.VectorArtStyle} style
/// @param {Real} [group] from vectorart_group_add
/// @returns {Real} the number of the shape, or a negative VectorArtError
function vectorart_shape_add(_art, _path, _style, _group = 0)
{
    return __vectorart_changed(_art, __vectorart_add_shape(_art.handle, _group, __vectorart_path(_path), __vectorart_path_text(_path), __vectorart_style(_style)));
}

/// @func vectorart_shape_set_path(art, shape, path)
/// @param {Struct.VectorArt} art
/// @param {Real} shape
/// @param {Struct.VectorArtPath|String} path
/// @returns {Real} a VectorArtError
function vectorart_shape_set_path(_art, _shape, _path)
{
    return __vectorart_changed(_art, __vectorart_change_shape(_art.handle, _shape, 1, __vectorart_path(_path), __vectorart_path_text(_path), []));
}

/// @func vectorart_shape_set_style(art, shape, style)
/// @desc Another look for a shape or a text.
/// @param {Struct.VectorArt} art
/// @param {Real} shape
/// @param {Struct.VectorArtStyle} style
/// @returns {Real} a VectorArtError
function vectorart_shape_set_style(_art, _shape, _style)
{
    return __vectorart_changed(_art, __vectorart_change_shape(_art.handle, _shape, 2, [], "", __vectorart_style(_style)));
}

/// @func vectorart_group_add(art, [group])
/// @desc A group holds other elements: move, hide, clip or blur them together.
/// @param {Struct.VectorArt} art
/// @param {Real} [group] the one it is in
/// @returns {Real} its number, or a negative VectorArtError
function vectorart_group_add(_art, _group = 0) { return __vectorart_changed(_art, __vectorart_add_group(_art.handle, _group)); }

/// @func vectorart_font_add(name, filename)
/// @desc Loads a font (.ttf or .otf) for texts in drawings, SVG and Lottie files. Files find it by the name they use for it.
/// @param {String} name
/// @param {String} filename
/// @returns {Real} a VectorArtError
function vectorart_font_add(_name, _filename)
{
    var _buffer = __vectorart_file(_filename);
    if (_buffer < 0) return VectorArtError.InvalidFile;
    var _result = __vectorart_font_add(_name, _buffer, 0, -1);
    buffer_delete(_buffer);
    return _result;
}

/// @func vectorart_text_add(art, text, x, y, style, [options], [group])
/// @desc Adds a text. Its letters are shapes: they can have gradients, and stay sharp.
/// @param {Struct.VectorArt} art
/// @param {String} text
/// @param {Real} x
/// @param {Real} y
/// @param {Struct.VectorArtStyle} style its fill, and the colour and width of its line
/// @param {Struct} [options] { font, size (24), halign, valign, box_width, box_height, wrap (a VectorArtWrap), letter_spacing (1),
///        line_spacing (1), slant (0 to 0.5) }
/// @param {Real} [group]
/// @returns {Real} its number, or a negative VectorArtError
function vectorart_text_add(_art, _text, _x, _y, _style, _options = {}, _group = 0)
{
    var _look = [_x, _y, _options[$ "size"] ?? 24, (_options[$ "halign"] ?? fa_left) / 2, (_options[$ "valign"] ?? fa_top) / 2,
        _options[$ "box_width"] ?? 0, _options[$ "box_height"] ?? 0, _options[$ "letter_spacing"] ?? 1, _options[$ "line_spacing"] ?? 1,
        _options[$ "slant"] ?? 0, _options[$ "wrap"] ?? VectorArtWrap.None];
    return __vectorart_changed(_art, __vectorart_add_text(_art.handle, _group, string(_text), _options[$ "font"] ?? "", _look, __vectorart_style(_style)));
}

/// @func vectorart_text_set(art, element, text)
/// @param {Struct.VectorArt} art
/// @param {Real} element
/// @param {String} text
/// @returns {Real} a VectorArtError
function vectorart_text_set(_art, _element, _text) { return __vectorart_changed(_art, __vectorart_change_text(_art.handle, _element, string(_text))); }

/// @func vectorart_picture_add(art, source, x, y, [width], [height], [group])
/// @desc Adds a PNG, JPEG or WebP picture.
/// @param {Struct.VectorArt} art
/// @param {String|Id.Buffer} source the name of a file, or a buffer with one
/// @param {Real} x
/// @param {Real} y
/// @param {Real} [width] 0 = what keeps its form
/// @param {Real} [height]
/// @param {Real} [group]
/// @returns {Real} its number, or a negative VectorArtError
function vectorart_picture_add(_art, _source, _x, _y, _width = 0, _height = 0, _group = 0)
{
    var _buffer = is_string(_source) ? __vectorart_file(_source) : _source;
    if (is_string(_source) && _buffer < 0) return VectorArtError.InvalidFile;
    var _result = __vectorart_add_picture(_art.handle, _group, _buffer, 0, -1, [_x, _y, _width, _height]);
    if (is_string(_source)) buffer_delete(_buffer);
    return __vectorart_changed(_art, _result);
}

/// @func vectorart_clip(art, element, path, [even_odd])
/// @desc Only what is inside the path is drawn of an element or a group. undefined = everything again
/// @param {Struct.VectorArt} art
/// @param {Real} element
/// @param {Struct.VectorArtPath|String} path
/// @param {Bool} [even_odd]
/// @returns {Real} a VectorArtError
function vectorart_clip(_art, _element, _path, _even_odd = false)
{
    return __vectorart_changed(_art, __vectorart_clip(_art.handle, _element, _path == undefined ? 0 : 1, __vectorart_path(_path), __vectorart_path_text(_path), _even_odd));
}

/// @func vectorart_mask(art, element, by, [method])
/// @desc An element or a group becomes the mask of another one. It isn't drawn any more, and goes when that one goes.
/// @param {Struct.VectorArt} art
/// @param {Real} element
/// @param {Real} by the mask. 0 = none
/// @param {Enum.VectorArtMask} [method]
/// @returns {Real} a VectorArtError
function vectorart_mask(_art, _element, _by, _method = VectorArtMask.Alpha) { return __vectorart_changed(_art, __vectorart_mask(_art.handle, _element, _by, _method)); }

/// @func vectorart_blend(art, element, mode)
/// @desc How an element mixes with what is under it in the same drawing.
/// @param {Struct.VectorArt} art
/// @param {Real} element
/// @param {Enum.VectorArtBlend} mode
/// @returns {Real} a VectorArtError
function vectorart_blend(_art, _element, _mode) { return __vectorart_changed(_art, __vectorart_blend(_art.handle, _element, _mode)); }

/// @func vectorart_group_blur(art, group, amount)
/// @desc Blurs a group. Effects add up until vectorart_group_clear_effects. They cost much more than shapes.
/// @param {Struct.VectorArt} art
/// @param {Real} group
/// @param {Real} amount 0 to 200
/// @returns {Real} a VectorArtError
function vectorart_group_blur(_art, _group, _amount) { return __vectorart_changed(_art, __vectorart_effect(_art.handle, _group, 1, [_amount])); }

/// @func vectorart_group_shadow(art, group, colour, alpha, move_x, move_y, blur)
/// @param {Struct.VectorArt} art
/// @param {Real} group
/// @param {Constant.Colour} colour
/// @param {Real} alpha
/// @param {Real} move_x
/// @param {Real} move_y
/// @param {Real} blur
/// @returns {Real} a VectorArtError
function vectorart_group_shadow(_art, _group, _colour, _alpha, _move_x, _move_y, _blur)
{
    return __vectorart_changed(_art, __vectorart_effect(_art.handle, _group, 2, [_colour, _alpha, _move_x, _move_y, _blur]));
}

/// @func vectorart_group_clear_effects(art, group)
/// @param {Struct.VectorArt} art
/// @param {Real} group
/// @returns {Real} a VectorArtError
function vectorart_group_clear_effects(_art, _group) { return __vectorart_changed(_art, __vectorart_effect(_art.handle, _group, 0, [])); }

/// @func vectorart_remove(art, [element])
/// @desc Takes an element out of a drawing, a group with all that is in it.
/// @param {Struct.VectorArt} art
/// @param {Real} [element] everything
/// @returns {Real} a VectorArtError
function vectorart_remove(_art, _element = 0)
{
    var _result = __vectorart_remove(_art.handle, _element);
    if (_result >= 0)
    {
        if (_element == 0) _art.__changes = {};
        else struct_remove(_art.__changes, $"e{_element}");
    }
    return __vectorart_changed(_art, _result);
}
