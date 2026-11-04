"use strict";

// Public catalog lookup names are bounded historical identity, not provider verification.
function validCatalogArtistNames(value) {
  return Array.isArray(value) && value.length >= 1 && value.length <= 12 &&
    value.every(name => typeof name === "string" && name.length > 0 && name === name.trim() &&
      name.length <= 64 && /[\p{L}\p{Nd}]/u.test(name)) &&
    new Set(value).size === value.length;
}

function artistPageIdentity(data) {
  const displayName = typeof data?.artistName === "string" ? data.artistName.trim() : "";
  if (!displayName) return null;
  const names = data?.catalogArtistNames;
  return {displayName, lookupName: validCatalogArtistNames(names) ? names[0].trim() : displayName};
}

module.exports = {validCatalogArtistNames, artistPageIdentity};
