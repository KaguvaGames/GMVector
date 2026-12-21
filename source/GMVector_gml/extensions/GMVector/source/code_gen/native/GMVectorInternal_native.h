// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class VectorArtError : std::int32_t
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
    };

    enum class VectorArtKind : std::int32_t
    {
        Svg = 0,
        Lottie = 1,
        Drawing = 2
    };

    enum class VectorArtCap : std::int32_t
    {
        Butt = 0,
        Round = 1,
        Square = 2
    };

    enum class VectorArtJoin : std::int32_t
    {
        Miter = 0,
        Round = 1,
        Bevel = 2
    };

    enum class VectorArtSpread : std::int32_t
    {
        Pad = 0,
        Reflect = 1,
        Repeat = 2
    };

    enum class VectorArtMask : std::int32_t
    {
        None = 0,
        Alpha = 1,
        InvAlpha = 2,
        Luma = 3,
        InvLuma = 4
    };

    enum class VectorArtBlend : std::int32_t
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
    };

    enum class VectorArtWrap : std::int32_t
    {
        None = 0,
        Character = 1,
        Word = 2,
        Smart = 3,
        Ellipsis = 4
    };

}


namespace gm_structs
{

}

namespace gm::wire::codec
{
}

namespace gm::wire::details
{
}

std::string vectorart_get_version();
std::string vectorart_library_version();
bool vectorart_is_ready();
std::int32_t vectorart_last_error_code();
std::string vectorart_last_error();
std::int32_t vectorart_get_count();
std::int32_t vectorart_font_remove(std::string_view name);
void vectorart_shutdown();
double __vectorart_load(gm::wire::GMBuffer buffer, double offset, double bytes, std::string_view animation, bool expressions);
double __vectorart_load_async(gm::wire::GMBuffer buffer, double offset, double bytes, std::string_view animation, bool expressions, const gm::wire::GMFunction& callback);
double __vectorart_create(double width, double height);
std::int32_t __vectorart_error(double code, std::string_view text);
std::int32_t __vectorart_free(double art);
double __vectorart_info(double art, double what, double index);
std::string __vectorart_name(double art, double what, double index);
std::int32_t __vectorart_find(double art, double what, std::string_view name);
double __vectorart_request(double art, double width, double height, double frame, bool wait);
double __vectorart_done(double art);
double __vectorart_take(double art);
std::int32_t __vectorart_taken_read(double art, gm::wire::GMBuffer destination);
double __vectorart_taken_alpha(double art, double x, double y);
std::int32_t __vectorart_render(double art, double width, double height, double frame, bool premultiplied, gm::wire::GMBuffer destination, double offset);
std::int32_t __vectorart_element_set(double art, double element, const std::vector<double>& values);
std::int32_t __vectorart_element_hit(double art, double element, double x, double y, bool visible_only);
std::vector<double> __vectorart_element_bounds(double art, double element);
std::int32_t __vectorart_recolour(double art, const std::vector<double>& colours);
std::int32_t __vectorart_slot_set(double art, std::string_view name, double kind, const std::vector<double>& values, std::string_view text);
std::int32_t __vectorart_slots(double art, double what, std::string_view text);
double __vectorart_add_shape(double art, double parent, const std::vector<double>& path, std::string_view svg_path, const std::vector<double>& style);
std::int32_t __vectorart_change_shape(double art, double element, double what, const std::vector<double>& path, std::string_view svg_path, const std::vector<double>& style);
double __vectorart_add_group(double art, double parent);
double __vectorart_add_text(double art, double parent, std::string_view text, std::string_view font, const std::vector<double>& look, const std::vector<double>& style);
std::int32_t __vectorart_change_text(double art, double element, std::string_view text);
double __vectorart_add_picture(double art, double parent, gm::wire::GMBuffer buffer, double offset, double bytes, const std::vector<double>& box);
std::int32_t __vectorart_clip(double art, double element, double what, const std::vector<double>& path, std::string_view svg_path, bool even_odd);
std::int32_t __vectorart_mask(double art, double element, double by, double method);
std::int32_t __vectorart_blend(double art, double element, double mode);
std::int32_t __vectorart_effect(double art, double element, double effect, const std::vector<double>& values);
std::int32_t __vectorart_remove(double art, double element);
std::int32_t __vectorart_font_add(std::string_view name, gm::wire::GMBuffer buffer, double offset, double bytes);
