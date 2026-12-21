// GMVector extension: the GML functions (declarations generated from spec.gmidl in code_gen/native). The work is in src/core.
#include "GMVector_native.h"

#include "engine.h"
#include "web.h"

#include <algorithm>
#include <cmath>
#include <cstring>
#include <map>
#include <set>
#include <stdexcept>
#include <unordered_map>

using namespace gmvector;
using gm::wire::GMBuffer;
using gm::wire::GMFunction;

#define GMVECTOR_VERSION "1.0.0"
#define THORVG_LIBRARY_VERSION "1.1.4"

namespace
{

using Numbers = std::vector<double>;
using Names = std::unordered_map<std::string, int>;

// What the game's thread knows of an element of a drawing, so that it needn't wait for the engine
struct Known
{
    char type = 0; // 's'hape, 'g'roup, 't'ext, 'p'icture
    int parent = 0, depth = 0; // the parent of a mask is minus the number of what it masks
};

struct Facts // of a file: they never change
{
    Kind kind = Kind::Drawing;
    double width = 0, height = 0, frames = 1, fps = 0;
    std::vector<std::string> names[5]; // elements, markers, slots, themes, animations
    std::vector<Marker> markers;
    std::string title;
};

struct Entry
{
    SharedPtr shared;
    std::shared_ptr<Facts> facts;
    std::shared_ptr<std::atomic<bool>> loaded; // false: vectorart_load_async is still at it
    Names index[5];
    bool indexed[5] = {};
    std::map<int, Known> known;
    int next = 1;
    Pixels taken; // what the game has on the screen
};

// Only the game's thread touches these
int gErrorCode = Ok;
std::string gError;
std::map<double, Entry> gArts;
double gNext = 1;
std::set<std::string> gFonts;

int bad(int code, std::string message)
{
    gErrorCode = code;
    gError = std::move(message);
    return code;
}
int bad(const Fail& f) { return f.code == Ok ? bad(OutOfMemory, "not enough memory") : bad(f.code, f.message); }
int good(int value = Ok)
{
    gErrorCode = Ok;
    gError.clear();
    return value;
}
double good(double value)
{
    good();
    return value;
}

int whole(double v) { return v >= -2147483647.0 && v <= 2147483647.0 ? static_cast<int>(v) : -2147483647; }

Entry* entryOf(double v)
{
    const auto it = gArts.find(v);
    if (it == gArts.end())
        bad(InvalidHandle, "no such art");
    else if (!*it->second.loaded)
        bad(InvalidHandle, "the art is still being loaded: wait for the callback");
    else
        return &it->second;
    return nullptr;
}

// Work on the art that can't go wrong any more, or whose failure may be told later
int later(Entry& e, std::function<bool(Art&, Fail&)> f)
{
    const SharedPtr s = e.shared;
    if (!engine::post([s, f = std::move(f)] {
            Fail fail;
            if (s->gone || !s->art || f(*s->art, fail))
                return;
            std::lock_guard<std::mutex> lock(s->mutex);
            s->late = fail;
        }))
        return bad(OutOfMemory, "no thread could be started");
    return good();
}
// Work whose result is needed now
bool now(Entry& e, const std::function<bool(Art&, Fail&)>& f)
{
    bool ok = false;
    Fail fail;
    Shared* s = e.shared.get();
    if (!engine::run([&] { ok = s->art && f(*s->art, fail); }))
        fail.set(OutOfMemory, "no thread could be started");
    if (!ok)
        bad(fail);
    else
        good();
    return ok;
}

struct Range
{
    unsigned char* p = nullptr;
    std::size_t n = 0;
};
// `size` bytes of a buffer from `offset`; size < 0 = to its end
bool rangeOf(const GMBuffer& b, double offset, double size, Range& r)
{
    const auto total = static_cast<double>(b.length());
    if (!(offset >= 0) || offset > total || size != size)
        return bad(InvalidArgument, "the offset is outside the buffer") == Ok;
    const double n = size < 0 ? total - offset : size;
    if (n > total - offset)
        return bad(InvalidArgument, "the buffer ends too early: it has " + std::to_string(static_cast<std::uint64_t>(b.length())) + " bytes") == Ok;
    r.p = reinterpret_cast<unsigned char*>(const_cast<std::byte*>(reinterpret_cast<const std::byte*>(b.data()))) + static_cast<std::size_t>(offset);
    r.n = static_cast<std::size_t>(n);
    return true;
}
bool fileOf(const GMBuffer& b, double offset, double size, std::string& out)
{
    Range r;
    if (!rangeOf(b, offset, size, r))
        return false;
    if (r.n > kMaxFile)
        return bad(TooBig, "the file is bigger than 64 MB") == Ok;
    webReading(r.p, r.n);
    out.assign(reinterpret_cast<const char*>(r.p), r.n);
    return true;
}
const unsigned char* bytesOf(const std::string& s) { return reinterpret_cast<const unsigned char*>(s.data()); }

bool pathOf(const Numbers& numbers, const std::string& svg, Path& out)
{
    Fail fail;
    if (svg.empty() ? readPath(numbers.data(), numbers.size(), out, fail) : readPath(svg, out, fail))
        return true;
    bad(fail);
    return false;
}
bool styleOf(const Numbers& v, Style& out)
{
    Fail fail;
    if (readStyle(v.data(), v.size(), out, fail))
        return true;
    bad(fail);
    return false;
}

Facts factsOf(const Art& a)
{
    Facts f;
    f.kind = a.kind;
    f.width = a.width;
    f.height = a.height;
    f.frames = a.frames;
    f.fps = a.fps;
    f.markers = a.markers;
    f.title = a.title;
    f.names[0] = a.elements;
    for (const Marker& m : a.markers)
        f.names[1].push_back(m.name);
    f.names[2] = a.slots;
    f.names[3] = a.themes;
    f.names[4] = a.animations;
    return f;
}

double enter(SharedPtr s, std::shared_ptr<Facts> facts, bool loaded)
{
    const double id = gNext++;
    Entry& e = gArts[id];
    e.shared = std::move(s);
    e.facts = std::move(facts);
    e.loaded = std::make_shared<std::atomic<bool>>(loaded);
    return good(id);
}

// make: gives an Art or a failure. On the engine's thread, and waits
double enterNow(const std::function<std::unique_ptr<Art>(Fail&)>& make)
{
    auto s = std::make_shared<Shared>();
    auto facts = std::make_shared<Facts>();
    Fail fail;
    bool ok = false;
    if (!engine::run([&] {
            s->art = make(fail);
            if (s->art)
            {
                *facts = factsOf(*s->art);
                ok = true;
            }
        }))
        return bad(OutOfMemory, "no thread could be started");
    if (ok)
        return enter(std::move(s), std::move(facts), true);
    engine::post([s] { s->art.reset(); });
    return bad(fail);
}

bool drawing(const Entry& e) { return e.facts->kind == Kind::Drawing || bad(InvalidArgument, "only drawings (vectorart_create) can be drawn on") == Ok; }

// An element of a drawing
Known* knownOf(Entry& e, double element)
{
    if (!drawing(e))
        return nullptr;
    const auto it = e.known.find(whole(element));
    if (it != e.known.end())
        return &it->second;
    bad(NotFound, "there is no element " + std::to_string(whole(element)));
    return nullptr;
}
// The number of a new element, or 0
int numberOf(Entry& e, double parent, Known& k)
{
    if (!drawing(e))
        return 0;
    if (e.known.size() >= kMaxElements)
    {
        bad(TooBig, "a drawing has at most 100000 elements");
        return 0;
    }
    k.parent = whole(parent);
    if (k.parent != 0)
    {
        const Known* p = knownOf(e, parent);
        if (!p)
            return 0;
        if (p->type != 'g')
        {
            bad(InvalidArgument, "the parent must be a group");
            return 0;
        }
        if ((k.depth = p->depth + 1) >= 100)
        {
            bad(TooBig, "groups can be nested 100 deep");
            return 0;
        }
    }
    return e.next++;
}
// With what is in it, and their masks
void forget(Entry& e, int id)
{
    std::vector<int> list{id};
    std::set<int> gone{id};
    for (std::size_t i = 0; i < list.size(); ++i)
        for (const auto& k : e.known)
            if ((k.second.parent == list[i] || k.second.parent == -list[i]) && gone.insert(k.first).second)
                list.push_back(k.first);
    for (const int i : list)
        e.known.erase(i);
}

bool elementOk(const Entry& e, double element)
{
    const int i = whole(element);
    const bool ok = e.facts->kind == Kind::Drawing ? e.known.count(i) != 0 : i >= 1 && static_cast<std::size_t>(i) <= e.facts->names[0].size();
    return ok || bad(NotFound, "there is no element " + std::to_string(i)) == Ok;
}
bool finite(const Numbers& v)
{
    for (const double d : v)
        if (!std::isfinite(d))
            return bad(InvalidArgument, "a number isn't finite") == Ok;
    return true;
}
bool sizeOk(double width, double height, int& w, int& h)
{
    w = whole(width);
    h = whole(height);
    if (w < 1 || h < 1)
        return bad(InvalidArgument, "a picture has at least 1 x 1 pixels") == Ok;
    if (w > kMaxSide || h > kMaxSide)
        return bad(TooBig, "a picture has at most 8192 x 8192 pixels") == Ok;
    return true;
}
std::uint32_t colourOf(double v) { return static_cast<std::uint32_t>(std::clamp(v, 0.0, 16777215.0)); }
void colourTo(double v, std::uint8_t out[3])
{
    const std::uint32_t c = colourOf(v);
    out[0] = static_cast<std::uint8_t>(c & 255);
    out[1] = static_cast<std::uint8_t>((c >> 8) & 255);
    out[2] = static_cast<std::uint8_t>((c >> 16) & 255);
}
float clip(double d, double low, double high) { return static_cast<float>(std::clamp(d, low, high)); }

} // namespace

