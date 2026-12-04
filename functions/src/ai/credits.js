"use strict";

// Skydown-Credits (Owner-Entscheidung 04.12.2026, nach Marktvergleich mit ChatGPT, Gemini, Suno, Leonardo, Higgsfield):
// - Normale Chatfragen kosten keine Credits; eine Fair-Use-Grenze pro Tag schützt die Gateway-Raten.
// - Credits zahlen kreative Arbeit: Co-Writer, Bilder, Agent-Aktionen.
// - Gratis füllt sich täglich auf, bezahlte Tarife haben einen Monatstopf. Owner und Crew (admin → internal_team)
//   arbeiten ohne Credit-Grenze; Spam-Bremse, globaler Tagesdeckel und Geldbudgets gelten weiter.
// Reine Rechenregeln – kein SDK, kein Netzwerk; gebucht wird in der bestehenden Kontingent-Transaktion.

const CREDIT_COSTS = Object.freeze({
  chat: 0,
  agent: 5,
  workflow: 10,
  cowriterLight: 5,
  cowriterHeavy: 10,
  image: 10,
});

const PERIOD_DAY = "day";
const PERIOD_MONTH = "month";

// Tarifschlüssel wie USER_QUOTA_PLANS.
const CREDIT_ALLOWANCES = Object.freeze({
  free: Object.freeze({period: PERIOD_DAY, credits: 50, chatPerDay: 100}),
  creator: Object.freeze({period: PERIOD_MONTH, credits: 1500, chatPerDay: 300}),
  studio: Object.freeze({period: PERIOD_MONTH, credits: 4000, chatPerDay: 600}),
});
const OWNER_UNLIMITED_PLAN = "owner_unlimited";
const CREDIT_UNLIMITED_PLANS = Object.freeze([OWNER_UNLIMITED_PLAN, "internal_team"]);
const isCreditUnlimitedPlan = plan => CREDIT_UNLIMITED_PLANS.includes(plan);
const MAX_CREDIT_COST = 100;
const MAX_ALLOWANCE = 1_000_000;

function creditCostForKind(kind) {
  switch (kind) {
    case "visual": return CREDIT_COSTS.image;
    case "agent": return CREDIT_COSTS.agent;
    default: return CREDIT_COSTS.chat;
  }
}

// Server-seitig gesetzte Kosten (nie aus Client-Eingaben); ungültige Werte fallen auf die Kosten der Art zurück.
function normalizedCreditCost(value, kind) {
  if (value === null || value === undefined) return creditCostForKind(kind);
  const cost = Number(value);
  return Number.isInteger(cost) && cost >= 0 && cost <= MAX_CREDIT_COST ? cost : creditCostForKind(kind);
}

// Ein vom Team gesetzter Wert pro Nutzer (users/{uid}.aiCreditAllowance) darf das Kontingent nur anheben.
function creditAllowanceFor({plan, override} = {}) {
  const base = CREDIT_ALLOWANCES[plan] || CREDIT_ALLOWANCES.free;
  const custom = Number(override);
  const credits = Number.isFinite(custom) && custom > 0 ?
    Math.min(MAX_ALLOWANCE, Math.max(base.credits, Math.floor(custom))) : base.credits;
  return {period: base.period, credits, chatPerDay: base.chatPerDay};
}

function admitCredits({used, cost, limit}) {
  const safeUsed = Number.isFinite(Number(used)) ? Math.max(0, Math.floor(Number(used))) : 0;
  const safeLimit = Number.isFinite(Number(limit)) ? Math.max(0, Math.floor(Number(limit))) : 0;
  const nextUsed = safeUsed + cost;
  const allowed = nextUsed <= safeLimit;
  return {
    allowed,
    cost,
    limit: safeLimit,
    used: allowed ? nextUsed : safeUsed,
    remaining: Math.max(safeLimit - (allowed ? nextUsed : safeUsed), 0),
  };
}

function creditsExhaustedMessage({limit, remaining, cost}, period) {
  const refill = period === PERIOD_MONTH ?
    "Zum Monatsanfang füllen sie sich wieder auf." : "Morgen stehen dir wieder alle Credits zur Verfügung.";
  if (remaining > 0) {
    return `Dafür brauchst du ${cost} Credits, ${period === PERIOD_MONTH ? "diesen Monat" : "heute"} sind noch ` +
      `${remaining} von ${limit} übrig. ${refill}`;
  }
  return `Deine ${limit} Credits ${period === PERIOD_MONTH ? "für diesen Monat" : "für heute"} sind aufgebraucht. ${refill}`;
}

function fairUseReachedMessage() {
  return "Du hast heute schon sehr viele Nachrichten geschickt. Morgen geht es weiter – Co-Writer und Bilder " +
    "kannst du mit deinen Credits weiter nutzen.";
}

// Für ältere App-Versionen, die Restmengen je Art anzeigen: wie viele Aktionen dieser Art passen noch.
function remainingActionsForKind(creditsRemaining, kind, chatRemaining) {
  const cost = creditCostForKind(kind);
  return cost > 0 ? Math.floor(Math.max(0, creditsRemaining) / cost) : Math.max(0, chatRemaining);
}

module.exports = {
  CREDIT_COSTS,
  CREDIT_ALLOWANCES,
  PERIOD_DAY,
  PERIOD_MONTH,
  OWNER_UNLIMITED_PLAN,
  CREDIT_UNLIMITED_PLANS,
  isCreditUnlimitedPlan,
  creditCostForKind,
  normalizedCreditCost,
  creditAllowanceFor,
  admitCredits,
  creditsExhaustedMessage,
  fairUseReachedMessage,
  remainingActionsForKind,
};
