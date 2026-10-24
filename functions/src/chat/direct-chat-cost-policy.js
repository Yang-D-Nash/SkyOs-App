"use strict";

// Operation counts, not EUR costs or a provider billing cap.
function sanitizeChatCostPolicy(raw = {}) {
  if (!raw || typeof raw !== "object" || Array.isArray(raw)) raw = {};
  const limit = (value, maximum) => Number.isSafeInteger(value) && value > 0 && value <= maximum ? value : null;
  return {
    dailyActions: limit(raw.dailyActions, 100000),
    dailySendAttempts: limit(raw.dailySendAttempts, 20000),
    perUserDailyActions: limit(raw.perUserDailyActions, 2000),
    perUserDailySendAttempts: limit(raw.perUserDailySendAttempts, 500),
  };
}

function reserveChatDay(policy, previous, day, action) {
  if (!policy || !Number.isSafeInteger(policy.dailyActions) || policy.dailyActions <= 0 ||
      !Number.isSafeInteger(policy.dailySendAttempts) || policy.dailySendAttempts <= 0) {
    return {allowed: false, reason: "chat_cost_policy_missing"};
  }
  const sameDay = previous?.day === day;
  const actions = sameDay ? previous.actions : 0;
  const sends = sameDay ? previous.sendAttempts : 0;
  if (![actions, sends, day].every(Number.isSafeInteger) || actions < 0 || sends < 0) {
    return {allowed: false, reason: "chat_cost_ledger_invalid"};
  }
  const nextActions = actions + 1;
  const nextSends = sends + (action === "send" ? 1 : 0);
  if (nextActions > policy.dailyActions || nextSends > policy.dailySendAttempts) {
    return {allowed: false, reason: "chat_daily_capacity_reached"};
  }
  return {allowed: true, ledger: {day, actions: nextActions, sendAttempts: nextSends}};
}

module.exports = {sanitizeChatCostPolicy, reserveChatDay};