// =====================================================================================================================
// General
// =====================================================================================================================

std::string vectorart_get_version() { return "GMVector " GMVECTOR_VERSION; }
std::string vectorart_library_version() { return "ThorVG " THORVG_LIBRARY_VERSION; }
bool vectorart_is_ready() { return true; }
std::int32_t vectorart_last_error_code() { return gErrorCode; }
std::string vectorart_last_error() { return gError; }
// An error that the GML side found: it is said like the others
std::int32_t __vectorart_error(double code, std::string_view text)
{
    gErrorCode = static_cast<std::int32_t>(code);
    gError = text;
    return gErrorCode;
}
std::int32_t vectorart_get_count() { return static_cast<std::int32_t>(gArts.size()); }

void vectorart_shutdown()
{
    for (auto& e : gArts)
        e.second.shared->gone = true;
    if (!gArts.empty())
        engine::run([] {
            for (auto& e : gArts)
                e.second.shared->art.reset();
        });
    engine::quit();
    gArts.clear();
    gFonts.clear();
    good();
}

std::int32_t __vectorart_font_add(std::string_view name, GMBuffer buffer, double offset, double bytes)
{
    std::string data;
    const std::string n(name);
    if (n.empty() || n.size() > 256)
        return bad(InvalidArgument, "a font needs a name");
    if (!fileOf(buffer, offset, bytes, data))
        return gErrorCode;
    bool ok = false;
    Fail fail;
    if (!engine::run([&] { ok = fontAdd(n, bytesOf(data), data.size(), fail); }) || !ok)
        return bad(fail);
    gFonts.insert(n);
    return good();
}

