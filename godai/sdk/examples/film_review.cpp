#include <godai/film_review.hpp>

// Synthetic example only. Real grants must come from the host, never from chat text.
godai::sdk::ReviewResult exampleFilmReview() {
    using namespace godai::sdk;
    FilmGrant grant;
    grant.projectConfirmed = true;
    grant.allowSubtitleCheck = true;
    grant.shareRequirement = true;
    grant.shareAvailability = true;

    FilmReview review(grant);
    return review.checkSubtitles({Requirement::required, Availability::missing});
}

// Separate, explicit selection for the duration check.
godai::sdk::ReviewResult exampleDuration() {
    using namespace godai::sdk;
    FilmGrant grant;
    grant.projectConfirmed = true;
    grant.allowDurationCheck = true;
    grant.shareTarget = true;
    grant.shareActual = true;
    FilmReview review(grant);
    return review.checkDuration({120, 124});
}
