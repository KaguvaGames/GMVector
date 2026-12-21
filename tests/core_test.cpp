// Tests of src/core without GameMaker. core_test <samples folder> [output folder for pictures]
#include "art.h"
#include "json.h"

#include <chrono>
#include <cmath>
#include <cstdio>
#include <cstring>
#include <fstream>
#include <iterator>

using namespace gmvector;

static int passed = 0, failed = 0;
#define CHECK(x) ((x) ? void(++passed) : void((++failed, std::printf("FAILED line %d: %s   [%s]\n", __LINE__, #x, fail.message.c_str()))))

static std::string slurp(const std::string& p)
{
    std::ifstream f(p, std::ios::binary);
    return {std::istreambuf_iterator<char>(f), {}};
}
static std::unique_ptr<Art> loadText(const std::string& s, Fail& f, const std::string& a = "", bool ex = true)
{
    f = {};
    return Art::load(reinterpret_cast<const unsigned char*>(s.data()), s.size(), a, ex, f);
}
static std::uint32_t at(const Art& a, double x, double y)
{
    const int px = static_cast<int>(x * a.pixelWidth() / a.width), py = static_cast<int>(y * a.pixelHeight() / a.height);
    return a.pixels()[static_cast<std::size_t>(py * a.pixelWidth() + px)];
}
static bool like(std::uint32_t p, int r, int g, int b, int a, int t = 6)
{
    return std::abs(static_cast<int>(p & 255) - r) <= t && std::abs(static_cast<int>((p >> 8) & 255) - g) <= t && std::abs(static_cast<int>((p >> 16) & 255) - b) <= t &&
           std::abs(static_cast<int>(p >> 24) - a) <= t;
}
// Equal but for the last bit of a few pixels at the edges of what was drawn again
static bool same(const std::vector<std::uint32_t>& a, const std::vector<std::uint32_t>& b, int line)
{
    if (a.size() != b.size())
        return false;
    std::size_t n = 0;
    int worst = 0;
    for (std::size_t i = 0; i < a.size(); ++i)
        if (a[i] != b[i])
        {
            ++n;
            for (int k = 0; k < 32; k += 8)
                worst = std::max(worst, std::abs(static_cast<int>((a[i] >> k) & 255) - static_cast<int>((b[i] >> k) & 255)));
        }
    if (n)
        std::printf("  line %d: %zu of %zu pixels differ, at most by %d\n", line, n, a.size(), worst);
    return worst <= 1;
}
#define SAME(x, y) same(x, y, __LINE__)
static std::string out;
static void save(const Art& a, const std::string& name)
{
    if (out.empty())
        return;
    std::ofstream f(out + "/" + name + ".pam", std::ios::binary);
    f << "P7\nWIDTH " << a.pixelWidth() << "\nHEIGHT " << a.pixelHeight() << "\nDEPTH 4\nMAXVAL 255\nTUPLTYPE RGB_ALPHA\nENDHDR\n";
    std::vector<std::uint32_t> s(a.pixels().size());
    straighten(a.pixels().data(), s.data(), s.size());
    f.write(reinterpret_cast<const char*>(s.data()), static_cast<std::streamsize>(s.size() * 4));
}
static int element(const Art& a, const char* name)
{
    for (std::size_t i = 0; i < a.elements.size(); ++i)
        if (a.elements[i] == name)
            return static_cast<int>(i + 1);
    return 0;
}
static Style solid(std::uint8_t r, std::uint8_t g, std::uint8_t b)
{
    Style s;
    s.fill.kind = 1;
    s.fill.r = r;
    s.fill.g = g;
    s.fill.b = b;
    return s;
}
static Path rect(double x, double y, double w, double h)
{
    Path p;
    Fail f;
    const double v[] = {6, x, y, w, h, 0};
    readPath(v, 6, p, f);
    return p;
}

