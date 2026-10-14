"use strict";
const test = require("node:test");
const assert = require("node:assert/strict");
const {initializeApp, deleteApp} = require("firebase-admin/app");
const {getFirestore} = require("firebase-admin/firestore");
let app; let db;
const endpoint = "http://127.0.0.1:5101/demo-skydown-stream/us-central1/localAiStream";

test.before(() => {
  assert.equal(process.env.FIRESTORE_EMULATOR_HOST, "127.0.0.1:8180");
  assert.equal(process.env.FIREBASE_AUTH_EMULATOR_HOST, "127.0.0.1:9199");
  app = initializeApp({projectId: "demo-skydown-stream"}, "stream-test");
  db = getFirestore(app);
});
test.after(async () => { if (app) await deleteApp(app); });

async function user() {
  const response = await fetch("http://127.0.0.1:9199/identitytoolkit.googleapis.com/v1/accounts:signUp?key=local-only",
    {method: "POST", headers: {"Content-Type": "application/json"}, body: JSON.stringify({returnSecureToken: true})});
  assert.equal(response.status, 200);
  const account = await response.json();
  return {uid: account.localId, token: account.idToken};
}
async function request(token, data = {}, signal) {
  const timeout = AbortSignal.timeout(10_000);
  return fetch(endpoint, {method: "POST", signal: signal ? AbortSignal.any([signal, timeout]) : timeout,
    headers: {"Content-Type": "application/json",
    Accept: "text/event-stream", ...(token ? {Authorization: `Bearer ${token}`} : {})},
  body: JSON.stringify({data})});
}
function events(text) {
  return text.split(/\r?\n/).filter((line) => line.startsWith("data:"))
    .map((line) => JSON.parse(line.slice(5).trim()));
}

test("real callable SSE carries deltas before validated final result", async () => {
  const account = await user();
  const response = await request(account.token);
  assert.equal(response.status, 200);
  const received = events(await response.text());
  assert.deepEqual(received, [{message: {delta: "Hello "}}, {message: {delta: "world"}},
    {result: {reply: "Hello world", historyRetentionDays: 30, usage: {remainingForKind: 4, limitForKind: 5}}}]);
  assert.equal((await db.doc(`users/${account.uid}/aiBudget/2026-10`).get()).data().reservedEurMicros, 12_000);
  assert.equal((await db.doc(`testMetrics/${account.uid}`).get()).data().generations, 1);
});

test("unauthenticated callable cannot generate or send text", async () => {
  const response = await request();
  const body = await response.text();
  assert.match(body, /UNAUTHENTICATED/);
  assert.ok(events(body).every((event) => !event.message && !event.result));
});

test("non-streaming callable preserves complete response and reserves exactly once", async () => {
  const account = await user();
  const response = await fetch(endpoint, {method: "POST", signal: AbortSignal.timeout(10_000),
    headers: {"Content-Type": "application/json", Authorization: `Bearer ${account.token}`},
    body: JSON.stringify({data: {}})});
  assert.equal(response.status, 200);
  assert.deepEqual(await response.json(), {result: {reply: "Hello world", historyRetentionDays: 30,
    usage: {remainingForKind: 4, limitForKind: 5}}});
  const metrics = (await db.doc(`testMetrics/${account.uid}`).get()).data();
  assert.equal(metrics.generations, 1);
  assert.equal(metrics.deliveries, undefined);
  assert.equal((await db.doc(`users/${account.uid}/aiBudget/2026-10`).get()).data().reservedEurMicros, 12_000);
});

test("malformed authentication token behavior is reported without claiming production verification", async (context) => {
  const response = await request("not-a-valid-id-token");
  const body = await response.text();
  const received = events(body);
  const accepted = received.some((event) => event.result);
  if (accepted) {
    context.diagnostic("Emulator accepted malformed token: production signature validation is NOT verified here");
  } else {
    assert.match(body, /UNAUTHENTICATED/);
    if (received.length) assert.ok(received.every((event) => !event.message && !event.result));
    else assert.ok(!JSON.parse(body).result);
  }
});

