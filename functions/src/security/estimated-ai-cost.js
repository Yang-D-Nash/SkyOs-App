"use strict";

const positive = value => typeof value === "number" && Number.isSafeInteger(value) && value > 0;

/** Per-unit reservation estimate, not a provider invoice. Weight is applied by the ledger once. */
function estimatedAiUnitCost({baseMicros, providerPercent = 100, modelPercent = 100, explicitMicros}) {
  if (![baseMicros, providerPercent, modelPercent].every(positive)) throw new Error("ai_price_basis_invalid");
  const exact = (BigInt(baseMicros) * BigInt(providerPercent) * BigInt(modelPercent) + 9999n) / 10000n;
  if (exact > BigInt(Number.MAX_SAFE_INTEGER)) throw new Error("ai_price_basis_invalid");
  const floor = Number(exact);
  if (!positive(floor)) throw new Error("ai_price_basis_invalid");
  // Missing/zero/client-supplied low estimates must never make a paid request free.
  const estimate = positive(explicitMicros) ? Math.max(floor, explicitMicros) : floor;
  if (!positive(estimate)) throw new Error("ai_price_basis_invalid");
  return estimate;
}

module.exports = {estimatedAiUnitCost};
