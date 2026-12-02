"use strict";
// Bounded read-only transport. Credentials come from the injected server token supplier, never the caller body.
const fail = reason => {throw Object.assign(new Error(reason), {reason});};
function createAppleStatusClient({getToken, fetchImpl = fetch}) {
  return async ({environment, originalTransactionId, bundleId, appAppleId, signal}) => {
    const hosts = {Production: "https://api.storekit.apple.com", Sandbox: "https://api.storekit-sandbox.apple.com"};
    if (!Object.hasOwn(hosts, environment) || !/^[A-Za-z0-9_-]{1,200}$/.test(originalTransactionId)) fail("apple_status_target_invalid");
    if (!signal || signal.aborted) fail("apple_status_transport_aborted");
    let token;
    try {token = await getToken({environment, bundleId, appAppleId, signal});} catch {fail("apple_status_credentials_unavailable");}
    if (typeof token !== "string" || !token || token.length > 8192 || /[\s\x00-\x1f]/.test(token)) fail("apple_status_credentials_invalid");
    if (!signal || signal.aborted) fail("apple_status_transport_aborted");
    let reader, response;
    try {
      response = await fetchImpl(`${hosts[environment]}/inApps/v1/subscriptions/${encodeURIComponent(originalTransactionId)}`,
        {method: "GET", redirect: "error", signal, headers: {Authorization: `Bearer ${token}`, Accept: "application/json"}});
      if (!response.ok) {await response.body?.cancel(); fail(`apple_status_http_${response.status}`);}
      const length = response.headers.get("content-length");
      if (length && (!/^\d+$/.test(length) || Number(length) > 600000)) fail("apple_status_body_limit");
      if (!response.body) fail("apple_status_body_missing");
      reader = response.body.getReader(); const chunks = []; let bytes = 0;
      while (true) {
        const {done, value} = await reader.read(); if (done) break;
        bytes += value.byteLength; if (bytes > 600000) fail("apple_status_body_limit"); chunks.push(Buffer.from(value));
      }
      const decoded = new TextDecoder("utf-8", {fatal: true}).decode(Buffer.concat(chunks));
      return JSON.parse(decoded);
    } catch (error) {
      if (/^apple_status_[a-z0-9_]+$/.test(error?.reason || "")) throw error;
      fail("apple_status_transport_or_encoding_failed");
    } finally {
      if (reader) {try {await reader.cancel();} catch {} reader.releaseLock();}
      else if (response?.body) {try {await response.body.cancel();} catch {}}
    }
  };
}
module.exports = {createAppleStatusClient};
