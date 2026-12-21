#include "zip.h"

#include <array>

namespace gmvector
{

namespace
{
std::uint32_t u16(const unsigned char* p) { return static_cast<std::uint32_t>(p[0] | (p[1] << 8)); }
std::uint32_t u32(const unsigned char* p) { return u16(p) | (u16(p + 2) << 16); }

std::uint32_t crc32(const std::string& s)
{
    static const auto table = [] {
        std::array<std::uint32_t, 256> t{};
        for (std::uint32_t i = 0; i < 256; ++i)
        {
            std::uint32_t c = i;
            for (int k = 0; k < 8; ++k)
                c = (c >> 1) ^ ((c & 1) ? 0xedb88320u : 0u);
            t[i] = c;
        }
        return t;
    }();
    std::uint32_t c = 0xffffffffu;
    for (const char ch : s)
        c = table[(c ^ static_cast<unsigned char>(ch)) & 255] ^ (c >> 8);
    return ~c;
}

struct Bits
{
    const unsigned char* p;
    std::size_t n;
    std::size_t at = 0;
    std::uint32_t hold = 0;
    int have = 0;
    bool over = false;

    std::uint32_t take(int count)
    {
        while (have < count)
        {
            if (at >= n)
            {
                over = true;
                return 0;
            }
            hold |= static_cast<std::uint32_t>(p[at++]) << have;
            have += 8;
        }
        const std::uint32_t v = hold & ((1u << count) - 1u);
        hold >>= count;
        have -= count;
        return v;
    }
};

struct Codes
{
    std::array<std::uint16_t, 16> count{};
    std::array<std::uint16_t, 288> symbol{};

