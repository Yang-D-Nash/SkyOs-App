"use strict";

const test = require("node:test");
const assert = require("node:assert/strict");
const {generateKeyPairSync, sign} = require("node:crypto");
const {createRewardStore} = require("../src/ai/reward-store");
const {createRewardExports} = require("../src/ai/reward-exports");
const {TICKET_MS, DELIVERY_MS} = require("../src/ai/reward-policy");
const {nextQuota, TIERS} = require("../src/ai/godai-policy");
const {memoryFirestore} = require("../tests/helpers/chat-memory-firestore");

const day = "2026-07-14";
const now = Date.parse(day + "T12:00:00Z");
const userPath = "users/alice", usage = userPath + "/godaiMonths/2026-07";
const journal = userPath + "/godaiRewards/current", budget = "aiTextRouteBudgets/2026-07";
const user = {aiAccessEnabled: true, aiConsentGiven: true};
const month = {day, dayCount: TIERS.free.day, monthCount: TIERS.free.day, bonus: 0, reservedEurMicros: 0};
const pro = {schemaVersion: 2, version: 1, plan: "creator", status: "active", environment: "production",
  productId: "test.month", periodEndEpochSeconds: now / 1000 + 5000,
  provider: "play_store", source: "android", originEventId: "play_native_" + "a".repeat(64),
  purchaseReference: "GPA.test", playPurchaseTokenHash: "b".repeat(64)};

function fixture() {
  let clock = now;
  const db = memoryFirestore({[userPath]: user, [usage]: month});
  db.doc = path => {
    assert.ok(!path.startsWith("aiTextRouteBudgets/"), "no shared paid ledger access");
    const split = path.lastIndexOf("/");
    return db.collection(path.slice(0, split)).doc(path.slice(split + 1));
  };
  // Only the single nonce lookup: a memory double, not a transaction/concurrency proof.
  db.collectionGroup = group => ({where: (field, op, expected) => ({limit: count => ({get: async () => {
    assert.equal(group, "godaiRewards");
    assert.equal(op, "==");
    const docs = [];
    for (const [path, data] of db.data) {
      if (path.split("/").at(-2) === group && data[field] === expected) docs.push(await db.doc(path).get());
    }
    return {docs: docs.slice(0, count)};
  }})})});
  const storage = {firestore: db, now: () => clock,
    readAccountWriteLifecycle: async (tx, firestore, uid) => {
      const ref = firestore.doc("accountCommerceLifecycle/" + uid);
      if ((await tx.get(ref)).data()?.status === "deleting") throw new Error("deletion");
      return ref;
    },
    recordAccountWriteLifecycle: (tx, ref) => tx.set(ref, {status: "active"}),
  };
  return {...createRewardStore(storage), storage, data: db.data, setClock: time => { clock = time; }};
}

function event(ticket) {
  return {nonce: ticket.customData, transactionId: "ab".repeat(16), timestamp: now};
}

test("Free callable requires Auth, App Check and exact opt-in; only signed SSV grants without paid approval", async () => {
  const {storage, data} = fixture();
  const request = {auth: {uid: "alice"}, app: {appId: "synthetic"}, data: {consent: true}};
  const env = {GODAI_TEXT_MODE: "production", GODAI_REWARDED_ENABLED: "true",
    GODAI_REWARDED_AD_UNITS: "1234567890"};
  const checks = [];
  const {publicKey, privateKey} = generateKeyPairSync("ec", {namedCurve: "prime256v1"});
  const pem = publicKey.export({type: "spki", format: "pem"});
  const {beginGodaiReward, godaiAdmobSSV} = createRewardExports({...storage, env,
    fetchImpl: async () => new Response(JSON.stringify({keys: [{keyId: 7, pem}]})),
    HttpsError: class extends Error {
      constructor(code, message) { super(message); this.code = code; }
    },
    onCall: (options, handler) => { assert.equal(options.enforceAppCheck, true); return handler; },
    onRequest: (options, handler) => handler,
    assertCallableSecurity: async (req, name) => { checks.push([req.auth.uid, name]); },
    assertAiAccess: async auth => { checks.push(auth.uid); },
  });
  await assert.rejects(beginGodaiReward({...request, auth: null}), {code: "unauthenticated"});
  await assert.rejects(beginGodaiReward({...request, app: null}), {code: "permission-denied"});
  await assert.rejects(beginGodaiReward({...request, data: {consent: false}}), {code: "invalid-argument"});
  await assert.rejects(beginGodaiReward({...request, data: {consent: true, bonus: 50}}), {code: "invalid-argument"});
  env.GODAI_TEXT_MODE = "off";
  await assert.rejects(beginGodaiReward(request), {code: "failed-precondition"});
  env.GODAI_TEXT_MODE = "production";
  const ticket = await beginGodaiReward(request);
  assert.equal(ticket.bonus, 5);
  assert.deepEqual(checks, [["alice", "beginGodaiReward"], "alice"]);
  assert.equal(data.get(journal).state, "pending");
  assert.equal(data.get(usage).bonus, 0);
  const signed = "ad_network=123&ad_unit=1234567890&custom_data=" + ticket.customData +
    "&reward_amount=5&reward_item=godai_messages&timestamp=" + now + "&transaction_id=" + "ab".repeat(16);
  const url = "/ssv?" + signed + "&signature=" + sign("sha256", Buffer.from(signed), privateKey).toString("base64url") +
    "&key_id=7";
  const send = originalUrl => godaiAdmobSSV({method: "GET", originalUrl},
    {set() {}, status: code => ({end: () => code})});
  assert.equal(await send(url.replace("ad_network=123", "ad_network=999")), 400);
  assert.equal(data.get(usage).bonus, 0);
  assert.equal(await send(url), 200);
  assert.equal(await send(url), 200);
  assert.deepEqual(data.get(usage), {...month, bonus: 5});
});

