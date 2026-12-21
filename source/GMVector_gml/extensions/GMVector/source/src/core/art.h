// A picture (SVG), an animation (Lottie) or a drawing of the game, drawn with ThorVG. Nothing here knows GameMaker.
// Only one thread at a time may use this: GMVector gives all of ThorVG's work to one thread (native/GMVector_native.cpp).
#pragma once

#include "zip.h"

#include <thorvg.h>

#include <cstdint>
#include <map>
#include <memory>
#include <string>
#include <vector>

namespace gmvector
{

// The same numbers as VectorArtError in spec.gmidl
enum Code : int
{
    Ok = 0,
    InvalidHandle = -1,
    InvalidArgument = -2,
    InvalidFile = -3,
    TooBig = -4,
    OutOfMemory = -5,
    NotSupported = -6,
    NotFound = -7,
    NothingDrawn = -8,
    Internal = -9
};

struct Fail
{
    int code = Ok;
    std::string message;
    bool set(int c, std::string m)
    {
        code = c;
        message = std::move(m);
        return false;
    }
};

constexpr int kMaxSide = 8192; // of a picture that is drawn
constexpr std::size_t kMaxFile = 64u << 20;
constexpr std::size_t kMaxElements = 100000; // of a drawing

enum class Kind { Svg = 0, Lottie = 1, Drawing = 2 };

struct Marker
{
    std::string name;
    double start = 0, finish = 0;
};

struct Box
{
    double x = 0, y = 0, w = 0, h = 0;
};

struct Path
{
    std::vector<tvg::PathCommand> cmds;
    std::vector<tvg::Point> pts;
};
// From the numbers of VectorArtPath (GML), or from the text of an SVG path
bool readPath(const double* v, std::size_t n, Path& out, Fail& fail);
bool readPath(const std::string& svg, Path& out, Fail& fail);

struct Ink // a colour, a gradient or nothing
{
    int kind = 0; // 0 nothing, 1 colour, 2 linear, 3 radial, 4 conic
    std::uint8_t r = 0, g = 0, b = 0, a = 255;
    float v[6] = {};
    int spread = 0;
    std::vector<tvg::Fill::ColorStop> stops;
};
struct Style
{
    Ink fill, stroke;
    float width = 0, miter = 4, trimStart = 0, trimEnd = 1, dashOffset = 0;
    int cap = 0, join = 0;
    bool evenOdd = false, strokeFirst = false;
    std::vector<float> dash;
};
bool readStyle(const double* v, std::size_t n, Style& out, Fail& fail);

struct TextLook
{
    float x = 0, y = 0, size = 16, alignX = 0, alignY = 0, boxW = 0, boxH = 0, letter = 1, line = 1, italic = 0;
    int wrap = 0;
};

// What the game changed on an element: put on top of the picture each time it is drawn
struct Change
{
    int visible = -1, opacity = -1;
    bool fill = false, stroke = false, moved = false;
    std::uint8_t fillColour[3] = {}, strokeColour[3] = {};
    float strokeWidth = -1;
    double dx = 0, dy = 0, angle = 0, sx = 1, sy = 1, px = 0, py = 0;
    bool pivot = false; // else around its own middle
};

struct ColourSwap
{
    std::uint8_t from[3] = {}, to[3] = {};
};

class Art
{
public:
    ~Art();
    static std::unique_ptr<Art> load(const unsigned char* data, std::size_t size, const std::string& animation, bool expressions, Fail& fail);
    static std::unique_ptr<Art> create(double w, double h, Fail& fail);

    Kind kind = Kind::Svg;
    double width = 0, height = 0, frames = 1, fps = 0;
    std::vector<std::string> elements; // names: ids of an SVG, layers of a Lottie
    std::vector<Marker> markers;
    std::vector<std::string> slots, themes, animations;
    std::string title; // which animation of a .lottie

    // Draws into its own pixels (RGBA, colour times alpha). changed says whether they are other ones than before
    bool render(int w, int h, double frame, bool& changed, Fail& fail);
    const std::vector<std::uint32_t>& pixels() const { return back; }
    int pixelWidth() const { return bw; }
    int pixelHeight() const { return bh; }

    std::uint64_t version = 0; // of the pixels: goes up when they are drawn again

