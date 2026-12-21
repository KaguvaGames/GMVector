/// @desc Texts and buttons
if (page != undefined)
{
    page.draw();
    if (page != undefined)
    {
        demo_text(DEMO_W / 2, 14, page.title, DEMO_TEXT, 30, fa_center);
        if (demo_button(12, 8, 210, 50, "< Back to menu")) open_page("menu");
    }
    exit;
}
demo_text(DEMO_W / 2, 26, "GMVector", c_white, 64, fa_center);
demo_text(DEMO_W / 2, 124, "SVG pictures, Lottie animations and your own shapes, sharp at every size", DEMO_SOFT, 26, fa_center);
var _cards = [
    ["sharp", "Sharp", "One SVG, from small to big,\nbeside a stretched sprite"],
    ["lottie", "Lottie", "Markers, slots, themes,\nand three ways to play"],
    ["touch", "Touch", "Elements under the mouse,\nand other colours"],
    ["shapes", "Shapes", "Paths, gradients, texts,\nclips and shadows"],
    ["speed", "Speed", "Measured on this computer:\nwhat a picture costs, by size"],
    ["tests", "Self-test", "Every function, wrong input\nand damaged files"]];
var _go = "";
for (var _i = 0; _i < 6; _i++)
{
    var _x = 70 + (_i mod 2) * 580, _y = 186 + (_i div 2) * 156;
    var _over = demo_mouse_in(_x, _y, 560, 142);
    demo_round(_x, _y, 560, 142, _over ? #2c3a55 : DEMO_PANEL, 24);
    demo_round(_x, _y + 22, 8, 98, [DEMO_COOL, DEMO_HOT, DEMO_GOOD, #c39bff, #f3e36b, DEMO_SOFT][_i], 6);
    demo_text(_x + 32, _y + 12, _cards[_i][1], c_white, 36);
    demo_text(_x + 32, _y + 62, _cards[_i][2], DEMO_SOFT, 24);
    if (_over && mouse_check_button_pressed(mb_left) && !autotest) _go = _cards[_i][0];
}
var _ready = vectorart_is_ready();
demo_text(DEMO_W / 2, 668, _ready ? $"{vectorart_get_version()} with {vectorart_library_version()}" : "One moment...", DEMO_SOFT, 20, fa_center);
if (_go != "" && _ready) open_page(_go);
