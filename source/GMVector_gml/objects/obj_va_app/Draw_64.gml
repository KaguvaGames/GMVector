/// @desc Texts and buttons
if (reel != undefined)
{
    if (page != undefined) reel.keep(page);
    exit;
}
if (page != undefined)
{
    page.draw();
    if (film >= 0)
    {
        screen_save("show/" + string_replace_all(string_format(film, 4, 0), " ", "0") + ".png");
        if (++film >= 660) game_end();      // 22 seconds: once around
        exit;
    }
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
    ["zoom", "Endless zoom", "Four posters, one inside the other: 2 560 000 times closer"],
    ["pencils", "Pencils", "Lines that draw themselves,\nand colour that flows over them"],
    ["hours", "Other colours", "One file by day, in the evening,\nat night and in winter"],
    ["crowd", "A crowd", "28 faces with themes,\nand coins with sparks"],
    ["sharp", "Sharp", "One SVG, from small to big,\nbeside a stretched sprite"],
    ["lottie", "Lottie", "Markers, slots, themes,\nand three ways to play"],
    ["touch", "Touch", "Elements under the mouse,\nand other colours"],
    ["shapes", "Shapes", "Paths, gradients, texts,\nclips and shadows"],
    ["speed", "Speed", "Measured on this computer:\nwhat a picture costs, by size"],
    ["tests", "Self-test", "Every function, wrong input\nand damaged files"]];
var _go = "";
for (var _i = 0; _i < 10; _i++)
{
    var _x = _i == 0 ? 70 : 70 + ((_i - 1) mod 3) * 387, _y = _i == 0 ? 174 : 278 + ((_i - 1) div 3) * 130, _w = _i == 0 ? 1140 : 366, _h = _i == 0 ? 92 : 118;
    var _over = demo_mouse_in(_x, _y, _w, _h);
    demo_round(_x, _y, _w, _h, _over ? #2c3a55 : DEMO_PANEL, 24);
    demo_round(_x, _y + 14, 8, _h - 28, [DEMO_WARM, #ff9ab0, #8fb4ff, #ffe07a, DEMO_COOL, DEMO_HOT, DEMO_GOOD, #c39bff, #f3e36b, DEMO_SOFT][_i], 6);
    demo_text(_x + 32, _y + 4, _cards[_i][1], c_white, 32);
    demo_text(_x + 32, _y + 46, _cards[_i][2], DEMO_SOFT, _i == 0 ? 22 : 20);
    if (_over && mouse_check_button_pressed(mb_left) && !autotest) _go = _cards[_i][0];
}
var _ready = vectorart_is_ready();
demo_text(DEMO_W / 2, 668, _ready ? $"{vectorart_get_version()} with {vectorart_library_version()}" : "One moment...", DEMO_SOFT, 20, fa_center);
if (_go != "" && _ready) open_page(_go);
