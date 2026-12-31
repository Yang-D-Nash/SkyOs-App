"use strict";

// Only the independently hosted FreeLLMAPI service may run without a monetary reservation.
// Pro covers both attempts (Large + OSS120), <= 32k UTF-8 bytes + framing and 4096 output
// tokens, with a conservative exchange allowance. Estimates are not provider invoices.
const MODELS = Object.freeze({
  "free-model": Object.freeze({provider: "freellmapi", output: 2048, reserve: 0}),
  "pro-model": Object.freeze({provider: "litellm", output: 4096, reserve: 100_000}),
});
const TIERS = Object.freeze({
  free: Object.freeze({day: 10, month: 15, rpm: 2, budget: 0, defaultModel: "free-model"}),
  pro: Object.freeze({day: 30, month: 60, rpm: 12, budget: 1_800_000, defaultModel: "pro-model"}),
});
const positive = value => Number.isSafeInteger(value) && value > 0;
const counter = value => Number.isSafeInteger(value) && value >= 0;
const deny = reason => ({allowed: false, reason});

function productionEnabled(env = process.env) {
  return env.GODAI_TEXT_MODE === "production";
}

function proEnabled(env = process.env) {
  return productionEnabled(env) && env.GODAI_PROVIDER_SPEND_APPROVED === "true" &&
    env.AI_REVENUE_FUNDING_ENABLED === "true" && env.AI_PAID_POLICY_V1_ENABLED === "true";
}

function chooseRoute(tier, requested) {
  const limits = TIERS[tier];
  const alias = requested === undefined ? limits?.defaultModel : requested;
  if (!["free", "pro"].includes(tier) || typeof alias !== "string" || !Object.hasOwn(MODELS, alias) ||
      (tier === "free" && alias !== "free-model")) return deny("godai_model_denied");
  return {allowed: true, tier, alias, ...MODELS[alias]};
}

// UTC month/day + a rolling 60s window. Never reset spend on plan change. An upgrade
// only raises the ceilings, and a downgrade cannot continue spending at the old rate.
function nextQuota({previous, recent, tier, alias, now, amount}) {
  const route = chooseRoute(tier, alias);
  if (!route.allowed || !positive(now) || !counter(amount) ||
      (route.reserve === 0 ? amount !== 0 : amount < route.reserve)) return deny("godai_invalid");
  const limits = TIERS[tier];
  const day = new Date(now).toISOString().slice(0, 10);
  if (previous !== undefined && (!previous || typeof previous.day !== "string" || previous.day.slice(0, 7) !== day.slice(0, 7) ||
      !/^\d{4}-\d{2}-\d{2}$/.test(previous.day) || previous.day > day ||
      !counter(previous.dayCount) || !counter(previous.monthCount) || previous.dayCount > previous.monthCount ||
      ![0, 5].includes(previous.bonus) || !counter(previous.reservedEurMicros))) return deny("godai_invalid");
  if (recent !== undefined && (!Array.isArray(recent) || recent.length > TIERS.pro.rpm ||
      recent.some(ms => !positive(ms) || ms > now))) return deny("godai_invalid");
  const times = (recent || []).filter(ms => ms > now - 60_000);
  const sameDay = previous?.day === day;
  const bonus = sameDay ? previous.bonus : 0;
  const dayLimit = limits.day + (tier === "free" ? bonus : 0);
  const dayCount = (sameDay ? previous.dayCount : 0) + 1;
  const monthCount = (previous?.monthCount || 0) + 1;
  const reservedEurMicros = (previous?.reservedEurMicros || 0) + amount;
  if (monthCount > limits.month) return deny("godai_month_limit");
  if (dayCount > dayLimit) return deny("godai_day_limit");
  if (times.length >= limits.rpm) return deny("godai_rpm_limit");
  if (amount > 0 && reservedEurMicros > limits.budget) return deny("godai_spend_limit");
  return {allowed: true, recent: [...times, now], dayLimit, remaining: Math.min(dayLimit - dayCount,
    limits.month - monthCount, amount > 0 ? Math.floor((limits.budget - reservedEurMicros) / amount) : Infinity),
    month: {day, dayCount, monthCount, bonus, reservedEurMicros}};
}

module.exports = {MODELS, TIERS, chooseRoute, productionEnabled, proEnabled, nextQuota};
