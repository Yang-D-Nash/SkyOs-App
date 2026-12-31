#pragma once

namespace godai::sdk {
// These are the only SDK operations and sources. Unknown values never grant access.
enum class Operation { ask, compare, checkSubtitles, quantity, glossary, lookup, checkDuration, categories, instructions, fields };
enum class Source { privateInput, selectedFilmFields, bundledGlossary, localCatalog };

struct PrivatePermissions {
    bool allowOrder = false;
    bool allowQuantity = false;
    bool allowGlossary = false;
    bool allowCatalog = false;
    bool allowCategories = false;
    bool allowEngineOnMiss = false;
    bool allowInstructions = false;
    bool allowFields = false;

    // Native GGUF may use every built-in rule before generating text.
    constexpr bool permitsEngineOnMiss() const noexcept {
        return allowEngineOnMiss && allowOrder && allowCategories && allowQuantity && allowGlossary;
    }

    constexpr bool permits(Operation operation, Source source) const noexcept {
        if (operation == Operation::instructions) return allowInstructions && source == Source::privateInput;
        if (operation == Operation::fields) return allowFields && source == Source::privateInput;
        if (operation == Operation::glossary) return allowGlossary && source == Source::bundledGlossary;
        if (operation == Operation::lookup) return allowCatalog && source == Source::localCatalog;
        if (operation == Operation::categories) return allowCategories && source == Source::privateInput;
        if (operation == Operation::quantity) return allowQuantity && source == Source::privateInput;
        return source == Source::privateInput &&
            (operation == Operation::ask || (operation == Operation::compare && allowOrder));
    }
};

// The host must create a fresh grant from the current project and explicit selection.
// No user ID, role, workspace or private session is accepted as authorization.
struct FilmGrant {
    bool projectConfirmed = false;
    bool allowSubtitleCheck = false;
    bool shareRequirement = false;
    bool shareAvailability = false;
    bool allowDurationCheck = false;
    bool shareTarget = false;
    bool shareActual = false;

    constexpr bool permits(Operation operation, Source source) const noexcept {
        if (operation == Operation::checkDuration)
            return source == Source::selectedFilmFields && projectConfirmed &&
                allowDurationCheck && shareTarget && shareActual;
        return operation == Operation::checkSubtitles && source == Source::selectedFilmFields &&
            projectConfirmed && allowSubtitleCheck && shareRequirement && shareAvailability;
    }
};
} // namespace godai::sdk
