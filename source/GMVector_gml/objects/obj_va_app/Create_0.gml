/// The demo's controller: the menu, one page at a time, and the autotest
page = undefined;
fonts = false;
page_w = 0;
page_h = 0;
draw_set_circle_precision(24);
display_set_gui_size(DEMO_W, DEMO_H);
if (os_browser == browser_not_a_browser && os_type != os_android && os_type != os_ios) window_set_size(DEMO_W, DEMO_H);

// Unattended run: GMVECTOR_AUTOTEST=1, the argument -autotest, or ?autotest=1 in a browser. Tests, then pictures of every
// page, then the log file, and the game ends. GMVECTOR_SPEED=1 or ?speed=1: only the speed page, with more rounds
var _desktop = os_browser == browser_not_a_browser;
autotest = DEMO_AUTOTEST || (_desktop && environment_get_variable("GMVECTOR_AUTOTEST") != "");
speed = _desktop && environment_get_variable("GMVECTOR_SPEED") != "";
for (var _i = 0; _i <= parameter_count(); _i++)
{
    if (string_pos("autotest", parameter_string(_i)) > 0) autotest = true;
    if (string_pos("speed", parameter_string(_i)) > 0) speed = true;
}
// GMVECTOR_SHOW=1: writes the film of the endless zoom, 30 pictures a second, to the folder show in the save folder
var _show = _desktop ? environment_get_variable("GMVECTOR_SHOW") : "";
film = _show == "1" ? 0 : -1;
// GMVECTOR_SHOW=<clip>: one of the clips of DemoReel
reel = _show != "" && _show != "1" ? new DemoReel(_show) : undefined;
sharp = reel != undefined ? 1.5 : 1;     // pixels of the picture for each of the 1280 x 720 units
if (film == 0)
{
    if (directory_exists("show")) directory_destroy("show");
    directory_create("show");
}
if (speed) autotest = true;
order = speed ? ["speed"] : ["tests", "zoom", "sharp", "pencils", "hours", "crowd", "lottie", "touch", "shapes", "menu", "speed"];
speed_log = [];
turn = -1;
frames = 0;
shot = "";

open_page = function(_name)
{
    if (page != undefined) page.clean();
    page = undefined;
    switch (_name)
    {
        case "zoom": page = new DemoZoomPage(); break;
        case "pencils": page = new DemoPenPage(autotest); break;
        case "hours": page = new DemoHoursPage(); break;
        case "crowd": page = new DemoCrowdPage(false); break;
        case "sharp": page = new DemoSharpPage(); break;
        case "lottie": page = new DemoLottiePage(); break;
        case "touch": page = new DemoTouchPage(autotest); break;
        case "shapes": page = new DemoShapesPage(); break;
        case "speed": page = new DemoSpeedPage(speed ? 60 : (autotest ? 3 : 15)); break;
        case "tests": page = new DemoTestsPage(); break;
    }
};

if (autotest) exception_unhandled_handler(function(_e)
{
    show_debug_message($"GMV: exception {_e.longMessage}");
    if (os_browser == browser_not_a_browser)
    {
        var _f = file_text_open_write("gmvector_autotest_log.txt");
        if (variable_global_exists("va_state")) for (var _i = 0; _i < array_length(global.va_state.lines); _i++) file_text_write_string(_f, global.va_state.lines[_i] + "\n");
        file_text_write_string(_f, $"{_e.longMessage}\nRESULT=FAIL\n");
        file_text_close(_f);
    }
    return 1;
});
