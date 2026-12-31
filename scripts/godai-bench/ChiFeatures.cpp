// Frozen Qwen3 host: last hidden state and binary logit margin. Synthetic inputs only.
#include "llama.h"
#include <iostream>
#include <memory>
#include <stdexcept>
#include <vector>
#include <algorithm>
#include <iomanip>
using namespace std;

int main(int argc, char **argv) try {
    if (argc != 3) return 2;
    const bool student = string(argv[2]) == "chi";
    if (!student && string(argv[2]) != "ka" && string(argv[2]) != "ku") return 2;
    llama_log_set([](ggml_log_level level, const char* text, void*) {
        if (level == GGML_LOG_LEVEL_ERROR) cerr << text;
    }, nullptr);
    llama_backend_init();
    auto mp = llama_model_default_params();
    mp.n_gpu_layers = 0;
    unique_ptr<llama_model, decltype(&llama_model_free)> model(
        llama_model_load_from_file(argv[1], mp), llama_model_free);
    if (!model) throw runtime_error("load");
    const auto *v = llama_model_get_vocab(model.get());
    auto cp = llama_context_default_params();
    cp.n_ctx = cp.n_batch = cp.n_ubatch = 256;
    cp.n_threads = cp.n_threads_batch = 2;
    cp.embeddings = student;
    cp.pooling_type = LLAMA_POOLING_TYPE_NONE;
    unique_ptr<llama_context, decltype(&llama_free)> ctx(
        llama_init_from_model(model.get(),cp),llama_free);
    if (!ctx) throw runtime_error("context");
    unique_ptr<llama_batch_ext, decltype(&llama_batch_ext_free)> batch(
        llama_batch_ext_init(ctx.get()),llama_batch_ext_free);
    if (!batch) throw runtime_error("allocation");
    auto token = [&](const string &label) {
        llama_token id;
        if (llama_tokenize(v,label.data(),label.size(),&id,1,false,false)!=1)
            throw runtime_error("not a single token: "+label);
        return id;
    };
    auto yes = token("Yes"), no = token("No");
    vector<llama_token> previous;
    string line;
    while (getline(cin,line)) {
        replace(line.begin(),line.end(),'\x1e','\n');
        vector<llama_token> ids(256);
        int n = llama_tokenize(v,line.data(),line.size(),ids.data(),ids.size(),false,true);
        if (n<=0) throw runtime_error("length");
        // Opt-in lab only: reuse the identical token prefix, always recompute the last token.
        int start = 0;
        if (getenv("GODAI_SYNTHETIC_PREFIX")) {
            while (start < n-1 && start < int(previous.size()) && previous[start] == ids[start]) ++start;
            previous.assign(ids.begin(), ids.begin()+n);
        }
        auto memory = llama_get_memory(ctx.get());
        if (!start || !llama_memory_seq_rm(memory,0,start,-1)) {
            llama_memory_clear(memory,true);
            start = 0;
        }
        llama_batch_ext_clear(batch.get());
        for (int j=start;j<n;j++) {
            llama_pos pos = j;
            int idx = llama_batch_ext_add_token(batch.get(),0,ids[j]);
            if (idx<0 || !llama_batch_ext_set_pos(batch.get(),idx,&pos) ||
                !llama_batch_ext_set_output_logits(batch.get(),idx,j+1==n))
                throw runtime_error("batch");
        }
        if (llama_process(ctx.get(),LLAMA_PROCESS_TYPE_DECODE,batch.get()))
            throw runtime_error("decode");
        auto logits = llama_get_logits_ith(ctx.get(),-1);
        if (!logits) throw runtime_error("no logits");
        cout << setprecision(9) << logits[yes]-logits[no];
        if (student) {
            auto h = llama_get_embeddings_ith(ctx.get(),-1);
            if (!h) throw runtime_error("no embedding");
            for (int i=0;i<llama_model_n_embd_out(model.get());i++) cout << ' ' << h[i];
        }
        cout << endl;
    }
} catch(const exception &e) {
    cerr << e.what() << endl;
    return 1;
}
