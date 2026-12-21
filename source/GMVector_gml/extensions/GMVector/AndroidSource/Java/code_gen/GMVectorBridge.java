package com.gamemaker.ExtensionCore.ExtBridge;
import java.lang.String;
import java.nio.ByteBuffer;
import ${YYAndroidPackageName}.GMExtUtils;

public final class GMVectorBridge {
    static {
        // this is the extension lib name
        System.loadLibrary("GMVector");
        nativeRegister();
    }
    // this registers the native functions on the C++ layer
    private static native void nativeRegister();

    public static String __EXT_JAVA__GetExtensionOption(String extName, String optName)
    {
        return GMExtUtils.GetExtensionOption(extName, optName);
    }

    public static native double __EXT_JNI__GMVector_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__GMVector_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native String __EXT_JNI__vectorart_get_version();
    public static native String __EXT_JNI__vectorart_library_version();
    public static native double __EXT_JNI__vectorart_is_ready();
    public static native double __EXT_JNI__vectorart_last_error_code();
    public static native String __EXT_JNI__vectorart_last_error();
    public static native double __EXT_JNI__vectorart_get_count();
    public static native double __EXT_JNI__vectorart_font_remove(String name);
    public static native double __EXT_JNI__vectorart_shutdown();
    public static native double __EXT_JNI____vectorart_load(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____vectorart_load_async(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____vectorart_create(double width, double height);
    public static native double __EXT_JNI____vectorart_error(double code, String text);
    public static native double __EXT_JNI____vectorart_free(double art);
    public static native double __EXT_JNI____vectorart_info(double art, double what, double index);
    public static native String __EXT_JNI____vectorart_name(double art, double what, double index);
    public static native double __EXT_JNI____vectorart_find(double art, double what, String name);
    public static native double __EXT_JNI____vectorart_request(double art, double width, double height, double frame, double wait);
    public static native double __EXT_JNI____vectorart_done(double art);
    public static native double __EXT_JNI____vectorart_take(double art);
    public static native double __EXT_JNI____vectorart_taken_read(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____vectorart_taken_alpha(double art, double x, double y);
    public static native double __EXT_JNI____vectorart_render(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____vectorart_element_set(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____vectorart_element_hit(double art, double element, double x, double y, double visible_only);
    public static native double __EXT_JNI____vectorart_element_bounds(double art, double element, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI____vectorart_recolour(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____vectorart_slot_set(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____vectorart_slots(double art, double what, String text);
    public static native double __EXT_JNI____vectorart_add_shape(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____vectorart_change_shape(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____vectorart_add_group(double art, double parent);
    public static native double __EXT_JNI____vectorart_add_text(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____vectorart_change_text(double art, double element, String text);
    public static native double __EXT_JNI____vectorart_add_picture(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____vectorart_clip(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____vectorart_mask(double art, double element, double by, double method);
    public static native double __EXT_JNI____vectorart_blend(double art, double element, double mode);
    public static native double __EXT_JNI____vectorart_effect(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI____vectorart_remove(double art, double element);
    public static native double __EXT_JNI____vectorart_font_add(ByteBuffer __arg_buffer, double __arg_buffer_length);
}