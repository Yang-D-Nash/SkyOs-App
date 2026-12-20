"use strict";

const {HttpsError} = require("firebase-functions/v2/https");

const APPLE_BUNDLE = "com.skydown.ios";
const APPLE_ID = 6761268946;
const PLAY_PACKAGE = "com.nash.skyos";
const MAX_PLAY_AGE_MS = 120_000;

const buildId = (value) => {
  const raw = typeof value === "number" && Number.isSafeInteger(value) ? String(value) : value;
  return typeof raw === "string" && /^[1-9][0-9]{0,15}$/.test(raw) ? raw : null;
};

function isApproved(release, id, now) {
  return id !== null && Array.isArray(release) && release.some((entry) =>
    buildId(entry?.id) === id && Number.isSafeInteger(entry.storeAvailableAtMs) &&
    entry.storeAvailableAtMs > 0 && entry.storeAvailableAtMs <= now);
}

function createStoreBuildAdmission({verifyAppleTransaction, verifyAppleBinding, decodePlayIntegrity,
  consumeChallenge, now = Date.now}) {
  const denied = () => new HttpsError("permission-denied", "Bitte nutze einen freigegebenen Skydown-Store-Build.");

  // Context and approvedReleases must come from server-owned storage, never request.data.
  return async ({context, approvedReleases, evidence, appleBinding}) => {
    if (!context?.uid || !context?.appId || !context?.challengeId ||
        typeof context.requestHash !== "string" || !context.requestHash) throw denied();
    if (typeof evidence !== "string" || !evidence || evidence.length > 32_768) throw denied();
    const time = now();
    if (!Number.isSafeInteger(context.expiresAtMs) || context.expiresAtMs <= time) throw denied();
    let id;
    try {
      if (context.platform === "ios") {
        const transaction = await verifyAppleTransaction(evidence);
        id = buildId(transaction.versionExternalIdentifier);
        if (transaction.receiptType !== "Production" || transaction.bundleId !== APPLE_BUNDLE ||
            transaction.appAppleId !== APPLE_ID || !isApproved(approvedReleases?.ios, id, time) ||
            // A signed transaction alone is not proof of the current app instance.
            typeof appleBinding?.keyId !== "string" || !appleBinding.keyId || appleBinding.keyId.length > 256 ||
            typeof appleBinding?.assertion !== "string" || !appleBinding.assertion || appleBinding.assertion.length > 8192 ||
            await verifyAppleBinding({context, evidence, transaction, appleBinding}) !== true) throw denied();
      } else if (context.platform === "android") {
        const result = await decodePlayIntegrity(evidence);
        const details = result?.requestDetails;
        const integrity = result?.appIntegrity;
        const stamp = Number(details?.timestampMillis);
        id = buildId(integrity?.versionCode);
        if (details?.requestPackageName !== PLAY_PACKAGE || details.requestHash !== context.requestHash ||
            !Number.isSafeInteger(stamp) || stamp > time || time - stamp > MAX_PLAY_AGE_MS ||
            integrity?.packageName !== PLAY_PACKAGE || integrity.appRecognitionVerdict !== "PLAY_RECOGNIZED" ||
            result?.accountDetails?.appLicensingVerdict !== "LICENSED" ||
            !isApproved(approvedReleases?.android, id, time)) throw denied();
      } else {
        throw denied();
      }
      if (context.expiresAtMs <= now() || await consumeChallenge(context) !== true) throw denied();
    } catch {
      // Do not surface signed payloads, provider responses or internal errors.
      throw denied();
    }
    return {platform: context.platform, releaseId: id};
  };
}

module.exports = {createStoreBuildAdmission};
