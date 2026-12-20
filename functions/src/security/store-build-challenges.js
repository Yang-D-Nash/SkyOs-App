"use strict";

const {randomUUID, randomBytes} = require("node:crypto");

const TTL_MS = 120_000;
const ISSUE_INTERVAL_MS = 5_000;

function createStoreBuildChallenges({firestore, platformByAppId, now = Date.now}) {
  const challenges = firestore.collection("storeBuildChallenges");
  const limits = firestore.collection("storeBuildChallengeLimits");
  const identity = (request) => {
    const uid = request.auth?.uid;
    const appId = request.app?.appId;
    const platform = platformByAppId.get(appId);
    return typeof uid === "string" && /^[^/]{1,128}$/.test(uid) &&
      (platform === "ios" || platform === "android") ? {uid, appId, platform} : null;
  };
  const validId = (id) => typeof id === "string" &&
    /^[a-f0-9]{8}(?:-[a-f0-9]{4}){3}-[a-f0-9]{12}$/.test(id);
  const matches = (entry, expected) => entry?.uid === expected.uid &&
    entry.appId === expected.appId && entry.platform === expected.platform;
  const active = (entry, time) => entry?.usedAtMs === null && entry.expiresAtMs > time;
  const validOperation = (operation) => operation?.scope === "production_package_inquiry" &&
    typeof operation.fingerprint === "string" && /^[a-f0-9]{64}$/.test(operation.fingerprint);
  const sameOperation = (left, right) => left?.scope === right?.scope &&
    left?.fingerprint === right?.fingerprint;

  return {
    async issue(request, operation = null) {
      const owner = identity(request);
      if (!owner || (operation !== null && !validOperation(operation))) return null;
      const challengeId = randomUUID();
      const requestHash = randomBytes(32).toString("base64url");
      const limitRef = limits.doc(owner.uid);
      return firestore.runTransaction(async (tx) => {
        const time = now();
        const prior = (await tx.get(limitRef)).data();
        if (prior?.nextAtMs > time) return null;
        const expiresAtMs = time + TTL_MS;
        tx.create(challenges.doc(challengeId), {
          ...owner, challengeId, requestHash, operation, expiresAtMs, usedAtMs: null, expireAt: new Date(expiresAtMs),
        });
        tx.set(limitRef, {nextAtMs: time + ISSUE_INTERVAL_MS, expireAt: new Date(expiresAtMs)});
        return {challengeId, requestHash, expiresAtMs};
      });
    },
    async read(request, id, operation = null) {
      const owner = identity(request);
      if (!owner || !validId(id)) return null;
      const entry = (await challenges.doc(id).get()).data();
      return matches(entry, owner) && active(entry, now()) &&
        sameOperation(entry.operation, operation) ? entry : null;
    },
    async consume(expected) {
      if (!validId(expected?.challengeId)) return false;
      return firestore.runTransaction(async (tx) => {
        const ref = challenges.doc(expected.challengeId);
        const entry = (await tx.get(ref)).data();
        const time = now();
        if (!matches(entry, expected) || !active(entry, time) ||
            entry.requestHash !== expected.requestHash || entry.expiresAtMs !== expected.expiresAtMs ||
            !sameOperation(entry.operation, expected.operation)) return false;
        tx.update(ref, {usedAtMs: time});
        return true;
      });
    },
  };
}

module.exports = {createStoreBuildChallenges};
