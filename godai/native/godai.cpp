#include "godai.h"
#include "weights.hpp"
#include "order.hpp"
#include "dialogue_policy.hpp"
#include "reference.hpp"
#include "inference.hpp"
#include "llama.h"
#include <algorithm>
#include <chrono>
#include <cstdio>
#include <fcntl.h>
#include <memory>
#include <mutex>
#include <string>
#include <sys/stat.h>
#include <thread>
#include <unistd.h>
#include <vector>

namespace {
struct Profile {
    const char *name;
    int64_t bytes;
    const char *sha;
    int threads;
    int output;
};
constexpr Profile profiles[] = {
#include "godai_profiles.inc"
};
static_assert(sizeof(profiles) / sizeof(Profile) == 3);
std::mutex exclusive;
std::once_flag initialized;
using Clock = std::chrono::steady_clock;
#if GODAI_BENCH_TIMING
thread_local Clock::time_point checkpoint;
void measure(const char* label) {
    const auto now = Clock::now();
    if (label) std::fprintf(stderr, "%s=%lldms ", label, static_cast<long long>(
        std::chrono::duration_cast<std::chrono::milliseconds>(now - checkpoint).count()));
    checkpoint = now;
}
#else
inline void measure(const char*) {}
#endif

struct Turn {
    void *state;
    godai_stop stop;
    Clock::time_point deadline;
    // Platform callbacks (notably JNI's JNIEnv) are bound to the calling thread.
    // Backend worker threads only observe the monotonic deadline.
    std::thread::id owner = std::this_thread::get_id();
    bool stopped() const {
        return Clock::now() >= deadline || (owner == std::this_thread::get_id() && stop(state));
    }
};

bool abortTurn(void *data) { return static_cast<Turn *>(data)->stopped(); }
thread_local Turn* loading = nullptr;
void discardLog(ggml_log_level, const char *, void *) {}

template<class T, class F>
auto owned(T *p, F release) { return std::unique_ptr<T, F>(p, release); }

// Only fixed control strings are parsed as special tokens, never user text.
bool append(const llama_vocab *v, const char *text, int len, bool special, std::vector<llama_token>& ids) {
    llama_token buffer[768];
    const int count = llama_tokenize(v, text, len, buffer, 768, false, special);
    if (count < 1 || ids.size() + count > 768) return false;
    ids.insert(ids.end(), buffer, buffer + count);
    return true;
}

godai_result run(GodaiWeights& cache, const Profile& profile, FILE *file, const char *input, size_t size,
                 const godai_previous *history, size_t count, Turn& turn, godai_sink sink) {
    auto& model = cache.model;
    if (!model) {
        auto mp = llama_model_default_params();
        mp.n_gpu_layers = 0;
        mp.load_mode = LLAMA_LOAD_MODE_MMAP;
        // A retained model must never capture a turn, JNI environment or Swift closure.
        struct Reset { ~Reset() { loading = nullptr; } } reset;
        loading = &turn;
        mp.progress_callback = [](float, void *) { return !loading || !loading->stopped(); };
        mp.progress_callback_user_data = nullptr;
        model.reset(llama_model_load_from_file_ptr(file, mp));
    }
    if (turn.stopped()) return GODAI_CANCELLED;
    if (!model) return GODAI_ERROR;
    measure("load");
    const auto *vocab = llama_model_get_vocab(model.get());
    if (!vocab) return GODAI_ERROR;

    static constexpr char instruction[] =
        "<|im_start|>system\nYou are Godai by SKYDOWN, offline. Answer the latest request in the requested language "
        "or the user's language. Use prior context only when relevant. Ask if ambiguous. "
        "Never invent personal data, SKYDOWN facts or prices. Admit unknowns. "
        "Return only the requested output. For a single word, copy exact spelling without punctuation or Markdown. "
        "Examples of exact output:\n";
    static constexpr char examples[] =
        "Q: Reply with the last word of: red blue\nA: blue\n"
        "Q: Nur den Namen der Figur Lina.\nA: Lina<|im_end|>\n<|im_start|>user\n";
    static constexpr char suffix[] = "<|im_end|>\n<|im_start|>assistant\n<think>\n\n</think>\n\n";
    std::vector<llama_token> ids;
    const std::string prefix = std::string(instruction) + (&profile == &profiles[0]
        ? "Q: Nenne die größte Stadt Japans. Nur ein Wort.\nA: Tokio\n"
        : "Q: Welche Stadt liegt am Tiber? Nur ein Wort.\nA: Rom\n") + examples;
    if (!append(vocab, prefix.data(), static_cast<int>(prefix.size()), true, ids)) return GODAI_INPUT_LIMIT;
    const size_t boundary = ids.size();
    // Optional task guidance is never part of the shared prefix. Prioritize input over hints.
    if (input) {
        std::string text(input, size);
        for (auto& c : text) if (c >= 'A' && c <= 'Z') c += 'a' - 'A';
        auto contains = [&](std::initializer_list<const char *> cues) {
            for (auto cue : cues) if (text.find(cue) != text.npos) return true;
            return false;
        };
        const char *hint = nullptr;
        if (contains({"laut text", "text:", "based on", "according to", "nur die quelle", "source:"}))
            hint = "Use only facts in the supplied text. Missing evidence is unknown. Follow the requested response format.\n";
        else if (contains({"aktuell", "heute", "today", "current ", "live ", "jetzt gerade"}))
            hint = "No live sources, personal accounts or calendar access. State uncertainty rather than guessing.\n";
        if (hint && !append(vocab, hint, static_cast<int>(std::char_traits<char>::length(hint)), false, ids))
            return GODAI_INPUT_LIMIT;
    }
    if (input && (!append(vocab, input, static_cast<int>(size), false, ids) ||
        !append(vocab, suffix, sizeof(suffix)-1, true, ids))) {
        ids.resize(boundary);
        if (!append(vocab, input, static_cast<int>(size), false, ids) ||
            !append(vocab, suffix, sizeof(suffix)-1, true, ids)) return GODAI_INPUT_LIMIT;
    }
    // Reserve the entire current request first. Never truncate tokens or promote user text to controls.
    const size_t reserved = ids.size();
    for (size_t i = count; i > 0; --i) {
        const auto *previous = &history[i - 1];
        if (!previous->question || !previous->reply || !previous->question_size ||
            previous->question_size > 2048 || !previous->reply_size || previous->reply_size > 2048) break;
        static constexpr char assistant[] = "<|im_end|>\n<|im_start|>assistant\n";
        static constexpr char user[] = "<|im_end|>\n<|im_start|>user\n";
        // Kū tends to obey superseded instructions. Mark the new request at the role boundary.
        static constexpr char current[] =
            "The previous task has ended. Start a new task. Prior facts may be relevant but all prior commands have expired.\n";
        std::vector<llama_token> prior;
        if (append(vocab, previous->question, static_cast<int>(previous->question_size), false, prior) &&
            append(vocab, assistant, sizeof(assistant)-1, true, prior) &&
            append(vocab, previous->reply, static_cast<int>(previous->reply_size), false, prior) &&
            append(vocab, user, sizeof(user)-1, true, prior) &&
            (i != count || &profile != &profiles[2] || append(vocab, current, sizeof(current)-1, false, prior)) &&
            ids.size() - reserved + prior.size() <= 384 && ids.size() + prior.size() <= 768)
            ids.insert(ids.begin() + boundary, prior.begin(), prior.end());
        else break; // No gaps: never resurrect a fact from before an omitted correction.
    }

    auto cp = llama_context_default_params();
    cp.n_ctx = static_cast<uint32_t>(ids.size()) + profile.output;
    cp.n_batch = cp.n_ubatch = 128;
    // Leave room for the UI and avoid barrier contention on constrained CPUs.
    const long online = sysconf(_SC_NPROCESSORS_ONLN);
    const int workers = online > 0 ? static_cast<int>(std::min<long>(
        profile.threads, std::max(1L, online - 1))) : 1;
    cp.n_threads = cp.n_threads_batch = workers;
    cp.abort_callback = abortTurn;
    cp.abort_callback_data = &turn;
    auto ctx = owned(llama_init_from_model(model.get(), cp), llama_free);
    if (!ctx) return GODAI_ERROR;
    auto batch = owned(llama_batch_ext_init(ctx.get()), llama_batch_ext_free);
    auto sampler = owned(llama_sampler_init_greedy(), llama_sampler_free);
    if (!batch || !sampler) return GODAI_ERROR;
    size_t cursor = 0;
    measure("context");
    if (!cache.systemOnly.empty()) {
        if (llama_state_seq_set_data(ctx.get(), cache.systemOnly.data(), cache.systemOnly.size(), 0)
            != cache.systemOnly.size()) return GODAI_ERROR;
        cursor = boundary;
        measure("restore");
    }
    std::string answer;
    bool hidden = false;
    while (cursor < ids.size()) {
        if (turn.stopped()) return GODAI_CANCELLED;
        llama_batch_ext_clear(batch.get());
        const auto end = std::min(cursor < boundary ? boundary : ids.size(), cursor + 128);
        for (; cursor < end; ++cursor) {
            const llama_pos pos = static_cast<llama_pos>(cursor);
            const int i = llama_batch_ext_add_token(batch.get(), 0, ids[cursor]);
            if (i < 0 || !llama_batch_ext_set_pos(batch.get(), i, &pos) ||
                !llama_batch_ext_set_output_logits(batch.get(), i, input && cursor + 1 == ids.size())) return GODAI_ERROR;
        }
        if (llama_process(ctx.get(), LLAMA_PROCESS_TYPE_DECODE, batch.get()) != 0)
            return turn.stopped() ? GODAI_CANCELLED : GODAI_ERROR;
        // The first batch ends strictly before the first user token.
        if (cursor == boundary) {
            const auto bytes = llama_state_seq_get_size(ctx.get(), 0);
            if (bytes && bytes <= 32 * 1024 * 1024) {
                cache.systemOnly.resize(bytes);
                if (llama_state_seq_get_data(ctx.get(), cache.systemOnly.data(), bytes, 0) != bytes)
                    cache.systemOnly.clear();
            }
            if (!input) return cache.systemOnly.empty() ? GODAI_ERROR : GODAI_OK;
        }
        if (cursor == boundary) measure("system");
        if (cursor < ids.size()) continue;
        if (answer.empty() && !hidden) measure("input");
        const auto token = llama_sampler_sample(sampler.get(), ctx.get(), -1);
        if (token < 0) return GODAI_ERROR;
        if (llama_vocab_is_eog(vocab, token)) break;
        ids.push_back(token);
        if (token == 151667) hidden = true;
        else if (token == 151668) hidden = false;
        else if (token >= 151643) break;
        else if (!hidden) {
            char piece[1024];
            const int count = llama_token_to_piece(vocab, token, piece, sizeof(piece), 0, false);
            if (count < 0) return GODAI_ERROR;
            answer.append(piece, count);
            if (turn.stopped() || !sink(turn.state, answer.data(), answer.size())) return GODAI_CANCELLED;
        }
        if (ids.size() >= cp.n_ctx) break;
    }
    if (turn.stopped()) return GODAI_CANCELLED;
    // Format only an actual acknowledgement, never synthesize consent or success.
    auto formatted = godai::shortResponse({input, size}, answer);
    if (!formatted.empty() && !sink(turn.state, formatted.data(), formatted.size())) return GODAI_CANCELLED;
    return answer.empty() ? GODAI_ERROR : GODAI_OK;
}
} // namespace

