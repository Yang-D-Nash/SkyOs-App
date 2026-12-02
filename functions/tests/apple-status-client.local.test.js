"use strict";
const test = require("node:test"), assert = require("node:assert/strict");
const {createAppleStatusClient} = require("../src/payments/apple-status-client");
const {response, BUNDLE, APP_ID} = require("./helpers/apple-current-fixtures");
const {verifyAppStoreStatusPayload} = require("../src/payments/app-store-subscriptions");
const scope = () => ({environment: "Production", originalTransactionId: "local-original-1", bundleId: BUNDLE, appAppleId: APP_ID,
  signal: new AbortController().signal});
test("prepared transport uses pinned host, GET, all statuses, bearer and supplied cancellation only", async () => {
  const calls = [], client = createAppleStatusClient({getToken: async () => "fake.local.jwt", fetchImpl: async (url, options) => {
    calls.push({url, options}); return new Response(JSON.stringify(response()));}});
  const request = scope(); assert.deepEqual(await client(request), response());
  assert.equal(calls[0].url, "https://api.storekit.apple.com/inApps/v1/subscriptions/local-original-1");
  assert.equal(calls[0].options.method, "GET"); assert.equal(calls[0].options.redirect, "error");
  assert.equal(calls[0].options.signal, request.signal); assert.equal(calls[0].options.headers.Authorization, "Bearer fake.local.jwt");
});
for (const code of [401, 404, 429, 500]) test(`HTTP ${code} never implies expiration or a Sandbox retry`, async () => {
  let calls = 0; const client = createAppleStatusClient({getToken: async () => "fake.local.jwt", fetchImpl: async () => {
    calls++; return new Response("redacted", {status: code});}});
  await assert.rejects(client(scope()), {reason: `apple_status_http_${code}`}); assert.equal(calls, 1);
});
for (const [label, result] of [["invalid JSON", () => new Response("not json")],
  ["bad UTF8", () => new Response(new Uint8Array([0xff]))],
  ["oversized declared body", () => new Response("{}", {headers: {"content-length": "600001"}})],
  ["oversized streamed body", () => new Response("x".repeat(600001))]]) test(`transport rejects ${label}`, async () => {
  const client = createAppleStatusClient({getToken: async () => "fake.local.jwt", fetchImpl: async () => result()});
  await assert.rejects(client(scope()));
});
test("missing credentials, unsafe anchor/environment and already aborted request never fetch", async () => {
  let calls = 0; const client = createAppleStatusClient({fetchImpl: () => {calls++; throw Error("must not fetch");}});
  await assert.rejects(client(scope()), {reason: "apple_status_credentials_unavailable"});
  for (const change of [{environment: "https://foreign"}, {originalTransactionId: "../other"}])
    await assert.rejects(client({...scope(), ...change}), {reason: "apple_status_target_invalid"});
  const controller = new AbortController(); controller.abort();
  const signed = createAppleStatusClient({getToken: async () => "fake.local.jwt", fetchImpl: () => {calls++; throw Error("must not fetch");}});
  await assert.rejects(signed({...scope(), signal: controller.signal}), {reason: "apple_status_transport_aborted"});
  assert.equal(calls, 0);
});
test("pinned offline verifier rejects fake transaction/renewal signatures without an API request", async () => {
  for (const kind of ["transaction", "renewal"])
    await assert.rejects(verifyAppStoreStatusPayload({kind, signedPayload: "not-a-real-jws", environment: "Production", bundleId: BUNDLE, appAppleId: APP_ID}));
});
test("status verifier has no implicit environment or payload-kind fallback", async () => {
  for (const change of [{environment: "Xcode"}, {kind: "notification"}])
    await assert.rejects(verifyAppStoreStatusPayload({kind: "transaction", environment: "Production", ...change}), /apple_status_verifier_scope_invalid/);
});
