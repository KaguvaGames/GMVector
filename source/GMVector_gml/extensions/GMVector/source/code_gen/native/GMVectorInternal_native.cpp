// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMVectorInternal_native.h"
#include "GMVectorInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

static gm::runtime::DispatchQueue __dispatch_queue;

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMVector_invocation_handler(char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferWriter __bw{ __ret_buffer, static_cast<size_t>(__ret_buffer_length) };
    return __dispatch_queue.fetch(__bw);
}

static std::queue<gm::wire::GMBuffer> __buffer_queue;

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMVector_queue_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::wire::GMBuffer __buff{__arg_buffer, static_cast<uint64_t>(__arg_buffer_length)};
    __buffer_queue.push(__buff);

    return 1.0;
}

GMEXPORT char* __EXT_NATIVE__vectorart_get_version()
{
    static std::string __result;
    __result = vectorart_get_version();
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__vectorart_library_version()
{
    static std::string __result;
    __result = vectorart_library_version();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__vectorart_is_ready()
{
    auto&& __result = vectorart_is_ready();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__vectorart_last_error_code()
{
    auto&& __result = vectorart_last_error_code();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__vectorart_last_error()
{
    static std::string __result;
    __result = vectorart_last_error();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__vectorart_get_count()
{
    auto&& __result = vectorart_get_count();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__vectorart_font_remove(char* name)
{
    auto&& __result = vectorart_font_remove(name);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__vectorart_shutdown()
{
    vectorart_shutdown();
    return 0;
}

GMEXPORT double __EXT_NATIVE____vectorart_load(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: bytes, type: Float64
    double bytes = gm::wire::codec::readValue<double>(__br);

    // field: animation, type: String
    std::string_view animation = gm::wire::codec::readValue<std::string_view>(__br);

    // field: expressions, type: Bool
    bool expressions = gm::wire::codec::readValue<bool>(__br);

    auto&& __result = __vectorart_load(buffer, offset, bytes, animation, expressions);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____vectorart_load_async(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: bytes, type: Float64
    double bytes = gm::wire::codec::readValue<double>(__br);

    // field: animation, type: String
    std::string_view animation = gm::wire::codec::readValue<std::string_view>(__br);

    // field: expressions, type: Bool
    bool expressions = gm::wire::codec::readValue<bool>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = __vectorart_load_async(buffer, offset, bytes, animation, expressions, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____vectorart_create(double width, double height)
{
    auto&& __result = __vectorart_create(static_cast<double>(width), static_cast<double>(height));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____vectorart_error(double code, char* text)
{
    auto&& __result = __vectorart_error(static_cast<double>(code), text);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____vectorart_free(double art)
{
    auto&& __result = __vectorart_free(static_cast<double>(art));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____vectorart_info(double art, double what, double index)
{
    auto&& __result = __vectorart_info(static_cast<double>(art), static_cast<double>(what), static_cast<double>(index));
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE____vectorart_name(double art, double what, double index)
{
    static std::string __result;
    __result = __vectorart_name(static_cast<double>(art), static_cast<double>(what), static_cast<double>(index));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE____vectorart_find(double art, double what, char* name)
{
    auto&& __result = __vectorart_find(static_cast<double>(art), static_cast<double>(what), name);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____vectorart_request(double art, double width, double height, double frame, double wait)
{
    auto&& __result = __vectorart_request(static_cast<double>(art), static_cast<double>(width), static_cast<double>(height), static_cast<double>(frame), static_cast<bool>(wait));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____vectorart_done(double art)
{
    auto&& __result = __vectorart_done(static_cast<double>(art));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____vectorart_take(double art)
{
    auto&& __result = __vectorart_take(static_cast<double>(art));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____vectorart_taken_read(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: art, type: Float64
    double art = gm::wire::codec::readValue<double>(__br);

    // field: destination, type: Buffer
    gm::wire::GMBuffer destination = __buffer_queue.front();
    __buffer_queue.pop();

    auto&& __result = __vectorart_taken_read(art, destination);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____vectorart_taken_alpha(double art, double x, double y)
{
    auto&& __result = __vectorart_taken_alpha(static_cast<double>(art), static_cast<double>(x), static_cast<double>(y));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____vectorart_render(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: art, type: Float64
    double art = gm::wire::codec::readValue<double>(__br);

    // field: width, type: Float64
    double width = gm::wire::codec::readValue<double>(__br);

    // field: height, type: Float64
    double height = gm::wire::codec::readValue<double>(__br);

    // field: frame, type: Float64
    double frame = gm::wire::codec::readValue<double>(__br);

    // field: premultiplied, type: Bool
    bool premultiplied = gm::wire::codec::readValue<bool>(__br);

    // field: destination, type: Buffer
    gm::wire::GMBuffer destination = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    auto&& __result = __vectorart_render(art, width, height, frame, premultiplied, destination, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____vectorart_element_set(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: art, type: Float64
    double art = gm::wire::codec::readValue<double>(__br);

    // field: element, type: Float64
    double element = gm::wire::codec::readValue<double>(__br);

    // field: values, type: Float64[]
    std::vector<double> values = gm::wire::codec::readVector<double>(__br);

    auto&& __result = __vectorart_element_set(art, element, values);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____vectorart_element_hit(double art, double element, double x, double y, double visible_only)
{
    auto&& __result = __vectorart_element_hit(static_cast<double>(art), static_cast<double>(element), static_cast<double>(x), static_cast<double>(y), static_cast<bool>(visible_only));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____vectorart_element_bounds(double art, double element, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = __vectorart_element_bounds(static_cast<double>(art), static_cast<double>(element));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: Float64[]
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE____vectorart_recolour(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: art, type: Float64
    double art = gm::wire::codec::readValue<double>(__br);

    // field: colours, type: Float64[]
    std::vector<double> colours = gm::wire::codec::readVector<double>(__br);

    auto&& __result = __vectorart_recolour(art, colours);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____vectorart_slot_set(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: art, type: Float64
    double art = gm::wire::codec::readValue<double>(__br);

    // field: name, type: String
    std::string_view name = gm::wire::codec::readValue<std::string_view>(__br);

    // field: kind, type: Float64
    double kind = gm::wire::codec::readValue<double>(__br);

    // field: values, type: Float64[]
    std::vector<double> values = gm::wire::codec::readVector<double>(__br);

    // field: text, type: String
    std::string_view text = gm::wire::codec::readValue<std::string_view>(__br);

    auto&& __result = __vectorart_slot_set(art, name, kind, values, text);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____vectorart_slots(double art, double what, char* text)
{
    auto&& __result = __vectorart_slots(static_cast<double>(art), static_cast<double>(what), text);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____vectorart_add_shape(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: art, type: Float64
    double art = gm::wire::codec::readValue<double>(__br);

    // field: parent, type: Float64
    double parent = gm::wire::codec::readValue<double>(__br);

    // field: path, type: Float64[]
    std::vector<double> path = gm::wire::codec::readVector<double>(__br);

    // field: svg_path, type: String
    std::string_view svg_path = gm::wire::codec::readValue<std::string_view>(__br);

    // field: style, type: Float64[]
    std::vector<double> style = gm::wire::codec::readVector<double>(__br);

    auto&& __result = __vectorart_add_shape(art, parent, path, svg_path, style);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____vectorart_change_shape(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: art, type: Float64
    double art = gm::wire::codec::readValue<double>(__br);

    // field: element, type: Float64
    double element = gm::wire::codec::readValue<double>(__br);

    // field: what, type: Float64
    double what = gm::wire::codec::readValue<double>(__br);

    // field: path, type: Float64[]
    std::vector<double> path = gm::wire::codec::readVector<double>(__br);

    // field: svg_path, type: String
    std::string_view svg_path = gm::wire::codec::readValue<std::string_view>(__br);

    // field: style, type: Float64[]
    std::vector<double> style = gm::wire::codec::readVector<double>(__br);

    auto&& __result = __vectorart_change_shape(art, element, what, path, svg_path, style);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____vectorart_add_group(double art, double parent)
{
    auto&& __result = __vectorart_add_group(static_cast<double>(art), static_cast<double>(parent));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____vectorart_add_text(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: art, type: Float64
    double art = gm::wire::codec::readValue<double>(__br);

    // field: parent, type: Float64
    double parent = gm::wire::codec::readValue<double>(__br);

    // field: text, type: String
    std::string_view text = gm::wire::codec::readValue<std::string_view>(__br);

    // field: font, type: String
    std::string_view font = gm::wire::codec::readValue<std::string_view>(__br);

    // field: look, type: Float64[]
    std::vector<double> look = gm::wire::codec::readVector<double>(__br);

    // field: style, type: Float64[]
    std::vector<double> style = gm::wire::codec::readVector<double>(__br);

    auto&& __result = __vectorart_add_text(art, parent, text, font, look, style);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____vectorart_change_text(double art, double element, char* text)
{
    auto&& __result = __vectorart_change_text(static_cast<double>(art), static_cast<double>(element), text);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____vectorart_add_picture(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: art, type: Float64
    double art = gm::wire::codec::readValue<double>(__br);

    // field: parent, type: Float64
    double parent = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: bytes, type: Float64
    double bytes = gm::wire::codec::readValue<double>(__br);

    // field: box, type: Float64[]
    std::vector<double> box = gm::wire::codec::readVector<double>(__br);

    auto&& __result = __vectorart_add_picture(art, parent, buffer, offset, bytes, box);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____vectorart_clip(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: art, type: Float64
    double art = gm::wire::codec::readValue<double>(__br);

    // field: element, type: Float64
    double element = gm::wire::codec::readValue<double>(__br);

    // field: what, type: Float64
    double what = gm::wire::codec::readValue<double>(__br);

    // field: path, type: Float64[]
    std::vector<double> path = gm::wire::codec::readVector<double>(__br);

    // field: svg_path, type: String
    std::string_view svg_path = gm::wire::codec::readValue<std::string_view>(__br);

    // field: even_odd, type: Bool
    bool even_odd = gm::wire::codec::readValue<bool>(__br);

    auto&& __result = __vectorart_clip(art, element, what, path, svg_path, even_odd);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____vectorart_mask(double art, double element, double by, double method)
{
    auto&& __result = __vectorart_mask(static_cast<double>(art), static_cast<double>(element), static_cast<double>(by), static_cast<double>(method));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____vectorart_blend(double art, double element, double mode)
{
    auto&& __result = __vectorart_blend(static_cast<double>(art), static_cast<double>(element), static_cast<double>(mode));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____vectorart_effect(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: art, type: Float64
    double art = gm::wire::codec::readValue<double>(__br);

    // field: element, type: Float64
    double element = gm::wire::codec::readValue<double>(__br);

    // field: effect, type: Float64
    double effect = gm::wire::codec::readValue<double>(__br);

    // field: values, type: Float64[]
    std::vector<double> values = gm::wire::codec::readVector<double>(__br);

    auto&& __result = __vectorart_effect(art, element, effect, values);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____vectorart_remove(double art, double element)
{
    auto&& __result = __vectorart_remove(static_cast<double>(art), static_cast<double>(element));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____vectorart_font_add(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: name, type: String
    std::string_view name = gm::wire::codec::readValue<std::string_view>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: bytes, type: Float64
    double bytes = gm::wire::codec::readValue<double>(__br);

    auto&& __result = __vectorart_font_add(name, buffer, offset, bytes);
    return static_cast<double>(__result);
}

