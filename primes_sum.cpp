#include <iostream>
#include <chrono>
#include <cmath>
#include <vector>
#include <bitset>
#include <thread>

using namespace std;
typedef short int_t;
typedef ushort uint_t;

auto primes_below(const uint_t n) {
    if (n < 8)
        throw invalid_argument("Bad usage.");

    const auto l = n / 2;
    vector<bool> flags(l, true);
    for (auto i = 1; i < sqrt(l / 2); ++i)
        if (flags[i])
            for (auto j = 2 * i * (i + 1); j < l; j += 2 * i + 1)
                flags[j] = false;

    vector<uint_t> primes;
    for (auto i = 3; i < l; ++i)   // start index should modify according to number of primes of wheels'
        if (flags[i])
            primes.push_back(2 * i + 1);
    primes.shrink_to_fit();

    return primes;
}

auto ind(const uint_t p, const uint_t r, const uint_t w) {
    int_t arr[w + 5], i = 2;
    arr[0] = p, arr[1] = r, arr[2] = w;

    while (arr[i]) {
        arr[i + 1] = arr[i - 1] % arr[i];
        arr[i += 2] = arr[i - 2] % arr[i];
    }
    for (auto j = 1; j < i; j += 4) arr[j] *= -1;
    while (i -= 2) arr[i] = (arr[i - 2] * arr[i + 2] + arr[i - 1]) / arr[i];

    int_t e = arr[2], k = ceil((p * p - 1. * r - e * w) / (p * w));   // w*buff*i+w*(e+p*k)+r>=p*p, where seg_size=w*buff, base=seg_size*i
    return e + k * p;                                                    // k=ceil(((p*p-base-r)/float(w)-e)/p)
}

auto optimized() {
    const ulong n = 2e6, w = 2 * 3 * 5, l = (n - 1 + w) / w;
    const auto primes = primes_below(ceil(sqrt(n)));
    vector<uint_t> rels{1};
    for (auto i = 0; primes[i] < w; ++i)
        rels.push_back(primes[i]);
    atomic<ulong> sum = 2 + 3 + 5 - 1;   // sum of wheels' primes, should modify as w too

    auto f = [&](auto lh, auto rh) {
        for (auto r: rels)
            if (rels[lh] <= r && r <= rels[rh]) {
                bitset<l> flags;
                flags.set();
                for (auto p: primes)
                    for (auto i = ind(p, r, w); i < l; i += p)
                        flags.reset(i);

                ulong s = 0, z = l - 1;
                if (n <= w * z + r) flags.reset(z);
                for (auto i = 0; i < l; ++i)
                    if (flags[i]) s += i;

                sum += w * s + r * flags.count();
            }
    };

    vector<thread> threads;   // threads and partitions
    threads.emplace_back(f, 0, 3);
    threads.emplace_back(f, 4, 7);

    for (auto &t: threads)
        t.join();

    return sum.load();
}

auto sieve() {
    int n = 2e6, l = n / 2;
    vector<bool> flags(l, true);
    for (int i = 1; i < sqrt(l / 2); ++i)
        if (flags[i])
            for (int j = 2 * i * (i + 1); j < l; j += 2 * i + 1)
                flags[j] = false;
    long sum = 2;
    for (auto i = 1; i < l; ++i)
        if (flags[i])
            sum += 2 * i + 1;
    return sum;
}

auto evaluate(auto(*func)(), const auto n) {
    using namespace chrono;
    typedef system_clock timer;
    time_point<timer> start, stop;

    start = timer::now();
    for (auto i = 0; i < n; ++i) func();
    stop = timer::now();

    auto res = func();
    cout << res << " (" << duration_cast<microseconds>(stop - start).count() / n << "us)" << endl;
}

int main() {
    const auto n = 1 << 0;   // number of tests for timer's avg
    evaluate(optimized, n);
    evaluate(sieve, n);
}
