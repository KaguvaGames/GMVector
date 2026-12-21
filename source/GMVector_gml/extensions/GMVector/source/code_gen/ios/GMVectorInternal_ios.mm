// ##### extgen :: Auto-generated file do not edit!! #####

#import "GMVectorInternal_ios.h"
#import "native/GMVectorInternal_exports.h"
#import <objc/runtime.h>


extern "C" const char* extOptGetString(char* _ext, char* _opt);

// Adapter: matches const signature expected by the C++ API
static const char* ExtOptGetString(const char* ext, const char* opt)
{
    return extOptGetString(const_cast<char*>(ext), const_cast<char*>(opt));
}

static BOOL GMIsSubclassOf(Class cls, Class base)
{
    for (Class c = cls; c != Nil; c = class_getSuperclass(c)) {
        if (c == base) return YES;
    }
    return NO;
}

static void GMInjectSelectorsIntoSubclass(Class subclass, Class base)
{
    // Build set of methods already defined on subclass
    unsigned subCount = 0;
    Method *subList = class_copyMethodList(subclass, &subCount);

    CFMutableSetRef owned = CFSetCreateMutable(kCFAllocatorDefault, 0, NULL);
    for (unsigned i = 0; i < subCount; ++i) {
        CFSetAddValue(owned, method_getName(subList[i]));
    }

    // Walk base class methods
    unsigned baseCount = 0;
    Method *baseList = class_copyMethodList(base, &baseCount);

    for (unsigned i = 0; i < baseCount; ++i) {
        SEL sel = method_getName(baseList[i]);
        const char *name = sel_getName(sel);

        // Only inject extension selectors (methods prefixed with __EXT_NATIVE__)
        if (!name || strncmp(name, "__EXT_NATIVE__", 13) != 0) continue;

        // Add only if subclass doesn't already have it
        if (!CFSetContainsValue(owned, sel)) {
            IMP imp = method_getImplementation(baseList[i]);
            const char *types = method_getTypeEncoding(baseList[i]);
            if (class_addMethod(subclass, sel, imp, types)) {
                CFSetAddValue(owned, sel);
            }
        }
    }

    if (subList) free(subList);
    if (baseList) free(baseList);
    if (owned) CFRelease(owned);
}

@implementation GMVectorInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMVectorInternal class];

    for (int i = 0; i < num; ++i) {
        Class cls = classes[i];
        if (cls == base) continue;

        // We only care about direct or indirect subclasses
        if (GMIsSubclassOf(cls, base)) {
            GMInjectSelectorsIntoSubclass(cls, base);
        }
    }

    free(classes);

    gm::details::GMRTRunnerInterface ri{};
    ri.ExtOptGetString = &ExtOptGetString;
    GMExtensionInitialise(&ri, sizeof(ri));
}

