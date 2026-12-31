// Host-only probe. No Android installation, network, user prompts or chat state.
#define ORT_API_MANUAL_INIT
#include <onnxruntime_cxx_api.h>
#include <dlfcn.h>
#include <iostream>
#include <sstream>
#include <random>
#include <algorithm>
#include <numeric>
#include <chrono>
using namespace std;
int main(int argc, char** argv) try {
    if (argc != 3) return 2;
    auto lib = dlopen(argv[1], RTLD_LOCAL | RTLD_NOW);
    if (!lib) throw runtime_error(dlerror());
    auto getBase = reinterpret_cast<decltype(&OrtGetApiBase)>(dlsym(lib, "OrtGetApiBase"));
    if (!getBase) return 3;
    auto api = getBase()->GetApi(24);
    if (!api) return 4;
    Ort::InitApi(api);
    Ort::Env env(ORT_LOGGING_LEVEL_ERROR, "probe");
    env.DisableTelemetryEvents();
    Ort::SessionOptions options;
    options.SetIntraOpNumThreads(2);
    options.SetInterOpNumThreads(1);
    Ort::Session session(env, argv[2], options);
    Ort::AllocatorWithDefaultOptions allocator;
    vector<string> names;
    for (size_t i=0; i<session.GetInputCount(); ++i) {
        names.emplace_back(session.GetInputNameAllocated(i,allocator).get());
        if (i<5) cerr << names.back()<<" "<<session.GetInputTypeInfo(i).GetTensorTypeAndShapeInfo().GetElementType()<<endl;
    }
    for (size_t i=0; i<session.GetOutputCount(); ++i) {
        names.emplace_back(session.GetOutputNameAllocated(i,allocator).get());
        if (i<3) cerr << names.back()<<" "<<session.GetOutputTypeInfo(i).GetTensorTypeAndShapeInfo().GetElementType()<<endl;
    }
    if (session.GetInputCount()!=58 || session.GetOutputCount()!=57) return 5;
    vector<const char*> ports;
    for (auto& name : names) ports.push_back(name.c_str());
    auto mem = Ort::MemoryInfo::CreateCpu(OrtArenaAllocator, OrtMemTypeDefault);
    string line;
    while (getline(cin,line)) {
        istringstream request(line);
        double temp;
        if (!(request >> temp) || temp<0 || temp>2) return 6;
        vector<int64_t> ids;
        int64_t id;
        while (request>>id) ids.push_back(id);
        if (ids.empty() || ids.size()>768) return 7;
        mt19937 rng(42);
        vector<Ort::Value> cache;
        int64_t empty[] = {1,8,0,128};
        float dummy=0;
        for (int i=0;i<56;++i) cache.emplace_back(Ort::Value::CreateTensor<float>(mem,&dummy,0,empty,4));
        int64_t past=0;
        bool hidden=false;
        for (int step=0;step<192;++step) {
            int64_t shape[]={1,static_cast<int64_t>(ids.size())};
            past+=shape[1];
            int64_t maskShape[]={1,past};
            vector<int64_t> mask(past,1);
            vector<Ort::Value> inputs;
            inputs.emplace_back(Ort::Value::CreateTensor<int64_t>(mem,ids.data(),ids.size(),shape,2));
            inputs.emplace_back(Ort::Value::CreateTensor<int64_t>(mem,mask.data(),mask.size(),maskShape,2));
            for(auto& v:cache) inputs.emplace_back(std::move(v));
            auto out=session.Run(Ort::RunOptions{nullptr},ports.data(),inputs.data(),58,ports.data()+58,57);
            auto count=out[0].GetTensorTypeAndShapeInfo().GetElementCount();
            if(count<151936) return 8;
            auto logits=out[0].GetTensorData<float>()+count-151936;
            int next=max_element(logits,logits+151936)-logits;
            if(temp>0) {
                vector<int> order(151936);
                iota(order.begin(),order.end(),0);
                partial_sort(order.begin(),order.begin()+20,order.end(),[&](int a,int b){return logits[a]>logits[b];});
                vector<double> weights;
                for(int i=0;i<20;++i) weights.push_back(exp((logits[order[i]]-logits[next])/temp));
                double limit=0.8*accumulate(weights.begin(),weights.end(),0.0);
                size_t n=0;
                do {limit-=weights[n++];} while(limit>0 && n<20);
                next=order[discrete_distribution<int>(weights.begin(),weights.begin()+n)(rng)];
            }
            if(next==151667) hidden=true;
            else if(next==151668) hidden=false;
            else if(next>=151643) break;
            else if(!hidden) cout<<next<<" ";
            ids.assign(1,next);
            cache.clear();
            for(size_t i=1;i<out.size();++i) cache.emplace_back(std::move(out[i]));
        }
        cout<<endl;
    }
    return 0;
} catch(const exception& e) { cerr<<e.what()<<endl;return 1; }