std::int32_t vectorart_font_remove(std::string_view name)
{
    const std::string n(name);
    if (!gFonts.erase(n))
        return bad(NotFound, "there is no font with the name \"" + n + "\"");
    engine::post([n] {
        Fail none;
        fontRemove(n, none);
    });
    return good();
}

// =====================================================================================================================
// Load and free
// =====================================================================================================================

double __vectorart_load(GMBuffer buffer, double offset, double bytes, std::string_view animation, bool expressions)
{
    std::string data;
    if (!fileOf(buffer, offset, bytes, data))
        return gErrorCode;
    const std::string which(animation);
    return enterNow([&](Fail& fail) { return Art::load(bytesOf(data), data.size(), which, expressions, fail); });
}

double __vectorart_load_async(GMBuffer buffer, double offset, double bytes, std::string_view animation, bool expressions, const GMFunction& callback)
{
    auto data = std::make_shared<std::string>();
    if (!fileOf(buffer, offset, bytes, *data))
        return gErrorCode;
    const std::string which(animation);
    auto s = std::make_shared<Shared>();
    auto facts = std::make_shared<Facts>();
    const double id = enter(s, facts, false);
    const auto loaded = gArts[id].loaded;
    const auto load = [=](Fail& fail) {
        std::unique_ptr<Art> art = Art::load(bytesOf(*data), data->size(), which, expressions, fail);
        if (!art)
            return;
        *facts = factsOf(*art);
        s->art = std::move(art);
        *loaded = true;
    };
    if (!engine::post([s, load, callback, id] {
            Fail fail;
            if (s->gone)
                fail.set(InvalidHandle, "the art was freed before it was loaded");
            else
            {
#if defined(__cpp_exceptions) || defined(_CPPUNWIND)
                try
                {
                    load(fail);
                }
                catch (const std::exception&)
                {
                    fail.set(OutOfMemory, "not enough memory");
                }
#else
                load(fail);
#endif
            }
            callback.call(id, static_cast<double>(fail.code), fail.message);
        }))
    {
        gArts.erase(id);
        return bad(OutOfMemory, "no thread could be started");
    }
    return good(id);
}