    bool build(const unsigned char* lengths, int n)
    {
        count.fill(0);
        for (int i = 0; i < n; ++i)
            ++count[lengths[i]];
        count[0] = 0;
        int left = 1;
        for (std::size_t i = 1; i < 16; ++i)
        {
            left = left * 2 - count[i];
            if (left < 0)
                return false;
        }
        std::array<std::uint16_t, 16> from{};
        for (std::size_t i = 1; i < 15; ++i)
            from[i + 1] = static_cast<std::uint16_t>(from[i] + count[i]);
        for (int i = 0; i < n; ++i)
            if (lengths[i])
                symbol[from[lengths[i]]++] = static_cast<std::uint16_t>(i);
        return true;
    }
    int read(Bits& b) const
    {
        int code = 0, first = 0, index = 0;
        for (std::size_t i = 1; i < 16; ++i)
        {
            code |= static_cast<int>(b.take(1));
            if (b.over)
                return -1;
            const int c = count[i];
            if (code - c < first)
                return symbol[static_cast<std::size_t>(index + (code - first))];
            index += c;
            first = (first + c) * 2;
            code *= 2;
        }
        return -1;
    }
};
} // namespace

bool inflateRaw(const unsigned char* in, std::size_t n, std::string& out, std::size_t size)
{
    static const std::uint16_t lenBase[] = {3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 15, 17, 19, 23, 27, 31, 35, 43, 51, 59, 67, 83, 99, 115, 131, 163, 195, 227, 258};
    static const std::uint8_t lenExtra[] = {0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5, 0};
    static const std::uint16_t distBase[] = {1, 2, 3, 4, 5, 7, 9, 13, 17, 25, 33, 49, 65, 97, 129, 193, 257, 385, 513, 769, 1025, 1537, 2049, 3073, 4097, 6145, 8193, 12289, 16385, 24577};
    static const std::uint8_t distExtra[] = {0, 0, 0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 8, 8, 9, 9, 10, 10, 11, 11, 12, 12, 13, 13};
    out.clear();
    // a small damaged file can't ask for much memory: deflate makes at most 1032 bytes from one
    if (size / 1032 > n)
        return false;
    out.reserve(size);
    Bits b{in, n};
    for (bool final = false; !final;)
    {
        final = b.take(1) != 0;
        const std::uint32_t kind = b.take(2);
        if (b.over || kind == 3)
            return false;
        if (kind == 0)
        {
            b.hold = 0;
            b.have = 0;
            if (n - b.at < 4)
                return false;
            const std::size_t len = u16(in + b.at);
            if (len != (u16(in + b.at + 2) ^ 0xffffu) || n - b.at - 4 < len || size - out.size() < len)
                return false;
            out.append(reinterpret_cast<const char*>(in) + b.at + 4, len);
            b.at += 4 + len;
            continue;
        }
        Codes lit, dist;
        unsigned char lengths[320] = {};
        if (kind == 1)
        {
            for (int i = 0; i < 288; ++i)
                lengths[i] = static_cast<unsigned char>(i < 144 ? 8 : i < 256 ? 9 : i < 280 ? 7 : 8);
            lit.build(lengths, 288);
            for (int i = 0; i < 30; ++i)
                lengths[i] = 5;
            dist.build(lengths, 30);
        }
        else
        {
            const int nl = static_cast<int>(b.take(5)) + 257, nd = static_cast<int>(b.take(5)) + 1, nc = static_cast<int>(b.take(4)) + 4;
            if (b.over || nl > 286 || nd > 30)
                return false;
            static const std::uint8_t order[] = {16, 17, 18, 0, 8, 7, 9, 6, 10, 5, 11, 4, 12, 3, 13, 2, 14, 1, 15};
            for (int i = 0; i < nc; ++i)
                lengths[order[i]] = static_cast<unsigned char>(b.take(3));
            Codes c;
            if (b.over || !c.build(lengths, 19))
                return false;
            unsigned char all[320] = {};
            for (int i = 0; i < nl + nd;)
            {
                const int s = c.read(b);
                if (s < 0)
                    return false;
                if (s < 16)
                {
                    all[i++] = static_cast<unsigned char>(s);
                    continue;
                }
                unsigned char v = 0;
                int times;
                if (s == 16)
                {
                    if (i == 0)
                        return false;
                    v = all[i - 1];
                    times = 3 + static_cast<int>(b.take(2));
                }
                else
                    times = s == 17 ? 3 + static_cast<int>(b.take(3)) : 11 + static_cast<int>(b.take(7));
                if (b.over || i + times > nl + nd)
                    return false;
                while (times-- > 0)
                    all[i++] = v;
            }
            if (!lit.build(all, nl) || !dist.build(all + nl, nd))
                return false;
        }
        for (;;)
        {
            const int s = lit.read(b);
            if (s < 0)
                return false;
            if (s == 256)
                break;
            if (s < 256)
            {
                if (out.size() >= size)
                    return false;
                out.push_back(static_cast<char>(static_cast<unsigned char>(s)));
                continue;
            }
            if (s > 285)
                return false;
            std::size_t len = lenBase[s - 257] + b.take(lenExtra[s - 257]);
            const int d = dist.read(b);
            if (d < 0 || d > 29)
                return false;
            const std::size_t back = distBase[d] + b.take(distExtra[d]);
            if (b.over || back > out.size() || len > size - out.size())
                return false;
            for (std::size_t from = out.size() - back; len-- > 0; ++from)
                out.push_back(out[from]);
        }
    }
    return out.size() == size;
}

bool Zip::open(const unsigned char* data, std::size_t size, std::string& error)
{
    p = data;
    n = size;
    entries.clear();
    list.clear();
    error = "the zip is damaged";
    if (n < 22)
        return false;
    std::size_t end = n - 22;
    const std::size_t low = n > 22 + 65535 ? n - 22 - 65535 : 0;
    while (u32(p + end) != 0x06054b50u)
        if (end-- == low)
            return false;
    const std::uint32_t count = u16(p + end + 10);
    std::size_t at = u32(p + end + 16);
    for (std::uint32_t i = 0; i < count; ++i)
    {
        if (at > n || n - at < 46 || u32(p + at) != 0x02014b50u)
            return false;
        Entry e;
        const std::uint32_t flags = u16(p + at + 8);
        e.method = u16(p + at + 10);
        e.crc = u32(p + at + 16);
        e.packed = u32(p + at + 20);
        e.size = u32(p + at + 24);
        e.offset = u32(p + at + 42);
        const std::size_t name = u16(p + at + 28), more = name + u16(p + at + 30) + u16(p + at + 32);
        if (n - at - 46 < more)
            return false;
        e.name.assign(reinterpret_cast<const char*>(p) + at + 46, name);
        at += 46 + more;
        if (flags & 1)
        {
            error = "the zip has a password";
            return false;
        }
        list.push_back(e.name);
        entries.push_back(std::move(e));
    }
    error.clear();
    return true;
}

const Zip::Entry* Zip::find(const std::string& name) const
{
    for (const Entry& e : entries)
        if (e.name == name)
            return &e;
    return nullptr;
}

bool Zip::read(const std::string& name, std::string& out, std::string& error) const
{
    const Entry* e = find(name);
    if (!e)
    {
        error = "there is no " + name + " in it";
        return false;
    }
    error = name + " in it is damaged";
    if (e->offset > n || n - e->offset < 30 || u32(p + e->offset) != 0x04034b50u)
        return false;
    const std::size_t head = 30 + u16(p + e->offset + 26) + u16(p + e->offset + 28);
    if (n - e->offset < head || n - e->offset - head < e->packed)
        return false;
    if (e->size > kMaxFile)
    {
        error = name + " in it is too big";
        return false;
    }
    const unsigned char* data = p + e->offset + head;
    if (e->method == 0)
    {
        if (e->size != e->packed)
            return false;
        out.assign(reinterpret_cast<const char*>(data), e->size);
    }
    else if (e->method == 8)
    {
        if (!inflateRaw(data, e->packed, out, e->size))
            return false;
    }
    else
    {
        error = name + " in it is packed in a way that isn't supported";
        return false;
    }
    if (crc32(out) != e->crc)
        return false;
    error.clear();
    return true;
}

} // namespace gmvector
