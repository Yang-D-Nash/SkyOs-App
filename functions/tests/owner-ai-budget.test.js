"use strict";
const test = require("node:test");
const assert = require("node:assert/strict");
const {evaluateOwnerAiBudget: evaluate} = require("../src/security/owner-ai-budget");
const request = {usedEurMicros: 0, estimateCurrency: "EUR", estimatedCostMicros: 12_000};

test("owner budget warns at ten euros and accepts exactly fifteen", () => {
  assert.equal(evaluate({...request, usedEurMicros: 9_988_000}).warning, true);
  assert.equal(evaluate({...request, usedEurMicros: 14_988_000}).remainingEurMicros, 0);
  assert.equal(evaluate({...request, usedEurMicros: 14_988_001}).allowed, false);
});
test("weighted reservation cannot exceed budget", () => {
  assert.equal(evaluate({...request, weight: 2, usedEurMicros: 14_980_000}).allowed, false);
  assert.equal(evaluate({...request, weight: 2}).nextEurMicros, 24_000);
});
test("unknown currency and invalid ledger or estimates fail closed", () => {
  for (const estimateCurrency of [undefined, "USD", "eur"]) {
    assert.equal(evaluate({...request, estimateCurrency}).allowed, false);
  }
  for (const usedEurMicros of [undefined, -1, NaN, Infinity, "10", 1.5]) {
    assert.equal(evaluate({...request, usedEurMicros}).allowed, false);
  }
  for (const estimatedCostMicros of [0, -1, NaN, 1.5]) {
    assert.equal(evaluate({...request, estimatedCostMicros}).allowed, false);
  }
});
