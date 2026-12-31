#include <godai/apple_verify.hpp>
#include <fcntl.h>

// Use a trusted local path to an existing Chi GGUF file on a worker thread.
godai::sdk::Response askChi(const char* path, std::string_view question) {
    using namespace godai::sdk;
    Session session(Model::chi);
    const int fd = open(path, O_RDONLY | O_CLOEXEC | O_NOFOLLOW | O_NONBLOCK);
    if (fd < 0) return {Status::unavailable};
    auto response = session.ask({question}, {fd, verifyApple});
    session.close();
    close(fd);
    return response;
}
