#include <godai/sdk.hpp>
#include <godai/film_review.hpp>
#include <godai.h>
#include <atomic>
#include <chrono>
#include <fcntl.h>
#include <iostream>
#include <thread>
#include <unistd.h>

namespace {
using namespace godai::sdk;
using namespace std::chrono;
std::atomic_bool entered{false};
// Hold the real engine mutex during verification. Never approve a model in this test.
bool hold(int, const char*, const std::atomic_bool& closed) noexcept {
    entered.store(true);
    const auto deadline = steady_clock::now() + seconds(5);
    while (!closed.load() && steady_clock::now() < deadline) std::this_thread::yield();
    return false;
}
bool reject(int, const char*, const std::atomic_bool&) noexcept { return false; }
}

int main(int argc, char** argv) {
    if (argc != 2) return 2;
    const int dir = open(argv[1], O_RDONLY | O_DIRECTORY | O_NOFOLLOW);
    if (dir < 0) return 2;
    const int a = openat(dir, godai_filename(0), O_RDONLY | O_NOFOLLOW);
    const int b = openat(dir, godai_filename(0), O_RDONLY | O_NOFOLLOW);
    close(dir);
    if (a < 0 || b < 0) return 2;
    int errors = 0;
    auto check = [&](const char* name, bool pass) {
        std::cout << name << ',' << pass << '\n';
        errors += !pass;
    };
    Session first(Model::chi), second(Model::chi);
    Response result{Status::engineError};
    std::thread worker([&] { result = first.ask({"synthetic"}, {a, hold}); });
    auto deadline = steady_clock::now() + seconds(5);
    while (!entered.load() && steady_clock::now() < deadline) std::this_thread::yield();
    auto other = second.ask({"different"}, {b, reject});
    first.close();
    worker.join();
    check("concurrent_busy", entered && other.status == Status::busy && other.text.empty());
    check("cancel_during_verify", result.status == Status::cancelled && result.text.empty());
    check("closed_not_reused", first.ask({"x"}, {a, reject}).status == Status::closed);
    auto denied = second.ask({"x"}, {b, reject});
    check("verification_denied", denied.status == Status::unavailable && denied.text.empty());
    close(a);
    close(b);
    PrivatePermissions tools{false, false, false, true};
    Session one(Model::chi, tools, {{"sample","1",{{"key","value"}}}});
    Session two(Model::chi, tools, {{"sample","2",{{"key","other"}}}});
    check("catalog_isolated", one.resolve({"key"}, "sample").result.text == "value" &&
          two.resolve({"key"}, "sample").result.text == "other");
    one.close();
    check("catalog_revoked", one.resolve({"key"}, "sample").result.status == Status::closed);
    check("malformed_utf8", two.resolve({"\xc0\x80"}, "sample").result.status == Status::invalidInput);
    FilmReview review({true, true, true, true});
    check("grant_consumed", review.checkDuration({1,1}) == ReviewResult::denied &&
          review.checkSubtitles({Requirement::required, Availability::present}) == ReviewResult::closed);
    return errors ? 1 : 0;
}
