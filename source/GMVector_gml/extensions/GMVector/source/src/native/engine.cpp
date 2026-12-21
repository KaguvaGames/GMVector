#include "engine.h"

#include <chrono>
#include <deque>
#include <new>
#include <stdexcept>

#if !defined(__EMSCRIPTEN__)
#include <condition_variable>
#if defined(_WIN32)
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#include <process.h>
#else
#include <pthread.h>
#endif
#endif

namespace gmvector
{

namespace
{

// Memory that runs out in the middle of some work must not end the game
template <typename F> bool careful(F&& f)
{
#if defined(__cpp_exceptions) || defined(_CPPUNWIND)
    try
    {
        f();
        return true;
    }
    catch (const std::bad_alloc&)
    {
    }
    catch (const std::length_error&)
    {
    }
    return false;
#else
    f();
    return true;
#endif
}

void draw(Shared& s)
{
    int w = 0, h = 0;
    double frame = 0, serial = 0;
    {
        std::lock_guard<std::mutex> lock(s.mutex);
        s.queued = false;
        if (!s.wanted || s.gone)
            return;
        s.wanted = false;
        w = s.w;
        h = s.h;
        frame = s.frame;
        serial = s.serial;
    }
    Fail fail;
    bool changed = false, ok = false;
    const auto began = std::chrono::steady_clock::now();
    if (!s.art)
        fail.set(InvalidHandle, "the art isn't loaded");
    else if (!careful([&] { ok = s.art->render(w, h, frame, changed, fail); }))
        fail.set(OutOfMemory, "not enough memory for the picture");
    s.milliseconds = std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - began).count();
    std::lock_guard<std::mutex> lock(s.mutex);
    s.done = serial;
    s.fail = fail;
    if (ok && s.art->version != s.given)
    {
        if (careful([&] { s.front.data = s.art->pixels(); }))
        {
            s.front.w = w;
            s.front.h = h;
            s.fresh = true;
            s.given = s.art->version;
            ++s.stamp;
        }
        else
        {
            s.front = Pixels{};
            s.fail.set(OutOfMemory, "not enough memory for the picture");
        }
    }
}

} // namespace

namespace engine
{

#if defined(__EMSCRIPTEN__)

namespace
{
bool started = false;
void begin()
{
    if (!started)
        start();
    started = true;
}
} // namespace

bool post(Work work)
{
    begin();
    work();
    return true;
}
bool run(const Work& work)
{
    begin();
    work();
    return true;
}
void want(const SharedPtr& s)
{
    begin();
    draw(*s);
}
void waitFor(Shared&, double) {}
void quit()
{
    if (started)
        stop();
    started = false;
}

#else

namespace
{

std::mutex mutex; // for the ones below
std::condition_variable wake, finished;
std::deque<Work> works;
std::deque<SharedPtr> wishes;
bool leaving = false, running = false;

void loop()
{
    start();
    for (;;)
    {
        Work work;
        SharedPtr wish;
        {
            std::unique_lock<std::mutex> lock(mutex);
            wake.wait(lock, [] { return leaving || !works.empty() || !wishes.empty(); });
            if (leaving)
                break;
            if (!works.empty())
            {
                work = std::move(works.front());
                works.pop_front();
            }
            else
            {
                wish = std::move(wishes.front());
                wishes.pop_front();
            }
        }
        if (work)
            careful(work);
        else
        {
            draw(*wish);
            wish.reset();
        }
        work = nullptr;
        std::lock_guard<std::mutex> lock(mutex);
        finished.notify_all();
    }
    // what is left goes here: ThorVG's things must end on this thread, before stop()
    std::deque<Work> w;
    std::deque<SharedPtr> s;
    {
        std::lock_guard<std::mutex> lock(mutex);
        w.swap(works);
        s.swap(wishes);
    }
    w.clear();
    s.clear();
}

// Files can nest deeply: more stack than a thread has by default
constexpr std::size_t kStack = 8u << 20;
#if defined(_WIN32)
HANDLE thread = nullptr;
unsigned __stdcall entry(void*)
{
    loop();
    return 0;
}
bool launch()
{
    thread = reinterpret_cast<HANDLE>(_beginthreadex(nullptr, static_cast<unsigned>(kStack), entry, nullptr, STACK_SIZE_PARAM_IS_A_RESERVATION, nullptr));
    return thread != nullptr;
}
void join()
{
    WaitForSingleObject(thread, INFINITE);
    CloseHandle(thread);
    thread = nullptr;
}
#else
pthread_t thread;
void* entry(void*)
{
#if defined(__APPLE__)
    pthread_setname_np("GMVector");
#endif
    loop();
    return nullptr;
}
bool launch()
{
    pthread_attr_t a;
    pthread_attr_init(&a);
    pthread_attr_setstacksize(&a, kStack);
    const bool ok = pthread_create(&thread, &a, entry, nullptr) == 0;
    pthread_attr_destroy(&a);
    return ok;
}
void join() { pthread_join(thread, nullptr); }
#endif

bool begin() // with the mutex
{
    if (!running)
    {
        leaving = false;
        running = launch();
    }
    return running;
}

} // namespace

bool post(Work work)
{
    std::lock_guard<std::mutex> lock(mutex);
    if (!begin())
        return false;
    works.push_back(std::move(work));
    wake.notify_one();
    return true;
}

bool run(const Work& work)
{
    bool over = false;
    if (!post([&] {
            careful(work);
            std::lock_guard<std::mutex> lock(mutex);
            over = true;
        }))
        return false;
    std::unique_lock<std::mutex> lock(mutex);
    finished.wait(lock, [&] { return over; });
    return true;
}

void want(const SharedPtr& s)
{
    {
        std::lock_guard<std::mutex> lock(s->mutex);
        if (s->queued)
            return;
        s->queued = true;
    }
    std::lock_guard<std::mutex> lock(mutex);
    if (!begin())
        return;
    wishes.push_back(s);
    wake.notify_one();
}

void waitFor(Shared& s, double serial)
{
    std::unique_lock<std::mutex> lock(mutex);
    finished.wait(lock, [&] {
        if (!running)
            return true;
        std::lock_guard<std::mutex> l(s.mutex);
        return s.done >= serial;
    });
}

void quit()
{
    {
        std::lock_guard<std::mutex> lock(mutex);
        if (!running)
            return;
        leaving = true;
        wake.notify_one();
    }
    join();
    std::lock_guard<std::mutex> lock(mutex);
    running = false;
}

#endif

} // namespace engine
} // namespace gmvector