    bool change(int element, const Change& c, Fail& fail);
    void swapColours(std::vector<ColourSwap> swaps);
    bool elementHit(int element, double x, double y, bool visibleOnly, bool& hit, Fail& fail);
    bool elementBox(int element, Box& box, Fail& fail);

    // value: JSON as in the "p" of a slot
    bool slotSet(const std::string& name, const std::string& value, Fail& fail);
    bool slotText(const std::string& name, const std::string& text, Fail& fail);
    bool slotsJson(const std::string& json, Fail& fail);
    bool slotsReset(Fail& fail);
    bool theme(const std::string& name, Fail& fail);

    // Drawings (drawing.cpp). The caller gives each element its number, from 1. Parent 0 is the drawing itself
    bool addShape(int id, int parent, const Path& path, const Style& style, Fail& fail);
    bool changeShape(int id, const Path* path, const Style* style, Fail& fail);
    bool addGroup(int id, int parent, Fail& fail);
    bool addText(int id, int parent, const std::string& text, const std::string& font, const TextLook& look, const Style& style, Fail& fail);
    bool changeText(int id, const std::string& text, Fail& fail);
    bool addPicture(int id, int parent, const unsigned char* data, std::size_t size, const float box[4], Fail& fail);
    bool clip(int id, const Path* path, bool evenOdd, Fail& fail);
    bool mask(int id, int by, int method, Fail& fail);
    bool blend(int id, int mode, Fail& fail);
    bool effect(int id, int kind, const double* v, std::size_t n, Fail& fail);
    bool remove(int id, Fail& fail); // 0: everything

private:
    Art() = default;
    struct Undo
    {
        tvg::Paint* paint = nullptr;
        bool transform = false, opacity = false, visible = false, fill = false, stroke = false, width = false;
        tvg::Matrix m{};
        std::uint8_t o = 255, f[4] = {}, s[4] = {};
        bool v = true;
        float w = 0;
        tvg::Fill *fillWas = nullptr, *strokeWas = nullptr;
    };
    struct Node
    {
        tvg::Paint* paint = nullptr;
        int parent = 0;
        int maskOf = 0; // it is the mask of that element
        int maskedBy = 0;
    };

    bool loadSvg(std::string&& text, Fail& fail);
    bool loadLottie(std::string&& text, bool expressions, Fail& fail);
    bool openLottie(const unsigned char* data, std::size_t size, const std::string& animation, std::string& json, Fail& fail);
    void find(int element, std::vector<tvg::Paint*>& out);
    void changesOff();
    void changesOn();
    void prepare();
    bool applySlots(Fail& fail);
    Node* node(int id, Fail& fail);
    bool place(int id, int parent, tvg::Paint* paint, Fail& fail);
    void forget(int id);
    bool measure(int element, Box& box, Fail& fail);

    std::unique_ptr<tvg::Animation> animation;
    tvg::Picture* picture = nullptr; // of an SVG or a Lottie
    tvg::Scene* root = nullptr;      // holds the picture or the drawing, scaled to the pixels
    std::unique_ptr<tvg::SwCanvas> canvas;
    std::vector<std::uint32_t> back;
    int bw = 0, bh = 0;
    double shown = -1;   // the frame in the pixels
    bool dirty = true;   // something changed since the pixels were drawn
    bool ready = false;  // the changes are on the picture as it is now

    std::vector<std::vector<tvg::Paint*>> svgPaints; // for each name
    std::vector<std::uint32_t> ids;                  // of the layers' names
    std::map<int, Change> changes;
    std::vector<ColourSwap> swapped;
    std::vector<Undo> undo;

    std::string package; // the bytes of a .lottie, for its pictures and themes
    Zip zip;
    std::map<std::string, std::string> slotDefaults, slotValues, themeValues;
    std::uint32_t slotCode = 0;

    std::map<int, Node> nodes;
};

// Once before everything else, and after everything
void start();
void stop();
bool fontAdd(const std::string& name, const unsigned char* data, std::size_t size, Fail& fail);
bool fontRemove(const std::string& name, Fail& fail);
// RGBA with colour times alpha -> plain RGBA, as sprites want it
void straighten(const std::uint32_t* in, std::uint32_t* out, std::size_t n);
std::string slotColour(std::uint32_t gmColour, double alpha);
std::string slotNumber(double v);
std::string slotVector(double x, double y);

} // namespace gmvector
