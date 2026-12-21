// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include "core/GMExtUtils.h"

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMVector_invocation_handler(char* __ret_buffer, double __ret_buffer_length);

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMVector_queue_buffer(char* __arg_buffer, double __arg_buffer_length);

GMEXPORT char* __EXT_NATIVE__vectorart_get_version();
GMEXPORT char* __EXT_NATIVE__vectorart_library_version();
GMEXPORT double __EXT_NATIVE__vectorart_is_ready();
GMEXPORT double __EXT_NATIVE__vectorart_last_error_code();
GMEXPORT char* __EXT_NATIVE__vectorart_last_error();
GMEXPORT double __EXT_NATIVE__vectorart_get_count();
GMEXPORT double __EXT_NATIVE__vectorart_font_remove(char* name);
GMEXPORT double __EXT_NATIVE__vectorart_shutdown();
GMEXPORT double __EXT_NATIVE____vectorart_load(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____vectorart_load_async(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____vectorart_create(double width, double height);
GMEXPORT double __EXT_NATIVE____vectorart_error(double code, char* text);
GMEXPORT double __EXT_NATIVE____vectorart_free(double art);
GMEXPORT double __EXT_NATIVE____vectorart_info(double art, double what, double index);
GMEXPORT char* __EXT_NATIVE____vectorart_name(double art, double what, double index);
GMEXPORT double __EXT_NATIVE____vectorart_find(double art, double what, char* name);
GMEXPORT double __EXT_NATIVE____vectorart_request(double art, double width, double height, double frame, double wait);
GMEXPORT double __EXT_NATIVE____vectorart_done(double art);
GMEXPORT double __EXT_NATIVE____vectorart_take(double art);
GMEXPORT double __EXT_NATIVE____vectorart_taken_read(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____vectorart_taken_alpha(double art, double x, double y);
GMEXPORT double __EXT_NATIVE____vectorart_render(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____vectorart_element_set(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____vectorart_element_hit(double art, double element, double x, double y, double visible_only);
GMEXPORT double __EXT_NATIVE____vectorart_element_bounds(double art, double element, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE____vectorart_recolour(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____vectorart_slot_set(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____vectorart_slots(double art, double what, char* text);
GMEXPORT double __EXT_NATIVE____vectorart_add_shape(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____vectorart_change_shape(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____vectorart_add_group(double art, double parent);
GMEXPORT double __EXT_NATIVE____vectorart_add_text(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____vectorart_change_text(double art, double element, char* text);
GMEXPORT double __EXT_NATIVE____vectorart_add_picture(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____vectorart_clip(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____vectorart_mask(double art, double element, double by, double method);
GMEXPORT double __EXT_NATIVE____vectorart_blend(double art, double element, double mode);
GMEXPORT double __EXT_NATIVE____vectorart_effect(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____vectorart_remove(double art, double element);
GMEXPORT double __EXT_NATIVE____vectorart_font_add(char* __arg_buffer, double __arg_buffer_length);