int main(int argc, char** argv)
{
    const std::string dir = argc > 1 ? argv[1] : ".";
    if (argc > 2)
        out = argv[2];
    std::setvbuf(stdout, nullptr, _IONBF, 0);
    start();
    Fail fail;
    bool changed = false, hit = false;
    Box box;

    { // JSON
        Json j;
        std::string e;
        const std::string t = R"({"a":[1,-2.5e2,{"b":"x\u00e9\ud83d\ude00\n"}],"c":true,"d":null})";
        CHECK(j.parse(t, e));
        CHECK(j.number(j.next(j.first(j.get(0, "a")))) == -250);
        CHECK(j.string(j.get(j.next(j.next(j.first(j.get(0, "a")))), "b")) == "x\xc3\xa9\xf0\x9f\x98\x80\n");
        CHECK(j.truth(j.get(0, "c")));
        for (const char* bad : {"", "{", "[1,]", "{\"a\"}", "{\"a\":1,}", "nul", "[1 2]", "\"\\u12\"", "[1]x", "-", "{\"a\":1e999}"})
            CHECK(!j.parse(bad, e));
        CHECK(!j.parse(std::string(300, '['), e));
    }
    { // SVG
        auto a = loadText(slurp(dir + "/rocket.svg"), fail);
        CHECK(a);
        CHECK(a->width == 400 && a->height == 400 && a->frames == 1);
        CHECK(element(*a, "window") && element(*a, "rocket") && element(*a, "sky"));
        CHECK(a->render(800, 800, 0, changed, fail) && changed);
        save(*a, "rocket");
        CHECK(like(at(*a, 2, 2), 0, 0, 0, 0));
        CHECK(a->render(800, 800, 0, changed, fail) && !changed);
        const auto before = a->pixels();

        CHECK(a->elementBox(element(*a, "sky"), box, fail));
        CHECK(std::fabs(box.x - 10) < 1 && std::fabs(box.w - 380) < 2);
        CHECK(a->elementHit(element(*a, "sky"), 200, 30, true, hit, fail) && hit);
        CHECK(a->elementHit(element(*a, "sky"), 4, 4, true, hit, fail) && !hit);
        CHECK(a->elementHit(element(*a, "window"), 209, 187, true, hit, fail) && hit);
        CHECK(a->elementHit(element(*a, "window"), 100, 100, true, hit, fail) && !hit);

        Change c;
        c.visible = 0;
        CHECK(a->change(element(*a, "rocket"), c, fail) && a->render(800, 800, 0, changed, fail) && changed);
        CHECK(a->pixels() != before);
        CHECK(a->elementHit(element(*a, "window"), 209, 187, true, hit, fail) && !hit);
        c = {};
        c.fill = true;
        c.fillColour[1] = 255;
        CHECK(a->change(element(*a, "rocket"), {}, fail) && a->change(element(*a, "sky"), c, fail) && a->render(800, 800, 0, changed, fail));
        save(*a, "rocket_green");
        CHECK(like(at(*a, 200, 14), 0, 255, 0, 255));
        CHECK(a->change(element(*a, "sky"), {}, fail) && a->render(800, 800, 0, changed, fail));
        CHECK(SAME(a->pixels(), before));
        // moved: the box goes along, in the picture's units, though the rocket is turned
        CHECK(a->elementBox(element(*a, "window"), box, fail));
        const double bx = box.x, by = box.y;
        c = {};
        c.moved = true;
        c.dx = 50;
        c.dy = -20;
        CHECK(a->change(element(*a, "window"), c, fail) && a->elementBox(element(*a, "window"), box, fail));
        CHECK(std::fabs(box.x - bx - 50) < 0.2 && std::fabs(box.y - by + 20) < 0.2);
        c.dx = c.dy = 0;
        c.angle = 90;
        CHECK(a->change(element(*a, "window"), c, fail) && a->elementBox(element(*a, "window"), box, fail));
        CHECK(std::fabs(box.x - bx) < 1 && std::fabs(box.y - by) < 1);
        CHECK(a->change(element(*a, "window"), {}, fail) && a->render(800, 800, 0, changed, fail) && SAME(a->pixels(), before));
        // colours: red parts blue, and back
        ColourSwap s;
        s.from[0] = 0xe8, s.from[1] = 0x42, s.from[2] = 0x5a;
        s.to[2] = 255;
        a->swapColours({s});
        CHECK(a->render(800, 800, 0, changed, fail));
        save(*a, "rocket_blue");
        CHECK(a->pixels() != before);
        a->swapColours({});
        CHECK(a->render(800, 800, 0, changed, fail) && SAME(a->pixels(), before));
        // another size and back
        CHECK(a->render(100, 50, 0, changed, fail) && a->render(800, 800, 0, changed, fail) && SAME(a->pixels(), before));
        CHECK(!a->render(0, 5, 0, changed, fail) && !a->render(9000, 5, 0, changed, fail));
        CHECK(!a->change(9999, c, fail));
    }
    {
        auto a = loadText(slurp(dir + "/badge.svg"), fail);
        CHECK(a);
        CHECK(a->render(640, 480, 0, changed, fail));
        save(*a, "badge");
    }
    { // Lottie
        auto a = loadText(slurp(dir + "/coin.json"), fail);
        CHECK(a);
        CHECK(a->frames == 90 && a->fps == 30 && a->markers.size() == 2 && a->markers[1].name == "sparks" && a->markers[1].start == 60 && a->markers[1].finish == 90);
        CHECK(a->slots.size() == 3);
        for (const int f : {0, 8, 15, 30, 76})
        {
            CHECK(a->render(300, 300, f, changed, fail) && changed);
            save(*a, "coin_" + std::to_string(f));
        }
        CHECK(a->render(300, 300, 0, changed, fail));
        const auto first = a->pixels();
        CHECK(like(at(*a, 150, 74), 0xff, 0xc8, 0x3c, 255));
        CHECK(a->slotSet("gold", slotColour(0x0000ff, 1), fail) && a->render(300, 300, 0, changed, fail) && changed);
        CHECK(like(at(*a, 150, 74), 255, 0, 0, 255));
        CHECK(a->slotSet("gold", slotColour(0xff0000, 1), fail) && a->render(300, 300, 0, changed, fail));
        CHECK(like(at(*a, 150, 74), 0, 0, 255, 255));
        CHECK(a->slotSet("spark", slotVector(200, 200), fail) && a->render(300, 300, 74, changed, fail));
        save(*a, "coin_bigsparks");
        CHECK(!a->slotSet("nothing", slotColour(0, 1), fail));
        CHECK(a->slotText("word", "HELLO \"you\"", fail));
        CHECK(!a->slotText("gold", "x", fail));
        CHECK(!a->slotsJson("[1]", fail) && !a->slotsJson("{\"gold\":{}}", fail) && !a->slotsJson("nonsense", fail));
        CHECK(a->slotsJson(R"({"gold":{"p":{"a":0,"k":[0,1,0]}}})", fail) && a->render(300, 300, 0, changed, fail));
        CHECK(like(at(*a, 150, 74), 0, 255, 0, 255));
        CHECK(a->slotsReset(fail) && a->render(300, 300, 0, changed, fail) && SAME(a->pixels(), first));
        // changes of a layer hold in every frame, and go
        Change c;
        c.visible = 0;
        CHECK(a->change(element(*a, "coin"), c, fail));
        for (const int f : {0, 10, 20, 30, 0})
            CHECK(a->render(300, 300, f, changed, fail) && (at(*a, 150, 74) >> 24) == 0);
        c = {};
        c.fill = true;
        c.fillColour[0] = 10, c.fillColour[1] = 20, c.fillColour[2] = 30;
        CHECK(a->change(element(*a, "coin"), c, fail));
        for (const int f : {0, 60, 3, 0})
            CHECK(a->render(300, 300, f, changed, fail) && like(at(*a, 150, 74), 10, 20, 30, 255));
        CHECK(a->change(element(*a, "coin"), {}, fail) && a->render(300, 300, 0, changed, fail) && SAME(a->pixels(), first));
        // swapping two colours for each other, over many frames
        ColourSwap s, t;
        const std::uint8_t gold[3] = {0xff, 0xc8, 0x3c}, edge[3] = {0xa8, 0x6a, 0};
        std::memcpy(s.from, gold, 3), std::memcpy(s.to, edge, 3), std::memcpy(t.from, edge, 3), std::memcpy(t.to, gold, 3);
        a->swapColours({s, t});
        for (const int f : {0, 5, 30, 60, 0})
            CHECK(a->render(300, 300, f, changed, fail));
        CHECK(like(at(*a, 150, 74), 0xa8, 0x6a, 0, 255));
        a->swapColours({});
        CHECK(a->render(300, 300, 0, changed, fail) && SAME(a->pixels(), first));
        CHECK(a->elementHit(element(*a, "coin"), 150, 140, true, hit, fail) && hit && a->elementHit(element(*a, "coin"), 5, 5, true, hit, fail) && !hit);
        CHECK(a->elementBox(element(*a, "coin"), box, fail) && std::fabs(box.x - 67) < 3 && std::fabs(box.w - 166) < 6);
        CHECK(!a->theme("frog", fail));
        // the same frame drawn in one go and after others
        auto b = loadText(slurp(dir + "/coin.json"), fail);
        CHECK(b && b->render(300, 300, 20, changed, fail) && a->render(300, 300, 50, changed, fail) && a->render(300, 300, 20, changed, fail) && SAME(a->pixels(), b->pixels()));
    }
    // every frame after the one before looks as if it were drawn alone
    for (const char* name : {"coin.json", "loader.json", "faces.lottie"})
    {
        auto a = loadText(slurp(dir + "/" + name), fail);
        CHECK(a);
        int wrong = 0;
        for (int f = 0; f < 60; f += 3)
        {
            auto b = loadText(slurp(dir + "/" + name), fail);
            CHECK(a->render(200, 200, f, changed, fail) && b->render(200, 200, f, changed, fail));
            wrong += SAME(a->pixels(), b->pixels()) ? 0 : 1;
        }
        CHECK(wrong == 0);
    }
    { // expressions
        auto a = loadText(slurp(dir + "/loader.json"), fail);
        auto b = loadText(slurp(dir + "/loader.json"), fail, "", false);
        CHECK(a && b);
        CHECK(a->render(240, 240, 5, changed, fail) && b->render(240, 240, 5, changed, fail) && a->pixels() != b->pixels());
        CHECK(a->render(240, 240, 30, changed, fail));
        save(*a, "loader_30");
        std::string t = slurp(dir + "/loader.json");
        const std::string from = "$bm_rt = time * 180;";
        for (const char* js : {"while(true){}", "for(;;){try{while(true){}}catch(e){}}", "function f(n){return f(n+1)} f(0);", "function g(n){return n<1?1:g(n-1)+g(n-1)} g(60);",
                               "var x=[];while(true){x.push('aaaaaaaaaaaaaaaaaaaaaaaaaaaaa'+x.length)}", "var s='a';while(true){s+=s}", "syntax error here (((",
                               "$bm_rt = undefined.foo;", "$bm_rt='text';", "/(a+)+$/.test('aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaab');"})
        {
            std::string u = t;
            u.replace(u.find(from), from.size(), js);
            const auto began = std::chrono::steady_clock::now();
            auto x = loadText(u, fail);
            CHECK(x && x->render(240, 240, 7, changed, fail) && x->render(240, 240, 8, changed, fail));
            const double ms = std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - began).count();
            CHECK(ms < 3000);
            std::printf("  script %-40.40s %.0f ms\n", js, ms);
        }
        CHECK(a->render(240, 240, 5, changed, fail)); // the good one still works afterwards
        auto c = loadText(t, fail);
        CHECK(c && c->render(240, 240, 5, changed, fail) && c->pixels() == a->pixels());
    }
    { // .lottie
        const std::string t = slurp(dir + "/faces.lottie");
        auto a = loadText(t, fail);
        auto b = loadText(t, fail, "sad");
        CHECK(a && b);
        CHECK(a->title == "happy" && b->title == "sad" && a->animations.size() == 2 && a->themes.size() == 2);
        CHECK(a->render(240, 240, 0, changed, fail) && b->render(240, 240, 0, changed, fail) && a->pixels() != b->pixels());
        save(*a, "face_happy");
        save(*b, "face_sad");
        CHECK((at(*a, 196, 40) >> 24) == 255 && (at(*a, 196, 40) & 255) == 255); // its picture
        const auto first = a->pixels();
        CHECK(a->theme("frog", fail) && a->render(240, 240, 0, changed, fail) && like(at(*a, 60, 14), 0x24, 0x5c, 0x3a, 255));
        save(*a, "face_frog");
        CHECK(a->slotSet("back", slotColour(0xffffff, 1), fail) && a->render(240, 240, 0, changed, fail) && like(at(*a, 60, 14), 255, 255, 255, 255));
        CHECK(a->slotsReset(fail) && a->theme("", fail) && a->render(240, 240, 0, changed, fail) && SAME(a->pixels(), first));
        CHECK(!a->theme("nothing", fail) && !loadText(t, fail, "nothing"));
        CHECK(fail.code == NotFound);
        for (std::size_t n = 0; n < t.size(); n += 97)
            CHECK(!loadText(t.substr(0, n), fail) && fail.code != Ok);
    }
    { // a drawing
        auto a = Art::create(200, 100, fail);
        CHECK(a && a->render(200, 100, 0, changed, fail) && at(*a, 50, 50) == 0);
        CHECK(a->addShape(1, 0, rect(10, 10, 50, 50), solid(255, 0, 0), fail) && a->render(200, 100, 0, changed, fail) && like(at(*a, 20, 20), 255, 0, 0, 255));
        const Path moved = rect(100, 10, 50, 50);
        CHECK(a->changeShape(1, &moved, nullptr, fail) && a->render(200, 100, 0, changed, fail) && at(*a, 20, 20) == 0 && like(at(*a, 110, 20), 255, 0, 0, 255));
        CHECK(a->addGroup(2, 0, fail) && a->addShape(3, 2, rect(0, 0, 30, 30), solid(0, 0, 255), fail) && a->addShape(4, 2, rect(30, 0, 30, 30), solid(0, 255, 0), fail));
        CHECK(a->render(200, 100, 0, changed, fail) && like(at(*a, 5, 5), 0, 0, 255, 255) && like(at(*a, 35, 5), 0, 255, 0, 255));
        const Path half = rect(0, 0, 200, 15);
        CHECK(a->clip(2, &half, false, fail) && a->render(200, 100, 0, changed, fail) && like(at(*a, 5, 5), 0, 0, 255, 255) && at(*a, 5, 25) == 0);
        CHECK(a->clip(2, nullptr, false, fail) && a->render(200, 100, 0, changed, fail) && like(at(*a, 5, 25), 0, 0, 255, 255));
        CHECK(a->addShape(5, 0, rect(0, 0, 10, 10), solid(255, 255, 255), fail) && a->mask(2, 5, 1, fail) && a->render(200, 100, 0, changed, fail));
        CHECK(like(at(*a, 5, 5), 0, 0, 255, 255) && at(*a, 25, 25) == 0);
        CHECK(!a->mask(5, 2, 1, fail) && !a->mask(3, 2, 1, fail));
        CHECK(a->mask(2, 0, 0, fail) && a->render(200, 100, 0, changed, fail) && like(at(*a, 25, 25), 0, 0, 255, 255) && !a->changeShape(5, &half, nullptr, fail));
        const double blur[] = {4}, shadow[] = {0, 0.5, 10, 10, 2};
        CHECK(a->effect(2, 1, blur, 1, fail) && a->render(200, 100, 0, changed, fail) && (at(*a, 30, 32) >> 24) > 0);
        CHECK(a->effect(2, 0, blur, 0, fail) && a->render(200, 100, 0, changed, fail) && at(*a, 30, 32) == 0);
        CHECK(a->effect(2, 2, shadow, 5, fail) && a->render(200, 100, 0, changed, fail) && (at(*a, 40, 36) >> 24) > 100 && at(*a, 5, 40) == 0);
        CHECK(!a->effect(1, 1, blur, 1, fail) && !a->effect(2, 7, blur, 1, fail));
        CHECK(a->blend(2, 1, fail) && !a->blend(2, 99, fail) && a->render(200, 100, 0, changed, fail));
        Path svg;
        CHECK(readPath("M10 70 h40 v20 h-40 z", svg, fail) && a->addShape(6, 0, svg, solid(9, 8, 7), fail) && a->render(200, 100, 0, changed, fail) && like(at(*a, 30, 80), 9, 8, 7, 255));
        for (const char* bad : {"L 1 2", "hello", "M", "M 1e30 5 L 3 3"})
            CHECK(!readPath(bad, svg, fail));
        const double noMove[] = {2, 1, 1}, unknown[] = {77}, less[] = {1, 5}, nan[] = {1, std::nan(""), 1};
        CHECK(!readPath(noMove, 3, svg, fail) && !readPath(unknown, 1, svg, fail) && !readPath(less, 2, svg, fail) && !readPath(nan, 3, svg, fail));
        CHECK(a->addText(7, 0, "Hi", "", {}, solid(1, 1, 1), fail) == false);
        const std::string font = slurp(dir + "/notosans.ttf");
        if (!font.empty())
        {
            CHECK(fontAdd("Noto", reinterpret_cast<const unsigned char*>(font.data()), font.size(), fail));
            TextLook k;
            k.x = 100, k.y = 80, k.size = 24, k.alignX = 0.5f, k.alignY = 0.5f;
            CHECK(a->addText(7, 0, "Hi \xc3\xa9", "Noto", k, solid(255, 0, 255), fail) && a->elementBox(7, box, fail) && std::fabs(box.x + box.w / 2 - 100) < 8);
            CHECK(a->changeText(7, "Longer text", fail) && a->render(400, 200, 0, changed, fail));
            save(*a, "drawing");
            CHECK(!fontAdd("bad", reinterpret_cast<const unsigned char*>("nonsense nonsense"), 17, fail));
            CHECK(fontRemove("Noto", fail) && !fontRemove("Noto", fail));
            // the coin's word, for the comparison with lottie-web
            CHECK(fontAdd("NotoSans", reinterpret_cast<const unsigned char*>(font.data()), font.size(), fail));
            auto coin = loadText(slurp(dir + "/coin.json"), fail);
            CHECK(coin && coin->render(300, 300, 76, changed, fail));
            save(*coin, "coin_76");
            coin.reset();
            CHECK(fontRemove("NotoSans", fail));
        }
        Change c;
        c.moved = true;
        c.dx = 7;
        CHECK(a->change(3, c, fail) && a->elementBox(3, box, fail) && std::fabs(box.x - 7) < 0.1);
        CHECK(a->remove(2, fail) && !a->changeShape(3, &half, nullptr, fail) && a->render(200, 100, 0, changed, fail) && at(*a, 5, 5) == 0);
        CHECK(!a->remove(2, fail) && a->remove(0, fail) && a->render(200, 100, 0, changed, fail) && at(*a, 110, 20) == 0);
        Style st;
        const double style[] = {2, 0, 0, 100, 0, 0, 0, 0, 2, 0, 255, 1, 1, 0xff0000, 1, 1, 0x00ff00, 0.5, 8, 1, 1, 4, 0, 1, 0, 0, 0, 1, 5};
        CHECK(readStyle(style, sizeof style / 8, st, fail) && st.fill.stops.size() == 2 && st.dash.size() == 2 && st.width == 8);
        CHECK(a->addShape(1, 0, rect(10, 10, 80, 80), st, fail) && a->render(200, 100, 0, changed, fail));
        for (std::size_t n = 0; n < sizeof style / 8; ++n)
        {
            Style x;
            CHECK(!readStyle(style, n, x, fail));
        }
        CHECK(!a->addShape(9, 1, rect(1, 1, 1, 1), st, fail) && !a->addShape(9, 77, rect(1, 1, 1, 1), st, fail));
    }
    // stars with rounded corners, down to no corners at all
    for (const char* points : {"-3", "0", "0.3", "1", "1.5", "2", "2.7", "5", "5.4"})
        for (const char* os : {"0", "40"})
            for (int sy : {1, 2})
            {
                const std::string n = points, y = sy == 1 ? "\"ir\":{\"a\":0,\"k\":10},\"is\":{\"a\":0,\"k\":" + std::string(os) + "}," : "";
                const std::string s = "{\"v\":\"5.5.0\",\"fr\":30,\"ip\":0,\"op\":30,\"w\":100,\"h\":100,\"layers\":[{\"ty\":4,\"ind\":1,\"ip\":0,\"op\":30,\"st\":0,\"ks\":{},"
                    "\"shapes\":[{\"ty\":\"sr\",\"sy\":" + std::to_string(sy) + ",\"d\":1,\"p\":{\"a\":0,\"k\":[50,50]},\"r\":{\"a\":0,\"k\":0}," + y +
                    "\"or\":{\"a\":0,\"k\":40},\"os\":{\"a\":0,\"k\":" + os + "},\"pt\":{\"a\":0,\"k\":" + n + "}},"
                    "{\"ty\":\"rd\",\"r\":{\"a\":0,\"k\":5}},{\"ty\":\"fl\",\"c\":{\"a\":0,\"k\":[1,0,0,1]},\"o\":{\"a\":0,\"k\":100},\"r\":1}]}]}";
                Fail fail;
                auto a = loadText(s, fail);
                CHECK(a != nullptr);
                bool made = false;
                CHECK(a && a->render(64, 64, 0, made, fail));
                if (n == "5" && a)
                    CHECK(like(at(*a, 50, 50), 255, 0, 0, 255));
            }
    { // half letters
        std::string s = "a\xc3\xa9\xf0\x9f\x98\x80 \xe2\x82\xac|\xc3(\xff\xed\xa0\x80\xe0\x80\x80\xf0";
        cleanUtf8(s);
        CHECK(s == "a\xc3\xa9\xf0\x9f\x98\x80 \xe2\x82\xac|?(?" "???" "???" "?");
    }
    { // damaged files: an error or a picture, never a crash. tools/fuzz does far more of this
        for (const char* name : {"rocket.svg", "badge.svg", "coin.json", "loader.json"})
        {
            const std::string t = slurp(dir + "/" + name);
            for (std::size_t n = 0; n < t.size(); n += t.size() / 40 + 1)
            {
                CHECK(!loadText(t.substr(0, n), fail) && fail.code != Ok && !fail.message.empty());
                std::string u = t;
                u[n] = static_cast<char>(u[n] ^ 21);
                if (auto x = loadText(u, fail))
                    x->render(64, 64, 10, changed, fail);
                ++passed;
            }
        }
        for (const char* bad : {"", "hello", "{}", "[]", "<svg", "{\"layers\":[]}", "{\"w\":10,\"h\":10,\"fr\":30,\"ip\":0,\"op\":0,\"layers\":[]}"})
        {
            CHECK(!loadText(bad, fail) && fail.code != Ok);
            if (fail.code == Ok)
                std::printf("  was taken: %s\n", bad);
        }
        std::string deep = "<svg width='9' height='9'>";
        for (int i = 0; i < 5000; ++i)
            deep += "<g>";
        CHECK(!loadText(deep, fail) && fail.code == TooBig);
    }
    { // how long a picture takes
        for (const char* name : {"rocket.svg", "coin.json", "loader.json"})
            for (const int size : {128, 256, 512, 1024})
            {
                auto a = loadText(slurp(dir + "/" + name), fail);
                CHECK(a);
                a->render(size, size, 0, changed, fail);
                int n = 0;
                const auto began = std::chrono::steady_clock::now();
                double ms = 0;
                while (ms < 60)
                {
                    a->render(size, size, n % 60, changed, fail);
                    if (a->kind == Kind::Svg)
                        a->swapColours({}); // draws again
                    ++n;
                    ms = std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - began).count();
                }
                std::printf("  %-12s %4d px  %.2f ms\n", name, size, ms / n);
            }
    }
    stop();
    std::printf("%d passed, %d failed\n", passed, failed);
    return failed ? 1 : 0;
}
