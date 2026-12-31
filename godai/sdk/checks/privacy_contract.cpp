// Compile-time constraints only. No entry point, engine, files or project data.
#include <godai/film_review.hpp>
#include <godai/sdk.hpp>
#include <type_traits>

namespace {
using namespace godai::sdk;
constexpr auto input = Source::privateInput;
constexpr auto film = Source::selectedFilmFields;
constexpr auto subtitles = Operation::checkSubtitles;
constexpr PrivatePermissions enabled{true};
constexpr FilmGrant selected{true, true, true, true};

static_assert(!PrivatePermissions{}.permits(Operation::compare, input));
static_assert(enabled.permits(Operation::compare, input));
static_assert(enabled.permits(Operation::ask, input));
static_assert(!enabled.permits(subtitles, film));
static_assert(!enabled.permits(subtitles, input));
static_assert(!enabled.permits(Operation::ask, film));
static_assert(!enabled.permits(Operation::compare, film));
static_assert(!enabled.permits(static_cast<Operation>(99), input));
static_assert(!selected.permits(Operation::ask, film));
static_assert(!selected.permits(Operation::compare, film));
static_assert(!selected.permits(subtitles, input));
static_assert(!selected.permits(subtitles, static_cast<Source>(99)));
static_assert(selected.permits(subtitles, film));
static_assert(!FilmGrant{}.permits(subtitles, film));
static_assert(!FilmGrant{false, true, true, true}.permits(subtitles, film));
static_assert(!FilmGrant{true, false, true, true}.permits(subtitles, film));
static_assert(!FilmGrant{true, true, false, true}.permits(subtitles, film));
static_assert(!FilmGrant{true, true, true, false}.permits(subtitles, film));

using Check = decltype(&FilmReview::checkSubtitles);
static_assert(!std::is_invocable_v<Check, FilmReview&, Request>);
static_assert(!std::is_invocable_v<Check, FilmReview&, Response>);
static_assert(!std::is_invocable_v<Check, FilmReview&, std::string_view>);
static_assert(!std::is_constructible_v<FilmReview, PrivateSession&>);
static_assert(!std::is_copy_constructible_v<FilmReview>);
static_assert(!std::is_copy_constructible_v<PrivateSession>);
static_assert(!std::is_invocable_v<decltype(&PrivateSession::ask), PrivateSession&,
                                   SubtitleFields, LocalWeights>);
}

namespace {
constexpr PrivatePermissions allTools{true, true, true, true};
constexpr FilmGrant durationOnly{true, false, false, false, true, true, true};
constexpr auto duration = Operation::checkDuration;
static_assert(!selected.permits(duration, film));
static_assert(!durationOnly.permits(subtitles, film));
static_assert(durationOnly.permits(duration, film));
static_assert(!FilmGrant{false, false, false, false, true, true, true}.permits(duration, film));
static_assert(!FilmGrant{true, false, false, false, false, true, true}.permits(duration, film));
static_assert(!FilmGrant{true, false, false, false, true, false, true}.permits(duration, film));
static_assert(!FilmGrant{true, false, false, false, true, true, false}.permits(duration, film));
static_assert(!allTools.permits(duration, film));
static_assert(!allTools.permits(subtitles, film));
static_assert(!allTools.permits(Operation::lookup, film));
static_assert(!durationOnly.permits(Operation::lookup, Source::localCatalog));
static_assert(!selected.permits(Operation::glossary, Source::bundledGlossary));
static_assert(!enabled.permits(Operation::quantity, input));
static_assert(!enabled.permits(Operation::lookup, Source::localCatalog));
static_assert(!enabled.permits(Operation::glossary, Source::bundledGlossary));
static_assert(allTools.permits(Operation::quantity, input));
static_assert(allTools.permits(Operation::lookup, Source::localCatalog));
static_assert(allTools.permits(Operation::glossary, Source::bundledGlossary));
static_assert(!std::is_invocable_v<decltype(&FilmReview::checkDuration), FilmReview&, ToolResult>);
static_assert(!std::is_constructible_v<FilmReview, Catalog>);
}

namespace {
constexpr PrivatePermissions routing{true, true, true, false, true, true};
static_assert(routing.permitsEngineOnMiss());
static_assert(!PrivatePermissions{true, true, true, true, true, false}.permitsEngineOnMiss());
static_assert(!PrivatePermissions{false, true, true, false, true, true}.permitsEngineOnMiss());
static_assert(!PrivatePermissions{true, false, true, false, true, true}.permitsEngineOnMiss());
static_assert(!PrivatePermissions{true, true, false, false, true, true}.permitsEngineOnMiss());
static_assert(!PrivatePermissions{true, true, true, false, false, true}.permitsEngineOnMiss());
static_assert(!allTools.permits(Operation::categories, input));
static_assert(routing.permits(Operation::categories, input));
static_assert(!routing.permits(Operation::categories, film));
static_assert(!selected.permits(Operation::categories, input));
static_assert(!std::is_invocable_v<Check, FilmReview&, Resolution>);
}

namespace {
constexpr PrivatePermissions extended{false, false, false, false, false, false, true, true};
static_assert(extended.permits(Operation::fields, input));
static_assert(extended.permits(Operation::instructions, input));
static_assert(!extended.permitsEngineOnMiss());
static_assert(!extended.permits(Operation::fields, film));
static_assert(!selected.permits(Operation::fields, input));
static_assert(!selected.permits(Operation::instructions, input));
static_assert(!routing.permits(Operation::fields, input));
static_assert(!routing.permits(Operation::instructions, input));
}
