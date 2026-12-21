// The pages of the demo. Each has a title, step, draw and clean; done says when the autotest may take its picture.

/// One SVG at every size, beside the same picture as a sprite that is stretched
function DemoSharpPage() constructor
{
    title = "Sharp at every size";
    done = false;
    art = vectorart_load("vectorart_demo/rocket.svg");
    sprite = vectorart_to_sprite(art, 96, 96);
    zoom = 1;
    hidden = [false, false, false];
    time = 0;
    static step = function(_seconds)
    {
        time += _seconds;
        done = time > 0.5;
        // the flame flickers and the rocket shakes: elements of the file that the game moves
        vectorart_element_transform(art, "flame", 0, 0, 0, 1, 1 + 0.12 * sin(time * 20), 200, 292);
        vectorart_element_transform(art, "rocket", random_range(-1, 1), random_range(-1, 1));
    };
    static scene = function() {};
    static draw = function()
    {
        demo_board(24, 72, 610, 520);
        demo_board(646, 72, 610, 520);
        var _s = 440 * zoom;
        vectorart_draw(art, 329 - _s / 2, 312 - _s / 2, _s, _s);
        gpu_push_state();
        gpu_set_tex_filter(true);
        draw_sprite_ext(sprite, 0, 951 - _s / 2, 312 - _s / 2, _s / 96, _s / 96, 0, c_white, 1);
        gpu_pop_state();
        demo_text(329, 548, $"GMVector: {string_format(vectorart_get_milliseconds(art), 1, 2)} ms for {round(_s)} x {round(_s)} pixels", DEMO_GOOD, 24, fa_center);
        demo_text(951, 548, "A sprite of 96 x 96 pixels", DEMO_BAD, 24, fa_center);
        zoom = demo_slider("zoom", 60, 606, 400, "Size", zoom, 0.1, 1);
        var _names = ["stars", "orbit", "window"];
        for (var _i = 0; _i < 3; _i++)
        {
            if (!demo_button(520 + _i * 240, 612, 226, 48, (hidden[_i] ? "Show " : "Hide ") + _names[_i], !hidden[_i])) continue;
            hidden[_i] = !hidden[_i];
            vectorart_element_visible(art, _names[_i], !hidden[_i]);
        }
        demo_text(DEMO_W / 2, 676, "rocket.svg is 3 KB. The game moves its elements \"rocket\" and \"flame\" by their names", DEMO_SOFT, 22, fa_center);
    };
    static clean = function()
    {
        vectorart_free(art);
        sprite_delete(sprite);
    };
}

