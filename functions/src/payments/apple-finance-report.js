"use strict";
const {readReportTsv} = require("./store-report-tsv");
const {microsDecimal, sumMicros, hash} = require("./store-net-values");
const required = ["Start Date", "End Date", "Vendor Identifier", "Quantity", "Partner Share", "Extended Partner Share",
  "Partner Share Currency", "Sale or Return", "Country of Sale", "Product Type Identifier", "Apple Identifier"];
function validateAppleReportTarget(target) {
  if (!target || typeof target.vendorNumber !== "string" || !/^[0-9]{4,20}$/.test(target.vendorNumber) || target.reportType !== "FINANCIAL" || target.regionCode !== "ZZ" ||
      typeof target.reportDate !== "string" || !/^20\d{2}-(0[1-9]|1[0-2])$/.test(target.reportDate)) throw Error("apple_report_target_invalid");
  return {vendorNumber: target.vendorNumber, reportType: "FINANCIAL", regionCode: "ZZ", reportDate: target.reportDate};
}
function fiscalDate(value) {
  if (!/^(0[1-9]|1[0-2])\/(0[1-9]|[12]\d|3[01])\/20\d{2}$/.test(value)) throw Error("apple_fiscal_date_invalid");
  const [m, d, y] = value.split("/").map(Number), t = new Date(Date.UTC(y, m - 1, d));
  if (t.getUTCMonth() !== m - 1 || t.getUTCDate() !== d) throw Error("apple_fiscal_date_invalid");
  return t.getTime();
}
function parseAppleFinanceReport({text, target, allowedProductIds}) {
  const scope = validateAppleReportTarget(target);
  if (!Array.isArray(allowedProductIds) || !allowedProductIds.length || allowedProductIds.length > 16 ||
      allowedProductIds.some(id => typeof id !== "string" || !id || id.length > 200)) throw Error("apple_report_products_missing");
  const rows = readReportTsv(text), headers = rows.shift();
  if (new Set(headers).size !== headers.length || required.some(key => !headers.includes(key))) throw Error("apple_financial_schema_unknown");
  const scoped = [], totals = {}, seen = new Set(); let skipped = 0;
  for (const row of rows) {
    if (row.length !== headers.length) throw Error("apple_financial_row_invalid");
    const r = Object.fromEntries(headers.map((key, i) => [key, row[i].trim()]));
    if (!allowedProductIds.includes(r["Vendor Identifier"])) { skipped++; continue; }
    const quantityText = r.Quantity;
    if (!/^-?[1-9]\d{0,8}$/.test(quantityText) || !/^[A-Z]{3}$/.test(r["Partner Share Currency"]) ||
        !/^[A-Z]{2}$/.test(r["Country of Sale"]) || !["S", "R"].includes(r["Sale or Return"]) ||
        !/^[a-zA-Z0-9]{1,5}$/.test(r["Product Type Identifier"]) || !/^\d{1,18}$/.test(r["Apple Identifier"])) throw Error("apple_financial_row_invalid");
    const quantity = Number(quantityText), unit = microsDecimal(r["Partner Share"]), net = microsDecimal(r["Extended Partner Share"], true);
    if (!Number.isSafeInteger(unit * quantity) || unit * quantity !== net || unit <= 0 ||
        (r["Sale or Return"] === "S" ? quantity <= 0 : quantity >= 0) || fiscalDate(r["Start Date"]) > fiscalDate(r["End Date"])) throw Error("apple_financial_totals_invalid");
    const rowHash = hash(JSON.stringify(headers.map(key => [key, r[key]])));
    if (seen.has(rowHash)) throw Error("apple_duplicate_financial_row"); seen.add(rowHash);
    scoped.push({rowHash, productId: r["Vendor Identifier"], appleIdentifier: r["Apple Identifier"], quantity,
      partnerShareMicros: unit, reportedNetMicros: net, currency: r["Partner Share Currency"], direction: r["Sale or Return"],
      country: r["Country of Sale"], productType: r["Product Type Identifier"], startDate: r["Start Date"], endDate: r["End Date"]});
    totals[r["Partner Share Currency"]] = sumMicros(totals[r["Partner Share Currency"]] || 0, net);
    if (scoped.length > 500) throw Error("apple_scoped_row_limit");
  }
  return {schemaVersion: 1, source: "apple_financial_report", reportKey: hash(JSON.stringify(scope)), scope,
    contentHash: hash(text), scopedProductIds: [...new Set(allowedProductIds)].sort(), rows: scoped, skippedRowCount: skipped, totals,
    reportedNetEurMicros: Object.hasOwn(totals, "EUR") ? totals.EUR : null,
    payoutConfirmed: false, customerAttribution: "unresolved", fundingAllowed: false};
}
module.exports = {parseAppleFinanceReport, validateAppleReportTarget};
