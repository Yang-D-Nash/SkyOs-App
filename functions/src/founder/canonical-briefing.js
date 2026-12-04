"use strict";

/** App briefing requests use one canonical source, without calling external flows or models. */
async function canonicalBriefing({trigger, automationScope, auth, data}, deps) {
  const input = data && typeof data === "object" && !Array.isArray(data) ? data : {};
  if (automationScope !== "owner" || (trigger !== "home_founder_briefing" && input.mode !== "briefing")) return null;
  await deps.assertOwner(auth);
  const uid = typeof auth?.uid === "string" ? auth.uid : "";
  if (!uid) throw deps.error("unauthenticated", "Bitte erneut anmelden.");
  if (input.uid && input.uid !== uid) throw deps.error("permission-denied", "Briefing gehört zu einem anderen Konto.");
  const mode = deps.normalizeMode(input.briefingTarget || input.briefingMode || "private");
  if (!mode || !deps.validDate(input.date)) throw deps.error("invalid-argument", "Briefingziel oder Datum ungültig.");
  const requestId = typeof input.requestId === "string" ? input.requestId.slice(0, 120) : `founder-${Date.now()}`;
  const report = await deps.buildResponse({uid, mode, date: input.date, requestId});
  if (!report || report.ok !== true) throw deps.error("unavailable", "Die Briefingquelle ist derzeit nicht verfügbar.");
  const privateText = mode !== "group" && typeof report.private === "string" ? report.private : "";
  const groupText = mode !== "private" && typeof report.group === "string" ? report.group : "";
  const text = mode === "group" ? groupText : privateText;
  if (!text) throw deps.error("unavailable", "Kein vollständiger Bericht für dieses Ziel verfügbar.");
  const results = deps.normalizeResults([{type: "text", text, title: mode === "group" ? "Team-Briefing" : "Privates Briefing",
    id: "canonical_founder_briefing"}]);
  return {ok: true, message: "Briefing bereit.", workflowName: "Skydown Briefing", workflowStatus: "completed",
    provider: "firebase", schemaVersion: "skyos.founder_briefing.canonical.v1", requestId,
    private: privateText, group: groupText, briefingPrivate: privateText, briefingGroup: groupText,
    founderBriefingMarkdown: privateText, results, briefingResults: results,
    briefingMeta: report.briefingMeta || null, externalFallback: false};
}

/** Share only deliberately curated team text, never raw private notes, account rows or financials. */
function buildTeamBriefing({date, risks = [], highlights = [], tasks = []}) {
  const section = (label, rows) => {
    const summaries = rows.filter(row => row?.shareWithTeam === true && typeof row.teamSummary === "string")
        .map(row => row.teamSummary.trim().slice(0, 500)).filter(Boolean).slice(0, 10);
    return [`## ${label}`, summaries.length ? summaries.map(text => `- ${text}`).join("\n") :
      "- Keine ausdrücklich zum Teilen freigegebenen Einträge vorhanden."].join("\n");
  };
  return [`# Skydown · Team-Update — ${date}`, "Nur ausdrücklich freigegebene Team-Zusammenfassungen. Kein Livebericht.",
    section("Highlights", highlights), section("Risiken & nächste Schritte", risks), section("Aufgaben", tasks),
    "Private Notizen, Kontodaten, Kosten und Umsätze sind nicht Teil dieses Team-Exports."].join("\n\n");
}

module.exports = {canonicalBriefing, buildTeamBriefing};