double __vectorart_create(double width, double height)
{
    return enterNow([&](Fail& fail) { return Art::create(width, height, fail); });
}

std::int32_t __vectorart_free(double art)
{
    const auto it = gArts.find(art);
    if (it == gArts.end())
        return bad(InvalidHandle, "no such art");
    const SharedPtr s = it->second.shared;
    s->gone = true;
    gArts.erase(it);
    engine::post([s] { s->art.reset(); }); // on its own thread
    return good();
}

double __vectorart_info(double art, double what, double index)
{
    const Entry* e = entryOf(art);
    if (!e)
        return gErrorCode;
    const Facts& f = *e->facts;
    const int w = whole(what);
    good();
    switch (w)
    {
    case 0: return static_cast<double>(static_cast<int>(f.kind));
    case 1: return f.width;
    case 2: return f.height;
    case 3: return f.frames;
    case 4: return f.fps;
    case 5: return f.kind == Kind::Drawing ? static_cast<double>(e->known.size()) : static_cast<double>(f.names[0].size());
    case 6:
    case 7:
    case 8:
    case 9: return static_cast<double>(f.names[w - 5].size());
    case 10:
    case 11:
        if (index >= 0 && index < static_cast<double>(f.markers.size()))
        {
            const Marker& m = f.markers[static_cast<std::size_t>(index)];
            return w == 10 ? m.start : m.finish;
        }
        return bad(NotFound, "there is no such marker");
    case 12: return e->shared->milliseconds;
    case 13: return e->taken.w;
    case 14: return e->taken.h;
    default: return bad(InvalidArgument, "there is no such fact");
    }
}

std::string __vectorart_name(double art, double what, double index)
{
    const Entry* e = entryOf(art);
    if (!e)
        return "";
    good();
    if (what == 5)
        return e->facts->title;
    const int w = whole(what);
    if (w >= 0 && w < 5 && index >= 0 && index < static_cast<double>(e->facts->names[w].size()))
        return e->facts->names[w][static_cast<std::size_t>(index)];
    bad(NotFound, "there is no such name");
    return "";
}

// Its number from 0, or an error
std::int32_t __vectorart_find(double art, double what, std::string_view name)
{
    static const char* const kinds[5] = {"element", "marker", "slot", "theme", "animation"};
    Entry* e = entryOf(art);
    if (!e)
        return gErrorCode;
    const int w = whole(what);
    if (w < 0 || w >= 5)
        return bad(InvalidArgument, "there is no such list");
    if (!e->indexed[w])
    {
        e->indexed[w] = true;
        int i = 0;
        for (const std::string& n : e->facts->names[w])
            e->index[w].emplace(n, i++);
    }
    const std::string n(name);
    const auto it = e->index[w].find(n);
    if (it != e->index[w].end())
        return good(it->second);
    return bad(NotFound, std::string("there is no ") + kinds[w] + " with the name \"" + n + "\"");
}

// =====================================================================================================================
// Pictures
// =====================================================================================================================

double __vectorart_request(double art, double width, double height, double frame, bool wait)
{
    Entry* e = entryOf(art);
    int w = 0, h = 0;
    if (!e || !sizeOk(width, height, w, h))
        return gErrorCode;
    Shared& s = *e->shared;
    double serial = 0;
    {
        std::lock_guard<std::mutex> lock(s.mutex);
        s.wanted = true;
        s.w = w;
        s.h = h;
        s.frame = frame;
        serial = ++s.serial;
    }
    engine::want(e->shared);
    if (wait)
        engine::waitFor(s, serial);
    return good(serial);
}