- (char*)__EXT_NATIVE__vectorart_get_version
{
    return __EXT_NATIVE__vectorart_get_version();
}
- (char*)__EXT_NATIVE__vectorart_library_version
{
    return __EXT_NATIVE__vectorart_library_version();
}
- (double)__EXT_NATIVE__vectorart_is_ready
{
    return __EXT_NATIVE__vectorart_is_ready();
}
- (double)__EXT_NATIVE__vectorart_last_error_code
{
    return __EXT_NATIVE__vectorart_last_error_code();
}
- (char*)__EXT_NATIVE__vectorart_last_error
{
    return __EXT_NATIVE__vectorart_last_error();
}
- (double)__EXT_NATIVE__vectorart_get_count
{
    return __EXT_NATIVE__vectorart_get_count();
}
- (double)__EXT_NATIVE__vectorart_font_remove:(char*)name
{
    return __EXT_NATIVE__vectorart_font_remove(name);
}
- (double)__EXT_NATIVE__vectorart_shutdown
{
    return __EXT_NATIVE__vectorart_shutdown();
}
- (double)__EXT_NATIVE____vectorart_load:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____vectorart_load(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____vectorart_load_async:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____vectorart_load_async(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____vectorart_create:(double)width arg1:(double)height
{
    return __EXT_NATIVE____vectorart_create(width, height);
}
- (double)__EXT_NATIVE____vectorart_error:(double)code arg1:(char*)text
{
    return __EXT_NATIVE____vectorart_error(code, text);
}
- (double)__EXT_NATIVE____vectorart_free:(double)art
{
    return __EXT_NATIVE____vectorart_free(art);
}
- (double)__EXT_NATIVE____vectorart_info:(double)art arg1:(double)what arg2:(double)index
{
    return __EXT_NATIVE____vectorart_info(art, what, index);
}
- (char*)__EXT_NATIVE____vectorart_name:(double)art arg1:(double)what arg2:(double)index
{
    return __EXT_NATIVE____vectorart_name(art, what, index);
}
- (double)__EXT_NATIVE____vectorart_find:(double)art arg1:(double)what arg2:(char*)name
{
    return __EXT_NATIVE____vectorart_find(art, what, name);
}
- (double)__EXT_NATIVE____vectorart_request:(double)art arg1:(double)width arg2:(double)height arg3:(double)frame arg4:(double)wait
{
    return __EXT_NATIVE____vectorart_request(art, width, height, frame, wait);
}
- (double)__EXT_NATIVE____vectorart_done:(double)art
{
    return __EXT_NATIVE____vectorart_done(art);
}
- (double)__EXT_NATIVE____vectorart_take:(double)art
{
    return __EXT_NATIVE____vectorart_take(art);
}
- (double)__EXT_NATIVE____vectorart_taken_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____vectorart_taken_read(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____vectorart_taken_alpha:(double)art arg1:(double)x arg2:(double)y
{
    return __EXT_NATIVE____vectorart_taken_alpha(art, x, y);
}
- (double)__EXT_NATIVE____vectorart_render:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____vectorart_render(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____vectorart_element_set:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____vectorart_element_set(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____vectorart_element_hit:(double)art arg1:(double)element arg2:(double)x arg3:(double)y arg4:(double)visible_only
{
    return __EXT_NATIVE____vectorart_element_hit(art, element, x, y, visible_only);
}
- (double)__EXT_NATIVE____vectorart_element_bounds:(double)art arg1:(double)element arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE____vectorart_element_bounds(art, element, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE____vectorart_recolour:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____vectorart_recolour(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____vectorart_slot_set:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____vectorart_slot_set(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____vectorart_slots:(double)art arg1:(double)what arg2:(char*)text
{
    return __EXT_NATIVE____vectorart_slots(art, what, text);
}
- (double)__EXT_NATIVE____vectorart_add_shape:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____vectorart_add_shape(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____vectorart_change_shape:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____vectorart_change_shape(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____vectorart_add_group:(double)art arg1:(double)parent
{
    return __EXT_NATIVE____vectorart_add_group(art, parent);
}
- (double)__EXT_NATIVE____vectorart_add_text:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____vectorart_add_text(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____vectorart_change_text:(double)art arg1:(double)element arg2:(char*)text
{
    return __EXT_NATIVE____vectorart_change_text(art, element, text);
}
- (double)__EXT_NATIVE____vectorart_add_picture:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____vectorart_add_picture(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____vectorart_clip:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____vectorart_clip(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____vectorart_mask:(double)art arg1:(double)element arg2:(double)by arg3:(double)method
{
    return __EXT_NATIVE____vectorart_mask(art, element, by, method);
}
- (double)__EXT_NATIVE____vectorart_blend:(double)art arg1:(double)element arg2:(double)mode
{
    return __EXT_NATIVE____vectorart_blend(art, element, mode);
}
- (double)__EXT_NATIVE____vectorart_effect:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____vectorart_effect(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE____vectorart_remove:(double)art arg1:(double)element
{
    return __EXT_NATIVE____vectorart_remove(art, element);
}
- (double)__EXT_NATIVE____vectorart_font_add:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE____vectorart_font_add(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__GMVector_invocation_handler:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMVector_invocation_handler(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__GMVector_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMVector_queue_buffer(__arg_buffer, __arg_buffer_length);
}
@end

