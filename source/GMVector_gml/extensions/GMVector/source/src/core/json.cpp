#include "json.h"

#include <cmath>
#include <cstdio>

namespace gmvector
{

namespace
{
bool isSpace(char c) { return c == ' ' || c == '\t' || c == '\n' || c == '\r'; }
bool isDigit(char c) { return c >= '0' && c <= '9'; }
int hexDigit(char c)
{
    if (isDigit(c)) return c - '0';
    if (c >= 'a' && c <= 'f') return c - 'a' + 10;
    if (c >= 'A' && c <= 'F') return c - 'A' + 10;
    return -1;
}
} // namespace

void cleanUtf8(std::string& s)
{
    for (std::size_t i = 0; i < s.size();)
    {
        const auto at = [&s, i](std::size_t k) { return static_cast<unsigned char>(s[i + k]); };
        const unsigned c = at(0);
        const std::size_t n = c < 0x80 ? 1 : c >= 0xc2 && c < 0xe0 ? 2 : c >= 0xe0 && c < 0xf0 ? 3 : c >= 0xf0 && c < 0xf5 ? 4 : 0;
        bool good = n > 0 && i + n <= s.size();
        for (std::size_t k = 1; good && k < n; ++k)
            good = (at(k) & 0xc0) == 0x80;
        if (good && n > 2) // too long for what it says, half of a pair, or beyond the last letter
            good = !(c == 0xe0 && at(1) < 0xa0) && !(c == 0xed && at(1) >= 0xa0) && !(c == 0xf0 && at(1) < 0x90) && !(c == 0xf4 && at(1) >= 0x90);
        if (!good)
            s[i] = '?';
        i += good ? n : 1;
    }
}
std::string cleaned(std::string s)
{
    cleanUtf8(s);
    return s;
}

void appendUtf8(std::string& s, std::uint32_t c)
{
    const auto put = [&s](std::uint32_t b) { s.push_back(static_cast<char>(static_cast<unsigned char>(b))); };
    if (c < 0x80)
        put(c);
    else if (c < 0x800)
    {
        put(0xc0 | (c >> 6));
        put(0x80 | (c & 63));
    }
    else if (c < 0x10000)
    {
        put(0xe0 | (c >> 12));
        put(0x80 | ((c >> 6) & 63));
        put(0x80 | (c & 63));
    }
    else
    {
        put(0xf0 | (c >> 18));
        put(0x80 | ((c >> 12) & 63));
        put(0x80 | ((c >> 6) & 63));
        put(0x80 | (c & 63));
    }
}

double readNumber(const char* p, const char* end, const char** stop)
{
    bool minus = false;
    if (p < end && (*p == '-' || *p == '+'))
        minus = *p++ == '-';
    double v = 0;
    int shift = 0;
    for (; p < end && isDigit(*p); ++p)
        v = v * 10 + (*p - '0');
    if (p < end && *p == '.')
        for (++p; p < end && isDigit(*p); ++p, --shift)
            v = v * 10 + (*p - '0');
    if (p < end && (*p == 'e' || *p == 'E'))
    {
        const char* q = p + 1;
        bool less = false;
        if (q < end && (*q == '-' || *q == '+'))
            less = *q++ == '-';
        if (q < end && isDigit(*q))
        {
            int e = 0;
            for (; q < end && isDigit(*q); ++q)
                if (e < 10000)
                    e = e * 10 + (*q - '0');
            shift += less ? -e : e;
            p = q;
        }
    }
    if (stop)
        *stop = p;
    if (shift)
        v *= std::pow(10.0, shift);
    return minus ? -v : v;
}

bool Json::parse(std::string_view text, std::string& error)
{
    src = text;
    nodes.clear();
    const auto n = static_cast<std::uint32_t>(text.size());
    std::uint32_t i = 0;
    std::vector<std::uint32_t> stack; // open objects and arrays
    std::vector<std::uint32_t> last;  // their last child
    const auto bad = [&](const char* what) {
        char place[64];
        std::snprintf(place, sizeof place, " at byte %u", static_cast<unsigned>(i));
        error = std::string("not proper JSON: ") + what + place;
        nodes.clear();
        return false;
    };
    const auto space = [&] {
        while (i < n && isSpace(src[i]))
            ++i;
    };
    const auto string = [&](std::uint32_t& b, std::uint32_t& e) {
        b = ++i;
        for (; i < n && src[i] != '"'; ++i)
        {
            if (static_cast<unsigned char>(src[i]) < 32 && src[i] != '\t' && src[i] != '\n' && src[i] != '\r')
                return false;
            if (src[i] == '\\')
            {
                if (++i >= n)
                    return false;
                if (src[i] == 'u')
                {
                    if (n - i < 5)
                        return false;
                    for (int k = 1; k <= 4; ++k)
                        if (hexDigit(src[i + static_cast<std::uint32_t>(k)]) < 0)
                            return false;
                    i += 4;
                }
                else if (std::string_view("\"\\/bfnrt").find(src[i]) == std::string_view::npos)
                    return false;
            }
        }
        if (i >= n)
            return false;
        e = i++;
        return true;
    };

    if (n >= 3 && src.substr(0, 3) == "\xef\xbb\xbf")
        i = 3;
    space();
    bool wantValue = true; // else: a comma or the end of the open one
    for (;;)
    {
        space();
        if (wantValue)
        {
            Node node;
            if (i >= n)
                return bad("it ends too early");
            if (!stack.empty() && nodes[stack.back()].type == Object)
            {
                if (src[i] != '"' || !string(node.keyBegin, node.keyEnd))
                    return bad("a name is wrong");
                space();
                if (i >= n || src[i] != ':')
                    return bad("a colon is missing");
                ++i;
                space();
                if (i >= n)
                    return bad("it ends too early");
            }
            node.begin = i;
            const char c = src[i];
            bool open = false;
            if (c == '{' || c == '[')
            {
                node.type = c == '{' ? Object : Array;
                open = true;
                ++i;
            }
            else if (c == '"')
            {
                node.type = String;
                std::uint32_t b = 0, e = 0;
                if (!string(b, e))
                    return bad("a string is wrong");
            }
            else if (c == '-' || isDigit(c))
            {
                node.type = Number;
                if (c == '-' && (i + 1 >= n || !isDigit(src[i + 1])))
                    return bad("a number is wrong");
                const char* stop = nullptr;
                const double v = readNumber(src.data() + i, src.data() + n, &stop);
                if (!std::isfinite(v))
                    return bad("a number is too big");
                i = static_cast<std::uint32_t>(stop - src.data());
            }
            else if (src.substr(i, 4) == "true" || src.substr(i, 4) == "null")
            {
                node.type = c == 't' ? Bool : Null;
                i += 4;
            }
            else if (src.substr(i, 5) == "false")
            {
                node.type = Bool;
                i += 5;
            }
            else
                return bad("something unknown is there");
            node.end = i;
            const auto at = static_cast<std::uint32_t>(nodes.size());
            nodes.push_back(node);
            if (!stack.empty())
            {
                if (last.back() == none)
                    nodes[stack.back()].child = at;
                else
                    nodes[last.back()].next = at;
                last.back() = at;
            }
            if (open)
            {
                if (stack.size() >= static_cast<std::size_t>(kMaxDepth))
                    return bad("it is nested too deep");
                stack.push_back(at);
                last.push_back(none);
                space();
                if (i < n && src[i] == (nodes[at].type == Object ? '}' : ']'))
                    wantValue = false;
                continue;
            }
            wantValue = false;
            if (stack.empty())
                break;
            continue;
        }
        if (i >= n)
            return bad("it ends too early");
        const bool object = nodes[stack.back()].type == Object;
        if (src[i] == ',')
        {
            ++i;
            wantValue = true;
        }
        else if (src[i] == (object ? '}' : ']'))
        {
            nodes[stack.back()].end = ++i;
            stack.pop_back();
            last.pop_back();
            if (stack.empty())
                break;
        }
        else
            return bad("a comma is missing");
    }
    space();
    while (i < n && src[i] == '\0') // some files end with it
        ++i;
    if (i != n)
        return bad("there is more after its end");
    return true;
}

std::string Json::unescape(std::uint32_t i, std::uint32_t end) const
{
    std::string s;
    s.reserve(end - i);
    while (i < end)
    {
        const char c = src[i++];
        if (c != '\\')
        {
            s.push_back(c);
            continue;
        }
        const char e = src[i++];
        switch (e)
        {
        case 'b': s.push_back('\b'); break;
        case 'f': s.push_back('\f'); break;
        case 'n': s.push_back('\n'); break;
        case 'r': s.push_back('\r'); break;
        case 't': s.push_back('\t'); break;
        case 'u':
        {
            const auto four = [&] {
                std::uint32_t v = 0;
                for (int k = 0; k < 4 && i < end; ++k)
                    v = v * 16 + static_cast<std::uint32_t>(hexDigit(src[i++]));
                return v;
            };
            std::uint32_t v = four();
            if (v >= 0xd800 && v < 0xdc00 && end - i >= 6 && src[i] == '\\' && src[i + 1] == 'u')
            {
                i += 2;
                const std::uint32_t low = four();
                v = low >= 0xdc00 && low < 0xe000 ? 0x10000 + ((v - 0xd800) << 10) + (low - 0xdc00) : 0xfffd;
            }
            if ((v >= 0xd800 && v < 0xe000) || v == 0)
                v = 0xfffd;
            appendUtf8(s, v);
            break;
        }
        default: s.push_back(e);
        }
    }
    return s;
}

std::uint32_t Json::get(std::uint32_t object, std::string_view key) const
{
    if (type(object) != Object)
        return none;
    for (std::uint32_t c = nodes[object].child; c != none; c = nodes[c].next)
        if (src.substr(nodes[c].keyBegin, nodes[c].keyEnd - nodes[c].keyBegin) == key)
            return c;
    return none;
}
std::string Json::key(std::uint32_t n) const { return n == none ? std::string() : unescape(nodes[n].keyBegin, nodes[n].keyEnd); }
std::string Json::string(std::uint32_t n, std::string_view otherwise) const
{
    return type(n) == String ? unescape(nodes[n].begin + 1, nodes[n].end - 1) : std::string(otherwise);
}
double Json::number(std::uint32_t n, double otherwise) const
{
    return type(n) == Number ? readNumber(src.data() + nodes[n].begin, src.data() + nodes[n].end, nullptr) : otherwise;
}
bool Json::truth(std::uint32_t n, bool otherwise) const { return type(n) == Bool ? src[nodes[n].begin] == 't' : otherwise; }
std::string_view Json::raw(std::uint32_t n) const
{
    return n == none ? std::string_view() : src.substr(nodes[n].begin, nodes[n].end - nodes[n].begin);
}

std::string jsonQuote(std::string_view s)
{
    std::string r = "\"";
    for (const char c : s)
    {
        if (c == '"' || c == '\\')
        {
            r.push_back('\\');
            r.push_back(c);
        }
        else if (static_cast<unsigned char>(c) < 32)
        {
            char t[8];
            std::snprintf(t, sizeof t, "\\u%04x", static_cast<unsigned>(static_cast<unsigned char>(c)));
            r += t;
        }
        else
            r.push_back(c);
    }
    r.push_back('"');
    return r;
}
std::string jsonNumber(double v)
{
    if (!std::isfinite(v))
        v = 0;
    char t[64];
    std::snprintf(t, sizeof t, "%.6f", v);
    for (char* p = t; *p; ++p) // some languages write 0,5
        if (*p == ',')
            *p = '.';
    return t;
}

} // namespace gmvector
