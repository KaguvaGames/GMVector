// Load, draw, and the changes on top of a picture
#include "art.h"

#include "json.h"
#include "paints.h"

#include <thorvg_lottie.h>

#include <algorithm>
#include <cmath>
#include <cstring>
#include <set>

extern bool gmvector_expressions; // third_party/thorvg/config.h
bool gmvector_expressions = true;

namespace gmvector
{

tvg::Accessor* accessor()
{
    static std::unique_ptr<tvg::Accessor> a(tvg::Accessor::gen());
    return a.get();
}

void walk(tvg::Paint* from, const std::function<void(tvg::Paint*)>& f)
{
    accessor()->set(from, [&f](const tvg::Paint* p, void*) {
        f(const_cast<tvg::Paint*>(p));
        return true;
    }, nullptr);
}

tvg::Shape* shapeOf(tvg::Paint* p)
{
    if (p->type() == tvg::Type::Shape)
        return static_cast<tvg::Shape*>(p);
    if (p->type() == tvg::Type::Text)
        return static_cast<tvg::TextImpl*>(p)->shape;
    return nullptr;
}

namespace
{

tvg::Matrix mul(const tvg::Matrix& a, const tvg::Matrix& b)
{
    return {a.e11 * b.e11 + a.e12 * b.e21 + a.e13 * b.e31, a.e11 * b.e12 + a.e12 * b.e22 + a.e13 * b.e32, a.e11 * b.e13 + a.e12 * b.e23 + a.e13 * b.e33,
            a.e21 * b.e11 + a.e22 * b.e21 + a.e23 * b.e31, a.e21 * b.e12 + a.e22 * b.e22 + a.e23 * b.e32, a.e21 * b.e13 + a.e22 * b.e23 + a.e23 * b.e33,
            a.e31 * b.e11 + a.e32 * b.e21 + a.e33 * b.e31, a.e31 * b.e12 + a.e32 * b.e22 + a.e33 * b.e32, a.e31 * b.e13 + a.e32 * b.e23 + a.e33 * b.e33};
}
const tvg::Matrix kIdentity = {1, 0, 0, 0, 1, 0, 0, 0, 1};
bool invert(const tvg::Matrix& m, tvg::Matrix& out)
{
    const double det = static_cast<double>(m.e11) * m.e22 - static_cast<double>(m.e12) * m.e21;
    if (!std::isfinite(det) || std::fabs(det) < 1e-12)
        return false;
    out = kIdentity;
    out.e11 = static_cast<float>(m.e22 / det);
    out.e12 = static_cast<float>(-m.e12 / det);
    out.e21 = static_cast<float>(-m.e21 / det);
    out.e22 = static_cast<float>(m.e11 / det);
    out.e13 = -(out.e11 * m.e13 + out.e12 * m.e23);
    out.e23 = -(out.e21 * m.e13 + out.e22 * m.e23);
    return true;
}

bool alike(const std::uint8_t* c, std::uint8_t r, std::uint8_t g, std::uint8_t b)
{
    return std::abs(c[0] - r) <= 1 && std::abs(c[1] - g) <= 1 && std::abs(c[2] - b) <= 1;
}

// How deep an SVG is nested, and whether its elements are closed roughly right. ThorVG calls itself for each level
bool checkSvg(const std::string& t, Fail& fail)
{
    constexpr int kDeep = 200;
    int depth = 0;
    std::size_t i = 0;
    while ((i = t.find('<', i)) != std::string::npos)
    {
        if (t.compare(i, 4, "<!--") == 0)
            i = t.find("-->", i);
        else if (t.compare(i, 9, "<![CDATA[") == 0)
            i = t.find("]]>", i);
        else if (t.compare(i, 2, "</") == 0)
        {
            --depth;
            i = t.find('>', i);
        }
        else if (t.compare(i, 2, "<?") == 0 || t.compare(i, 2, "<!") == 0)
            i = t.find('>', i);
        else
        {
            char quote = 0;
            for (++i; i < t.size(); ++i)
            {
                if (quote)
                {
                    if (t[i] == quote)
                        quote = 0;
                }
                else if (t[i] == '"' || t[i] == '\'')
                    quote = t[i];
                else if (t[i] == '>')
                    break;
            }
            if (i < t.size() && t[i - 1] != '/' && ++depth > kDeep)
                return fail.set(TooBig, "the SVG is nested deeper than 200 levels");
        }
        if (i == std::string::npos || i >= t.size())
            return fail.set(InvalidFile, "the SVG ends too early");
    }
    if (depth > 0)
        return fail.set(InvalidFile, "the SVG ends too early: an element isn't closed");
    return true;
}

bool goodSize(double w, double h) { return std::isfinite(w) && std::isfinite(h) && w > 0 && h > 0 && w <= 100000 && h <= 100000; }

} // namespace

// ---------------------------------------------------------------------------------------------------------------------
// Start, stop, fonts
// ---------------------------------------------------------------------------------------------------------------------

void start() { tvg::Initializer::init(0); }
void stop() { tvg::Initializer::term(); }

bool fontAdd(const std::string& name, const unsigned char* data, std::size_t size, Fail& fail)
{
    if (name.empty())
        return fail.set(InvalidArgument, "a font needs a name");
    if (size > kMaxFile)
        return fail.set(TooBig, "the font is bigger than 64 MB");
    if (size < 12)
        return fail.set(InvalidFile, "that isn't a .ttf or .otf font");
    Fail none;
    fontRemove(name, none);
    if (tvg::Text::load(name.c_str(), reinterpret_cast<const char*>(data), static_cast<std::uint32_t>(size), "ttf", true) != tvg::Result::Success)
        return fail.set(InvalidFile, "that isn't a .ttf or .otf font");
    return true;
}
bool fontRemove(const std::string& name, Fail& fail)
{
    // ThorVG's own unload only knows files. A text that uses the font keeps it until the text goes
    auto* font = name.empty() ? nullptr : static_cast<tvg::FontLoader*>(tvg::LoaderMgr::font(name.c_str()));
    if (!font)
        return fail.set(NotFound, "there is no font with the name \"" + name + "\"");
    tvg::free(font->name);
    font->name = tvg::duplicate("\x01");
    tvg::LoaderMgr::retrieve(font); // for the look just now
    tvg::LoaderMgr::retrieve(font);
    return true;
}

void straighten(const std::uint32_t* in, std::uint32_t* out, std::size_t n)
{
    for (std::size_t i = 0; i < n; ++i)
    {
        const std::uint32_t c = in[i], a = c >> 24;
        if (a == 0 || a == 255)
        {
            out[i] = a ? c : 0;
            continue;
        }
        const auto part = [a](std::uint32_t v) { return std::min(255u, (v * 255 + a / 2) / a); };
        out[i] = part(c & 255) | (part((c >> 8) & 255) << 8) | (part((c >> 16) & 255) << 16) | (a << 24);
    }
}

// ---------------------------------------------------------------------------------------------------------------------
// Load
// ---------------------------------------------------------------------------------------------------------------------

Art::~Art()
{
    changesOff();
    if (canvas)
    {
        canvas->sync();
        canvas->remove();
    }
    if (root)
        root->unref();
    for (auto& n : nodes)
        n.second.paint->unref();
    canvas.reset();
    animation.reset();
}

std::unique_ptr<Art> Art::create(double w, double h, Fail& fail)
{
    if (!goodSize(w, h))
    {
        fail.set(InvalidArgument, "the size must be between 0 and 100000");
        return nullptr;
    }
    std::unique_ptr<Art> a(new Art);
    a->kind = Kind::Drawing;
    a->width = w;
    a->height = h;
    a->root = tvg::Scene::gen();
    a->root->ref();
    return a;
}

std::unique_ptr<Art> Art::load(const unsigned char* data, std::size_t size, const std::string& which, bool expressions, Fail& fail)
{
    if (size == 0 || !data)
    {
        fail.set(InvalidFile, "the file is empty");
        return nullptr;
    }
    if (size > kMaxFile)
    {
        fail.set(TooBig, "the file is bigger than 64 MB");
        return nullptr;
    }
    std::unique_ptr<Art> a(new Art);
    std::string text;
    if (Zip::looksLikeOne(data, size))
    {
        if (!a->openLottie(data, size, which, text, fail) || !a->loadLottie(std::move(text), expressions, fail))
            return nullptr;
        return a;
    }
    if (size > 18 && data[0] == 0x1f && data[1] == 0x8b) // .svgz
    {
        const std::size_t want = static_cast<std::size_t>(data[size - 4]) | (static_cast<std::size_t>(data[size - 3]) << 8) |
                                 (static_cast<std::size_t>(data[size - 2]) << 16) | (static_cast<std::size_t>(data[size - 1]) << 24);
        std::size_t at = 10;
        const unsigned flags = data[3];
        if (flags & 4)
            at += 2 + static_cast<std::size_t>(data[10] | (data[11] << 8));
        for (const unsigned bit : {8u, 16u})
            if (flags & bit)
            {
                while (at < size && data[at])
                    ++at;
                ++at;
            }
        if (flags & 2)
            at += 2;
        if (want > kMaxFile || at + 8 > size || !inflateRaw(data + at, size - 8 - at, text, want))
        {
            fail.set(InvalidFile, "the packed file is damaged");
            return nullptr;
        }
    }
    else
        text.assign(reinterpret_cast<const char*>(data), size);

    std::size_t i = text.compare(0, 3, "\xef\xbb\xbf") == 0 ? 3 : 0;
    while (i < text.size() && static_cast<unsigned char>(text[i]) <= 32)
        ++i;
    const bool json = i < text.size() && text[i] == '{';
    if (json ? !a->loadLottie(std::move(text), expressions, fail) : !a->loadSvg(std::move(text), fail))
        return nullptr;
    return a;
}

bool Art::loadSvg(std::string&& text, Fail& fail)
{
    cleanUtf8(text);
    if (text.find("<svg") == std::string::npos && text.find(":svg") == std::string::npos)
        return fail.set(InvalidFile, "that is no SVG, Lottie (.json) or .lottie file");
    while (!text.empty() && text.back() == '\0')
        text.pop_back();
    if (text.find('\0') != std::string::npos)
        return fail.set(InvalidFile, "the SVG isn't UTF-8 text");
    if (!checkSvg(text, fail))
        return false;
    kind = Kind::Svg;
    picture = tvg::Picture::gen();
    root = tvg::Scene::gen();
    root->ref();
    root->add(picture);
    picture->accessible = true;
    if (picture->load(text.c_str(), static_cast<std::uint32_t>(text.size()), "svg", nullptr, true) != tvg::Result::Success)
        return fail.set(InvalidFile, "the SVG can't be read");
    float w = 0, h = 0;
    picture->size(&w, &h);
    std::map<std::string, std::size_t> known;
    picture->accessible = false; // a walk sees every part, not just those with names
    std::set<const tvg::Paint*> alive; // ThorVG's list of names has parts, too, that it threw away while it built the picture
    walk(picture, [&alive](tvg::Paint* p) { alive.insert(p); });
    picture->accessible = true;
    accessor()->set(picture, [&](const tvg::Paint* p, void*) {
        if (!alive.count(p))
            return true;
        const char* n = p->id ? accessor()->name(p->id) : nullptr;
        if (n && *n)
        {
            const auto it = known.emplace(n, elements.size());
            if (it.second)
            {
                elements.emplace_back(n);
                svgPaints.emplace_back();
            }
            svgPaints[it.first->second].push_back(const_cast<tvg::Paint*>(p));
        }
        return true;
    }, nullptr);
    picture->accessible = false;
    if (alive.size() < 2)
        return fail.set(InvalidFile, "the SVG can't be read");
    if (!goodSize(w, h))
        return fail.set(InvalidFile, "the SVG has no size");
    width = w;
    height = h;
    return true;
}

bool Art::openLottie(const unsigned char* data, std::size_t size, const std::string& which, std::string& json, Fail& fail)
{
    package.assign(reinterpret_cast<const char*>(data), size);
    std::string error, manifest;
    if (!zip.open(reinterpret_cast<const unsigned char*>(package.data()), package.size(), error) || !zip.read("manifest.json", manifest, error))
        return fail.set(InvalidFile, "that is no .lottie file: " + error);
    Json m;
    if (!m.parse(manifest, error))
        return fail.set(InvalidFile, "manifest.json: " + error);
    const auto list = [&m](const char* key, std::vector<std::string>& out) {
        for (auto n = m.first(m.get(m.root(), key)); n != Json::none; n = m.next(n))
        {
            const std::string id = m.type(n) == Json::String ? m.string(n) : m.string(m.get(n, "id"));
            if (!id.empty())
                out.push_back(id);
        }
    };
    list("animations", animations);
    list("themes", themes);
    if (animations.empty())
        return fail.set(InvalidFile, "the .lottie has no animation in it");
    title = which;
    if (title.empty())
    {
        title = m.string(m.get(m.get(m.root(), "initial"), "animation"), m.string(m.get(m.root(), "activeAnimationId")));
        if (std::find(animations.begin(), animations.end(), title) == animations.end())
            title = animations[0];
    }
    if (std::find(animations.begin(), animations.end(), title) == animations.end())
        return fail.set(NotFound, "the .lottie has no animation \"" + title + "\"");
    for (const std::string dir : {"a/", "animations/"})
        if (zip.has(dir + title + ".json"))
            return zip.read(dir + title + ".json", json, error) ? true : fail.set(InvalidFile, error);
    return fail.set(InvalidFile, "the file of the animation \"" + title + "\" is missing in the .lottie");
}

bool Art::loadLottie(std::string&& text, bool expressions, Fail& fail)
{
    kind = Kind::Lottie;
    cleanUtf8(text);
    while (!text.empty() && text.back() == '\0')
        text.pop_back();
    Json j;
    std::string error;
    if (!j.parse(text, error))
        return fail.set(InvalidFile, error);
    const auto top = j.root();
    const double w = j.number(j.get(top, "w")), h = j.number(j.get(top, "h")), rate = j.number(j.get(top, "fr")), from = j.number(j.get(top, "ip")),
                 to = j.number(j.get(top, "op"));
    if (j.type(j.get(top, "layers")) != Json::Array)
        return fail.set(InvalidFile, "that JSON is no Lottie animation: it has no layers");
    if (!goodSize(w, h))
        return fail.set(InvalidFile, "the Lottie has no size");
    if (!(rate >= 0.01 && rate <= 1000) || !(to > from) || to - from > 1e6)
        return fail.set(InvalidFile, "the Lottie has no frames or an impossible speed");

    // Names of the layers, the ones inside the assets too
    std::set<std::string> seen;
    const auto layers = [&](std::uint32_t list) {
        for (auto n = j.first(list); n != Json::none; n = j.next(n))
        {
            const std::string name = j.string(j.get(n, "nm"));
            if (!name.empty() && seen.insert(name).second)
            {
                elements.push_back(name);
                ids.push_back(tvg::Accessor::id(name.c_str()));
            }
        }
    };
    layers(j.get(top, "layers"));
    for (auto n = j.first(j.get(top, "assets")); n != Json::none; n = j.next(n))
        layers(j.get(n, "layers"));
    // Slots: those with a value in the file, and those that a property asks for
    for (auto n = j.first(j.get(top, "slots")); n != Json::none; n = j.next(n))
        if (j.type(n) == Json::Object)
            slotDefaults[j.key(n)] = std::string(j.raw(j.get(n, "p")));
    std::vector<std::uint32_t> todo{top};
    while (!todo.empty())
    {
        const auto n = todo.back();
        todo.pop_back();
        for (auto c = j.first(n); c != Json::none; c = j.next(c))
            if (j.type(c) == Json::Object || j.type(c) == Json::Array)
                todo.push_back(c);
        const auto sid = j.get(n, "sid");
        if (j.type(sid) == Json::String)
            slotDefaults.emplace(j.string(sid), std::string());
    }
    for (const auto& s : slotDefaults)
        slots.push_back(s.first);

    gmvector_expressions = expressions; // ThorVG asks when it makes the loader
    animation.reset(tvg::LottieAnimation::gen());
    picture = animation->picture();
    if (!package.empty())
        picture->resolver([](tvg::Paint* p, const char* src, void* self) {
            const auto& me = *static_cast<Art*>(self);
            if (!src || p->type() != tvg::Type::Picture)
                return false;
            std::string name = src, bytes, err;
            const auto cut = name.find_last_of("/\\");
            if (cut != std::string::npos)
                name.erase(0, cut + 1);
            const auto dot = name.find_last_of('.');
            const std::string type = dot == std::string::npos ? "png" : name.substr(dot + 1);
            for (const std::string dir : {"i/", "images/"})
                if (me.zip.read(dir + name, bytes, err))
                    return static_cast<tvg::Picture*>(p)->load(bytes.data(), static_cast<std::uint32_t>(bytes.size()), type.c_str(), nullptr, true) == tvg::Result::Success;
            return false;
        }, this);
    root = tvg::Scene::gen();
    root->ref();
    root->add(picture);
    const bool ok = picture->load(text.c_str(), static_cast<std::uint32_t>(text.size()), "lot", nullptr, true) == tvg::Result::Success;
    gmvector_expressions = true;
    if (!ok)
        return fail.set(InvalidFile, "the Lottie can't be read");
    width = w;
    height = h;
    fps = rate;
    frames = animation->totalFrame();
    if (!(frames > 0))
        return fail.set(InvalidFile, "the Lottie has no frames");
    auto* lottie = static_cast<tvg::LottieAnimation*>(animation.get());
    for (std::uint32_t i = 0, n = std::min(lottie->markersCnt(), 10000u); i < n; ++i)
    {
        Marker m;
        float b = 0, e = 0;
        const char* name = lottie->marker(i, &b, &e);
        m.name = name ? name : "";
        m.start = std::clamp<double>(b, 0, frames);
        m.finish = std::clamp<double>(e, m.start, frames);
        markers.push_back(std::move(m));
    }
    return true;
}

// ---------------------------------------------------------------------------------------------------------------------
// Draw
// ---------------------------------------------------------------------------------------------------------------------

bool Art::render(int w, int h, double frame, bool& changed, Fail& fail)
{
    changed = false;
    if (w < 1 || h < 1)
        return fail.set(InvalidArgument, "a picture has at least 1 x 1 pixels");
    if (w > kMaxSide || h > kMaxSide)
        return fail.set(TooBig, "a picture has at most 8192 x 8192 pixels");
    if (kind == Kind::Lottie)
    {
        frame = std::isfinite(frame) ? std::clamp(frame, 0.0, frames) : 0;
        frame = std::round(frame * 100) / 100;
    }
    else
        frame = 0;
    if (w == bw && h == bh && frame == shown && !dirty)
        return true;

    if (!canvas)
    {
        canvas.reset(tvg::SwCanvas::gen(tvg::EngineOption::SmartRender));
        if (!canvas)
            return fail.set(Internal, "ThorVG can't draw");
        canvas->add(root);
        canvas->sync();
    }
    if (w != bw || h != bh)
    {
        std::vector<std::uint32_t> pixels(static_cast<std::size_t>(w) * static_cast<std::size_t>(h));
        bw = bh = 0;
        if (canvas->target(pixels.data(), static_cast<std::uint32_t>(w), static_cast<std::uint32_t>(w), static_cast<std::uint32_t>(h), tvg::ColorSpace::ABGR8888) != tvg::Result::Success)
            return fail.set(Internal, "ThorVG can't draw this size");
        back.swap(pixels);
        bw = w;
        bh = h;
        root->transform({static_cast<float>(w / width), 0, 0, 0, static_cast<float>(h / height), 0, 0, 0, 1});
    }
    // ThorVG draws again only where something moved, but it doesn't see every change of a colour: then everything
    const bool all = dirty || !changes.empty() || !swapped.empty();
    if (all && shown >= 0 &&
        canvas->target(back.data(), static_cast<std::uint32_t>(w), static_cast<std::uint32_t>(w), static_cast<std::uint32_t>(h), tvg::ColorSpace::ABGR8888) != tvg::Result::Success)
        return fail.set(Internal, "ThorVG can't draw this size");
    if (animation && frame != shown)
    {
        changesOff();
        animation->frame(static_cast<float>(frame));
        ready = false;
    }
    prepare();
    if (canvas->update() != tvg::Result::Success || canvas->draw(all) != tvg::Result::Success || canvas->sync() != tvg::Result::Success)
    {
        canvas->sync();
        bw = bh = 0; // everything again the next time
        shown = -1;
        return fail.set(Internal, "ThorVG couldn't draw this picture");
    }
    shown = frame;
    dirty = false;
    changed = true;
    ++version;
    return true;
}

// ---------------------------------------------------------------------------------------------------------------------
// Changes on top of the picture. Before ThorVG makes the next frame they come off: it must find its shapes as it left them
// ---------------------------------------------------------------------------------------------------------------------

void Art::find(int element, std::vector<tvg::Paint*>& out)
{
    out.clear();
    if (kind == Kind::Drawing)
    {
        const auto it = nodes.find(element);
        if (it != nodes.end())
            out.push_back(it->second.paint);
        return;
    }
    const auto i = static_cast<std::size_t>(element - 1);
    if (element < 1 || i >= elements.size())
        return;
    if (kind == Kind::Svg)
        out = svgPaints[i];
    else
    {
        const std::uint32_t id = ids[i];
        walk(picture, [&](tvg::Paint* p) {
            if (p->id == id && p != picture)
                out.push_back(p);
        });
    }
}

void Art::prepare()
{
    if (ready)
        return;
    changesOff();
    changesOn();
    ready = true;
}

void Art::changesOff()
{
    ready = false;
    for (auto it = undo.rbegin(); it != undo.rend(); ++it)
    {
        const Undo& u = *it;
        if (u.transform)
            u.paint->transform(u.m);
        if (u.opacity)
            u.paint->opacity(u.o);
        if (u.visible)
            u.paint->visible(u.v);
        if (tvg::Shape* s = shapeOf(u.paint))
        {
            if (u.fillWas)
                s->fill(u.fillWas);
            else if (u.fill)
                s->fill(u.f[0], u.f[1], u.f[2], u.f[3]);
            if (u.strokeWas)
                s->strokeFill(u.strokeWas);
            else if (u.stroke)
                s->strokeFill(u.s[0], u.s[1], u.s[2], u.s[3]);
            if (u.width)
                s->strokeWidth(u.w);
        }
        u.paint->unref();
    }
    undo.clear();
}

void Art::changesOn()
{
    if (changes.empty() && swapped.empty())
        return;
    tvg::Paint* top = picture ? static_cast<tvg::Paint*>(picture) : root;
    std::map<tvg::Paint*, std::size_t> at;
    const auto remember = [&](tvg::Paint* p) -> Undo& {
        const auto it = at.emplace(p, undo.size());
        if (it.second)
        {
            undo.emplace_back();
            undo.back().paint = p;
            p->ref();
        }
        return undo[it.first->second];
    };
    const auto keepFill = [&](tvg::Paint* p, tvg::Shape* s) {
        Undo& u = remember(p);
        if (u.fill)
            return;
        u.fill = true;
        if (const tvg::Fill* f = s->fill())
            u.fillWas = f->duplicate();
        else
            s->fill(&u.f[0], &u.f[1], &u.f[2], &u.f[3]);
    };
    const auto keepStroke = [&](tvg::Paint* p, tvg::Shape* s) {
        Undo& u = remember(p);
        if (u.stroke)
            return;
        u.stroke = true;
        if (const tvg::Fill* f = s->strokeFill())
            u.strokeWas = f->duplicate();
        else
            s->strokeFill(&u.s[0], &u.s[1], &u.s[2], &u.s[3]);
    };
    // a text draws again only when it is told
    const auto tell = [](tvg::Paint* p) {
        if (p->type() == tvg::Type::Text)
            PAINT(p)->mark(tvg::RenderUpdateFlag::Color);
    };

    if (!swapped.empty())
    {
        const auto swap = [this](std::uint8_t& r, std::uint8_t& g, std::uint8_t& b) {
            for (const ColourSwap& c : swapped)
                if (alike(c.from, r, g, b))
                {
                    r = c.to[0];
                    g = c.to[1];
                    b = c.to[2];
                    return true;
                }
            return false;
        };
        const auto gradient = [&](const tvg::Fill* f) -> tvg::Fill* {
            const tvg::Fill::ColorStop* stops = nullptr;
            const std::uint32_t n = f->colorStops(&stops);
            std::vector<tvg::Fill::ColorStop> now(stops, stops + n);
            bool any = false;
            for (auto& s : now)
                any = swap(s.r, s.g, s.b) || any;
            if (!any)
                return nullptr;
            tvg::Fill* d = f->duplicate();
            d->colorStops(now.data(), n);
            return d;
        };
        walk(top, [&](tvg::Paint* p) {
            tvg::Shape* s = shapeOf(p);
            if (!s)
                return;
            std::uint8_t r = 0, g = 0, b = 0, a = 0;
            if (const tvg::Fill* f = s->fill())
            {
                if (tvg::Fill* d = gradient(f))
                {
                    keepFill(p, s);
                    s->fill(d);
                    tell(p);
                }
            }
            else if (s->fill(&r, &g, &b, &a) == tvg::Result::Success && a && swap(r, g, b))
            {
                keepFill(p, s);
                s->fill(r, g, b, a);
                tell(p);
            }
            if (!(s->strokeWidth() > 0))
                return;
            if (const tvg::Fill* f = s->strokeFill())
            {
                if (tvg::Fill* d = gradient(f))
                {
                    keepStroke(p, s);
                    s->strokeFill(d);
                    tell(p);
                }
            }
            else if (s->strokeFill(&r, &g, &b, &a) == tvg::Result::Success && a && swap(r, g, b))
            {
                keepStroke(p, s);
                s->strokeFill(r, g, b, a);
                tell(p);
            }
        });
    }

    // First look where everything is, then move: an element moves in the picture's units, whatever happened to its parent
    struct Move
    {
        tvg::Paint* paint;
        tvg::Matrix m;
    };
    std::vector<Move> moves;
    std::vector<tvg::Paint*> paints;
    for (const auto& c : changes)
    {
        const Change& ch = c.second;
        if (!ch.moved)
            continue;
        find(c.first, paints);
        double px = ch.px, py = ch.py;
        if (!ch.pivot && !paints.empty())
        {
            Box box;
            Fail none;
            if (measure(c.first, box, none))
            {
                px = box.x + box.w / 2;
                py = box.y + box.h / 2;
            }
        }
        const double rad = ch.angle * -0.017453292519943295; // GameMaker turns against the clock
        const double cs = std::cos(rad), sn = std::sin(rad);
        const double a = cs * ch.sx, b = -sn * ch.sy, d = sn * ch.sx, e = cs * ch.sy;
        const tvg::Matrix t = {static_cast<float>(a), static_cast<float>(b), static_cast<float>(px + ch.dx - a * px - b * py),
                               static_cast<float>(d), static_cast<float>(e), static_cast<float>(py + ch.dy - d * px - e * py), 0, 0, 1};
        for (tvg::Paint* p : paints)
        {
            tvg::Matrix up = kIdentity, down = kIdentity;
            const tvg::Paint* q = p;
            for (int i = 0; i < 1000 && (q = q->parent()) != nullptr && q != top; ++i)
                up = mul(const_cast<tvg::Paint*>(q)->transform(), up);
            if (invert(up, down))
                moves.push_back({p, mul(mul(down, t), mul(up, p->transform()))});
        }
    }
    for (const Move& m : moves)
    {
        Undo& u = remember(m.paint);
        if (!u.transform)
        {
            u.transform = true;
            u.m = m.paint->transform();
        }
        m.paint->transform(m.m);
    }

    for (const auto& c : changes)
    {
        const Change& ch = c.second;
        if (ch.visible < 0 && ch.opacity < 0 && !ch.fill && !ch.stroke && ch.strokeWidth < 0)
            continue;
        find(c.first, paints);
        for (tvg::Paint* p : paints)
        {
            if (ch.visible >= 0)
            {
                Undo& u = remember(p);
                if (!u.visible)
                    u.v = p->visible();
                u.visible = true;
                p->visible(ch.visible != 0);
            }
            if (ch.opacity >= 0)
            {
                Undo& u = remember(p);
                if (!u.opacity)
                    u.o = p->opacity();
                u.opacity = true;
                p->opacity(static_cast<std::uint8_t>(u.o * ch.opacity / 255));
            }
            if (!ch.fill && !ch.stroke && ch.strokeWidth < 0)
                continue;
            walk(p, [&](tvg::Paint* q) {
                tvg::Shape* s = shapeOf(q);
                if (!s)
                    return;
                std::uint8_t r = 0, g = 0, b = 0, a = 0;
                if (ch.fill)
                {
                    const bool grad = s->fill() != nullptr;
                    s->fill(&r, &g, &b, &a);
                    if (grad || a)
                    {
                        keepFill(q, s);
                        s->fill(ch.fillColour[0], ch.fillColour[1], ch.fillColour[2], grad ? 255 : a);
                        tell(q);
                    }
                }
                if (!(s->strokeWidth() > 0))
                    return;
                if (ch.stroke)
                {
                    const bool grad = s->strokeFill() != nullptr;
                    a = 0;
                    s->strokeFill(&r, &g, &b, &a);
                    if (grad || a)
                    {
                        keepStroke(q, s);
                        s->strokeFill(ch.strokeColour[0], ch.strokeColour[1], ch.strokeColour[2], grad ? 255 : a);
                        tell(q);
                    }
                }
                if (ch.strokeWidth >= 0)
                {
                    Undo& u = remember(q);
                    if (!u.width)
                        u.w = s->strokeWidth();
                    u.width = true;
                    s->strokeWidth(ch.strokeWidth);
                    tell(q);
                }
            });
        }
    }
}

bool Art::change(int element, const Change& c, Fail& fail)
{
    if (kind == Kind::Drawing ? !nodes.count(element) : element < 1 || static_cast<std::size_t>(element) > elements.size())
        return fail.set(NotFound, "there is no such element");
    changesOff();
    if (c.visible < 0 && c.opacity < 0 && !c.fill && !c.stroke && c.strokeWidth < 0 && !c.moved)
        changes.erase(element);
    else
        changes[element] = c;
    dirty = true;
    return true;
}

void Art::swapColours(std::vector<ColourSwap> s)
{
    changesOff();
    swapped = std::move(s);
    dirty = true;
}

bool Art::elementBox(int element, Box& box, Fail& fail)
{
    prepare();
    return measure(element, box, fail);
}

bool Art::measure(int element, Box& box, Fail& fail)
{
    std::vector<tvg::Paint*> paints;
    find(element, paints);
    const tvg::Matrix m = root->transform();
    double x1 = 1e300, y1 = 1e300, x2 = -1e300, y2 = -1e300;
    for (tvg::Paint* p : paints)
    {
        float x = 0, y = 0, w = 0, h = 0;
        if (p->bounds(&x, &y, &w, &h) != tvg::Result::Success || !(w >= 0) || !(h >= 0) || !std::isfinite(x + y + w + h))
            continue;
        x1 = std::min<double>(x1, x);
        y1 = std::min<double>(y1, y);
        x2 = std::max<double>(x2, static_cast<double>(x) + w);
        y2 = std::max<double>(y2, static_cast<double>(y) + h);
    }
    if (x1 > x2)
        return fail.set(NothingDrawn, paints.empty() ? "the element isn't there in this frame" : "the element draws nothing");
    box = {x1 / m.e11, y1 / m.e22, (x2 - x1) / m.e11, (y2 - y1) / m.e22};
    return true;
}

bool Art::elementHit(int element, double x, double y, bool visibleOnly, bool& hit, Fail& fail)
{
    hit = false;
    if (bw == 0 || dirty)
    {
        int w = bw, h = bh;
        if (w == 0)
        {
            const double k = std::min(1.0, 1024 / std::max(width, height));
            w = std::max(1, static_cast<int>(std::ceil(width * k)));
            h = std::max(1, static_cast<int>(std::ceil(height * k)));
        }
        bool c = false;
        if (!render(w, h, shown < 0 ? 0 : shown, c, fail))
            return false;
    }
    const double px = std::floor(x * bw / width), py = std::floor(y * bh / height);
    if (!(px >= 0 && py >= 0 && px < bw && py < bh))
        return true;
    std::vector<tvg::Paint*> paints;
    find(element, paints);
    for (tvg::Paint* p : paints)
    {
        bool hidden = false;
        if (visibleOnly)
            for (const tvg::Paint* q = p; q; q = q->parent())
                hidden = hidden || !q->visible() || q->opacity() == 0;
        if (!hidden && p->intersects(static_cast<std::int32_t>(px), static_cast<std::int32_t>(py), 1, 1, visibleOnly))
        {
            hit = true;
            break;
        }
    }
    return true;
}

// ---------------------------------------------------------------------------------------------------------------------
// Slots and themes of Lottie files
// ---------------------------------------------------------------------------------------------------------------------

std::string slotColour(std::uint32_t c, double alpha)
{
    return "{\"a\":0,\"k\":[" + jsonNumber((c & 255) / 255.0) + "," + jsonNumber(((c >> 8) & 255) / 255.0) + "," + jsonNumber(((c >> 16) & 255) / 255.0) + "," +
           jsonNumber(alpha) + "]}";
}
std::string slotNumber(double v) { return "{\"a\":0,\"k\":" + jsonNumber(v) + "}"; }
std::string slotVector(double x, double y) { return "{\"a\":0,\"k\":[" + jsonNumber(x) + "," + jsonNumber(y) + "]}"; }

bool Art::applySlots(Fail& fail)
{
    auto* a = static_cast<tvg::LottieAnimation*>(animation.get());
    std::map<std::string, std::string> all = themeValues;
    for (const auto& s : slotValues)
        all[s.first] = s.second;
    std::string json = "{";
    for (const auto& s : all)
        json += (json.size() > 1 ? "," : "") + jsonQuote(s.first) + ":{\"p\":" + s.second + "}";
    json += "}";
    changesOff();
    a->apply(0);
    if (slotCode)
        a->del(slotCode);
    slotCode = 0;
    dirty = true;
    if (all.empty())
        return true;
    slotCode = a->gen(json.c_str());
    if (!slotCode || a->apply(slotCode) != tvg::Result::Success)
        return fail.set(InvalidArgument, "the slot can't take this value");
    return true;
}

bool Art::slotSet(const std::string& name, const std::string& given, Fail& fail)
{
    const std::string value = cleaned(given);
    if (kind != Kind::Lottie || !slotDefaults.count(name))
        return fail.set(NotFound, "there is no slot \"" + name + "\"");
    Json j;
    std::string error;
    if (!j.parse(value, error)) // ThorVG would take half of it
        return fail.set(InvalidArgument, error);
    if (j.type(j.root()) != Json::Object)
        return fail.set(InvalidArgument, "a slot is an object: {\"a\":0,\"k\":...}");
    std::map<std::string, std::string> was = slotValues;
    slotValues[name] = value;
    if (applySlots(fail))
        return true;
    slotValues = std::move(was);
    Fail none;
    applySlots(none);
    return false;
}

bool Art::slotText(const std::string& name, const std::string& text, Fail& fail)
{
    const auto it = slotDefaults.find(name);
    if (kind != Kind::Lottie || it == slotDefaults.end())
        return fail.set(NotFound, "there is no slot \"" + name + "\"");
    Json j;
    std::string error;
    const std::string value = it->second;
    std::vector<std::uint32_t> texts;
    if (!value.empty() && j.parse(value, error))
        for (auto k = j.first(j.get(j.root(), "k")); k != Json::none; k = j.next(k))
        {
            const auto t = j.get(j.get(k, "s"), "t");
            if (j.type(t) == Json::String)
                texts.push_back(t);
        }
    if (texts.empty())
        return fail.set(InvalidArgument, "the slot \"" + name + "\" is no text");
    std::string out;
    std::size_t at = 0;
    for (const auto t : texts)
    {
        const auto r = j.raw(t);
        const auto pos = static_cast<std::size_t>(r.data() - value.data());
        out.append(value, at, pos - at);
        out += jsonQuote(text);
        at = pos + r.size();
    }
    out.append(value, at, std::string::npos);
    return slotSet(name, out, fail);
}

bool Art::slotsJson(const std::string& json, Fail& fail)
{
    if (kind != Kind::Lottie || slotDefaults.empty())
        return fail.set(NotFound, "it has no slots");
    Json j;
    std::string error;
    if (!j.parse(json, error))
        return fail.set(InvalidArgument, error);
    if (j.type(j.root()) != Json::Object)
        return fail.set(InvalidArgument, "that JSON isn't a list of slots");
    std::map<std::string, std::string> now = slotValues;
    for (auto n = j.first(j.root()); n != Json::none; n = j.next(n))
    {
        const auto p = j.get(n, "p");
        if (!slotDefaults.count(j.key(n)))
            return fail.set(NotFound, "there is no slot \"" + j.key(n) + "\"");
        if (p == Json::none)
            return fail.set(InvalidArgument, "the slot \"" + j.key(n) + "\" has no value p");
        now[j.key(n)] = std::string(j.raw(p));
    }
    now.swap(slotValues);
    if (applySlots(fail))
        return true;
    slotValues = std::move(now);
    Fail none;
    applySlots(none);
    return false;
}

bool Art::slotsReset(Fail& fail)
{
    if (kind != Kind::Lottie)
        return fail.set(NotFound, "it has no slots");
    slotValues.clear();
    return applySlots(fail);
}

bool Art::theme(const std::string& name, Fail& fail)
{
    if (kind != Kind::Lottie || package.empty())
        return fail.set(NotFound, "only .lottie files have themes");
    std::map<std::string, std::string> values;
    if (!name.empty())
    {
        std::string text, error, file;
        for (const std::string dir : {"themes/", "t/"})
            if (zip.has(dir + name + ".json"))
                file = dir + name + ".json";
        if (file.empty())
            return fail.set(NotFound, "there is no theme \"" + name + "\"");
        Json j;
        if (!zip.read(file, text, error) || !j.parse(text, error))
            return fail.set(InvalidFile, "the theme: " + error);
        const auto numbers = [&j](std::uint32_t v) {
            if (j.type(v) != Json::Array)
                return jsonNumber(j.number(v));
            std::string s = "[";
            for (auto c = j.first(v); c != Json::none; c = j.next(c))
                s += (s.size() > 1 ? "," : "") + jsonNumber(j.number(c));
            return s + "]";
        };
        const auto stops = [&j](std::uint32_t v, int& count) {
            std::string colours, alphas;
            count = 0;
            for (auto c = j.first(v); c != Json::none; c = j.next(c), ++count)
            {
                const std::string at = jsonNumber(j.number(j.get(c, "offset")));
                colours += (count ? "," : "") + at;
                int k = 0;
                std::string alpha = "1";
                for (auto n = j.first(j.get(c, "color")); n != Json::none && k < 4; n = j.next(n), ++k)
                {
                    if (k < 3)
                        colours += "," + jsonNumber(j.number(n));
                    else
                        alpha = jsonNumber(j.number(n));
                }
                for (; k < 3; ++k)
                    colours += ",0";
                alphas += "," + at + "," + alpha;
            }
            return "[" + colours + alphas + "]";
        };
        for (auto r = j.first(j.get(j.root(), "rules")); r != Json::none; r = j.next(r))
        {
            const auto only = j.get(r, "animations");
            if (only != Json::none)
            {
                bool mine = false;
                for (auto n = j.first(only); n != Json::none; n = j.next(n))
                    mine = mine || j.string(n) == title;
                if (!mine)
                    continue;
            }
            const std::string slot = j.string(j.get(r, "id")), type = j.string(j.get(r, "type"));
            if (!slotDefaults.count(slot))
                continue;
            const auto v = j.get(r, "value"), keys = j.get(r, "keyframes");
            const bool gradient = type == "Gradient";
            if (type != "Color" && type != "Scalar" && type != "Position" && type != "Vector" && !gradient)
                continue;
            int count = 0;
            std::string k;
            if (v != Json::none)
                k = "\"a\":0,\"k\":" + (gradient ? stops(v, count) : numbers(v));
            else if (j.first(keys) != Json::none)
            {
                k = "\"a\":1,\"k\":[";
                bool first = true;
                for (auto n = j.first(keys); n != Json::none; n = j.next(n))
                {
                    const auto value = j.get(n, "value"), in = j.get(n, "inTangent"), out = j.get(n, "outTangent");
                    std::string s = gradient ? stops(value, count) : numbers(value);
                    if (s[0] != '[')
                        s = "[" + s + "]";
                    k += std::string(first ? "" : ",") + "{\"t\":" + jsonNumber(j.number(j.get(n, "frame"))) + ",\"s\":" + s;
                    if (j.type(in) == Json::Object && j.type(out) == Json::Object)
                        k += ",\"i\":" + std::string(j.raw(in)) + ",\"o\":" + std::string(j.raw(out));
                    if (j.truth(j.get(n, "hold")))
                        k += ",\"h\":1";
                    k += "}";
                    first = false;
                }
                k += "]";
            }
            else
                continue;
            values[slot] = gradient ? "{\"p\":" + std::to_string(count) + ",\"k\":{" + k + "}}" : "{" + k + "}";
        }
    }
    values.swap(themeValues);
    if (applySlots(fail))
        return true;
    themeValues = std::move(values);
    Fail none;
    applySlots(none);
    return fail.set(InvalidFile, "the theme can't be used");
}

} // namespace gmvector
