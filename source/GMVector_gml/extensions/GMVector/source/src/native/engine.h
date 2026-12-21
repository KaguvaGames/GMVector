// All of ThorVG's work happens on one thread of its own: the game posts work and goes on. HTML5 has no threads there: the work
// is done at once.
#pragma once

#include "art.h"

#include <atomic>
#include <functional>
#include <memory>
#include <mutex>
#include <vector>

namespace gmvector
{

struct Pixels
{
    std::vector<std::uint32_t> data;
    int w = 0, h = 0;
};

// One picture, as the game's thread and the engine's thread share it
struct Shared
{
    std::unique_ptr<Art> art; // only the engine touches it
    std::atomic<bool> gone{false};
    std::atomic<double> milliseconds{0}; // the last time it was drawn
    std::uint64_t given = 0;             // which picture went out last: the engine's too

    std::mutex mutex; // for everything below
    // what the game wants to see: only the newest wish counts
    bool wanted = false, queued = false;
    int w = 0, h = 0;
    double frame = 0, serial = 0; // each wish has a number
    // what there is
    double done = 0, stamp = 0; // the wish that was fulfilled last; goes up when the pixels are other ones
    Pixels front;
    bool fresh = false; // the game hasn't taken it yet
    Fail fail, late;    // of the last wish; of a change
};
using SharedPtr = std::shared_ptr<Shared>;

namespace engine
{
using Work = std::function<void()>;

bool post(Work work); // false: no thread could be made
bool run(const Work& work); // and waits for it
void want(const SharedPtr& s); // after a wish: draws it when no other work is left
void waitFor(Shared& s, double serial);
void quit(); // throws the waiting work away, and ends the thread
} // namespace engine

} // namespace gmvector