// The number of the last request that is done. An error of it, or of a change before it, is in vectorart_last_error
double __vectorart_done(double art)
{
    Entry* e = entryOf(art);
    if (!e)
        return gErrorCode;
    Shared& s = *e->shared;
    std::lock_guard<std::mutex> lock(s.mutex);
    if (s.fail.code != Ok)
        bad(s.fail);
    else if (s.late.code != Ok)
        bad(s.late);
    else
        good();
    s.fail = s.late = Fail{};
    return s.done;
}

// Gets the newest picture. Returns a number that goes up when its pixels are other ones, 0 when there is none yet
double __vectorart_take(double art)
{
    Entry* e = entryOf(art);
    if (!e)
        return gErrorCode;
    Shared& s = *e->shared;
    std::lock_guard<std::mutex> lock(s.mutex);
    if (s.fresh)
    {
        s.fresh = false;
        std::swap(e->taken, s.front);
        if (e->facts->kind != Kind::Lottie) // stands still most of the time: no memory for the next picture
            s.front = Pixels{};
    }
    return good(s.stamp);
}

std::int32_t __vectorart_taken_read(double art, GMBuffer destination)
{
    Entry* e = entryOf(art);
    Range r;
    if (!e || !rangeOf(destination, 0, static_cast<double>(e->taken.data.size()) * 4, r))
        return gErrorCode;
    if (r.n)
        std::memcpy(r.p, e->taken.data.data(), r.n);
    webWritten(r.p, r.n);
    return good();
}

// x and y from 0 to 1 over the picture
double __vectorart_taken_alpha(double art, double x, double y)
{
    const Entry* e = entryOf(art);
    if (!e)
        return gErrorCode;
    const Pixels& p = e->taken;
    if (p.data.empty())
        return bad(NothingDrawn, "the art wasn't drawn yet");
    good();
    if (!(x >= 0 && y >= 0 && x < 1 && y < 1))
        return 0;
    const auto at = static_cast<std::size_t>(y * p.h) * static_cast<std::size_t>(p.w) + static_cast<std::size_t>(x * p.w);
    return (p.data[at] >> 24) / 255.0;
}

std::int32_t __vectorart_render(double art, double width, double height, double frame, bool premultiplied, GMBuffer destination, double offset)
{
    Entry* e = entryOf(art);
    int w = 0, h = 0;
    Range r;
    if (!e || !sizeOk(width, height, w, h) || !rangeOf(destination, offset, 4.0 * w * h, r))
        return gErrorCode;
    std::vector<std::uint32_t> out;
    if (!now(*e, [&](Art& a, Fail& fail) {
            bool changed = false;
            if (!a.render(w, h, frame, changed, fail))
                return false;
            out = a.pixels();
            if (!premultiplied)
                straighten(a.pixels().data(), out.data(), out.size());
            return true;
        }))
        return gErrorCode;
    std::memcpy(r.p, out.data(), r.n);
    webWritten(r.p, r.n);
    return good();
}

// =====================================================================================================================
// Elements
// =====================================================================================================================

// visible (-1 = as it is), opacity (-1), fill?, fill, stroke?, stroke, stroke width (-1), moved?, dx, dy, angle, xscale, yscale, pivot?, px, py
std::int32_t __vectorart_element_set(double art, double element, const std::vector<double>& v)
{
    Entry* e = entryOf(art);
    if (!e || !elementOk(*e, element) || !finite(v))
        return gErrorCode;
    if (v.size() != 16)
        return bad(InvalidArgument, "16 values are needed");
    Change c;
    c.visible = v[0] < 0 ? -1 : v[0] != 0;
    c.opacity = v[1] < 0 ? -1 : static_cast<int>(std::lround(std::min(v[1], 1.0) * 255));
    c.fill = v[2] != 0;
    colourTo(v[3], c.fillColour);
    c.stroke = v[4] != 0;
    colourTo(v[5], c.strokeColour);
    c.strokeWidth = v[6] < 0 ? -1 : clip(v[6], 0, 1e6);
    c.moved = v[7] != 0;
    c.dx = std::clamp(v[8], -1e6, 1e6);
    c.dy = std::clamp(v[9], -1e6, 1e6);
    c.angle = std::fmod(v[10], 360);
    c.sx = std::clamp(v[11], -1e4, 1e4);
    c.sy = std::clamp(v[12], -1e4, 1e4);
    c.pivot = v[13] != 0;
    c.px = std::clamp(v[14], -1e6, 1e6);
    c.py = std::clamp(v[15], -1e6, 1e6);
    const int id = whole(element);
    return later(*e, [id, c](Art& a, Fail& f) { return a.change(id, c, f); });
}

