/**
 * @function_partial vectorart_get_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial vectorart_library_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial vectorart_is_ready
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial vectorart_last_error_code
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial vectorart_last_error
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial vectorart_get_count
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial vectorart_font_remove
 * @param {String} name
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial vectorart_shutdown
 * @function_end
 */

/**
 * @function_partial __vectorart_load
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} bytes
 * @param {String} animation
 * @param {Bool} expressions
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __vectorart_load_async
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} bytes
 * @param {String} animation
 * @param {Bool} expressions
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __vectorart_create
 * @param {Real} width
 * @param {Real} height
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __vectorart_error
 * @param {Real} code
 * @param {String} text
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __vectorart_free
 * @param {Real} art
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __vectorart_info
 * @param {Real} art
 * @param {Real} what
 * @param {Real} index
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __vectorart_name
 * @param {Real} art
 * @param {Real} what
 * @param {Real} index
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial __vectorart_find
 * @param {Real} art
 * @param {Real} what
 * @param {String} name
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __vectorart_request
 * @param {Real} art
 * @param {Real} width
 * @param {Real} height
 * @param {Real} frame
 * @param {Bool} wait
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __vectorart_done
 * @param {Real} art
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __vectorart_take
 * @param {Real} art
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __vectorart_taken_read
 * @param {Real} art
 * @param {Buffer} destination
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __vectorart_taken_alpha
 * @param {Real} art
 * @param {Real} x
 * @param {Real} y
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __vectorart_render
 * @param {Real} art
 * @param {Real} width
 * @param {Real} height
 * @param {Real} frame
 * @param {Bool} premultiplied
 * @param {Buffer} destination
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __vectorart_element_set
 * @param {Real} art
 * @param {Real} element
 * @param {Array[Real]} values
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __vectorart_element_hit
 * @param {Real} art
 * @param {Real} element
 * @param {Real} x
 * @param {Real} y
 * @param {Bool} visible_only
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __vectorart_element_bounds
 * @param {Real} art
 * @param {Real} element
 * @returns {Array[Real]}
 * @function_end
 */

/**
 * @function_partial __vectorart_recolour
 * @param {Real} art
 * @param {Array[Real]} colours
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __vectorart_slot_set
 * @param {Real} art
 * @param {String} name
 * @param {Real} kind
 * @param {Array[Real]} values
 * @param {String} text
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __vectorart_slots
 * @param {Real} art
 * @param {Real} what
 * @param {String} text
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __vectorart_add_shape
 * @param {Real} art
 * @param {Real} parent
 * @param {Array[Real]} path
 * @param {String} svg_path
 * @param {Array[Real]} style
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __vectorart_change_shape
 * @param {Real} art
 * @param {Real} element
 * @param {Real} what
 * @param {Array[Real]} path
 * @param {String} svg_path
 * @param {Array[Real]} style
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __vectorart_add_group
 * @param {Real} art
 * @param {Real} parent
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __vectorart_add_text
 * @param {Real} art
 * @param {Real} parent
 * @param {String} text
 * @param {String} font
 * @param {Array[Real]} look
 * @param {Array[Real]} style
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __vectorart_change_text
 * @param {Real} art
 * @param {Real} element
 * @param {String} text
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __vectorart_add_picture
 * @param {Real} art
 * @param {Real} parent
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} bytes
 * @param {Array[Real]} box
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __vectorart_clip
 * @param {Real} art
 * @param {Real} element
 * @param {Real} what
 * @param {Array[Real]} path
 * @param {String} svg_path
 * @param {Bool} even_odd
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __vectorart_mask
 * @param {Real} art
 * @param {Real} element
 * @param {Real} by
 * @param {Real} method
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __vectorart_blend
 * @param {Real} art
 * @param {Real} element
 * @param {Real} mode
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __vectorart_effect
 * @param {Real} art
 * @param {Real} element
 * @param {Real} effect
 * @param {Array[Real]} values
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __vectorart_remove
 * @param {Real} art
 * @param {Real} element
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __vectorart_font_add
 * @param {String} name
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} bytes
 * @returns {Real}
 * @function_end
 */

/**
 * @enum_partial VectorArtError
 * @member Ok
 * @member InvalidHandle
 * @member InvalidArgument
 * @member InvalidFile
 * @member TooBig
 * @member OutOfMemory
 * @member NotSupported
 * @member NotFound
 * @member NothingDrawn
 * @member Internal
 * @enum_end
 */

/**
 * @enum_partial VectorArtKind
 * @member Svg
 * @member Lottie
 * @member Drawing
 * @enum_end
 */

/**
 * @enum_partial VectorArtCap
 * @member Butt
 * @member Round
 * @member Square
 * @enum_end
 */

/**
 * @enum_partial VectorArtJoin
 * @member Miter
 * @member Round
 * @member Bevel
 * @enum_end
 */

/**
 * @enum_partial VectorArtSpread
 * @member Pad
 * @member Reflect
 * @member Repeat
 * @enum_end
 */

/**
 * @enum_partial VectorArtMask
 * @member None
 * @member Alpha
 * @member InvAlpha
 * @member Luma
 * @member InvLuma
 * @enum_end
 */

/**
 * @enum_partial VectorArtBlend
 * @member Normal
 * @member Multiply
 * @member Screen
 * @member Overlay
 * @member Darken
 * @member Lighten
 * @member ColourDodge
 * @member ColourBurn
 * @member HardLight
 * @member SoftLight
 * @member Difference
 * @member Exclusion
 * @member Hue
 * @member Saturation
 * @member Colour
 * @member Luminosity
 * @member Add
 * @enum_end
 */

/**
 * @enum_partial VectorArtWrap
 * @member None
 * @member Character
 * @member Word
 * @member Smart
 * @member Ellipsis
 * @enum_end
 */

