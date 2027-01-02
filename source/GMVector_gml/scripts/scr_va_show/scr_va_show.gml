// Three pages that only show what GMVector can do, and the film clips of the demo.
//   Pencils          outlines that draw themselves (trim_end), and colour that flows over them (a clip that grows)
//   Other colours    one SVG file by day, in the evening, at night and in winter: vectorart_recolour, every frame
//   A crowd          Lottie files: 28 faces with themes, and coins with slots and markers

#macro PEN_TIME 5.4
#macro PEN_PAPER #f8f1e2

/// The outlines of the room's poster, drawn by five pencils
function DemoPenPage(_ready) constructor
{
    title = "";
    done = false;
    poster = vectorart_load("vectorart_demo/zoom_room.svg");
    poster.background = false;
    poster.resolution = obj_va_app.sharp;
    sheet = vectorart_create(DEMO_W, DEMO_H);
    sheet.background = false;
    sheet.resolution = obj_va_app.sharp;
    time = _ready ? 3.1 : 0;
    still = _ready;
    group = vectorart_group_add(sheet);
    back = new VectorArtPath();
    vectorart_shape_add(sheet, new VectorArtPath().rect(-4, -4, DEMO_W + 8, DEMO_H + 8), new VectorArtStyle(PEN_PAPER), group);
    // the lines: each one waits until its pencil has done the ones before
    var _b = buffer_load("vectorart_demo/pen_room.json"), _file = json_parse(buffer_read(_b, buffer_text));
    buffer_delete(_b);
    lines = _file.lines;
    pencils = [];
    var _colors = [ #e0503c, #2f8fd0, #f0a62a, #3da36f, #8a5ad0];
    for (var _i = 0; _i < _file.pencils; _i++)
    {
        var _art = pencil(_colors[_i mod 5]);
        array_push(pencils, { long: 0, x: 0, y: 0, lift: 1, art: _art });
    }
    for (var _i = 0; _i < array_length(lines); _i++)
    {
        var _l = lines[_i], _p = _l.points, _n = array_length(_p), _pen = pencils[_l.pen];
        _l.far = array_create(_n div 2, 0);
        for (var _k = 2; _k < _n; _k += 2) _l.far[_k div 2] = _l.far[_k div 2 - 1] + point_distance(_p[_k - 2], _p[_k - 1], _p[_k], _p[_k + 1]);
        _l.long = array_last(_l.far);
        _l.from = _pen.long + 60;               // the way there counts for 60
        _pen.long += _l.long + 60;
        _l.style = new VectorArtStyle(_l.fill ? PEN_PAPER : undefined, #3a2c48, 2.2);
        _l.style.cap = VectorArtCap.Round;
        _l.style.corners = VectorArtJoin.Round;
        _l.style.fill_alpha = 0;
        _l.style.stroke_alpha = 0;
        _l.part = 0;
        _l.shape = vectorart_shape_add(sheet, new VectorArtPath().polygon(_p, _l.fill), _l.style, group);
    }

    static pencil = function(_color)
    {
        // its point is at 10, 10; it lies to the right
        var _a = vectorart_create(230, 20), _dark = merge_color(_color, c_black, 0.25);
        vectorart_shape_add(_a, new VectorArtPath().polygon([10, 10, 44, 1, 44, 19]), new VectorArtStyle(#f0d2a4));
        vectorart_shape_add(_a, new VectorArtPath().polygon([10, 10, 21, 7, 21, 13]), new VectorArtStyle(#3a2c48));
        vectorart_shape_add(_a, new VectorArtPath().rect(42, 1, 150, 18), new VectorArtStyle(_color));
        vectorart_shape_add(_a, new VectorArtPath().rect(42, 1, 150, 6), new VectorArtStyle(merge_color(_color, c_white, 0.3)));
        vectorart_shape_add(_a, new VectorArtPath().rect(42, 13, 150, 6), new VectorArtStyle(_dark));
        vectorart_shape_add(_a, new VectorArtPath().rect(190, 1, 12, 18), new VectorArtStyle(#c8ccd8));
        vectorart_shape_add(_a, new VectorArtPath().rect(201, 1, 24, 18, 6), new VectorArtStyle(#f29aa8));
        _a.resolution = obj_va_app.sharp;
        _a.origin_x = 10 / 230;
        _a.origin_y = 0.5;
        return _a;
    };
    static restart = function()
    {
        time = 0;
        for (var _i = 0; _i < array_length(lines); _i++) lines[_i].part = -1;
    };
    static step = function(_seconds)
    {
        var _n = array_length(lines), _was = time;
        if (still) _seconds = 0;
        time += _seconds;
        done = time > 1;
        if (!obj_va_app.autotest && obj_va_app.reel == undefined && (keyboard_check_pressed(vk_space) || (mouse_check_button_pressed(mb_left) && device_mouse_y_to_gui(0) > 70))) restart();
        // the lines
        for (var _i = 0; _i < _n; _i++)
        {
            var _l = lines[_i], _pen = pencils[_l.pen], _at = clamp(time / PEN_TIME, 0, 1) * _pen.long, _part = clamp((_at - _l.from) / max(1, _l.long), 0, 1);
            if (_at > _l.from - 60 && _at <= _l.from + _l.long)
            {
                // this is where the pencil is
                var _k = 0, _way = _part * _l.long, _p = _l.points, _tx = _p[0], _ty = _p[1];
                while (_k < array_length(_l.far) - 2 && _l.far[_k + 1] < _way) _k++;
                if (_part > 0)
                {
                    var _t = (_way - _l.far[_k]) / max(0.01, _l.far[_k + 1] - _l.far[_k]);
                    _tx = lerp(_p[_k * 2], _p[_k * 2 + 2], _t);
                    _ty = lerp(_p[_k * 2 + 1], _p[_k * 2 + 3], _t);
                }
                _pen.goal = [_tx, _ty, _part > 0 ? 0 : 1];
            }
            if (_part == _l.part) continue;
            _l.part = _part;
            _l.style.trim_end = clamp(_part, 0.001, 1);
            _l.style.stroke_alpha = _part > 0 ? 1 : 0;
            _l.style.fill_alpha = _part;
            vectorart_shape_set_style(sheet, _l.shape, _l.style);
        }
        for (var _i = 0; _i < array_length(pencils); _i++)
        {
            var _p = pencils[_i], _g = _p[$ "goal"];
            if (_g == undefined) continue;
            _p.x = _was == 0 ? _g[0] : lerp(_p.x, _g[0], _g[2] == 0 ? 1 : 0.5);
            _p.y = _was == 0 ? _g[1] : lerp(_p.y, _g[1], _g[2] == 0 ? 1 : 0.5);
            _p.lift = lerp(_p.lift, time > PEN_TIME ? 1 : _g[2] * 0.25, min(1, _seconds * 14));
        }
        // the colour: the sheet has holes that grow
        back.clear().rect(-8, -8, DEMO_W + 16, DEMO_H + 16);
        var _t = time - PEN_TIME + 0.15, _r = _t <= 0 ? 0 : 1100 * power(min(1, _t / 2.1), 1.7) + 30 * min(1, _t * 5), _points = [];
        if (_r > 0)
        {
            for (var _k = 0; _k < 72; _k++)
            {
                var _a = _k * 5, _rr = _r * (1 + 0.10 * dsin(_a * 3 + time * 60) + 0.06 * dsin(_a * 7 - time * 90) + 0.03 * dsin(_a * 13 + time * 140));
                array_push(_points, 650 + lengthdir_x(_rr * 1.15, _a), 430 + lengthdir_y(_rr * 0.85, _a));
            }
            back.polygon(_points);
        }
        vectorart_clip(sheet, group, back, true);
        vectorart_element_transform(poster, "tail", 0, 0, 11 * sin(time * 4), 1, 1, 700, 532);
        vectorart_element_transform(poster, "all", 0, 0);
        if (obj_va_app.reel == undefined && !still && time > PEN_TIME + 6) restart();
    };
    static scene = function() {};
    static draw = function()
    {
        if (time > PEN_TIME - 0.2) vectorart_draw(poster, 0, 0, DEMO_W, DEMO_H);
        if (time < PEN_TIME + 2.6) vectorart_draw(sheet, 0, 0, DEMO_W, DEMO_H);
        for (var _i = 0; _i < array_length(pencils); _i++)
        {
            var _p = pencils[_i], _away = clamp((time - PEN_TIME) * 1.4, 0, 1), _x = _p.x + 420 * _away * _away * (_i mod 2 == 0 ? 1 : -0.6), _y = _p.y - 900 * _away * _away - 16 * _p.lift;
            if (_away >= 1) continue;
            vectorart_draw(_p.art, _x + 5, _y + 9 + 18 * _p.lift, 230, 20, 50 + 5 * dsin(time * 300 + _i * 70), c_black, 0.16);
            vectorart_draw(_p.art, _x, _y, 230, 20, 56 + 5 * dsin(time * 300 + _i * 70));
        }
    };
    static clean = function()
    {
        vectorart_free(poster);
        vectorart_free(sheet);
        for (var _i = 0; _i < array_length(pencils); _i++) vectorart_free(pencils[_i].art);
    };
    if (_ready) step(0);
}

/// One file, four moments: every frame the game gives the SVG other colours
function DemoHoursPage() constructor
{
    title = "";
    done = false;
    art = vectorart_load("vectorart_demo/zoom_lake.svg");
    art.resolution = obj_va_app.sharp;
    art.background = false;
    time = 0;
    moment = 0;         // 0 day, 1 evening, 2 night, 3 winter, 4 day
    goal = 0;
    held = 0;
    // the colours that the file has, and each of them by day, at night and in winter. Evening is how the file is
    var _t = [
        // the sky, its glow, the sun (and the moon), clouds
        #2b2a63, #2079d6, #050a22, #7fa6d8, #a34a86, #4aa3ec, #101c52, #a5c4e6, #ff8c6b, #8ccdf6, #27408e, #c9dcf0, #ffd08a, #dff3fb, #4a68b8, #f3eef0,
        #fff0b8, #fffbe0, #b9d0ff, #fff6e0, #ffb36b, #bfe6ff, #5f86f0, #dfeaf8, #fff3cf, #fffbe2, #f4f7ff, #fffdf2, #ffffff, #cfe9fb, #ffffff, #ffffff, #ffd7c2, #ffffff, #39508e, #ffffff,
        // mountains, snow, birds
        #8d5596, #88a9c6, #2b3a78, #c3d3e8, #63407f, #6489ab, #1f2c62, #9fb6d6, #432f66, #456c8c, #141f4a, #7c97bd, #ffe3d6, #ffffff, #aebfe8, #ffffff, #3a2450, #2a4258, #0a1030, #3a4a68,
        // water and what shines on it
        #ffb27a, #9fe0f2, #4560ac, #d5e6f5, #c8658c, #37a4d8, #17276a, #9cc0e2, #2c2659, #15639e, #060b26, #5f8cba, #ffe0b5, #e8fbff, #a8c0ff, #ffffff, #ffc6a0, #bfeffa, #7f9df0, #f0f7ff, #e58aa0, #8fdcf0, #5a78d0, #dcebf8,
        // the shore
        #3f6b56, #63ad52, #14304a, #eef4fc, #1d3340, #2b7448, #081426, #a9bfdd, #5b8f62, #98d464, #1f4a5a, #ffffff, #d9b58a, #ecd29a, #3a4468, #dfe7f3,
        // trees
        #2c5a4e, #3a9654, #0f2c42, #a9c9dc, #24504a, #2f8a50, #0c2438, #93b8d2, #356a55, #4cae58, #14364a, #c6dcea, #183a3d, #1f6e44, #06121f, #7aa2c0,
        // the cabin: at night its walls are dark and its windows bright
        #c97a4c, #d88f5c, #4a3a5c, #b98468, #8f4b33, #a3603e, #2c2340, #86584a, #a85f3d, #b87048, #3a2c4a, #9a6650, #efb27c, #f4c690, #6a5470, #dcb8a0, #b06a43, #c07a4e, #43344f, #a47058,
        #b56a45, #c67c52, #42324f, #a87058, #4b2637, #6a3a44, #1a1228, #5c4450, #fff1dc, #ffffff, #8a90c0, #ffffff, #ffe9dc, #ffffff, #5a6aa0, #f4f6fa, #8a4a40, #a86054, #33243c, #946a66, #6a352f, #84483f, #241a30, #744e4c,
        // the boat and the deer
        #5b2c3f, #7a3a44, #1a1430, #5c4058, #e8604c, #ff5a48, #6a3460, #e86a5c, #f4e3c5, #ffffff, #8088b8, #ffffff, #b5714b, #c98656, #3a3050, #b08468
    ];
    table = [];
    for (var _i = 0; _i < array_length(_t); _i += 4) array_push(table, [_t[_i], [_t[_i + 1], _t[_i], _t[_i + 2], _t[_i + 3]]]);
    colors = array_create(array_length(table) * 2, 0);
    static step = function(_seconds)
    {
        time += _seconds;
        done = time > 0.5;
        if (obj_va_app.autotest) { moment = 2; goal = 2; }
        else if (obj_va_app.reel != undefined) goal = clamp((time - 0.5) / 2.35, 0, 3.999);
        else
        {
            held += _seconds;
            var _next = keyboard_check_pressed(vk_space) || (mouse_check_button_pressed(mb_left) && device_mouse_y_to_gui(0) > 70);
            if (_next || held > 3.2) { goal = floor(goal) + 1; held = 0; }
        }
        if (obj_va_app.reel != undefined) { var _f = frac(goal); moment = floor(goal) + clamp(_f / 0.62, 0, 1); }
        else moment = min(goal, moment + _seconds / 1.3);
        if (moment >= 4 && goal >= 4) { moment -= 4; goal -= 4; }
        var _a = floor(moment) mod 4, _b = (_a + 1) mod 4, _m = frac(moment), _n = 0;
        _m = _m * _m * (3 - 2 * _m);
        for (var _i = 0; _i < array_length(table); _i++)
        {
            colors[_n++] = table[_i][0];
            colors[_n++] = merge_color(table[_i][1][_a], table[_i][1][_b], _m);
        }
        vectorart_recolour(art, colors);
        var _t = time;
        for (var _i = 0; _i < 3; _i++)
        {
            vectorart_element_transform(art, $"ripples{_i}", 16 * sin(_t * 1.1 + _i * 2), 0);
            vectorart_element_transform(art, $"cloud{_i}", -60 + 34 * _t * (0.5 + 0.2 * _i) * 0.5, 0);
        }
        vectorart_element_transform(art, "boat", -40 + 130 * (0.5 - 0.5 * dcos(_t * 18)), 2 * sin(_t * 1.8), 3 * sin(_t * 1.4), 1, 1, 290, 560);
        vectorart_element_transform(art, "smoke", 6 * sin(_t * 1.1), -5 * sin(_t * 0.8), 6 * sin(_t * 0.9), 1, 1, 803, 224);
        vectorart_element_transform(art, "birds", -60 + 30 * _t, 6 * sin(_t * 1.2), 0);
    };
    static scene = function() {};
    static draw = function() { vectorart_draw(art, 0, 0, DEMO_W, DEMO_H); };
    static clean = function() { vectorart_free(art); };
}

/// Many Lottie files at once. _coins: the coins first
function DemoCrowdPage(_coins) constructor
{
    title = "";
    done = false;
    time = 0;
    coins = _coins;
    faces = [];
    money = [];
    // a board of 7 x 4 faces
    for (var _i = 0; _i < 28; _i++)
    {
        var _a = vectorart_load("vectorart_demo/faces.lottie", _i mod 5 == 3 ? "sad" : "");
        _a.frame = (_i * 11) mod _a.frames;
        vectorart_play(_a, VectorArtLoop.Loop);
        _a.frame = (_i * 11) mod _a.frames;
        _a.background = obj_va_app.reel == undefined;
        array_push(faces, { art: _a, theme: 0, pop: 0 });
    }
    var _metal = [ #ffc83c, #c8d2e0, #d98850, #6fd6c0, #ff8fb0];
    for (var _i = 0; _i < 26; _i++)
    {
        var _a = vectorart_load("vectorart_demo/coin.json"), _big = _i == 25;
        vectorart_element_visible(_a, "shadow", false);     // these fly
        vectorart_play_marker(_a, "turn", VectorArtLoop.Loop);
        _a.frame = (_i * 17) mod 60;
        _a.background = obj_va_app.reel == undefined;
        if (_i mod 5 > 0 && !_big) vectorart_slot_colour(_a, "gold", _metal[_i mod 5]);
        array_push(money, { art: _a, x: 0, late: _i * 0.23, size: 200 + (_i * 37) mod 90, caught: false, big: _big });
    }
    static wave = function(_x, _y, _speed) { return time * _speed - point_distance(_x, _y, 3, 1.5) * 0.16; };
    static step = function(_seconds)
    {
        time += _seconds;
        done = time > 0.9;
        if (!obj_va_app.autotest && obj_va_app.reel == undefined && (keyboard_check_pressed(vk_space) || (mouse_check_button_pressed(mb_left) && device_mouse_y_to_gui(0) > 70))) coins = !coins;
        if (!coins)
        {
            for (var _i = 0; _i < array_length(faces); _i++)
            {
                var _f = faces[_i], _w = wave(_i mod 7, _i div 7, 0.55), _theme = ((floor(_w) mod 3) + 3) mod 3;
                if (_theme != _f.theme)
                {
                    _f.theme = _theme;
                    _f.pop = 1;
                    vectorart_theme(_f.art, ["", "frog", "night"][_theme]);
                }
                _f.pop = max(0, _f.pop - _seconds * 1.8);
                vectorart_update(_f.art, _seconds);
            }
            return;
        }
        for (var _i = 0; _i < array_length(money); _i++)
        {
            var _m = money[_i], _t = flight(_m);
            if (!_m.caught && _t > 0.5)
            {
                _m.caught = true;
                _m.art.rate = 1;
                vectorart_slot_text(_m.art, "word", _m.big ? "+500" : "+100");
                vectorart_play_marker(_m.art, "sparks");
            }
            if (_m.caught && _t < 0.5)
            {
                _m.caught = false;
                vectorart_play_marker(_m.art, "turn", VectorArtLoop.Loop);
            }
            if (!_m.caught) _m.art.rate = 1.6;
            vectorart_update(_m.art, _seconds);
        }
    };
    /// From 0 to 1: thrown up, caught at the top with sparks
    static flight = function(_m) { return frac(max(0, time + 2.4 - _m.late) / (_m.big ? 3.1 : 2.9)); };
    static scene = function() {};
    static draw = function()
    {
        if (!coins)
        {
            draw_clear(#16213c);
            var _s = 178;
            for (var _i = 0; _i < array_length(faces); _i++)
            {
                var _f = faces[_i], _x = _i mod 7, _y = _i div 7, _pop = dsin(_f.pop * 180), _k = _s * (0.96 + 0.16 * _pop), _up = 6 * dsin(time * 170 + _x * 40 + _y * 70);
                _f.art.origin_x = 0.5;
                _f.art.origin_y = 0.5;
                // always the same number of pixels, so that only the face itself is made again
                _f.art.resolution = obj_va_app.sharp * _s / _k;
                vectorart_draw(_f.art, DEMO_W / 2 + (_x - 3) * 184, DEMO_H / 2 + (_y - 1.5) * 180 + _up, _k, _k, 7 * _pop * (_x mod 2 == 0 ? 1 : -1));
            }
            return;
        }
        draw_rectangle_color(0, 0, DEMO_W, DEMO_H, #31216e, #5a2a86, #e0607a, #8a3a8e, false);
        for (var _i = 0; _i < array_length(money); _i++)
        {
            var _m = money[_i], _t = flight(_m), _round = floor(max(0, time + 2.4 - _m.late) / (_m.big ? 3.1 : 2.9));
            if (time + 2.4 < _m.late) continue;
            var _x = _m.big ? 640 : 90 + ((_i * 463 + _round * 331) mod 1100), _top = _m.big ? 330 : 110 + (_i * 97 + _round * 53) mod 360, _up = _t < 0.5 ? 1 - sqr(1 - _t * 2) : 1, _size = _m.big ? 620 : _m.size;
            if (_t > 0.5 + 1 / (_m.big ? 3.1 : 2.9)) continue;
            _m.art.origin_x = 0.5;
            _m.art.origin_y = 0.5;
            _m.art.resolution = obj_va_app.sharp;
            vectorart_draw(_m.art, _x, lerp(DEMO_H + _size * 0.5, _top, _up), _size, _size);
        }
    };
    static clean = function()
    {
        for (var _i = 0; _i < array_length(faces); _i++) vectorart_free(faces[_i].art);
        for (var _i = 0; _i < array_length(money); _i++) vectorart_free(money[_i].art);
    };
}

// ------------------------------------------------------------------------------------------------------------------- film clips

/// GMVECTOR_SHOW=<clip>[-<keep one picture in N>]: 60 pictures a second in the folder vectorart_clip in the save folder (raw RGBA,
/// 1920 x 1080; with -N PNG), and at the end a file "done". Clips: dive, beside, pencils, hours, faces, coins, deeper
function DemoReel(_text) constructor
{
    var _p = string_split(_text, "-");
    name = _p[0];
    every = array_length(_p) > 1 ? real(_p[1]) : 0;
    nr = 0;
    canvas = -1;
    var _all = { dive: 600, beside: 540, pencils: 570, hours: 600, faces: 480, coins: 480, deeper: 540 };
    length = _all[$ name] ?? 60;
    if (directory_exists("vectorart_clip")) directory_destroy("vectorart_clip");
    directory_create("vectorart_clip");
    static open = function()
    {
        var _page;
        switch (name)
        {
            case "pencils": return new DemoPenPage(false);
            case "hours": return new DemoHoursPage();
            case "faces": case "coins": return new DemoCrowdPage(name == "coins");
        }
        _page = new DemoZoomPage();
        _page.beside = name == "beside";
        _page.way = name == "dive" ? 0.20 : (name == "beside" ? 2.16 : 2.55);
        _page.pace = name == "beside" ? 11 : 5.2;
        return _page;
    };
    static keep = function(_page)
    {
        var _name = "vectorart_clip/" + string_replace_all(string_format(nr, 4, 0), " ", "0");
        nr++;
        if (!surface_exists(canvas)) canvas = surface_create(1920, 1080);
        surface_set_target(canvas);
        draw_clear(c_black);
        matrix_set(matrix_world, matrix_build(0, 0, 0, 0, 0, 0, 1.5, 1.5, 1));
        _page.draw();
        matrix_set(matrix_world, matrix_build_identity());
        surface_reset_target();
        if (every == 0)
        {
            var _b = buffer_create(1920 * 1080 * 4, buffer_fixed, 1);
            buffer_get_surface(_b, canvas, 0);
            buffer_save(_b, _name + ".raw");
            buffer_delete(_b);
        }
        else if ((nr - 1) mod every == 0) surface_save(canvas, _name + ".png");
        if (nr < length) return;
        var _e = buffer_create(4, buffer_fixed, 1);
        buffer_write(_e, buffer_u32, nr);
        buffer_save(_e, "vectorart_clip/done");
        buffer_delete(_e);
        show_debug_message("clip done");
        game_end();
    };
}