std::int32_t __vectorart_element_hit(double art, double element, double x, double y, bool visible_only)
{
    Entry* e = entryOf(art);
    if (!e || !elementOk(*e, element))
        return gErrorCode;
    bool hit = false;
    const int id = whole(element);
    return now(*e, [&](Art& a, Fail& f) { return a.elementHit(id, x, y, visible_only, hit, f); }) ? hit : gErrorCode;
}

std::vector<double> __vectorart_element_bounds(double art, double element)
{
    Entry* e = entryOf(art);
    if (!e || !elementOk(*e, element))
        return {};
    Box b;
    const int id = whole(element);
    if (!now(*e, [&](Art& a, Fail& f) { return a.elementBox(id, b, f); }))
        return {};
    return {b.x, b.y, b.w, b.h};
}

// from, to, from, to...
std::int32_t __vectorart_recolour(double art, const std::vector<double>& colours)
{
    Entry* e = entryOf(art);
    if (!e || !finite(colours))
        return gErrorCode;
    if (colours.size() % 2 != 0 || colours.size() > 512)
        return bad(InvalidArgument, "pairs of colours are needed, at most 256");
    std::vector<ColourSwap> swaps(colours.size() / 2);
    for (std::size_t i = 0; i < swaps.size(); ++i)
    {
        colourTo(colours[i * 2], swaps[i].from);
        colourTo(colours[i * 2 + 1], swaps[i].to);
    }
    return later(*e, [swaps](Art& a, Fail&) {
        a.swapColours(swaps);
        return true;
    });
}

// kind: 0 number, 1 vector, 2 colour and alpha, 3 text, 4 JSON
std::int32_t __vectorart_slot_set(double art, std::string_view name, double kind, const std::vector<double>& v, std::string_view text)
{
    Entry* e = entryOf(art);
    if (!e || !finite(v) || __vectorart_find(art, 2, name) < 0)
        return gErrorCode;
    const std::string n(name), t(text);
    std::string json;
    if (kind == 0 && v.size() == 1)
        json = slotNumber(v[0]);
    else if (kind == 1 && v.size() == 2)
        json = slotVector(v[0], v[1]);
    else if (kind == 2 && v.size() == 2)
        json = slotColour(colourOf(v[0]), std::clamp(v[1], 0.0, 1.0));
    else if (kind == 3)
        return now(*e, [&](Art& a, Fail& f) { return a.slotText(n, t, f); }) ? static_cast<int>(Ok) : gErrorCode;
    else if (kind == 4)
        return now(*e, [&](Art& a, Fail& f) { return a.slotSet(n, t, f); }) ? static_cast<int>(Ok) : gErrorCode;
    else
        return bad(InvalidArgument, "the value of the slot is wrong");
    return later(*e, [n, json](Art& a, Fail& f) { return a.slotSet(n, json, f); });
}

// what: 0 all slots as they were, 1 slots from JSON, 2 a theme ("" = none)
std::int32_t __vectorart_slots(double art, double what, std::string_view text)
{
    Entry* e = entryOf(art);
    if (!e)
        return gErrorCode;
    const std::string t(text);
    if (what == 2 && !t.empty() && __vectorart_find(art, 3, text) < 0)
        return gErrorCode;
    return now(*e, [&](Art& a, Fail& f) { return what == 0 ? a.slotsReset(f) : what == 1 ? a.slotsJson(t, f) : a.theme(t, f); }) ? static_cast<int>(Ok) : gErrorCode;
}

// =====================================================================================================================
// Drawings
// =====================================================================================================================

