"use strict";

const summaryFields = [
  ["package", "Wunschpaket", ["Wunschpaket", "Preferred package", "Formule souhaitée"]],
  ["formats", "Bildformate", ["Bildformate", "Aspect ratios", "Formats d’image"]],
  ["date", "Wunschtermin", ["Termin", "Deadline", "Délai"]],
];

const briefingSections = [
  ["Projekt", [
    ["project", "Projektart"], ["goal", "Ziel"], ["event", "Anlass"],
    ["platforms", "Plattformen und Übergabe"], ["audience", "Zielgruppe"], ["usage", "Einsatz"],
  ]],
  ["Kreativbriefing", [
    ["mood", "Stimmung"], ["concept", "Konzept"], ["reference", "Referenz"],
  ]],
  ["Produktion und Lieferung", [
    ["footage", "Vorhandenes Material"], ["deliverables", "Gewünschte Fassungen"], ["reels", "Zusätzliche Reels / Shorts"],
  ]],
];

const allowedFields = new Set([
  ...summaryFields.map(([key]) => key),
  ...briefingSections.flatMap(([, fields]) => fields.map(([key]) => key)),
  "name",
]);

// Open tabs from previous releases still submit the original plain-text briefing.
function normalizeBriefing(value) {
  if (value === undefined) return null;
  if (!value || typeof value !== "object" || Array.isArray(value)) return false;
  const entries = Object.entries(value);
  if (entries.some(([key, text]) => !allowedFields.has(key) || typeof text !== "string" ||
      text.length > 900 || /[\u0000-\u0008\u000b\u000c\u000e-\u001f\u007f]/.test(text))) return false;
  return Object.fromEntries([...allowedFields].filter((key) => Object.hasOwn(value, key))
      .map((key) => [key, value[key].trim()]));
}

