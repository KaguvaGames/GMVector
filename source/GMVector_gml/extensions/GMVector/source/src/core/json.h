// A small, careful JSON reader. ThorVG's own reader trusts its files; what comes from a player's disk or the net is checked here
// first: syntax, depth and size. It also finds what ThorVG doesn't tell: the names of the layers and slots, and the files in a .lottie.
#pragma once

#include <cstddef>
#include <cstdint>
#include <string>
#include <string_view>
#include <vector>

namespace gmvector
{

class Json
{
public:
    enum Type : std::uint8_t { Null, Bool, Number, String, Array, Object };
    static constexpr std::uint32_t none = 0xffffffffu;

    struct Node
    {
        std::uint32_t begin = 0, end = 0;       // in the text: the whole value
        std::uint32_t keyBegin = 0, keyEnd = 0; // its name in an object, without the quotes
        std::uint32_t child = none, next = none;
        Type type = Null;
    };

    // False when it isn't JSON; error says why and where. The text must live as long as this
    bool parse(std::string_view text, std::string& error);

    bool empty() const { return nodes.empty(); }
    std::uint32_t root() const { return nodes.empty() ? none : 0; }
    std::uint32_t get(std::uint32_t object, std::string_view key) const; // none when it isn't there
    std::uint32_t first(std::uint32_t n) const { return n == none ? none : nodes[n].child; }
    std::uint32_t next(std::uint32_t n) const { return n == none ? none : nodes[n].next; }
    Type type(std::uint32_t n) const { return n == none ? Null : nodes[n].type; }
    std::string key(std::uint32_t n) const;
    std::string string(std::uint32_t n, std::string_view otherwise = {}) const;
    double number(std::uint32_t n, double otherwise = 0) const;
    bool truth(std::uint32_t n, bool otherwise = false) const;
    std::string_view raw(std::uint32_t n) const;

    static constexpr int kMaxDepth = 128;

private:
    std::string_view src;
    std::vector<Node> nodes;
    std::string unescape(std::uint32_t begin, std::uint32_t end) const;
};

std::string jsonQuote(std::string_view s);
std::string jsonNumber(double v);
// "12.5" -> 12.5, the same in every language of the computer; end is where it stopped
double readNumber(const char* p, const char* end, const char** stop);
void appendUtf8(std::string& s, std::uint32_t code);
// Bytes that are no UTF-8 become question marks: ThorVG and its script engine would read beyond the end after half a letter
void cleanUtf8(std::string& s);
std::string cleaned(std::string s);

} // namespace gmvector
