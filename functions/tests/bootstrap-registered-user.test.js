"use strict";

const test = require("node:test");
const assert = require("node:assert/strict");
const {parseRegistrationConsent, sanitizeUsername} = require("../src/security/bootstrap-registered-user");

test("sanitizeUsername falls back to email local part", () => {
  assert.equal(sanitizeUsername("", "reviewer@example.com"), "reviewer");
});

test("parseRegistrationConsent rejects missing legal acceptance", () => {
  assert.throws(
      () => parseRegistrationConsent({acceptedTerms: true, acceptedPrivacyPolicy: false}),
      /AGB und Datenschutz/,
  );
});
