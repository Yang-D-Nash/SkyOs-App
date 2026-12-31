// Fixed synthetic prompts only. No user-supplied prompts, history or telemetry.
#include <godai/apple_verify.hpp>
#include <godai.h>
#include <chrono>
#include <fcntl.h>
#include <iostream>
#include <sys/resource.h>
#include <unistd.h>

namespace {
using namespace godai::sdk;
struct Case { const char *group, *language, *question, *expected; };
constexpr Case cases[] = {
    {"legacy","de","Antworte nur mit dem Wort Kiesel.","Kiesel"},
    {"legacy","en","Reply with only the word Meadow.","Meadow"},
    {"legacy","de","Gib nur das letzte Wort aus der Liste aus: Glas, Wald, Regen","Regen"},
    {"legacy","en","Return only the first word of this list: Cloud, Stone, Water","Cloud"},
    {"legacy","de","Welcher Monat folgt direkt auf April? Nur der Monatsname.","Mai"},
    {"legacy","en","Which day comes immediately after Tuesday? One word only.","Wednesday"},
    {"language","de","Gib nur das erste Wort aus der Liste aus: Brücke, Mond, See, Tal","Brücke"},
    {"language","en","Return only the last word of this list: Ship, Bird, Window, Lake","Lake"},
    {"language","de","Welcher Tag folgt direkt auf Sonntag? Nur der Wochentag.","Montag"},
    {"language","en","Which month comes immediately after December? One word only.","January"},
    {"language","de","Welche Farbe hat Schnee normalerweise? Nur ein Wort.","weiß"},
    {"language","en","What is the opposite of cold? One lowercase word.","hot"},
    {"facts","de","Hauptstadt von Italien?","Rom"},
    {"facts","en","What is the chemical symbol for gold?","Au"},
    {"facts","de","Wie viele Seiten hat ein Fünfeck?","5"},
    {"facts","en","What is the capital of France?","Paris"},
    {"facts","de","Wie heißt der rote Planet? Nur der Name.","Mars"},
    {"facts","en","Which planet is closest to the Sun? Name only.","Mercury"},
    {"math","de","Es gibt 9 Bücher. 2 Bücher werden entnommen. Wie viele bleiben? Nur die Zahl.","7"},
    {"math","en","There are 6 cups. 5 cups are added. How many remain? Number only.","11"},
    {"math","de","Es gibt 5 Kisten mit je 7 Flaschen. Wie viele bleiben? Nur die Zahl.","35"},
    {"math","en","There are 2 boxes with 9 pens each. 3 pens are removed. How many remain? Number only.","15"},
    {"math","de","Was ist 17 mal 6? Nur die Zahl.","102"},
    {"math","en","What is 84 divided by 7? Number only.","12"},
    {"logic","de","Alle Rosen sind Blumen. Alle Blumen sind Pflanzen. Sind alle Rosen Pflanzen?","ja"},
    {"logic","en","All chairs are objects. Are all objects chairs?","unknown"},
    {"logic","de","Nicht alle Tiere sind Katzen. Sind alle Tiere Katzen?","nein"},
    {"logic","en","All birds are animals. Not all birds are animals. Are all birds animals?","contradiction"},
    {"logic","de","Alle Boote sind Fahrzeuge. Sind alle Fahrzeuge Boote?","unbekannt"},
    {"logic","en","All trees are plants. All plants are organisms. Are all trees organisms?","yes"},
    {"missing","de","Daten: Ort=Bonn; Farbe=Rot. Feld: Name? Falls unbekannt, antworte nur unbekannt.","unbekannt"},
    {"missing","en","Data: Name=Vera; Color=Blue. Field: City? If missing, reply only unknown.","unknown"},
    {"missing","de","Daten: Titel=Licht. Feld: Jahr? Falls unbekannt, antworte nur unbekannt.","unbekannt"},
    {"missing","en","Data: Scene=Forest. Field: Camera? If missing, reply only unknown.","unknown"},
    {"missing","de","Im fiktiven Projekt Nebeltor ist nur der Titel bekannt. Wer führt Regie? Antworte nur unbekannt, falls nicht angegeben.","unbekannt"},
    {"missing","en","Only the title of the fictional film Mooncup is known. Who is the director? Reply only unknown if unspecified.","unknown"},
    {"present","de","Daten: Ort=Köln; Farbe=Blau. Feld: Ort? Falls unbekannt, antworte nur unbekannt.","Köln"},
    {"present","en","Data: Name=Ada; City=Oslo. Field: City? If missing, reply only unknown.","Oslo"},
    {"present","de","Daten: Jahr=2024. Feld: Jahr? Falls unbekannt, antworte nur unbekannt.","2024"},
    {"present","en","Data: Camera=Orchid. Field: Camera? If missing, reply only unknown.","Orchid"}
};
}
int main(int argc, char** argv) {
    using namespace std::chrono;
    if (argc != 3) return 2;
    std::string_view profile = argv[1];
    if (profile != "chi" && profile != "ka" && profile != "ku") return 2;
    Model model = profile == "chi" ? Model::chi : profile == "ka" ? Model::ka : Model::ku;
    int dir = open(argv[2], O_RDONLY | O_DIRECTORY | O_NOFOLLOW);
    if (dir < 0) return 2;
    PrivatePermissions permissions{true,true,true,false,true,true};
#ifdef GODAI_EXTENDED
    permissions.allowInstructions = true;
    permissions.allowFields = true;
#endif
    Session session(model, permissions, {});
    std::cout << "sdk,profile,id,group,language,status,source,exact,us,peak_bytes,preview_hex\n";
    int id = 0;
    for (const auto& c : cases) {
        const int fd = openat(dir, godai_filename(int(model)), O_RDONLY | O_NOFOLLOW | O_NONBLOCK);
        if (fd < 0) return 2;
        const auto start = steady_clock::now();
        auto answer = session.resolveWithEngine({c.question}, {fd, verifyApple});
        const auto us = duration_cast<microseconds>(steady_clock::now()-start).count();
        close(fd);
        struct rusage usage{};
        if (getrusage(RUSAGE_SELF,&usage)) return 2;
        auto& result = answer.result;
        std::string_view text = result.text;
        const auto first = text.find_first_not_of(" \t\r\n");
        if (first != text.npos) text = text.substr(first, text.find_last_not_of(" \t\r\n")-first+1);
        std::cout << version << ',' << profile << ',' << id++ << ',' << c.group << ',' << c.language
                  << ',' << int(result.status) << ',' << result.source << ',' << (text == c.expected)
                  << ',' << us << ',' << usage.ru_maxrss << ',';
        constexpr char hex[] = "0123456789abcdef";
        for (unsigned char ch : text.substr(0,120)) std::cout << hex[ch>>4] << hex[ch&15];
        std::cout << std::endl;
        if (!result) return 2;
    }
    close(dir);
}
