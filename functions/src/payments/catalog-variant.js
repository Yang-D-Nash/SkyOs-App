"use strict";

// Own-catalog resolution: transport/error dependencies are injected, never provider SDKs.
function createCatalogVariantResolver({HttpsError}) {
  const text = (value) => typeof value === "string" ? value.trim() : "";
  const normalized = (value) => text(value).toLowerCase();
  return function resolveMatchingVariant(variants, item, itemLabel) {
    const requestedID = text(item.catalogVariantId);
    const legacyID = text(item.shopifyVariantId);
    const values = Array.isArray(variants) ? variants : [];
    const reject = (message) => {
      throw new HttpsError("failed-precondition", `${itemLabel}: ${message} Bitte Warenkorb aktualisieren.`);
    };
    if (!values.length) {
      if (requestedID || legacyID) reject("Die gewählte Variante existiert nicht mehr.");
      return null;
    }
    const ids = values.map((variant) => text(variant?.id));
    if (ids.some((id) => !id) || new Set(ids).size !== ids.length) {
      reject("Varianten sind nicht eindeutig konfiguriert.");
    }
    if (legacyID) reject("Veraltete Variantenreferenz wird nicht mehr unterstützt.");
    let matches;
    if (requestedID) {
      matches = values.filter((variant) => text(variant.id) === requestedID);
    } else {
      const size = normalized(item.size);
      const color = normalized(item.color);
      matches = size || color ? values.filter((variant) =>
        (!size || normalized(variant.size) === size) && (!color || normalized(variant.color) === color)) : values;
    }
    if (matches.length !== 1 || matches[0].availableForSale === false) {
      reject("Bitte eine eindeutige verfügbare Variante wählen.");
    }
    const match = matches[0];
    if ((text(item.size) && normalized(item.size) !== normalized(match.size)) ||
        (text(item.color) && normalized(item.color) !== normalized(match.color))) {
      reject("Varianten-ID und ausgewählte Optionen stimmen nicht überein.");
    }
    return match;
  };
}

module.exports = {createCatalogVariantResolver};