function escapeHtml(text) {
  const entities = {"&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;"};
  return text.replace(/[&<>"']/g, (character) => entities[character]).replace(/\r\n|\r|\n/g, "<br>");
}

function legacySummary(text, labels) {
  for (const line of text.split(/\r?\n/)) {
    const colon = line.indexOf(":");
    if (colon >= 0 && labels.includes(line.slice(0, colon))) return line.slice(colon + 1).trim();
  }
  return "";
}

function subjectPart(value, fallback) {
  const clean = (value || "").replace(/[\s\u0000-\u001f\u007f]+/g, " ")
      .replace(/[\u061c\u200e\u200f\u202a-\u202e\u2066-\u2069]/g, "").trim();
  return [...clean].slice(0, 64).join("") || fallback;
}

function websiteMailLayout({language, title, content}) {
  return `<!doctype html>
<html lang="${language}">
<head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>SKYDOWN · ${escapeHtml(title)}</title></head>
<body style="margin:0;padding:0;background:#e8eef4;font-family:Arial,Helvetica,sans-serif">
<table role="presentation" width="100%" cellpadding="0" cellspacing="0" bgcolor="#e8eef4">
  <tr><td align="center" style="padding:20px 10px">
    <table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="max-width:620px">
      <tr><td bgcolor="#0a1421" style="padding:25px 22px 11px;border-top:4px solid #5eebff">
        <p style="margin:0 0 8px;font-size:22px;line-height:26px;font-weight:900;letter-spacing:2px;color:#5eebff">SKYDOWN</p>
        <h1 style="margin:0;font-size:30px;line-height:34px;color:#f5fbff">${escapeHtml(title)}</h1>
      </td></tr>
      ${content}
    </table>
  </td></tr>
</table>
</body>
</html>`;
}

function mailHighlights(rows) {
  return `      <tr><td bgcolor="#0a1421" style="padding:0 22px 22px">
        <table role="presentation" bgcolor="#132a40" width="100%" cellpadding="0" cellspacing="0" style="margin-top:8px;border-left:3px solid #5eebff">
          ${rows.map(([label, value]) => `<tr><td style="padding:8px 14px">
            <div style="font-size:11px;line-height:16px;letter-spacing:1px;text-transform:uppercase;font-weight:bold;color:#a9d8ef">${escapeHtml(label)}</div>
            <div style="font-size:17px;line-height:23px;font-weight:bold;color:#f5fbff;overflow-wrap:anywhere">${escapeHtml(value)}</div>
          </td></tr>`).join("")}
        </table>
      </td></tr>`;
}

function formatWebsiteInquiryMail({briefing, email, requestId, text}) {
  const readField = (key, labels) => briefing ? briefing[key] : legacySummary(text, labels);
  const project = readField("project", ["Projekt", "Project", "Projet"]);
  const projectType = subjectPart(project, "Projektart offen");
  const packageName = subjectPart(readField("package", summaryFields[0][2]), "Paket offen");
  const subject = `${projectType} · ${packageName} | SKYDOWN`;
  const summary = summaryFields.map(([key, label, labels]) => [
    label, readField(key, labels) || "Offen",
  ]);
  const sections = briefing ? briefingSections.map(([title, fields]) => [
    title, fields.map(([key, label]) => [label, briefing[key]]).filter(([, value]) => value),
  ]).filter(([, rows]) => rows.length) : [];
  const contact = [["Name / Firma", briefing?.name], ["Antwortadresse", email], ["Anfrage-ID", requestId]]
      .filter(([, value]) => value);

  const plainRows = (rows) => rows.map(([label, value]) => `${label}: ${value}`).join("\n");
  const plain = [
    "SKYDOWN · Projektanfrage von der Website", plainRows(summary),
    ...(sections.length ? sections.map(([title, rows]) => `${title}\n${plainRows(rows)}`) : [`Briefing\n${text}`]),
    `Kontakt\n${plainRows(contact)}`,
  ].join("\n\n");

  const bodyRows = (rows) => rows.map(([label, value]) => `
    <tr><td style="padding:10px 0;border-top:1px solid #d8e2eb">
      <div style="font-size:12px;line-height:18px;color:#425870;font-weight:bold">${escapeHtml(label)}</div>
      <div style="font-size:15px;line-height:22px;color:#10243a;overflow-wrap:anywhere">${escapeHtml(value)}</div>
    </td></tr>`).join("");
  const section = (title, rows) => `<h2 style="margin:22px 0 8px;font-size:19px;line-height:25px;color:#10243a">${title}</h2>
    <table role="presentation" width="100%" cellpadding="0" cellspacing="0">${bodyRows(rows)}</table>`;

  const html = websiteMailLayout({
    language: "de",
    title: "Neue Projektanfrage",
    content: `${mailHighlights(summary)}
      <tr><td bgcolor="#f8fbff" style="padding:0 22px 23px">
        ${sections.length ? sections.map(([title, rows]) => section(title, rows)).join("") : section("Briefing", [["Angaben aus dem Formular", text]])}
        ${section("Kontakt", contact)}
      </td></tr>`,
  });

  return {subject, text: plain, html};
}

const confirmationCopy = {
  de: {
    subject: "Anfrage eingegangen",
    title: "Deine Anfrage ist angekommen.",
    label: "Anfrage-ID",
    message: "Danke für dein Briefing. Wir schauen uns deine Angaben an und melden uns per E-Mail bei dir.",
  },
  en: {
    subject: "Enquiry received",
    title: "We received your enquiry.",
    label: "Enquiry reference",
    message: "Thanks for sharing your brief. We’ll review your details and get back to you by email.",
  },
  fr: {
    subject: "Demande reçue",
    title: "Nous avons bien reçu votre demande.",
    label: "Référence de la demande",
    message: "Merci pour votre brief. Nous allons examiner vos informations et vous répondrons par e-mail.",
  },
};

function formatWebsiteInquiryConfirmation({requestId, language}) {
  const locale = typeof language === "string" && Object.hasOwn(confirmationCopy, language) ? language : "de";
  const {subject, title, label, message} = confirmationCopy[locale];
  const html = websiteMailLayout({
    language: locale,
    title,
    content: `${mailHighlights([[label, requestId]])}
      <tr><td bgcolor="#f8fbff" style="padding:20px 22px;font-size:16px;line-height:24px;color:#10243a">
        ${escapeHtml(message)}
      </td></tr>`,
  });
  return {subject: `${subject} | SKYDOWN`, text: `${title}\n\n${label}: ${requestId}\n\n${message}\n\nSKYDOWN`, html};
}

module.exports = {formatWebsiteInquiryMail, formatWebsiteInquiryConfirmation, normalizeBriefing};
