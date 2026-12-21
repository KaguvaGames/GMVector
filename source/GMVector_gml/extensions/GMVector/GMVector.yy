{
  "$GMExtension": "",
  "%Name": "GMVector",
  "androidactivityinject": null,
  "androidclassname": "GMVector",
  "androidcodeinjection": "",
  "androidinject": null,
  "androidmanifestinject": null,
  "androidPermissions": [],
  "androidProps": true,
  "androidsourcedir": "",
  "author": "",
  "classname": "GMVector",
  "copyToTargets": -1,
  "description": "3D meshes made smaller and faster with vectorartimizer: detail levels, strips, packed vertices, small files, statistics",
  "exportToGame": true,
  "extensionVersion": "1.0.0",
  "files": [
    {
      "$GMExtensionFile": "v1",
      "%Name": "",
      "constants": [],
      "copyToTargets": -1,
      "filename": "GMVector.ext",
      "final": "vectorart_shutdown",
      "functions": [
        {
          "$GMExtensionFunction": "",
          "%Name": "vectorart_get_version",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__vectorart_get_version",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "vectorart_get_version",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "vectorart_library_version",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__vectorart_library_version",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "vectorart_library_version",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "vectorart_is_ready",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__vectorart_is_ready",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "vectorart_is_ready",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "vectorart_last_error_code",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__vectorart_last_error_code",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "vectorart_last_error_code",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "vectorart_last_error",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__vectorart_last_error",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "vectorart_last_error",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "vectorart_get_count",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__vectorart_get_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "vectorart_get_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "vectorart_font_remove",
          "argCount": 1,
          "args": [
            1
          ],
          "documentation": "@param {String} name\n@returns {Real}",
          "externalName": "__EXT_NATIVE__vectorart_font_remove",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "vectorart_font_remove",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "vectorart_shutdown",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__vectorart_shutdown",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "vectorart_shutdown",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____vectorart_load",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____vectorart_load",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____vectorart_load",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____vectorart_load_async",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____vectorart_load_async",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____vectorart_load_async",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__vectorart_create",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} width\n@param {Real} height\n@returns {Real}",
          "externalName": "__EXT_NATIVE____vectorart_create",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__vectorart_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__vectorart_error",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} code\n@param {String} text\n@returns {Real}",
          "externalName": "__EXT_NATIVE____vectorart_error",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__vectorart_error",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__vectorart_free",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} art\n@returns {Real}",
          "externalName": "__EXT_NATIVE____vectorart_free",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__vectorart_free",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__vectorart_info",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} art\n@param {Real} what\n@param {Real} index\n@returns {Real}",
          "externalName": "__EXT_NATIVE____vectorart_info",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__vectorart_info",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__vectorart_name",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} art\n@param {Real} what\n@param {Real} index\n@returns {String}",
          "externalName": "__EXT_NATIVE____vectorart_name",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__vectorart_name",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__vectorart_find",
          "argCount": 3,
          "args": [
            2,
            2,
            1
          ],
          "documentation": "@param {Real} art\n@param {Real} what\n@param {String} name\n@returns {Real}",
          "externalName": "__EXT_NATIVE____vectorart_find",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__vectorart_find",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__vectorart_request",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} art\n@param {Real} width\n@param {Real} height\n@param {Real} frame\n@param {Real} wait\n@returns {Real}",
          "externalName": "__EXT_NATIVE____vectorart_request",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__vectorart_request",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__vectorart_done",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} art\n@returns {Real}",
          "externalName": "__EXT_NATIVE____vectorart_done",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__vectorart_done",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__vectorart_take",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} art\n@returns {Real}",
          "externalName": "__EXT_NATIVE____vectorart_take",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__vectorart_take",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____vectorart_taken_read",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____vectorart_taken_read",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____vectorart_taken_read",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__vectorart_taken_alpha",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} art\n@param {Real} x\n@param {Real} y\n@returns {Real}",
          "externalName": "__EXT_NATIVE____vectorart_taken_alpha",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__vectorart_taken_alpha",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____vectorart_render",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____vectorart_render",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____vectorart_render",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____vectorart_element_set",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____vectorart_element_set",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____vectorart_element_set",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__vectorart_element_hit",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} art\n@param {Real} element\n@param {Real} x\n@param {Real} y\n@param {Real} visible_only\n@returns {Real}",
          "externalName": "__EXT_NATIVE____vectorart_element_hit",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__vectorart_element_hit",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____vectorart_element_bounds",
          "argCount": 4,
          "args": [
            2,
            2,
            1,
            2
          ],
          "documentation": "@param {Real} art\n@param {Real} element\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____vectorart_element_bounds",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____vectorart_element_bounds",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____vectorart_recolour",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____vectorart_recolour",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____vectorart_recolour",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____vectorart_slot_set",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____vectorart_slot_set",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____vectorart_slot_set",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__vectorart_slots",
          "argCount": 3,
          "args": [
            2,
            2,
            1
          ],
          "documentation": "@param {Real} art\n@param {Real} what\n@param {String} text\n@returns {Real}",
          "externalName": "__EXT_NATIVE____vectorart_slots",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__vectorart_slots",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____vectorart_add_shape",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____vectorart_add_shape",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____vectorart_add_shape",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____vectorart_change_shape",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____vectorart_change_shape",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____vectorart_change_shape",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__vectorart_add_group",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} art\n@param {Real} parent\n@returns {Real}",
          "externalName": "__EXT_NATIVE____vectorart_add_group",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__vectorart_add_group",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____vectorart_add_text",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____vectorart_add_text",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____vectorart_add_text",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__vectorart_change_text",
          "argCount": 3,
          "args": [
            2,
            2,
            1
          ],
          "documentation": "@param {Real} art\n@param {Real} element\n@param {String} text\n@returns {Real}",
          "externalName": "__EXT_NATIVE____vectorart_change_text",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__vectorart_change_text",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____vectorart_add_picture",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____vectorart_add_picture",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____vectorart_add_picture",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____vectorart_clip",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____vectorart_clip",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____vectorart_clip",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__vectorart_mask",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} art\n@param {Real} element\n@param {Real} by\n@param {Real} method\n@returns {Real}",
          "externalName": "__EXT_NATIVE____vectorart_mask",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__vectorart_mask",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__vectorart_blend",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} art\n@param {Real} element\n@param {Real} mode\n@returns {Real}",
          "externalName": "__EXT_NATIVE____vectorart_blend",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__vectorart_blend",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____vectorart_effect",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____vectorart_effect",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____vectorart_effect",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__vectorart_remove",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} art\n@param {Real} element\n@returns {Real}",
          "externalName": "__EXT_NATIVE____vectorart_remove",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__vectorart_remove",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____vectorart_font_add",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____vectorart_font_add",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____vectorart_font_add",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMVector_invocation_handler",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMVector_invocation_handler",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMVector_invocation_handler",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMVector_queue_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMVector_queue_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMVector_queue_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        }
      ],
      "init": "",
      "kind": 4,
      "name": "",
      "origname": "",
      "ProxyFiles": [
        {
          "$GMProxyFile": "",
          "%Name": "GMVector.js",
          "name": "GMVector.js",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 5
        },
        {
          "$GMProxyFile": "",
          "%Name": "GMVector.dll",
          "name": "GMVector.dll",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 6
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMVector.dylib",
          "name": "libGMVector.dylib",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 1
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMVector.so",
          "name": "libGMVector.so",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 7
        }
      ],
      "resourceType": "GMExtensionFile",
      "resourceVersion": "2.0",
      "uncompress": false,
      "usesRunnerInterface": false
    }
  ],
  "gradleinject": null,
  "hasConvertedCodeInjection": true,
  "helpfile": "",
  "HTML5CodeInjection": "",
  "html5Props": false,
  "IncludedResources": [],
  "installdir": "",
  "iosCocoaPodDependencies": "",
  "iosCocoaPods": "",
  "ioscodeinjection": "",
  "iosdelegatename": "",
  "iosplistinject": "",
  "iosProps": true,
  "iosSystemFrameworkEntries": [],
  "iosThirdPartyFrameworkEntries": [
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "GMVector.xcframework",
      "embed": 0,
      "name": "GMVector.xcframework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    }
  ],
  "license": "Zlib",
  "maccompilerflags": "",
  "maclinkerflags": "-ObjC",
  "macsourcedir": "",
  "name": "GMVector",
  "options": [],
  "optionsFile": "options.json",
  "packageId": "",
  "parent": {
    "name": "GMVector",
    "path": "folders/GMVector.yy"
  },
  "productId": "",
  "resourceType": "GMExtension",
  "resourceVersion": "2.0",
  "sourcedir": "",
  "supportedTargets": -1,
  "tvosclassname": null,
  "tvosCocoaPodDependencies": "",
  "tvosCocoaPods": "",
  "tvoscodeinjection": "",
  "tvosdelegatename": null,
  "tvosmaccompilerflags": "",
  "tvosmaclinkerflags": "",
  "tvosplistinject": null,
  "tvosProps": false,
  "tvosSystemFrameworkEntries": [],
  "tvosThirdPartyFrameworkEntries": []
}