/// Lottie: playing, markers, slots, themes
function DemoLottiePage() constructor
{
    title = "Lottie animations";
    done = false;
    coin = vectorart_load("vectorart_demo/coin.json");
    face = vectorart_load("vectorart_demo/faces.lottie");
    rings = vectorart_load("vectorart_demo/loader.json");
    gold = 0;
    look = 0;
    way = 1;
    rate = 1;
    collected = 0;
    time = 0;
    vectorart_play_marker(coin, "turn", VectorArtLoop.Loop);
    vectorart_play(face);
    vectorart_play(rings);
    static step = function(_seconds)
    {
        time += _seconds;
        done = time > 0.7;
        coin.rate = rate;
        face.rate = rate;
        rings.rate = rate;
        vectorart_update(coin, _seconds);
        vectorart_update(face, _seconds);
        vectorart_update(rings, _seconds);
    };
    static scene = function() {};
    static draw = function()
    {
        for (var _i = 0; _i < 3; _i++) demo_board(24 + _i * 414, 72, 404, 500);
        vectorart_draw_fit(coin, 66, 84, 320, 320);
        vectorart_draw_fit(face, 480, 84, 320, 320);
        vectorart_draw_fit(rings, 894, 84, 320, 320);
        demo_text(226, 408, $"coin.json, frame {floor(coin.frame)} of {coin.frames}", DEMO_SOFT, 20, fa_center);
        demo_text(640, 408, $"faces.lottie, frame {floor(face.frame)} of {face.frames}", DEMO_SOFT, 20, fa_center);
        demo_text(1054, 408, $"loader.json, frame {floor(rings.frame)} of {rings.frames}", DEMO_SOFT, 20, fa_center);
        // markers and slots
        if (demo_button(44, 446, 176, 48, "Collect it"))
        {
            collected += 100;
            vectorart_slot_text(coin, "word", $"+{collected}");
            vectorart_play_marker(coin, "sparks");
            coin.on_finish = function(_art) { vectorart_play_marker(_art, "turn", VectorArtLoop.Loop); };
        }
        if (demo_button(232, 446, 176, 48, "Other metal"))
        {
            gold = (gold + 1) mod 4;
            vectorart_slot_colour(coin, "gold", [c_white, #c8d2e0, #d98850, #6fd6c0][gold]);
            if (gold == 0) vectorart_slots_reset(coin);
        }
        demo_text(226, 512, "its markers \"turn\" and \"sparks\",\nits slots \"gold\" and \"word\"", DEMO_SOFT, 18, fa_center);
        var _look = demo_choice(458, 446, 364, ["Plain", "Frog", "Night"], look);
        if (_look != look)
        {
            look = _look;
            vectorart_theme(face, ["", "frog", "night"][look]);
        }
        demo_text(640, 512, "its themes; happy.json, sad.json\nand a picture are in one file", DEMO_SOFT, 18, fa_center);
        var _way = demo_choice(872, 446, 364, ["Once", "Loop", "To and fro"], way);
        if (_way != way || (way == 0 && !rings.playing && demo_mouse_in(872, 446, 120, 48) && mouse_check_button_pressed(mb_left)))
        {
            way = _way;
            vectorart_play(rings, way);
        }
        demo_text(1054, 512, "trimmed lines, a repeater\nand an expression that turns it", DEMO_SOFT, 18, fa_center);
        rate = demo_slider("rate", 440, 596, 400, "Speed", rate, -2, 3);
        demo_text(DEMO_W / 2, 676, "Pictures are made in the background, on a thread of their own", DEMO_SOFT, 22, fa_center);
    };
    static clean = function()
    {
        vectorart_free(coin);
        vectorart_free(face);
        vectorart_free(rings);
    };
}

/// Which element is under the mouse, and other colours
function DemoTouchPage(_auto) constructor
{
    title = "Touch and recolour";
    done = false;
    art = vectorart_load("vectorart_demo/badge.svg");
    parts = ["star", "medal", "leaves", "lines", "card"];
    texts = ["the star", "the medal", "the leaves", "the lines", "the card"];
    now = -1;
    team = 0;
    auto = _auto;
    time = 0;
    static step = function(_seconds)
    {
        time += _seconds;
        done = time > 0.5;
    };
    static scene = function() {};
    static draw = function()
    {
        demo_board(24, 72, 1232, 510);
        vectorart_draw_fit(art, 320, 84, 640, 480);
        var _x = auto ? 640 : device_mouse_x_to_gui(0), _y = auto ? 320 : device_mouse_y_to_gui(0), _over = -1;
        if (vectorart_hit(art, _x, _y))
        {
            for (var _i = 0; _i < array_length(parts) && _over < 0; _i++) if (vectorart_element_hit(art, parts[_i], _x, _y)) _over = _i;
        }
        if (_over != now)
        {
            if (now >= 0) vectorart_element_reset(art, parts[now]);
            now = _over;
            if (now >= 0) vectorart_element_stroke(art, parts[now], c_white, 7);
        }
        demo_text(48, 92, now < 0 ? "Move over the badge" : $"This is {texts[now]}", now < 0 ? DEMO_SOFT : DEMO_HOT, 28);
        var _team = demo_choice(320, 604, 640, ["As it is", "Red team", "Green team", "Night"], team, 22);
        if (_team != team)
        {
            team = _team;
            // from, to, from, to...
            vectorart_recolour(art, [[], [ #25406e, #8c1f36, #3f9c4f, #ffb454], [ #25406e, #1f6b45, #3f9c4f, #d8f07a, #ffd257, c_white],
                [ #25406e, #14122e, #3f9c4f, #6a5acd, #ffc83c, #b9a7ff, #fff0a0, #ece6ff, #c07800, #5a48b0]][team]);
        }
        demo_text(DEMO_W / 2, 676, "badge.svg: the game asks for elements by their ids, and swaps colours, in gradients too", DEMO_SOFT, 22, fa_center);
    };
    static clean = function() { vectorart_free(art); };
}

/// Shapes that the game makes itself
function DemoShapesPage() constructor
{
    title = "Your own shapes";
    done = false;
    time = 0;
    amount = 0.7;
    points = 5;
    dial = vectorart_create(300, 300);
    art = vectorart_create(300, 300);
    word = vectorart_create(520, 150);

    // a dial: its line is only drawn as far as trim_end says
    var _back = new VectorArtStyle(undefined, #2d3850, 26);
    _back.cap = VectorArtCap.Round;
    var _arc = new VectorArtPath().arc(150, 160, 112, 112, 225, -270);
    vectorart_shape_add(dial, _arc, _back);
    line = new VectorArtStyle(undefined, vectorart_gradient_linear(40, 0, 260, 0, [[0, #7bdc9a], [0.6, #ffb454], [1, #ff5a5a]]), 26);
    line.cap = VectorArtCap.Round;
    dial_line = vectorart_shape_add(dial, _arc, line);
    dial_text = vectorart_text_add(dial, "70", 150, 165, new VectorArtStyle(c_white), { size: 78, halign: fa_center, valign: fa_middle });
    var _ticks = new VectorArtStyle(undefined, DEMO_SOFT, 4);
    _ticks.dash = [3, 27.6];
    vectorart_shape_add(dial, new VectorArtPath().arc(150, 160, 86, 86, 225, -270), _ticks);

    // a star with a shadow, in a group that turns
    group = vectorart_group_add(art);
    look = new VectorArtStyle(vectorart_gradient_radial(150, 130, 130, [[0, #fff3a0], [1, #ff8a30]]), #7a3a00, 8);
    look.corners = VectorArtJoin.Round;
    star = vectorart_shape_add(art, new VectorArtPath().star(150, 150, 5, 110, 52), look, group);
    vectorart_group_shadow(art, group, c_black, 0.6, 6, 10, 6);

    // letters with a gradient, cut by a wave
    var _s = new VectorArtStyle(#1d5c86, #5cc8ff, 3);
    vectorart_text_add(word, "VECTOR", 260, 75, _s, { size: 120, halign: fa_center, valign: fa_middle });
    wave = vectorart_text_add(word, "VECTOR", 260, 75, new VectorArtStyle(vectorart_gradient_linear(0, 20, 0, 130, [[0, #d8f4ff], [1, #5cc8ff]])), { size: 120, halign: fa_center, valign: fa_middle });
    water = new VectorArtPath();

    static step = function(_seconds)
    {
        time += _seconds;
        done = time > 0.5;
        line.trim_end = max(amount, 0.001);
        vectorart_shape_set_style(dial, dial_line, line);
        vectorart_text_set(dial, dial_text, string(round(amount * 100)));
        vectorart_element_transform(art, group, 0, 0, sin(time) * 20, 1, 1, 150, 150);
        water.clear().move_to(0, 150);
        for (var _i = 0; _i <= 20; _i++) water.line_to(_i * 26, 80 - (amount - 0.5) * 110 + 9 * sin(time * 3 + _i * 0.7));
        water.line_to(520, 150).close();
        vectorart_clip(word, wave, water);
    };
    static scene = function() {};
    static draw = function()
    {
        demo_board(24, 72, 404, 400);
        demo_board(438, 72, 404, 400);
        demo_board(852, 72, 404, 400);
        vectorart_draw_fit(dial, 44, 84, 364, 340);
        vectorart_draw_fit(art, 458, 84, 364, 340);
        vectorart_draw_fit(word, 866, 164, 376, 200);
        demo_text(226, 432, "an arc, trimmed; dashes; a text", DEMO_SOFT, 20, fa_center);
        demo_text(640, 432, "a gradient, a shadow", DEMO_SOFT, 20, fa_center);
        demo_text(1054, 432, "letters, cut by a path", DEMO_SOFT, 20, fa_center);
        amount = demo_slider("amount", 60, 500, 500, "Amount", amount, 0, 1);
        var _points = round(demo_slider("points", 700, 500, 500, "Points", points, 3, 12, 0));
        if (_points != points)
        {
            points = _points;
            vectorart_shape_set_path(art, star, new VectorArtPath().star(150, 150, points, 110, 52));
        }
        demo_text(DEMO_W / 2, 590, "star = vectorart_shape_add(art, new VectorArtPath().star(150, 150, 5, 110, 52), style, group);", DEMO_TEXT, 22, fa_center);
        demo_text(DEMO_W / 2, 624, "vectorart_element_transform(art, group, 0, 0, sin(time) * 20);", DEMO_TEXT, 22, fa_center);
        demo_text(DEMO_W / 2, 676, "What is added stays, and is only drawn again when something changes", DEMO_SOFT, 22, fa_center);
    };
    static clean = function()
    {
        vectorart_free(dial);
        vectorart_free(art);
        vectorart_free(word);
    };
}

/// What it costs, by size
function DemoSpeedPage(_rounds) constructor
{
    title = "Speed";
    done = false;
    rounds = _rounds;
    sizes = [64, 128, 256, 512, 1024];
    files = ["rocket.svg", "coin.json", "loader.json"];
    rows = [];
    log = [];
    still = "";
    at = 0;
    round_now = 0;
    art = undefined;
    sums = [0, 0];
    static step = function(_seconds) {};
    static scene = function()
    {
        if (done) return;
        var _all = array_length(files) * array_length(sizes);
        if (at >= _all)
        {
            compare();
            done = true;
            return;
        }
        var _file = files[at div array_length(sizes)], _size = sizes[at mod array_length(sizes)];
        if (art == undefined)
        {
            art = vectorart_load("vectorart_demo/" + _file);
            art.background = false; // so that the whole cost is on this side of the clock
            vectorart_get_surface(art, _size, _size);
        }
        // another picture each time: another frame, or something that moves
        round_now++;
        if (art.frames > 1) art.frame = (round_now * 7.3) mod art.frames;
        else vectorart_element_transform(art, "rocket", round_now mod 5, 0);
        var _t = get_timer();
        vectorart_get_surface(art, _size, _size);
        _t = (get_timer() - _t) / 1000;
        if (round_now == 1) return; // the first one makes the surface
        sums[0] += vectorart_get_milliseconds(art);
        sums[1] += _t;
        if (round_now <= rounds) return;
        array_push(rows, [_file, _size, sums[0] / rounds, max(0, sums[1] - sums[0]) / rounds]);
        array_push(log, $"speed: {_file} at {_size} x {_size}: {string_format(sums[0] / rounds, 1, 3)} ms to make, {string_format(max(0, sums[1] - sums[0]) / rounds, 1, 3)} ms to hand over");
        show_debug_message("GMV: " + array_last(log));
        vectorart_free(art);
        art = undefined;
        round_now = 0;
        sums = [0, 0];
        at++;
    };
    /// A picture that stands still, beside a sprite
    static compare = function()
    {
        var _art = vectorart_load("vectorart_demo/coin.json"), _sprite = vectorart_to_sprite(_art, 64, 64), _s = surface_create(256, 256);
        surface_set_target(_s);
        draw_clear_alpha(c_black, 0);
        vectorart_draw(_art, 0, 0, 64, 64);
        var _a = get_timer();
        repeat (1000) vectorart_draw(_art, 10, 10, 64, 64);
        var _b = get_timer();
        repeat (1000) draw_sprite(_sprite, 0, 10, 10);
        var _c = get_timer();
        surface_reset_target();
        surface_free(_s);
        still = $"Standing still, each time it is drawn: {string_format((_b - _a) / 1000, 1, 2)} microseconds; a sprite: {string_format((_c - _b) / 1000, 1, 2)}";
        array_push(log, "speed: " + still);
        show_debug_message("GMV: " + array_last(log));
        sprite_delete(_sprite);
        vectorart_free(_art);
    };
    static draw = function()
    {
        demo_board(24, 72, 1232, 510);
        demo_text(60, 92, "Milliseconds for a new picture: made in the background + handed to the graphics card in Draw", DEMO_TEXT, 26);
        for (var _i = 0; _i < array_length(sizes); _i++) demo_text(490 + _i * 170, 150, $"{sizes[_i]} x {sizes[_i]}", DEMO_SOFT, 24, fa_center);
        for (var _k = 0; _k < array_length(files); _k++) demo_text(60, 210 + _k * 90, files[_k], DEMO_TEXT, 30);
        for (var _r = 0; _r < array_length(rows); _r++)
        {
            var _x = 490 + (_r mod array_length(sizes)) * 170, _y = 206 + (_r div array_length(sizes)) * 90, _ms = rows[_r][2];
            demo_text(_x, _y, string_format(_ms, 1, 2), _ms < 1 ? DEMO_GOOD : (_ms < 4 ? DEMO_HOT : DEMO_BAD), 32, fa_center);
            demo_text(_x, _y + 40, $"+ {string_format(rows[_r][3], 1, 2)}", DEMO_SOFT, 22, fa_center);
        }
        demo_text(60, 490, still, DEMO_TEXT, 24);
        demo_text(60, 530, "Many copies at once, or always the same size: make a sprite with vectorart_to_sprite", DEMO_SOFT, 24);
        demo_text(DEMO_W / 2, 640, done ? "Measured on this device" : "Measuring...", DEMO_SOFT, 26, fa_center);
    };
    static clean = function() { vectorart_free(art); };
}

function DemoTestsPage() constructor
{
    title = "Self-test";
    if (!variable_global_exists("va_state") || global.va_state.done) va_tests_start();
    static step = function(_seconds) {};
    static scene = function() { va_tests_step(); }; // some parts draw
    static draw = function()
    {
        var _t = global.va_state, _n = array_length(_t.lines), _first = max(0, _n - 25);
        demo_round(24, 72, 1232, 590, DEMO_PANEL, 18);
        draw_set_font(fnt_va_mono);
        for (var _i = _first; _i < _n; _i++)
        {
            var _bad = string_pos("FAILED", _t.lines[_i]) > 0, _c = _bad ? DEMO_BAD : (string_char_at(_t.lines[_i], 1) == " " ? DEMO_SOFT : DEMO_TEXT);
            draw_text_transformed_color(44, 80 + (_i - _first) * 23, string_copy(_t.lines[_i], 1, 120), 0.7, 0.7, 0, _c, _c, _c, _c, 1);
        }
        demo_text(DEMO_W / 2, 670, _t.done ? (_t.failed == 0 ? $"All {_t.passed} checks passed" : $"{_t.failed} of {_t.passed + _t.failed} checks failed") : $"{_t.part}... {_t.passed} checks passed so far", _t.failed > 0 ? DEMO_BAD : (_t.done ? DEMO_GOOD : DEMO_SOFT), 28, fa_center);
    };
    static clean = function() {};
}
