#pragma once
#include "llama.h"
#include <chrono>
#include <condition_variable>
#include <memory>
#include <mutex>
#include <sys/stat.h>
#include <thread>
#include <vector>

// Access only under the inference mutex. No messages, samplers or live contexts here.
class GodaiWeights {
    using Clock = std::chrono::steady_clock;
    std::mutex& lock;
    std::condition_variable changed;
    Clock::time_point deadline{};
    bool done = false;
    int tier = -1;
    struct stat identity{};
    std::thread reaper;

    void expire() {
        std::unique_lock<std::mutex> hold(lock);
        while (!done) {
            if (!model) changed.wait(hold);
            else if (Clock::now() >= deadline) clear();
            else changed.wait_until(hold, deadline);
        }
    }

public:
    std::unique_ptr<llama_model, decltype(&llama_model_free)> model{nullptr, llama_model_free};
    std::vector<uint8_t> systemOnly;

    explicit GodaiWeights(std::mutex& mutex) : lock(mutex) {
        reaper = std::thread([this] { expire(); });
    }

    ~GodaiWeights() {
        {
            std::lock_guard<std::mutex> hold(lock);
            done = true;
            changed.notify_one();
        }
        reaper.join();
    }

    static bool same(const struct stat& a, const struct stat& b) {
#ifdef __APPLE__
        const auto x = a.st_ctimespec, y = b.st_ctimespec;
#else
        const auto x = a.st_ctim, y = b.st_ctim;
#endif
        return a.st_dev == b.st_dev && a.st_ino == b.st_ino && a.st_size == b.st_size &&
               x.tv_sec == y.tv_sec && x.tv_nsec == y.tv_nsec;
    }

    void select(int next, const struct stat& source) {
        if (tier != next || !same(identity, source) || Clock::now() >= deadline) clear();
        tier = next;
        identity = source;
    }

    void retain() {
        deadline = Clock::now() + std::chrono::seconds(45);
        changed.notify_one();
    }

    void clear() {
        tier = -1;
        model.reset();
        std::vector<uint8_t>().swap(systemOnly);
    }
};
