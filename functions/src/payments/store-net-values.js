"use strict";
const {hash} = require("../security/paid-ai-period");
function microsDecimal(value, signed = false) {
  if (typeof value !== "string" || !(signed ? /^-?(0|[1-9]\d{0,12})\.\d{2}$/ : /^(0|[1-9]\d{0,12})\.\d{2}$/).test(value)) throw Error("report_amount_invalid");
  const negative = value.startsWith("-"), [whole, fraction] = value.replace(/^-/, "").split(".");
  const n = (BigInt(whole) * 100n + BigInt(fraction)) * 10000n * (negative ? -1n : 1n);
  if (n < BigInt(Number.MIN_SAFE_INTEGER) || n > BigInt(Number.MAX_SAFE_INTEGER)) throw Error("report_amount_overflow");
  return Number(n);
}
function moneyMicros(money) {
  if (money?.currencyCode !== "EUR" || typeof money.units !== "string" || !/^(0|[1-9]\d{0,12})$/.test(money.units) ||
      !Number.isInteger(money.nanos ?? 0) || (money.nanos ?? 0) < 0 || (money.nanos ?? 0) >= 1e9) throw Error("net_currency_or_amount_unverified");
  const n = BigInt(money.units) * 1000000n + BigInt(Math.floor((money.nanos || 0) / 1000));
  if (n > BigInt(Number.MAX_SAFE_INTEGER)) throw Error("net_amount_overflow");
  return Number(n);
}
function providerTime(value, now) {
  if (typeof value !== "string" || !/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(\.\d{1,9})?(Z|[+-]\d{2}:\d{2})$/.test(value)) throw Error("net_time_unverified");
  const [y, m, d] = value.slice(0, 10).split("-").map(Number), date = new Date(Date.UTC(y, m - 1, d));
  if (date.getUTCFullYear() !== y || date.getUTCMonth() !== m - 1 || date.getUTCDate() !== d) throw Error("net_time_unverified");
  const at = Date.parse(value);
  if (!Number.isSafeInteger(at) || at <= 0 || at > now) throw Error("net_time_unverified");
  return at;
}
function sumMicros(a, b) { const n = a + b; if (!Number.isSafeInteger(n)) throw Error("report_amount_overflow"); return n; }
module.exports = {microsDecimal, moneyMicros, providerTime, sumMicros, hash};
