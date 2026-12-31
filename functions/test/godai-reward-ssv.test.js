"use strict";

const test = require("node:test");
const assert = require("node:assert/strict");
const {generateKeyPairSync, sign} = require("node:crypto");
const {createRewardKeyReader, verifyRewardUrl} = require("../src/ai/reward-ssv");
const {rewardUnits} = require("../src/ai/reward-policy");

const now = Date.parse("2026-07-14T12:00:00Z");
const nonce = "a".repeat(64);
const transactionId = "fa".repeat(16);
const unit = "1234567890";
const content = `ad_network=123&ad_unit=${unit}&custom_data=${nonce}&reward_amount=5` +
  `&reward_item=godai_messages&timestamp=${now}&transaction_id=${transactionId}`;

function fixture() {
  const {publicKey, privateKey} = generateKeyPairSync("ec", {namedCurve: "prime256v1"});
  const pem = publicKey.export({type: "spki", format: "pem"});
  let requests = 0, clock = now;
  const readKey = createRewardKeyReader({now: () => clock, fetchImpl: async (url, options) => {
    requests++;
    assert.equal(url, "https://gstatic.com/admob/reward/verifier-keys.json");
    assert.equal(options.redirect, "error");
    return new Response(JSON.stringify({keys: [{keyId: 7, pem}]}));
  }});
  function signed(data = content) {
    const signature = sign("sha256", Buffer.from(data), privateKey).toString("base64url");
    return "/ssv?" + data + "&signature=" + signature + "&key_id=7";
  }
  return {signed, readKey, requests: () => requests, advance: ms => { clock += ms; },
    check: originalUrl => verifyRewardUrl({originalUrl, units: [unit], now, readKey})};
}

test("disabled by default and malformed ad unit lists fail closed", () => {
  const env = {GODAI_REWARDED_ENABLED: "true", GODAI_REWARDED_AD_UNITS: unit};
  assert.deepEqual(rewardUnits({}), []);
  assert.deepEqual(rewardUnits({...env, GODAI_REWARDED_AD_UNITS: unit + ",*"}), []);
  assert.deepEqual(rewardUnits(env), [unit]);
});

test("signed, fresh AdMob callbacks: both documented timestamps, bounded key rotation", async () => {
  const f = fixture();
  for (const data of [content, content.replace(String(now), now + "123")]) {
    assert.deepEqual(await f.check(f.signed(data)), {nonce, timestamp: now, transactionId});
  }
  assert.equal(f.requests(), 1);
  assert.equal(await f.readKey("8"), undefined);
  assert.equal(f.requests(), 1);
  f.advance(60_000);
  await Promise.all([f.readKey("8"), f.readKey("9")]);
  assert.equal(f.requests(), 2);
  f.advance(24 * 3600_000);
  await f.readKey("7");
  assert.equal(f.requests(), 3);
});

test("reject signed wrong contract, replay outside window, key mismatch and tampering", async () => {
  const {signed, check} = fixture();
  for (const invalid of [
    content.replace(unit, "777"), content.replace("amount=5", "amount=50"),
    content.replace("godai_messages", "tokens"), content + "&user_id=alice", content + "&reward_amount=5",
    content.replace(String(now), String(now - 13 * 60_000)), content.replace(String(now), String(now + 6000)),
  ]) assert.equal(await check(signed(invalid)), null);
  const original = signed();
  for (const changed of [original + "&foo=bar", original.replace(nonce, "b".repeat(64)),
    original.replace("key_id=7", "key_id=8"), original.replace("ad_network=123", "ad_network=124")]) {
    assert.equal(await check(changed), null);
  }
});

test("key fetching rejects malformed trusted data, oversize responses and service failure", async () => {
  for (const response of [new Response('{"keys":[]}'), new Response(" ".repeat(33000)), new Response("", {status: 503})]) {
    const readKey = createRewardKeyReader({fetchImpl: async () => response});
    await assert.rejects(readKey("7"));
  }
});
