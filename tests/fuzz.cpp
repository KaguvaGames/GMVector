// Damages files at random and loads them: fuzz <folder with samples> <folder for the last file> [seconds] [seed]
// Build it with the sanitizers: SAN=address,undefined. The file that broke is <out>/last.bin, named in the last line.
// A file that takes longer than 10 s ends the run with a signal: a hang.
#include "art.h"

#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <iterator>
#include <random>

#include <csignal>
#include <execinfo.h>
#include <unistd.h>

static void hang(int)
{
    void* at[60];
    backtrace_symbols_fd(at, backtrace(at, 60), 1);
    _exit(142);
}

using namespace gmvector;

int main(int argc, char** argv)
{
    if (argc < 3)
        return 2;
    std::setvbuf(stdout, nullptr, _IONBF, 0);
    const double seconds = argc > 3 ? std::atof(argv[3]) : 30;
    std::uint32_t seed = argc > 4 ? static_cast<std::uint32_t>(std::atoi(argv[4])) : 1;
    std::vector<std::pair<std::string, std::string>> files;
    for (const auto& e : std::filesystem::recursive_directory_iterator(argv[1]))
    {
        const std::string x = e.path().extension().string();
        if (x != ".svg" && x != ".json" && x != ".lottie" && x != ".lot" && x != ".ttf" && x != ".png" && x != ".jpg" && x != ".webp")
            continue;
        std::ifstream f(e.path(), std::ios::binary);
        std::string s{std::istreambuf_iterator<char>(f), {}};
        if (!s.empty() && s.size() < 400000)
            files.emplace_back(e.path().filename().string(), std::move(s));
    }
    std::sort(files.begin(), files.end());
    if (files.empty())
        return 2;
    std::signal(SIGALRM, hang);
    start();
    const std::string last = std::string(argv[2]) + "/last.bin";
    const auto began = std::chrono::steady_clock::now();
    int n = 0, good = 0;
    static const char* numbers[] = {"0", "-1", "1e30", "-1e30", "1e-30", "999999999", "65536", "-2147483649", "4294967297", "0.5", "null", "\"\"", "[]", "{}", "-0", "3"};
    for (; std::chrono::duration<double>(std::chrono::steady_clock::now() - began).count() < seconds; ++seed, ++n)
    {
        std::mt19937 r(seed);
        const auto& file = files[r() % files.size()];
        std::string s = file.second;
        const unsigned times = std::getenv("RAW") ? 0 : 1 + r() % 6; // RAW=1: the files as they are, one second is enough
        for (unsigned k = 0; k < times && !s.empty(); ++k)
        {
            const std::size_t p = r() % s.size();
            switch (r() % 8)
            {
            case 0: s[p] = static_cast<char>(r()); break;
            case 1: s.erase(p, r() % 40); break;
            case 2: s.insert(p, s.substr(r() % s.size(), r() % 200)); break;
            case 3: s.resize(p); break;
            default: // another number
            {
                std::size_t q = s.find_first_of("0123456789", p);
                if (q == std::string::npos)
                    break;
                std::size_t e = q;
                while (e < s.size() && ((s[e] >= '0' && s[e] <= '9') || s[e] == '.'))
                    ++e;
                s.replace(q, e - q, numbers[r() % (sizeof numbers / sizeof *numbers)]);
            }
            }
        }
        {
            std::ofstream f(last, std::ios::binary);
            f << s;
        }
        alarm(10);
        Fail fail;
        const auto* data = reinterpret_cast<const unsigned char*>(s.data());
        const std::string x = file.first.substr(file.first.find_last_of('.') + 1);
        const auto t0 = std::chrono::steady_clock::now();
        if (x == "png" || x == "jpg" || x == "webp" || x == "ttf")
        {
            auto a = Art::create(64, 64, fail);
            bool c = false;
            const float box[4] = {0, 0, 64, 64};
            Style st;
            st.fill.kind = 1;
            TextLook look;
            if (x != "ttf")
                good += a->addPicture(1, 0, data, s.size(), box, fail);
            else if (fontAdd("f", data, s.size(), fail))
                good += a->addText(1, 0, "AVe\xc3\xa9 g?", "f", look, st, fail);
            a->render(64, 64, 0, c, fail);
            a.reset();
            if (x == "ttf")
                fontRemove("f", fail);
        }
        else if (auto a = Art::load(data, s.size(), "", true, fail))
        {
            ++good;
            bool c = false, hit = false;
            Box box;
            for (const double f : {0.0, a->frames / 3, a->frames - 1})
                a->render(64, 64, f, c, fail);
            if (!a->elements.empty())
            {
                Change ch;
                ch.fill = ch.moved = true;
                ch.angle = 30;
                a->change(1 + static_cast<int>(r() % a->elements.size()), ch, fail);
                a->elementBox(1, box, fail);
                a->elementHit(1, a->width / 2, a->height / 2, true, hit, fail);
            }
            for (const auto& name : a->slots)
            {
                a->slotSet(name, r() % 2 ? slotColour(255, 1) : slotNumber(5), fail);
                a->slotText(name, "text", fail);
            }
            if (!a->themes.empty())
                a->theme(a->themes[0], fail);
            a->render(100, 30, a->frames / 2, c, fail);
        }
        else if (fail.code == Ok || fail.message.empty())
        {
            std::printf("no error: seed %u %s\n", seed, file.first.c_str());
            return 1;
        }
        const double ms = std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - t0).count();
        if (ms > 2000)
            std::printf("slow: seed %u %s %.0f ms\n", seed, file.first.c_str(), ms);
        alarm(0);
    }
    stop();
    std::printf("%d files, %d of them could be drawn, the next seed is %u\n", n, good, seed);
    return 0;
}