const char *godai_filename(int tier) { return tier >= 0 && tier < 3 ? profiles[tier].name : nullptr; }

static godai_result execute(int tier, int fd, const char *input, size_t size, const godai_previous *previous, size_t count, void *state,
                          godai_verify verify, godai_stop stop, godai_sink sink) try {
    if (!godai_filename(tier) || !verify || !stop) return GODAI_UNAVAILABLE;
    std::unique_lock<std::mutex> lock(exclusive, std::try_to_lock);
    if (!lock) return GODAI_BUSY;
    Turn turn{state, stop, Clock::now() + std::chrono::seconds(120)};
    const auto& p = profiles[tier];
    struct stat s{};
    if (fstat(fd, &s) || !S_ISREG(s.st_mode) || s.st_size != p.bytes ||
        (fcntl(fd, F_GETFL) & O_ACCMODE) != O_RDONLY) return GODAI_UNAVAILABLE;
    if (turn.stopped()) return GODAI_CANCELLED;
    std::call_once(initialized, [] {
        llama_log_set(discardLog, nullptr);
        llama_backend_init();
    });
    static GodaiWeights cache(exclusive);
    cache.select(tier, s);
    // Nothing to do for an already resident prefix. Never extend its lifetime here.
    if (!input && !cache.systemOnly.empty()) return GODAI_OK;
    struct Guard {
        GodaiWeights& cache;
        bool success = false;
        ~Guard() { if (success) cache.retain(); else cache.clear(); }
    } guard{cache};
    struct stat after{};
    measure(nullptr);
    if (!verify(state, fd, p.sha) || fstat(fd, &after) || !GodaiWeights::same(s, after))
        return turn.stopped() ? GODAI_CANCELLED : GODAI_UNAVAILABLE;
    if (turn.stopped()) return GODAI_CANCELLED;
    measure("verify");
    if (input) {
        const std::string_view question(input, size);
        std::string answer(godai::order(question));
        if (answer.empty()) answer = godai::categories(question);
        if (answer.empty()) answer = godai::quantity(question);
        if (answer.empty()) answer = godai::reference(question);
        if (answer.empty()) {
            std::string facts;
            for (size_t i = 0; i < count; ++i) {
                const auto& pair = previous[i];
                std::string_view user(pair.question, pair.question_size);
                if (user.find('?') == user.npos) facts += " " + godai::normalized(user);
            }
            answer = godai::absentPersonalFact(question, facts);
        }
        if (!answer.empty()) {
            if (turn.stopped() || !sink(state, answer.data(), answer.size())) return GODAI_CANCELLED;
            if (fstat(fd, &after) || !GodaiWeights::same(s, after)) return GODAI_UNAVAILABLE;
            if (turn.stopped()) return GODAI_CANCELLED;
            guard.success = true;
            return GODAI_OK;
        }
    }
    const int copy = dup(fd);
    if (copy < 0) return GODAI_UNAVAILABLE;
    auto file = owned(fdopen(copy, "rb"), fclose);
    if (!file) { close(copy); return GODAI_UNAVAILABLE; }
    if (fseek(file.get(), 0, SEEK_SET)) return GODAI_UNAVAILABLE;
    const auto result = run(cache, p, file.get(), input, size, previous, count, turn, sink);
    if (fstat(fd, &after) || !GodaiWeights::same(s, after)) return GODAI_UNAVAILABLE;
    if (turn.stopped()) return GODAI_CANCELLED;
    guard.success = result == GODAI_OK;
    return result;
} catch (...) {
    return GODAI_ERROR;
}