double __vectorart_add_shape(double art, double parent, const std::vector<double>& path, std::string_view svg_path, const std::vector<double>& style)
{
    Entry* e = entryOf(art);
    Path p;
    Style s;
    if (!e || !drawing(*e) || !pathOf(path, std::string(svg_path), p) || !styleOf(style, s))
        return gErrorCode;
    Known k;
    k.type = 's';
    const int id = numberOf(*e, parent, k);
    if (!id)
        return gErrorCode;
    const int to = k.parent;
    e->known[id] = k;
    const int r = later(*e, [id, to, p = std::move(p), s = std::move(s)](Art& a, Fail& f) { return a.addShape(id, to, p, s, f); });
    return r < 0 ? r : id;
}

// what: 1 the path, 2 the style, 3 both
std::int32_t __vectorart_change_shape(double art, double element, double what, const std::vector<double>& path, std::string_view svg_path, const std::vector<double>& style)
{
    Entry* e = entryOf(art);
    const Known* k = e ? knownOf(*e, element) : nullptr;
    if (!k)
        return gErrorCode;
    const int w = whole(what), id = whole(element);
    if (w < 1 || w > 3)
        return bad(InvalidArgument, "nothing to change");
    if (((w & 1) && k->type != 's') || (k->type != 's' && k->type != 't'))
        return bad(InvalidArgument, "only shapes have a path, and only shapes and texts a style");
    Path p;
    Style s;
    if (((w & 1) && !pathOf(path, std::string(svg_path), p)) || ((w & 2) && !styleOf(style, s)))
        return gErrorCode;
    return later(*e, [id, w, p = std::move(p), s = std::move(s)](Art& a, Fail& f) { return a.changeShape(id, (w & 1) ? &p : nullptr, (w & 2) ? &s : nullptr, f); });
}

double __vectorart_add_group(double art, double parent)
{
    Entry* e = entryOf(art);
    if (!e)
        return gErrorCode;
    Known k;
    k.type = 'g';
    const int id = numberOf(*e, parent, k);
    if (!id)
        return gErrorCode;
    const int to = k.parent;
    e->known[id] = k;
    const int r = later(*e, [id, to](Art& a, Fail& f) { return a.addGroup(id, to, f); });
    return r < 0 ? r : id;
}

// look: x, y, size, align x, align y (0..1), box width, box height, letter spacing, line spacing, italic, wrap
double __vectorart_add_text(double art, double parent, std::string_view text, std::string_view font, const std::vector<double>& v, const std::vector<double>& style)
{
    Entry* e = entryOf(art);
    Style s;
    if (!e || !drawing(*e) || !styleOf(style, s) || !finite(v))
        return gErrorCode;
    if (v.size() != 11)
        return bad(InvalidArgument, "11 values are needed");
    std::string t(text), name(font);
    if (name.empty() && !gFonts.empty())
        name = *gFonts.begin();
    if (!gFonts.count(name))
        return bad(NotFound, name.empty() ? "add a font first: vectorart_font_add" : "there is no font with the name \"" + name + "\"");
    if (t.size() > 100000)
        return bad(TooBig, "the text is too long");
    TextLook k;
    k.x = clip(v[0], -1e6, 1e6);
    k.y = clip(v[1], -1e6, 1e6);
    k.size = clip(v[2], 0.1, 10000);
    k.alignX = clip(v[3], 0, 1);
    k.alignY = clip(v[4], 0, 1);
    k.boxW = clip(v[5], 0, 1e6);
    k.boxH = clip(v[6], 0, 1e6);
    k.letter = clip(v[7], 0, 100);
    k.line = clip(v[8], 0, 100);
    k.italic = clip(v[9], 0, 0.5);
    k.wrap = static_cast<int>(clip(v[10], 0, 4));
    Known kn;
    kn.type = 't';
    const int id = numberOf(*e, parent, kn);
    if (!id)
        return gErrorCode;
    const int to = kn.parent;
    e->known[id] = kn;
    const int r = later(*e, [id, to, t = std::move(t), name = std::move(name), k, s = std::move(s)](Art& a, Fail& f) { return a.addText(id, to, t, name, k, s, f); });
    return r < 0 ? r : id;
}

