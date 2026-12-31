// Read just two frozen output rows from the pinned local Chi checkpoint.
#include "llama.h"
#include "gguf.h"
#include <fstream>
#include <memory>
#include <iomanip>
#include <iostream>
#include <vector>
#include <stdexcept>
using namespace std;

int main(int argc, char **argv) try {
    if (argc != 2) return 2;
    llama_log_set([](ggml_log_level level, const char* text, void*) {
        if (level == GGML_LOG_LEVEL_ERROR) cerr << text;
    }, nullptr);
    llama_backend_init();
    auto mp = llama_model_default_params();
    mp.vocab_only = true;
    unique_ptr<llama_model, decltype(&llama_model_free)> model(
        llama_model_load_from_file(argv[1], mp), llama_model_free);
    unique_ptr<gguf_context, decltype(&gguf_free)> file(
        gguf_init_from_file(argv[1], {true, nullptr}), gguf_free);
    if (!model || !file) throw runtime_error("load");
    auto ctx = file.get();
    auto id = gguf_find_tensor(ctx, "output.weight");
    if (id < 0) id = gguf_find_tensor(ctx, "token_embd.weight");
    if (id < 0) throw runtime_error("projection not found");
    auto shape = gguf_get_tensor_ne(ctx,id);
    auto type = gguf_get_tensor_type(ctx,id);
    auto decode = ggml_get_type_traits(type)->to_float;
    if (shape[0]!=1024 || !decode) throw runtime_error("unsupported projection");
    cerr << gguf_get_tensor_name(ctx,id) << " " << ggml_type_name(type) << endl;
    const auto size = ggml_row_size(type,shape[0]);
    vector<char> bytes(size);
    vector<float> row(shape[0]);
    ifstream stream(argv[1], ios::binary);
    for (string label : {"Yes","No"}) {
        llama_token token;
        if (llama_tokenize(llama_model_get_vocab(model.get()),label.data(),label.size(),&token,1,false,false)!=1 ||
            token<0 || token>=shape[1]) throw runtime_error("token");
        stream.seekg(gguf_get_data_offset(ctx)+gguf_get_tensor_offset(ctx,id)+size*token);
        if (!stream.read(bytes.data(),size)) throw runtime_error("read row");
        decode(bytes.data(),row.data(),shape[0]);
        for (auto v : row) cout << setprecision(9) << v << ' ';
        cout << '\n';
    }
} catch(const exception &e) {
    cerr << e.what() << endl;
    return 1;
}