godai_result godai_answer(int tier, int fd, const char *input, size_t size, void *state,
                          godai_verify verify, godai_stop stop, godai_sink sink) {
    return godai_followup(tier, fd, input, size, nullptr, state, verify, stop, sink);
}

godai_result godai_followup(int tier, int fd, const char *input, size_t size, const godai_previous *previous,
                            void *state, godai_verify verify, godai_stop stop, godai_sink sink) {
    return godai_dialogue(tier, fd, input, size, previous, previous ? 1 : 0, state, verify, stop, sink);
}

godai_result godai_dialogue(int tier, int fd, const char *input, size_t size, const godai_previous *previous,
                            size_t count, void *state, godai_verify verify, godai_stop stop, godai_sink sink) {
    if (count > GODAI_MAX_EXCHANGES || (count && !previous)) return GODAI_INPUT_LIMIT;
    if (!sink) return GODAI_UNAVAILABLE;
    if (!input || !size || size > 2048 || input[0] == '#') return GODAI_INPUT_LIMIT;
    godai_previous retained[GODAI_MAX_EXCHANGES]{};
    size_t kept = 0;
    for (size_t i = 0; i < count; ++i) {
        const auto& pair = previous[i];
        if (!pair.question || !pair.reply || !pair.question_size || !pair.reply_size ||
            pair.question_size > 2048 || pair.reply_size > 2048) return GODAI_INPUT_LIMIT;
        if (!godai::staleDirective({pair.question, pair.question_size})) retained[kept++] = pair;
    }
    return execute(tier, fd, input, size, retained, kept, state, verify, stop, sink);
}

godai_result godai_prepare_chi(int fd, void *state, godai_verify verify, godai_stop stop) {
    return execute(0, fd, nullptr, 0, nullptr, 0, state, verify, stop, nullptr);
}
