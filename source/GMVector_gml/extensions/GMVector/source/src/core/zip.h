// Reads the files of a zip: a .lottie is one. Stored and deflated files, no zip64, no passwords
#pragma once

#include <cstddef>
#include <cstdint>
#include <string>
#include <vector>

namespace gmvector
{

class Zip
{
public:
    static bool looksLikeOne(const unsigned char* p, std::size_t n) { return n >= 4 && p[0] == 'P' && p[1] == 'K' && (p[2] == 3 || p[2] == 5); }
    // The bytes must live as long as this
    bool open(const unsigned char* data, std::size_t size, std::string& error);
    bool has(const std::string& name) const { return find(name) != nullptr; }
    bool read(const std::string& name, std::string& out, std::string& error) const;
    const std::vector<std::string>& names() const { return list; }

    static constexpr std::size_t kMaxFile = 256u << 20;

private:
    struct Entry
    {
        std::string name;
        std::uint32_t method = 0, crc = 0, packed = 0, size = 0, offset = 0;
    };
    const Entry* find(const std::string& name) const;
    const unsigned char* p = nullptr;
    std::size_t n = 0;
    std::vector<Entry> entries;
    std::vector<std::string> list;
};

// Raw deflate. False when it is damaged or gives other than exactly size bytes
bool inflateRaw(const unsigned char* in, std::size_t n, std::string& out, std::size_t size);

} // namespace gmvector
