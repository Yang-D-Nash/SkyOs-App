"use strict";

// A report generation timestamp never makes an older source snapshot fresh.
function projectBillingFreshness(kpis = {}, {businessDate, now = Date.now()} = {}) {
  const amount = kpis.project_cost_mtd;
  const period = typeof kpis.project_cost_period === "string" ? kpis.project_cost_period : "";
  const source = typeof kpis.kpiProjectCostSource === "string" ? kpis.kpiProjectCostSource.slice(0, 180) : null;
  const rawTime = typeof kpis.project_cost_updated_at === "string" ? kpis.project_cost_updated_at : "";
  const millis = rawTime ? Date.parse(rawTime) : NaN;
  const valid = typeof amount === "number" && Number.isFinite(amount) && amount >= 0 &&
    kpis.project_cost_currency === "EUR" && /^\d{4}-\d{2}$/.test(period) &&
    period === String(businessDate || "").slice(0, 7) && kpis.kpiProjectCostStatus === "actual";
  if (!valid) return {status: "missing", period: String(businessDate || "").slice(0, 7), source: null,
    sourceUpdatedAt: null, ageHours: null,
    display: kpis.kpiProjectCostStatus === "period_mismatch" && /^\d{4}-\d{2}$/.test(kpis.kpiProjectCostAvailablePeriod || "") ?
      `Kosten-Datenstand: Vorhandener Snapshot gehört zu ${kpis.kpiProjectCostAvailablePeriod}, nicht zum Berichtsmonat. Für diesen Monat fehlen bestätigte Werte; das bedeutet nicht 0 €. Ein neuer Bericht aktualisiert die Billingquelle nicht.` :
      "Kosten-Datenstand: Für diesen Monat ist keine gültige Billingquelle angebunden. Das bedeutet nicht 0 €."};
  const age = Number.isFinite(millis) && millis <= now ? (now - millis) / 3600000 : null;
  const status = age === null ? "unknown_age" : age > 36 ? "stale" : "reported";
  const timestamp = age === null ? "Zeitpunkt der Quelldaten unbekannt" :
    new Intl.DateTimeFormat("de-DE", {timeZone: "Europe/Berlin",dateStyle: "medium",timeStyle: "short"}).format(new Date(millis));
  return {status, period, source, sourceUpdatedAt: age === null ? null : new Date(millis).toISOString(),
    ageHours: age === null ? null : Math.round(age * 10) / 10,
    display: `Kosten-Datenstand für ${period}: ${timestamp}${status === "stale" ? " — veralteter Snapshot" : ""}. ` +
      "Gemeldete Projektkosten, keine Echtzeitmessung oder endgültige Rechnung; Nachmeldungen sind möglich. " +
      "Das Neuerstellen des Berichts aktualisiert nicht automatisch diese Abrechnungsquelle."};
}

module.exports = {projectBillingFreshness};
