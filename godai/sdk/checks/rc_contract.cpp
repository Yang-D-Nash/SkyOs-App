#include <godai/sdk.hpp>
#include <godai/film_review.hpp>
#include "GodaiMobile.h"
#include <array>
#include <iostream>
using namespace godai::sdk;
static_assert(version == "1.0.0-RC.1");
static_assert(int(Model::chi)==0 && int(Model::ka)==1 && int(Model::ku)==2);
static_assert(int(Status::ok)==0 && int(Status::unavailable)==1 && int(Status::busy)==2 &&
              int(Status::cancelled)==3 && int(Status::inputLimit)==4 && int(Status::engineError)==5 &&
              int(Status::invalidInput)==6 && int(Status::closed)==7 && int(Status::toolDenied)==8 &&
              int(Status::invalidModel)==9 && int(Status::noMatch)==10 && int(Status::invalidCatalog)==11 &&
              int(Status::conflict)==12 && int(Status::sourceUnavailable)==13);
static_assert(int(Evidence::none)==0 && int(Evidence::derived)==1 && int(Evidence::insufficient)==2 &&
              int(Evidence::contradiction)==3 && int(Evidence::calculated)==4 &&
              int(Evidence::reference)==5 && int(Evidence::unverifiedEngine)==6);
static_assert(int(ReviewResult::denied)==0 && int(ReviewResult::closed)==1 &&
              int(ReviewResult::incomplete)==2 && int(ReviewResult::missingRequiredSubtitles)==3 &&
              int(ReviewResult::noConflict)==4 && int(ReviewResult::durationMismatch)==5);
int main() {
    unsigned checks = 0, failures = 0;
    auto expect = [&](bool ok) { ++checks; if (!ok) ++failures; };
    for (int kind = 0; kind <= 3; ++kind)
        for (int mask = 0; mask <= 31; ++mask) {
            const bool allowed = (kind == 1 || kind == 2) && mask == 15;
            expect(godai_mobile_review(kind,mask,1,2) == (!allowed ? 0 : kind == 1 ? 3 : 5));
        }
    constexpr std::string_view question = "Hauptstadt von Frankreich?";
    const auto* input = reinterpret_cast<const uint8_t*>(question.data());
    for (int mask = 0; mask <= 127; ++mask) {
        std::array<uint8_t, GODAI_MOBILE_CAPACITY> data{};
        auto size = godai_mobile_resolve(input, question.size(), mask, data.data(), data.size());
        const bool allowed = mask == 64 || (mask < 64 && (mask & 8));
        expect(allowed ? size > 4 && data[0]==0 && data[1]==5 :
                         size==4 && data[0]!=0 && data[1]==0 && data[2]==0 && data[3]==0);
    }
    for (size_t size = 0; size < 4; ++size) {
        uint8_t guard[4]{1,2,3,4};
        expect(!godai_mobile_resolve(input, question.size(), 8, guard, size) && guard[0]==1 && guard[3]==4);
    }
    expect(!godai_mobile_filename(-1) && !godai_mobile_filename(3));
    expect(godai_mobile_probe(0,-1)==int(Status::unavailable));
    std::cout << "checks,failures\n" << checks << ',' << failures << '\n';
    return failures ? 1 : 0;
}
