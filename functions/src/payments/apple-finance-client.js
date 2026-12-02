"use strict";
const {gunzipSync} = require("node:zlib");
const {validateAppleReportTarget} = require("./apple-finance-report");
const COMPRESSED_LIMIT = 1024 * 1024, DECODED_LIMIT = 4 * 1024 * 1024;
function createAppleFinanceClient({getToken, fetchImpl = fetch}) {
  return async target => {
    const scope = validateAppleReportTarget(target), url = new URL("https://api.appstoreconnect.apple.com/v1/financeReports");
    for (const [key, value] of Object.entries(scope)) url.searchParams.set(`filter[${key}]`, value);
    let token;
    try { token = await getToken(); } catch { throw Error("apple_finance_credentials_unavailable"); }
    if (typeof token !== "string" || !token || /[\s\x00-\x1f]/.test(token)) throw Error("apple_finance_credentials_missing");
    const controller = new AbortController(), timer = setTimeout(() => controller.abort(), 15000);
    let reader;
    try {
      const response = await fetchImpl(url.toString(), {method: "GET", redirect: "error", signal: controller.signal,
        headers: {Authorization: `Bearer ${token}`, Accept: "application/a-gzip"}});
      if (!response.ok) { await response.body?.cancel(); throw Error(`apple_finance_http_${response.status}`); }
      const length = response.headers.get("content-length");
      if (length && (!/^\d+$/.test(length) || Number(length) > COMPRESSED_LIMIT)) throw Error("apple_finance_body_limit");
      if (!response.body) throw Error("apple_finance_body_missing");
      reader = response.body.getReader(); const chunks = []; let bytes = 0;
      while (true) {
        const {done, value} = await reader.read(); if (done) break;
        bytes += value.byteLength; if (bytes > COMPRESSED_LIMIT) throw Error("apple_finance_body_limit");
        chunks.push(Buffer.from(value));
      }
      const body = Buffer.concat(chunks);
      const decoded = body[0] === 0x1f && body[1] === 0x8b ? gunzipSync(body, {maxOutputLength: DECODED_LIMIT}) : body;
      return new TextDecoder("utf-8", {fatal: true}).decode(decoded);
    } catch (error) {
      if (/^apple_finance_(http_\d{3}|body_(limit|missing))$/.test(error?.message)) throw error;
      throw Error("apple_finance_transport_or_encoding_failed");
    } finally {
      clearTimeout(timer); controller.abort();
      if (reader) { try { await reader.cancel(); } catch {} reader.releaseLock(); }
    }
  };
}
module.exports = {createAppleFinanceClient};