test("corrupt or non-EUR ledger fails closed without resetting stored values", async () => {
  for (const data of [
    {monthKey: "2026-10", currency: "USD", reservedEurMicros: 0},
    {monthKey: "2026-09", currency: "EUR", reservedEurMicros: 0},
    {monthKey: "2026-10", currency: "EUR", reservedEurMicros: -1},
    {monthKey: "2026-10", currency: "EUR"},
  ]) {
    const account = await user();
    const ledger = db.doc(`users/${account.uid}/aiBudget/2026-10`);
    await ledger.set(data);
    const received = events(await (await request(account.token)).text());
    assert.equal(received.length, 1);
    assert.equal(received[0].error.status, "RESOURCE_EXHAUSTED");
    assert.equal((await db.doc(`testMetrics/${account.uid}`).get()).exists, false);
    assert.deepEqual((await ledger.get()).data(), data);
  }
});

test("concurrent callable requests cannot both spend the last allowance", async () => {
  const account = await user();
  const ledger = db.doc(`users/${account.uid}/aiBudget/2026-10`);
  await ledger.set({monthKey: "2026-10", currency: "EUR", reservedEurMicros: 14_988_000});
  const responses = await Promise.all([request(account.token), request(account.token)]);
  const received = await Promise.all(responses.map(async (response) => events(await response.text())));
  assert.equal(received.filter((items) => items.some((event) => event.result)).length, 1);
  assert.equal(received.filter((items) => items.some((event) => event.error?.status === "RESOURCE_EXHAUSTED")).length, 1);
  assert.equal((await ledger.get()).data().reservedEurMicros, 15_000_000);
  assert.equal((await db.doc(`testMetrics/${account.uid}`).get()).data().generations, 1);
});

test("full budget returns callable error without generator or chunks", async () => {
  const account = await user();
  const ledger = db.doc(`users/${account.uid}/aiBudget/2026-10`);
  await ledger.set({monthKey: "2026-10", currency: "EUR", reservedEurMicros: 15_000_000});
  const response = await request(account.token);
  const body = await response.text();
  assert.match(body, /RESOURCE_EXHAUSTED/);
  assert.ok(events(body).every((event) => !event.message && !event.result));
  assert.equal((await db.doc(`testMetrics/${account.uid}`).get()).exists, false);
  assert.equal((await ledger.get()).data().reservedEurMicros, 15_000_000);
});

test("last allowance succeeds once and subsequent callable cannot generate", async () => {
  const account = await user();
  const ledger = db.doc(`users/${account.uid}/aiBudget/2026-10`);
  await ledger.set({monthKey: "2026-10", currency: "EUR", reservedEurMicros: 14_988_000});
  const accepted = events(await (await request(account.token)).text());
  assert.equal(accepted.at(-1).result.reply, "Hello world");
  assert.equal((await ledger.get()).data().reservedEurMicros, 15_000_000);
  const denied = events(await (await request(account.token)).text());
  assert.equal(denied.length, 1);
  assert.equal(denied[0].error.status, "RESOURCE_EXHAUSTED");
  assert.equal((await db.doc(`testMetrics/${account.uid}`).get()).data().generations, 1);
  assert.equal((await ledger.get()).data().reservedEurMicros, 15_000_000);
});

test("client disconnect causes no retry or refund; emulator abort propagation is reported", async (context) => {
  const account = await user();
  const controller = new AbortController();
  const response = await request(account.token, {abortTest: true}, controller.signal);
  const reader = response.body.getReader();
  let received = "";
  try {
    while (!received.includes('"delta":"Hello "')) {
      const part = await reader.read();
      assert.equal(part.done, false);
      received += new TextDecoder().decode(part.value);
    }
  } finally {
    controller.abort();
    await reader.cancel().catch(() => {});
  }
  await new Promise((resolve) => setTimeout(resolve, 700));
  const metrics = (await db.doc(`testMetrics/${account.uid}`).get()).data();
  assert.equal(metrics.generations, 1);
  assert.ok(metrics.deliveries >= 1 && metrics.deliveries <= 2);
  context.diagnostic(`Delivered chunks after client abort: ${metrics.deliveries}; ` +
    "the emulator proxy does not guarantee forwarding client disconnect to the runtime");
  assert.equal((await db.doc(`users/${account.uid}/aiBudget/2026-10`).get()).data().reservedEurMicros, 12_000);
});
