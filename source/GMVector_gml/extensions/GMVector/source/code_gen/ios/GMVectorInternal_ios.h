// ##### extgen :: Auto-generated file do not edit!! #####

#import <Foundation/Foundation.h>

@interface GMVectorInternal : NSObject
- (char*)__EXT_NATIVE__vectorart_get_version;
- (char*)__EXT_NATIVE__vectorart_library_version;
- (double)__EXT_NATIVE__vectorart_is_ready;
- (double)__EXT_NATIVE__vectorart_last_error_code;
- (char*)__EXT_NATIVE__vectorart_last_error;
- (double)__EXT_NATIVE__vectorart_get_count;
- (double)__EXT_NATIVE__vectorart_font_remove:(char*)name;
- (double)__EXT_NATIVE__vectorart_shutdown;
- (double)__EXT_NATIVE____vectorart_load:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____vectorart_load_async:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____vectorart_create:(double)width arg1:(double)height;
- (double)__EXT_NATIVE____vectorart_error:(double)code arg1:(char*)text;
- (double)__EXT_NATIVE____vectorart_free:(double)art;
- (double)__EXT_NATIVE____vectorart_info:(double)art arg1:(double)what arg2:(double)index;
- (char*)__EXT_NATIVE____vectorart_name:(double)art arg1:(double)what arg2:(double)index;
- (double)__EXT_NATIVE____vectorart_find:(double)art arg1:(double)what arg2:(char*)name;
- (double)__EXT_NATIVE____vectorart_request:(double)art arg1:(double)width arg2:(double)height arg3:(double)frame arg4:(double)wait;
- (double)__EXT_NATIVE____vectorart_done:(double)art;
- (double)__EXT_NATIVE____vectorart_take:(double)art;
- (double)__EXT_NATIVE____vectorart_taken_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____vectorart_taken_alpha:(double)art arg1:(double)x arg2:(double)y;
- (double)__EXT_NATIVE____vectorart_render:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____vectorart_element_set:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____vectorart_element_hit:(double)art arg1:(double)element arg2:(double)x arg3:(double)y arg4:(double)visible_only;
- (double)__EXT_NATIVE____vectorart_element_bounds:(double)art arg1:(double)element arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE____vectorart_recolour:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____vectorart_slot_set:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____vectorart_slots:(double)art arg1:(double)what arg2:(char*)text;
- (double)__EXT_NATIVE____vectorart_add_shape:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____vectorart_change_shape:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____vectorart_add_group:(double)art arg1:(double)parent;
- (double)__EXT_NATIVE____vectorart_add_text:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____vectorart_change_text:(double)art arg1:(double)element arg2:(char*)text;
- (double)__EXT_NATIVE____vectorart_add_picture:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____vectorart_clip:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____vectorart_mask:(double)art arg1:(double)element arg2:(double)by arg3:(double)method;
- (double)__EXT_NATIVE____vectorart_blend:(double)art arg1:(double)element arg2:(double)mode;
- (double)__EXT_NATIVE____vectorart_effect:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE____vectorart_remove:(double)art arg1:(double)element;
- (double)__EXT_NATIVE____vectorart_font_add:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__GMVector_invocation_handler:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__GMVector_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
@end

