// Synthetic host comparison only. Run via compare-hybrids.mjs (hash and fixture checks).
#include "llama.h"
#include <chrono>
#include <iostream>
#include <memory>
#include <stdexcept>
#include <vector>
using namespace std;
using Clock = chrono::steady_clock;
static long ms(Clock::time_point start) {
    return chrono::duration_cast<chrono::milliseconds>(Clock::now()-start).count();
}
int main(int argc, char **argv) try {
    if (argc != 3 && argc != 5) return 2;
    const string mode = argc == 5 ? argv[3] : "greedy";
    if (mode != "greedy" && mode != "cool" && mode != "balanced") return 2;
    const uint32_t seed = argc == 5 ? stoul(argv[4]) : 42;
    llama_log_set([](ggml_log_level level, const char* text, void*) {
        if (level == GGML_LOG_LEVEL_ERROR) cerr << text;
    }, nullptr);
    llama_backend_init();
    auto mp = llama_model_default_params();
    mp.n_gpu_layers = 0;
    unique_ptr<llama_model, decltype(&llama_model_free)> model(
        llama_model_load_from_file(argv[1], mp), llama_model_free);
    if (!model) throw runtime_error("load");
    char arch[64]{};
    llama_model_meta_val_str(model.get(), "general.architecture", arch, sizeof arch);
    if (string(arch) != argv[2]) throw runtime_error("architecture");
    const auto *v = llama_model_get_vocab(model.get());
    const bool bos = string(arch) == "lfm2";
    if (!v || llama_vocab_get_add_bos(v) != bos) throw runtime_error("BOS");
    string line;
    while (getline(cin,line)) {
        auto start = Clock::now();
        for (auto &ch : line) if (ch == '\x1e') ch = '\n';
        vector<llama_token> ids(768);
        int n = llama_tokenize(v,line.data(),line.size(),ids.data(),ids.size(),bos,true);
        if (n <= 0) throw runtime_error("input size");
        ids.resize(n);
        auto cp = llama_context_default_params();
        cp.n_ctx = 1024;
        cp.n_batch = cp.n_ubatch = 128;
        cp.n_threads = cp.n_threads_batch = 2;
        unique_ptr<llama_context, decltype(&llama_free)> ctx(
            llama_init_from_model(model.get(),cp),llama_free);
        if (!ctx) throw runtime_error("context");
        unique_ptr<llama_batch_ext, decltype(&llama_batch_ext_free)> batch(
            llama_batch_ext_init(ctx.get()),llama_batch_ext_free);
        unique_ptr<llama_sampler, decltype(&llama_sampler_free)> sampler(
            mode == "greedy" ? llama_sampler_init_greedy() :
                llama_sampler_chain_init(llama_sampler_chain_default_params()),llama_sampler_free);
        if (!batch || !sampler) throw runtime_error("allocation");
        if (mode != "greedy") {
            llama_sampler_chain_add(sampler.get(), llama_sampler_init_top_k(20));
            llama_sampler_chain_add(sampler.get(), llama_sampler_init_top_p(mode == "cool" ? 0.8f : 0.9f,1));
            llama_sampler_chain_add(sampler.get(), llama_sampler_init_temp(mode == "cool" ? 0.25f : 0.65f));
            llama_sampler_chain_add(sampler.get(), llama_sampler_init_dist(seed));
        }
        size_t cursor = 0;
        string result;
        long first = -1;
        bool eos = false;
        while (ids.size() < size_t(n+192)) {
            llama_batch_ext_clear(batch.get());
            auto end = min(ids.size(),cursor+128);
            for (;cursor<end;cursor++) {
                llama_pos pos = cursor;
                int i = llama_batch_ext_add_token(batch.get(),0,ids[cursor]);
                if (i<0 || !llama_batch_ext_set_pos(batch.get(),i,&pos) ||
                    !llama_batch_ext_set_output_logits(batch.get(),i,cursor+1==ids.size()))
                    throw runtime_error("batch");
            }
            if (llama_process(ctx.get(),LLAMA_PROCESS_TYPE_DECODE,batch.get()))
                throw runtime_error("decode");
            if (cursor<ids.size()) continue;
            auto id = llama_sampler_sample(sampler.get(),ctx.get(),-1);
            if (id<0) throw runtime_error("sample");
            if (llama_vocab_is_eog(v,id)) { eos=true; break; }
            if (llama_vocab_is_control(v,id)) break;
            char piece[2048];
            int len = llama_token_to_piece(v,id,piece,sizeof piece,0,false);
            if (len<0) throw runtime_error("piece");
            if (first<0 && len) first=ms(start);
            result.append(piece,len);
            ids.push_back(id);
        }
        if (result.find("<think>") != string::npos || result.find("</think>") != string::npos)
            throw runtime_error("unexpected reasoning channel");
        cout << first << ' ' << ms(start) << ' ' << n << ' ' << ids.size()-n << ' ' << eos << ' ';
        for (unsigned char c : result) printf("%02x",c);
        cout << endl;
    }
    model.reset();
    llama_backend_free();
    return 0;
} catch(const exception& e) { cerr<<e.what()<<endl;return 1; }
