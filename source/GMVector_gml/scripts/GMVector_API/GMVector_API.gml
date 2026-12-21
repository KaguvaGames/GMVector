// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum VectorArtError
{
    Ok = 0,
    InvalidHandle = -1,
    InvalidArgument = -2,
    InvalidFile = -3,
    TooBig = -4,
    OutOfMemory = -5,
    NotSupported = -6,
    NotFound = -7,
    NothingDrawn = -8,
    Internal = -9
}

enum VectorArtKind
{
    Svg = 0,
    Lottie = 1,
    Drawing = 2
}

enum VectorArtCap
{
    Butt = 0,
    Round = 1,
    Square = 2
}

enum VectorArtJoin
{
    Miter = 0,
    Round = 1,
    Bevel = 2
}

enum VectorArtSpread
{
    Pad = 0,
    Reflect = 1,
    Repeat = 2
}

enum VectorArtMask
{
    None = 0,
    Alpha = 1,
    InvAlpha = 2,
    Luma = 3,
    InvLuma = 4
}

enum VectorArtBlend
{
    Normal = 0,
    Multiply = 1,
    Screen = 2,
    Overlay = 3,
    Darken = 4,
    Lighten = 5,
    ColourDodge = 6,
    ColourBurn = 7,
    HardLight = 8,
    SoftLight = 9,
    Difference = 10,
    Exclusion = 11,
    Hue = 12,
    Saturation = 13,
    Colour = 14,
    Luminosity = 15,
    Add = 16
}

enum VectorArtWrap
{
    None = 0,
    Character = 1,
    Word = 2,
    Smart = 3,
    Ellipsis = 4
}

// #####################################################################
// # Constructors
// #####################################################################

// #####################################################################
// # Codecs
// #####################################################################

// #####################################################################
// # Functions
// #####################################################################

// Skipping function vectorart_get_version (no wrapper is required)


// Skipping function vectorart_library_version (no wrapper is required)


// Skipping function vectorart_is_ready (no wrapper is required)


// Skipping function vectorart_last_error_code (no wrapper is required)


// Skipping function vectorart_last_error (no wrapper is required)


// Skipping function vectorart_get_count (no wrapper is required)


// Skipping function vectorart_font_remove (no wrapper is required)


// Skipping function vectorart_shutdown (no wrapper is required)


/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _bytes
 * @param {String} _animation
 * @param {Bool} _expressions
 * @returns {Real}
 */