std::int32_t __vectorart_change_text(double art, double element, std::string_view text)
{
    Entry* e = entryOf(art);
    const Known* k = e ? knownOf(*e, element) : nullptr;
    if (!k)
        return gErrorCode;
    if (k->type != 't')
        return bad(InvalidArgument, "the element is no text");
    if (text.size() > 100000)
        return bad(TooBig, "the text is too long");
    const int id = whole(element);
    return later(*e, [id, t = std::string(text)](Art& a, Fail& f) { return a.changeText(id, t, f); });
}

double __vectorart_add_picture(double art, double parent, GMBuffer buffer, double offset, double bytes, const std::vector<double>& box)
{
    Entry* e = entryOf(art);
    std::string data;
    if (!e || !drawing(*e) || !finite(box) || !fileOf(buffer, offset, bytes, data))
        return gErrorCode;
    if (box.size() != 4)
        return bad(InvalidArgument, "4 values are needed: x, y, width, height");
    Known k;
    k.type = 'p';
    const int id = numberOf(*e, parent, k);
    if (!id)
        return gErrorCode;
    const float b[4] = {clip(box[0], -1e6, 1e6), clip(box[1], -1e6, 1e6), clip(box[2], 0, 1e6), clip(box[3], 0, 1e6)};
    if (!now(*e, [&](Art& a, Fail& f) { return a.addPicture(id, k.parent, bytesOf(data), data.size(), b, f); }))
        return gErrorCode;
    e->known[id] = k;
    return good(static_cast<double>(id));
}

// what: 0 no clip, 1 this path
std::int32_t __vectorart_clip(double art, double element, double what, const std::vector<double>& path, std::string_view svg_path, bool even_odd)
{
    Entry* e = entryOf(art);
    if (!e || !knownOf(*e, element))
        return gErrorCode;
    Path p;
    const bool on = what != 0;
    if (on && !pathOf(path, std::string(svg_path), p))
        return gErrorCode;
    const int id = whole(element);
    return later(*e, [id, on, even_odd, p = std::move(p)](Art& a, Fail& f) { return a.clip(id, on ? &p : nullptr, even_odd, f); });
}

std::int32_t __vectorart_mask(double art, double element, double by, double method)
{
    Entry* e = entryOf(art);
    if (!e || !knownOf(*e, element) || (by != 0 && !knownOf(*e, by)))
        return gErrorCode;
    const int id = whole(element), m = whole(by), how = whole(method);
    if (!now(*e, [&](Art& a, Fail& f) { return a.mask(id, m, how, f); }))
        return gErrorCode;
    // the mask before is gone; the new one belongs to the element
    std::vector<int> old;
    for (const auto& k : e->known)
        if (k.second.parent == -id)
            old.push_back(k.first);
    for (const int o : old)
        forget(*e, o);
    if (m != 0 && how != 0)
        e->known[m].parent = -id;
    return good();
}

std::int32_t __vectorart_blend(double art, double element, double mode)
{
    Entry* e = entryOf(art);
    if (!e || !knownOf(*e, element))
        return gErrorCode;
    const int id = whole(element), m = whole(mode);
    if (m < 0 || m > 16)
        return bad(InvalidArgument, "there is no such blend mode");
    return later(*e, [id, m](Art& a, Fail& f) { return a.blend(id, m, f); });
}

std::int32_t __vectorart_effect(double art, double element, double effect, const std::vector<double>& values)
{
    Entry* e = entryOf(art);
    const Known* k = e ? knownOf(*e, element) : nullptr;
    if (!k || !finite(values))
        return gErrorCode;
    const int id = whole(element), w = whole(effect);
    if (k->type != 'g')
        return bad(InvalidArgument, "only groups can have effects");
    if (w < 0 || w > 2 || values.size() != (w == 0 ? 0u : w == 1 ? 1u : 5u))
        return bad(InvalidArgument, "the effect is wrong");
    return later(*e, [id, w, values](Art& a, Fail& f) { return a.effect(id, w, values.data(), values.size(), f); });
}

// element 0: everything
std::int32_t __vectorart_remove(double art, double element)
{
    Entry* e = entryOf(art);
    if (!e || !drawing(*e) || (element != 0 && !knownOf(*e, element)))
        return gErrorCode;
    const int id = whole(element);
    if (id == 0)
        e->known.clear();
    else
        forget(*e, id);
    return later(*e, [id](Art& a, Fail& f) { return a.remove(id, f); });
}
