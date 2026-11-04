"use strict";
const {test} = require("node:test");
const assert = require("node:assert/strict");
const {describeDirectRequest} = require("../src/payments/merch-direct-request-policy");
const base = {uid: "memory-owner", requestID: "12345678-1234-4234-8234-123456789abc", intent: {items: [{id: "piece", quantity: 1}], email: "test@example.invalid"}};
test("retries and object key order preserve the same descriptor", () => {
  assert.deepEqual(describeDirectRequest(base), describeDirectRequest({...base,
    requestID: base.requestID.toUpperCase(), intent: {email: base.intent.email, items: base.intent.items}}));
});
test("changed payload retains destination but changes fingerprint for conflict detection", () => {
  const changed = describeDirectRequest({...base, intent: {...base.intent, items: [{id: "piece", quantity: 2}]}});
  assert.equal(changed.orderID, describeDirectRequest(base).orderID);
  assert.notEqual(changed.fingerprint, describeDirectRequest(base).fingerprint);
});
test("owners and explicit new intents never share a destination", () => {
  assert.notEqual(describeDirectRequest({...base, uid: "other"}).orderID, describeDirectRequest(base).orderID);
  assert.notEqual(describeDirectRequest({...base, requestID: "12345678-1234-4234-8234-123456789abd"}).orderID, describeDirectRequest(base).orderID);
});
test("malformed identities and nonfinite payloads fail closed", () => {
  for (const requestID of ["", "../order", "not-a-uuid"]) assert.throws(() => describeDirectRequest({...base, requestID}));
  assert.throws(() => describeDirectRequest({...base, uid: "a/b"}));
  assert.throws(() => describeDirectRequest({...base, intent: {price: Infinity}}));
});