function __vectorart_load(_buffer, _offset, _bytes, _animation, _expressions)
{
    var __available__ = __GMVector_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _bytes, type: Float64
    if (!is_numeric(_bytes)) show_error($"{_GMFUNCTION_} :: _bytes expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _bytes);

    // param: _animation, type: String
    if (!is_string(_animation)) show_error($"{_GMFUNCTION_} :: _animation expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_animation));
    buffer_write(__args_buffer__, buffer_string, _animation);

    // param: _expressions, type: Bool
    if (!is_bool(_expressions)) show_error($"{_GMFUNCTION_} :: _expressions expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _expressions);

    __GMVector_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    var __return_value__ = ____vectorart_load(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _bytes
 * @param {String} _animation
 * @param {Bool} _expressions
 * @param {Function} _callback
 * @returns {Real}
 */
function __vectorart_load_async(_buffer, _offset, _bytes, _animation, _expressions, _callback)
{
    var __available__ = __GMVector_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMVector_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _bytes, type: Float64
    if (!is_numeric(_bytes)) show_error($"{_GMFUNCTION_} :: _bytes expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _bytes);

    // param: _animation, type: String
    if (!is_string(_animation)) show_error($"{_GMFUNCTION_} :: _animation expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_animation));
    buffer_write(__args_buffer__, buffer_string, _animation);

    // param: _expressions, type: Bool
    if (!is_bool(_expressions)) show_error($"{_GMFUNCTION_} :: _expressions expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _expressions);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    __GMVector_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    var __return_value__ = ____vectorart_load_async(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function __vectorart_create (no wrapper is required)


// Skipping function __vectorart_error (no wrapper is required)


// Skipping function __vectorart_free (no wrapper is required)


// Skipping function __vectorart_info (no wrapper is required)


// Skipping function __vectorart_name (no wrapper is required)


// Skipping function __vectorart_find (no wrapper is required)


// Skipping function __vectorart_request (no wrapper is required)


// Skipping function __vectorart_done (no wrapper is required)


// Skipping function __vectorart_take (no wrapper is required)


/**
 * @param {Real} _art
 * @param {Id.Buffer} _destination
 * @returns {Real}
 */
function __vectorart_taken_read(_art, _destination)
{
    var __available__ = __GMVector_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _art, type: Float64
    if (!is_numeric(_art)) show_error($"{_GMFUNCTION_} :: _art expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _art);

    // param: _destination, type: Buffer
    if (!buffer_exists(_destination)) show_error($"{_GMFUNCTION_} :: _destination expected Id.Buffer", true);

    __GMVector_queue_buffer(buffer_get_address(_destination), buffer_get_size(_destination));
    var __return_value__ = ____vectorart_taken_read(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function __vectorart_taken_alpha (no wrapper is required)


/**
 * @param {Real} _art
 * @param {Real} _width
 * @param {Real} _height
 * @param {Real} _frame
 * @param {Bool} _premultiplied
 * @param {Id.Buffer} _destination
 * @param {Real} _offset
 * @returns {Real}
 */
function __vectorart_render(_art, _width, _height, _frame, _premultiplied, _destination, _offset)
{
    var __available__ = __GMVector_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _art, type: Float64
    if (!is_numeric(_art)) show_error($"{_GMFUNCTION_} :: _art expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _art);

    // param: _width, type: Float64
    if (!is_numeric(_width)) show_error($"{_GMFUNCTION_} :: _width expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _width);

    // param: _height, type: Float64
    if (!is_numeric(_height)) show_error($"{_GMFUNCTION_} :: _height expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _height);

    // param: _frame, type: Float64
    if (!is_numeric(_frame)) show_error($"{_GMFUNCTION_} :: _frame expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _frame);

    // param: _premultiplied, type: Bool
    if (!is_bool(_premultiplied)) show_error($"{_GMFUNCTION_} :: _premultiplied expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _premultiplied);

    // param: _destination, type: Buffer
    if (!buffer_exists(_destination)) show_error($"{_GMFUNCTION_} :: _destination expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    __GMVector_queue_buffer(buffer_get_address(_destination), buffer_get_size(_destination));
    var __return_value__ = ____vectorart_render(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _art
 * @param {Real} _element
 * @param {Array[Real]} _values
 * @returns {Real}
 */
function __vectorart_element_set(_art, _element, _values)
{
    var __available__ = __GMVector_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _art, type: Float64
    if (!is_numeric(_art)) show_error($"{_GMFUNCTION_} :: _art expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _art);

    // param: _element, type: Float64
    if (!is_numeric(_element)) show_error($"{_GMFUNCTION_} :: _element expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _element);

    // param: _values, type: Float64[]
    if (!is_array(_values)) show_error($"{_GMFUNCTION_} :: _values expected array", true);
    var __length__ = array_length(_values);
    buffer_write(__args_buffer__, buffer_u32, __length__);
    for (var _i = 0; _i < __length__; ++_i)
    {
        if (!is_numeric(_values[_i])) show_error($"{_GMFUNCTION_} :: _values[_i] expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _values[_i]);
    }

    var __return_value__ = ____vectorart_element_set(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function __vectorart_element_hit (no wrapper is required)


/**
 * @param {Real} _art
 * @param {Real} _element
 * @returns {Array[Real]}
 */
function __vectorart_element_bounds(_art, _element)
{
    var __available__ = __GMVector_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = ____vectorart_element_bounds(_art, _element, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    var __length__ = buffer_read(__ret_buffer__, buffer_u32);
    __result__ = array_create(__length__);
    for (var _i = 0; _i < __length__; ++_i)
    {
        __result__[_i] = buffer_read(__ret_buffer__, buffer_f64);
    }
    return __result__;
}

/**
 * @param {Real} _art
 * @param {Array[Real]} _colours
 * @returns {Real}
 */
function __vectorart_recolour(_art, _colours)
{
    var __available__ = __GMVector_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _art, type: Float64
    if (!is_numeric(_art)) show_error($"{_GMFUNCTION_} :: _art expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _art);

    // param: _colours, type: Float64[]
    if (!is_array(_colours)) show_error($"{_GMFUNCTION_} :: _colours expected array", true);
    var __length__ = array_length(_colours);
    buffer_write(__args_buffer__, buffer_u32, __length__);
    for (var _i = 0; _i < __length__; ++_i)
    {
        if (!is_numeric(_colours[_i])) show_error($"{_GMFUNCTION_} :: _colours[_i] expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _colours[_i]);
    }

    var __return_value__ = ____vectorart_recolour(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _art
 * @param {String} _name
 * @param {Real} _kind
 * @param {Array[Real]} _values
 * @param {String} _text
 * @returns {Real}
 */
function __vectorart_slot_set(_art, _name, _kind, _values, _text)
{
    var __available__ = __GMVector_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _art, type: Float64
    if (!is_numeric(_art)) show_error($"{_GMFUNCTION_} :: _art expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _art);

    // param: _name, type: String
    if (!is_string(_name)) show_error($"{_GMFUNCTION_} :: _name expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_name));
    buffer_write(__args_buffer__, buffer_string, _name);

    // param: _kind, type: Float64
    if (!is_numeric(_kind)) show_error($"{_GMFUNCTION_} :: _kind expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _kind);

    // param: _values, type: Float64[]
    if (!is_array(_values)) show_error($"{_GMFUNCTION_} :: _values expected array", true);
    var __length__ = array_length(_values);
    buffer_write(__args_buffer__, buffer_u32, __length__);
    for (var _i = 0; _i < __length__; ++_i)
    {
        if (!is_numeric(_values[_i])) show_error($"{_GMFUNCTION_} :: _values[_i] expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _values[_i]);
    }

    // param: _text, type: String
    if (!is_string(_text)) show_error($"{_GMFUNCTION_} :: _text expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_text));
    buffer_write(__args_buffer__, buffer_string, _text);

    var __return_value__ = ____vectorart_slot_set(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function __vectorart_slots (no wrapper is required)


/**
 * @param {Real} _art
 * @param {Real} _parent
 * @param {Array[Real]} _path
 * @param {String} _svg_path
 * @param {Array[Real]} _style
 * @returns {Real}
 */
function __vectorart_add_shape(_art, _parent, _path, _svg_path, _style)
{
    var __available__ = __GMVector_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _art, type: Float64
    if (!is_numeric(_art)) show_error($"{_GMFUNCTION_} :: _art expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _art);

    // param: _parent, type: Float64
    if (!is_numeric(_parent)) show_error($"{_GMFUNCTION_} :: _parent expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _parent);

    // param: _path, type: Float64[]
    if (!is_array(_path)) show_error($"{_GMFUNCTION_} :: _path expected array", true);
    var __length__ = array_length(_path);
    buffer_write(__args_buffer__, buffer_u32, __length__);
    for (var _i = 0; _i < __length__; ++_i)
    {
        if (!is_numeric(_path[_i])) show_error($"{_GMFUNCTION_} :: _path[_i] expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _path[_i]);
    }

    // param: _svg_path, type: String
    if (!is_string(_svg_path)) show_error($"{_GMFUNCTION_} :: _svg_path expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_svg_path));
    buffer_write(__args_buffer__, buffer_string, _svg_path);

    // param: _style, type: Float64[]
    if (!is_array(_style)) show_error($"{_GMFUNCTION_} :: _style expected array", true);
    var __length__ = array_length(_style);
    buffer_write(__args_buffer__, buffer_u32, __length__);
    for (var _i = 0; _i < __length__; ++_i)
    {
        if (!is_numeric(_style[_i])) show_error($"{_GMFUNCTION_} :: _style[_i] expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _style[_i]);
    }

    var __return_value__ = ____vectorart_add_shape(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _art
 * @param {Real} _element
 * @param {Real} _what
 * @param {Array[Real]} _path
 * @param {String} _svg_path
 * @param {Array[Real]} _style
 * @returns {Real}
 */
function __vectorart_change_shape(_art, _element, _what, _path, _svg_path, _style)
{
    var __available__ = __GMVector_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _art, type: Float64
    if (!is_numeric(_art)) show_error($"{_GMFUNCTION_} :: _art expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _art);

    // param: _element, type: Float64
    if (!is_numeric(_element)) show_error($"{_GMFUNCTION_} :: _element expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _element);

    // param: _what, type: Float64
    if (!is_numeric(_what)) show_error($"{_GMFUNCTION_} :: _what expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _what);

    // param: _path, type: Float64[]
    if (!is_array(_path)) show_error($"{_GMFUNCTION_} :: _path expected array", true);
    var __length__ = array_length(_path);
    buffer_write(__args_buffer__, buffer_u32, __length__);
    for (var _i = 0; _i < __length__; ++_i)
    {
        if (!is_numeric(_path[_i])) show_error($"{_GMFUNCTION_} :: _path[_i] expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _path[_i]);
    }

    // param: _svg_path, type: String
    if (!is_string(_svg_path)) show_error($"{_GMFUNCTION_} :: _svg_path expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_svg_path));
    buffer_write(__args_buffer__, buffer_string, _svg_path);

    // param: _style, type: Float64[]
    if (!is_array(_style)) show_error($"{_GMFUNCTION_} :: _style expected array", true);
    var __length__ = array_length(_style);
    buffer_write(__args_buffer__, buffer_u32, __length__);
    for (var _i = 0; _i < __length__; ++_i)
    {
        if (!is_numeric(_style[_i])) show_error($"{_GMFUNCTION_} :: _style[_i] expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _style[_i]);
    }

    var __return_value__ = ____vectorart_change_shape(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function __vectorart_add_group (no wrapper is required)


/**
 * @param {Real} _art
 * @param {Real} _parent
 * @param {String} _text
 * @param {String} _font
 * @param {Array[Real]} _look
 * @param {Array[Real]} _style
 * @returns {Real}
 */
function __vectorart_add_text(_art, _parent, _text, _font, _look, _style)
{
    var __available__ = __GMVector_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _art, type: Float64
    if (!is_numeric(_art)) show_error($"{_GMFUNCTION_} :: _art expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _art);

    // param: _parent, type: Float64
    if (!is_numeric(_parent)) show_error($"{_GMFUNCTION_} :: _parent expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _parent);

    // param: _text, type: String
    if (!is_string(_text)) show_error($"{_GMFUNCTION_} :: _text expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_text));
    buffer_write(__args_buffer__, buffer_string, _text);

    // param: _font, type: String
    if (!is_string(_font)) show_error($"{_GMFUNCTION_} :: _font expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_font));
    buffer_write(__args_buffer__, buffer_string, _font);

    // param: _look, type: Float64[]
    if (!is_array(_look)) show_error($"{_GMFUNCTION_} :: _look expected array", true);
    var __length__ = array_length(_look);
    buffer_write(__args_buffer__, buffer_u32, __length__);
    for (var _i = 0; _i < __length__; ++_i)
    {
        if (!is_numeric(_look[_i])) show_error($"{_GMFUNCTION_} :: _look[_i] expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _look[_i]);
    }

    // param: _style, type: Float64[]
    if (!is_array(_style)) show_error($"{_GMFUNCTION_} :: _style expected array", true);
    var __length__ = array_length(_style);
    buffer_write(__args_buffer__, buffer_u32, __length__);
    for (var _i = 0; _i < __length__; ++_i)
    {
        if (!is_numeric(_style[_i])) show_error($"{_GMFUNCTION_} :: _style[_i] expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _style[_i]);
    }

    var __return_value__ = ____vectorart_add_text(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function __vectorart_change_text (no wrapper is required)


/**
 * @param {Real} _art
 * @param {Real} _parent
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _bytes
 * @param {Array[Real]} _box
 * @returns {Real}
 */
function __vectorart_add_picture(_art, _parent, _buffer, _offset, _bytes, _box)
{
    var __available__ = __GMVector_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _art, type: Float64
    if (!is_numeric(_art)) show_error($"{_GMFUNCTION_} :: _art expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _art);

    // param: _parent, type: Float64
    if (!is_numeric(_parent)) show_error($"{_GMFUNCTION_} :: _parent expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _parent);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _bytes, type: Float64
    if (!is_numeric(_bytes)) show_error($"{_GMFUNCTION_} :: _bytes expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _bytes);

    // param: _box, type: Float64[]
    if (!is_array(_box)) show_error($"{_GMFUNCTION_} :: _box expected array", true);
    var __length__ = array_length(_box);
    buffer_write(__args_buffer__, buffer_u32, __length__);
    for (var _i = 0; _i < __length__; ++_i)
    {
        if (!is_numeric(_box[_i])) show_error($"{_GMFUNCTION_} :: _box[_i] expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _box[_i]);
    }

    __GMVector_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    var __return_value__ = ____vectorart_add_picture(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _art
 * @param {Real} _element
 * @param {Real} _what
 * @param {Array[Real]} _path
 * @param {String} _svg_path
 * @param {Bool} _even_odd
 * @returns {Real}
 */
function __vectorart_clip(_art, _element, _what, _path, _svg_path, _even_odd)
{
    var __available__ = __GMVector_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _art, type: Float64
    if (!is_numeric(_art)) show_error($"{_GMFUNCTION_} :: _art expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _art);

    // param: _element, type: Float64
    if (!is_numeric(_element)) show_error($"{_GMFUNCTION_} :: _element expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _element);

    // param: _what, type: Float64
    if (!is_numeric(_what)) show_error($"{_GMFUNCTION_} :: _what expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _what);

    // param: _path, type: Float64[]
    if (!is_array(_path)) show_error($"{_GMFUNCTION_} :: _path expected array", true);
    var __length__ = array_length(_path);
    buffer_write(__args_buffer__, buffer_u32, __length__);
    for (var _i = 0; _i < __length__; ++_i)
    {
        if (!is_numeric(_path[_i])) show_error($"{_GMFUNCTION_} :: _path[_i] expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _path[_i]);
    }

    // param: _svg_path, type: String
    if (!is_string(_svg_path)) show_error($"{_GMFUNCTION_} :: _svg_path expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_svg_path));
    buffer_write(__args_buffer__, buffer_string, _svg_path);

    // param: _even_odd, type: Bool
    if (!is_bool(_even_odd)) show_error($"{_GMFUNCTION_} :: _even_odd expected bool", true);
    buffer_write(__args_buffer__, buffer_bool, _even_odd);

    var __return_value__ = ____vectorart_clip(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function __vectorart_mask (no wrapper is required)


// Skipping function __vectorart_blend (no wrapper is required)


/**
 * @param {Real} _art
 * @param {Real} _element
 * @param {Real} _effect
 * @param {Array[Real]} _values
 * @returns {Real}
 */
function __vectorart_effect(_art, _element, _effect, _values)
{
    var __available__ = __GMVector_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _art, type: Float64
    if (!is_numeric(_art)) show_error($"{_GMFUNCTION_} :: _art expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _art);

    // param: _element, type: Float64
    if (!is_numeric(_element)) show_error($"{_GMFUNCTION_} :: _element expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _element);

    // param: _effect, type: Float64
    if (!is_numeric(_effect)) show_error($"{_GMFUNCTION_} :: _effect expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _effect);

    // param: _values, type: Float64[]
    if (!is_array(_values)) show_error($"{_GMFUNCTION_} :: _values expected array", true);
    var __length__ = array_length(_values);
    buffer_write(__args_buffer__, buffer_u32, __length__);
    for (var _i = 0; _i < __length__; ++_i)
    {
        if (!is_numeric(_values[_i])) show_error($"{_GMFUNCTION_} :: _values[_i] expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _values[_i]);
    }

    var __return_value__ = ____vectorart_effect(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function __vectorart_remove (no wrapper is required)


/**
 * @param {String} _name
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _bytes
 * @returns {Real}
 */
function __vectorart_font_add(_name, _buffer, _offset, _bytes)
{
    var __available__ = __GMVector_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _name, type: String
    if (!is_string(_name)) show_error($"{_GMFUNCTION_} :: _name expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_name));
    buffer_write(__args_buffer__, buffer_string, _name);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _bytes, type: Float64
    if (!is_numeric(_bytes)) show_error($"{_GMFUNCTION_} :: _bytes expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _bytes);

    __GMVector_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));
    var __return_value__ = ____vectorart_font_add(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/// @ignore
function __GMVector_get_decoders()
{
    static __decoders__ = [];
    return __decoders__;
}
/// @ignore
function __GMVector_get_dispatcher()
{
    static __dispatcher__ = new __GMNativeFunctionDispatcher(function(_buffer, _size) {
        // tools/patch_callbacks_web.py
        var _n = __GMVector_invocation_handler(_buffer, _size);
        if (_n > 0 && os_browser != browser_not_a_browser)
        {
            var _b = __ext_core_get_async_buffer(); // writes "undefined" over the first byte
            buffer_set_used_size(_b, _n);
            buffer_poke(_b, 0, buffer_u8, EXT_CORE_GM_TYPE_ARRAY);
        }
        return _n;
    }, __GMVector_get_decoders());
    return __dispatcher__;
}
/// @ignore
function __GMVector_is_available()
{
    static __available__ = extension_exists("GMVector");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export VectorArtError, VectorArtKind, VectorArtCap, VectorArtJoin, VectorArtSpread, VectorArtMask, VectorArtBlend, VectorArtWrap, __vectorart_load, __vectorart_load_async, __vectorart_taken_read, __vectorart_render, __vectorart_element_set, __vectorart_element_bounds, __vectorart_recolour, __vectorart_slot_set, __vectorart_add_shape, __vectorart_change_shape, __vectorart_add_text, __vectorart_add_picture, __vectorart_clip, __vectorart_effect, __vectorart_font_add
