"use strict";
const test = require("node:test");
const assert = require("node:assert/strict");
const {artistPageIdentity, validCatalogArtistNames} = require("../src/founder/artist-page-identity");

test("display rename preserves the original bounded lookup name without mutating history", () => {
  const names = Object.freeze(["JANNO", "New Name"]);
  assert.deepEqual(artistPageIdentity({artistName: "New Name", catalogArtistNames: names}),
      {displayName: "New Name", lookupName: "JANNO"});
  assert.deepEqual(names, ["JANNO", "New Name"]);
});
test("legacy documents use their actual display name and do not invent a provider identity", () => {
  assert.deepEqual(artistPageIdentity({artistName: "New NICMA Name"}),
      {displayName: "New NICMA Name", lookupName: "New NICMA Name"});
  assert.equal(artistPageIdentity({artistName: "  "}), null);
});
test("malformed, excessive, duplicate or blank histories are not used as lookup identity", () => {
  const invalid = [null, {}, [], [""], [" \t\n"], [" padded "], ["---"], ["A", "A"], ["A", 3], ["x".repeat(65)],
    Array.from({length: 13}, (_, index) => `Artist ${index}`)];
  for (const value of invalid) {
    assert.equal(validCatalogArtistNames(value), false);
    assert.equal(artistPageIdentity({artistName: "Current", catalogArtistNames: value}).lookupName, "Current");
  }
  assert.equal(validCatalogArtistNames(Array.from({length: 12}, (_, index) => `Artist ${index}`)), true);
});