test("single grant changes only the daily ceiling; no transaction, ticket or second-account replay", async () => {
  const {begin, settle, data} = fixture();
  const ticket = await begin("alice");
  assert.match(ticket.customData, /^[a-f0-9]{64}$/);
  assert.equal(ticket.bonus, 5);
  assert.ok(!JSON.stringify(data.get(journal)).includes(ticket.customData));
  assert.equal(await begin("alice"), null);
  assert.equal(await settle({...event(ticket), nonce: "c".repeat(64)}), false);
  assert.equal(await settle(event(ticket)), true);
  assert.equal(await settle(event(ticket)), false);
  assert.equal(await settle({...event(ticket), transactionId: "de".repeat(16)}), false);
  assert.deepEqual(data.get(usage), {...month, bonus: 5});
  assert.equal(data.has(budget), false);
  assert.deepEqual(data.get(journal), {state: "granted", day});
  assert.equal(await begin("alice"), null);
  data.set("users/bob", user);
  data.set("users/bob/godaiMonths/2026-07", month);
  assert.equal(await settle(event(await begin("bob"))), false);
  assert.deepEqual(data.get("users/bob/godaiMonths/2026-07"), month);
  const claims = [...data].filter(([path]) => path.startsWith("godaiRewardClaims/"));
  assert.equal(claims.length, 1);
  assert.deepEqual(claims[0][1], {expireAt: new Date(now + 86400000)});
  let previous = data.get(usage);
  for (let i = 0; i < 5; i++) {
    const quota = nextQuota({previous, tier: "free", now: now + i * 61000, amount: 0});
    assert.equal(quota.allowed, true);
    assert.equal(quota.month.reservedEurMicros, 0);
    previous = quota.month;
  }
  assert.equal(nextQuota({previous, tier: "free", now: now + 400000, amount: 0}).allowed, false);
});

test("offer and callback both re-check current consent, access, paid status and quota", async () => {
  for (const [path, replacement] of [[userPath, {...user, aiConsentGiven: false}],
    [userPath, {...user, aiAccessEnabled: false}], [userPath + "/entitlements/ai", pro],
    ["system/runtimeConfig", {lockdown: true}], ["system/runtimeConfig", {userWritesEnabled: false}],
    [usage, {...month, dayCount: TIERS.free.day - 1}], [usage, {...month, monthCount: TIERS.free.month - 4}],
    [usage, {...month, reservedEurMicros: -1}], [usage, {...month, bonus: 5}]]) {
    const before = fixture();
    before.data.set(path, replacement);
    assert.equal(await before.begin("alice"), null);
    const after = fixture();
    const ticket = await after.begin("alice");
    after.data.set(path, replacement);
    assert.equal(await after.settle(event(ticket)), false);
    assert.equal(after.data.get(journal).state, "pending");
  }
});

test("exact month boundary works without paid headroom and does not erase existing reservations", async () => {
  const {begin, settle, data} = fixture();
  const prior = {...month, monthCount: TIERS.free.month - 5, reservedEurMicros: 1_800_000};
  data.set(usage, prior);
  const ticket = await begin("alice");
  assert.equal(await settle(event(ticket)), true);
  assert.deepEqual(data.get(usage), {...prior, bonus: 5});
  const first = nextQuota({previous: data.get(usage), tier: "free", now, amount: 0});
  assert.equal(first.allowed, true);
  assert.equal(first.month.reservedEurMicros, prior.reservedEurMicros);
  assert.equal(first.remaining, 4);
  assert.equal(data.has(budget), false);
});

test("no settlement during deletion", async () => {
  const {begin, settle, data} = fixture();
  const ticket = await begin("alice");
  data.set("accountCommerceLifecycle/alice", {status: "deleting"});
  await assert.rejects(settle(event(ticket)), /deletion/);
  assert.deepEqual(data.get(usage), month);
});

test("late or replaced ticket cannot be applied, including on UTC rollover", async () => {
  const {begin, settle, setClock} = fixture();
  const old = await begin("alice");
  setClock(now + TICKET_MS + DELIVERY_MS + 1);
  assert.equal(await settle(event(old)), false);
  const fresh = await begin("alice");
  assert.notEqual(fresh.customData, old.customData);
  assert.equal(await settle(event(old)), false);
  assert.equal(await settle(event(fresh)), false); // timestamp predates issuance
  setClock(Date.parse("2026-07-14T23:59:00Z"));
  assert.equal(await begin("alice"), null);
  setClock(Date.parse("2026-07-15T00:00:00Z"));
  assert.equal(await settle(event(fresh)), false);
});
