package ${YYAndroidPackageName};
import static com.gamemaker.ExtensionCore.ExtBridge.GMVectorBridge.*;
import java.lang.String;
import java.nio.ByteBuffer;

public class GMVectorInternal extends RunnerSocial {
    public double __EXT_NATIVE__GMVector_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__GMVector_invocation_handler(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__GMVector_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__GMVector_queue_buffer(__arg_buffer, __arg_buffer_length);
    }
    public String __EXT_NATIVE__vectorart_get_version()
    {
        return __EXT_JNI__vectorart_get_version();
    }
    public String __EXT_NATIVE__vectorart_library_version()
    {
        return __EXT_JNI__vectorart_library_version();
    }
    public double __EXT_NATIVE__vectorart_is_ready()
    {
        return __EXT_JNI__vectorart_is_ready();
    }
    public double __EXT_NATIVE__vectorart_last_error_code()
    {
        return __EXT_JNI__vectorart_last_error_code();
    }
    public String __EXT_NATIVE__vectorart_last_error()
    {
        return __EXT_JNI__vectorart_last_error();
    }
    public double __EXT_NATIVE__vectorart_get_count()
    {
        return __EXT_JNI__vectorart_get_count();
    }
    public double __EXT_NATIVE__vectorart_font_remove(String name)
    {
        return __EXT_JNI__vectorart_font_remove(name);
    }
    public double __EXT_NATIVE__vectorart_shutdown()
    {
        return __EXT_JNI__vectorart_shutdown();
    }
    public double __EXT_NATIVE____vectorart_load(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____vectorart_load(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____vectorart_load_async(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____vectorart_load_async(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____vectorart_create(double width, double height)
    {
        return __EXT_JNI____vectorart_create(width, height);
    }
    public double __EXT_NATIVE____vectorart_error(double code, String text)
    {
        return __EXT_JNI____vectorart_error(code, text);
    }
    public double __EXT_NATIVE____vectorart_free(double art)
    {
        return __EXT_JNI____vectorart_free(art);
    }
    public double __EXT_NATIVE____vectorart_info(double art, double what, double index)
    {
        return __EXT_JNI____vectorart_info(art, what, index);
    }
    public String __EXT_NATIVE____vectorart_name(double art, double what, double index)
    {
        return __EXT_JNI____vectorart_name(art, what, index);
    }
    public double __EXT_NATIVE____vectorart_find(double art, double what, String name)
    {
        return __EXT_JNI____vectorart_find(art, what, name);
    }
    public double __EXT_NATIVE____vectorart_request(double art, double width, double height, double frame, double wait)
    {
        return __EXT_JNI____vectorart_request(art, width, height, frame, wait);
    }
    public double __EXT_NATIVE____vectorart_done(double art)
    {
        return __EXT_JNI____vectorart_done(art);
    }
    public double __EXT_NATIVE____vectorart_take(double art)
    {
        return __EXT_JNI____vectorart_take(art);
    }
    public double __EXT_NATIVE____vectorart_taken_read(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____vectorart_taken_read(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____vectorart_taken_alpha(double art, double x, double y)
    {
        return __EXT_JNI____vectorart_taken_alpha(art, x, y);
    }
    public double __EXT_NATIVE____vectorart_render(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____vectorart_render(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____vectorart_element_set(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____vectorart_element_set(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____vectorart_element_hit(double art, double element, double x, double y, double visible_only)
    {
        return __EXT_JNI____vectorart_element_hit(art, element, x, y, visible_only);
    }
    public double __EXT_NATIVE____vectorart_element_bounds(double art, double element, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI____vectorart_element_bounds(art, element, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE____vectorart_recolour(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____vectorart_recolour(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____vectorart_slot_set(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____vectorart_slot_set(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____vectorart_slots(double art, double what, String text)
    {
        return __EXT_JNI____vectorart_slots(art, what, text);
    }
    public double __EXT_NATIVE____vectorart_add_shape(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____vectorart_add_shape(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____vectorart_change_shape(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____vectorart_change_shape(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____vectorart_add_group(double art, double parent)
    {
        return __EXT_JNI____vectorart_add_group(art, parent);
    }
    public double __EXT_NATIVE____vectorart_add_text(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____vectorart_add_text(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____vectorart_change_text(double art, double element, String text)
    {
        return __EXT_JNI____vectorart_change_text(art, element, text);
    }
    public double __EXT_NATIVE____vectorart_add_picture(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____vectorart_add_picture(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____vectorart_clip(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____vectorart_clip(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____vectorart_mask(double art, double element, double by, double method)
    {
        return __EXT_JNI____vectorart_mask(art, element, by, method);
    }
    public double __EXT_NATIVE____vectorart_blend(double art, double element, double mode)
    {
        return __EXT_JNI____vectorart_blend(art, element, mode);
    }
    public double __EXT_NATIVE____vectorart_effect(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____vectorart_effect(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE____vectorart_remove(double art, double element)
    {
        return __EXT_JNI____vectorart_remove(art, element);
    }
    public double __EXT_NATIVE____vectorart_font_add(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI____vectorart_font_add(__arg_buffer, __arg_buffer_length);
    }
}