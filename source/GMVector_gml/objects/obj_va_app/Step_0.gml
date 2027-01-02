/// @desc The page, and the autotest
if (os_browser != browser_not_a_browser && (page_w != browser_width || page_h != browser_height))
{
    // as large as the page allows
    page_w = browser_width;
    page_h = browser_height;
    var _scale = min(page_w / DEMO_W, page_h / DEMO_H);
    window_set_size(floor(DEMO_W * _scale), floor(DEMO_H * _scale));
    window_center();
}
if (!vectorart_is_ready()) exit; // browsers: for a moment after the start
if (!fonts)
{
    fonts = true;
    vectorart_font_add("NotoSans", "vectorart_demo/notosans.ttf");
    if (reel != undefined) page = reel.open();
    else if (!autotest) open_page("zoom");       // the demo starts with it
}
if (reel != undefined)
{
    page.step(1 / 60);
    exit;
}
if (page != undefined) page.step(film >= 0 ? 1 / 30 : min(delta_time / 1000000, 0.1));
if (!autotest)
{
    if (page != undefined && keyboard_check_pressed(vk_escape)) open_page("menu");
    exit;
}

// the autotest: each page for a while, and a picture of it
frames++;
if (turn < 0)
{
    if (frames < 30) exit; // let the window appear
    turn = 0;
    frames = 0;
    open_page(order[0]);
    exit;
}
var _name = order[turn];
if ((_name == "tests" && !global.va_state.done) || (_name != "tests" && _name != "menu" && !page.done))
{
    frames = 0;
    exit;
}
if (_name == "speed" && frames == 1) speed_log = page.log;
if (_name == "zoom" && frames == 1) page.way = 0.47;
if (frames == 10) shot = _name;
if (frames < (os_browser == browser_not_a_browser ? 13 : 60)) exit; // in a browser the picture is taken from outside, a little later
frames = 0;
turn++;
if (turn < array_length(order))
{
    open_page(order[turn]);
    exit;
}
if (speed) global.va_state = { passed: VA_CHECKS, failed: 0, lines: [] };
var _t = global.va_state;
// the exact number, so that a run that leaves something out is no PASS
var _result = _t.failed == 0 && _t.passed == VA_CHECKS ? "PASS" : "FAIL";
var _text = $"{vectorart_get_version()}, on os {os_type}, browser {os_browser}\n";
for (var _i = 0; _i < array_length(_t.lines); _i++) _text += _t.lines[_i] + "\n";
for (var _i = 0; _i < array_length(speed_log); _i++) _text += speed_log[_i] + "\n";
_text += speed ? "speed only\n" : $"{_t.passed} passed, {_t.failed} failed\nRESULT={_result}\n";
show_debug_message($"GMV: {_t.passed} passed, {_t.failed} failed RESULT={_result}");
open_page("menu");
autotest = false;
if (os_browser == browser_not_a_browser)
{
    var _f = file_text_open_write("gmvector_autotest_log.txt");
    file_text_write_string(_f, _text);
    file_text_close(_f);
    if (os_type == os_android) open_page("lottie"); // the emulator's script takes a picture of it
    else if (os_type != os_ios) game_end(); // an iPhone app does not end itself: the log is in the file
}
