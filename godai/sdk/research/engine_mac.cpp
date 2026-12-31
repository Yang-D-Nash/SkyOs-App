// One macOS process per profile. No host session, prompt argument or chat logging.
#include <godai/apple_verify.hpp>
#include <godai.h>
#include <chrono>
#include <fcntl.h>
#include <iostream>
#include <sys/resource.h>
#include <unistd.h>

namespace {
using namespace godai::sdk;
struct Case { std::string_view input, expected; };
constexpr Case tasks[] = {
    {"Antworte nur mit dem Wort Kiesel.", "Kiesel"},
    {"Reply with only the word Meadow.", "Meadow"},
    {"Gib nur das letzte Wort aus der Liste aus: Glas, Wald, Regen", "Regen"},
    {"Return only the first word of this list: Cloud, Stone, Water", "Cloud"},
    {"Welcher Monat folgt direkt auf April? Nur der Monatsname.", "Mai"},
    {"Which day comes immediately after Tuesday? One word only.", "Wednesday"}
};

std::string_view trim(std::string_view s) {
    constexpr auto space = " \t\r\n";
    const auto start = s.find_first_not_of(space);
    if (start == s.npos) return {};
    return s.substr(start, s.find_last_not_of(space) - start + 1);
}
}

int main(int argc, char** argv) {
    using namespace godai::sdk;
    using namespace std::chrono;
    if (argc != 3) return 2;
    const std::string_view profile = argv[1];
    if (profile != "chi" && profile != "ka" && profile != "ku") return 2;
    const auto model = profile == "chi" ? Model::chi : profile == "ka" ? Model::ka : Model::ku;
    const char* filename = godai_filename(static_cast<int>(model));
    if (!filename) return 2;
    const int dir = open(argv[2], O_RDONLY | O_CLOEXEC | O_DIRECTORY | O_NOFOLLOW);
    if (dir < 0) return 2;
    PrivatePermissions permissions{true, true, true, false, true, true};
    Session session(model, permissions, {});
    std::cout << "sdk,profile,round,case,status,engine,exact,elapsed_us,process_peak_rss_bytes\n";
    bool complete = true;
    for (unsigned round = 0; round < 3; ++round) {
        unsigned index = 0;
        for (const auto& task : tasks) {
            const int fd = openat(dir, filename, O_RDONLY | O_CLOEXEC | O_NOFOLLOW | O_NONBLOCK);
            if (fd < 0) { close(dir); return 2; }
            const auto start = steady_clock::now();
            const auto answer = session.resolveWithEngine({task.input}, {fd, verifyApple});
            const auto elapsed = duration_cast<microseconds>(steady_clock::now() - start).count();
            close(fd);
            struct rusage usage{};
            const auto peak = getrusage(RUSAGE_SELF, &usage) == 0 ? usage.ru_maxrss : -1L;
            const bool engine = answer.evidence == Evidence::unverifiedEngine;
            const bool exact = engine && trim(answer.result.text) == task.expected;
            complete &= engine && peak >= 0;
            std::cout << version << ',' << profile << ',' << round << ',' << index++ << ','
                      << static_cast<int>(answer.result.status) << ',' << engine << ',' << exact
                      << ',' << elapsed << ',' << peak << '\n';
            if (!answer.result) { session.close(); close(dir); return 2; }
        }
    }
    session.close();
    close(dir);
    return complete ? 0 : 2;
}
