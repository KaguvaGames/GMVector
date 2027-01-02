// The endless zoom: four SVG posters, each hidden in a window, a painting or a TV of the one before, 40 times smaller. The last
// one holds the first, so the way in never ends. Nothing is ever stretched: every frame GMVector draws the shapes again, and only
// the part that is on the screen. tools/make_zoom_art.py draws the posters and has the same three numbers:

#macro ZOOM_STEP 40         // how much smaller the next poster is
#macro ZOOM_X 760           // the point that stays where it is while everything grows around it
#macro ZOOM_Y 330

function DemoZoomPage() constructor
{
    title = "";
    done = false;
    names = ["space", "room", "lake", "cabin"];
    arts = [];
    sprites = array_create(4, -1);      // the same posters as ordinary pictures, for the small one in the corner
    for (var _i = 0; _i < 4; _i++)
    {
        var _a = vectorart_load($"vectorart_demo/zoom_{names[_i]}.svg");
        _a.resolution = obj_va_app.sharp;
        _a.background = false;          // both posters must be of the same moment
        array_push(arts, _a);
    }
    way = 0;                            // 1 is one poster further. It only grows, or shrinks with the mouse wheel
    time = 0;
    running = true;
    pace = 5.5;                         // seconds for a poster
    beside = false;                     // true: the left half is GMVector's, the right half a sprite of 1280 x 720
    ms = 0;

    /// Slow where a new poster is just open, fast between two. _t in posters
    static ease = function(_t) { return _t - 0.62 * sin(2 * pi * _t) / (2 * pi); };

    static step = function(_seconds)
    {
        time += _seconds;
        done = time > 0.6;
        if (keyboard_check_pressed(vk_space)) running = !running;
        if (keyboard_check_pressed(ord("B"))) beside = !beside;
        var _wheel = mouse_wheel_up() - mouse_wheel_down();
        if (_wheel != 0) { way += _wheel * 0.03; running = false; }
        if (running) way += _seconds / pace;
        if (way < 0) way += 4;
    };

    static scene = function() {};

    /// The small life of each poster: elements of the SVG file, moved by their names
    static live = function(_n)
    {
        var _a = arts[_n], _t = time;
        switch (_n)
        {
            case 0:
                for (var _i = 0; _i < 3; _i++) vectorart_element_alpha(_a, $"stars{_i}", 0.65 + 0.35 * sin(_t * 2.4 + _i * 2.1));
                vectorart_element_transform(_a, "astronaut", 5 * sin(_t * 0.9), 7 * sin(_t * 1.3), 4 * sin(_t * 0.8), 1, 1, 823, 352);
                vectorart_element_transform(_a, "clouds", 14 * sin(_t * 0.3), 0);
                break;
            case 1:
                vectorart_element_transform(_a, "tail", 0, 0, 9 * sin(_t * 3), 1, 1, 700, 532);
                vectorart_element_transform(_a, "ant", 0.5 * sin(_t * 2), 0.8 * sin(_t * 0.7), 0);
                break;
            case 2:
                for (var _i = 0; _i < 3; _i++)
                {
                    vectorart_element_transform(_a, $"ripples{_i}", 14 * sin(_t * 0.8 + _i * 2), 0);
                    vectorart_element_transform(_a, $"cloud{_i}", 22 * sin(_t * 0.17 + _i), 0);
                }
                vectorart_element_transform(_a, "boat", 6 * sin(_t * 0.4), 2 * sin(_t * 1.5), 2.5 * sin(_t * 1.2), 1, 1, 290, 560);
                vectorart_element_transform(_a, "smoke", 5 * sin(_t * 0.9), -4 * sin(_t * 0.6), 5 * sin(_t * 0.7), 1, 1, 803, 224);
                vectorart_element_transform(_a, "birds", 30 * sin(_t * 0.2), 5 * sin(_t * 0.9), 0);
                break;
            case 3:
                vectorart_element_transform(_a, "fire", 0, 0, 2 * sin(_t * 9), 1 + 0.03 * sin(_t * 13), 1 + 0.06 * sin(_t * 11) + 0.04 * sin(_t * 17), 305, 556);
                vectorart_element_transform(_a, "dogtail", 0, 0, 14 * sin(_t * 9), 1, 1, 880, 660);
                vectorart_element_transform(_a, "snow", 3 * sin(_t), 5 * sin(_t * 0.7), 0);
                vectorart_element_transform(_a, "steam", 2 * sin(_t * 1.7), -3 + 3 * sin(_t), 0);
                vectorart_element_alpha(_a, "bulbs", 0.82 + 0.18 * sin(_t * 4));
                break;
        }
    };

    static draw = function()
    {
        // beside: both halves have the same point in their middle
        var _left = beside ? DEMO_W / 4 - ZOOM_X : 0;
        var _e = ease(way), _n = floor(_e), _zoom = power(ZOOM_STEP, _e - _n), _out = ((_n mod 4) + 4) mod 4, _in = (_out + 1) mod 4;
        live(_out);
        live(_in);
        // the poster we are in: the picture stays 1280 x 720, what is in it grows
        vectorart_element_transform(arts[_out], "all", 0, 0, 0, _zoom, _zoom, ZOOM_X, ZOOM_Y);
        vectorart_draw(arts[_out], _left, 0, DEMO_W, DEMO_H);
        ms = lerp(ms, vectorart_get_milliseconds(arts[_out]), 0.05);
        // the next one in its hole
        var _w = max(1, DEMO_W * _zoom / ZOOM_STEP), _h = _w * DEMO_H / DEMO_W, _part = _zoom / ZOOM_STEP;
        var _x = ZOOM_X * (1 - _part), _y = ZOOM_Y * (1 - _part);
        vectorart_element_transform(arts[_in], "all", 0, 0);
        vectorart_draw(arts[_in], _x + _left, _y, _w, _h);
        // and the one in that, as soon as it is a few pixels wide
        if (_w > DEMO_W * 0.12)
        {
            var _third = (_in + 1) mod 4, _tiny = 1 / ZOOM_STEP;
            live(_third);
            vectorart_element_transform(arts[_third], "all", 0, 0);
            vectorart_draw(arts[_third], _left + _x + _w * ZOOM_X * (1 - _tiny) / DEMO_W, _y + _h * ZOOM_Y * (1 - _tiny) / DEMO_H, _w * _tiny, _h * _tiny);
        }

        // the same place in an ordinary picture of 1280 x 720
        if (sprites[_out] < 0)
        {
            var _s = surface_create(DEMO_W, DEMO_H), _tiny = 1 / ZOOM_STEP, _m = matrix_get(matrix_world), _r = arts[_out].resolution;
            matrix_set(matrix_world, matrix_build_identity());
            surface_set_target(_s);
            arts[_out].resolution = 1;
            arts[_in].resolution = 1;
            vectorart_element_transform(arts[_out], "all", 0, 0);
            vectorart_draw(arts[_out], 0, 0, DEMO_W, DEMO_H);
            vectorart_draw(arts[_in], ZOOM_X * (1 - _tiny), ZOOM_Y * (1 - _tiny), DEMO_W * _tiny, DEMO_H * _tiny);
            surface_reset_target();
            sprites[_out] = sprite_create_from_surface(_s, 0, 0, DEMO_W, DEMO_H, false, false, 0, 0);
            surface_free(_s);
            arts[_out].resolution = _r;
            arts[_in].resolution = _r;
            matrix_set(matrix_world, _m);
            // and once more, in the size of the screen
            draw();
            return;
        }
        if (beside)
        {
            gpu_push_state();
            gpu_set_tex_filter(true);
            draw_sprite_part_ext(sprites[_out], 0, ZOOM_X - DEMO_W / 4 / _zoom, ZOOM_Y - ZOOM_Y / _zoom, DEMO_W / 2 / _zoom, DEMO_H / _zoom, DEMO_W / 2, 0, _zoom, _zoom, c_white, 1);
            gpu_pop_state();
            draw_rectangle_color(DEMO_W / 2 - 2, 0, DEMO_W / 2 + 1, DEMO_H, c_white, c_white, c_white, c_white, false);
        }
        if (obj_va_app.reel != undefined) return;
        if (beside)
        {
            demo_text(DEMO_W / 4, DEMO_H - 60, "GMVector", c_white, 30, fa_center);
            demo_text(DEMO_W * 3 / 4, DEMO_H - 60, "A sprite of 1280 x 720", c_white, 30, fa_center);
            return;
        }
        var _bw = 288, _bh = 162, _bx = 28, _by = DEMO_H - _bh - 28, _show = clamp((_zoom - 1.6) / 1.5, 0, 1) * clamp((ZOOM_STEP - _zoom) / 9, 0, 1);
        if (_show > 0)
        {
            var _see = _bw / _zoom * 0.9, _seeh = _see * _bh / _bw;
            draw_set_alpha(_show * 0.5);
            draw_roundrect_color_ext(_bx - 6, _by - 40, _bx + _bw + 5, _by + _bh + 5, 14, 14, c_black, c_black, false);
            draw_set_alpha(1);
            gpu_push_state();
            gpu_set_tex_filter(true);
            draw_sprite_part_ext(sprites[_out], 0, ZOOM_X - _see / 2, ZOOM_Y - _seeh / 2, _see, _seeh, _bx, _by, _bw / _see, _bh / _seeh, c_white, _show);
            gpu_pop_state();
            draw_set_alpha(_show);
            demo_text(_bx + 4, _by - 34, "The same place in a PNG", c_white, 21);
            draw_set_alpha(1);
        }
        // how far in we are: the zoom since the first poster
        var _all = power(ZOOM_STEP, _e - 4 * floor(_e / 4)), _digits = _all < 10 ? string_format(_all, 1, 1) : string(round(_all));
        if (_all >= 1000) for (var _k = string_length(_digits) - 3; _k > 0; _k -= 3) _digits = string_insert(" ", _digits, _k + 1);
        var _tx = DEMO_W - 28;
        draw_set_alpha(0.45);
        draw_roundrect_color_ext(_tx - 300, DEMO_H - 112, _tx + 8, DEMO_H - 22, 14, 14, c_black, c_black, false);
        draw_set_alpha(1);
        demo_text(_tx - 8, DEMO_H - 112, $"{_digits} x", c_white, 44, fa_right);
        demo_text(_tx - 8, DEMO_H - 58, "SVG, drawn again each frame", #d5def0, 19, fa_right);
    };

    static clean = function()
    {
        for (var _i = 0; _i < 4; _i++)
        {
            vectorart_free(arts[_i]);
            if (sprites[_i] >= 0) sprite_delete(sprites[_i]);
        }
    };
}
