// Fixed synthetic catalogue only. No user prompts, persistent sessions or transcripts.
#include <godai/apple_verify.hpp>
#include <godai.h>
#include <fcntl.h>
#include <fstream>
#include <iostream>
#include <sstream>
#include <unistd.h>
using namespace godai::sdk;
int main(int argc, char** argv) {
    std::ifstream file("research/facts.tsv");
    if (!file) return 2;
#ifdef STRICT_FACTS
    if (argc != 1) return 2;
    (void)argv;
    PrivatePermissions permissions;
    permissions.allowGlossary = true;
    Session session(Model::chi, permissions, {});
#else
    if (argc != 3) return 2;
    std::string profile = argv[1];
    if (profile != "chi" && profile != "ka" && profile != "ku") return 2;
    Model model = profile == "chi" ? Model::chi : profile == "ka" ? Model::ka : Model::ku;
    int dir = open(argv[2], O_RDONLY | O_DIRECTORY | O_NOFOLLOW);
    if (dir < 0) return 2;
    Session session(model, {true,true,true,false,true,true,true,true}, {});
#endif
    std::cout << "id,group,lang,status,source,revision,match,preview_hex\n";
    std::string line;
    unsigned id = 0;
    while (std::getline(file,line)) {
        std::istringstream row(line);
        std::string group, lang, question, expected;
        if (!getline(row,group,'\t') || !getline(row,lang,'\t') || !getline(row,question,'\t') ||
            !getline(row,expected)) return 2;
#ifdef STRICT_FACTS
        auto answer = session.ground({question});
#else
        int fd = openat(dir, godai_filename(int(model)), O_RDONLY | O_NOFOLLOW | O_NONBLOCK);
        if (fd < 0) return 2;
        auto answer = session.resolveWithEngine({question}, {fd, verifyApple});
        close(fd);
#endif
        const auto& r = answer.result;
        std::string_view text = r.text;
        const auto begin = text.find_first_not_of(" \r\n\t");
        if (begin != text.npos) text = text.substr(begin, text.find_last_not_of(" \r\n\t")-begin+1);
        bool match = r && text == expected;
#ifdef STRICT_FACTS
        if (group == "missing") match = r.status == Status::noMatch && r.text.empty() &&
            answer.evidence == Evidence::insufficient && r.source.empty() && r.revision.empty();
        else match = match && answer.evidence == Evidence::reference && !r.source.empty() && !r.revision.empty();
#else
        if (!r) return 2;
#endif
        std::cout << id++ << ',' << group << ',' << lang << ',' << int(r.status) << ',' << r.source
                  << ',' << r.revision << ',' << match << ',';
        constexpr char hex[] = "0123456789abcdef";
        for (unsigned char ch : text.substr(0,120)) std::cout << hex[ch>>4] << hex[ch&15];
        std::cout << std::endl;
    }
#ifndef STRICT_FACTS
    close(dir);
#endif
    return id == 18 ? 0 : 2;
}
