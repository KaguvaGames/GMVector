// Drawings that a game makes itself: shapes, groups, texts and pictures
#include "json.h"
#include "art.h"

#include "paints.h"
#include "tvgSvgPath.h"

#include <algorithm>
#include <cmath>
#include <cstring>

namespace gmvector
{

namespace
{

constexpr double kFar = 1e6; // coordinates stay below this

struct Reader
{
    const double* v;
    std::size_t n, i = 0;
    bool ok = true;
    double next()
    {
        if (i >= n || !std::isfinite(v[i]))
        {
            ok = false;
            return 0;
        }
        return v[i++];
    }
    float coord()
    {
        const double d = next();
        if (std::fabs(d) > kFar)
            ok = false;
        return static_cast<float>(d);
    }
    int whole(int low, int high)
    {
        const double d = next();
        if (d < low || d > high)
        {
            ok = false;
            return low;
        }
        return static_cast<int>(d);
    }
};

std::uint8_t byteOf(double v) { return static_cast<std::uint8_t>(std::lround(std::clamp(v, 0.0, 1.0) * 255)); }

struct Pen
{
    Path& p;
    tvg::Point first{0, 0}, last{0, 0};
    bool open = false;

    void move(float x, float y)
    {
        p.cmds.push_back(tvg::PathCommand::MoveTo);
        p.pts.push_back(first = last = {x, y});
        open = true;
    }
    void line(float x, float y)
    {
        p.cmds.push_back(tvg::PathCommand::LineTo);
        p.pts.push_back(last = {x, y});
    }
    void cubic(float a, float b, float c, float d, float x, float y)
    {
        p.cmds.push_back(tvg::PathCommand::CubicTo);
        p.pts.push_back({a, b});
        p.pts.push_back({c, d});
        p.pts.push_back(last = {x, y});
    }
    void close()
    {
        p.cmds.push_back(tvg::PathCommand::Close);
        last = first;
    }
    // Degrees as in GameMaker: 0 is right, 90 is up
    void arc(double cx, double cy, double rx, double ry, double from, double sweep, bool join)
    {
        sweep = std::clamp(sweep, -360.0, 360.0);
        const int parts = std::max(1, static_cast<int>(std::ceil(std::fabs(sweep) / 90 - 1e-9)));
        const double rad = -0.017453292519943295, step = sweep / parts * rad;
        const double k = 4.0 / 3.0 * std::tan(step / 4);
        double a = from * rad;
        const auto X = [&](double v) { return static_cast<float>(cx + v * rx); };
        const auto Y = [&](double v) { return static_cast<float>(cy + v * ry); };
        if (join && open)
            line(X(std::cos(a)), Y(std::sin(a)));
        else
            move(X(std::cos(a)), Y(std::sin(a)));
        for (int i = 0; i < parts; ++i, a += step)
        {
            const double c0 = std::cos(a), s0 = std::sin(a), c1 = std::cos(a + step), s1 = std::sin(a + step);
            cubic(X(c0 - k * s0), Y(s0 + k * c0), X(c1 + k * s1), Y(s1 - k * c1), X(c1), Y(s1));
        }
    }
};

tvg::Fill* gradientOf(const Ink& k)
{
    tvg::Fill* f = nullptr;
    if (k.kind == 2)
    {
        auto* g = tvg::LinearGradient::gen();
        g->linear(k.v[0], k.v[1], k.v[2], k.v[3]);
        f = g;
    }
    else if (k.kind == 3)
    {
        auto* g = tvg::RadialGradient::gen();
        g->radial(k.v[0], k.v[1], k.v[2], k.v[3], k.v[4], k.v[5]);
        f = g;
    }
    else
    {
        auto* g = tvg::ConicGradient::gen();
        g->conic(k.v[0], k.v[1], k.v[2]);
        f = g;
    }
    f->colorStops(k.stops.data(), static_cast<std::uint32_t>(k.stops.size()));
    f->spread(static_cast<tvg::FillSpread>(k.spread));
    return f;
}

void putPath(tvg::Shape* s, const Path& p)
{
    s->reset();
    if (!p.cmds.empty())
        s->appendPath(p.cmds.data(), static_cast<std::uint32_t>(p.cmds.size()), p.pts.data(), static_cast<std::uint32_t>(p.pts.size()));
}

void putStyle(tvg::Shape* s, const Style& st)
{
    if (st.fill.kind > 1)
        s->fill(gradientOf(st.fill));
    else
        s->fill(st.fill.r, st.fill.g, st.fill.b, st.fill.kind ? st.fill.a : 0);
    s->fillRule(st.evenOdd ? tvg::FillRule::EvenOdd : tvg::FillRule::NonZero);
    s->strokeWidth(st.stroke.kind ? st.width : 0);
    if (st.stroke.kind > 1)
        s->strokeFill(gradientOf(st.stroke));
    else
        s->strokeFill(st.stroke.r, st.stroke.g, st.stroke.b, st.stroke.kind ? st.stroke.a : 0);
    s->strokeCap(static_cast<tvg::StrokeCap>(st.cap));
    s->strokeJoin(static_cast<tvg::StrokeJoin>(st.join));
    s->strokeMiterlimit(st.miter);
    s->strokeDash(st.dash.empty() ? nullptr : st.dash.data(), static_cast<std::uint32_t>(st.dash.size()), st.dashOffset);
    s->trimpath(st.trimStart, st.trimEnd, true);
    s->order(st.strokeFirst);
}

} // namespace

// ---------------------------------------------------------------------------------------------------------------------
// What GML sends: rows of numbers. The same as in GMVector_Tools.gml
// ---------------------------------------------------------------------------------------------------------------------

bool readPath(const double* v, std::size_t n, Path& out, Fail& fail)
{
    Reader r{v, n};
    Pen pen{out};
    while (r.ok && r.i < n)
    {
        const int op = r.whole(0, 8);
        if (op >= 2 && op <= 4 && !pen.open)
            return fail.set(InvalidArgument, "a path must begin with move, or with a whole form such as rect");
        switch (op)
        {
        case 0:
            if (pen.open)
                pen.close();
            break;
        case 1:
        {
            const float x = r.coord(), y = r.coord();
            pen.move(x, y);
            break;
        }
        case 2:
        {
            const float x = r.coord(), y = r.coord();
            pen.line(x, y);
            break;
        }
        case 3:
        {
            float c[6];
            for (float& f : c)
                f = r.coord();
            pen.cubic(c[0], c[1], c[2], c[3], c[4], c[5]);
            break;
        }
        case 4: // one control point
        {
            const float cx = r.coord(), cy = r.coord(), x = r.coord(), y = r.coord();
            const tvg::Point p = pen.last;
            pen.cubic(p.x + (cx - p.x) * 2 / 3, p.y + (cy - p.y) * 2 / 3, x + (cx - x) * 2 / 3, y + (cy - y) * 2 / 3, x, y);
            break;
        }
        case 5: // arc: middle, radii, from, sweep, join
        {
            const float cx = r.coord(), cy = r.coord(), rx = r.coord(), ry = r.coord(), from = r.coord(), sweep = r.coord();
            pen.arc(cx, cy, rx, ry, from, sweep, r.next() != 0);
            break;
        }
        case 6: // rect: x, y, w, h, corner
        {
            const float x = r.coord(), y = r.coord(), w = r.coord(), h = r.coord();
            const float c = std::min(std::max(0.0f, r.coord()), std::min(std::fabs(w), std::fabs(h)) / 2);
            if (c > 0 && w > 0 && h > 0)
            {
                const float k = c * 0.447715f;
                pen.move(x + c, y);
                pen.line(x + w - c, y);
                pen.cubic(x + w - k, y, x + w, y + k, x + w, y + c);
                pen.line(x + w, y + h - c);
                pen.cubic(x + w, y + h - k, x + w - k, y + h, x + w - c, y + h);
                pen.line(x + c, y + h);
                pen.cubic(x + k, y + h, x, y + h - k, x, y + h - c);
                pen.line(x, y + c);
                pen.cubic(x, y + k, x + k, y, x + c, y);
            }
            else
            {
                pen.move(x, y);
                pen.line(x + w, y);
                pen.line(x + w, y + h);
                pen.line(x, y + h);
            }
            pen.close();
            break;
        }
        case 7: // ellipse: middle, radii
        {
            const float cx = r.coord(), cy = r.coord(), rx = r.coord(), ry = r.coord();
            pen.arc(cx, cy, rx, ry, 0, 360, false);
            pen.close();
            break;
        }
        default: // the text of an SVG path inside is read elsewhere
            return fail.set(InvalidArgument, "the path is wrong");
        }
    }
    if (!r.ok)
        return fail.set(InvalidArgument, "the path has a number that is missing, not finite or beyond 1000000");
    return true;
}

bool readPath(const std::string& svg, Path& out, Fail& fail)
{
    std::size_t i = 0;
    while (i < svg.size() && static_cast<unsigned char>(svg[i]) <= 32)
        ++i;
    if (i == svg.size())
        return true;
    if (svg[i] != 'M' && svg[i] != 'm')
        return fail.set(InvalidArgument, "the text of a path must begin with M");
    if (svg.find('\0') != std::string::npos)
        return fail.set(InvalidArgument, "the text of the path is wrong");
    tvg::RenderPath p;
    if (!::svgPathToShape(svg.c_str(), p) || p.cmds.count == 0)
        return fail.set(InvalidArgument, "the text of the path is wrong");
    for (std::uint32_t k = 0; k < p.pts.count; ++k)
        if (!(std::fabs(p.pts[k].x) <= kFar) || !(std::fabs(p.pts[k].y) <= kFar))
            return fail.set(InvalidArgument, "the path has a number that isn't finite or beyond 1000000");
    out.cmds.assign(p.cmds.data, p.cmds.data + p.cmds.count);
    out.pts.assign(p.pts.data, p.pts.data + p.pts.count);
    return true;
}

bool readStyle(const double* v, std::size_t n, Style& s, Fail& fail)
{
    Reader r{v, n};
    const auto colour = [&r](std::uint8_t& cr, std::uint8_t& cg, std::uint8_t& cb, std::uint8_t& ca) {
        const auto c = static_cast<std::uint32_t>(r.whole(0, 0xffffff));
        cr = static_cast<std::uint8_t>(c & 255);
        cg = static_cast<std::uint8_t>((c >> 8) & 255);
        cb = static_cast<std::uint8_t>((c >> 16) & 255);
        ca = byteOf(r.next());
    };
    const auto ink = [&](Ink& k) {
        k.kind = r.whole(0, 4);
        if (k.kind == 1)
            colour(k.r, k.g, k.b, k.a);
        if (k.kind < 2)
            return;
        for (float& f : k.v)
            f = r.coord();
        if (k.kind == 3)
        {
            k.v[2] = std::max(k.v[2], 0.0f);
            k.v[5] = std::max(k.v[5], 0.0f);
        }
        k.spread = r.whole(0, 2);
        const int count = r.whole(0, 256);
        for (int i = 0; i < count && r.ok; ++i)
        {
            tvg::Fill::ColorStop c{};
            c.offset = static_cast<float>(std::clamp(r.next(), 0.0, 1.0));
            if (!k.stops.empty())
                c.offset = std::max(c.offset, k.stops.back().offset);
            colour(c.r, c.g, c.b, c.a);
            k.stops.push_back(c);
        }
        if (k.stops.empty())
            r.ok = false;
    };
    ink(s.fill);
    ink(s.stroke);
    s.width = std::max(0.0f, r.coord());
    s.cap = r.whole(0, 2);
    s.join = r.whole(0, 2);
    s.miter = std::max(1.0f, r.coord());
    s.trimStart = static_cast<float>(std::clamp(r.next(), -100.0, 100.0));
    s.trimEnd = static_cast<float>(std::clamp(r.next(), -100.0, 100.0));
    s.evenOdd = r.next() != 0;
    s.strokeFirst = r.next() != 0;
    s.dashOffset = r.coord();
    const int dashes = r.whole(0, 64);
    double total = 0;
    for (int i = 0; i < dashes && r.ok; ++i)
    {
        s.dash.push_back(std::max(0.0f, r.coord()));
        total += s.dash.back();
    }
    if (dashes % 2 == 1) // as in SVG: an odd list counts twice
        s.dash.insert(s.dash.end(), s.dash.begin(), s.dash.begin() + dashes);
    if (total < 0.01)
        s.dash.clear();
    if (!r.ok || r.i != n)
        return fail.set(InvalidArgument, "the style has a wrong value: colours are 0 to 0xffffff, a gradient needs at least one colour, numbers must be finite");
    return true;
}

// ---------------------------------------------------------------------------------------------------------------------
// Elements
// ---------------------------------------------------------------------------------------------------------------------

Art::Node* Art::node(int id, Fail& fail)
{
    if (kind != Kind::Drawing)
    {
        fail.set(InvalidArgument, "only drawings (vectorart_create) can be drawn on");
        return nullptr;
    }
    const auto it = nodes.find(id);
    if (it == nodes.end())
    {
        fail.set(NotFound, "there is no element " + std::to_string(id));
        return nullptr;
    }
    return &it->second;
}

bool Art::place(int id, int parent, tvg::Paint* paint, Fail& fail)
{
    tvg::Scene* into = root;
    bool ok = kind == Kind::Drawing ? true : fail.set(InvalidArgument, "only drawings (vectorart_create) can be drawn on");
    if (ok && nodes.size() >= kMaxElements)
        ok = fail.set(TooBig, "a drawing has at most 100000 elements");
    if (ok && parent != 0)
    {
        const Node* n = node(parent, fail);
        int depth = 0;
        for (int q = parent; q != 0 && depth < 200; ++depth)
            q = nodes.count(q) ? nodes[q].parent : 0;
        if (!n)
            ok = false;
        else if (n->paint->type() != tvg::Type::Scene)
            ok = fail.set(InvalidArgument, "the parent must be a group");
        else if (depth >= 100)
            ok = fail.set(TooBig, "groups can be nested 100 deep");
        else
            into = static_cast<tvg::Scene*>(n->paint);
    }
    if (!ok)
    {
        tvg::Paint::rel(paint);
        return false;
    }
    changesOff();
    paint->ref();
    into->add(paint);
    Node n;
    n.paint = paint;
    n.parent = parent;
    nodes[id] = n;
    dirty = true;
    return true;
}

bool Art::addShape(int id, int parent, const Path& path, const Style& style, Fail& fail)
{
    auto* s = tvg::Shape::gen();
    putPath(s, path);
    putStyle(s, style);
    return place(id, parent, s, fail);
}

bool Art::changeShape(int id, const Path* path, const Style* style, Fail& fail)
{
    Node* n = node(id, fail);
    if (!n)
        return false;
    changesOff();
    if (n->paint->type() == tvg::Type::Shape)
    {
        auto* s = static_cast<tvg::Shape*>(n->paint);
        if (path)
            putPath(s, *path);
        if (style)
            putStyle(s, *style);
    }
    else if (n->paint->type() == tvg::Type::Text && !path && style)
    {
        auto* t = static_cast<tvg::Text*>(n->paint);
        if (style->fill.kind > 1)
            t->fill(gradientOf(style->fill));
        else
        {
            t->fill(style->fill.r, style->fill.g, style->fill.b);
            t->opacity(style->fill.kind ? style->fill.a : 0);
        }
        t->outline(style->stroke.kind ? style->width : 0, style->stroke.r, style->stroke.g, style->stroke.b);
    }
    else
        return fail.set(InvalidArgument, "only shapes have a path, and only shapes and texts a style");
    dirty = true;
    return true;
}

bool Art::addGroup(int id, int parent, Fail& fail) { return place(id, parent, tvg::Scene::gen(), fail); }

bool Art::addText(int id, int parent, const std::string& text, const std::string& font, const TextLook& k, const Style& style, Fail& fail)
{
    auto* t = tvg::Text::gen();
    if (t->font(font.empty() ? nullptr : font.c_str()) != tvg::Result::Success)
    {
        tvg::Paint::rel(t);
        return fail.set(NotFound, font.empty() ? "add a font first: vectorart_font_add" : "there is no font with the name \"" + font + "\"");
    }
    t->size(k.size * 0.75f); // ThorVG counts in points
    t->text(cleaned(text).c_str());
    t->align(k.alignX, k.alignY);
    if (k.boxW > 0 || k.boxH > 0)
        t->layout(k.boxW, k.boxH);
    t->wrap(static_cast<tvg::TextWrap>(k.wrap));
    t->spacing(k.letter, k.line);
    if (k.italic != 0)
        t->italic(k.italic);
    t->translate(k.x, k.y);
    if (!place(id, parent, t, fail))
        return false;
    return changeShape(id, nullptr, &style, fail);
}

bool Art::changeText(int id, const std::string& text, Fail& fail)
{
    Node* n = node(id, fail);
    if (!n)
        return false;
    if (n->paint->type() != tvg::Type::Text)
        return fail.set(InvalidArgument, "the element is no text");
    changesOff();
    static_cast<tvg::Text*>(n->paint)->text(cleaned(text).c_str());
    dirty = true;
    return true;
}

bool Art::addPicture(int id, int parent, const unsigned char* d, std::size_t size, const float box[4], Fail& fail)
{
    const auto starts = [&](const char* s, std::size_t n, std::size_t at = 0) { return size >= at + n && std::memcmp(d + at, s, n) == 0; };
    const char* type = nullptr;
    if (size > kMaxFile)
        return fail.set(TooBig, "the picture is bigger than 64 MB");
    if (starts("\x89PNG\r\n\x1a\n", 8))
        type = "png";
    else if (starts("\xff\xd8\xff", 3))
        type = "jpg";
    else if (starts("RIFF", 4) && starts("WEBP", 4, 8))
        type = "webp";
    if (!type)
        return fail.set(InvalidFile, "that is no PNG, JPEG or WebP picture");
    if (starts("\x89PNG", 4) && size > 24)
    {
        const auto side = [&](std::size_t at) { return d[at] * 16777216u + d[at + 1] * 65536u + d[at + 2] * 256u + d[at + 3]; };
        if (side(16) > 16384 || side(20) > 16384)
            return fail.set(TooBig, "the picture has more than 16384 pixels on a side");
    }
    auto* p = tvg::Picture::gen();
    float w = 0, h = 0;
    // it only reads the size at first: load() of its insides brings the pixels, and there are none when they are damaged
    const auto whole = [p] {
        auto* i = static_cast<tvg::PictureImpl*>(p);
        i->load();
        return i->bitmap && i->bitmap->data;
    };
    if (p->load(reinterpret_cast<const char*>(d), static_cast<std::uint32_t>(size), type, nullptr, true) != tvg::Result::Success || p->size(&w, &h) != tvg::Result::Success ||
        !(w > 0) || !(h > 0) || !whole())
    {
        tvg::Paint::rel(p);
        return fail.set(InvalidFile, "the picture is damaged");
    }
    // 0: its own size, or the side that keeps its form
    float bw2 = box[2], bh2 = box[3];
    if (bw2 <= 0 && bh2 <= 0)
        bw2 = w, bh2 = h;
    else if (bw2 <= 0)
        bw2 = w * bh2 / h;
    else if (bh2 <= 0)
        bh2 = h * bw2 / w;
    p->transform({bw2 / w, 0, box[0], 0, bh2 / h, box[1], 0, 0, 1});
    return place(id, parent, p, fail);
}

bool Art::clip(int id, const Path* path, bool evenOdd, Fail& fail)
{
    Node* n = node(id, fail);
    if (!n)
        return false;
    changesOff();
    tvg::Shape* s = nullptr;
    if (path)
    {
        s = tvg::Shape::gen();
        putPath(s, *path);
        s->fill(255, 255, 255, 255);
        s->fillRule(evenOdd ? tvg::FillRule::EvenOdd : tvg::FillRule::NonZero);
    }
    n->paint->clip(s);
    dirty = true;
    return true;
}

bool Art::mask(int id, int by, int method, Fail& fail)
{
    Node* n = node(id, fail);
    if (!n)
        return false;
    if (method < 0 || method > static_cast<int>(tvg::MaskMethod::Darken))
        return fail.set(InvalidArgument, "there is no such way to mask");
    if (n->maskOf)
        return fail.set(InvalidArgument, "the element is a mask itself");
    changesOff();
    if (by == 0 || method == 0)
    {
        n->paint->mask(nullptr, tvg::MaskMethod::None);
        if (n->maskedBy)
            forget(n->maskedBy);
        n->maskedBy = 0;
        dirty = true;
        return true;
    }
    Node* m = node(by, fail);
    if (!m)
        return false;
    if (m->maskOf)
        return fail.set(InvalidArgument, "that element is a mask already");
    for (int q = id; q != 0; q = nodes[q].parent)
        if (q == by)
            return fail.set(InvalidArgument, "an element can't be masked by itself or a group that holds it");
    // out of the drawing: a mask isn't drawn
    tvg::Scene* from = m->parent ? static_cast<tvg::Scene*>(nodes[m->parent].paint) : root;
    from->remove(m->paint);
    n->paint->mask(nullptr, tvg::MaskMethod::None);
    if (n->maskedBy)
        forget(n->maskedBy);
    n->paint->mask(m->paint, static_cast<tvg::MaskMethod>(method));
    n->maskedBy = by;
    m->maskOf = id;
    m->parent = 0;
    dirty = true;
    return true;
}

bool Art::blend(int id, int mode, Fail& fail)
{
    Node* n = node(id, fail);
    if (!n)
        return false;
    if (mode < 0 || mode > static_cast<int>(tvg::BlendMethod::Add))
        return fail.set(InvalidArgument, "there is no such blend mode");
    changesOff();
    n->paint->blend(static_cast<tvg::BlendMethod>(mode));
    dirty = true;
    return true;
}

bool Art::effect(int id, int which, const double* v, std::size_t n, Fail& fail)
{
    Node* e = node(id, fail);
    if (!e)
        return false;
    if (e->paint->type() != tvg::Type::Scene)
        return fail.set(InvalidArgument, "only groups can have effects");
    Reader r{v, n};
    auto* s = static_cast<tvg::Scene*>(e->paint);
    changesOff();
    if (which == 0)
        s->add(tvg::SceneEffect::Clear);
    else if (which == 1) // blur: how much
    {
        const double sigma = std::clamp(r.next(), 0.0, 200.0);
        if (r.ok && sigma > 0)
            s->add(tvg::SceneEffect::GaussianBlur, sigma, 0, 0, 80);
    }
    else if (which == 2) // shadow: colour, alpha, dx, dy, blur
    {
        const int c = r.whole(0, 0xffffff);
        const int a = byteOf(r.next());
        const double dx = r.coord(), dy = r.coord(), sigma = std::clamp(r.next(), 0.0, 200.0);
        // ThorVG: an angle from up, with the clock
        const double angle = std::fmod(std::atan2(dx, -dy) * 57.29577951308232 + 360, 360);
        if (r.ok)
            s->add(tvg::SceneEffect::DropShadow, c & 255, (c >> 8) & 255, (c >> 16) & 255, a, angle, std::hypot(dx, dy), std::max(0.01, sigma), 80);
    }
    else
        return fail.set(InvalidArgument, "there is no such effect");
    dirty = true;
    return r.ok ? true : fail.set(InvalidArgument, "the effect has a wrong value");
}

// Drops the numbers of an element and of everything in it
void Art::forget(int id)
{
    std::vector<int> list{id};
    for (std::size_t i = 0; i < list.size(); ++i)
        for (const auto& n : nodes)
            if (n.second.parent == list[i] || n.second.maskOf == list[i])
                list.push_back(n.first);
    for (const int i : list)
    {
        const auto it = nodes.find(i);
        if (it == nodes.end())
            continue;
        it->second.paint->unref();
        nodes.erase(it);
        changes.erase(i);
    }
}

bool Art::remove(int id, Fail& fail)
{
    if (kind != Kind::Drawing)
        return fail.set(InvalidArgument, "only drawings (vectorart_create) can be drawn on");
    if (id == 0)
    {
        changesOff();
        root->remove();
        for (auto& n : nodes)
            n.second.paint->unref();
        nodes.clear();
        changes.clear();
        dirty = true;
        return true;
    }
    Node* n = node(id, fail);
    if (!n)
        return false;
    changesOff();
    if (n->maskOf)
        return mask(n->maskOf, 0, 0, fail);
    tvg::Scene* from = n->parent ? static_cast<tvg::Scene*>(nodes[n->parent].paint) : root;
    from->remove(n->paint);
    forget(id);
    dirty = true;
    return true;
}

} // namespace gmvector
