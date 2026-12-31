#include "godai_e5.h"
#include <algorithm>
#include <array>
#include <cassert>
#include <chrono>
#include <cmath>
#include <cstdio>
#include <ctime>
#include <fstream>
#include <numeric>
#include <vector>

using Vector = std::array<float,384>;
using Clock = std::chrono::steady_clock;
struct Sample {
    std::vector<int32_t> ids;
    Vector ref, result;
};
template<class T> void read(std::ifstream &s, T &v) {
    assert(s.read(reinterpret_cast<char*>(&v), sizeof(v)));
}
float dot(const Vector &a, const Vector &b) {
    return std::inner_product(a.begin(), a.end(), b.begin(), 0.f);
}
double elapsed(Clock::time_point start) {
    return std::chrono::duration<double,std::milli>(Clock::now()-start).count();
}
int main(int argc, char **argv) {
    assert(argc == 3);
    std::ifstream file(argv[2], std::ios::binary);
    assert(file && !godai_e5_open(argv[2]));
    auto start = Clock::now();
    auto *model = godai_e5_open(argv[1]);
    double load = elapsed(start), first = 0, cpu = 0;
    assert(model);
    std::vector<Sample> queries;
    std::vector<double> times;
    int hits=0, flips=0, gates=0, accepted=0, wrong=0, count=0;
    float worst=1, delta=0;
    for (int row=0; row<54; ++row) {
        int32_t n, gold;
        read(file,n);
        read(file,gold);
        assert(n>0 && n<=8 && gold>=-1 && gold<n);
        std::vector<Sample> samples(n+1);
        for (auto &s:samples) {
            int32_t length;
            read(file,length);
            assert(length>=3 && length<=128);
            s.ids.resize(length);
            assert(file.read(reinterpret_cast<char*>(s.ids.data()), length*4));
            read(file,s.ref);
            start=Clock::now();
            assert(godai_e5_encode(model,s.ids.data(),length,s.result.data())==0);
            if (!count++) first=elapsed(start);
            worst=std::min(worst,dot(s.ref,s.result));
            assert(std::abs(dot(s.result,s.result)-1)<1e-4);
        }
        queries.push_back(samples.front());
        float mx=-2, expected=-2;
        int best=-1, ref=-1;
        for(int i=0;i<n;++i) {
            float a=dot(samples[0].result,samples[i+1].result);
            float b=dot(samples[0].ref,samples[i+1].ref);
            delta=std::max(delta,std::abs(a-b));
            if(a>mx){ mx=a; best=i; }
            if(b>expected){ expected=b; ref=i; }
        }
        hits+=best==gold;
        flips+=best!=ref;
        gates+=(mx>=.85f)!=(expected>=.85f);
        accepted+=mx>=.85f && best==gold;
        wrong+=mx>=.85f && best!=gold;
    }
    assert(file.peek()==EOF);
    auto begin=std::clock();
    for(int lap=0;lap<3;++lap) for(auto &s:queries) {
        start=Clock::now();
        assert(!godai_e5_encode(model,s.ids.data(),s.ids.size(),s.result.data()));
        times.push_back(elapsed(start));
    }
    cpu=1000.*(std::clock()-begin)/CLOCKS_PER_SEC/times.size();
    std::sort(times.begin(),times.end());
    printf("vectors=%d cosine_min=%.8f score_max_diff=%.8f hits=%d flips=%d gates=%d accepted=%d wrong=%d\n",
           count,worst,delta,hits,flips,gates,accepted,wrong);
    printf("open=%.3f first=%.3f median=%.3f p95=%.3f mean_cpu=%.3f ms\n",
           load,first,(times[80]+times[81])/2,times[153],cpu);
    Vector out{};
    int32_t bad[]={0,250037,2};
    out.fill(1);
    assert(godai_e5_encode(model,bad,3,out.data())==-1 && dot(out,out)==0);
    assert(godai_e5_encode(model,bad,129,out.data())==-1);
    bad[1]=-1;
    assert(godai_e5_encode(model,bad,3,out.data())==-1);
    std::vector<int32_t> full(128,42);
    full.front()=0; full.back()=2;
    assert(!godai_e5_encode(model,full.data(),128,out.data()));
    godai_e5_cancel(model);
    assert(godai_e5_encode(model,full.data(),128,out.data())==-2 && dot(out,out)==0);
    godai_e5_close(model);
    model=godai_e5_open(argv[1]);
    assert(model && !godai_e5_encode(model,full.data(),128,out.data()));
    godai_e5_close(model);
    printf("limits, cancel and reopen OK\n");
    return worst>.999f && flips==0 && gates==0 ? 0 : 1;
}
